import Foundation

// Internet Archive: публичный поиск без ключа.
// Поиск API может возвращать 404 при нестабильности сервиса;
// в таком случае возвращаем пустой массив, а не заглушки.
class InternetArchiveProvider: MusicProvider {
    var providerID: String { "archive" }
    var displayName: String { "Internet Archive" }
    var requiresKey: Bool { false }

    func search(query: String, limit: Int = 50) async throws -> [RemoteTrack] {
        let urlString = "https://archive.org/advancedsearch.php?q=\(query.urlQueryEncoded)&fl[]=identifier&fl[]=title&fl[]=creator&rows=\(limit)&page=1&output=json"
        guard let url = URL(string: urlString) else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [] }
        guard let response = json["response"] as? [String: Any],
              let results = response["docs"] as? [[String: Any]] else { return [] }
        return results.compactMap { item in
            guard let identifier = item["identifier"] as? String,
                  let title = item["title"] as? String else { return nil }
            let creator: String
            if let list = item["creator"] as? [String] {
                creator = list.first ?? ""
            } else {
                creator = item["creator"] as? String ?? ""
            }
            return RemoteTrack(
                id: identifier,
                title: title,
                artist: creator,
                album: "",
                duration: 0,
                coverURLString: "https://archive.org/services/img/\(identifier)",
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
