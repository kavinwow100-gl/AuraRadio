import Foundation
import Combine

final class StationRepository: ObservableObject {
    @Published private(set) var categories: [StationCategory] = []
    @Published private(set) var allStations: [RadioStation] = []
    @Published private(set) var favoriteIDs: Set<String> = []
    @Published private(set) var recentIDs: [String] = []
    @Published private(set) var categoryOrder: [String] = []
    @Published private(set) var removedStationIDs: Set<String> = []
    @Published private(set) var loadError: String?

    static let allCategoryKey = "全部"

    private let favoritesKey = "auraradio.favorites.v1"
    private let recentsKey = "auraradio.recents.v1"
    private let categoryOrderKey = "auraradio.categoryOrder.v2"
    private let removedStationsKey = "auraradio.removedStations.v1"
    private var rawCategories: [StationCategory] = []
    private var stationMap: [String: RadioStation] = [:]
    private var defaultCategoryOrder: [String] = []

    var removedCount: Int {
        removedStationIDs.count
    }

    init() {
        loadSavedLists()
        loadBundledStations()
    }

    var favoriteStations: [RadioStation] {
        allStations.filter { favoriteIDs.contains($0.id) }
    }

    var recentStations: [RadioStation] {
        recentIDs.compactMap { stationMap[$0] }
    }

    func isFavorite(_ station: RadioStation) -> Bool {
        favoriteIDs.contains(station.id)
    }

    func toggleFavorite(_ station: RadioStation) {
        if favoriteIDs.contains(station.id) {
            favoriteIDs.remove(station.id)
        } else {
            favoriteIDs.insert(station.id)
        }
        UserDefaults.standard.set(Array(favoriteIDs), forKey: favoritesKey)
    }

    func recordRecent(_ station: RadioStation) {
        recentIDs.removeAll { $0 == station.id }
        recentIDs.insert(station.id, at: 0)
        if recentIDs.count > 20 {
            recentIDs = Array(recentIDs.prefix(20))
        }
        UserDefaults.standard.set(recentIDs, forKey: recentsKey)
    }

    func station(byID id: String) -> RadioStation? {
        guard !removedStationIDs.contains(id) else { return nil }
        return stationMap[id]
    }

    func countries(for categoryKey: String) -> [CountryFilterOption] {
        let base: [RadioStation]
        if categoryKey == Self.allCategoryKey {
            base = allStations
        } else {
            base = categories.first(where: { $0.name == categoryKey })?.stations ?? []
        }
        var counts: [String: Int] = [:]
        for st in base {
            counts[st.countryCode, default: 0] += 1
        }
        return counts
            .map { CountryFilterOption(code: $0.key, count: $0.value) }
            .sorted { a, b in
                if a.count != b.count { return a.count > b.count }
                return a.code < b.code
            }
    }

    func stations(for categoryKey: String, countryCode: String? = nil, searchText: String) -> [RadioStation] {
        var base: [RadioStation]
        if categoryKey == Self.allCategoryKey {
            base = allStations
        } else {
            base = categories.first(where: { $0.name == categoryKey })?.stations ?? []
        }

        if let cc = countryCode, !cc.isEmpty {
            base = base.filter { $0.countryCode == cc }
        }

        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return base }

