import SwiftUI

@main
struct RadioFamiliaCatolicaApp: App {
    @StateObject private var player = RadioPlayer.shared

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(player)
                .tint(Theme.primary)
        }
    }
}
