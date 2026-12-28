package com.auraradio.android.model

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontFamily

enum class AppTheme(
    val key: String,
    val displayName: String,
    val subtitle: String,
    val shortTag: String,
    val isDark: Boolean,
    val accent: Color,
    val secondaryAccent: Color,
    val primaryText: Color,
    val secondaryText: Color,
    val cardBackground: Color,
    val activeCardBackground: Color,
    val cardBorder: Color,
    val tabBarBackground: Color,
    val titleFontFamily: FontFamily,
    val previewColors: List<Color>
) {
    GHIBLI(
        key = "ghibli",
        displayName = "风之谷",
        subtitle = "宫崎骏晴空与青草坡",
        shortTag = "动漫",
        isDark = false,
        accent = Color(0xFFE07357),
        secondaryAccent = Color(0xFF3E9E72),
        primaryText = Color(0xFF20382E),
        secondaryText = Color(0xCC3C5C4E),
        cardBackground = Color(0xCCFFFDF5),
        activeCardBackground = Color(0xEDFFF6E6),
        cardBorder = Color(0xB8FFFFFF),
        tabBarBackground = Color(0xE8FDF7EC),
        titleFontFamily = FontFamily.SansSerif,
        previewColors = listOf(Color(0xFF54ABE8), Color(0xFFF7EBC7), Color(0xFF6BC270))
    ),
    NAGRAND(
        key = "nagrand",
        displayName = "纳格兰",
        subtitle = "艾泽拉斯浮空岛与翡翠瀑",
        shortTag = "唯美",
        isDark = true,
        accent = Color(0xFF57E3B8),
        secondaryAccent = Color(0xFFF2C973),
        primaryText = Color(0xFFF2FAF5),
        secondaryText = Color(0xD1C4E6E0),
        cardBackground = Color(0x99112B3D),
        activeCardBackground = Color(0xCC1A4757),
        cardBorder = Color(0x4A73EBCC),
        tabBarBackground = Color(0xE30E2333),
        titleFontFamily = FontFamily.SansSerif,
        previewColors = listOf(Color(0xFF14294D), Color(0xFF24787A), Color(0xFFDEAD5C))
    ),
    HITFM(
        key = "hitfm",
        displayName = "HitFM",
        subtitle = "霓虹都市脉冲调频电波",
        shortTag = "潮流",
        isDark = true,
        accent = Color(0xFFFF245C),
        secondaryAccent = Color(0xFF00EBFF),
        primaryText = Color(0xFFFFFFFF),
        secondaryText = Color(0xFFB8C0CC),
        cardBackground = Color(0xD4141620),
        activeCardBackground = Color(0xEB291121),
        cardBorder = Color(0x55FF245C),
        tabBarBackground = Color(0xF20B0C12),
        titleFontFamily = FontFamily.SansSerif,
        previewColors = listOf(Color(0xFF08090F), Color(0xFFF51F59), Color(0xFF00D6F5))
    ),
    MIDNIGHT_VINYL(
        key = "midnight_vinyl",
        displayName = "深夜黑胶",
        subtitle = "暖琥珀电子管助眠夜色",
        shortTag = "夜听",
        isDark = true,
        accent = Color(0xFFF5AB5C),
        secondaryAccent = Color(0xFFAD8FE0),
        primaryText = Color(0xFFF5EBDC),
        secondaryText = Color(0xD6C7B39E),
        cardBackground = Color(0xCC241C21),
        activeCardBackground = Color(0xE3382926),
        cardBorder = Color(0x40F5AB5C),
        tabBarBackground = Color(0xEB141014),
        titleFontFamily = FontFamily.SansSerif,
        previewColors = listOf(Color(0xFF120E14), Color(0xFF3D2624), Color(0xFFF5AB5C))
    );

    fun next(): AppTheme {
        val list = entries
        return list[(ordinal + 1) % list.size]
    }

    companion object {
        fun fromKey(key: String?): AppTheme =
            entries.firstOrNull { it.key == key } ?: GHIBLI
    }
}
