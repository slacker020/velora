import SwiftUI
import SwiftData

struct LibraryView: View {
    @EnvironmentObject var playerManager: PlayerManager
    @Environment(\.modelContext) var modelContext
    @StateObject private var viewModel = LibraryViewModel()
    @State private var segment: String = "Скачано"

    var body: some View {
        ZStack {
            playerManager.palette.background.ignoresSafeArea()
            RadialGradient(
                colors: [playerManager.palette.accent.opacity(0.3), Color.clear],
                gradientStyle: .init(center: .init(x: 0.5, y: 0.2), radius: 0.7)
            ).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    Text("Медиатека")
                        .font(.title.bold())
                        .foregroundColor(.white)
                        .frame(alignment: .leading, maxWidth: .infinity)

                    HStack {
                        Button(action: { segment = "Скачано" }) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(segment == "Скачано" ? .white : .white.opacity(0.6))
                                Text("Скачано")
                                    .fontWeight(segment == "Скачано" ? .bold : .medium)
                                    .foregroundColor(.white)
                            }
                            .liquidGlass(cornerRadius: 12, tint: segment == "Скачано" ? .white.opacity(0.15) : nil)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                        }
                        Button(action: { segment = "Плейлисты" }) {
                            HStack {
                                Image(systemName: "list.bulleted")
                                    .foregroundColor(segment == "Плейлисты" ? .white : .white.opacity(0.6))
                                Text("Плейлисты")
                                    .fontWeight(segment == "Плейлисты" ? .bold : .medium)
                                    .foregroundColor(.white)
                            }
                            .liquidGlass(cornerRadius: 12, tint: segment == "Плейлисты" ? .white.opacity(0.15) : nil)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    HStack {
                        Button(action: { if let track = viewModel.filteredTracks().first { playerManager.play(track: track) } }) {
                            HStack {
                                Image(systemName: "play.fill")
                                Text("Слушать")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                            .liquidGlass(cornerRadius: 12)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                        }
                        Button(action: {
                            if !viewModel.filteredTracks().isEmpty {
                                let shuffled = viewModel.filteredTracks().shuffled()
                                playerManager.setQueue(shuffled)
                                if let first = shuffled.first { playerManager.play(track: first, queue: shuffled) }
                            }
                        }) {
                            HStack {
                                Image(systemName: "shuffle")
                                Text("Перемешать")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                            .liquidGlass(cornerRadius: 12)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    if segment == "Скачано" {
                        ForEach(viewModel.filteredTracks(), id: \.id) { track in
                            HStack {
                                CoverArtView(urlString: track.coverURLString, cornerRadius: 10, size: 48)
                                VStack(alignment: .leading) {
                                    Text(track.title)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    Text(track.artist)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.white.opacity(0.7))
                                Button(action: {}) {
                                    Image(systemName: "ellipsis")
                                        .liquidGlass(cornerRadius: 20)
                                        .frame(width: 40, height: 40)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    } else {
                        ForEach(viewModel.playlists, id: \.id) { playlist in
                            HStack {
                                CoverArtView(urlString: playlist.coverURLString, cornerRadius: 10, size: 48)
                                VStack(alignment: .leading) {
                                    Text(playlist.name)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    Text("\(playlist.tracks.count) треков")
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding()
            }
            .onAppear {
                Task { await viewModel.load(context: modelContext) }
            }
        }
    }
}
