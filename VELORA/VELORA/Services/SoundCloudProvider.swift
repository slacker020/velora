import Foundation

// SoundCloud: публичный API v2.
// client_id нужен из SoundCloud Developers. Без ключа поиск вернёт пусто,
// а не заглушку - это честное поведение.
class SoundCloudProvider: MusicProvider {
    var providerID: String { "soundcloud" }
    var displayName: String { "SoundCloud" }
    var requiresKey: Bool { true }
    var clientID: String = ""

    func search(query: String, limit: Int = 50) async throws -> [RemoteTrack] {
        guard !clientID.isEmpty else {
            return []
        }
        guard let url = URL(string: "https://api-v2.soundcloud.com/search?q=\(query.urlQueryEncoded)&client_id=\(clientID)&limit=\(limit)&type=track") else {
            return []
        }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [] }
        guard let tracks = json["tracks"] as? [[String: Any]] else { return [] }
        var results: [RemoteTrack] = []
        for track in tracks {
            guard let title = track["title"] as? String,
                  let artist = (track["user"] as? [String: Any])?["username"] as? String,
                  let id = track["id"] as? Int else { continue }
            let cover = track["artwork_url"] as? String
            let duration = (track["duration"] as? Int) ?? 0
            let album = track["album"] as? String ?? ""
            results.append(RemoteTrack(
                id: String(id),
                title: title,
                artist: artist,
                album: album,
                duration: Double(duration),
                coverURLString: cover,
                streamURLString: nil,
                providerID: providerID,
                quality: "Auto"
            ))
        }
        // Stream URL для каждого трека требует отдельный запрос /streams
        for i in results.indices {
            if let streamURL = try? await downloadURL(for: results[i]) {
                results[i].streamURLString = streamURL.absoluteString
            }
        }
        return results
    }

    func downloadURL(for track: RemoteTrack) async throws -> URL? {
        guard !clientID.isEmpty else { return nil }
        guard let url = URL(string: "https://api-v2.soundcloud.com/tracks/\(track.id)/streams?client_id=\(clientID)") else { return nil }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        guard let streamURLString = json["stream_url"] as? String, !streamURLString.isEmpty else { return nil }
        if streamURLString.contains("?") {
            return URL(string: "\(streamURLString)&client_id=\(clientID)")
        }
        return URL(string: "\(streamURLString)?client_id=\(clientID)")
    }

    func searchArtist(query: String, limit: Int = 20) async throws -> [RemoteTrack] {
        return try await search(query: query, limit: limit)
    }
}
