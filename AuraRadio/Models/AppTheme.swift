import SwiftUI

enum ThemeGroup: String, CaseIterable, Identifiable {
    case ghibli = "宫崎骏动画"
    case wow = "魔兽世界"
    case classic = "经典氛围"

    var id: String { rawValue }
}

enum AppTheme: String, CaseIterable, Identifiable {
    // 宫崎骏动画（4套）
    case ghibli          // 风之谷
    case spiritedAway    // 千与千寻
    case totoroNight     // 龙猫夏夜
    case laputaSky       // 天空之城

    // 魔兽世界（4套）
    case nagrand         // 纳格兰
    case darnassus       // 达纳苏斯
    case elwynnForest    // 艾尔文林
    case icecrown        // 冰冠冰川

    // 经典氛围（4套）
    case hitfm           // HitFM
    case midnightVinyl   // 深夜黑胶
    case kyotoSakura     // 京都樱雪
    case morningMist     // 晨雾极简

    var id: String { rawValue }

    var group: ThemeGroup {
        switch self {
        case .ghibli, .spiritedAway, .totoroNight, .laputaSky:
            return .ghibli
        case .nagrand, .darnassus, .elwynnForest, .icecrown:
            return .wow
        case .hitfm, .midnightVinyl, .kyotoSakura, .morningMist:
            return .classic
        }
    }

    /// Keep all theme names 2-4 chars so header buttons NEVER wrap.
    var displayName: String {
        switch self {
        case .ghibli: return "风之谷"
        case .spiritedAway: return "千与千寻"
        case .totoroNight: return "龙猫夏夜"
        case .laputaSky: return "天空之城"
        case .nagrand: return "纳格兰"
        case .darnassus: return "达纳苏斯"
        case .elwynnForest: return "艾尔文林"
        case .icecrown: return "冰冠冰川"
        case .hitfm: return "HitFM"
        case .midnightVinyl: return "深夜黑胶"
        case .kyotoSakura: return "京都樱雪"
        case .morningMist: return "晨雾极简"
        }
    }

    var subtitle: String {
        switch self {
        case .ghibli: return "宫崎骏晴空与青草坡"
        case .spiritedAway: return "油屋暖灯与海上列车"
        case .totoroNight: return "樟树森林与夏夜萤火"
        case .laputaSky: return "云端拉普达与飞行石光"
        case .nagrand: return "外域浮空岛与翡翠瀑布"
        case .darnassus: return "泰达希尔月光与精灵萤"
        case .elwynnForest: return "暴风城金秋林间日光"
        case .icecrown: return "诺森德极光与霜雪夜"
        case .hitfm: return "霓虹都市脉冲调频电波"
        case .midnightVinyl: return "暖琥珀电子管助眠夜色"
        case .kyotoSakura: return "古都落樱与春风晴空"
        case .morningMist: return "清透雾蓝极简护眼风"
        }
    }

    var shortTag: String {
        switch self {
        case .ghibli, .spiritedAway, .totoroNight, .laputaSky: return "宫崎骏"
        case .nagrand, .darnassus, .elwynnForest, .icecrown: return "魔兽"
        case .hitfm: return "潮流"
        case .midnightVinyl: return "助眠"
        case .kyotoSakura: return "唯美"
        case .morningMist: return "极简"
        }
    }

    var iconName: String {
        switch self {
        case .ghibli: return "cloud.sun.fill"
        case .spiritedAway: return "tram.fill"
        case .totoroNight: return "leaf.fill"
        case .laputaSky: return "cloud.fill"
        case .nagrand: return "sparkles"
        case .darnassus: return "moon.fill"
        case .elwynnForest: return "sun.max.fill"
        case .icecrown: return "snowflake"
        case .hitfm: return "waveform.path.ecg"
        case .midnightVinyl: return "moon.stars.fill"
        case .kyotoSakura: return "camera.macro"
        case .morningMist: return "drop.fill"
        }
    }

    var preferredColorScheme: ColorScheme {
        switch self {
        case .ghibli, .laputaSky, .elwynnForest, .kyotoSakura, .morningMist:
            return .light
        case .spiritedAway, .totoroNight, .nagrand, .darnassus, .icecrown, .hitfm, .midnightVinyl:
            return .dark
        }
    }

