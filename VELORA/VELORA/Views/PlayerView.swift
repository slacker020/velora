import SwiftUI
import Foundation

struct PlayerView: View {
    @EnvironmentObject var playerManager: PlayerManager
    @EnvironmentObject var downloadManager: DownloadManager
    @Binding var isPlayerExpanded: Bool

    var body: some View {
        ZStack {
            playerManager.palette.background.ignoresSafeArea()
            RadialGradient(
                colors: [playerManager.palette.accent.opacity(0.4), Color.clear],
                center: UnitPoint(x: 0.5, y: 0.25),
                startRadius: 0,
                endRadius: 420
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                HStack {
                    Button {
                        isPlayerExpanded = false
                    } label: {
                        Image(systemName: "chevron.down")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(width: 42, height: 42)
                            .liquidGlass(cornerRadius: 21)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    Text("Сейчас играет")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Button {
                        playerManager.toggleShuffle()
                    } label: {
                        Image(systemName: "shuffle")
                            .font(.headline)
                            .foregroundColor(playerManager.isShuffled ? .white : .white.opacity(0.5))
                            .frame(width: 42, height: 42)
                            .liquidGlass(cornerRadius: 21)
                    }
                    .buttonStyle(.plain)
                }

                Spacer(minLength: 0)

                if let track = playerManager.currentTrack {
                    CoverArtView(urlString: track.coverURLString, cornerRadius: 26, size: 290)
                        .shadow(color: .black.opacity(0.35), radius: 24, x: 0, y: 14)
                        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: track.id)

                    VStack(spacing: 6) {
                        Text(track.title)
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                        Text(track.artist)
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 8)

                    VStack(spacing: 4) {
                        Slider(
                            value: Binding(
                                get: { min(playerManager.currentTime, max(playerManager.duration, 1)) },
                                set: { playerManager.seek(to: $0) }
                            ),
                            in: 0...max(playerManager.duration, 1)
                        )
                        .tint(.white)

                        HStack {
                            Text(formatTime(playerManager.currentTime))
                            Spacer()
                            Text(formatTime(playerManager.duration))
                        }
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.white.opacity(0.65))
                    }

                    HStack(spacing: 14) {
                        Button {
                            playerManager.toggleRepeat()
                        } label: {
                            Image(systemName: playerManager.repeatMode == .one ? "repeat.1" : "repeat")
                                .font(.headline)
                                .foregroundColor(playerManager.repeatMode == .none ? .white.opacity(0.55) : .white)
                                .frame(width: 46, height: 46)
                                .liquidGlass(cornerRadius: 23)
                        }
                        .buttonStyle(.plain)

                        Button {
                            playerManager.previous()
                        } label: {
                            Image(systemName: "backward.fill")
                                .font(.title3)
                                .foregroundColor(.white)
                                .frame(width: 54, height: 54)
                                .liquidGlass(cornerRadius: 27)
                        }
                        .buttonStyle(.plain)

                        Button {
                            playerManager.togglePlay()
                        } label: {
                            Image(systemName: playerManager.isPlaying ? "pause.fill" : "play.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .frame(width: 78, height: 78)
                                .liquidGlass(cornerRadius: 39, tint: .white.opacity(0.14))
                        }
                        .buttonStyle(.plain)

                        Button {
                            playerManager.next()
                        } label: {
                            Image(systemName: "forward.fill")
                                .font(.title3)
                                .foregroundColor(.white)
                                .frame(width: 54, height: 54)
                                .liquidGlass(cornerRadius: 27)
                        }
                        .buttonStyle(.plain)

                        Button {
                            track.isFavorite.toggle()
                        } label: {
                            Image(systemName: track.isFavorite ? "heart.fill" : "heart")
                                .font(.headline)
                                .foregroundColor(track.isFavorite ? .pink : .white)
                                .frame(width: 46, height: 46)
                                .liquidGlass(cornerRadius: 23)
                        }
                        .buttonStyle(.plain)
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text(track.isDownloaded ? "Скачано" : "Потоковое воспроизведение")
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .liquidGlass(cornerRadius: 18)
                } else {
                    Text("Трек не выбран")
                        .foregroundColor(.white.opacity(0.7))
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    if value.translation.height > 90 {
                        isPlayerExpanded = false
                    }
                }
        )
    }

    private func formatTime(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds > 0 else { return "0:00" }
        let total = Int(seconds)
        let minutes = total / 60
        let secs = total % 60
        return String(format: "%d:%02d", minutes, secs)
    }
}