        return base.filter { station in
            station.name.localizedCaseInsensitiveContains(trimmed) ||
            station.category.localizedCaseInsensitiveContains(trimmed) ||
            station.countryLabel.localizedCaseInsensitiveContains(trimmed) ||
            station.countryCode.localizedCaseInsensitiveContains(trimmed)
        }
    }

    func stationCount(for categoryKey: String) -> Int {
        if categoryKey == Self.allCategoryKey {
            return allStations.count
        }
        return categories.first(where: { $0.name == categoryKey })?.stations.count ?? 0
    }

    func sfSymbol(for categoryKey: String) -> String {
        if categoryKey == Self.allCategoryKey {
            return "dot.radiowaves.left.and.right"
        }
        return categories.first(where: { $0.name == categoryKey })?.sfSymbol ?? "radio"
    }

    func moveCategory(from source: IndexSet, to destination: Int) {
        var updated = categoryOrder
        var moving: [String] = []
        for idx in source.sorted(by: >) {
            moving.insert(updated.remove(at: idx), at: 0)
        }
        let adjustedDest = destination - source.filter { $0 < destination }.count
        let clampedDest = max(0, min(updated.count, adjustedDest))
        updated.insert(contentsOf: moving, at: clampedDest)
        categoryOrder = updated
        UserDefaults.standard.set(updated, forKey: categoryOrderKey)
    }

    func resetCategoryOrder() {
        categoryOrder = defaultCategoryOrder
        UserDefaults.standard.set(defaultCategoryOrder, forKey: categoryOrderKey)
    }

    func removeStations(_ ids: Set<String>) {
        guard !ids.isEmpty else { return }
        removedStationIDs.formUnion(ids)
        UserDefaults.standard.set(Array(removedStationIDs), forKey: removedStationsKey)
        rebuildActiveCollections()
    }

    func restoreAllRemovedStations() {
        removedStationIDs.removeAll()
        UserDefaults.standard.removeObject(forKey: removedStationsKey)
        rebuildActiveCollections()
    }

    private func loadSavedLists() {
        if let savedFavs = UserDefaults.standard.stringArray(forKey: favoritesKey) {
            favoriteIDs = Set(savedFavs)
        }
        if let savedRecents = UserDefaults.standard.stringArray(forKey: recentsKey) {
            recentIDs = savedRecents
        }
        if let savedRemoved = UserDefaults.standard.stringArray(forKey: removedStationsKey) {
            removedStationIDs = Set(savedRemoved)
        }
    }

    private func loadBundledStations() {
        guard let url = Bundle.main.url(forResource: "stations", withExtension: "json") else {
            loadError = "未在 App 资源包中找到 stations.json"
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let payload = try JSONDecoder().decode(StationsPayload.self, from: data)
            var builtCategories: [StationCategory] = []
            var flat: [RadioStation] = []
            var map: [String: RadioStation] = [:]

            for (catIdx, rawCat) in payload.categories.enumerated() {
                var catStations: [RadioStation] = []
                for (stIdx, raw) in rawCat.stations.enumerated() {
                    let trimmedURL = raw.url.trimmingCharacters(in: .whitespacesAndNewlines)
                    let uniqueID = "\(rawCat.name)|\(raw.name)|\(trimmedURL)|\(catIdx)-\(stIdx)"
                    let isHTTPS = raw.https ?? trimmedURL.lowercased().hasPrefix("https://")
                    let isHLS = raw.hls ?? trimmedURL.lowercased().contains(".m3u8")
                    let countryCode = (raw.country?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()).flatMap { $0.isEmpty ? nil : $0 } ?? "CN"
                    let station = RadioStation(
                        id: uniqueID,
                        name: raw.name,
                        urlString: trimmedURL,
                        category: rawCat.name,
                        countryCode: countryCode,
                        isHTTPS: isHTTPS,
                        isHLS: isHLS
                    )
                    catStations.append(station)
                    flat.append(station)
                    map[uniqueID] = station
                }
                builtCategories.append(StationCategory(id: rawCat.name, name: rawCat.name, stations: catStations))
            }

            self.rawCategories = builtCategories
            self.stationMap = map
            self.defaultCategoryOrder = [Self.allCategoryKey] + builtCategories.map { $0.name }
            self.categoryOrder = reconcileCategoryOrder(defaultOrder: self.defaultCategoryOrder)
            self.rebuildActiveCollections()
            self.loadError = nil
        } catch {
            loadError = "电台列表解析失败：\(error.localizedDescription)"
        }
    }

    private func rebuildActiveCollections() {
        var filteredCategories: [StationCategory] = []
        var flat: [RadioStation] = []
        for cat in rawCategories {
            let kept = cat.stations.filter { !removedStationIDs.contains($0.id) }
            filteredCategories.append(StationCategory(id: cat.id, name: cat.name, stations: kept))
            flat.append(contentsOf: kept)
        }
        self.categories = filteredCategories
        self.allStations = flat
    }

    private func reconcileCategoryOrder(defaultOrder: [String]) -> [String] {
        guard let saved = UserDefaults.standard.stringArray(forKey: categoryOrderKey), !saved.isEmpty else {
            return defaultOrder
        }
        let validSet = Set(defaultOrder)
        var result = saved.filter { validSet.contains($0) }
        for item in defaultOrder where !result.contains(item) {
            result.append(item)
        }
        return result
    }
}
