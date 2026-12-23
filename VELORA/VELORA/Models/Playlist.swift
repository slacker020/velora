import SwiftData
import Foundation

@Model
final class Playlist {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String = ""
    var summary: String = ""
    var coverURLString: String? = nil
    var createdAt: Date = Date()
    var isSmart: Bool = false
    @Relationship var tracks: [Track] = []

    init(name: String, summary: String = "") {
        self.id = UUID()
        self.name = name
        self.summary = summary
        self.createdAt = Date()
    }

    func sortedTracks() -> [Track] {
        tracks.sorted { $0.dateAdded > $1.dateAdded }
    }
}
