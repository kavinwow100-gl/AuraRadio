import SwiftUI
import UIKit

struct NowPlayingView: View {
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var repository: StationRepository
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject var soundFX: SoundFXEngine
    @Environment(\.dismiss) private var dismiss

    @State private var showEQ = false
    @State private var showTimer = false
    @State private var showThemePicker = false
    @State private var isScrubbing = false
    @State private var scrubValue: TimeInterval = 0

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ZStack {
            ThemeBackdropView(theme: theme, isPlaying: player.state == .playing)

            VStack(spacing: 18) {
                // Drag indicator & Top Bar
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.down")
                            .font(.headline.weight(.bold))
                            .foregroundColor(theme.primaryText)
                            .frame(width: 38, height: 38)
                            .background(theme.cardBackground)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    VStack(spacing: 2) {
                        Text(player.isPlayingLocal ? "本地离线音乐" : (theme == .hitfm ? "ON AIR · LIVE" : "在线电台"))
                            .font(.system(.caption, design: theme.titleDesign).bold())
                            .foregroundColor(theme.accent)
                            .tracking(theme == .hitfm ? 1.8 : 0.4)

                        Text(theme.displayName)
                            .font(.caption2)
                            .foregroundColor(theme.secondaryText)
                    }

                    Spacer()

                    Button {
                        showThemePicker = true
                    } label: {
                        Image(systemName: "paintpalette.fill")
                            .font(.subheadline)
                            .foregroundColor(theme.primaryText)
                            .frame(width: 38, height: 38)
                            .background(theme.cardBackground)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                Spacer(minLength: 4)

                // Centerpiece Vinyl / Radio Emblem
                artworkDisc

                Spacer(minLength: 4)

                // Title, Subtitle & Favorite
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(player.currentTitle)
                            .font(.system(.title2, design: theme.titleDesign).bold())
                            .foregroundColor(theme.primaryText)
                            .lineLimit(2)

                        Text(player.currentSubtitle)
                            .font(.subheadline)
                            .foregroundColor(theme.secondaryText)
                            .lineLimit(2)
                    }

                    Spacer()

                    if let station = player.currentStation {
                        Button {
                            repository.toggleFavorite(station)
                            let gen = UIImpactFeedbackGenerator(style: .medium)
                            gen.impactOccurred()
                        } label: {
                            Image(systemName: repository.isFavorite(station) ? "heart.fill" : "heart")
                                .font(.title2)
                                .foregroundColor(repository.isFavorite(station) ? theme.accent : theme.secondaryText)
                                .frame(width: 46, height: 46)
                                .background(theme.cardBackground)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)

                // Status / Progress Area
                if player.isPlayingLocal {
                    localProgressSection
                } else {
                    radioStatusSection
                }

                // Transport Controls
                HStack(spacing: 34) {
                    if player.isPlayingLocal {
                        Button {
                            player.cycleLocalPlayMode()
                        } label: {
                            Image(systemName: player.localPlayMode.symbolName)
                                .font(.title3)
                                .foregroundColor(theme.secondaryText)
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        player.playPrevious()
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Image(systemName: "backward.end.fill")
                            .font(.system(size: 28))
                            .foregroundColor(theme.primaryText)
                    }
                    .buttonStyle(.plain)

                    Button {
                        player.togglePlayPause()
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [theme.accent, theme.secondaryAccent],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 74, height: 74)
                                .shadow(color: theme.accent.opacity(0.45), radius: 16, y: 6)

                            if player.state == .loading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: player.state == .playing ? "pause.fill" : "play.fill")
                                    .font(.system(size: 30, weight: .bold))
                                    .foregroundColor(.white)
                                    .offset(x: player.state == .playing ? 0 : 2)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    Button {
                        player.playNext()
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Image(systemName: "forward.end.fill")
                            .font(.system(size: 28))
                            .foregroundColor(theme.primaryText)
                    }
                    .buttonStyle(.plain)

                    if player.isPlayingLocal {
                        Color.clear.frame(width: 24, height: 24)
                    }
                }
                .padding(.vertical, 6)

                // Utility Dock: Sound FX, Sleep Timer, AirPlay
                HStack(spacing: 12) {
                    utilityPill(
                        icon: "slider.vertical.3",
                        label: soundFX.ambientMode == .off ? "音效" : soundFX.ambientMode.rawValue,
                        active: soundFX.ambientMode != .off || (player.isPlayingLocal && soundFX.selectedPreset != .flat)
                    ) {
                        showEQ = true
                    }

                    utilityPill(
                        icon: "moon.zzz.fill",
                        label: player.isSleepTimerActive ? player.formattedSleepRemaining : "定时关机",
                        active: player.isSleepTimerActive
                    ) {
                        showTimer = true
                    }

                    HStack(spacing: 4) {
                        AirPlayButton(tintColor: UIColor(theme.primaryText))
                            .frame(width: 28, height: 28)
                        Text("投送")
                            .font(.caption.weight(.medium))
                            .foregroundColor(theme.primaryText)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(theme.cardBackground)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(theme.cardBorder, lineWidth: 1))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 26)
            }
        }
        .sheet(isPresented: $showEQ) {
            EqualizerSheet(soundFX: soundFX)
                .environmentObject(player)
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showTimer) {
            SleepTimerSheet()
                .environmentObject(player)
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showThemePicker) {
            ThemePickerSheet()
                .environmentObject(themeManager)
        }
    }

