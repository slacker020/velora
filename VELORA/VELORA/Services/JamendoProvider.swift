import Foundation

// Jamendo: бесплатный API для свободной музыки.
// client_id - бесплатная регистрация на https://www.jamendo.developers
class JamendoProvider: MusicProvider {
    var providerID: String { "jamendo" }
    var displayName: String { "Jamendo" }
    var requiresKey: Bool { true }
    var clientID: String = ""

    func search(query: String, limit: Int = 50) async throws -> [RemoteTrack] {
        guard !clientID.isEmpty else { return [] }
        let urlString = "https://api.jamendo.com/v3/tracks/?client_id=\(clientID)&namesearch=\(query.urlQueryEncoded)&format=json&limit=\(limit)&order=popularity_total"
        guard let url = URL(string: urlString) else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [] }
        guard let results = json["results"] as? [[String: Any]] else { return [] }
        return results.compactMap { item in
            guard let title = item["title"] as? String,
                  let artist = item["artist_name"] as? String,
                  let audioURL = item["audio"] as? String else { return nil }
            let identifier: String
            if let numericID = item["id"] as? Int {
                identifier = String(numericID)
            } else if let stringID = item["id"] as? String {
                identifier = stringID
            } else {
                identifier = UUID().uuidString
            }
            return RemoteTrack(
                id: identifier,
                title: title,
                artist: artist,
                album: item["album_name"] as? String ?? "",
                genre: (item["tags"] as? String) ?? "",
                duration: Double(item["duration"] as? Int ?? 0),
                coverURLString: item["image"] as? String,
                streamURLString: audioURL,
                providerID: providerID,
                quality: "Auto"
            )
        }
    }

    func downloadURL(for track: RemoteTrack) async throws -> URL? {
        guard let streamURLString = track.streamURLString, let url = URL(string: streamURLString) else { return nil }
        return url
    }
}
