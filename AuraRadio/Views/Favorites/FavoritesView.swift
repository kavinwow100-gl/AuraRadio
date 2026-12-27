import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var repository: StationRepository
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var themeManager: ThemeManager

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Recently played horizontal strip
                if !repository.recentStations.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("最近收听")
                            .font(.system(.headline, design: theme.titleDesign))
                            .foregroundColor(theme.primaryText)
                            .padding(.horizontal, 16)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(repository.recentStations) { station in
                                    let isCurrent = player.currentStation?.id == station.id
                                    Button {
                                        player.playStation(station, in: repository.recentStations)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack {
                                                Image(systemName: isCurrent && player.state == .playing ? "waveform" : "clock.arrow.circlepath")
                                                    .font(.caption)
                                                    .foregroundColor(isCurrent ? .white : theme.accent)
                                                Spacer()
                                                Text(station.category)
                                                    .font(.caption2)
                                                    .foregroundColor(isCurrent ? .white.opacity(0.85) : theme.secondaryText)
                                                    .lineLimit(1)
                                            }
                                            Text(station.name)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundColor(isCurrent ? .white : theme.primaryText)
                                                .lineLimit(2)
                                                .multilineTextAlignment(.leading)
                                        }
                                        .padding(12)
                                        .frame(width: 142, height: 84, alignment: .topLeading)
                                        .background(
                                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                .fill(isCurrent ? theme.accent : theme.cardBackground)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                .stroke(theme.cardBorder, lineWidth: 1)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }

                // Favorites section
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("我的收藏")
                            .font(.system(.headline, design: theme.titleDesign))
                            .foregroundColor(theme.primaryText)
                        Spacer()
                        if !repository.favoriteStations.isEmpty {
                            Text("\(repository.favoriteStations.count) 个电台")
                                .font(.caption)
                                .foregroundColor(theme.secondaryText)
                        }
                    }
                    .padding(.horizontal, 16)

                    if repository.favoriteStations.isEmpty {
                        VStack(spacing: 14) {
                            Image(systemName: "heart.text.square")
                                .font(.system(size: 44))
                                .foregroundColor(theme.accent.opacity(0.75))

                            Text("还没有收藏电台")
                                .font(.headline)
                                .foregroundColor(theme.primaryText)

                            Text("在「电台」列表点击右侧爱心即可常驻收藏，方便一键切台。")
                                .font(.subheadline)
                                .foregroundColor(theme.secondaryText)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)

                            Button {
                                player.playRandomStation()
                            } label: {
                                Label("随机听一个电台", systemImage: "dice.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 10)
                                    .background(theme.accent)
                                    .foregroundColor(.white)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 4)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 42)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(theme.cardBackground)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(theme.cardBorder, lineWidth: 1)
                        )
                        .padding(.horizontal, 16)
                    } else {
                        LazyVStack(spacing: 9) {
                            ForEach(repository.favoriteStations) { station in
                                StationRowCard(
                                    station: station,
                                    isCurrent: player.currentStation?.id == station.id,
                                    isPlaying: player.currentStation?.id == station.id && player.state == .playing,
                                    isLoading: player.currentStation?.id == station.id && player.state == .loading,
                                    isFavorite: true,
                                    theme: theme,
                                    onPlay: {
                                        if player.currentStation?.id == station.id {
                                            player.togglePlayPause()
                                        } else {
                                            player.playStation(station, in: repository.favoriteStations)
                                        }
                                    },
                                    onToggleFavorite: {
                                        repository.toggleFavorite(station)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
            }
            .padding(.top, 4)
            .padding(.bottom, 155)
        }
    }
}
