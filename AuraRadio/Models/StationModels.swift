import Foundation

struct StationsPayload: Codable {
    let source: String?
    let stats: StationStats?
    let categories: [RawStationCategory]
}

struct StationStats: Codable {
    let categories: Int?
    let total_stations: Int?
    let unique_urls: Int?
    let https_count: Int?
    let http_count: Int?
    let hls_m3u8_count: Int?
}

struct RawStationCategory: Codable {
    let name: String
    let stations: [RawStation]
}

struct RawStation: Codable {
    let name: String
    let url: String
    let https: Bool?
    let hls: Bool?
}

struct RadioStation: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let urlString: String
    let category: String
    let isHTTPS: Bool
    let isHLS: Bool

    var streamURL: URL? {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if let direct = URL(string: trimmed) {
            return direct
        }
        if let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
            return URL(string: encoded)
        }
        return nil
    }

    var badgeText: String {
        if isHLS {
            return isHTTPS ? "HLS · HD" : "HLS"
        }
        return isHTTPS ? "HTTPS" : "STREAM"
    }
}

struct StationCategory: Identifiable, Hashable {
    let id: String
    let name: String
    let stations: [RadioStation]

    var sfSymbol: String {
        switch name {
        case "电视": return "tv"
        case "CNR": return "antenna.radiowaves.left.and.right"
        case "广播1", "广播2": return "radio"
        case "卫视": return "sparkles.tv"
        case "交通台": return "car.fill"
        case "曲艺台": return "theatermasks"
        case "新闻台": return "newspaper"
        case "旅游台": return "airplane"
        case "体育台": return "sportscourt"
        case "经济台": return "chart.line.uptrend.xyaxis"
        case "综合台": return "globe.asia.australia"
        case "都市台": return "building.2"
        case "音乐台": return "music.note.list"
        case "生活台": return "cup.and.saucer"
        case "新分类": return "sparkles"
        default: return "dot.radiowaves.left.and.right"
        }
    }
}
