package com.auraradio.android.ui

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Bedtime
import androidx.compose.material.icons.rounded.CleaningServices
import androidx.compose.material.icons.rounded.Favorite
import androidx.compose.material.icons.rounded.FavoriteBorder
import androidx.compose.material.icons.rounded.LibraryMusic
import androidx.compose.material.icons.rounded.MusicNote
import androidx.compose.material.icons.rounded.Radio
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.auraradio.android.data.StationRepository
import com.auraradio.android.model.AppTheme
import com.auraradio.android.model.RootTab
import com.auraradio.android.playback.AmbientSoundscape
import com.auraradio.android.playback.EqPreset
import com.auraradio.android.ui.components.CategoryOrderSheet
import com.auraradio.android.ui.components.EqualizerSheet
import com.auraradio.android.ui.components.MiniPlayerBar
import com.auraradio.android.ui.components.NowPlayingDialog
import com.auraradio.android.ui.components.SleepTimerSheet
import com.auraradio.android.ui.components.StationScannerSheet
import com.auraradio.android.ui.components.ThemeBackdrop
import com.auraradio.android.ui.components.ThemePickerSheet
import com.auraradio.android.ui.components.iconVector
import com.auraradio.android.ui.screens.FavoritesScreen
import com.auraradio.android.ui.screens.LocalMusicScreen
import com.auraradio.android.ui.screens.RadioListScreen
import com.auraradio.android.viewmodel.RadioViewModel

