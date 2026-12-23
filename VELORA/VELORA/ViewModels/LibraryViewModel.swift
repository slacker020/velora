import SwiftUI
import SwiftData

@MainActor
@Observable
class LibraryViewModel {
    var downloadedTracks: [Track] = []
    var favorites: [Track] = []
    var playlists: [Playlist] = []
    var albums: [String: [Track]] = [:]
    var artists: [String: [Track]] = [:]
    var searchText: String = ""
    var sortOption: String = "recent"
    var isLoading: Bool = false

    func load(context: ModelContext) async {
        isLoading = true
        defer { isLoading = false }
        do {
            downloadedTracks = try context.fetch(FetchDescriptor<Track>(predicate: NSPredicate(format: "isDownloaded == true"), sortBy: [SortDescriptor(\Track.dateAdded, order: .reverse)]))
            favorites = try context.fetch(FetchDescriptor<Track>(predicate: NSPredicate(format: "isFavorite == true"), sortBy: [SortDescriptor(\Track.dateAdded, order: .reverse)]))
            playlists = try context.fetch(FetchDescriptor<Playlist>(sortBy: [SortDescriptor(\Playlist.createdAt, order: .reverse)]))
            groupByAlbum()
            groupByArtist()
        } catch { }
    }

    func groupByAlbum() {
        albums = Dictionary(grouping: downloadedTracks) { $0.album }.mapValues { $0 }
        artists = Dictionary(grouping: downloadedTracks) { $0.artist }.mapValues { $0 }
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
