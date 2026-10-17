import SwiftUI

struct MainTabView: View {
    @State private var selection: Tab = .radio

    private enum Tab: Hashable {
        case radio
        case videos
        case news
        case donation
        case about
    }

    var body: some View {
        TabView(selection: $selection) {
            RadioView()
                .tabItem {
                    Label("Rádio", systemImage: "dot.radiowaves.left.and.right")
                }
                .tag(Tab.radio)

            VideosView()
                .tabItem {
                    Label("Vídeos", systemImage: "play.rectangle")
                }
                .tag(Tab.videos)

            NewsView()
                .tabItem {
                    Label("Notícias", systemImage: "newspaper")
                }
                .tag(Tab.news)

            DonationView()
                .tabItem {
                    Label("Apoie", systemImage: "heart")
                }
                .tag(Tab.donation)

            AboutView()
                .tabItem {
                    Label("Quem Somos", systemImage: "info.circle")
                }
                .tag(Tab.about)
        }
        .tint(Theme.primary)
    }
}
