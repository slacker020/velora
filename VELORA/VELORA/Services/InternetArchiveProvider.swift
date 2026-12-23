import Foundation

// Internet Archive: публичный поиск без ключа.
// Поиск API может возвращать 404 при нестабильности сервиса;
// в таком случае возвращаем пустой массив, а не заглушки.
class InternetArchiveProvider: MusicProvider {
    var providerID: String { "archive" }
    var displayName: String { "Internet Archive" }
    var requiresKey: Bool { false }

    func search(query: String, limit: Int = 50) async throws -> [RemoteTrack] {
        let urlString = "https://archive.org/search/api?q=\(query.addingPercentEncoding(with: .urlFullRange) ?? query)&rows=\(limit)&output=json&fl=identifier,title,creator,description,format,dates,mediatype"
        guard let url = URL(string: urlString) else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [] }
        guard let results = json["results"] as? [[String: Any]] else { return [] }
        return results.compactMap { item in
            guard let identifier = item["identifier"] as? String,
                  let title = item["title"] as? String else { return nil }
            let creator = (item["creator"] as? [String])?.first ?? ""
            return RemoteTrack(
                id: identifier,
                title: title,
                artist: creator,
                album: "",
                duration: 0,
                coverURLString: "https://archive.org/download/\(identifier)/\(identifier).jpg",
                streamURLString: "https://archive.org/download/\(identifier)/\(identifier).mp3",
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
