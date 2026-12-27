import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case ghibli
    case nagrand
    case hitfm
    case midnightVinyl

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .ghibli: return "风之谷"
        case .nagrand: return "纳格兰"
        case .hitfm: return "HitFM 88.7"
        case .midnightVinyl: return "深夜黑胶"
        }
    }

    var subtitle: String {
        switch self {
        case .ghibli: return "宫崎骏晴空与青草坡"
        case .nagrand: return "艾泽拉斯浮空岛与翡翠瀑"
        case .hitfm: return "霓虹都市脉冲调频电波"
        case .midnightVinyl: return "暖琥珀电子管助眠夜色"
        }
    }

    var shortTag: String {
        switch self {
        case .ghibli: return "动漫"
        case .nagrand: return "唯美"
        case .hitfm: return "潮流"
        case .midnightVinyl: return "夜听"
        }
    }

    var iconName: String {
        switch self {
        case .ghibli: return "cloud.sun.fill"
        case .nagrand: return "sparkles"
        case .hitfm: return "waveform.path.ecg"
        case .midnightVinyl: return "moon.stars.fill"
        }
    }

    var preferredColorScheme: ColorScheme {
        switch self {
        case .ghibli: return .light
        case .nagrand, .hitfm, .midnightVinyl: return .dark
        }
    }

    var accent: Color {
        switch self {
        case .ghibli: return Color(red: 0.88, green: 0.45, blue: 0.34)       // 夕阳珊瑚橘
        case .nagrand: return Color(red: 0.34, green: 0.89, blue: 0.72)      // 翡翠流光青
        case .hitfm: return Color(red: 1.00, green: 0.14, blue: 0.36)        // HitFM 霓虹电红
        case .midnightVinyl: return Color(red: 0.96, green: 0.67, blue: 0.36) // 暖琥珀金
        }
    }

    var secondaryAccent: Color {
        switch self {
        case .ghibli: return Color(red: 0.25, green: 0.62, blue: 0.45)       // 森林青草绿
        case .nagrand: return Color(red: 0.95, green: 0.79, blue: 0.45)      // 暮光鎏金
        case .hitfm: return Color(red: 0.00, green: 0.92, blue: 1.00)        // 赛博激光蓝
        case .midnightVinyl: return Color(red: 0.68, green: 0.56, blue: 0.88) // 静谧星紫
        }
    }

    var primaryText: Color {
        switch self {
        case .ghibli: return Color(red: 0.13, green: 0.22, blue: 0.18)
        case .nagrand: return Color(red: 0.95, green: 0.98, blue: 0.96)
        case .hitfm: return Color.white
        case .midnightVinyl: return Color(red: 0.96, green: 0.92, blue: 0.86)
        }
    }

    var secondaryText: Color {
        switch self {
        case .ghibli: return Color(red: 0.26, green: 0.38, blue: 0.33).opacity(0.82)
        case .nagrand: return Color(red: 0.78, green: 0.90, blue: 0.88).opacity(0.82)
        case .hitfm: return Color(white: 0.72)
        case .midnightVinyl: return Color(red: 0.78, green: 0.70, blue: 0.62).opacity(0.84)
        }
    }

    var cardBackground: Color {
        switch self {
        case .ghibli: return Color(red: 1.00, green: 0.99, blue: 0.96).opacity(0.76)
        case .nagrand: return Color(red: 0.07, green: 0.17, blue: 0.24).opacity(0.58)
        case .hitfm: return Color(red: 0.09, green: 0.10, blue: 0.14).opacity(0.82)
        case .midnightVinyl: return Color(red: 0.14, green: 0.11, blue: 0.13).opacity(0.78)
        }
    }

    var activeCardBackground: Color {
        switch self {
        case .ghibli: return Color(red: 1.00, green: 0.97, blue: 0.91).opacity(0.92)
        case .nagrand: return Color(red: 0.10, green: 0.28, blue: 0.34).opacity(0.78)
        case .hitfm: return Color(red: 0.16, green: 0.07, blue: 0.13).opacity(0.92)
        case .midnightVinyl: return Color(red: 0.22, green: 0.16, blue: 0.15).opacity(0.88)
        }
    }

    var cardBorder: Color {
        switch self {
        case .ghibli: return Color.white.opacity(0.72)
        case .nagrand: return Color(red: 0.45, green: 0.92, blue: 0.80).opacity(0.28)
        case .hitfm: return Color(red: 1.00, green: 0.14, blue: 0.36).opacity(0.32)
        case .midnightVinyl: return Color(red: 0.96, green: 0.67, blue: 0.36).opacity(0.24)
        }
    }

    var tabBarBackground: Color {
        switch self {
        case .ghibli: return Color(red: 0.99, green: 0.97, blue: 0.93).opacity(0.88)
        case .nagrand: return Color(red: 0.06, green: 0.14, blue: 0.20).opacity(0.86)
        case .hitfm: return Color(red: 0.05, green: 0.06, blue: 0.09).opacity(0.94)
        case .midnightVinyl: return Color(red: 0.09, green: 0.07, blue: 0.09).opacity(0.92)
        }
    }

    var titleDesign: Font.Design {
        switch self {
        case .ghibli: return .rounded
        case .nagrand: return .serif
        case .hitfm: return .monospaced
        case .midnightVinyl: return .serif
        }
    }

    var previewColors: [Color] {
        switch self {
        case .ghibli:
            return [Color(red: 0.33, green: 0.67, blue: 0.92), Color(red: 0.97, green: 0.92, blue: 0.78), Color(red: 0.42, green: 0.76, blue: 0.44)]
        case .nagrand:
            return [Color(red: 0.08, green: 0.16, blue: 0.30), Color(red: 0.14, green: 0.47, blue: 0.48), Color(red: 0.87, green: 0.68, blue: 0.36)]
        case .hitfm:
            return [Color(red: 0.05, green: 0.05, blue: 0.08), Color(red: 0.96, green: 0.12, blue: 0.35), Color(red: 0.00, green: 0.84, blue: 0.96)]
        case .midnightVinyl:
            return [Color(red: 0.08, green: 0.06, blue: 0.09), Color(red: 0.24, green: 0.15, blue: 0.14), Color(red: 0.96, green: 0.67, blue: 0.36)]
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
