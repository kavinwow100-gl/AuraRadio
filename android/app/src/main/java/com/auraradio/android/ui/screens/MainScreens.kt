package com.auraradio.android.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.Casino
import androidx.compose.material.icons.rounded.CleaningServices
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.CreateNewFolder
import androidx.compose.material.icons.rounded.DeleteOutline
import androidx.compose.material.icons.rounded.Favorite
import androidx.compose.material.icons.rounded.FavoriteBorder
import androidx.compose.material.icons.rounded.History
import androidx.compose.material.icons.rounded.LibraryMusic
import androidx.compose.material.icons.rounded.MusicNote
import androidx.compose.material.icons.rounded.Pause
import androidx.compose.material.icons.rounded.Radio
import androidx.compose.material.icons.rounded.Repeat
import androidx.compose.material.icons.rounded.RepeatOne
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material.icons.rounded.Shuffle
import androidx.compose.material.icons.rounded.SwapVert
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.auraradio.android.data.StationRepository
import com.auraradio.android.model.AppTheme
import com.auraradio.android.model.CountryFilterOption
import com.auraradio.android.model.LocalPlayMode
import com.auraradio.android.model.LocalTrack
import com.auraradio.android.model.RadioStation
import com.auraradio.android.model.StationCategory
import com.auraradio.android.ui.components.LiveWaveBars
import com.auraradio.android.viewmodel.PlaybackUiState

