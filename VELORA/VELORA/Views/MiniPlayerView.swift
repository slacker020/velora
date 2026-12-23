import SwiftUI

struct MiniPlayerView: View {
    @EnvironmentObject var playerManager: PlayerManager

    var body: some View {
        HStack {
            if let track = playerManager.currentTrack {
                CoverArtView(urlString: track.coverURLString, cornerRadius: 10, size: 40)
                Text(track.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .lineLimit(1)
                Spacer()
                Button(action: { playerManager.togglePlay() }) {
                    Image(systemName: playerManager.isPlaying ? "pause.fill" : "play.fill")
                        .foregroundColor(.white)
                        .liquidGlass(cornerRadius: 20)
                        .frame(width: 40, height: 40)
                }
                Button(action: { playerManager.next() }) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white)
                        .liquidGlass(cornerRadius: 20)
                        .frame(width: 40, height: 40)
                }
            }
        }
        .padding(12)
        .liquidGlass(cornerRadius: 16)
        .frame(maxWidth: .infinity)
    }
}