    var accent: Color {
        switch self {
        case .ghibli: return Color(red: 0.88, green: 0.45, blue: 0.34)
        case .spiritedAway: return Color(red: 0.93, green: 0.34, blue: 0.28)
        case .totoroNight: return Color(red: 0.56, green: 0.86, blue: 0.44)
        case .laputaSky: return Color(red: 0.20, green: 0.56, blue: 0.92)
        case .nagrand: return Color(red: 0.34, green: 0.89, blue: 0.72)
        case .darnassus: return Color(red: 0.72, green: 0.52, blue: 0.98)
        case .elwynnForest: return Color(red: 0.84, green: 0.50, blue: 0.16)
        case .icecrown: return Color(red: 0.30, green: 0.82, blue: 0.98)
        case .hitfm: return Color(red: 1.00, green: 0.14, blue: 0.36)
        case .midnightVinyl: return Color(red: 0.96, green: 0.67, blue: 0.36)
        case .kyotoSakura: return Color(red: 0.89, green: 0.42, blue: 0.56)
        case .morningMist: return Color(red: 0.22, green: 0.48, blue: 0.82)
        }
    }

    var secondaryAccent: Color {
        switch self {
        case .ghibli: return Color(red: 0.25, green: 0.62, blue: 0.45)
        case .spiritedAway: return Color(red: 0.98, green: 0.78, blue: 0.40)
        case .totoroNight: return Color(red: 0.95, green: 0.88, blue: 0.46)
        case .laputaSky: return Color(red: 0.42, green: 0.86, blue: 0.94)
        case .nagrand: return Color(red: 0.95, green: 0.79, blue: 0.45)
        case .darnassus: return Color(red: 0.44, green: 0.92, blue: 0.96)
        case .elwynnForest: return Color(red: 0.32, green: 0.62, blue: 0.34)
        case .icecrown: return Color(red: 0.48, green: 0.95, blue: 0.78)
        case .hitfm: return Color(red: 0.00, green: 0.92, blue: 1.00)
        case .midnightVinyl: return Color(red: 0.68, green: 0.56, blue: 0.88)
        case .kyotoSakura: return Color(red: 0.95, green: 0.65, blue: 0.74)
        case .morningMist: return Color(red: 0.36, green: 0.68, blue: 0.74)
        }
    }

    var primaryText: Color {
        switch self {
        case .ghibli: return Color(red: 0.13, green: 0.22, blue: 0.18)
        case .laputaSky: return Color(red: 0.10, green: 0.20, blue: 0.34)
        case .elwynnForest: return Color(red: 0.22, green: 0.17, blue: 0.10)
        case .kyotoSakura: return Color(red: 0.28, green: 0.15, blue: 0.20)
        case .morningMist: return Color(red: 0.12, green: 0.18, blue: 0.26)
        case .spiritedAway, .totoroNight, .nagrand, .darnassus, .icecrown, .hitfm, .midnightVinyl:
            return Color(red: 0.96, green: 0.97, blue: 0.98)
        }
    }

    var secondaryText: Color {
        switch self {
        case .ghibli: return Color(red: 0.26, green: 0.38, blue: 0.33).opacity(0.84)
        case .laputaSky: return Color(red: 0.22, green: 0.34, blue: 0.50).opacity(0.82)
        case .elwynnForest: return Color(red: 0.38, green: 0.30, blue: 0.18).opacity(0.82)
        case .kyotoSakura: return Color(red: 0.44, green: 0.28, blue: 0.34).opacity(0.82)
        case .morningMist: return Color(red: 0.30, green: 0.38, blue: 0.48).opacity(0.82)
        case .spiritedAway: return Color(red: 0.94, green: 0.84, blue: 0.74).opacity(0.82)
        case .totoroNight: return Color(red: 0.78, green: 0.90, blue: 0.80).opacity(0.82)
        case .nagrand: return Color(red: 0.78, green: 0.90, blue: 0.88).opacity(0.82)
        case .darnassus: return Color(red: 0.82, green: 0.78, blue: 0.96).opacity(0.84)
        case .icecrown: return Color(red: 0.76, green: 0.90, blue: 0.98).opacity(0.84)
        case .hitfm: return Color(white: 0.74)
        case .midnightVinyl: return Color(red: 0.80, green: 0.72, blue: 0.64).opacity(0.84)
        }
    }