@Composable
fun RadioListScreen(
    theme: AppTheme,
    categories: List<StationCategory>,
    allStations: List<RadioStation>,
    categoryOrder: List<String>,
    selectedCategoryKey: String,
    onSelectCategory: (String) -> Unit,
    availableCountries: List<CountryFilterOption>,
    stationCountProvider: (String) -> Int,
    favoriteIds: Set<String>,
    playback: PlaybackUiState,
    loadError: String?,
    onPlayStation: (RadioStation, List<RadioStation>) -> Unit,
    onTogglePlayPause: () -> Unit,
    onToggleFavorite: (RadioStation) -> Unit,
    onPlayRandom: () -> Unit,
    onOpenCategoryOrder: () -> Unit
) {
    var selectedCountryCode by rememberSaveable { mutableStateOf<String?>(null) }
    var searchText by rememberSaveable { mutableStateOf("") }

    // Clear country selection if newly selected category doesn't include it
    val effectiveCountry = remember(selectedCountryCode, availableCountries) {
        if (selectedCountryCode != null && availableCountries.any { it.code == selectedCountryCode }) {
            selectedCountryCode
        } else null
    }

    val filteredStations = remember(selectedCategoryKey, effectiveCountry, searchText, allStations, categories) {
        var base = if (selectedCategoryKey == StationRepository.ALL_CATEGORY_KEY) allStations
        else categories.firstOrNull { it.name == selectedCategoryKey }?.stations ?: emptyList()

        if (effectiveCountry != null) {
            base = base.filter { it.countryCode == effectiveCountry }
        }

        val q = searchText.trim()
        if (q.isEmpty()) base
        else base.filter {
            it.name.contains(q, ignoreCase = true) ||
                it.category.contains(q, ignoreCase = true) ||
                it.countryLabel.contains(q, ignoreCase = true) ||
                it.countryCode.contains(q, ignoreCase = true)
        }
    }

    Column(modifier = Modifier.fillMaxSize()) {
        // Search Bar + standalone 随心听 button (separate from category bar)
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            SearchInputBox(
                query = searchText,
                placeholder = "搜索电台或分类",
                theme = theme,
                onQueryChange = { searchText = it },
                modifier = Modifier.weight(1f)
            )

            Row(
                modifier = Modifier
                    .height(42.dp)
                    .clip(RoundedCornerShape(14.dp))
                    .background(theme.accent)
                    .clickable(onClick = onPlayRandom)
                    .padding(horizontal = 12.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Icon(
                    Icons.Rounded.Casino,
                    contentDescription = "随心听",
                    tint = Color.White,
                    modifier = Modifier.size(16.dp)
                )
                Spacer(modifier = Modifier.width(5.dp))
                Text(
                    text = "随心听",
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = Color.White,
                    maxLines = 1,
                    softWrap = false
                )
            }
        }

        Spacer(modifier = Modifier.height(10.dp))

        // Reorderable Category Chips + Sort Order Button
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Row(
                modifier = Modifier
                    .weight(1f)
                    .horizontalScroll(rememberScrollState())
                    .padding(start = 16.dp, end = 6.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                categoryOrder.forEach { key ->
                    CategoryChip(
                        label = key,
                        count = stationCountProvider(key),
                        selected = selectedCategoryKey == key,
                        theme = theme,
                        onClick = { onSelectCategory(key) }
                    )
                }
            }

            Box(
                modifier = Modifier
                    .padding(end = 16.dp)
                    .size(34.dp)
                    .clip(CircleShape)
                    .background(theme.cardBackground)
                    .border(1.dp, theme.cardBorder, CircleShape)
                    .clickable(onClick = onOpenCategoryOrder),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    Icons.Rounded.SwapVert,
                    contentDescription = "调整分类顺序",
                    tint = theme.primaryText,
                    modifier = Modifier.size(18.dp)
                )
            }
        }

        // Dynamic Country/Region Filter Bar (auto-appears when category spans 2+ countries)
        if (availableCountries.size > 1) {
            Spacer(modifier = Modifier.height(8.dp))
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .horizontalScroll(rememberScrollState())
                    .padding(horizontal = 16.dp),
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                CountryChip(
                    label = "🌍 全部国家",
                    count = stationCountProvider(selectedCategoryKey),
                    selected = effectiveCountry == null,
                    theme = theme,
                    onClick = { selectedCountryCode = null }
                )
                availableCountries.forEach { item ->
                    CountryChip(
                        label = item.displayLabel,
                        count = item.count,
                        selected = effectiveCountry == item.code,
                        theme = theme,
                        onClick = { selectedCountryCode = item.code }
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(10.dp))

        when {
            loadError != null -> {
                Box(modifier = Modifier.fillMaxSize().padding(32.dp), contentAlignment = Alignment.Center) {
                    Text(loadError, color = theme.primaryText, textAlign = TextAlign.Center)
                }
            }
            filteredStations.isEmpty() -> {
                Column(
                    modifier = Modifier.fillMaxSize().padding(32.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Center
                ) {
                    Icon(Icons.Rounded.Search, contentDescription = null, tint = theme.secondaryText, modifier = Modifier.size(40.dp))
                    Spacer(modifier = Modifier.height(8.dp))
                    Text("没有找到匹配「$searchText」的电台", color = theme.secondaryText, fontSize = 14.sp)
                    Spacer(modifier = Modifier.height(10.dp))
                    Text(
                        text = "清空筛选",
                        color = theme.accent,
                        fontWeight = FontWeight.Bold,
                        modifier = Modifier.clickable {
                            searchText = ""
                            selectedCountryCode = null
                            onSelectCategory(StationRepository.ALL_CATEGORY_KEY)
                        }
                    )
                }
            }
            else -> {
                LazyColumn(
                    modifier = Modifier.fillMaxSize(),
                    contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 2.dp, bottom = 168.dp),
                    verticalArrangement = Arrangement.spacedBy(9.dp)
                ) {
                    items(items = filteredStations, key = { it.id }) { station ->
                        val isCurrent = playback.currentStation?.id == station.id
                        StationRowCard(
                            station = station,
                            isCurrent = isCurrent,
                            isPlaying = isCurrent && playback.isPlaying,
                            isBuffering = isCurrent && playback.isBuffering,
                            isFavorite = station.id in favoriteIds,
                            theme = theme,
                            onClick = {
                                if (isCurrent) onTogglePlayPause()
                                else onPlayStation(station, filteredStations)
                            },
                            onToggleFavorite = { onToggleFavorite(station) }
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun FavoritesScreen(
    theme: AppTheme,
    favoriteStations: List<RadioStation>,
    recentStations: List<RadioStation>,
    playback: PlaybackUiState,
    onPlayStation: (RadioStation, List<RadioStation>) -> Unit,
    onTogglePlayPause: () -> Unit,
    onToggleFavorite: (RadioStation) -> Unit,
    onPlayRandom: () -> Unit
) {
    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(top = 4.dp, bottom = 168.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        if (recentStations.isNotEmpty()) {
            item {
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(
                        text = "最近收听",
                        fontSize = 17.sp,
                        fontWeight = FontWeight.Bold,
                        fontFamily = theme.titleFontFamily,
                        color = theme.primaryText,
                        modifier = Modifier.padding(horizontal = 16.dp)
                    )
                    LazyRow(
                        contentPadding = PaddingValues(horizontal = 16.dp),
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        items(recentStations, key = { "rec_${it.id}" }) { st ->
                            val isCurrent = playback.currentStation?.id == st.id
                            Column(
                                modifier = Modifier
                                    .width(146.dp)
                                    .height(84.dp)
                                    .clip(RoundedCornerShape(16.dp))
                                    .background(if (isCurrent) theme.accent else theme.cardBackground)
                                    .border(1.dp, theme.cardBorder, RoundedCornerShape(16.dp))
                                    .clickable { onPlayStation(st, recentStations) }
                                    .padding(12.dp),
                                verticalArrangement = Arrangement.SpaceBetween
                            ) {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Icon(
                                        Icons.Rounded.History,
                                        contentDescription = null,
                                        tint = if (isCurrent) Color.White else theme.accent,
                                        modifier = Modifier.size(14.dp)
                                    )
                                    Spacer(modifier = Modifier.weight(1f))
                                    Text(
                                        text = st.category,
                                        fontSize = 10.sp,
                                        color = if (isCurrent) Color.White.copy(alpha = 0.85f) else theme.secondaryText,
                                        maxLines = 1
                                    )
                                }
                                Text(
                                    text = st.name,
                                    fontSize = 13.sp,
                                    fontWeight = FontWeight.SemiBold,
                                    color = if (isCurrent) Color.White else theme.primaryText,
                                    maxLines = 2,
                                    overflow = TextOverflow.Ellipsis
                                )
                            }
                        }
                    }
                }
            }
        }

        item {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp, vertical = 4.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "我的收藏",
                    fontSize = 17.sp,
                    fontWeight = FontWeight.Bold,
                    fontFamily = theme.titleFontFamily,
                    color = theme.primaryText
                )
                Spacer(modifier = Modifier.weight(1f))
                if (favoriteStations.isNotEmpty()) {
                    Text("${favoriteStations.size} 个电台", fontSize = 12.sp, color = theme.secondaryText)
                }
            }
        }

        if (favoriteStations.isEmpty()) {
            item {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp)
                        .clip(RoundedCornerShape(20.dp))
                        .background(theme.cardBackground)
                        .border(1.dp, theme.cardBorder, RoundedCornerShape(20.dp))
                        .padding(vertical = 38.dp, horizontal = 24.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Icon(Icons.Rounded.FavoriteBorder, contentDescription = null, tint = theme.accent, modifier = Modifier.size(44.dp))
                    Text("还没有收藏电台", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = theme.primaryText)
                    Text(
                        "在「电台」列表点击右侧爱心即可常驻收藏，方便锁屏和耳机一键切台。",
                        fontSize = 13.sp,
                        color = theme.secondaryText,
                        textAlign = TextAlign.Center
                    )
                    Row(
                        modifier = Modifier
                            .clip(RoundedCornerShape(50))
                            .background(theme.accent)
                            .clickable(onClick = onPlayRandom)
                            .padding(horizontal = 18.dp, vertical = 10.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(Icons.Rounded.Casino, contentDescription = null, tint = Color.White, modifier = Modifier.size(18.dp))
                        Spacer(modifier = Modifier.width(6.dp))
                        Text("随机听一个电台", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                    }
                }
            }
        } else {
            items(favoriteStations, key = { "fav_${it.id}" }) { station ->
                val isCurrent = playback.currentStation?.id == station.id
                Box(modifier = Modifier.padding(horizontal = 16.dp)) {
                    StationRowCard(
                        station = station,
                        isCurrent = isCurrent,
                        isPlaying = isCurrent && playback.isPlaying,
                        isBuffering = isCurrent && playback.isBuffering,
                        isFavorite = true,
                        theme = theme,
                        onClick = {
                            if (isCurrent) onTogglePlayPause()
                            else onPlayStation(station, favoriteStations)
                        },
                        onToggleFavorite = { onToggleFavorite(station) }
                    )
                }
            }
        }
    }
}

@Composable
fun LocalMusicScreen(
    theme: AppTheme,
    tracks: List<LocalTrack>,
    playback: PlaybackUiState,
    isImporting: Boolean,
    importMessage: String?,
    onImportFiles: () -> Unit,
    onImportFolder: () -> Unit,
    onCyclePlayMode: () -> Unit,
    onPlayTrack: (LocalTrack, List<LocalTrack>) -> Unit,
    onTogglePlayPause: () -> Unit,
    onDeleteTrack: (LocalTrack) -> Unit,
    onDismissMessage: () -> Unit
) {
    var searchText by rememberSaveable { mutableStateOf("") }

    val filteredTracks = remember(tracks, searchText) {
        val q = searchText.trim()
        if (q.isEmpty()) tracks
        else tracks.filter {
            it.title.contains(q, ignoreCase = true) ||
                it.artist.contains(q, ignoreCase = true) ||
                it.extension.contains(q, ignoreCase = true)
        }
    }

    Column(modifier = Modifier.fillMaxSize()) {
        // Action Bar: Import Files + Scan Folder + Play Mode
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .horizontalScroll(rememberScrollState())
                .padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Row(
                modifier = Modifier
                    .clip(RoundedCornerShape(50))
                    .background(theme.accent)
                    .clickable(onClick = onImportFiles)
                    .padding(horizontal = 14.dp, vertical = 9.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Icon(Icons.Rounded.Add, contentDescription = null, tint = Color.White, modifier = Modifier.size(16.dp))
                Spacer(modifier = Modifier.width(5.dp))
                Text("导入本地音频", color = Color.White, fontSize = 13.sp, fontWeight = FontWeight.Bold, maxLines = 1, softWrap = false)
            }

            Row(
                modifier = Modifier
                    .clip(RoundedCornerShape(50))
                    .background(theme.cardBackground)
                    .border(1.dp, theme.cardBorder, RoundedCornerShape(50))
                    .clickable(onClick = onImportFolder)
                    .padding(horizontal = 12.dp, vertical = 9.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Icon(Icons.Rounded.CreateNewFolder, contentDescription = null, tint = theme.secondaryAccent, modifier = Modifier.size(16.dp))
                Spacer(modifier = Modifier.width(5.dp))
                Text("扫描文件夹", color = theme.primaryText, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
            }

            Row(
                modifier = Modifier
                    .clip(RoundedCornerShape(50))
                    .background(theme.cardBackground)
                    .border(1.dp, theme.cardBorder, RoundedCornerShape(50))
                    .clickable(onClick = onCyclePlayMode)
                    .padding(horizontal = 12.dp, vertical = 9.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Icon(
                    imageVector = when (playback.localPlayMode) {
                        LocalPlayMode.SEQUENCE -> Icons.Rounded.Repeat
                        LocalPlayMode.SHUFFLE -> Icons.Rounded.Shuffle
                        LocalPlayMode.REPEAT_ONE -> Icons.Rounded.RepeatOne
                    },
                    contentDescription = null,
                    tint = theme.primaryText,
                    modifier = Modifier.size(15.dp)
                )
                Spacer(modifier = Modifier.width(5.dp))
                Text(playback.localPlayMode.label, color = theme.primaryText, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
            }
        }

        if (isImporting) {
            Row(
                modifier = Modifier.padding(horizontal = 18.dp, vertical = 8.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                CircularProgressIndicator(color = theme.accent, strokeWidth = 2.dp, modifier = Modifier.size(16.dp))
                Spacer(modifier = Modifier.width(8.dp))
                Text("正在扫描并读取曲目信息...", fontSize = 12.sp, color = theme.secondaryText)
            }
        }

        if (importMessage != null) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp, vertical = 6.dp)
                    .clip(RoundedCornerShape(12.dp))
                    .background(theme.cardBackground)
                    .padding(horizontal = 12.dp, vertical = 8.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(importMessage, fontSize = 12.sp, color = theme.primaryText, modifier = Modifier.weight(1f))
                Icon(
                    Icons.Rounded.Close,
                    contentDescription = "关闭",
                    tint = theme.secondaryText,
                    modifier = Modifier.size(16.dp).clickable(onClick = onDismissMessage)
                )
            }
        }

        Spacer(modifier = Modifier.height(8.dp))

        if (tracks.isNotEmpty()) {
            SearchInputBox(
                query = searchText,
                placeholder = "搜索本地曲目（共 ${tracks.size} 首）",
                theme = theme,
                onQueryChange = { searchText = it },
                modifier = Modifier.padding(horizontal = 16.dp)
            )
            Spacer(modifier = Modifier.height(10.dp))
        }

        if (tracks.isEmpty()) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp, vertical = 10.dp)
                    .clip(RoundedCornerShape(22.dp))
                    .background(theme.cardBackground)
                    .border(1.dp, theme.cardBorder, RoundedCornerShape(22.dp))
                    .padding(22.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Icon(Icons.Rounded.LibraryMusic, contentDescription = null, tint = theme.accent, modifier = Modifier.size(48.dp))
                Text("离线无损本地音乐库", fontSize = 18.sp, fontWeight = FontWeight.Bold, fontFamily = theme.titleFontFamily, color = theme.primaryText)
                Text(
                    "原生硬解无损 FLAC、MP3、WAV、M4A、ALAC、AAC、OGG、OPUS、AIFF、M4B、APE、WMA 等 20+ 种音频格式，搭配 K80 Pro 硬件级 5 段 EQ、重低音与空间混响。",
                    fontSize = 13.sp,
                    color = theme.secondaryText,
                    textAlign = TextAlign.Center
                )
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(14.dp))
                        .background(theme.cardBackground.copy(alpha = 0.65f))
                        .padding(14.dp),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Text("• 点「导入本地音频」从手机文件管理自由多选单曲", fontSize = 12.sp, color = theme.secondaryText)
                    Text("• 点「扫描文件夹」直接选中 Music / Download 整目录一键入库", fontSize = 12.sp, color = theme.secondaryText)
                }
            }
        } else {
            LazyColumn(
                modifier = Modifier.fillMaxSize(),
                contentPadding = PaddingValues(start = 16.dp, end = 16.dp, bottom = 168.dp),
                verticalArrangement = Arrangement.spacedBy(9.dp)
            ) {
                items(filteredTracks, key = { it.id }) { track ->
                    val isCurrent = playback.currentLocalTrack?.id == track.id
                    val isPlaying = isCurrent && playback.isPlaying
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(16.dp))
                            .background(if (isCurrent) theme.activeCardBackground else theme.cardBackground)
                            .border(
                                width = if (isCurrent) 1.4.dp else 1.dp,
                                color = if (isCurrent) theme.accent.copy(alpha = 0.65f) else theme.cardBorder,
                                shape = RoundedCornerShape(16.dp)
                            )
                            .clickable {
                                if (isCurrent) onTogglePlayPause()
                                else onPlayTrack(track, filteredTracks)
                            }
                            .padding(horizontal = 12.dp, vertical = 10.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Box(
                            modifier = Modifier
                                .size(44.dp)
                                .clip(RoundedCornerShape(12.dp))
                                .background(if (isCurrent) theme.accent else theme.secondaryAccent.copy(alpha = 0.16f)),
                            contentAlignment = Alignment.Center
                        ) {
                            if (isPlaying) {
                                LiveWaveBars(color = Color.White, isAnimating = true)
                            } else {
                                Icon(
                                    imageVector = if (isCurrent) Icons.Rounded.Pause else Icons.Rounded.MusicNote,
                                    contentDescription = null,
                                    tint = if (isCurrent) Color.White else theme.secondaryAccent,
                                    modifier = Modifier.size(20.dp)
                                )
                            }
                        }

                        Spacer(modifier = Modifier.width(12.dp))

                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = track.title,
                                fontSize = 14.sp,
                                fontWeight = if (isCurrent) FontWeight.Bold else FontWeight.Medium,
                                fontFamily = theme.titleFontFamily,
                                color = if (isCurrent) theme.accent else theme.primaryText,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                            Spacer(modifier = Modifier.height(3.dp))
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                val isLossless = track.extension.equals("flac", true) || track.extension.equals("wav", true)
                                Text(
                                    text = track.formatBadge,
                                    fontSize = 9.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = if (isLossless) theme.secondaryAccent else theme.accent,
                                    modifier = Modifier
                                        .clip(RoundedCornerShape(50))
                                        .background((if (isLossless) theme.secondaryAccent else theme.accent).copy(alpha = 0.2f))
                                        .padding(horizontal = 6.dp, vertical = 1.dp)
                                )
                                Spacer(modifier = Modifier.width(6.dp))
                                Text(
                                    text = "${track.artist} · ${track.formattedDuration}",
                                    fontSize = 11.sp,
                                    color = theme.secondaryText,
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis
                                )
                            }
                        }

                        IconButton(onClick = { onDeleteTrack(track) }, modifier = Modifier.size(36.dp)) {
                            Icon(
                                Icons.Rounded.DeleteOutline,
                                contentDescription = "移除曲目",
                                tint = theme.secondaryText.copy(alpha = 0.7f),
                                modifier = Modifier.size(19.dp)
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun CategoryChip(
    label: String,
    count: Int,
    selected: Boolean,
    theme: AppTheme,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .height(34.dp)
            .clip(RoundedCornerShape(50))
            .background(if (selected) theme.accent else theme.cardBackground)
            .border(1.dp, if (selected) theme.accent else theme.cardBorder, RoundedCornerShape(50))
            .clickable(onClick = onClick)
            .padding(horizontal = 12.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = label,
            fontSize = 12.sp,
            fontWeight = FontWeight.SemiBold,
            color = if (selected) Color.White else theme.primaryText,
            maxLines = 1,
            softWrap = false
        )
        Spacer(modifier = Modifier.width(4.dp))
        Text(
            text = "$count",
            fontSize = 10.sp,
            color = (if (selected) Color.White else theme.secondaryText).copy(alpha = 0.8f),
            maxLines = 1,
            softWrap = false
        )
    }
}

@Composable
private fun CountryChip(
    label: String,
    count: Int,
    selected: Boolean,
    theme: AppTheme,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .height(28.dp)
            .clip(RoundedCornerShape(50))
            .background(if (selected) theme.secondaryAccent else theme.cardBackground.copy(alpha = 0.85f))
            .border(0.8.dp, if (selected) theme.secondaryAccent else theme.cardBorder, RoundedCornerShape(50))
            .clickable(onClick = onClick)
            .padding(horizontal = 10.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = label,
            fontSize = 11.sp,
            fontWeight = FontWeight.SemiBold,
            color = if (selected) Color.White else theme.primaryText,
            maxLines = 1,
            softWrap = false
        )
        Spacer(modifier = Modifier.width(4.dp))
        Text(
            text = "$count",
            fontSize = 10.sp,
            color = (if (selected) Color.White else theme.secondaryText).copy(alpha = 0.8f),
            maxLines = 1,
            softWrap = false
        )
    }
}

@Composable
private fun SearchInputBox(
    query: String,
    placeholder: String,
    theme: AppTheme,
    onQueryChange: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .height(42.dp)
            .clip(RoundedCornerShape(14.dp))
            .background(theme.cardBackground)
            .border(1.dp, theme.cardBorder, RoundedCornerShape(14.dp))
            .padding(horizontal = 12.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Icon(Icons.Rounded.Search, contentDescription = null, tint = theme.secondaryText, modifier = Modifier.size(18.dp))
        Spacer(modifier = Modifier.width(8.dp))
        Box(modifier = Modifier.weight(1f)) {
            if (query.isEmpty()) {
                Text(placeholder, fontSize = 13.sp, color = theme.secondaryText.copy(alpha = 0.75f), maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
            BasicTextField(
                value = query,
                onValueChange = onQueryChange,
                singleLine = true,
                textStyle = TextStyle(color = theme.primaryText, fontSize = 14.sp),
                cursorBrush = SolidColor(theme.accent),
                modifier = Modifier.fillMaxWidth()
            )
        }
        if (query.isNotEmpty()) {
            Icon(
                Icons.Rounded.Close,
                contentDescription = "清除",
                tint = theme.secondaryText,
                modifier = Modifier.size(18.dp).clickable { onQueryChange("") }
            )
        }
    }
}

@Composable
private fun StationRowCard(
    station: RadioStation,
    isCurrent: Boolean,
    isPlaying: Boolean,
    isBuffering: Boolean,
    isFavorite: Boolean,
    theme: AppTheme,
    onClick: () -> Unit,
    onToggleFavorite: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(16.dp))
            .background(if (isCurrent) theme.activeCardBackground else theme.cardBackground)
            .border(
                width = if (isCurrent) 1.4.dp else 1.dp,
                color = if (isCurrent) theme.accent.copy(alpha = 0.65f) else theme.cardBorder,
                shape = RoundedCornerShape(16.dp)
            )
            .clickable(onClick = onClick)
            .padding(horizontal = 12.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(
            modifier = Modifier
                .size(42.dp)
                .clip(RoundedCornerShape(12.dp))
                .background(if (isCurrent) theme.accent else theme.accent.copy(alpha = 0.14f)),
            contentAlignment = Alignment.Center
        ) {
            when {
                isBuffering -> CircularProgressIndicator(color = Color.White, strokeWidth = 2.dp, modifier = Modifier.size(18.dp))
                isPlaying -> LiveWaveBars(color = Color.White, isAnimating = true)
                else -> Icon(
                    imageVector = if (isCurrent) Icons.Rounded.Pause else Icons.Rounded.Radio,
                    contentDescription = null,
                    tint = if (isCurrent) Color.White else theme.accent,
                    modifier = Modifier.size(19.dp)
                )
            }
        }

        Spacer(modifier = Modifier.width(12.dp))

        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = station.name,
                fontSize = 14.sp,
                fontWeight = if (isCurrent) FontWeight.Bold else FontWeight.Medium,
                fontFamily = theme.titleFontFamily,
                color = if (isCurrent) theme.accent else theme.primaryText,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
            Spacer(modifier = Modifier.height(3.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(station.category, fontSize = 11.sp, color = theme.secondaryText)
                Text(" · ", fontSize = 11.sp, color = theme.secondaryText.copy(alpha = 0.6f))
                Text(
                    text = station.badgeText,
                    fontSize = 10.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = if (station.isHttps) theme.secondaryAccent else theme.secondaryText
                )
            }
        }

        IconButton(onClick = onToggleFavorite, modifier = Modifier.size(38.dp)) {
            Icon(
                imageVector = if (isFavorite) Icons.Rounded.Favorite else Icons.Rounded.FavoriteBorder,
                contentDescription = "收藏",
                tint = if (isFavorite) theme.accent else theme.secondaryText.copy(alpha = 0.65f),
                modifier = Modifier.size(20.dp)
            )
        }
    }
}
