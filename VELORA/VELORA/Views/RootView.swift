import SwiftUI

struct RootView: View {
    @State private var selectedTab: String = "home"
    @State private var isPlayerExpanded: Bool = false
    @EnvironmentObject var playerManager: PlayerManager
    @EnvironmentObject var downloadManager: DownloadManager

    var body: some View {
        ZStack {
            playerManager.palette.background.ignoresSafeArea()
            RadialGradient(
                colors: [playerManager.palette.accent.opacity(0.32), Color.clear],
                center: UnitPoint(x: 0.5, y: 0.08),
                startRadius: 0,
                endRadius: 420
            )
            .ignoresSafeArea()

            Group {
                switch selectedTab {
                case "search":
                    SearchView()
                case "library":
                    LibraryView()
                default:
                    HomeView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 10) {
                Spacer()
                if playerManager.currentTrack != nil {
                    MiniPlayerView()
                        .padding(.horizontal, 16)
                        .onTapGesture {
                            isPlayerExpanded = true
                        }
                        .transition(.opacity)
                }
                FloatingTabBar(selectedTab: $selectedTab)
            }
            .padding(.bottom, 6)

            if isPlayerExpanded {
                PlayerView(isPlayerExpanded: $isPlayerExpanded)
                    .transition(.move(edge: .bottom))
                    .zIndex(10)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.9), value: isPlayerExpanded)
        .animation(.easeInOut(duration: 0.2), value: playerManager.currentTrack?.id)
        .preferredColorScheme(.dark)
    }
}

struct FloatingTabBar: View {
    @Binding var selectedTab: String

    var body: some View {
        HStack(spacing: 4) {
            TabItem(icon: "house.fill", label: "Главная", isSelected: selectedTab == "home") {
                selectedTab = "home"
            }
            TabItem(icon: "magnifyingglass", label: "Поиск", isSelected: selectedTab == "search") {
                selectedTab = "search"
            }
            TabItem(icon: "waveform", label: "Медиатека", isSelected: selectedTab == "library") {
                selectedTab = "library"
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .liquidGlass(cornerRadius: 28)
    }

    struct TabItem: View {
        let icon: String
        let label: String
        let isSelected: Bool
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                VStack(spacing: 4) {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                    Text(label)
                        .font(.caption2)
                        .fontWeight(isSelected ? .bold : .medium)
                        .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .liquidGlass(cornerRadius: 20, tint: isSelected ? .white.opacity(0.18) : nil)
            }
            .buttonStyle(.plain)
        }
    }
}
