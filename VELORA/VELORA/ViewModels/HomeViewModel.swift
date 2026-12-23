import SwiftUI
import SwiftData

@MainActor
@Observable
class HomeViewModel {
    @Environment(\.scenePhase) var scenePhase
    var recentTracks: [Track] = []
    var recommendations: [RemoteTrack] = []
    var popularTracks: [RemoteTrack] = []
    var moodPlaylists: [Playlist] = []
    var isLoading: Bool = false
    var errorMessage: String?

    func load(context: ModelContext) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let descriptor = FetchDescriptor<Track>(predicate: NSPredicate(format: "playCount > 0"), sortBy: [SortDescriptor(\Track.dateAdded, order: .reverse)])
            recentTracks = try context.fetch(descriptor)
        } catch {
            errorMessage = "Не удалось загрузить недавние треки: \(error.localizedDescription)"
        }
        // Рекомендации: популярные запросы по настроению, без фиктивных данных
        let service = MusicSearchService()
        recommendations = await service.search(query: "lofi", limit: 10)
        popularTracks = await service.search(query: "popular", limit: 10)
    }

    func favoritePlaylists(context: ModelContext) async -> [Playlist] {
        do {
            let descriptor = FetchDescriptor<Playlist>(predicate: NSPredicate(format: "isSmart == false"), sortBy: [SortDescriptor(\Playlist.createdAt, order: .reverse)])
            return try context.fetch(descriptor)
        } catch {
            return []
        }
    }
}
