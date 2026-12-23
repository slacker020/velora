import SwiftUI
import SwiftData
import Combine

final class SearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var results: [RemoteTrack] = []
    @Published var bestResult: RemoteTrack?
    @Published var history: [SearchHistory] = []
    @Published var isLoading: Bool = false
    @Published var isSearching: Bool = false
    @Published var errorMessage: String?

    private let service = MusicSearchService()

    func loadHistory(context: ModelContext) {
        history = (try? context.fetch(
            FetchDescriptor<SearchHistory>(sortBy: [SortDescriptor(\SearchHistory.date, order: .reverse)])
        )) ?? []
    }

    func search(context: ModelContext) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            results = []
            bestResult = nil
            errorMessage = nil
            return
        }
        isSearching = true
        errorMessage = nil
        defer { isSearching = false }
        results = await service.search(query: trimmed, limit: 50)
        bestResult = results.first
        if results.isEmpty {
            errorMessage = "Ничего не найдено."
        }
        let historyItem = SearchHistory(query: trimmed, resultsCount: results.count)
        context.insert(historyItem)
        try? context.save()
        loadHistory(context: context)
    }

    func suggestions(context: ModelContext) -> [String] {
        history.map { $0.query }
    }
}
