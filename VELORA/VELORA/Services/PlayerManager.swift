import AVFoundation
import SwiftUI
import MPNowPlayingInfoCenter

@MainActor
@Observable
class PlayerManager {
    var player: AVPlayer?
    var currentTrack: Track?
    var queue: [Track] = []
    var currentIndex: Int = 0
    var isPlaying: Bool = false
    var currentTime: Double = 0
    var duration: Double = 0
    var repeatMode: RepeatMode = .none
    var isShuffled: Bool = false
    var palette: VeloraPalette = .neutral
    var coverImageData: Data?
    var errorMessage: String?
    var sleepTimer: Timer?
    var sleepTimerSeconds: Double = 0

    private var playbackObserver: NSObjectProtocol?

    enum RepeatMode { case none, all, one }

    init() {
        setupAudioSession()
    }

    func setupAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
        } catch {
            errorMessage = "Не удалось настроить аудиосессию: \(error.localizedDescription)"
        }
    }

    @objc func handleRouteChange(_ notification: Notification) {
        // AVPlayer сам переключается на AirPlay / наушники.
        // При необходимости перезапускаем воспроизведение при смене маршрута.
        if player != nil && isPlaying {
            player?.play()
        }
    }

    func play(track: Track, queue: [Track] = []) {
        guard let url = track.playableURL() else {
            errorMessage = "Невозможно воспроизвести: нет локального файла и нет URL потока."
            return
        }
        self.queue = queue.isEmpty ? [track] : queue
        if let idx = self.queue.firstIndex(where: { $0.id == track.id }) {
            self.currentIndex = idx
        }
        self.currentTrack = track
        self.currentTime = 0
        self.isPlaying = true
        self.errorMessage = nil
        self.duration = track.duration

        let item = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: item)
        newPlayer.addObserver(self, options: [.currentTimeOnStop], keyPath: "currentTime") { [weak self] _, _ in
            guard let self = self else { return }
            Task { @MainActor in self.currentTime = newPlayer.currentTime.seconds }
        }
        player = newPlayer
        player?.play()
        updateNowPlayingInfo()
        Task { @MainActor in
            let palette = await AdaptiveColorService.shared.palette(for: track.coverURLString)
            self.palette = palette
            self.coverImageData = nil
            if let coverURLString = track.coverURLString, let url = URL(string: coverURLString) {
                do {
                    let (data, _) = try await URLSession.shared.data(from: url)
                    self.coverImageData = data
                } catch { }
            }
        }
        track.playCount += 1
    }

    func playRemote(remote: RemoteTrack, queue: [RemoteTrack] = []) {
        guard let urlString = remote.streamURLString, let url = URL(string: urlString) else {
            errorMessage = "У трека нет URL потока для воспроизведения."
            return
        }
        let track = Track(remote: remote)
        play(track: track, queue: queue.map { Track(remote: $0) })
    }

    func pause() {
        player?.pause()
        isPlaying = false
    }

    func resume() {
        player?.play()
        isPlaying = true
    }

    func togglePlay() {
        if isPlaying {
            pause()
        } else {
            resume()
        }
    }

    func seek(to time: Double) {
        player?.seek(to: CMTime(seconds: time, preferredTimescale: 1))
        currentTime = time
    }

    func next() {
        if repeatMode == .one {
            seek(to: 0)
            return
        }
        if isShuffled {
            currentIndex = Int.randomInRange(0..<queue.count)
        } else if currentIndex + 1 < queue.count {
            currentIndex += 1
        } else if repeatMode == .all {
            currentIndex = 0
        } else {
            return
        }
        if let nextTrack = queue[currentIndex] {
            play(track: nextTrack, queue: queue)
        }
    }

    func previous() {
        if currentTime > 3 {
            seek(to: 0)
            return
        }
        if currentIndex > 0 {
            currentIndex -= 1
            if let prevTrack = queue[currentIndex] {
                play(track: prevTrack, queue: queue)
            }
        } else {
            seek(to: 0)
        }
    }

    func toggleRepeat() {
        switch repeatMode {
        case .none: repeatMode = .all
        case .all: repeatMode = .one
        case .one: repeatMode = .none
        }
    }

    func toggleShuffle() {
        isShuffled = !isShuffled
    }

    func setQueue(_ tracks: [Track]) {
        queue = tracks
        if let first = queue.first, first.id == currentTrack?.id {
            // Оставляем текущий трек
        }
    }

    func setSleepTimer(minutes: Int) {
        sleepTimer?.invalidate()
        sleepTimer = nil
        sleepTimerSeconds = 0
        if minutes > 0 {
            sleepTimerSeconds = Double(minutes) * 60
            let timer = Timer(timeInterval: sleepTimerSeconds, repeats: false) { [weak self] in
                guard let self = self else { return }
                Task { @MainActor in self.pause() }
            }
            timer.runLoop = .main
            sleepTimer = timer
        }
    }

    func updateNowPlayingInfo() {
        guard let track = currentTrack else { return }
        let info = [
            MPMusicPropertyArtist: track.artist,
            MPMusicPropertyAlbumTitle: track.album,
            MPMusicPropertyPlaybackItemTitle: track.title,
            MPMusicPropertyElapsedPlaybackTime: currentTime,
            MPMusicPropertyDuration: duration
        ]
        MPNowPlayingInfoCenter.shared.nowPlayingItem?.updateNowPlayingInfo(info)
    }
}
