import SwiftUI
import UIKit

struct StationScannerSheet: View {
    @EnvironmentObject var repository: StationRepository
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var themeManager: ThemeManager
    @StateObject private var scanner = StationScanner()
    @Environment(\.dismiss) private var dismiss

    let currentCategoryKey: String

    @State private var scanScopeAll: Bool = false
    @State private var cleanedNotice: String?

    private var targetStations: [RadioStation] {
        if scanScopeAll {
            return repository.allStations
        }
        return repository.stations(for: currentCategoryKey, searchText: "")
    }

    var body: some View {
        NavigationView {
            List {
                // Scope & Action Section
                Section(
                    header: Text("扫描范围"),
                    footer: Text("后台并发检测电台流连通性，不会打断当前收听。建议按分类分批检测速度更快。")
                ) {
                    Picker("扫描范围", selection: $scanScopeAll) {
                        Text("当前分类「\(currentCategoryKey)」(\(repository.stationCount(for: currentCategoryKey)))").tag(false)
                        Text("全部电台 (\(repository.allStations.count))").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .disabled(scanner.isScanning)

                    if scanner.isScanning {
                        VStack(alignment: .leading, spacing: 8) {
                            ProgressView(value: Double(scanner.scannedCount), total: Double(max(1, scanner.totalCount)))
                                .tint(themeManager.current.accent)

                            HStack {
                                Text("进度 \(scanner.scannedCount) / \(scanner.totalCount)")
                                    .font(.caption.monospacedDigit())
                                Spacer()
                                Text("可用 \(scanner.reachableCount)")
                                    .font(.caption.bold())
                                    .foregroundColor(.green)
                                Text("· 失效 \(scanner.failedResults.count)")
                                    .font(.caption.bold())
                                    .foregroundColor(.red)
                            }
                        }
                        .padding(.vertical, 4)

                        Button(role: .destructive) {
                            scanner.stopScan()
                        } label: {
                            HStack {
                                Spacer()
                                Label("停止扫描", systemImage: "stop.circle.fill")
                                    .font(.headline)
                                Spacer()
                            }
                        }
                    } else {
                        Button {
                            cleanedNotice = nil
                            scanner.startScan(stations: targetStations)
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        } label: {
                            HStack {
                                Spacer()
                                Label("开始扫描 \(targetStations.count) 个电台", systemImage: "waveform.path.ecg")
                                    .font(.headline)
                                    .foregroundColor(themeManager.current.accent)
                                Spacer()
                            }
                        }
                        .disabled(targetStations.isEmpty)
                    }
                }

                if let notice = cleanedNotice {
                    Section {
                        Label(notice, systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                }

                // Scan Results & Clean Button
                if !scanner.failedResults.isEmpty {
                    Section(header: Text("检测到 \(scanner.failedResults.count) 个播放失败电台")) {
                        if !scanner.isScanning {
                            Button(role: .destructive) {
                                let idsToRemove = Set(scanner.failedResults.map { $0.station.id })
                                if let playingId = player.currentStation?.id, idsToRemove.contains(playingId) {
                                    player.pausePlayback()
                                }
                                repository.removeStations(idsToRemove)
                                cleanedNotice = "已成功清理 \(idsToRemove.count) 个失效电台"
                                scanner.clearFailures()
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            } label: {
                                HStack {
                                    Spacer()
                                    Label("一键清理这 \(scanner.failedResults.count) 个失效电台", systemImage: "trash.fill")
                                        .font(.headline)
                                    Spacer()
                                }
                            }
                        }

                        ForEach(scanner.failedResults) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.station.name)
                                        .font(.subheadline.weight(.medium))
                                        .lineLimit(1)
                                    Text(item.station.category)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text(item.reason)
                                    .font(.caption2.bold())
                                    .foregroundColor(.red)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.red.opacity(0.12))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                } else if scanner.completedNormally && scanner.totalCount > 0 && cleanedNotice == nil {
                    Section {
                        Label("太棒了！本次扫描的 \(scanner.reachableCount) 个电台全部可用。", systemImage: "checkmark.seal.fill")
                            .foregroundColor(.green)
                    }
                }

                // Restore previously cleaned stations
                if repository.removedCount > 0 {
                    Section(
                        header: Text("已清理管理"),
                        footer: Text("如果某些台只是因为当时网络或代理问题误判，可以随时一键恢复。")
                    ) {
                        HStack {
                            Text("累计已清理失效电台")
                            Spacer()
                            Text("\(repository.removedCount) 个")
                                .foregroundColor(.secondary)
                        }

                        Button {
                            repository.restoreAllRemovedStations()
                            cleanedNotice = "已恢复全部被清理的电台"
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        } label: {
                            Label("恢复全部已清理电台", systemImage: "arrow.uturn.backward.circle")
                                .foregroundColor(themeManager.current.accent)
                        }
                    }
                }
            }
            .navigationTitle("电台扫描与清理")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        scanner.stopScan()
                        dismiss()
                    } label: {
                        Text("完成").fontWeight(.semibold)
                    }
                }
            }
            .onDisappear {
                scanner.stopScan()
            }
        }
    }
}
