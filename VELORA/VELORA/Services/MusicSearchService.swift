import Foundation

@MainActor
class MusicSearchService {
    var providers: [MusicProvider] = []
    init() {
        providers = [
            InternetArchiveProvider(),
            SoundCloudProvider(),
            JamendoProvider(),
            MixcloudProvider()
        ]
    }

    func search(query: String, limit: Int = 50) async -> [RemoteTrack] {
        var all: [RemoteTrack] = []
        await withTaskGroup(of: Void.self) { group in
            for provider in providers {
                group.addTask {
                    do {
                        let results = try await provider.search(query: query, limit: limit)
                        all.append(contentsOf: results)
                    } catch { }
                }
            }
            await group.waitAll()
        }
        // Удаление дубликатов по id + title/artist
        var seen = Set<String>()
        return all.filter { track in
            let key = "\(track.id)|\(track.title)|\(track.artist)"
            if seen.contains(key) {
                return false
            }
            seen.insert(key)
            return true
        }
    }
}
