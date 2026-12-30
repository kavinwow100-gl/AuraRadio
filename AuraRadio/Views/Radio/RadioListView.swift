import SwiftUI
import UIKit

struct RadioListView: View {
    @EnvironmentObject var repository: StationRepository
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var themeManager: ThemeManager

    @Binding var selectedCategoryKey: String
    @State private var selectedCountryCode: String? = nil
    @State private var searchText: String = ""
    @State private var showCategoryOrderSheet: Bool = false

    private var theme: AppTheme { themeManager.current }

    private var availableCountries: [CountryFilterOption] {
        repository.countries(for: selectedCategoryKey)
    }

    private var filteredStations: [RadioStation] {
        repository.stations(for: selectedCategoryKey, countryCode: selectedCountryCode, searchText: searchText)
    }

    var body: some View {
        VStack(spacing: 12) {
            // Search bar + standalone 随心听 button (separate from category bar)
            HStack(spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(theme.secondaryText)

                    TextField("搜索电台或分类", text: $searchText)
                        .font(.subheadline)
                        .foregroundColor(theme.primaryText)
                        .submitLabel(.search)
                        .autocorrectionDisabled()

                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(theme.secondaryText)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
                .frame(height: 42)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(theme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(theme.cardBorder, lineWidth: 1)
                )

                Button {
                    player.playRandomStation()
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "dice.fill")
                            .font(.subheadline)
                        Text("随心听")
                            .font(.caption.weight(.bold))
                            .lineLimit(1)
                    }
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.horizontal, 12)
                    .frame(height: 42)
                    .background(theme.accent)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)

            // Horizontal reorderable category capsules + sort button
            HStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(repository.categoryOrder, id: \.self) { key in
                            categoryChip(
                                title: key,
                                count: repository.stationCount(for: key),
                                icon: repository.sfSymbol(for: key),
                                isSelected: selectedCategoryKey == key
                            ) {
                                selectedCategoryKey = key
                                let validCodes = Set(repository.countries(for: key).map { $0.code })
                                if let cur = selectedCountryCode, !validCodes.contains(cur) {
                                    selectedCountryCode = nil
                                }
                            }
                        }
                    }
                    .padding(.leading, 16)
                    .padding(.trailing, 4)
                }

                Button {
                    showCategoryOrderSheet = true
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.caption.weight(.bold))
                        .foregroundColor(theme.primaryText)
                        .frame(width: 34, height: 34)
                        .background(theme.cardBackground)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(theme.cardBorder, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .padding(.trailing, 16)
                .accessibilityLabel("调整分类顺序")
            }

            // Dynamic Country/Region Filter Bar (auto-appears when category spans 2+ countries)
            if availableCountries.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        countryChip(
                            label: "🌍 全部国家",
                            count: repository.stationCount(for: selectedCategoryKey),
                            isSelected: selectedCountryCode == nil
                        ) {
                            selectedCountryCode = nil
                        }

                        ForEach(availableCountries) { item in
                            countryChip(
                                label: item.displayLabel,
                                count: item.count,
                                isSelected: selectedCountryCode == item.code
                            ) {
                                selectedCountryCode = item.code
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }

            // Load error or Station List
            if let error = repository.loadError {
                VStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text(error)
                        .font(.subheadline)
                        .foregroundColor(theme.primaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(32)
                Spacer()
            } else if filteredStations.isEmpty {
                VStack(spacing: 10) {
                    Spacer()
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 36))
                        .foregroundColor(theme.secondaryText)
                    Text("没有找到匹配「\(searchText)」的电台")
                        .font(.subheadline)
                        .foregroundColor(theme.secondaryText)
                    Button("清空筛选") {
                        searchText = ""
                        selectedCountryCode = nil
                        selectedCategoryKey = StationRepository.allCategoryKey
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.accent)
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 9) {
                        ForEach(filteredStations) { station in
                            StationRowCard(
                                station: station,
                                isCurrent: player.currentStation?.id == station.id,
                                isPlaying: player.currentStation?.id == station.id && player.state == .playing,
                                isLoading: player.currentStation?.id == station.id && player.state == .loading,
                                isFavorite: repository.isFavorite(station),
                                theme: theme,
                                onPlay: {
                                    if player.currentStation?.id == station.id {
                                        player.togglePlayPause()
                                    } else {
                                        player.playStation(station, in: filteredStations)
                                    }
                                },
                                onToggleFavorite: {
                                    repository.toggleFavorite(station)
                                    let gen = UIImpactFeedbackGenerator(style: .light)
                                    gen.impactOccurred()
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 2)
                    .padding(.bottom, 155)
                }
            }
        }
        .sheet(isPresented: $showCategoryOrderSheet) {
            CategoryOrderSheet()
                .environmentObject(repository)
                .environmentObject(themeManager)
        }
        .onAppear {
            if let first = repository.categoryOrder.first, !repository.categoryOrder.contains(selectedCategoryKey) {
                selectedCategoryKey = first
            }
        }
    }

    private func countryChip(
        label: String,
        count: Int,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(label)
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
                Text("\(count)")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .opacity(0.75)
                    .lineLimit(1)
            }
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 10)
            .frame(height: 28)
            .background(isSelected ? theme.secondaryAccent : theme.cardBackground.opacity(0.85))
            .foregroundColor(isSelected ? .white : theme.primaryText)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(isSelected ? theme.secondaryAccent : theme.cardBorder, lineWidth: 0.8)
            )
        }
        .buttonStyle(.plain)
    }

    private func categoryChip(
        title: String,
        count: Int,
        icon: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                Text("\(count)")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .opacity(0.75)
                    .lineLimit(1)
            }
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 12)
            .frame(height: 34)
            .background(isSelected ? theme.accent : theme.cardBackground)
            .foregroundColor(isSelected ? .white : theme.primaryText)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(isSelected ? theme.accent : theme.cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct StationRowCard: View {
    let station: RadioStation
    let isCurrent: Bool
    let isPlaying: Bool
    let isLoading: Bool
    let isFavorite: Bool
    let theme: AppTheme
    let onPlay: () -> Void
    let onToggleFavorite: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isCurrent ? theme.accent : theme.accent.opacity(0.14))
                    .frame(width: 42, height: 42)

                if isLoading {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.8)
                } else if isPlaying {
                    LiveWaveBars(color: .white, isAnimating: true)
                } else {
                    Image(systemName: isCurrent ? "pause.fill" : "radio")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isCurrent ? .white : theme.accent)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(station.name)
                    .font(.system(.subheadline, design: theme.titleDesign).weight(isCurrent ? .bold : .medium))
                    .foregroundColor(isCurrent ? theme.accent : theme.primaryText)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(station.category)
                        .font(.caption2)
                        .foregroundColor(theme.secondaryText)

                    Text("·")
                        .font(.caption2)
                        .foregroundColor(theme.secondaryText.opacity(0.6))

                    Text(station.badgeText)
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundColor(station.isHTTPS ? theme.secondaryAccent : theme.secondaryText)
                }
            }

            Spacer(minLength: 6)

            Button(action: onToggleFavorite) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 17))
                    .foregroundColor(isFavorite ? theme.accent : theme.secondaryText.opacity(0.65))
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.plain)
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
        .onTapGesture(perform: onPlay)
    }
}
