import SwiftUI
import SwiftData

@MainActor
@Observable
class SearchViewModel {
    var query: String = ""
    var results: [RemoteTrack] = []
    var bestResult: RemoteTrack?
    var history: [SearchHistory] = []
    var isLoading: Bool = false
    var isSearching: Bool = false
    var errorMessage: String?

    func search(context: ModelContext) async {
        isSearching = true
        defer { isSearching = false }
        let service = MusicSearchService()
        results = await service.search(query: query, limit: 50)
        bestResult = results.first
        let historyItem = SearchHistory(query: query, resultsCount: results.count)
        context.insert(historyItem)
        try? context.save()
        history = try? context.fetch(FetchDescriptor<SearchHistory>(sortBy: [SortDescriptor(\SearchHistory.date, order: .reverse)])) ?? []
    }

    func suggestions(context: ModelContext) -> [String] {
        history.map { $0.query }
    }
}
