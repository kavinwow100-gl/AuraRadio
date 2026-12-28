package com.auraradio.android.model

data class RadioStation(
    val id: String,
    val name: String,
    val url: String,
    val category: String,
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
