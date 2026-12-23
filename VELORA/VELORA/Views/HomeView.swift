import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject var playerManager: PlayerManager
    @Environment(\.modelContext) var modelContext
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        ZStack {
            playerManager.palette.background.ignoresSafeArea()
            RadialGradient(
                colors: [playerManager.palette.accent.opacity(0.3), Color.clear],
                gradientStyle: .init(center: .init(x: 0.5, y: 0.2), radius: 0.7)
            ).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    Text("Главная")
                        .font(.title.bold())
                        .foregroundColor(.white)
                        .frame(alignment: .leading, maxWidth: .infinity)

                    if viewModel.isLoading {
                        ProgressView()
                    }

                    Text("Недавно прослушанные")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .frame(alignment: .leading, maxWidth: .infinity)
                    ForEach(viewModel.recentTracks, id: \.id) { track in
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
                            Button(action: { playerManager.play(track: track) }) {
                                Image(systemName: "play.fill")
                                    .liquidGlass(cornerRadius: 20)
                                    .frame(width: 40, height: 40)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Text("Рекомендации")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .frame(alignment: .leading, maxWidth: .infinity)
                    ForEach(viewModel.recommendations, id: \.id) { track in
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
                            Button(action: { playerManager.playRemote(remote: track) }) {
                                Image(systemName: "play.fill")
                                    .liquidGlass(cornerRadius: 20)
                                    .frame(width: 40, height: 40)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Text("Популярная музыка")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .frame(alignment: .leading, maxWidth: .infinity)
                    ForEach(viewModel.popularTracks, id: \.id) { track in
                        HStack {
                            CoverArtView(urlString: track.coverURLString, cornerRadius: 10, size: 48)
                            VStack(alignment: .leading) {
                                Text(track.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                Text(track.artist)
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Text("Новинки и подборки по настроению")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .frame(alignment: .leading, maxWidth: .infinity)
                    HStack {
                        ForEach(["Спокойное", "Энергичное", "Расслабляющее"], id: \.self) { mood in
                            Button(action: {
                                Task { await viewModel.load(context: modelContext) }
                            }) {
                                Text(mood)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .liquidGlass(cornerRadius: 12)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                            }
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
