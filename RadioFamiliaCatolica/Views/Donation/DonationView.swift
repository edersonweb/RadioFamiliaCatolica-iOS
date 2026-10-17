import SwiftUI
import UIKit

struct DonationView: View {
    @State private var didCopy = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(systemName: "heart.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                    .foregroundColor(Theme.donationAccent)
                    .padding(.top, 32)

                Text("Apoie a Rádio Família Católica")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Theme.donationAccent)
                    .multilineTextAlignment(.center)
                    .padding(.top, 16)

                Text("Ajude-nos a levar a palavra de Deus cada vez mais longe!")
                    .font(.system(size: 14))
                    .italic()
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)

                aboutCard
                    .padding(.top, 24)

                pixCard
                    .padding(.top, 16)

                otherCard
                    .padding(.top, 16)

                Text("Que Deus abençoe você e sua família!\nSua contribuição, seja com oração, divulgação ou doação, faz a diferença. 🙏")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.textLight)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.top, 24)
                    .padding(.bottom, 32)
            }
            .padding(16)
        }
        .background(Theme.background.ignoresSafeArea())
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Sobre a Campanha")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Theme.secondary)

            Text("A Rádio Família Católica é um projeto de evangelização voluntário que leva a palavra de Deus através da música, orações e conteúdo católico.")

            Text("Para manter a rádio no ar e continuar levando esperança e fé a milhares de lares, contamos com a colaboração espontânea de nossos ouvintes.")

            Text("Sua contribuição ajuda a pagar servidores de streaming, hospedagem do site e manutenção do aplicativo — tudo para que a mensagem de Cristo chegue a cada vez mais pessoas.")
        }
        .font(.system(size: 14))
        .foregroundColor(Color(hex: 0x444444))
        .lineSpacing(4)
        .appCard()
    }

    private var pixCard: some View {
        VStack(spacing: 8) {
            Text("💳 Doe via PIX")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Theme.donationAccent)

            Text("Escaneie o QR Code ou copie a chave PIX abaixo:")
                .font(.system(size: 13))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.top, 4)

            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Theme.donationAccent.opacity(0.08))

                Image(systemName: "heart.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                    .foregroundColor(Theme.donationAccent.opacity(0.5))
            }
            .frame(width: 180, height: 180)
            .padding(.top, 8)

            Text(AppConfig.pixKey)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Theme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: 0xF0F0F0))
                )
                .padding(.top, 4)

            Text("Favorecido: \(AppConfig.pixOwner)")
                .font(.system(size: 12))
                .foregroundColor(Theme.textSecondary)

            Button {
                copyPixKey()
            } label: {
                Label(didCopy ? "Chave copiada!" : "Copiar chave PIX", systemImage: "doc.on.doc")
            }
            .buttonStyle(FilledButtonStyle(color: Theme.donationAccent))
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .appCard()
    }

    private var otherCard: some View {
        VStack(spacing: 12) {
            Text("🌐 Outras formas de ajudar")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Theme.secondary)

            Text("Compartilhe o app com amigos e familiares!\nAjude a Rádio Família Católica a alcançar mais pessoas.")
                .font(.system(size: 14))
                .foregroundColor(Color(hex: 0x444444))
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            ShareLink(item: AppConfig.shareText) {
                Label("Compartilhar o App", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(FilledButtonStyle(color: Theme.secondary))

            Text("Acesse também nosso site:")
                .font(.system(size: 13))
                .foregroundColor(Theme.textSecondary)

            Link(destination: AppConfig.websiteURL) {
                Label("🌍 \(AppConfig.websiteLabel)", systemImage: "globe")
            }
            .buttonStyle(FilledButtonStyle(color: Theme.websiteButton))
        }
        .frame(maxWidth: .infinity)
        .appCard()
    }

    private func copyPixKey() {
        UIPasteboard.general.string = AppConfig.pixKey
        didCopy = true

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            didCopy = false
        }
    }
}
