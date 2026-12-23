import SwiftUI

struct MiniPlayerView: View {
    @EnvironmentObject var playerManager: PlayerManager

    var body: some View {
        HStack(spacing: 12) {
            if let track = playerManager.currentTrack {
                CoverArtView(urlString: track.coverURLString, cornerRadius: 10, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text(track.title)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(track.artist)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.65))
                        .lineLimit(1)
                }
                Spacer()
                Button {
                    playerManager.togglePlay()
                } label: {
                    Image(systemName: playerManager.isPlaying ? "pause.fill" : "play.fill")
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .liquidGlass(cornerRadius: 20)
                }
                .buttonStyle(.plain)
                Button {
                    playerManager.next()
                } label: {
                    Image(systemName: "forward.end.fill")
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .liquidGlass(cornerRadius: 20)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .liquidGlass(cornerRadius: 24)
        .frame(maxWidth: .infinity)
    }
}
