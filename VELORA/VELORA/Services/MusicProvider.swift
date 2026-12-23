import Foundation

protocol MusicProvider {
    var providerID: String { get }
    var displayName: String { get }
    var requiresKey: Bool { get }
    func search(query: String, limit: Int) async throws -> [RemoteTrack]
    func downloadURL(for track: RemoteTrack) async throws -> URL?
}

extension String {
    var urlQueryEncoded: String {
        let allowed = CharacterSet.urlQueryAllowed.subtracting(CharacterSet(charactersIn: "&+="))
        return addingPercentEncoding(withAllowedCharacters: allowed) ?? self
    }
}
