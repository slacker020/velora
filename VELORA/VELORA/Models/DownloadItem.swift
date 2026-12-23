import SwiftData
import Foundation

@MainActor
@Model
final class DownloadItem {
    @PrimaryKey var id: UUID = UUID()
    var trackID: String = ""
    var title: String = ""
    var artist: String = ""
    var audioURLString: String = ""
    var coverURLString: String? = nil
    var duration: Double = 0
    var quality: String = "Auto"
    var providerID: String = ""
    var statusRaw: String = DownloadStatus.idle.rawValue
    var progress: Double = 0
    var totalBytes: Int64 = 0
    var receivedBytes: Int64 = 0
    var filePath: String? = nil
    var errorMessage: String? = nil
    var createdAt: Date = Date()
    var resumeDataData: Data? = nil

    var status: DownloadStatus {
        get { DownloadStatus(rawValue: statusRaw) ?? .idle }
        set { statusRaw = newValue.rawValue }
    }

    init(track: RemoteTrack, quality: String) {
        self.id = UUID()
        self.trackID = track.id
        self.title = track.title
        self.artist = track.artist
        self.audioURLString = track.streamURLString ?? ""
        self.coverURLString = track.coverURLString
        self.duration = track.duration
        self.quality = quality
        self.providerID = track.providerID
        self.createdAt = Date()
    }
}
