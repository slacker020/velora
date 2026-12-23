import Foundation
import Combine
import SwiftData

final class DownloadManager: NSObject, ObservableObject {
    @Published var downloads: [DownloadItem] = []

    private var session: URLSession?
    private var activeTasks: [UUID: URLSessionDownloadTask] = [:]
    private let downloadDirectoryURL: URL
    private var modelContext: ModelContext?

    override init() {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        downloadDirectoryURL = base.appendingPathComponent("Downloads", isDirectory: true)
        try? FileManager.default.createDirectory(at: downloadDirectoryURL, withIntermediateDirectories: true)
        super.init()
        let config = URLSessionConfiguration.background(withIdentifier: "com.velora.downloads")
        config.sessionSendsLaunchEvents = true
        session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }

    func download(track: RemoteTrack, quality: AudioQuality, context: ModelContext) async {
        guard let streamURLString = track.streamURLString, let url = URL(string: streamURLString) else { return }
        let alreadyActive = downloads.contains {
            $0.audioURLString == streamURLString && ($0.status == .downloading || $0.status == .queued || $0.status == .completed)
        }
        guard !alreadyActive else { return }
        modelContext = context

        let item = DownloadItem(track: track, quality: quality.rawValue)
        item.status = .queued
        downloads.append(item)
        context.insert(item)
        try? context.save()

        guard let session else { return }
        let task = session.downloadTask(with: url)
        activeTasks[item.id] = task
        task.resume()
    }

    func pauseDownload(item: DownloadItem) {
        guard item.status == .downloading || item.status == .queued else { return }
        activeTasks[item.id]?.suspend()
        item.status = .paused
    }

    func resumeDownload(item: DownloadItem) {
        guard item.status == .paused else { return }
        if let task = activeTasks[item.id] {
            task.resume()
            item.status = .downloading
        } else if let resumeData = item.resumeDataData, let session {
            let task = session.downloadTask(withResumeData: resumeData)
            activeTasks[item.id] = task
            item.status = .downloading
            task.resume()
        }
    }

    func cancelDownload(item: DownloadItem) {
        item.status = .cancelled
        activeTasks[item.id]?.cancel()
        activeTasks.removeValue(forKey: item.id)
    }

    func downloadPlaylist(tracks: [RemoteTrack], quality: AudioQuality, context: ModelContext) async {
        for track in tracks {
            await download(track: track, quality: quality, context: context)
        }
    }

    func clearCache(context: ModelContext) {
        for item in downloads {
            context.delete(item)
        }
        downloads.removeAll()
        let downloaded = (try? context.fetch(
            FetchDescriptor<Track>(predicate: #Predicate<Track> { $0.isDownloaded == true })
        )) ?? []
        for track in downloaded {
            track.isDownloaded = false
            track.filePath = nil
        }
        try? context.save()
        try? FileManager.default.removeItem(at: downloadDirectoryURL)
        try? FileManager.default.createDirectory(at: downloadDirectoryURL, withIntermediateDirectories: true)
    }

    private func updateItem(for task: URLSessionTask, _ block: @escaping (DownloadItem) -> Void) {
        let urlString = task.originalRequest?.url?.absoluteString ?? task.currentRequest?.url?.absoluteString ?? ""
        DispatchQueue.main.async { [weak self] in
            guard let self, let item = self.downloads.first(where: { $0.audioURLString == urlString }) else { return }
            block(item)
        }
    }

    private func markTrackDownloaded(item: DownloadItem) {
        guard let context = modelContext else { return }
        let audioURL: String? = item.audioURLString
        let descriptor = FetchDescriptor<Track>(predicate: #Predicate<Track> { $0.audioURLString == audioURL })
        if let track = try? context.fetch(descriptor).first {
            track.isDownloaded = true
            track.filePath = item.filePath
        } else {
            let track = Track()
            track.title = item.title
            track.artist = item.artist
            track.audioURLString = item.audioURLString
            track.coverURLString = item.coverURLString
            track.duration = item.duration
            track.quality = item.quality
            track.providerID = item.providerID
            track.isDownloaded = true
            track.filePath = item.filePath
            context.insert(track)
        }
        try? context.save()
    }
}

extension DownloadManager: URLSessionDownloadDelegate {
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        let remoteURL = downloadTask.originalRequest?.url ?? downloadTask.currentRequest?.url
        let suggestedName = remoteURL?.lastPathComponent ?? ""
        let fileName = suggestedName.isEmpty ? "\(UUID().uuidString).mp3" : suggestedName
        let destination = downloadDirectoryURL.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: destination)
        do {
            try FileManager.default.moveItem(at: location, to: destination)
        } catch {
            try? FileManager.default.copyItem(at: location, to: destination)
        }
        let path = destination.path
        updateItem(for: downloadTask) { [weak self] item in
            item.status = .completed
            item.filePath = path
            item.progress = 1
            self?.activeTasks.removeValue(forKey: item.id)
            self?.markTrackDownloaded(item: item)
        }
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        updateItem(for: downloadTask) { item in
            item.receivedBytes = totalBytesWritten
            if item.status != .paused && item.status != .cancelled {
                item.status = .downloading
            }
            if totalBytesExpectedToWrite > 0 {
                item.totalBytes = totalBytesExpectedToWrite
                item.progress = min(1, Double(totalBytesWritten) / Double(totalBytesExpectedToWrite))
            }
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let error else { return }
        let nsError = error as NSError
        let resumeData = nsError.userInfo[NSURLSessionDownloadTaskResumeData] as? Data
        updateItem(for: task) { [weak self] item in
            switch item.status {
            case .cancelled, .paused:
                if let resumeData {
                    item.resumeDataData = resumeData
                }
            case .completed:
                break
            default:
                if let resumeData {
                    item.resumeDataData = resumeData
                }
                item.status = .failed
                item.errorMessage = error.localizedDescription
            }
            self?.activeTasks.removeValue(forKey: item.id)
        }
    }
}
