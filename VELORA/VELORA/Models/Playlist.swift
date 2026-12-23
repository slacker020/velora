import SwiftData
import Foundation

@MainActor
@Model
final class Playlist {
    @PrimaryKey var id: UUID = UUID()
    var name: String = ""
    var description: String = ""
    var coverURLString: String? = nil
    var createdAt: Date = Date()
    var isSmart: Bool = false
    @Relationship(to: Track.self, inverse: #_Track.playlists) var tracks: [Track] = []

    init(name: String, description: String = "") {
        self.id = UUID()
        self.name = name
        self.description = description
        self.createdAt = Date()
    }

    func sortedTracks() -> [Track] {
        tracks.sorted { $0.dateAdded > $1.dateAdded }
    }
}
