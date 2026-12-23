import Foundation
import SwiftData

@MainActor
@Observable
class DownloadManager {
    var downloads: [DownloadItem] = []
    var session: URLSession?
    var activeTasks: [UUID: URLSessionDownloadTask] = [:]
    var downloadDirectoryURL: URL?

    init() {
        let config = URLSessionConfiguration.background(withIdentifier: "com.velora.downloads")
        config.waitsUntilFinished = true
        session = URLSession(configuration: config, delegate: self)
        downloadDirectoryURL = FileManager.default.urls(for: .applicationDirectory, in: .userDomainMask).first?.appendingPathComponent("Downloads", isDirectory: true)
    }

    func download(track: RemoteTrack, quality: AudioQuality, context: ModelContext) async {
        guard let streamURLString = track.streamURLString, let url = URL(string: streamURLString) else { return }
        let item = DownloadItem(track: track, quality: quality.rawValue)
        downloads.append(item)
        context.insert(item)
        try? context.save()
        item.status = .queued
        guard let session = session else { return }
        let task = session.downloadTask(with: url, toFileURL: downloadDirectoryURL)
        activeTasks[item.id] = task
        task.resume()
    }

    func pauseDownload(item: DownloadItem) {
        activeTasks[item.id]?.pause()
        item.status = .paused
    }

    func resumeDownload(item: DownloadItem) {
        if let task = activeTasks[item.id] {
            task.resume()
            item.status = .downloading
        } else if let resumeData = item.resumeDataData, let session = session {
            let task = session.downloadTask(withResumeData: resumeData)
            activeTasks[item.id] = task
            task.resume()
            item.status = .downloading
        }
    }

    func cancelDownload(item: DownloadItem) {
        activeTasks[item.id]?.cancel()
        item.status = .cancelled
    }

    func downloadPlaylist(tracks: [RemoteTrack], quality: AudioQuality, context: ModelContext) async {
        for track in tracks {
            await download(track: track, quality: quality, context: context)
        }
    }

    func clearCache(context: ModelContext) {
        guard let directory = downloadDirectoryURL else { return }
        try? FileManager.default.removeItem(at: directory)
        downloads.removeAll()
        try? context.save()
    }
}

extension DownloadManager: URLSessionDownloadDelegate, URLSessionTaskDelegate {
    nonisolated func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingItemAt path: URL) {
        Task { @MainActor in
            guard let item = self.downloads.first(where: { $0.audioURLString == downloadTask.originalURL?.absoluteString }) else { return }
            item.status = .completed
            item.filePath = path.path
            item.progress = 1
            self.activeTasks.removeValue(forKey: item.id)
        }
    }

    nonisolated func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didGenerateData data: Data, expectedTotalBytes: Int64) {
        Task { @MainActor in
            guard let item = self.downloads.first(where: { $0.audioURLString == downloadTask.originalURL?.absoluteString }) else { return }
            item.receivedBytes += Int64(data.count)
            if expectedTotalBytes > 0 {
                item.totalBytes = expectedTotalBytes
                item.progress = Double(item.receivedBytes) / Double(expectedTotalBytes)
                item.status = .downloading
            }
        }
    }

    nonisolated func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        Task { @MainActor in
            guard let item = self.downloads.first(where: { $0.audioURLString == task.originalURL?.absoluteString }) else { return }
            if let error = error {
                item.status = .failed
                item.errorMessage = error.localizedDescription
            } else {
                item.status = .completed
            }
        }
    }

    nonisolated func urlSession(_ session: URLSession, task: URLSessionTask, didResumeWithData data: Data) {
        Task { @MainActor in
            guard let item = self.downloads.first(where: { $0.audioURLString == task.originalURL?.absoluteString }) else { return }
            item.status = .downloading
        }
    }
}
