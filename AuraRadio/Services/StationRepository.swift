import Foundation
import Combine

final class StationRepository: ObservableObject {
    @Published private(set) var categories: [StationCategory] = []
    @Published private(set) var allStations: [RadioStation] = []
    @Published private(set) var favoriteIDs: Set<String> = []
    @Published private(set) var recentIDs: [String] = []
    @Published private(set) var loadError: String?

    private let favoritesKey = "auraradio.favorites.v1"
    private let recentsKey = "auraradio.recents.v1"
    private var stationMap: [String: RadioStation] = [:]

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

    func stations(for categoryName: String?, searchText: String) -> [RadioStation] {
        let base: [RadioStation]
        if let cat = categoryName {
            base = categories.first(where: { $0.name == cat })?.stations ?? []
        } else {
            base = allStations
        }

        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return base }

        return base.filter { station in
            station.name.localizedCaseInsensitiveContains(trimmed) ||
            station.category.localizedCaseInsensitiveContains(trimmed)
        }
    }

    private func loadSavedLists() {
        if let savedFavs = UserDefaults.standard.stringArray(forKey: favoritesKey) {
            favoriteIDs = Set(savedFavs)
        }
        if let savedRecents = UserDefaults.standard.stringArray(forKey: recentsKey) {
            recentIDs = savedRecents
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
                    let station = RadioStation(
                        id: uniqueID,
                        name: raw.name,
                        urlString: trimmedURL,
                        category: rawCat.name,
                        isHTTPS: isHTTPS,
                        isHLS: isHLS
                    )
                    catStations.append(station)
                    flat.append(station)
                    map[uniqueID] = station
                }
                builtCategories.append(StationCategory(id: rawCat.name, name: rawCat.name, stations: catStations))
            }

            self.categories = builtCategories
            self.allStations = flat
            self.stationMap = map
            self.loadError = nil
        } catch {
            loadError = "电台列表解析失败：\(error.localizedDescription)"
        }
    }
}
