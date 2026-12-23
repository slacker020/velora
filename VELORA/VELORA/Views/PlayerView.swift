import SwiftUI

struct PlayerView: View {
    @EnvironmentObject var playerManager: PlayerManager
    @EnvironmentObject var downloadManager: DownloadManager
    @Binding var isPlayerExpanded: Bool
    @State private var currentTime: Double = 0

    var body: some View {
        ZStack {
            playerManager.palette.background.ignoresSafeArea()
            RadialGradient(
                colors: [playerManager.palette.accent.opacity(0.4), Color.clear],
                gradientStyle: .init(center: .init(x: 0.5, y: 0.3), radius: 0.7)
            ).ignoresSafeArea()

            VStack(spacing: 16) {
                HStack {
                    Button(action: { isPlayerExpanded = false }) {
                        Image(systemName: "chevron.down")
                            .liquidGlass(cornerRadius: 12)
                            .frame(width: 40, height: 40)
                    }
                    Spacer()
                    Button(action: {}) {
                        Image(systemName: "ellipsis")
                            .liquidGlass(cornerRadius: 12)
                            .frame(width: 40, height: 40)
                    }
                }

                if let track = playerManager.currentTrack {
                    CoverArtView(urlString: track.coverURLString, cornerRadius: 24, size: 300)
                        .animation(.spring(response: 0.6, damping: 0.8), value: playerManager.currentTrack?.id)
                    Text(track.title)
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Text(track.artist)
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.7))

                    HStack {
                        Slider(value: Binding(get: { currentTime }, set: { playerManager.seek(to: $0) }), minimumValue: 0, maximumValue: playerManager.duration)
                        Spacer()
                        Button(action: { playerManager.currentTrack?.isFavorite.toggle() }) {
                            Image(systemName: playerManager.currentTrack?.isFavorite == true ? "heart.fill" : "heart")
                                .liquidGlass(cornerRadius: 12)
                                .frame(width: 40, height: 40)
                        }
                    }

                    HStack(spacing: 16) {
                        Button(action: { playerManager.toggleShuffle() }) {
                            Image(systemName: "shuffle")
                                .foregroundColor(playerManager.isShuffled ? .white : .white.opacity(0.6))
                                .liquidGlass(cornerRadius: 12)
                        }
                        Button(action: { playerManager.previous() }) {
                            Image(systemName: "backward.fill")
                                .liquidGlass(cornerRadius: 12)
                        }
                        Button(action: { playerManager.togglePlay() }) {
                            Image(systemName: playerManager.isPlaying ? "pause.fill" : "play.fill")
                                .font(.title)
                                .liquidGlass(cornerRadius: 28)
                                .frame(width: 80, height: 80)
                        }
                        Button(action: { playerManager.next() }) {
                            Image(systemName: "forward.fill")
                                .liquidGlass(cornerRadius: 12)
                        }
                        Button(action: { playerManager.toggleRepeat() }) {
                            Image(systemName: "repeat")
                                .foregroundColor(playerManager.repeatMode != .none ? .white : .white.opacity(0.6))
                                .liquidGlass(cornerRadius: 12)
                        }
                    }

                    Button(action: {}) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Скачано")
                        }
                        .liquidGlass(cornerRadius: 16)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    }

                    HStack {
                        Image(systemName: "airplay.audio.output")
                            .liquidGlass(cornerRadius: 12)
                        Spacer()
                        Image(systemName: "list.bullet")
                            .liquidGlass(cornerRadius: 12)
                    }
                }
            }
            .padding()
            .onDragGesture { drag in
                if drag.startLocation.y < 100 && drag.endLocation.y < drag.startLocation.y {
                    isPlayerExpanded = false
                }
            }
        }
    }
}
