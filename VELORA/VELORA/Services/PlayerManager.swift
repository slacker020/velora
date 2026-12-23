import AVFoundation
import Foundation
import SwiftUI
import MediaPlayer
import Combine
import UIKit

final class PlayerManager: ObservableObject {
    @Published var currentTrack: Track?
    @Published var queue: [Track] = []
    @Published var currentIndex: Int = 0
    @Published var isPlaying: Bool = false
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    @Published var repeatMode: RepeatMode = .none
    @Published var isShuffled: Bool = false
    @Published var palette: VeloraPalette = .neutral
    @Published var coverImageData: Data?
    @Published var errorMessage: String?

    private var player: AVPlayer?
    private var timeObserver: Any?
    private var endObserver: NSObjectProtocol?
    private var sleepTimer: Timer?
    private var sleepTimerSeconds: Double = 0
    private var artworkTask: Task<Void, Never>?

    enum RepeatMode {
        case none, all, one
    }

    init() {
        setupAudioSession()
        setupRemoteCommands()
    }

    deinit {
        removeObservers()
        sleepTimer?.invalidate()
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

    private func setupRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in
            DispatchQueue.main.async { self?.resume() }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            DispatchQueue.main.async { self?.pause() }
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            DispatchQueue.main.async { self?.togglePlay() }
            return .success
        }
        center.nextTrackCommand.addTarget { [weak self] _ in
            DispatchQueue.main.async { self?.next() }
            return .success
        }
        center.previousTrackCommand.addTarget { [weak self] _ in
            DispatchQueue.main.async { self?.previous() }
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let positionEvent = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            DispatchQueue.main.async { self?.seek(to: positionEvent.positionTime) }
            return .success
        }
    }

    func play(track: Track, queue: [Track] = []) {
        guard let url = track.playableURL() else {
            errorMessage = "Невозможно воспроизвести: нет локального файла и нет URL потока."
            return
        }
        let newQueue = queue.isEmpty ? [track] : queue
        self.queue = newQueue
        if let idx = newQueue.firstIndex(where: { $0.id == track.id }) {
            currentIndex = idx
        } else {
            currentIndex = 0
        }
        currentTrack = track
        currentTime = 0
        isPlaying = true
        errorMessage = nil
        duration = track.duration

        removeObservers()
        let item = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: item)
        player = newPlayer
        addTimeObserver(to: newPlayer)
        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            self?.handleTrackEnded()
        }
        newPlayer.play()
        updateNowPlayingInfo()
        loadArtwork(for: track)
        track.playCount += 1
    }

    func playRemote(remote: RemoteTrack, queue: [RemoteTrack] = []) {
        guard let urlString = remote.streamURLString, URL(string: urlString) != nil else {
            errorMessage = "У трека нет URL потока для воспроизведения."
            return
        }
        let track = Track(remote: remote)
        let tracks: [Track] = queue.isEmpty
            ? [track]
            : queue.map { $0.id == remote.id ? track : Track(remote: $0) }
        play(track: track, queue: tracks)
    }

    func pause() {
        player?.pause()
        isPlaying = false
        updateNowPlayingInfo()
    }

    func resume() {
        player?.play()
        isPlaying = true
        updateNowPlayingInfo()
    }

    func togglePlay() {
        if isPlaying {
            pause()
        } else {
            resume()
        }
    }

    func seek(to time: Double) {
        let clamped = max(0, time)
        player?.seek(to: CMTime(seconds: clamped, preferredTimescale: 600))
        currentTime = clamped
        updateNowPlayingInfo()
    }

    private func handleTrackEnded() {
        if repeatMode == .one {
            seek(to: 0)
            player?.play()
        } else {
            next()
        }
    }

    func next() {
        guard !queue.isEmpty else { return }
        if isShuffled, queue.count > 1 {
            var idx = currentIndex
            while idx == currentIndex {
                idx = Int.random(in: 0..<queue.count)
            }
            currentIndex = idx
        } else if currentIndex + 1 < queue.count {
            currentIndex += 1
        } else if repeatMode == .all {
            currentIndex = 0
        } else {
            pause()
            seek(to: 0)
            return
        }
        let nextTrack = queue[currentIndex]
        play(track: nextTrack, queue: queue)
    }

    func previous() {
        guard !queue.isEmpty else { return }
        if currentTime > 3 {
            seek(to: 0)
            return
        }
        if currentIndex > 0 {
            currentIndex -= 1
        } else {
            currentIndex = queue.count - 1
        }
        let prevTrack = queue[currentIndex]
        play(track: prevTrack, queue: queue)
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
        if let idx = tracks.firstIndex(where: { $0.id == currentTrack?.id }) {
            currentIndex = idx
        }
    }

    func setSleepTimer(minutes: Int) {
        sleepTimer?.invalidate()
        sleepTimer = nil
        sleepTimerSeconds = 0
        guard minutes > 0 else { return }
        sleepTimerSeconds = Double(minutes) * 60
        let timer = Timer(timeInterval: sleepTimerSeconds, repeats: false) { [weak self] _ in
            self?.pause()
        }
        RunLoop.main.add(timer, forMode: .common)
        sleepTimer = timer
    }

    private func addTimeObserver(to player: AVPlayer) {
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self else { return }
            self.currentTime = time.seconds.isFinite ? max(0, time.seconds) : 0
            if let itemDuration = self.player?.currentItem?.duration.seconds, itemDuration.isFinite, itemDuration > 0 {
                self.duration = itemDuration
            }
        }
    }

    private func removeObservers() {
        if let timeObserver {
            player?.removeTimeObserver(timeObserver)
        }
        timeObserver = nil
        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
        }
        endObserver = nil
    }

    private func loadArtwork(for track: Track) {
        artworkTask?.cancel()
        let cover = track.coverURLString
        let trackID = track.id
        artworkTask = Task { [weak self] in
            let palette = await AdaptiveColorService.shared.palette(for: cover)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                guard let self, self.currentTrack?.id == trackID else { return }
                self.palette = palette
            }
            guard let cover, let url = URL(string: cover) else {
                await MainActor.run {
                    guard let self, self.currentTrack?.id == trackID else { return }
                    self.coverImageData = nil
                }
                return
            }
            var fetchedData: Data?
            if let result = try? await URLSession.shared.data(from: url) {
                fetchedData = result.0
            }
            guard !Task.isCancelled else { return }
            await MainActor.run {
                guard let self, self.currentTrack?.id == trackID else { return }
                self.coverImageData = fetchedData
            }
        }
    }

    func updateNowPlayingInfo() {
        guard let track = currentTrack else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artist,
            MPMediaItemPropertyAlbumTitle: track.album,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
        if let coverImageData, let image = UIImage(data: coverImageData) {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
        MPNowPlayingInfoCenter.default().playbackState = isPlaying ? .playing : .paused
    }
}
