import SwiftUI
import SwiftData
import Combine

final class HomeViewModel: ObservableObject {
    @Published var recentTracks: [Track] = []
    @Published var recommendations: [RemoteTrack] = []
    @Published var popularTracks: [RemoteTrack] = []
    @Published var moodPlaylists: [Playlist] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let service = MusicSearchService()

    func load(context: ModelContext) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let descriptor = FetchDescriptor<Track>(
                predicate: #Predicate<Track> { $0.playCount > 0 },
                sortBy: [SortDescriptor(\Track.dateAdded, order: .reverse)]
            )
            recentTracks = try context.fetch(descriptor)
            moodPlaylists = try context.fetch(
                FetchDescriptor<Playlist>(sortBy: [SortDescriptor(\Playlist.createdAt, order: .reverse)])
            )
        } catch {
            errorMessage = "Не удалось загрузить недавние треки: \(error.localizedDescription)"
        }
        // Рекомендации: реальный поиск по провайдерам, без фиктивных данных
        recommendations = await service.search(query: "lofi", limit: 10)
        popularTracks = await service.search(query: "popular", limit: 10)
    }

    func load(mood: String) async {
        let query: String
        switch mood {
        case "Энергичное":
            query = "rock"
        case "Расслабляющее":
            query = "chill"
        default:
            query = "ambient"
        }
        isLoading = true
        recommendations = await service.search(query: query, limit: 10)
        isLoading = false
    }

    func favoritePlaylists(context: ModelContext) async -> [Playlist] {
        do {
            let descriptor = FetchDescriptor<Playlist>(
                predicate: #Predicate<Playlist> { $0.isSmart == false },
                sortBy: [SortDescriptor(\Playlist.createdAt, order: .reverse)]
            )
            return try context.fetch(descriptor)
        } catch {
            return []
        }
    }
}
