import SwiftUI
import SwiftData

@main
struct VELORAApp: App {
    @StateObject private var playerManager = PlayerManager()
    @StateObject private var downloadManager = DownloadManager()
    @StateObject private var searchService = MusicSearchService()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(playerManager)
                .environmentObject(downloadManager)
                .environmentObject(searchService)
        }
        .modelContainer(for: [
            Track.self,
            Playlist.self,
            DownloadItem.self,
            SearchHistory.self,
            AppSettings.self,
            ListeningStats.self
        ])
    }
}