    var cardBackground: Color {
        switch self {
        case .ghibli: return Color(red: 1.00, green: 0.99, blue: 0.96).opacity(0.78)
        case .laputaSky: return Color(red: 0.97, green: 0.99, blue: 1.00).opacity(0.78)
        case .elwynnForest: return Color(red: 1.00, green: 0.98, blue: 0.93).opacity(0.80)
        case .kyotoSakura: return Color(red: 1.00, green: 0.97, blue: 0.98).opacity(0.80)
        case .morningMist: return Color.white.opacity(0.84)
        case .spiritedAway: return Color(red: 0.14, green: 0.10, blue: 0.18).opacity(0.72)
        case .totoroNight: return Color(red: 0.06, green: 0.16, blue: 0.14).opacity(0.72)
        case .nagrand: return Color(red: 0.07, green: 0.17, blue: 0.24).opacity(0.62)
        case .darnassus: return Color(red: 0.12, green: 0.09, blue: 0.24).opacity(0.70)
        case .icecrown: return Color(red: 0.06, green: 0.13, blue: 0.24).opacity(0.70)
        case .hitfm: return Color(red: 0.09, green: 0.10, blue: 0.14).opacity(0.82)
        case .midnightVinyl: return Color(red: 0.14, green: 0.11, blue: 0.13).opacity(0.78)
        }
    }

    var activeCardBackground: Color {
        switch self {
        case .ghibli: return Color(red: 1.00, green: 0.97, blue: 0.91).opacity(0.94)
        case .laputaSky: return Color(red: 0.92, green: 0.97, blue: 1.00).opacity(0.94)
        case .elwynnForest: return Color(red: 1.00, green: 0.95, blue: 0.86).opacity(0.94)
        case .kyotoSakura: return Color(red: 1.00, green: 0.93, blue: 0.96).opacity(0.94)
        case .morningMist: return Color(red: 0.94, green: 0.97, blue: 1.00).opacity(0.96)
        case .spiritedAway: return Color(red: 0.24, green: 0.13, blue: 0.20).opacity(0.88)
        case .totoroNight: return Color(red: 0.09, green: 0.25, blue: 0.19).opacity(0.88)
        case .nagrand: return Color(red: 0.10, green: 0.28, blue: 0.34).opacity(0.82)
        case .darnassus: return Color(red: 0.20, green: 0.14, blue: 0.38).opacity(0.86)
        case .icecrown: return Color(red: 0.08, green: 0.22, blue: 0.38).opacity(0.86)
        case .hitfm: return Color(red: 0.16, green: 0.07, blue: 0.13).opacity(0.92)
        case .midnightVinyl: return Color(red: 0.22, green: 0.16, blue: 0.15).opacity(0.88)
        }
    }

    var cardBorder: Color {
        switch self {
        case .ghibli, .laputaSky, .elwynnForest, .kyotoSakura, .morningMist:
            return Color.white.opacity(0.76)
        case .spiritedAway: return Color(red: 0.98, green: 0.72, blue: 0.42).opacity(0.28)
        case .totoroNight: return Color(red: 0.56, green: 0.86, blue: 0.44).opacity(0.28)
        case .nagrand: return Color(red: 0.45, green: 0.92, blue: 0.80).opacity(0.28)
        case .darnassus: return Color(red: 0.74, green: 0.58, blue: 0.98).opacity(0.30)
        case .icecrown: return Color(red: 0.45, green: 0.86, blue: 1.00).opacity(0.30)
        case .hitfm: return Color(red: 1.00, green: 0.14, blue: 0.36).opacity(0.32)
        case .midnightVinyl: return Color(red: 0.96, green: 0.67, blue: 0.36).opacity(0.24)
        }
    }

    var tabBarBackground: Color {
        switch self {
        case .ghibli: return Color(red: 0.99, green: 0.97, blue: 0.93).opacity(0.90)
        case .laputaSky: return Color(red: 0.94, green: 0.98, blue: 1.00).opacity(0.90)
        case .elwynnForest: return Color(red: 0.99, green: 0.96, blue: 0.90).opacity(0.90)
        case .kyotoSakura: return Color(red: 1.00, green: 0.95, blue: 0.97).opacity(0.90)
        case .morningMist: return Color(red: 0.96, green: 0.98, blue: 1.00).opacity(0.94)
        case .spiritedAway: return Color(red: 0.10, green: 0.07, blue: 0.14).opacity(0.90)
        case .totoroNight: return Color(red: 0.04, green: 0.11, blue: 0.10).opacity(0.90)
        case .nagrand: return Color(red: 0.06, green: 0.14, blue: 0.20).opacity(0.88)
        case .darnassus: return Color(red: 0.08, green: 0.06, blue: 0.18).opacity(0.90)
        case .icecrown: return Color(red: 0.04, green: 0.09, blue: 0.18).opacity(0.90)
        case .hitfm: return Color(red: 0.05, green: 0.06, blue: 0.09).opacity(0.94)
        case .midnightVinyl: return Color(red: 0.09, green: 0.07, blue: 0.09).opacity(0.92)
        }
    }

