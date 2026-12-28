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
        case "音乐台", "华语音乐": return "music.note.list"
        case "欧美流行": return "headphones"
        case "爵士古典": return "pianokeys"
        case "电子摇滚": return "guitars"
        case "日韩动漫": return "sparkles"
        case "港澳台华语": return "globe.asia.australia"
        case "国际广播": return "globe"
        case "世界音乐": return "globe.europe.africa"
        case "央广CNR", "CNR": return "antenna.radiowaves.left.and.right"
        case "央视电视", "电视": return "tv"
        case "地方卫视", "卫视": return "sparkles.tv"
        case "交通台": return "car.fill"
        case "新闻台": return "newspaper"
        case "经济台": return "chart.line.uptrend.xyaxis"
        case "综合台": return "radio"
        case "都市生活": return "cup.and.saucer"
        default: return "dot.radiowaves.left.and.right"
        }
    }
}
