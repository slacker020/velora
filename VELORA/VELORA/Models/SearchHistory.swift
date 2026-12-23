import SwiftData
import Foundation

@Model
final class SearchHistory {
    @Attribute(.unique) var id: UUID = UUID()
    var query: String = ""
    var date: Date = Date()
    var resultsCount: Int = 0

    init(query: String, resultsCount: Int = 0) {
        self.id = UUID()
        self.query = query
        self.date = Date()
        self.resultsCount = resultsCount
    }
}

@Model
final class ListeningStats {
    @Attribute(.unique) var id: UUID = UUID()
    var totalPlays: Int = 0
    var totalListeningTimeSeconds: Double = 0
    var favoriteCount: Int = 0
    var downloadedCount: Int = 0
    var lastPlayedAt: Date? = nil

    init() {}
}