    private var artworkDisc: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let angle = player.state == .playing
                ? (timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 18.0) / 18.0) * 360.0
                : 0.0

            ZStack {
                // Soft outer aura ring
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [theme.accent, theme.secondaryAccent, theme.accent.opacity(0.3), theme.accent],
                            center: .center
                        ),
                        lineWidth: 3
                    )
                    .frame(width: 238, height: 238)
                    .opacity(player.state == .playing ? 0.9 : 0.4)
                    .rotationEffect(.degrees(angle))

                // Main record / studio disc
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                theme.activeCardBackground,
                                theme.cardBackground.opacity(0.95)
                            ],
                            center: .center,
                            startRadius: 18,
                            endRadius: 112
                        )
                    )
                    .frame(width: 218, height: 218)
                    .shadow(color: Color.black.opacity(theme == .ghibli ? 0.14 : 0.45), radius: 22, y: 12)

                // Decorative vinyl grooves
                ForEach([175.0, 145.0, 116.0], id: \.self) { d in
                    Circle()
                        .stroke(theme.primaryText.opacity(0.08), lineWidth: 1)
                        .frame(width: d, height: d)
                }

                // Center core emblem
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [theme.accent, theme.secondaryAccent],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 86, height: 86)

                    if player.state == .playing {
                        LiveWaveBars(color: .white, isAnimating: true)
                            .scaleEffect(1.45)
                    } else {
                        Image(systemName: player.isPlayingLocal ? "music.note" : theme.iconName)
                            .font(.system(size: 30, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }

    private var localProgressSection: some View {
        VStack(spacing: 6) {
            Slider(
                value: Binding(
                    get: { isScrubbing ? scrubValue : player.currentTime },
                    set: { scrubValue = $0 }
                ),
                in: 0...max(1, player.duration),
                onEditingChanged: { editing in
                    isScrubbing = editing
                    if !editing {
                        player.seekLocal(to: scrubValue)
                    }
                }
            )
            .tint(theme.accent)

            HStack {
                Text(formatTime(isScrubbing ? scrubValue : player.currentTime))
                Spacer()
                Text(formatTime(player.duration))
            }
            .font(.caption.monospacedDigit())
            .foregroundColor(theme.secondaryText)
        }
        .padding(.horizontal, 24)
    }

    private var radioStatusSection: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(statusDotColor)
                .frame(width: 8, height: 8)

            Text(player.state.statusLabel)
                .font(.caption.weight(.medium))
                .foregroundColor(theme.secondaryText)
                .lineLimit(1)

            Spacer()

            if case .failed = player.state {
                Button {
                    player.reconnectCurrentStation()
                } label: {
                    Label("重新连接", systemImage: "arrow.clockwise")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(theme.accent)
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            } else if soundFX.ambientMode != .off {
                Label(soundFX.ambientMode.rawValue, systemImage: soundFX.ambientMode.symbolName)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(theme.secondaryAccent)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(theme.cardBorder, lineWidth: 1)
        )
        .padding(.horizontal, 24)
    }

    private var statusDotColor: Color {
        switch player.state {
        case .playing: return .green
        case .loading: return .orange
        case .failed: return .red
        default: return theme.secondaryText
        }
    }

    private func utilityPill(icon: String, label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                Text(label)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 10)
            .background(active ? theme.accent : theme.cardBackground)
            .foregroundColor(active ? .white : theme.primaryText)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(active ? theme.accent : theme.cardBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite && seconds >= 0 else { return "0:00" }
        let total = Int(seconds)
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
