import SwiftUI

@main
struct AuraRadioApp: App {
    @StateObject private var themeManager = ThemeManager()
    @StateObject private var repository = StationRepository()
    @StateObject private var localMusic = LocalMusicManager()
    @StateObject private var player = AudioPlayerManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(themeManager)
                .environmentObject(repository)
                .environmentObject(localMusic)
                .environmentObject(player)
                .onAppear {
                    player.attach(repository: repository, localMusicManager: localMusic)
                }
        }
    }
}
