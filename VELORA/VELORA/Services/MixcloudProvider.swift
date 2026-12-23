import Foundation

// Mixcloud: публичный API без ключа.
// Поиск возвращает cloudcast (сеты), а не отдельные треки.
// Прямого stream_url в API нет - поэтому здесь только поиск,
// воспроизведение/загрузка - через SoundCloud/Jamendo/Archive.
class MixcloudProvider: MusicProvider {
    var providerID: String { "mixcloud" }
    var displayName: String { "Mixcloud" }
    var requiresKey: Bool { false }

    func search(query: String, limit: Int = 50) async throws -> [RemoteTrack] {
        guard let url = URL(string: "https://api.mixcloud.com/search/?q=\(query.addingPercentEncoding(with: .urlFullRange) ?? query)&format=json&type=cloudcast&sort=-popularity") else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [] }
        guard let dataArray = json["data"] as? [[String: Any]] else { return [] }
        return dataArray.compactMap { item in
            guard let name = item["name"] as? String,
                  let urlString = item["url"] as? String else { return nil }
            let pictures = item["pictures"] as? [String: Any]
            let cover = pictures?["large"] as? String
            let artist = (item["user"] as? [String: Any])?["username"] as? String ?? ""
            return RemoteTrack(
                id: urlString,
                title: name,
                artist: artist,
                album: "",
                duration: Double(item["audio_length"] as? Int ?? 0),
                coverURLString: cover,
                streamURLString: nil,
                providerID: providerID,
                quality: "Auto"
            )
        }
    }

    func downloadURL(for track: RemoteTrack) async throws -> URL? {
        // Mixcloud не отдаёт прямой stream_url в публичном API.
        return nil
    }
}
