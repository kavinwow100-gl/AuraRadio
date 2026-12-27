import Foundation

struct LocalTrack: Identifiable, Hashable, Codable {
    let id: String
    let fileName: String
    let title: String
    let artist: String
    let duration: TimeInterval
    let fileExtension: String
    let fileSizeBytes: Int64
    let addedAt: Date

    var formatBadge: String {
        fileExtension.uppercased()
    }

    var formattedDuration: String {
        guard duration.isFinite && duration > 0 else { return "--:--" }
        let totalSeconds = Int(duration.rounded())
        let mins = totalSeconds / 60
        let secs = totalSeconds % 60
        return String(format: "%d:%02d", mins, secs)
    }

    var formattedFileSize: String {
        let mb = Double(fileSizeBytes) / (1024.0 * 1024.0)
        if mb >= 1.0 {
            return String(format: "%.1f MB", mb)
        }
        let kb = Double(fileSizeBytes) / 1024.0
        return String(format: "%.0f KB", max(1, kb))
    }
}

enum LocalPlayMode: String, CaseIterable, Identifiable {
    case sequence = "顺序播放"
    case shuffle = "随机播放"
    case repeatOne = "单曲循环"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .sequence: return "repeat"
        case .shuffle: return "shuffle"
        case .repeatOne: return "repeat.1"
        }
    }

    func next() -> LocalPlayMode {
        switch self {
        case .sequence: return .shuffle
        case .shuffle: return .repeatOne
        case .repeatOne: return .sequence
        }
    }
}