@OptIn(ExperimentalFoundationApi::class)
@Composable
fun AuraRadioApp(viewModel: RadioViewModel) {
    val theme by viewModel.theme.collectAsState()
    val categories by viewModel.categories.collectAsState()
    val allStations by viewModel.allStations.collectAsState()
    val removedStationIds by viewModel.removedStationIds.collectAsState()
    val favoriteIds by viewModel.favoriteIds.collectAsState()
    val recentIds by viewModel.recentIds.collectAsState()
    val categoryOrder by viewModel.categoryOrder.collectAsState()
    val localTracks by viewModel.localTracks.collectAsState()
    val importMessage by viewModel.importMessage.collectAsState()
    val isImporting by viewModel.isImporting.collectAsState()
    val playback by viewModel.playback.collectAsState()
    val eqState by viewModel.eqState.collectAsState()
    val ambientState by viewModel.ambientState.collectAsState()
    val scanState by viewModel.scanState.collectAsState()

    var selectedTab by rememberSaveable { mutableStateOf(RootTab.RADIO) }
    var selectedCategoryKey by rememberSaveable { mutableStateOf(StationRepository.ALL_CATEGORY_KEY) }
    var showNowPlaying by remember { mutableStateOf(false) }
    var showThemePicker by remember { mutableStateOf(false) }
    var showEqualizer by remember { mutableStateOf(false) }
    var showSleepTimer by remember { mutableStateOf(false) }
    var showCategoryOrder by remember { mutableStateOf(false) }
    var showScanner by remember { mutableStateOf(false) }

    val favoriteStations = remember(favoriteIds, allStations) { viewModel.favoriteStations() }
    val recentStations = remember(recentIds, removedStationIds) { viewModel.recentStations() }
    val availableCountries = remember(selectedCategoryKey, categories, allStations) {
        viewModel.countriesForCategory(selectedCategoryKey)
    }

    val filePickerLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.OpenMultipleDocuments()
    ) { uris ->
        if (uris.isNotEmpty()) {
            viewModel.importLocalFiles(uris)
        }
    }

    val folderPickerLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.OpenDocumentTree()
    ) { treeUri ->
        if (treeUri != null) {
            viewModel.importLocalFolder(treeUri)
        }
    }

    Box(modifier = Modifier.fillMaxSize()) {
        // Living 120Hz theme scene behind everything (edge-to-edge)
        ThemeBackdrop(theme = theme, isPlaying = playback.isPlaying)

        Column(
            modifier = Modifier
                .fillMaxSize()
                .statusBarsPadding()
        ) {
            // Top Header Bar (unified single-line layout across all 4 themes)
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(60.dp)
                    .padding(horizontal = 16.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = "风听电台",
                        fontSize = 21.sp,
                        fontWeight = FontWeight.Bold,
                        fontFamily = theme.titleFontFamily,
                        color = theme.primaryText,
                        maxLines = 1,
                        softWrap = false
                    )
                    Text(
                        text = theme.subtitle,
                        fontSize = 11.sp,
                        color = theme.secondaryText,
                        maxLines = 1,
                        softWrap = false
                    )
                }

                // Sound FX quick button
                val fxActive = ambientState.mode != AmbientSoundscape.OFF || eqState.preset != EqPreset.FLAT || eqState.bassBoostPercent > 0
                Box(
                    modifier = Modifier
                        .size(34.dp)
                        .clip(CircleShape)
                        .background(if (fxActive) theme.accent else theme.cardBackground)
                        .border(1.dp, theme.cardBorder, CircleShape)
                        .clickable { showEqualizer = true },
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        Icons.Rounded.Tune,
                        contentDescription = "音效",
                        tint = if (fxActive) Color.White else theme.primaryText,
                        modifier = Modifier.size(17.dp)
                    )
                }

                Spacer(modifier = Modifier.width(6.dp))

                // Sleep Timer button
                Row(
                    modifier = Modifier
                        .height(34.dp)
                        .clip(RoundedCornerShape(50))
                        .background(if (playback.isSleepTimerActive) theme.accent else theme.cardBackground)
                        .border(1.dp, theme.cardBorder, RoundedCornerShape(50))
                        .clickable { showSleepTimer = true }
                        .padding(horizontal = if (playback.isSleepTimerActive) 8.dp else 8.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        Icons.Rounded.Bedtime,
                        contentDescription = "定时关机",
                        tint = if (playback.isSleepTimerActive) Color.White else theme.primaryText,
                        modifier = Modifier.size(16.dp)
                    )
                    if (playback.isSleepTimerActive) {
                        Spacer(modifier = Modifier.width(3.dp))
                        Text(
                            text = playback.formattedSleepRemaining,
                            fontSize = 10.sp,
                            fontWeight = FontWeight.Bold,
                            color = Color.White,
                            maxLines = 1,
                            softWrap = false
                        )
                    }
                }

                Spacer(modifier = Modifier.width(6.dp))

                // Station Scanner button (placed right beside Sleep Timer)
                Box(
                    modifier = Modifier
                        .size(34.dp)
                        .clip(CircleShape)
                        .background(theme.cardBackground)
                        .border(1.dp, theme.cardBorder, CircleShape)
                        .clickable { showScanner = true },
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        Icons.Rounded.CleaningServices,
                        contentDescription = "电台扫描与清理",
                        tint = theme.primaryText,
                        modifier = Modifier.size(16.dp)
                    )
                }

                Spacer(modifier = Modifier.width(6.dp))

                // One-tap Theme Switcher pill (Tap = instant cycle, Long Press = full 12-theme picker)
                Row(
                    modifier = Modifier
                        .height(34.dp)
                        .shadow(6.dp, RoundedCornerShape(50))
                        .clip(RoundedCornerShape(50))
                        .background(theme.accent)
                        .combinedClickable(
                            onClick = { viewModel.cycleTheme() },
                            onLongClick = { showThemePicker = true }
                        )
                        .padding(horizontal = 10.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(theme.iconVector(), contentDescription = null, tint = Color.White, modifier = Modifier.size(13.dp))
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = theme.displayName,
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        color = Color.White,
                        maxLines = 1,
                        softWrap = false
                    )
                }
            }

            // Tab Content
            Box(modifier = Modifier.weight(1f)) {
                when (selectedTab) {
                    RootTab.RADIO -> RadioListScreen(
                        theme = theme,
                        categories = categories,
                        allStations = allStations,
                        categoryOrder = categoryOrder,
                        selectedCategoryKey = selectedCategoryKey,
                        onSelectCategory = { selectedCategoryKey = it },
                        availableCountries = availableCountries,
                        stationCountProvider = { viewModel.stationCountForCategory(it) },
                        favoriteIds = favoriteIds,
                        playback = playback,
                        loadError = viewModel.loadError,
                        onPlayStation = { st, q -> viewModel.playStation(st, q) },
                        onTogglePlayPause = { viewModel.togglePlayPause() },
                        onToggleFavorite = { viewModel.toggleFavorite(it) },
                        onPlayRandom = { viewModel.playRandomStation() },
                        onOpenCategoryOrder = { showCategoryOrder = true }
                    )
                    RootTab.FAVORITES -> FavoritesScreen(
                        theme = theme,
                        favoriteStations = favoriteStations,
                        recentStations = recentStations,
                        playback = playback,
                        onPlayStation = { st, q -> viewModel.playStation(st, q) },
                        onTogglePlayPause = { viewModel.togglePlayPause() },
                        onToggleFavorite = { viewModel.toggleFavorite(it) },
                        onPlayRandom = { viewModel.playRandomStation() }
                    )
                    RootTab.LOCAL_MUSIC -> LocalMusicScreen(
                        theme = theme,
                        tracks = localTracks,
                        playback = playback,
                        isImporting = isImporting,
                        importMessage = importMessage,
                        onImportFiles = { filePickerLauncher.launch(arrayOf("audio/*", "*/*")) },
                        onImportFolder = { folderPickerLauncher.launch(null) },
                        onCyclePlayMode = { viewModel.cycleLocalPlayMode() },
                        onPlayTrack = { tr, q -> viewModel.playLocalTrack(tr, q) },
                        onTogglePlayPause = { viewModel.togglePlayPause() },
                        onDeleteTrack = { viewModel.deleteLocalTrack(it) },
                        onDismissMessage = { viewModel.clearImportMessage() }
                    )
                }
            }
        }

        // Bottom Floating Mini-Player + Themed Navigation Bar
        Column(
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .fillMaxWidth()
        ) {
            MiniPlayerBar(
                theme = theme,
                playback = playback,
                onTogglePlayPause = { viewModel.togglePlayPause() },
                onNext = { viewModel.playNext() },
                onExpand = { showNowPlaying = true },
                modifier = Modifier.padding(horizontal = 12.dp, vertical = 8.dp)
            )

            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(theme.tabBarBackground)
                    .border(0.6.dp, theme.cardBorder)
                    .navigationBarsPadding()
                    .padding(horizontal = 8.dp, vertical = 6.dp),
                horizontalArrangement = Arrangement.SpaceEvenly
            ) {
                RootTab.entries.forEach { tab ->
                    val selected = tab == selectedTab
                    val icon = when (tab) {
                        RootTab.RADIO -> Icons.Rounded.Radio
                        RootTab.FAVORITES -> if (selected) Icons.Rounded.Favorite else Icons.Rounded.FavoriteBorder
                        RootTab.LOCAL_MUSIC -> if (selected) Icons.Rounded.LibraryMusic else Icons.Rounded.MusicNote
                    }
                    Column(
                        modifier = Modifier
                            .weight(1f)
                            .clip(RoundedCornerShape(12.dp))
                            .clickable { selectedTab = tab }
                            .padding(vertical = 4.dp),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        Icon(
                            imageVector = icon,
                            contentDescription = tab.label,
                            tint = if (selected) theme.accent else theme.secondaryText,
                            modifier = Modifier.size(22.dp)
                        )
                        Spacer(modifier = Modifier.height(2.dp))
                        Text(
                            text = tab.label,
                            fontSize = 11.sp,
                            fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium,
                            color = if (selected) theme.accent else theme.secondaryText
                        )
                    }
                }
            }
        }
    }

    if (showNowPlaying) {
        NowPlayingDialog(
            theme = theme,
            playback = playback,
            eqState = eqState,
            ambientState = ambientState,
            isFavorite = playback.currentStation?.id?.let { it in favoriteIds } == true,
            onToggleFavorite = { playback.currentStation?.let { viewModel.toggleFavorite(it) } },
            onTogglePlayPause = { viewModel.togglePlayPause() },
            onPrevious = { viewModel.playPrevious() },
            onNext = { viewModel.playNext() },
            onSeek = { viewModel.seekTo(it) },
            onCycleLocalMode = { viewModel.cycleLocalPlayMode() },
            onReconnect = { viewModel.reconnectCurrentStation() },
            onOpenEq = { showEqualizer = true },
            onOpenSleepTimer = { showSleepTimer = true },
            onOpenThemePicker = { showThemePicker = true },
            onDismiss = { showNowPlaying = false }
        )
    }

    if (showThemePicker) {
        ThemePickerSheet(
            currentTheme = theme,
            onSelect = { viewModel.selectTheme(it) },
            onDismiss = { showThemePicker = false }
        )
    }

    if (showEqualizer) {
        EqualizerSheet(
            theme = theme,
            eqState = eqState,
            ambientState = ambientState,
            onToggleEq = { viewModel.setEqEnabled(it) },
            onSelectPreset = { viewModel.applyEqPreset(it) },
            onBandGainChange = { i, db -> viewModel.setEqBandGain(i, db) },
            onBassBoostChange = { viewModel.setBassBoostPercent(it) },
            onReverbChange = { viewModel.setReverbMode(it) },
            onResetEq = { viewModel.resetEq() },
            onSelectAmbient = { viewModel.setAmbientMode(it) },
            onAmbientVolumeChange = { viewModel.setAmbientVolume(it) },
            onDismiss = { showEqualizer = false }
        )
    }

    if (showSleepTimer) {
        SleepTimerSheet(
            theme = theme,
            remainingSeconds = playback.sleepRemainingSeconds,
            formattedRemaining = playback.formattedSleepRemaining,
            onSetMinutes = { viewModel.setSleepTimerMinutes(it) },
            onDismiss = { showSleepTimer = false }
        )
    }

    if (showCategoryOrder) {
        CategoryOrderSheet(
            theme = theme,
            categoryOrder = categoryOrder,
            stationCountProvider = { viewModel.stationCountForCategory(it) },
            onMoveUp = { viewModel.moveCategoryUp(it) },
            onMoveDown = { viewModel.moveCategoryDown(it) },
            onMoveToTop = { viewModel.moveCategoryToTop(it) },
            onReset = { viewModel.resetCategoryOrder() },
            onDismiss = { showCategoryOrder = false }
        )
    }

    if (showScanner) {
        StationScannerSheet(
            theme = theme,
            currentCategoryKey = selectedCategoryKey,
            currentCategoryStations = viewModel.stationsForCategory(selectedCategoryKey),
            allStations = allStations,
            removedCount = removedStationIds.size,
            scanState = scanState,
            onStartScan = { viewModel.startStationScan(it) },
            onStopScan = { viewModel.stopStationScan() },
            onCleanFailed = { viewModel.removeFailedStations(it) },
            onRestoreAll = { viewModel.restoreAllRemovedStations() },
            onDismiss = { showScanner = false }
        )
    }
}
