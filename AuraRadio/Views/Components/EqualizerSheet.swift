import SwiftUI
import UIKit

struct EqualizerSheet: View {
    @EnvironmentObject var player: AudioPlayerManager
    @ObservedObject var soundFX: SoundFXEngine
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 18) {
                    // 1. Ambient Soundscape (Works on BOTH Radio and Local Music)
                    ambientCard

                    // 2. Online Radio Audio Session Mode
                    radioModeCard

                    // 3. 6-Band EQ & Reverb (Real-time DSP on Local Music)
                    eqCard
                }
                .padding(16)
            }
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("音效与氛围")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    private var ambientCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("实景氛围叠加", systemImage: "waveform.and.magnifyingglass")
                    .font(.headline)
                Spacer()
                Text("电台 & 本地通用")
                    .font(.caption2.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(themeManager.current.accent.opacity(0.16))
                    .foregroundColor(themeManager.current.accent)
                    .clipShape(Capsule())
            }

            Text("在收听电台或音乐时叠加柔和环境白噪音，助眠、专注或营造黑胶氛围。")
                .font(.caption)
                .foregroundColor(.secondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(AmbientSoundscape.allCases) { mode in
                    let isSelected = (soundFX.ambientMode == mode)
                    Button {
                        soundFX.ambientMode = mode
                        let gen = UIImpactFeedbackGenerator(style: .light)
                        gen.impactOccurred()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: mode.symbolName)
                                .font(.body)
                                .foregroundColor(isSelected ? .white : themeManager.current.accent)
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(mode.rawValue)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(isSelected ? .white : .primary)
                                Text(mode.shortHint)
                                    .font(.caption2)
                                    .foregroundColor(isSelected ? .white.opacity(0.85) : .secondary)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(isSelected ? themeManager.current.accent : Color(UIColor.tertiarySystemGroupedBackground))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            if soundFX.ambientMode != .off {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("氛围音量")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(Int(soundFX.ambientVolume * 100))%")
                            .font(.caption.monospacedDigit())
                            .foregroundColor(.secondary)
                    }
                    Slider(value: $soundFX.ambientVolume, in: 0.05...0.85)
                        .tint(themeManager.current.accent)
                }
                .padding(.top, 4)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
    }

    private var radioModeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("在线电台听感模式", systemImage: "antenna.radiowaves.left.and.right")
                .font(.headline)

            Picker("电台听感", selection: $player.radioAudioMode) {
                ForEach(RadioAudioMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            Text(player.radioAudioMode == .music
                 ? "高保真宽频输出，适合音乐台、HitFM 与轻音乐电台。"
                 : "iOS 播音语音优化模式，适合新闻台、交通台、评书与谈话节目。")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
    }

    private var eqCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("6 段均衡器 & 空间混响", systemImage: "slider.vertical.3")
                    .font(.headline)
                Spacer()
                Toggle("", isOn: $soundFX.eqEnabled)
                    .labelsHidden()
                    .tint(themeManager.current.accent)
            }

            if player.isPlayingRadio {
                HStack(spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.orange)
                    Text("iOS 系统限制 HLS 直播流不支持实时 EQ 滤镜，此 6 段均衡器与空间混响在「本地音乐」播放 MP3/FLAC 时全频段实时生效。")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(10)
                .background(Color.orange.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(EQPreset.selectablePresets) { preset in
                        let active = (soundFX.selectedPreset == preset)
                        Button {
                            soundFX.applyPreset(preset)
                        } label: {
                            Text(preset.rawValue)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(active ? themeManager.current.accent : Color(UIColor.tertiarySystemGroupedBackground))
                                .foregroundColor(active ? .white : .primary)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // 6-band interactive sliders
            VStack(spacing: 10) {
                ForEach(0..<SoundFXEngine.bandLabels.count, id: \.self) { idx in
                    HStack(spacing: 10) {
                        Text(SoundFXEngine.bandLabels[idx])
                            .font(.caption.monospacedDigit())
                            .foregroundColor(.secondary)
                            .frame(width: 44, alignment: .leading)

                        Slider(
                            value: Binding(
                                get: { soundFX.bandGains[idx] },
                                set: { soundFX.setBandGain(index: idx, gain: $0) }
                            ),
                            in: -12...12,
                            step: 0.5
                        )
                        .tint(themeManager.current.accent)
                        .disabled(!soundFX.eqEnabled)

                        Text(String(format: "%+.1f", soundFX.bandGains[idx]))
                            .font(.caption.monospacedDigit())
                            .foregroundColor(.secondary)
                            .frame(width: 42, alignment: .trailing)
                    }
                }
            }
            .opacity(soundFX.eqEnabled ? 1.0 : 0.45)

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("空间混响 (音乐厅感)")
                        .font(.subheadline)
                    Spacer()
                    Text("\(Int(soundFX.reverbMix))%")
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.secondary)
                }
                Slider(value: $soundFX.reverbMix, in: 0...35, step: 1)
                    .tint(themeManager.current.accent)
            }

            Button {
                soundFX.resetEQ()
            } label: {
                Text("重置为原声平坦曲线")
                    .font(.footnote.weight(.medium))
                    .foregroundColor(themeManager.current.accent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(themeManager.current.accent.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
    }
}
