import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject var playerManager: PlayerManager
    @EnvironmentObject var downloadManager: DownloadManager
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = HomeViewModel()
    @State private var showSettings = false

    private let moods = ["Спокойное", "Энергичное", "Расслабляющее"]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header

                if viewModel.isLoading {
                    HStack(spacing: 8) {
                        ProgressView()
                            .tint(.white)
                        Text("Загружаем подборки…")
                            .font(.footnote)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.orange)
                }

                if !viewModel.recentTracks.isEmpty {
                    sectionTitle("Недавно прослушанные")
                    ForEach(viewModel.recentTracks, id: \.id) { track in
                        trackRow(track)
                    }
                }

                sectionTitle("Рекомендации")
                if viewModel.recommendations.isEmpty && !viewModel.isLoading {
                    emptyHint("Пока нет рекомендаций. Выберите настроение ниже.")
                }
                ForEach(viewModel.recommendations) { track in
                    remoteRow(track)
                }

                sectionTitle("Популярная музыка")
                if viewModel.popularTracks.isEmpty && !viewModel.isLoading {
                    emptyHint("Пока нет популярных треков.")
                }
                ForEach(viewModel.popularTracks) { track in
                    remoteRow(track)
                }

                sectionTitle("Подборки по настроению")
                HStack(spacing: 8) {
                    ForEach(moods, id: \.self) { mood in
                        Button {
                            Task { await viewModel.load(mood: mood) }
                        } label: {
                            Text(mood)
                                .font(.footnote.weight(.semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .liquidGlass(cornerRadius: 14, tint: .white.opacity(0.08))
                        }
                        .buttonStyle(.plain)
                    }
                }

                if !viewModel.moodPlaylists.isEmpty {
                    sectionTitle("Плейлисты")
                    ForEach(viewModel.moodPlaylists, id: \.id) { playlist in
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
                }

                Spacer(minLength: 130)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .onAppear {
            Task { await viewModel.load(context: modelContext) }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(playerManager)
                .environmentObject(downloadManager)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Главная")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                Text("VELORA")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white.opacity(0.55))
            }
            Spacer()
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 42, height: 42)
                    .liquidGlass(cornerRadius: 21)
            }
            .buttonStyle(.plain)
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.headline.weight(.bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func emptyHint(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundColor(.white.opacity(0.6))
    }

    private func trackRow(_ track: Track) -> some View {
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
                playerManager.play(track: track, queue: viewModel.recentTracks)
            } label: {
                Image(systemName: "play.fill")
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .liquidGlass(cornerRadius: 20)
            }
            .buttonStyle(.plain)
        }
    }

    private func remoteRow(_ track: RemoteTrack) -> some View {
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
            if track.streamURLString != nil {
                Button {
                    playerManager.playRemote(remote: track)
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
}
