import SwiftUI
import SwiftData

struct LibraryView: View {
    @EnvironmentObject var playerManager: PlayerManager
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = LibraryViewModel()
    @State private var segment: String = "Скачано"

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Медиатека")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)

                HStack(spacing: 8) {
                    segmentButton(title: "Скачано", icon: "checkmark.circle.fill", value: "Скачано")
                    segmentButton(title: "Плейлисты", icon: "list.bullet", value: "Плейлисты")
                    segmentButton(title: "Избранное", icon: "heart.fill", value: "Избранное")
                }

                HStack(spacing: 8) {
                    Button {
                        let tracks = viewModel.filteredTracks()
                        if let first = tracks.first {
                            playerManager.play(track: first, queue: tracks)
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "play.fill")
                            Text("Слушать")
                        }
                        .font(.footnote.weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .liquidGlass(cornerRadius: 14)
                    }
                    .buttonStyle(.plain)

                    Button {
                        let tracks = viewModel.filteredTracks().shuffled()
                        if let first = tracks.first {
                            playerManager.play(track: first, queue: tracks)
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "shuffle")
                            Text("Перемешать")
                        }
                        .font(.footnote.weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .liquidGlass(cornerRadius: 14)
                    }
                    .buttonStyle(.plain)
                }

                if segment == "Плейлисты" {
                    if viewModel.playlists.isEmpty {
                        emptyState("Пока нет плейлистов")
                    }
                    ForEach(viewModel.playlists, id: \.id) { playlist in
                        HStack(spacing: 12) {
                            CoverArtView(urlString: playlist.coverURLString, cornerRadius: 10, size: 48)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(playlist.name)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                Text("\(playlist.tracks.count) треков")
                                    .font(.footnote)
                                    .foregroundColor(.white.opacity(0.65))
                            }
                            Spacer()
                        }
                    }
                } else {
                    let tracks = segment == "Избранное" ? viewModel.favorites : viewModel.filteredTracks()
                    if tracks.isEmpty {
                        emptyState(segment == "Избранное" ? "Пока нет избранных треков" : "Пока нет скачанных треков. Найдите музыку во вкладке «Поиск» и скачайте её.")
                    }
                    ForEach(tracks, id: \.id) { track in
                        HStack(spacing: 12) {
                            CoverArtView(urlString: track.coverURLString, cornerRadius: 10, size: 48)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(track.title)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                Text(track.artist)
                                    .font(.footnote)
                                    .foregroundColor(.white.opacity(0.65))
                                    .lineLimit(1)
                            }
                            Spacer()
                            Button {
                                playerManager.play(track: track, queue: tracks)
                            } label: {
                                Image(systemName: "play.fill")
                                    .foregroundColor(.white)
                                    .frame(width: 40, height: 40)
                                    .liquidGlass(cornerRadius: 20)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Spacer(minLength: 130)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .onAppear {
            Task { await viewModel.load(context: modelContext) }
        }
    }

    private func segmentButton(title: String, icon: String, value: String) -> some View {
        Button {
            segment = value
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                Text(title)
                    .lineLimit(1)
            }
            .font(.footnote.weight(segment == value ? .bold : .medium))
            .foregroundColor(segment == value ? .white : .white.opacity(0.7))
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .liquidGlass(cornerRadius: 14, tint: segment == value ? .white.opacity(0.16) : nil)
        }
        .buttonStyle(.plain)
    }

    private func emptyState(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundColor(.white.opacity(0.6))
            .padding(.vertical, 8)
    }
}
