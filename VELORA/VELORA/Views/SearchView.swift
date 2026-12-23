import SwiftUI
import SwiftData

struct SearchView: View {
    @EnvironmentObject var playerManager: PlayerManager
    @EnvironmentObject var downloadManager: DownloadManager
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = SearchViewModel()
    @State private var searchText: String = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Поиск")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.white.opacity(0.7))
                    TextField("Поиск", text: $searchText)
                        .foregroundColor(.white)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .submitLabel(.search)
                        .onSubmit {
                            startSearch()
                        }
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(12)
                .liquidGlass(cornerRadius: 16)
                .frame(maxWidth: .infinity)

                if viewModel.isSearching {
                    HStack(spacing: 8) {
                        ProgressView()
                            .tint(.white)
                        Text("Ищем по провайдерам…")
                            .font(.footnote)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.orange)
                }

                if let bestResult = viewModel.bestResult {
                    Text("Лучший результат")
                        .font(.headline.weight(.bold))
                        .foregroundColor(.white)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 14) {
                            CoverArtView(urlString: bestResult.coverURLString, cornerRadius: 18, size: 96)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(bestResult.title)
                                    .font(.title3.bold())
                                    .foregroundColor(.white)
                                    .lineLimit(2)
                                Text(bestResult.artist)
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.75))
                                    .lineLimit(1)
                                Text(bestResult.providerID)
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            Spacer(minLength: 0)
                        }

                        HStack(spacing: 10) {
                            if bestResult.streamURLString != nil {
                                Button {
                                    playerManager.playRemote(remote: bestResult, queue: viewModel.results)
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "play.fill")
                                        Text("Слушать")
                                    }
                                    .font(.footnote.weight(.bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 11)
                                    .liquidGlass(cornerRadius: 14)
                                }
                                .buttonStyle(.plain)
                            }

                            Button {
                                Task {
                                    await downloadManager.download(track: bestResult, quality: .auto, context: modelContext)
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "arrow.down.circle.fill")
                                    Text("Скачать бесплатно")
                                }
                                .font(.footnote.weight(.bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .liquidGlass(cornerRadius: 14, tint: .white.opacity(0.08))
                            }
                            .buttonStyle(.plain)
                            .disabled(bestResult.streamURLString == nil)
                            .opacity(bestResult.streamURLString == nil ? 0.45 : 1)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .liquidGlass(cornerRadius: 22)
                }

                if !viewModel.results.isEmpty {
                    Text("Треки")
                        .font(.headline.weight(.bold))
                        .foregroundColor(.white)
                }

                ForEach(viewModel.results) { track in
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
                        Spacer(minLength: 0)
                        if track.streamURLString != nil {
                            Button {
                                playerManager.playRemote(remote: track, queue: viewModel.results)
                            } label: {
                                Image(systemName: "play.fill")
                                    .foregroundColor(.white)
                                    .frame(width: 40, height: 40)
                                    .liquidGlass(cornerRadius: 20)
                            }
                            .buttonStyle(.plain)
                        }
                        downloadButton(for: track)
                    }
                }

                Spacer(minLength: 130)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .onAppear {
            viewModel.loadHistory(context: modelContext)
            if searchText.isEmpty && viewModel.results.isEmpty {
                searchText = "Mira"
                startSearch()
            }
        }
    }

    @ViewBuilder
    private func downloadButton(for track: RemoteTrack) -> some View {
        let item = downloadManager.downloads.first(where: { $0.audioURLString == track.streamURLString })
        if let item {
            switch item.status {
            case .completed:
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .frame(width: 40, height: 40)
            case .downloading, .queued:
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 3)
                    Circle()
                        .trim(from: 0, to: CGFloat(max(0.05, min(1, item.progress))))
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                .frame(width: 24, height: 24)
                .frame(width: 40, height: 40)
            case .paused:
                Button {
                    downloadManager.resumeDownload(item: item)
                } label: {
                    Image(systemName: "play.circle")
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .liquidGlass(cornerRadius: 20)
                }
                .buttonStyle(.plain)
            case .failed, .cancelled, .idle:
                Button {
                    startDownload(track)
                } label: {
                    Image(systemName: "arrow.down.circle")
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .liquidGlass(cornerRadius: 20)
                }
                .buttonStyle(.plain)
            }
        } else {
            Button {
                startDownload(track)
            } label: {
                Image(systemName: "arrow.down.circle")
                    .foregroundColor(track.streamURLString == nil ? .white.opacity(0.35) : .white)
                    .frame(width: 40, height: 40)
                    .liquidGlass(cornerRadius: 20)
            }
            .buttonStyle(.plain)
            .disabled(track.streamURLString == nil)
        }
    }

    private func startSearch() {
        viewModel.query = searchText
        Task { await viewModel.search(context: modelContext) }
    }

    private func startDownload(_ track: RemoteTrack) {
        Task {
            await downloadManager.download(track: track, quality: .auto, context: modelContext)
        }
    }
}
