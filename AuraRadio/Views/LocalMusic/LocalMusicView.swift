import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct LocalMusicView: View {
    @EnvironmentObject var localMusic: LocalMusicManager
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var themeManager: ThemeManager

    @State private var showFileImporter = false
    @State private var searchText = ""

    private var theme: AppTheme { themeManager.current }

    private var filteredTracks: [LocalTrack] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return localMusic.tracks }
        return localMusic.tracks.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed) ||
            $0.artist.localizedCaseInsensitiveContains(trimmed) ||
            $0.fileExtension.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            // Top action bar: Import + Scan + Play Mode
            HStack(spacing: 10) {
                Button {
                    showFileImporter = true
                } label: {
                    Label("导入本地音频", systemImage: "folder.badge.plus")
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(theme.accent)
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)

                Button {
                    player.cycleLocalPlayMode()
                    let gen = UIImpactFeedbackGenerator(style: .light)
                    gen.impactOccurred()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: player.localPlayMode.symbolName)
                        Text(player.localPlayMode.rawValue)
                    }
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 10)
                    .background(theme.cardBackground)
                    .foregroundColor(theme.primaryText)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(theme.cardBorder, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    localMusic.refreshLibrary()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(theme.primaryText)
                        .frame(width: 36, height: 36)
                        .background(theme.cardBackground)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(theme.cardBorder, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("刷新本地目录")
            }
            .padding(.horizontal, 16)

            if let notice = localMusic.importMessage {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(theme.secondaryAccent)
                    Text(notice)
                        .font(.caption)
                        .foregroundColor(theme.primaryText)
                    Spacer()
                    Button {
                        localMusic.importMessage = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.caption2)
                            .foregroundColor(theme.secondaryText)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(theme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.horizontal, 16)
            }

            if !localMusic.tracks.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(theme.secondaryText)
                    TextField("搜索本地曲目（共 \(localMusic.tracks.count) 首）", text: $searchText)
                        .font(.subheadline)
                        .foregroundColor(theme.primaryText)
                        .autocorrectionDisabled()
                    if !searchText.isEmpty {
                        Button { searchText = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(theme.secondaryText)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(theme.cardBackground))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(theme.cardBorder, lineWidth: 1))
                .padding(.horizontal, 16)
            }

            if localMusic.tracks.isEmpty {
                ScrollView {
                    VStack(spacing: 16) {
                        Image(systemName: "music.note.house.fill")
                            .font(.system(size: 46))
                            .foregroundColor(theme.accent)

                        Text("离线本地音乐库")
                            .font(.system(.title3, design: theme.titleDesign).bold())
                            .foregroundColor(theme.primaryText)

                        Text("支持原生解码 MP3、FLAC、M4A、ALAC、AAC、WAV、AIFF、CAF、M4B 有声书、OPUS、MP4 音频等格式，支持 6 段均衡器与空间混响。")
                            .font(.subheadline)
                            .foregroundColor(theme.secondaryText)
                            .multilineTextAlignment(.center)

                        VStack(alignment: .leading, spacing: 8) {
                            Label("方式一：点击上方「导入本地音频」从 iPhone 文件 App 批量选择", systemImage: "1.circle.fill")
                            Label("方式二：在「文件」App → 我的 iPhone → 风听电台 中直接拷入歌曲，再点右上角刷新", systemImage: "2.circle.fill")
                        }
                        .font(.caption)
                        .foregroundColor(theme.secondaryText)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(theme.cardBackground.opacity(0.65))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(22)
                    .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(theme.cardBackground))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(theme.cardBorder, lineWidth: 1))
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 150)
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 9) {
                        ForEach(filteredTracks) { track in
                            let isCurrent = player.currentLocalTrack?.id == track.id
                            let isPlaying = isCurrent && player.state == .playing
                            localTrackRow(track: track, isCurrent: isCurrent, isPlaying: isPlaying)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 155)
                }
            }
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: LocalMusicManager.supportedContentTypes,
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                localMusic.importFiles(from: urls)
            case .failure(let error):
                localMusic.importMessage = "导入取消或失败：\(error.localizedDescription)"
            }
        }
    }

    private func localTrackRow(track: LocalTrack, isCurrent: Bool, isPlaying: Bool) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isCurrent ? theme.accent : theme.secondaryAccent.opacity(0.16))
                    .frame(width: 44, height: 44)

                if isPlaying {
                    LiveWaveBars(color: .white, isAnimating: true)
                } else {
                    Image(systemName: isCurrent ? "pause.fill" : "music.note")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(isCurrent ? .white : theme.secondaryAccent)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(track.title)
                    .font(.system(.subheadline, design: theme.titleDesign).weight(isCurrent ? .bold : .medium))
                    .foregroundColor(isCurrent ? theme.accent : theme.primaryText)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(track.formatBadge)
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1.5)
                        .background(track.fileExtension == "flac" ? theme.secondaryAccent.opacity(0.24) : theme.accent.opacity(0.16))
                        .foregroundColor(track.fileExtension == "flac" ? theme.secondaryAccent : theme.accent)
                        .clipShape(Capsule())

                    Text(track.artist)
                        .font(.caption2)
                        .foregroundColor(theme.secondaryText)
                        .lineLimit(1)

                    Text("· \(track.formattedDuration)")
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(theme.secondaryText)
                }
            }

            Spacer(minLength: 4)

            Menu {
                Button {
                    player.playLocalTrack(track, in: filteredTracks)
                } label: {
                    Label("播放", systemImage: "play.fill")
                }

                Button(role: .destructive) {
                    if player.currentLocalTrack?.id == track.id {
                        player.pausePlayback()
                    }
                    localMusic.deleteTrack(track)
                } label: {
                    Label("删除本地文件", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundColor(theme.secondaryText)
                    .frame(width: 34, height: 34)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isCurrent ? theme.activeCardBackground : theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(isCurrent ? theme.accent.opacity(0.65) : theme.cardBorder, lineWidth: isCurrent ? 1.4 : 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if isCurrent {
                player.togglePlayPause()
            } else {
                player.playLocalTrack(track, in: filteredTracks)
            }
        }
    }
}
