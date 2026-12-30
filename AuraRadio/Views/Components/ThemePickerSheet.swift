import SwiftUI
import UIKit

struct ThemePickerSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("共 12 套动态意境风格（含 4 套宫崎骏 + 4 套魔兽世界 + 4 套经典氛围），也可单击首页右上角风格胶囊快速轮换。")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 4)

                    ForEach(ThemeGroup.allCases) { group in
                        let items = AppTheme.allCases.filter { $0.group == group }
                        VStack(alignment: .leading, spacing: 10) {
                            Text(group.rawValue)
                                .font(.headline)
                                .padding(.horizontal, 4)

                            ForEach(items) { theme in
                                themeCard(theme)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("界面风格")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Text("完成").fontWeight(.semibold)
                    }
                }
            }
        }
    }

    private func themeCard(_ theme: AppTheme) -> some View {
        let selected = (theme == themeManager.current)
        return Button {
            themeManager.select(theme)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            dismiss()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    LinearGradient(
                        colors: theme.previewColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(width: 58, height: 58)
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

                    Image(systemName: theme.iconName)
                        .font(.title3)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.28), radius: 4, y: 2)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(theme.displayName)
                            .font(.system(.headline, design: .rounded))
                            .foregroundColor(.primary)
                            .lineLimit(1)

                        Text(theme.shortTag)
                            .font(.caption2.bold())
                            .lineLimit(1)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(theme.accent.opacity(0.18))
                            .foregroundColor(theme.accent)
                            .clipShape(Capsule())
                    }

                    Text(theme.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 6)

                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(selected ? theme.accent : .secondary.opacity(0.4))
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(UIColor.secondarySystemGroupedBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(selected ? theme.accent : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
