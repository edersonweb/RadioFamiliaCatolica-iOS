import SwiftUI

struct AboutView: View {
    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        Text(AppConfig.appName)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Theme.textPrimary)
                            .multilineTextAlignment(.center)
                            .padding(.top, 32)

                        Text(AppConfig.aboutText)
                            .font(.system(size: 16))
                            .foregroundColor(Theme.textSecondary)
                            .lineSpacing(4)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 24)

                        Link(AppConfig.websiteLabel, destination: AppConfig.websiteURL)
                            .font(.system(size: 16))
                            .foregroundColor(Theme.primary)
                            .padding(.top, 16)

                        Text(AppConfig.location)
                            .font(.system(size: 16))
                            .foregroundColor(Theme.textSecondary)
                            .padding(.top, 16)

                        NavigationLink {
                            ContactView()
                        } label: {
                            Text("Fale Conosco")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(FilledButtonStyle())
                        .padding(.top, 24)

                        Spacer(minLength: 24)

                        Text(AppConfig.developedBy)
                            .font(.system(size: 12))
                            .foregroundColor(Theme.textSecondary)
                            .padding(.bottom, 16)
                    }
                    .padding(.horizontal, 16)
                    .frame(minHeight: proxy.size.height, alignment: .top)
                }
            }
            .background(Theme.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
