import SwiftUI
import UIKit

struct SleepTimerSheet: View {
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss

    @State private var customMinutes: Int = 25

    private let presets = [15, 30, 45, 60, 90]

    var body: some View {
        NavigationView {
            List {
                if player.isSleepTimerActive {
                    Section {
                        HStack {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("定时关机已开启")
                                        .font(.headline)
                                    Text("最后 15 秒自动轻柔淡出音量")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            } icon: {
                                Image(systemName: "moon.zzz.fill")
                                    .foregroundColor(themeManager.current.accent)
                            }

                            Spacer()

                            Text(player.formattedSleepRemaining)
                                .font(.system(.title3, design: .monospaced).bold())
                                .foregroundColor(themeManager.current.accent)
                        }

                        Button(role: .destructive) {
                            player.setSleepTimer(minutes: 0)
                            dismiss()
                        } label: {
                            Label("取消定时关机", systemImage: "xmark.circle")
                        }
                    }
                }

                Section(header: Text("快捷时长")) {
                    ForEach(presets, id: \.self) { minutes in
                        Button {
                            player.setSleepTimer(minutes: minutes)
                            let gen = UIImpactFeedbackGenerator(style: .light)
                            gen.impactOccurred()
                            dismiss()
                        } label: {
                            HStack {
                                Text("\(minutes) 分钟后停止播放")
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "timer")
                                    .foregroundColor(themeManager.current.accent)
                            }
                        }
                    }
                }

                Section(header: Text("自定义时长")) {
                    Stepper(value: $customMinutes, in: 5...180, step: 5) {
                        Text("\(customMinutes) 分钟")
                            .font(.headline)
                    }

                    Button {
                        player.setSleepTimer(minutes: customMinutes)
                        dismiss()
                    } label: {
                        HStack {
                            Spacer()
                            Text("开启 \(customMinutes) 分钟定时")
                                .font(.headline)
                                .foregroundColor(themeManager.current.accent)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("定时关机")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}
