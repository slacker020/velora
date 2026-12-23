import SwiftUI

struct RootView: View {
    @State private var selectedTab: String = "home"
    @State private var isPlayerExpanded: Bool = false
    @EnvironmentObject var playerManager: PlayerManager
    @EnvironmentObject var downloadManager: DownloadManager

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                HomeView()
                    .tabItem(label: "Главная", symbol: "house.fill", selected: selectedTab == "home")
                SearchView()
                    .tabItem(label: "Поиск", symbol: "magnifyingglass", selected: selectedTab == "search")
                LibraryView()
                    .tabItem(label: "Медиатека", symbol: "waveform", selected: selectedTab == "library")
            }
            .veloraAdaptiveBackground(palette: playerManager.palette)
            .toolbarVisibility(.tabBar, shows: false)

            // Плавучая стеклянная навигация по макету
            FloatingTabBar(selectedTab: $selectedTab) {
                selectedTab = $0
            }
            .frame(maxHeight: 76)

            if playerManager.currentTrack != nil {
                MiniPlayerView()
                    .offset(y: -80)
                    .onTapGesture {
                        isPlayerExpanded = true
                    }
                    .transition(.asymmetric(insertion: .opacity, removal: .opacity))
            }

            if isPlayerExpanded {
                PlayerView(isPlayerExpanded: $isPlayerExpanded)
                    .transition(.opacity)
            }
        }
    }
}

struct FloatingTabBar: View {
    @Binding var selectedTab: String
    let onSelect: (String) -> Void

    var body: some View {
        HStack {
            TabItem(icon: "house.fill", label: "Главная", isSelected: selectedTab == "home") {
                onSelect("home")
            }
            TabItem(icon: "magnifyingglass", label: "Поиск", isSelected: selectedTab == "search") {
                onSelect("search")
            }
            TabItem(icon: "waveform", label: "Медиатека", isSelected: selectedTab == "library") {
                onSelect("library")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .liquidGlass(cornerRadius: 20)
        .frame(alignment: .center)
    }

    struct TabItem: View {
        let icon: String
        let label: String
        let isSelected: Bool
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                VStack {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                    Text(label)
                        .font(.caption)
                        .fontWeight(isSelected ? .bold : .medium)
                        .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .liquidGlass(cornerRadius: 12, tint: isSelected ? .white.opacity(0.15) : nil)
            }
        }
    }
}
