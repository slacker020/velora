import SwiftUI
import SwiftData
import Combine

final class LibraryViewModel: ObservableObject {
    @Published var downloadedTracks: [Track] = []
    @Published var favorites: [Track] = []
    @Published var playlists: [Playlist] = []
    @Published var albums: [String: [Track]] = [:]
    @Published var artists: [String: [Track]] = [:]
    @Published var searchText: String = ""
    @Published var sortOption: String = "recent"
    @Published var isLoading: Bool = false

    func load(context: ModelContext) async {
        isLoading = true
        defer { isLoading = false }
        do {
            downloadedTracks = try context.fetch(
                FetchDescriptor<Track>(
                    predicate: #Predicate<Track> { $0.isDownloaded == true },
                    sortBy: [SortDescriptor(\Track.dateAdded, order: .reverse)]
                )
            )
            favorites = try context.fetch(
                FetchDescriptor<Track>(
                    predicate: #Predicate<Track> { $0.isFavorite == true },
                    sortBy: [SortDescriptor(\Track.dateAdded, order: .reverse)]
                )
            )
            playlists = try context.fetch(
                FetchDescriptor<Playlist>(sortBy: [SortDescriptor(\Playlist.createdAt, order: .reverse)])
            )
            groupByAlbum()
        } catch { }
    }

    func groupByAlbum() {
        albums = Dictionary(grouping: downloadedTracks) { $0.album.isEmpty ? "Без альбома" : $0.album }
        artists = Dictionary(grouping: downloadedTracks) { $0.artist.isEmpty ? "Неизвестный исполнитель" : $0.artist }
    }

    func sortedTracks() -> [Track] {
        if sortOption == "title" {
            return downloadedTracks.sorted { $0.title < $1.title }
        }
        return downloadedTracks.sorted { $0.dateAdded > $1.dateAdded }
    }

    func filteredTracks() -> [Track] {
        if searchText.isEmpty {
            return sortedTracks()
        }
        return sortedTracks().filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.artist.localizedCaseInsensitiveContains(searchText) ||
            $0.album.localizedCaseInsensitiveContains(searchText)
        }
    }
}