    /// Unified rounded font design across all 12 themes so row alignment never shifts.
    var titleDesign: Font.Design {
        .rounded
    }

    var previewColors: [Color] {
        switch self {
        case .ghibli:        return [Color(red: 0.33, green: 0.67, blue: 0.92), Color(red: 0.97, green: 0.92, blue: 0.78), Color(red: 0.42, green: 0.76, blue: 0.44)]
        case .spiritedAway:  return [Color(red: 0.11, green: 0.12, blue: 0.28), Color(red: 0.56, green: 0.22, blue: 0.28), Color(red: 0.96, green: 0.68, blue: 0.34)]
        case .totoroNight:   return [Color(red: 0.04, green: 0.12, blue: 0.13), Color(red: 0.10, green: 0.30, blue: 0.22), Color(red: 0.62, green: 0.88, blue: 0.44)]
        case .laputaSky:     return [Color(red: 0.22, green: 0.56, blue: 0.92), Color(red: 0.76, green: 0.91, blue: 0.98), Color(red: 0.98, green: 0.95, blue: 0.86)]
        case .nagrand:       return [Color(red: 0.08, green: 0.16, blue: 0.30), Color(red: 0.14, green: 0.47, blue: 0.48), Color(red: 0.87, green: 0.68, blue: 0.36)]
        case .darnassus:     return [Color(red: 0.10, green: 0.08, blue: 0.24), Color(red: 0.34, green: 0.20, blue: 0.52), Color(red: 0.52, green: 0.86, blue: 0.96)]
        case .elwynnForest:  return [Color(red: 0.94, green: 0.78, blue: 0.48), Color(red: 0.76, green: 0.82, blue: 0.54), Color(red: 0.34, green: 0.58, blue: 0.32)]
        case .icecrown:      return [Color(red: 0.03, green: 0.08, blue: 0.18), Color(red: 0.10, green: 0.34, blue: 0.46), Color(red: 0.40, green: 0.92, blue: 0.84)]
        case .hitfm:         return [Color(red: 0.05, green: 0.05, blue: 0.08), Color(red: 0.96, green: 0.12, blue: 0.35), Color(red: 0.00, green: 0.84, blue: 0.96)]
        case .midnightVinyl: return [Color(red: 0.08, green: 0.06, blue: 0.09), Color(red: 0.24, green: 0.15, blue: 0.14), Color(red: 0.96, green: 0.67, blue: 0.36)]
        case .kyotoSakura:   return [Color(red: 0.96, green: 0.82, blue: 0.88), Color(red: 0.99, green: 0.94, blue: 0.96), Color(red: 0.89, green: 0.46, blue: 0.60)]
        case .morningMist:   return [Color(red: 0.84, green: 0.91, blue: 0.97), Color(red: 0.95, green: 0.97, blue: 0.99), Color(red: 0.76, green: 0.86, blue: 0.94)]
        }
    }

    func next() -> AppTheme {
        let all = Self.allCases
        guard let idx = all.firstIndex(of: self) else { return .ghibli }
        return all[(idx + 1) % all.count]
    }
}

final class ThemeManager: ObservableObject {
    @Published var current: AppTheme {
        didSet {
            UserDefaults.standard.set(current.rawValue, forKey: storageKey)
        }
    }

    private let storageKey = "auraradio.selectedTheme"

    init() {
        if let saved = UserDefaults.standard.string(forKey: "auraradio.selectedTheme"),
           let theme = AppTheme(rawValue: saved) {
            self.current = theme
        } else {
            self.current = .ghibli
        }
    }

    func cycleNext() {
        withAnimation(.easeInOut(duration: 0.42)) {
            current = current.next()
        }
    }

    func select(_ theme: AppTheme) {
        withAnimation(.easeInOut(duration: 0.42)) {
            current = theme
        }
    }
}
