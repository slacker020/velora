import Foundation

struct RemoteTrack: Identifiable, Hashable {
    let id: String
    var title: String
    var artist: String
    var album: String
    var genre: String
    var duration: Double
    var coverURLString: String?
    var streamURLString: String?
    var providerID: String
    var quality: String
    var fileSizeMB: Double?
    var lyricsString: String?

    init(id: String, title: String, artist: String, album: String = "", genre: String = "", duration: Double = 0, coverURLString: String? = nil, streamURLString: String? = nil, providerID: String = "", quality: String = "Auto", fileSizeMB: Double? = nil, lyricsString: String? = nil) {
        self.id = id
        self.title = title
        self.artist = artist
        self.album = album
        self.genre = genre
        self.duration = duration
        self.coverURLString = coverURLString
        self.streamURLString = streamURLString
        self.providerID = providerID
        self.quality = quality
        self.fileSizeMB = fileSizeMB
        self.lyricsString = lyricsString
    }
}

enum DownloadStatus: String, Codable {
    case idle
    case downloading
    case paused
    case completed
    case cancelled
    case failed
    case queued
}
