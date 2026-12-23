import SwiftUI
import Combine

final class PlayerViewModel: ObservableObject {
    @Published var isExpanded: Bool = false
    let playerManager: PlayerManager

    init(playerManager: PlayerManager) {
        self.playerManager = playerManager
    }

    func toggleExpanded() {
        isExpanded = !isExpanded
    }
}
