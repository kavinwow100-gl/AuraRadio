import SwiftUI
import UIKit

struct CategoryOrderSheet: View {
    @EnvironmentObject var repository: StationRepository
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                Section(footer: Text("按住右侧三条杠上下拖动，即可自由调整「全部」「电视」等分类的显示顺序。")) {
                    ForEach(repository.categoryOrder, id: \.self) { key in
                        HStack(spacing: 12) {
                            Image(systemName: repository.sfSymbol(for: key))
                                .font(.body)
                                .foregroundColor(themeManager.current.accent)
                                .frame(width: 24)

                            Text(key)
                                .font(.body.weight(.medium))

                            Spacer()

                            Text("\(repository.stationCount(for: key)) 台")
                                .font(.caption.monospacedDigit())
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                    .onMove { source, destination in
                        repository.moveCategory(from: source, to: destination)
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle("调整分类顺序")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("恢复默认") {
                        repository.resetCategoryOrder()
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }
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
}
