package com.auraradio.android.model

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontFamily

enum class ThemeGroup(val label: String) {
    GHIBLI("宫崎骏动画"),
    WOW("魔兽世界"),
    CLASSIC("经典氛围")
}

enum class AppTheme(
    val key: String,
    val group: ThemeGroup,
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
    val titleFontFamily: FontFamily = FontFamily.SansSerif,
    val previewColors: List<Color>
) {
    // 宫崎骏动画（4套）
    GHIBLI(
        key = "ghibli",
        group = ThemeGroup.GHIBLI,
        displayName = "风之谷",
        subtitle = "宫崎骏晴空与青草坡",
        shortTag = "宫崎骏",
        isDark = false,
        accent = Color(0xFFE07357),
        secondaryAccent = Color(0xFF3E9E72),
        primaryText = Color(0xFF20382E),
        secondaryText = Color(0xCC3C5C4E),
        cardBackground = Color(0xCCFFFDF5),
        activeCardBackground = Color(0xEDFFF6E6),
        cardBorder = Color(0xB8FFFFFF),
        tabBarBackground = Color(0xE8FDF7EC),
        previewColors = listOf(Color(0xFF54ABE8), Color(0xFFF7EBC7), Color(0xFF6BC270))
    ),
    SPIRITED_AWAY(
        key = "spirited_away",
        group = ThemeGroup.GHIBLI,
        displayName = "千与千寻",
        subtitle = "油屋暖灯与海上列车",
        shortTag = "宫崎骏",
        isDark = true,
        accent = Color(0xFFED5747),
        secondaryAccent = Color(0xFFFAC766),
        primaryText = Color(0xFFF7F2EC),
        secondaryText = Color(0xD1F0D6BC),
        cardBackground = Color(0xBA241A2E),
        activeCardBackground = Color(0xE33D2133),
        cardBorder = Color(0x4AFAB86B),
        tabBarBackground = Color(0xEB1A1224),
        previewColors = listOf(Color(0xFF1C1F47), Color(0xFF8F3847), Color(0xFFF5AD57))
    ),
    TOTORO_NIGHT(
        key = "totoro_night",
        group = ThemeGroup.GHIBLI,
        displayName = "龙猫夏夜",
        subtitle = "樟树森林与夏夜萤火",
        shortTag = "宫崎骏",
        isDark = true,
        accent = Color(0xFF8FDB70),
        secondaryAccent = Color(0xFFF2E075),
        primaryText = Color(0xFFF2FAF3),
        secondaryText = Color(0xD1C7E6CC),
        cardBackground = Color(0xBA0F2924),
        activeCardBackground = Color(0xE3174030),
        cardBorder = Color(0x4A8FDB70),
        tabBarBackground = Color(0xEB0A1C1A),
        previewColors = listOf(Color(0xFF0A1F21), Color(0xFF1A4D38), Color(0xFF9EE070))
    ),
    LAPUTA_SKY(
        key = "laputa_sky",
        group = ThemeGroup.GHIBLI,
        displayName = "天空之城",
        subtitle = "云端拉普达与飞行石光",
        shortTag = "宫崎骏",
        isDark = false,
        accent = Color(0xFF338FEB),
        secondaryAccent = Color(0xFF42C4DB),
        primaryText = Color(0xFF1A3357),
        secondaryText = Color(0xCC385780),
        cardBackground = Color(0xCCF7FCFF),
        activeCardBackground = Color(0xEDEBF7FF),
        cardBorder = Color(0xC2FFFFFF),
        tabBarBackground = Color(0xEBF0FAFF),
        previewColors = listOf(Color(0xFF388FEB), Color(0xFFC2E8FA), Color(0xFFFAF2DB))
    ),

    // 魔兽世界（4套）
    NAGRAND(
        key = "nagrand",
        group = ThemeGroup.WOW,
        displayName = "纳格兰",
        subtitle = "外域浮空岛与翡翠瀑布",
        shortTag = "魔兽",
        isDark = true,
        accent = Color(0xFF57E3B8),
        secondaryAccent = Color(0xFFF2C973),
        primaryText = Color(0xFFF2FAF5),
        secondaryText = Color(0xD1C4E6E0),
        cardBackground = Color(0x99112B3D),
        activeCardBackground = Color(0xCC1A4757),
        cardBorder = Color(0x4A73EBCC),
        tabBarBackground = Color(0xE30E2333),
        previewColors = listOf(Color(0xFF14294D), Color(0xFF24787A), Color(0xFFDEAD5C))
    ),
    DARNASSUS(
        key = "darnassus",
        group = ThemeGroup.WOW,
        displayName = "达纳苏斯",
        subtitle = "泰达希尔月光与精灵萤",
        shortTag = "魔兽",
        isDark = true,
        accent = Color(0xFFB885FA),
        secondaryAccent = Color(0xFF70EBF5),
        primaryText = Color(0xFFF4F2FC),
        secondaryText = Color(0xD6D1C7F5),
        cardBackground = Color(0xB51F173D),
        activeCardBackground = Color(0xDE332461),
        cardBorder = Color(0x4DBD94FA),
        tabBarBackground = Color(0xEB140F2E),
        previewColors = listOf(Color(0xFF1A143D), Color(0xFF573385), Color(0xFF85DBF5))
    ),
    ELWYNN_FOREST(
        key = "elwynn_forest",
        group = ThemeGroup.WOW,
        displayName = "艾尔文林",
        subtitle = "暴风城金秋林间日光",
        shortTag = "魔兽",
        isDark = false,
        accent = Color(0xFFD68029),
        secondaryAccent = Color(0xFF529E57),
        primaryText = Color(0xFF382B1A),
        secondaryText = Color(0xCC614D2E),
        cardBackground = Color(0xCCFFFAED),
        activeCardBackground = Color(0xEDFFF2DB),
        cardBorder = Color(0xC2FFFFFF),
        tabBarBackground = Color(0xEBFDF5E6),
        previewColors = listOf(Color(0xFFF0C77A), Color(0xFFC2D18A), Color(0xFF579452))
    ),
    ICECROWN(
        key = "icecrown",
        group = ThemeGroup.WOW,
        displayName = "冰冠冰川",
        subtitle = "诺森德极光与霜雪夜",
        shortTag = "魔兽",
        isDark = true,
        accent = Color(0xFF4DD1FA),
        secondaryAccent = Color(0xFF7AF2C7),
        primaryText = Color(0xFFF0F9FF),
        secondaryText = Color(0xD6C2E6FA),
        cardBackground = Color(0xB50F213D),
        activeCardBackground = Color(0xDE143861),
        cardBorder = Color(0x4D73DBFF),
        tabBarBackground = Color(0xEB0A172E),
        previewColors = listOf(Color(0xFF08142E), Color(0xFF1A5775), Color(0xFF66EBD6))
    ),

    // 经典氛围（4套）
    HITFM(
        key = "hitfm",
        group = ThemeGroup.CLASSIC,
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
        previewColors = listOf(Color(0xFF08090F), Color(0xFFF51F59), Color(0xFF00D6F5))
    ),
    MIDNIGHT_VINYL(
        key = "midnight_vinyl",
        group = ThemeGroup.CLASSIC,
        displayName = "深夜黑胶",
        subtitle = "暖琥珀电子管助眠夜色",
        shortTag = "助眠",
        isDark = true,
        accent = Color(0xFFF5AB5C),
        secondaryAccent = Color(0xFFAD8FE0),
        primaryText = Color(0xFFF5EBDC),
        secondaryText = Color(0xD6C7B39E),
        cardBackground = Color(0xCC241C21),
        activeCardBackground = Color(0xE3382926),
        cardBorder = Color(0x40F5AB5C),
        tabBarBackground = Color(0xEB141014),
        previewColors = listOf(Color(0xFF120E14), Color(0xFF3D2624), Color(0xFFF5AB5C))
    ),
    KYOTO_SAKURA(
        key = "kyoto_sakura",
        group = ThemeGroup.CLASSIC,
        displayName = "京都樱雪",
        subtitle = "古都落樱与春风晴空",
        shortTag = "唯美",
        isDark = false,
        accent = Color(0xFFE36B8F),
        secondaryAccent = Color(0xFFF2A6BD),
        primaryText = Color(0xFF472633),
        secondaryText = Color(0xCC704757),
        cardBackground = Color(0xCCFFF7FA),
        activeCardBackground = Color(0xEDFFEDF5),
        cardBorder = Color(0xC2FFFFFF),
        tabBarBackground = Color(0xEBFFF2F7),
        previewColors = listOf(Color(0xFFF5D1E0), Color(0xFFFCF0F5), Color(0xFFE37599))
    ),
    MORNING_MIST(
        key = "morning_mist",
        group = ThemeGroup.CLASSIC,
        displayName = "晨雾极简",
        subtitle = "清透雾蓝极简护眼风",
        shortTag = "极简",
        isDark = false,
        accent = Color(0xFF387AD1),
        secondaryAccent = Color(0xFF5CADBD),
        primaryText = Color(0xFF1F2E42),
        secondaryText = Color(0xCC4D617A),
        cardBackground = Color(0xD9FFFFFF),
        activeCardBackground = Color(0xF5F0F7FF),
        cardBorder = Color(0xC2FFFFFF),
        tabBarBackground = Color(0xF0F5FAFF),
        previewColors = listOf(Color(0xFFD6E8F7), Color(0xFFF2F7FC), Color(0xFFC2DBF0))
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
