package com.auraradio.android.data

import android.content.Context
import android.content.SharedPreferences
import com.auraradio.android.model.AppTheme
import com.auraradio.android.model.RadioStation
import com.auraradio.android.model.StationCategory
import org.json.JSONArray
import org.json.JSONObject

class StationRepository(private val context: Context) {

    private val prefs: SharedPreferences =
        context.getSharedPreferences("auraradio_prefs", Context.MODE_PRIVATE)

    var categories: List<StationCategory> = emptyList()
        private set

    var allStations: List<RadioStation> = emptyList()
        private set

    private var stationById: Map<String, RadioStation> = emptyMap()

    var loadError: String? = null
        private set

    init {
        loadBundledStations()
    }

    private fun loadBundledStations() {
        try {
            val rawJson = context.assets.open("stations.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
            val root = JSONObject(rawJson)
            val catArray = root.getJSONArray("categories")

            val builtCategories = mutableListOf<StationCategory>()
            val flat = mutableListOf<RadioStation>()
            val map = mutableMapOf<String, RadioStation>()

            for (c in 0 until catArray.length()) {
                val catObj = catArray.getJSONObject(c)
                val catName = catObj.optString("name", "未分类")
                val stArray = catObj.optJSONArray("stations") ?: JSONArray()
                val catStations = mutableListOf<RadioStation>()

                for (s in 0 until stArray.length()) {
                    val stObj = stArray.getJSONObject(s)
                    val name = stObj.optString("name", "").trim()
                    val url = stObj.optString("url", "").trim()
                    if (name.isEmpty() || url.isEmpty()) continue

                    val isHttps = if (stObj.has("https")) stObj.optBoolean("https") else url.startsWith("https://", true)
                    val isHls = if (stObj.has("hls")) stObj.optBoolean("hls") else url.contains(".m3u8", true)
                    val countryCode = stObj.optString("country", "CN").trim().uppercase().ifBlank { "CN" }
                    val id = "$catName|$name|$url|$c-$s"

                    val station = RadioStation(
                        id = id,
                        name = name,
                        url = url,
                        category = catName,
                        countryCode = countryCode,
                        isHttps = isHttps,
                        isHls = isHls
                    )
                    catStations.add(station)
                    flat.add(station)
                    map[id] = station
                }
                builtCategories.add(StationCategory(name = catName, stations = catStations))
            }

            categories = builtCategories
            allStations = flat
            stationById = map
            loadError = null
        } catch (e: Exception) {
            loadError = "电台列表加载失败：${e.localizedMessage ?: e.javaClass.simpleName}"
        }
    }

    fun getFavoriteIds(): Set<String> =
        prefs.getStringSet(KEY_FAVORITES, emptySet())?.toSet() ?: emptySet()

    fun saveFavoriteIds(ids: Set<String>) {
        prefs.edit().putStringSet(KEY_FAVORITES, ids).apply()
    }

    fun getRecentIds(): List<String> {
        val raw = prefs.getString(KEY_RECENTS, null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            List(arr.length()) { idx -> arr.getString(idx) }
        } catch (_: Exception) {
            emptyList()
        }
    }

    fun saveRecentIds(ids: List<String>) {
        val arr = JSONArray()
        ids.take(24).forEach { arr.put(it) }
        prefs.edit().putString(KEY_RECENTS, arr.toString()).apply()
    }

    fun findStationById(id: String): RadioStation? = stationById[id]

    fun getSavedTheme(): AppTheme = AppTheme.fromKey(prefs.getString(KEY_THEME, null))

    fun saveTheme(theme: AppTheme) {
        prefs.edit().putString(KEY_THEME, theme.key).apply()
    }

    fun defaultCategoryOrder(): List<String> =
        listOf(ALL_CATEGORY_KEY) + categories.map { it.name }

    fun getCategoryOrder(): List<String> {
        val defaults = defaultCategoryOrder()
        val raw = prefs.getString(KEY_CATEGORY_ORDER, null) ?: return defaults
        return try {
            val arr = JSONArray(raw)
            val saved = List(arr.length()) { idx -> arr.getString(idx) }
            val validSet = defaults.toSet()
            val merged = saved.filter { it in validSet }.toMutableList()
            defaults.forEach { if (it !in merged) merged.add(it) }
            merged
        } catch (_: Exception) {
            defaults
        }
    }

    fun saveCategoryOrder(order: List<String>) {
        val arr = JSONArray()
        order.forEach { arr.put(it) }
        prefs.edit().putString(KEY_CATEGORY_ORDER, arr.toString()).apply()
    }

    fun getRemovedStationIds(): Set<String> =
        prefs.getStringSet(KEY_REMOVED_STATIONS, emptySet())?.toSet() ?: emptySet()

    fun saveRemovedStationIds(ids: Set<String>) {
        prefs.edit().putStringSet(KEY_REMOVED_STATIONS, ids).apply()
    }

    fun getLastPlayedStationId(): String? =
        prefs.getString(KEY_LAST_STATION, null)

    fun saveLastPlayedStationId(stationId: String) {
        prefs.edit().putString(KEY_LAST_STATION, stationId).apply()
    }

    companion object {
        const val ALL_CATEGORY_KEY = "全部"
        private const val KEY_FAVORITES = "favorite_station_ids_v1"
        private const val KEY_RECENTS = "recent_station_ids_v1"
        private const val KEY_THEME = "selected_theme_v1"
        private const val KEY_CATEGORY_ORDER = "category_order_v2"
        private const val KEY_REMOVED_STATIONS = "removed_station_ids_v1"
        private const val KEY_LAST_STATION = "last_played_station_id_v1"
    }
}
