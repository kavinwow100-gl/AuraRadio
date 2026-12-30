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
    @State private var selectedCategoryKey: String = StationRepository.allCategoryKey
    @State private var showNowPlaying = false
    @State private var showThemePicker = false
    @State private var showSleepTimer = false
    @State private var showEqualizer = false
    @State private var showScanner = false

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ZStack(alignment: .bottom) {
            ThemeBackdropView(theme: theme, isPlaying: player.state == .playing)

            VStack(spacing: 10) {
                topHeaderBar

                Group {
                    switch selectedTab {
                    case .radio:
                        RadioListView(selectedCategoryKey: $selectedCategoryKey)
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
        .sheet(isPresented: $showScanner) {
            StationScannerSheet(currentCategoryKey: selectedCategoryKey)
                .environmentObject(repository)
                .environmentObject(player)
                .environmentObject(themeManager)
        }
    }

    private var topHeaderBar: some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 2) {
                Text("风听电台")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(theme.primaryText)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)

                Text(theme.subtitle)
                    .font(.system(size: 10))
                    .foregroundColor(theme.secondaryText)
                    .lineLimit(1)
            }
            .layoutPriority(1)

            Spacer(minLength: 4)

            // Sound FX quick button
            Button {
                showEqualizer = true
            } label: {
                Image(systemName: "slider.vertical.3")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(player.soundFX.ambientMode != .off ? .white : theme.primaryText)
                    .frame(width: 32, height: 32)
                    .background(player.soundFX.ambientMode != .off ? theme.accent : theme.cardBackground)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(theme.cardBorder, lineWidth: 1))
            }
            .buttonStyle(.plain)

            // Sleep timer quick button
            Button {
                showSleepTimer = true
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: "moon.zzz.fill")
                        .font(.caption.weight(.semibold))
                    if player.isSleepTimerActive {
                        Text(player.formattedSleepRemaining)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .lineLimit(1)
                    }
                }
                .fixedSize(horizontal: true, vertical: false)
                .foregroundColor(player.isSleepTimerActive ? .white : theme.primaryText)
                .padding(.horizontal, player.isSleepTimerActive ? 7 : 0)
                .frame(minWidth: 32, minHeight: 32)
                .background(player.isSleepTimerActive ? theme.accent : theme.cardBackground)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(theme.cardBorder, lineWidth: 1))
            }
            .buttonStyle(.plain)

            // Station Scanner quick button (right beside Sleep Timer)
            Button {
                showScanner = true
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            } label: {
                Image(systemName: "stethoscope")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(theme.primaryText)
                    .frame(width: 32, height: 32)
                    .background(theme.cardBackground)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(theme.cardBorder, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("电台扫描与清理")

            // One-tap Theme Switcher pill (Tap = instant cycle, Long Press = full 12-theme picker)
            HStack(spacing: 4) {
                Image(systemName: theme.iconName)
                    .font(.system(size: 11, weight: .bold))
                Text(theme.displayName)
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
            }
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 9)
            .frame(height: 32)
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
        .frame(height: 44)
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
