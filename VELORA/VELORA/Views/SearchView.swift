import SwiftUI
import SwiftData

struct SearchView: View {
    @EnvironmentObject var playerManager: PlayerManager
    @EnvironmentObject var downloadManager: DownloadManager
    @Environment(\.modelContext) var modelContext
    @StateObject private var viewModel = SearchViewModel()
    @State private var searchText: String = ""
    @State private var isSearching: Bool = false

    var body: some View {
        ZStack {
            playerManager.palette.background.ignoresSafeArea()
            RadialGradient(
                colors: [playerManager.palette.accent.opacity(0.3), Color.clear],
                gradientStyle: .init(center: .init(x: 0.5, y: 0.2), radius: 0.7)
            ).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    Text("Поиск")
                        .font(.title.bold())
                        .foregroundColor(.white)
                        .frame(alignment: .leading, maxWidth: .infinity)

                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.white.opacity(0.7))
                        TextField("Поиск", text: $searchText) {}
                            .foregroundColor(.white)
                            .onSubmit { if !searchText.isEmpty { Task { await viewModel.search(context: modelContext) } } }
                        if !searchText.isEmpty {
                            Button(action: { searchText = "" }) {
                                Image(systemName: "xmark")
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .padding(12)
                    .liquidGlass(cornerRadius: 16)
                    .frame(maxWidth: .infinity)

                    if let bestResult = viewModel.bestResult {
                        Text("Лучший результат")
                            .font(.headline.bold())
                            .foregroundColor(.white)

                        ZStack {
                            CoverArtView(urlString: bestResult.coverURLString, cornerRadius: 24, size: 320)
                                .frame(maxWidth: .infinity)
                            VStack(alignment: .leading, spacing: 8) {
                                Text(bestResult.title)
                                    .font(.title2.bold())
                                    .foregroundColor(.white)
                                Text(bestResult.artist)
                                    .font(.title3)
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                Button(action: { playerManager.playRemote(remote: bestResult) }) {
                                    Image(systemName: "play.fill")
                                        .foregroundColor(.white)
                                        .liquidGlass(cornerRadius: 24)
                                        .frame(width: 48, height: 48)
                                }
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity)
                        }

                        Button(action: {
                            Task { await downloadManager.download(track: bestResult, quality: .auto, context: modelContext) }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "arrow.down.circle.fill")
                                    .foregroundColor(.white)
                                Text("Скачать бесплатно")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                            .liquidGlass(cornerRadius: 16)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                        }
                    }

                    Text("Треки")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .frame(alignment: .leading, maxWidth: .infinity)

                    ForEach(viewModel.results, id: \.id) { track in
                        HStack(spacing: 12) {
                            CoverArtView(urlString: track.coverURLString, cornerRadius: 10, size: 48)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(track.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                Text(track.artist)
                                    .foregroundColor(.white.opacity(0.7))
                                    .lineLimit(1)
                            }
                            Spacer()
                            Button(action: {
                                Task { await downloadManager.download(track: track, quality: .auto, context: modelContext) }
                            }) {
                                Image(systemName: "arrow.down.circle")
                                    .foregroundColor(.white)
                                    .liquidGlass(cornerRadius: 20)
                                    .frame(width: 40, height: 40)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    if isSearching {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    }
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                    }
                }
                .padding()
            }
            .onAppear {
                searchText = "Mira"
                viewModel.query = "Mira"
                Task { await viewModel.search(context: modelContext) }
            }
        }
    }
}
