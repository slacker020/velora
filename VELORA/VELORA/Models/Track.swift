import SwiftData
import Foundation

@Model
final class Track {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String = ""
    var artist: String = ""
    var album: String = ""
    var genre: String = ""
    var duration: Double = 0
    var coverURLString: String? = nil
    var audioURLString: String? = nil
    var filePath: String? = nil
    var fileSizeMB: Double? = nil
    var quality: String = "Auto"
    var providerID: String = "local"
    var isDownloaded: Bool = false
    var isFavorite: Bool = false
    var playCount: Int = 0
    var dateAdded: Date = Date()
    var lyricsString: String? = nil
    @Relationship(inverse: \Playlist.tracks) var playlists: [Playlist] = []

    init() {}

    init(remote: RemoteTrack) {
        self.id = UUID()
        self.title = remote.title
        self.artist = remote.artist
        self.album = remote.album
        self.genre = remote.genre
        self.duration = remote.duration
        self.coverURLString = remote.coverURLString
        self.audioURLString = remote.streamURLString
        self.providerID = remote.providerID
        self.quality = remote.quality
        self.dateAdded = Date()
    }

    func localURL() -> URL? {
        guard let filePath else { return nil }
        return URL(fileURLWithPath: filePath)
    }

    func playableURL() -> URL? {
        if isDownloaded, let filePath, !filePath.isEmpty {
            return URL(fileURLWithPath: filePath)
        }
        guard let audioURLString, let url = URL(string: audioURLString) else { return nil }
        return url
    }
}
