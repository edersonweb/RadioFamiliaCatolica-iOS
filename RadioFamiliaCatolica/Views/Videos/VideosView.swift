import SwiftUI

struct VideosView: View {
    @EnvironmentObject private var player: RadioPlayer
    @Environment(\.openURL) private var openURL

    @State private var videos: [VideoItem] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let service = YouTubeService()
    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    var body: some View {
        VStack(spacing: 0) {
            Text(AppConfig.appName)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.top, 16)
                .padding(.horizontal, 16)

            ScrollView {
                if isLoading && videos.isEmpty {
                    ProgressView()
                        .padding(.top, 48)
                } else if let errorMessage, videos.isEmpty {
                    VStack(spacing: 16) {
                        Text(errorMessage)
                            .font(.system(size: 14))
                            .foregroundColor(Theme.textLight)
                            .multilineTextAlignment(.center)

                        Button("Tentar novamente") {
                            Task { await loadVideos() }
                        }
                        .buttonStyle(FilledButtonStyle())
                    }
                    .padding(32)
                } else {
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(videos) { video in
                            VideoCard(video: video) {
                                openVideo(video)
                            }
                        }
                    }
                    .padding(8)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .task {
            await loadVideos()
        }
    }

    @MainActor
    private func loadVideos() async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        do {
            videos = try await service.fetchVideos()
            if videos.isEmpty {
                errorMessage = "Nenhum vídeo encontrado"
            }
        } catch is CancellationError {
            return
        } catch {
            errorMessage = errorMessage(for: error)
        }

        isLoading = false
    }

    private func errorMessage(for error: Error) -> String {
        if error is URLError {
            return "Erro de conexão com a internet"
        }
        return error.localizedDescription
    }

    private func openVideo(_ video: VideoItem) {
        if player.isPlaying {
            player.pause()
        }

        guard let url = URL(string: "https://www.youtube.com/watch?v=\(video.id)") else {
            return
        }

        openURL(url)
    }
}

struct VideoCard: View {
    let video: VideoItem
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .topTrailing) {
                    ZStack {
                        Rectangle()
                            .fill(Color.gray.opacity(0.15))

                        AsyncImage(url: video.thumbnailURL) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFill()
                            case .failure:
                                Image(systemName: "photo")
                                    .foregroundColor(Color.gray)
                            default:
                                ProgressView()
                            }
                        }
                    }
                    .aspectRatio(16.0 / 9.0, contentMode: .fit)
                    .clipped()

                    if video.isLive {
                        Text("AO VIVO")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.red)
                            )
                            .padding(4)
                    }
                }

                Text(video.title)
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.white)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }
}
