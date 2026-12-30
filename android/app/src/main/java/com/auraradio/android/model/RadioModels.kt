package com.auraradio.android.model

data class CountryFilterOption(
    val code: String,
    val count: Int
) {
    val displayLabel: String get() = CountryDirectory.displayName(code)
}

object CountryDirectory {
    private val names = mapOf(
        "CN" to "🇨🇳 中国大陆",
        "HK" to "🇭🇰 中国香港",
        "TW" to "🇹🇼 中国台湾",
        "MO" to "🇲🇴 中国澳门",
        "US" to "🇺🇸 美国",
        "GB" to "🇬🇧 英国",
        "JP" to "🇯🇵 日本",
        "KR" to "🇰🇷 韩国",
        "FR" to "🇫🇷 法国",
        "DE" to "🇩🇪 德国",
        "CA" to "🇨🇦 加拿大",
        "AU" to "🇦🇺 澳大利亚",
        "SG" to "🇸🇬 新加坡",
        "MY" to "🇲🇾 马来西亚",
        "NL" to "🇳🇱 荷兰",
        "CH" to "🇨🇭 瑞士",
        "IT" to "🇮🇹 意大利",
        "ES" to "🇪🇸 西班牙",
        "RU" to "🇷🇺 俄罗斯",
        "IN" to "🇮🇳 印度",
        "BR" to "🇧🇷 巴西",
        "TR" to "🇹🇷 土耳其",
        "IR" to "🇮🇷 伊朗",
        "MX" to "🇲🇽 墨西哥",
        "PL" to "🇵🇱 波兰",
        "SE" to "🇸🇪 瑞典",
        "TH" to "🇹🇭 泰国",
        "ZA" to "🇿🇦 南非",
        "AT" to "🇦🇹 奥地利",
        "BE" to "🇧🇪 比利时",
        "IE" to "🇮🇪 爱尔兰",
        "NZ" to "🇳🇿 新西兰",
        "NO" to "🇳🇴 挪威",
        "DK" to "🇩🇰 丹麦",
        "FI" to "🇫🇮 芬兰",
        "PT" to "🇵🇹 葡萄牙",
        "GR" to "🇬🇷 希腊",
        "RO" to "🇷🇴 罗马尼亚",
        "UA" to "🇺🇦 乌克兰",
        "AR" to "🇦🇷 阿根廷",
        "CO" to "🇨🇴 哥伦比亚",
        "ID" to "🇮🇩 印尼",
        "PH" to "🇵🇭 菲律宾",
        "VN" to "🇻🇳 越南",
        "AE" to "🇦🇪 阿联酋",
        "INTL" to "🌍 国际通用"
    )

    fun displayName(code: String): String {
        val upper = code.uppercase()
        return names[upper] ?: "🌍 $upper"
    }
}

data class RadioStation(
    val id: String,
    val name: String,
    val url: String,
    val category: String,
    val countryCode: String = "CN",
    val isHttps: Boolean,
    val isHls: Boolean
) {
    val badgeText: String
        get() = when {
            isHls && isHttps -> "HLS · HD"
            isHls -> "HLS"
            isHttps -> "HTTPS"
            else -> "STREAM"
        }

    val countryLabel: String
        get() = CountryDirectory.displayName(countryCode)
}

data class StationCategory(
    val name: String,
    val stations: List<RadioStation>
)

data class LocalTrack(
    val id: String,
    val uriString: String,
    val fileName: String,
    val title: String,
    val artist: String,
    val durationMs: Long,
    val extension: String,
    val sizeBytes: Long,
    val addedAt: Long,
    val isInternalCopy: Boolean = false
) {
    val formatBadge: String
        get() = extension.uppercase().ifBlank { "AUDIO" }

    val formattedDuration: String
        get() {
            if (durationMs <= 0L) return "--:--"
            val totalSeconds = (durationMs / 1000L).toInt()
            val mins = totalSeconds / 60
            val secs = totalSeconds % 60
            return "%d:%02d".format(mins, secs)
        }

    val formattedSize: String
        get() {
            if (sizeBytes <= 0L) return ""
            val mb = sizeBytes / (1024.0 * 1024.0)
            return if (mb >= 1.0) "%.1f MB".format(mb)
            else "%.0f KB".format(maxOf(1.0, sizeBytes / 1024.0))
        }
}

enum class LocalPlayMode(val label: String) {
    SEQUENCE("顺序播放"),
    SHUFFLE("随机播放"),
    REPEAT_ONE("单曲循环");

    fun next(): LocalPlayMode = when (this) {
        SEQUENCE -> SHUFFLE
        SHUFFLE -> REPEAT_ONE
        REPEAT_ONE -> SEQUENCE
    }
}

enum class RootTab(val label: String) {
    RADIO("电台"),
    FAVORITES("收藏"),
    LOCAL_MUSIC("本地音乐")
}
