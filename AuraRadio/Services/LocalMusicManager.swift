import Foundation
import Combine
import AVFoundation
import CoreMedia
import UniformTypeIdentifiers

final class LocalMusicManager: ObservableObject {
    @Published private(set) var tracks: [LocalTrack] = []
    @Published var isImporting: Bool = false
    @Published var importMessage: String?

    static let supportedExtensions: Set<String> = [
        "mp3", "flac", "m4a", "m4b", "m4r", "alac", "aac", "wav",
        "aiff", "aif", "aifc", "caf", "opus", "ogg", "mp4", "3gp",
        "amr", "ac3", "eac3", "au", "snd", "mp2", "adts"
    ]

    static var supportedContentTypes: [UTType] {
        var types: [UTType] = [.audio, .mp3, .mpeg4Audio, .wav, .aiff, .mpeg4Movie]
        let extraExts = ["flac", "alac", "m4b", "m4r", "caf", "opus", "ogg", "aac", "amr", "3gp", "ac3", "au"]
        for ext in extraExts {
            if let ut = UTType(filenameExtension: ext), !types.contains(ut) {
                types.append(ut)
            }
        }
        return types
    }

    private let fileManager = FileManager.default
    private let metadataStorageKey = "auraradio.localTracks.v1"

    var documentsDirectory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    var localMusicDirectory: URL {
        let dir = documentsDirectory.appendingPathComponent("LocalMusic", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    init() {
        loadCachedMetadata()
        refreshLibrary()
    }

    func fileURL(for track: LocalTrack) -> URL {
        let inMusicDir = localMusicDirectory.appendingPathComponent(track.fileName)
        if fileManager.fileExists(atPath: inMusicDir.path) {
            return inMusicDir
        }
        return documentsDirectory.appendingPathComponent(track.fileName)
    }

    func importFiles(from urls: [URL]) {
        guard !urls.isEmpty else { return }
        isImporting = true
        importMessage = nil

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            var importedCount = 0
            var skippedCount = 0

            for sourceURL in urls {
                let accessed = sourceURL.startAccessingSecurityScopedResource()
                defer {
                    if accessed { sourceURL.stopAccessingSecurityScopedResource() }
                }

                let ext = sourceURL.pathExtension.lowercased()
                guard Self.supportedExtensions.contains(ext) else {
                    skippedCount += 1
                    continue
                }

                let destination = self.uniqueDestinationURL(for: sourceURL.lastPathComponent)
                do {
                    try self.fileManager.copyItem(at: sourceURL, to: destination)
                    importedCount += 1
                } catch {
                    skippedCount += 1
                }
            }

            self.scanDirectoriesAndPublish(
                importedNotice: importedCount > 0
                    ? "已导入 \(importedCount) 首本地音频" + (skippedCount > 0 ? "（跳过 \(skippedCount) 个不支持文件）" : "")
                    : "未能导入所选文件，支持 MP3 / FLAC / M4A / ALAC / WAV / AAC / AIFF / CAF / M4B / OPUS / MP4 等音频"
            )
        }
    }

    func refreshLibrary() {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            self?.scanDirectoriesAndPublish(importedNotice: nil)
        }
    }

    func deleteTrack(_ track: LocalTrack) {
        let url = fileURL(for: track)
        try? fileManager.removeItem(at: url)
        tracks.removeAll { $0.id == track.id }
        saveMetadata()
    }

    private func uniqueDestinationURL(for originalName: String) -> URL {
        let baseURL = localMusicDirectory.appendingPathComponent(originalName)
        if !fileManager.fileExists(atPath: baseURL.path) {
            return baseURL
        }
        let stem = baseURL.deletingPathExtension().lastPathComponent
        let ext = baseURL.pathExtension
        var index = 2
        while true {
            let candidate = localMusicDirectory.appendingPathComponent("\(stem) (\(index)).\(ext)")
            if !fileManager.fileExists(atPath: candidate.path) {
                return candidate
            }
            index += 1
        }
    }

    private func scanDirectoriesAndPublish(importedNotice: String?) {
        let existingByName = Dictionary(uniqueKeysWithValues: tracks.map { ($0.fileName, $0) })
        var discoveredURLs: [URL] = []

        // Scan Documents/LocalMusic and top-level Documents (for Files App / 爱思助手 direct drops)
        let dirsToScan = [localMusicDirectory, documentsDirectory]
        for dir in dirsToScan {
            if let items = try? fileManager.contentsOfDirectory(
                at: dir,
                includingPropertiesForKeys: [.fileSizeKey, .creationDateKey, .isRegularFileKey],
                options: [.skipsHiddenFiles]
            ) {
                for item in items {
                    let ext = item.pathExtension.lowercased()
                    guard Self.supportedExtensions.contains(ext) else { continue }
                    if !discoveredURLs.contains(where: { $0.lastPathComponent == item.lastPathComponent }) {
                        discoveredURLs.append(item)
                    }
                }
            }
        }

        var result: [LocalTrack] = []
        for url in discoveredURLs {
            let fileName = url.lastPathComponent
            let values = try? url.resourceValues(forKeys: [.fileSizeKey, .creationDateKey])
            let size = Int64(values?.fileSize ?? 0)
            let created = values?.creationDate ?? Date()

            if let cached = existingByName[fileName], cached.fileSizeBytes == size, cached.duration > 0 {
                result.append(cached)
            } else {
                let parsed = extractMetadata(from: url, size: size, created: created)
                result.append(parsed)
            }
        }

        result.sort { $0.addedAt > $1.addedAt }

        DispatchQueue.main.async {
            self.tracks = result
            self.isImporting = false
            if let notice = importedNotice {
                self.importMessage = notice
            }
            self.saveMetadata()
        }
    }

    private func extractMetadata(from url: URL, size: Int64, created: Date) -> LocalTrack {
        let asset = AVURLAsset(url: url)
        var title = url.deletingPathExtension().lastPathComponent
        var artist = "本地离线音频"
        var durationSeconds: TimeInterval = 0

        let cmDuration = asset.duration
        if cmDuration.isValid && !cmDuration.isIndefinite {
            durationSeconds = CMTimeGetSeconds(cmDuration)
        } else if let audioFile = try? AVAudioFile(forReading: url) {
            durationSeconds = Double(audioFile.length) / audioFile.processingFormat.sampleRate
        }

        for item in asset.commonMetadata {
            if item.commonKey == .commonKeyTitle, let value = item.stringValue, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                title = value.trimmingCharacters(in: .whitespacesAndNewlines)
            } else if item.commonKey == .commonKeyArtist, let value = item.stringValue, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                artist = value.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }

        return LocalTrack(
            id: url.lastPathComponent,
            fileName: url.lastPathComponent,
            title: title,
            artist: artist,
            duration: durationSeconds.isFinite ? durationSeconds : 0,
            fileExtension: url.pathExtension.lowercased(),
            fileSizeBytes: size,
            addedAt: created
        )
    }

    private func loadCachedMetadata() {
        guard let data = UserDefaults.standard.data(forKey: metadataStorageKey),
              let saved = try? JSONDecoder().decode([LocalTrack].self, from: data) else { return }
        tracks = saved
    }

    private func saveMetadata() {
        if let data = try? JSONEncoder().encode(tracks) {
            UserDefaults.standard.set(data, forKey: metadataStorageKey)
        }
    }
}
