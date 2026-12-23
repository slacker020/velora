import Foundation
import Combine

final class MusicSearchService: ObservableObject {
    private let providers: [MusicProvider]

    init() {
        providers = [
            InternetArchiveProvider(),
            SoundCloudProvider(),
            JamendoProvider(),
            MixcloudProvider()
        ]
    }

    func search(query: String, limit: Int = 50) async -> [RemoteTrack] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let collected = await withTaskGroup(of: [RemoteTrack].self) { group in
            for provider in providers {
                group.addTask {
                    (try? await provider.search(query: trimmed, limit: limit)) ?? []
                }
            }
            var all: [RemoteTrack] = []
            for await part in group {
                all.append(contentsOf: part)
            }
            return all
        }

        // Удаление дубликатов по id + title/artist
        var seen = Set<String>()
        return collected.filter { track in
            let key = "\(track.id)|\(track.title)|\(track.artist)"
            if seen.contains(key) {
                return false
            }
            seen.insert(key)
            return true
        }
    }
}
