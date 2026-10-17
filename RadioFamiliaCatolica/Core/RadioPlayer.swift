import AVFoundation
import Combine
import MediaPlayer

@MainActor
final class RadioPlayer: ObservableObject {
    static let shared = RadioPlayer()

    @Published private(set) var isPlaying = false
    @Published private(set) var isBuffering = false
    @Published var volume: Float = 1.0 {
        didSet { player.volume = volume }
    }

    private let player = AVPlayer()
    private var timeControlObservation: NSKeyValueObservation?
    private var itemStatusObservation: NSKeyValueObservation?
    private var notificationTokens: [NSObjectProtocol] = []
    private var reconnectTask: Task<Void, Never>?
    private var reconnectAttempts = 0
    private let maxReconnectAttempts = 5
    private var userWantsToPlay = false
    private var wasPlayingBeforeInterruption = false

    private init() {
        configureAudioSession()
        configureRemoteCommands()
        observePlayer()
        observeNotifications()
        player.volume = volume
    }

    // MARK: - Controles públicos

    func play() {
        userWantsToPlay = true
        activateAudioSession()

        if player.currentItem == nil {
            loadItem()
        }

        reconnectAttempts = 0
        isBuffering = true
        player.play()
        updateNowPlaying()
    }

    func pause() {
        userWantsToPlay = false
        reconnectTask?.cancel()
        player.pause()
        isBuffering = false
        updateNowPlaying()
    }

    func togglePlayPause() {
        if isPlaying {
            pause()
        } else {
            play()
        }
    }

    func stop() {
        userWantsToPlay = false
        reconnectTask?.cancel()
        reconnectTask = nil
        reconnectAttempts = 0
        itemStatusObservation = nil
        player.pause()
        player.replaceCurrentItem(with: nil)
        isPlaying = false
        isBuffering = false
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        MPNowPlayingInfoCenter.default().playbackState = .stopped
        deactivateAudioSession()
    }

    // MARK: - Player

    private func loadItem() {
        itemStatusObservation = nil
        let item = AVPlayerItem(url: AppConfig.streamURL)

        itemStatusObservation = item.observe(\.status, options: [.new]) { [weak self] item, _ in
            guard item.status == .failed else { return }
            Task { @MainActor [weak self] in
                self?.scheduleReconnect()
            }
        }

        player.replaceCurrentItem(with: item)
    }

    private func observePlayer() {
        timeControlObservation = player.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self] player, _ in
            let status = player.timeControlStatus
            Task { @MainActor [weak self] in
                self?.handleTimeControlStatus(status)
            }
        }
    }

    private func handleTimeControlStatus(_ status: AVPlayer.TimeControlStatus) {
        switch status {
        case .playing:
            isPlaying = true
            isBuffering = false
            reconnectAttempts = 0
        case .waitingToPlayAtSpecifiedRate:
            isPlaying = false
            isBuffering = true
        case .paused:
            isPlaying = false
            isBuffering = false
        @unknown default:
            break
        }
        updateNowPlaying()
    }

    private func scheduleReconnect() {
        guard userWantsToPlay else { return }

        guard reconnectAttempts < maxReconnectAttempts else {
            stop()
            return
        }

        reconnectAttempts += 1
        isBuffering = true
        reconnectTask?.cancel()
        reconnectTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            guard let self, !Task.isCancelled, self.userWantsToPlay else { return }
            self.loadItem()
            self.player.play()
        }
    }

    // MARK: - Sessão de áudio

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
    }

    private func activateAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    private func deactivateAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    // MARK: - Controles remotos / tela bloqueada

    private func configureRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.isEnabled = true
        center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.play() }
            return .success
        }

        center.pauseCommand.isEnabled = true
        center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.pause() }
            return .success
        }

        center.togglePlayPauseCommand.isEnabled = true
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.togglePlayPause() }
            return .success
        }

        center.stopCommand.isEnabled = true
        center.stopCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.stop() }
            return .success
        }
    }

    private func updateNowPlaying() {
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: AppConfig.appName,
            MPMediaItemPropertyArtist: AppConfig.appName,
            MPNowPlayingInfoPropertyIsLiveStream: true
        ]

        if isPlaying {
            info[MPNowPlayingInfoPropertyPlaybackRate] = 1.0
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
        MPNowPlayingInfoCenter.default().playbackState = isPlaying ? .playing : .paused
    }

    // MARK: - Interrupções e rotas de áudio

    private func observeNotifications() {
        let center = NotificationCenter.default

        notificationTokens.append(
            center.addObserver(
                forName: AVAudioSession.interruptionNotification,
                object: nil,
                queue: .main
            ) { [weak self] notification in
                let typeValue = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                let optionsValue = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0

                Task { @MainActor [weak self] in
                    guard let self, let typeValue,
                          let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }

                    switch type {
                    case .began:
                        self.wasPlayingBeforeInterruption = self.isPlaying
                        self.player.pause()
                        self.isBuffering = false
                        self.updateNowPlaying()
                    case .ended:
                        let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
                        if options.contains(.shouldResume) && self.wasPlayingBeforeInterruption {
                            self.play()
                        }
                    @unknown default:
                        break
                    }
                }
            }
        )

        notificationTokens.append(
            center.addObserver(
                forName: AVAudioSession.routeChangeNotification,
                object: nil,
                queue: .main
            ) { [weak self] notification in
                let reasonValue = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt

                Task { @MainActor [weak self] in
                    guard let self, let reasonValue,
                          let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else { return }

                    if reason == .oldDeviceUnavailable {
                        self.pause()
                    }
                }
            }
        )

        notificationTokens.append(
            center.addObserver(
                forName: .AVPlayerItemFailedToPlayToEndTime,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.scheduleReconnect()
                }
            }
        )
    }
}
