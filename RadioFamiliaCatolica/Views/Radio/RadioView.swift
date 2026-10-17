import SwiftUI

struct RadioView: View {
    @EnvironmentObject private var player: RadioPlayer

    private var statusText: String {
        if player.isBuffering {
            return "Conectando..."
        }
        return player.isPlaying ? "Reproduzindo" : "Parado"
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            Image("BgMaria")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .opacity(0.18)
                .clipped()

            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 16) {
                        Text(AppConfig.appName)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(Theme.textPrimary)
                            .multilineTextAlignment(.center)

                        Text(statusText)
                            .font(.system(size: 14))
                            .foregroundColor(Theme.textSecondary)

                        HStack(spacing: 16) {
                            Button {
                                player.togglePlayPause()
                            } label: {
                                Label(
                                    player.isPlaying ? "Pausar" : "Ouvir",
                                    systemImage: player.isPlaying ? "pause.fill" : "play.fill"
                                )
                            }
                            .buttonStyle(OutlinedButtonStyle())
                            .disabled(player.isBuffering)

                            Button {
                                player.stop()
                            } label: {
                                Label("Parar", systemImage: "stop.fill")
                            }
                            .buttonStyle(OutlinedButtonStyle())
                            .disabled(!(player.isPlaying || player.isBuffering))
                        }

                        Slider(
                            value: Binding(
                                get: { Double(player.volume) },
                                set: { player.volume = Float($0) }
                            ),
                            in: 0...1
                        )
                        .tint(Theme.primary)
                        .padding(.horizontal, 8)

                        Image("LogoFamilia")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 160)
                            .padding(.top, 8)
                    }
                    .padding(16)
                    .frame(
                        maxWidth: .infinity,
                        minHeight: max(proxy.size.height - 32, 0),
                        alignment: .center
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white.opacity(0.55))
                            .shadow(color: .black.opacity(0.12), radius: 4, x: 0, y: 2)
                    )
                    .padding(16)
                }
            }
        }
    }
}
