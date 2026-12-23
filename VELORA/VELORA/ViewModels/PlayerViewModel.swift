import SwiftUI

@MainActor
@Observable
class PlayerViewModel {
    var playerManager: PlayerManager
    var isExpanded: Bool = false

    init(playerManager: PlayerManager) {
        self.playerManager = playerManager
    }

    func toggleExpanded() {
        isExpanded = !isExpanded
    }
}
