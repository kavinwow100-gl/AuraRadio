import SwiftUI

struct MiniPlayerBar: View {
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var themeManager: ThemeManager
    var onTapExpand: () -> Void

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        HStack(spacing: 12) {
            // Animated disc / wave emblem
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [theme.accent, theme.secondaryAccent],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)

                if player.state == .loading {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.85)
                } else if player.state == .playing {
                    LiveWaveBars(color: .white, isAnimating: true)
                } else {
                    Image(systemName: player.isPlayingLocal ? "music.note" : "radio")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(player.currentTitle)
                        .font(.system(.subheadline, design: theme.titleDesign).weight(.semibold))
                        .foregroundColor(theme.primaryText)
                        .lineLimit(1)

                    if player.isSleepTimerActive {
                        Text(player.formattedSleepRemaining)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .background(theme.accent.opacity(0.22))
                            .foregroundColor(theme.accent)
                            .clipShape(Capsule())
                    }
                }

                Group {
                    if case .failed(let msg) = player.state {
                        Text(msg)
                            .foregroundColor(.red)
                    } else if player.state == .loading {
                        Text("正在缓冲连接...")
                            .foregroundColor(theme.accent)
                    } else {
                        Text(player.currentSubtitle)
                            .foregroundColor(theme.secondaryText)
                    }
                }
                .font(.caption)
                .lineLimit(1)
            }

            Spacer(minLength: 4)

            Button {
                player.togglePlayPause()
            } label: {
                Image(systemName: player.state == .playing ? "pause.fill" : "play.fill")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(theme.primaryText)
                    .frame(width: 38, height: 38)
                    .background(theme.accent.opacity(0.16))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            Button {
                player.playNext()
            } label: {
                Image(systemName: "forward.end.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.secondaryText)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.activeCardBackground)
                .shadow(color: Color.black.opacity(theme.preferredColorScheme == .light ? 0.12 : 0.35), radius: 14, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(theme.cardBorder, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            onTapExpand()
        }
    }
}
