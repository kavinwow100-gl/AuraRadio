import SwiftUI
import UIKit

enum RootTab: Int, CaseIterable, Identifiable {
    case radio
    case favorites
    case localMusic

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .radio: return "电台"
        case .favorites: return "收藏"
        case .localMusic: return "本地音乐"
        }
    }

    var icon: String {
        switch self {
        case .radio: return "radio"
        case .favorites: return "heart"
        case .localMusic: return "music.note.list"
        }
    }

    var selectedIcon: String {
        switch self {
        case .radio: return "radio.fill"
        case .favorites: return "heart.fill"
        case .localMusic: return "music.note.house.fill"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var repository: StationRepository
    @EnvironmentObject var localMusic: LocalMusicManager
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var themeManager: ThemeManager

    @State private var selectedTab: RootTab = .radio
    @State private var showNowPlaying = false
    @State private var showThemePicker = false
    @State private var showSleepTimer = false
    @State private var showEqualizer = false

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ZStack(alignment: .bottom) {
            ThemeBackdropView(theme: theme, isPlaying: player.state == .playing)

            VStack(spacing: 10) {
                topHeaderBar

                Group {
                    switch selectedTab {
                    case .radio:
                        RadioListView()
                    case .favorites:
                        FavoritesView()
                    case .localMusic:
                        LocalMusicView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // Floating Mini-Player + Custom Themed Tab Bar
            VStack(spacing: 8) {
                MiniPlayerBar {
                    showNowPlaying = true
                }
                .padding(.horizontal, 12)

                customTabBar
            }
        }
        .preferredColorScheme(theme.preferredColorScheme)
        .sheet(isPresented: $showNowPlaying) {
            NowPlayingView(soundFX: player.soundFX)
                .environmentObject(player)
                .environmentObject(repository)
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showThemePicker) {
            ThemePickerSheet()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showSleepTimer) {
            SleepTimerSheet()
                .environmentObject(player)
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showEqualizer) {
            EqualizerSheet(soundFX: player.soundFX)
                .environmentObject(player)
                .environmentObject(themeManager)
        }
    }

    private var topHeaderBar: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 7) {
                    Text(theme == .hitfm ? "AURA FM 88.7" : "风听电台")
                        .font(.system(.title2, design: theme.titleDesign).bold())
                        .foregroundColor(theme.primaryText)

                    if theme == .hitfm {
                        Text("LIVE")
                            .font(.system(size: 9, weight: .black, design: .monospaced))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(theme.accent)
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                    }
                }

                Text(theme.subtitle)
                    .font(.caption2)
                    .foregroundColor(theme.secondaryText)
            }

            Spacer()

            // Sound FX quick button
            Button {
                showEqualizer = true
            } label: {
                Image(systemName: "slider.vertical.3")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(player.soundFX.ambientMode != .off ? .white : theme.primaryText)
                    .frame(width: 34, height: 34)
                    .background(player.soundFX.ambientMode != .off ? theme.accent : theme.cardBackground)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(theme.cardBorder, lineWidth: 1))
            }
            .buttonStyle(.plain)

            // Sleep timer quick button
            Button {
                showSleepTimer = true
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "moon.zzz.fill")
                        .font(.caption.weight(.semibold))
                    if player.isSleepTimerActive {
                        Text(player.formattedSleepRemaining)
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                    }
                }
                .foregroundColor(player.isSleepTimerActive ? .white : theme.primaryText)
                .padding(.horizontal, player.isSleepTimerActive ? 9 : 0)
                .frame(minWidth: 34, minHeight: 34)
                .background(player.isSleepTimerActive ? theme.accent : theme.cardBackground)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(theme.cardBorder, lineWidth: 1))
            }
            .buttonStyle(.plain)

            // One-tap Theme Switcher pill (Tap = instant cycle, Long Press = full theme picker)
            HStack(spacing: 5) {
                Image(systemName: theme.iconName)
                    .font(.caption.weight(.bold))
                Text(theme.displayName)
                    .font(.caption.weight(.semibold))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(theme.accent)
            .foregroundColor(.white)
            .clipShape(Capsule())
            .shadow(color: theme.accent.opacity(0.35), radius: 6, y: 2)
            .onTapGesture {
                themeManager.cycleNext()
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            .onLongPressGesture(minimumDuration: 0.45) {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                showThemePicker = true
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(RootTab.allCases) { tab in
                let isSelected = (selectedTab == tab)
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                            .font(.system(size: 19, weight: isSelected ? .bold : .regular))
                            .foregroundColor(isSelected ? theme.accent : theme.secondaryText)

                        Text(tab.title)
                            .font(.system(size: 11, weight: isSelected ? .bold : .medium))
                            .foregroundColor(isSelected ? theme.accent : theme.secondaryText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 4)
        .background(
            theme.tabBarBackground
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(
            Rectangle()
                .fill(theme.cardBorder)
                .frame(height: 0.6),
            alignment: .top
        )
    }
}
