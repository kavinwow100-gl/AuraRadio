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
    let countries: Int?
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
    let country: String?
    let https: Bool?
    let hls: Bool?
}

struct CountryFilterOption: Identifiable, Hashable {
    let code: String
    let count: Int

    var id: String { code }
    var displayLabel: String { CountryDirectory.displayName(for: code) }
}

enum CountryDirectory {
    private static let names: [String: String] = [
        "CN": "🇨🇳 中国大陆",
        "HK": "🇭🇰 中国香港",
        "TW": "🇹🇼 中国台湾",
        "MO": "🇲🇴 中国澳门",
        "US": "🇺🇸 美国",
        "GB": "🇬🇧 英国",
        "JP": "🇯🇵 日本",
        "KR": "🇰🇷 韩国",
        "FR": "🇫🇷 法国",
        "DE": "🇩🇪 德国",
        "CA": "🇨🇦 加拿大",
        "AU": "🇦🇺 澳大利亚",
        "SG": "🇸🇬 新加坡",
        "MY": "🇲🇾 马来西亚",
        "NL": "🇳🇱 荷兰",
        "CH": "🇨🇭 瑞士",
        "IT": "🇮🇹 意大利",
        "ES": "🇪🇸 西班牙",
        "RU": "🇷🇺 俄罗斯",
        "IN": "🇮🇳 印度",
        "BR": "🇧🇷 巴西",
        "TR": "🇹🇷 土耳其",
        "IR": "🇮🇷 伊朗",
        "MX": "🇲🇽 墨西哥",
        "PL": "🇵🇱 波兰",
        "SE": "🇸🇪 瑞典",
        "TH": "🇹🇭 泰国",
        "ZA": "🇿🇦 南非",
        "AT": "🇦🇹 奥地利",
        "BE": "🇧🇪 比利时",
        "IE": "🇮🇪 爱尔兰",
        "NZ": "🇳🇿 新西兰",
        "NO": "🇳🇴 挪威",
        "DK": "🇩🇰 丹麦",
        "FI": "🇫🇮 芬兰",
        "PT": "🇵🇹 葡萄牙",
        "GR": "🇬🇷 希腊",
        "RO": "🇷🇴 罗马尼亚",
        "UA": "🇺🇦 乌克兰",
        "AR": "🇦🇷 阿根廷",
        "CO": "🇨🇴 哥伦比亚",
        "ID": "🇮🇩 印尼",
        "PH": "🇵🇭 菲律宾",
        "VN": "🇻🇳 越南",
        "AE": "🇦🇪 阿联酋",
        "INTL": "🌍 国际通用"
    ]

    static func displayName(for code: String) -> String {
        let upper = code.uppercased()
        if let mapped = names[upper] { return mapped }
        return "🌍 \(upper)"
    }
}

struct RadioStation: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let urlString: String
    let category: String
    let countryCode: String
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

    var countryLabel: String {
        CountryDirectory.displayName(for: countryCode)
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
