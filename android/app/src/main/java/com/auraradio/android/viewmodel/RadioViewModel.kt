package com.auraradio.android.viewmodel

import android.app.Application
import android.content.ComponentName
import android.net.Uri
import android.os.Bundle
import androidx.core.content.ContextCompat
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import androidx.media3.common.MediaItem
import androidx.media3.common.MediaMetadata
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.session.MediaController
import androidx.media3.session.SessionToken
import com.auraradio.android.data.LocalMusicRepository
import com.auraradio.android.data.StationRepository
import com.auraradio.android.model.AppTheme
import com.auraradio.android.model.CountryFilterOption
import com.auraradio.android.model.LocalPlayMode
import com.auraradio.android.model.LocalTrack
import com.auraradio.android.model.RadioStation
import com.auraradio.android.model.StationCategory
import com.auraradio.android.playback.AmbientSoundscape
import com.auraradio.android.playback.AmbientUiState
import com.auraradio.android.playback.AudioEngineHolder
import com.auraradio.android.playback.EqPreset
import com.auraradio.android.playback.EqUiState
import com.auraradio.android.playback.RadioPlaybackService
import com.auraradio.android.playback.ReverbMode
import com.auraradio.android.playback.StationScanState
import com.auraradio.android.playback.StationScanner
import com.google.common.util.concurrent.ListenableFuture
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

data class PlaybackUiState(
    val isPlaying: Boolean = false,
    val isBuffering: Boolean = false,
    val errorMessage: String? = null,
    val isRadio: Boolean = false,
    val isLocal: Boolean = false,
    val currentStation: RadioStation? = null,
    val currentLocalTrack: LocalTrack? = null,
    val liveStreamTitle: String? = null,
    val positionMs: Long = 0L,
    val durationMs: Long = 0L,
    val localPlayMode: LocalPlayMode = LocalPlayMode.SEQUENCE,
    val sleepRemainingSeconds: Int = 0
) {
    val currentTitle: String
        get() = currentStation?.name
            ?: currentLocalTrack?.title
            ?: "选择电台或本地音乐"

    val currentSubtitle: String
        get() = when {
            currentStation != null -> {
                val live = liveStreamTitle?.takeIf { it.isNotBlank() && it != currentStation.name }
                if (live != null) "${currentStation.category} · $live"
                else "${currentStation.category} · ${currentStation.badgeText}"
            }
            currentLocalTrack != null -> {
                "${currentLocalTrack.artist} · ${currentLocalTrack.formatBadge}"
            }
            else -> "全球 2800+ 电台 · 支持多格式本地音频"
        }

    val isSleepTimerActive: Boolean get() = sleepRemainingSeconds > 0

    val formattedSleepRemaining: String
        get() {
            if (sleepRemainingSeconds <= 0) return ""
            val m = sleepRemainingSeconds / 60
            val s = sleepRemainingSeconds % 60
            return "%02d:%02d".format(m, s)
        }
}

class RadioViewModel(application: Application) : AndroidViewModel(application) {

    private val stationRepo = StationRepository(application)
    private val localRepo = LocalMusicRepository(application)
    private val fxController = AudioEngineHolder.fx(application)
    private val ambientPlayer = AudioEngineHolder.ambient(application)
    private val scanner = StationScanner(viewModelScope)

    val eqState: StateFlow<EqUiState> = fxController.state
    val ambientState: StateFlow<AmbientUiState> = ambientPlayer.state
    val scanState: StateFlow<StationScanState> = scanner.state

    private val rawCategories: List<StationCategory> = stationRepo.categories
    val loadError: String? = stationRepo.loadError

    private val _removedStationIds = MutableStateFlow(stationRepo.getRemovedStationIds())
    val removedStationIds: StateFlow<Set<String>> = _removedStationIds.asStateFlow()

    private val _categories = MutableStateFlow(filterCategories(rawCategories, _removedStationIds.value))
    val categories: StateFlow<List<StationCategory>> = _categories.asStateFlow()

    private val _allStations = MutableStateFlow(_categories.value.flatMap { it.stations })
    val allStations: StateFlow<List<RadioStation>> = _allStations.asStateFlow()

    private val _theme = MutableStateFlow(stationRepo.getSavedTheme())
    val theme: StateFlow<AppTheme> = _theme.asStateFlow()

    private val _favoriteIds = MutableStateFlow(stationRepo.getFavoriteIds())
    val favoriteIds: StateFlow<Set<String>> = _favoriteIds.asStateFlow()

    private val _recentIds = MutableStateFlow(stationRepo.getRecentIds())
    val recentIds: StateFlow<List<String>> = _recentIds.asStateFlow()

    private val _categoryOrder = MutableStateFlow(stationRepo.getCategoryOrder())
    val categoryOrder: StateFlow<List<String>> = _categoryOrder.asStateFlow()

    private val _localTracks = MutableStateFlow(localRepo.loadTracks())
    val localTracks: StateFlow<List<LocalTrack>> = _localTracks.asStateFlow()

    private val _importMessage = MutableStateFlow<String?>(null)
    val importMessage: StateFlow<String?> = _importMessage.asStateFlow()

    private val _isImporting = MutableStateFlow(false)
    val isImporting: StateFlow<Boolean> = _isImporting.asStateFlow()

    private val _playback = MutableStateFlow(PlaybackUiState())
    val playback: StateFlow<PlaybackUiState> = _playback.asStateFlow()

    private var controllerFuture: ListenableFuture<MediaController>? = null
    private var mediaController: MediaController? = null
    private var activeStationQueue: List<RadioStation> = emptyList()
    private var activeLocalQueue: List<LocalTrack> = emptyList()
    private var pendingAction: (() -> Unit)? = null
    private var sleepJob: Job? = null
    private var retryCount: Int = 0

    init {
        restoreLastPlayedStation()
        connectToService()
        startProgressTicker()
    }

    private fun restoreLastPlayedStation() {
        val savedId = stationRepo.getLastPlayedStationId() ?: return
        if (savedId in _removedStationIds.value) return
        val station = stationRepo.findStationById(savedId) ?: return
        activeStationQueue = _allStations.value
        _playback.update {
            it.copy(
                isRadio = true,
                isLocal = false,
                currentStation = station,
                currentLocalTrack = null,
                isPlaying = false,
                isBuffering = false
            )
        }
    }

    private fun connectToService() {
        val context = getApplication<Application>()
        val token = SessionToken(context, ComponentName(context, RadioPlaybackService::class.java))
        val future = MediaController.Builder(context, token).buildAsync()
        controllerFuture = future
        future.addListener(
            {
                try {
                    val controller = future.get()
                    mediaController = controller
                    controller.addListener(playerListener)
                    syncStateFromController(controller)
                    pendingAction?.invoke()
                    pendingAction = null
                } catch (_: Exception) {
                }
            },
            ContextCompat.getMainExecutor(context)
        )
    }

    private val playerListener = object : Player.Listener {
        override fun onIsPlayingChanged(isPlaying: Boolean) {
            _playback.update { it.copy(isPlaying = isPlaying) }
            if (isPlaying) {
                retryCount = 0
                ambientPlayer.resumeIfConfigured()
            }
        }

        override fun onPlaybackStateChanged(playbackState: Int) {
            val buffering = playbackState == Player.STATE_BUFFERING
            _playback.update { state ->
                state.copy(
                    isBuffering = buffering,
                    errorMessage = if (playbackState == Player.STATE_READY) null else state.errorMessage
                )
            }
        }

        override fun onMediaItemTransition(mediaItem: MediaItem?, reason: Int) {
            mediaController?.let { syncCurrentItem(it, mediaItem) }
        }

        override fun onMediaMetadataChanged(mediaMetadata: MediaMetadata) {
            val title = mediaMetadata.title?.toString()?.trim()
            val curStation = _playback.value.currentStation
            if (curStation != null && !title.isNullOrBlank() && title != curStation.name) {
                _playback.update { it.copy(liveStreamTitle = title) }
            }
        }

        override fun onPlayerError(error: PlaybackException) {
            val curStation = _playback.value.currentStation
            if (curStation != null && retryCount < 2) {
                retryCount++
                _playback.update { it.copy(isBuffering = true, errorMessage = null) }
                viewModelScope.launch {
                    delay(1200)
                    mediaController?.prepare()
                    mediaController?.play()
                }
            } else {
                _playback.update {
                    it.copy(
                        isPlaying = false,
                        isBuffering = false,
                        errorMessage = "信号源暂时无法连接，点击重试"
                    )
                }
            }
        }
    }

    private fun syncStateFromController(controller: MediaController) {
        syncCurrentItem(controller, controller.currentMediaItem)
        _playback.update {
            it.copy(
                isPlaying = controller.isPlaying,
                isBuffering = controller.playbackState == Player.STATE_BUFFERING,
                positionMs = controller.currentPosition.coerceAtLeast(0L),
                durationMs = controller.duration.coerceAtLeast(0L)
            )
        }
    }

    private fun syncCurrentItem(controller: MediaController, item: MediaItem?) {
        val extras = item?.mediaMetadata?.extras
        val kind = extras?.getString(EXTRA_KIND)
        val itemId = item?.mediaId ?: return

        if (kind == KIND_RADIO) {
            val station = activeStationQueue.firstOrNull { it.id == itemId }
                ?: stationRepo.findStationById(itemId)
            if (station != null) {
                recordRecent(station)
                stationRepo.saveLastPlayedStationId(station.id)
                _playback.update {
                    it.copy(
                        isRadio = true,
                        isLocal = false,
                        currentStation = station,
                        currentLocalTrack = null,
                        liveStreamTitle = null,
                        errorMessage = null,
                        positionMs = 0L,
                        durationMs = 0L
                    )
                }
            }
        } else if (kind == KIND_LOCAL) {
            val track = activeLocalQueue.firstOrNull { it.id == itemId }
                ?: _localTracks.value.firstOrNull { it.id == itemId }
            if (track != null) {
                _playback.update {
                    it.copy(
                        isRadio = false,
                        isLocal = true,
                        currentStation = null,
                        currentLocalTrack = track,
                        liveStreamTitle = null,
                        errorMessage = null,
                        positionMs = controller.currentPosition.coerceAtLeast(0L),
                        durationMs = controller.duration.takeIf { d -> d > 0 } ?: track.durationMs
                    )
                }
            }
        }
    }

    private fun startProgressTicker() {
        viewModelScope.launch {
            while (isActive) {
                delay(450)
                val ctrl = mediaController ?: continue
                if (_playback.value.isLocal && ctrl.isPlaying) {
                    val pos = ctrl.currentPosition.coerceAtLeast(0L)
                    val dur = ctrl.duration.takeIf { it > 0 } ?: _playback.value.currentLocalTrack?.durationMs ?: 0L
                    _playback.update { it.copy(positionMs = pos, durationMs = dur) }
                }
            }
        }
    }

    // MARK: - Theme

    fun cycleTheme() {
        selectTheme(_theme.value.next())
    }

    fun selectTheme(newTheme: AppTheme) {
        _theme.value = newTheme
        stationRepo.saveTheme(newTheme)
    }

    // MARK: - Stations & Favorites

    fun favoriteStations(): List<RadioStation> {
        val favs = _favoriteIds.value
        return _allStations.value.filter { it.id in favs }
    }

    fun recentStations(): List<RadioStation> {
        val removed = _removedStationIds.value
        return _recentIds.value.filterNot { it in removed }.mapNotNull { stationRepo.findStationById(it) }
    }

    fun toggleFavorite(station: RadioStation) {
        val updated = _favoriteIds.value.toMutableSet()
        if (!updated.add(station.id)) {
            updated.remove(station.id)
        }
        _favoriteIds.value = updated
        stationRepo.saveFavoriteIds(updated)
    }

    fun stationCountForCategory(key: String): Int {
        if (key == StationRepository.ALL_CATEGORY_KEY) return _allStations.value.size
        return _categories.value.firstOrNull { it.name == key }?.stations?.size ?: 0
    }

    fun stationsForCategory(key: String): List<RadioStation> {
        if (key == StationRepository.ALL_CATEGORY_KEY) return _allStations.value
        return _categories.value.firstOrNull { it.name == key }?.stations ?: emptyList()
    }

    fun countriesForCategory(key: String): List<CountryFilterOption> {
        val base = stationsForCategory(key)
        val counts = linkedMapOf<String, Int>()
        base.forEach { st ->
            counts[st.countryCode] = (counts[st.countryCode] ?: 0) + 1
        }
        return counts.entries
            .map { CountryFilterOption(it.key, it.value) }
            .sortedWith(compareByDescending<CountryFilterOption> { it.count }.thenBy { it.code })
    }

    fun startStationScan(stations: List<RadioStation>) = scanner.startScan(stations)
    fun stopStationScan() = scanner.stopScan()

    fun removeFailedStations(ids: Set<String>) {
        if (ids.isEmpty()) return
        val curId = _playback.value.currentStation?.id
        if (curId != null && curId in ids) {
            mediaController?.pause()
        }
        val updated = _removedStationIds.value + ids
        _removedStationIds.value = updated
        stationRepo.saveRemovedStationIds(updated)
        refreshActiveStations(updated)
        scanner.clearFailures()
    }

    fun restoreAllRemovedStations() {
        _removedStationIds.value = emptySet()
        stationRepo.saveRemovedStationIds(emptySet())
        refreshActiveStations(emptySet())
    }

    private fun refreshActiveStations(removed: Set<String>) {
        val filtered = filterCategories(rawCategories, removed)
        _categories.value = filtered
        _allStations.value = filtered.flatMap { it.stations }
    }

    private fun filterCategories(source: List<StationCategory>, removed: Set<String>): List<StationCategory> {
        if (removed.isEmpty()) return source
        return source.map { cat ->
            cat.copy(stations = cat.stations.filterNot { it.id in removed })
        }
    }

    fun moveCategoryUp(index: Int) {
        val list = _categoryOrder.value.toMutableList()
        if (index <= 0 || index >= list.size) return
        val item = list.removeAt(index)
        list.add(index - 1, item)
        _categoryOrder.value = list
        stationRepo.saveCategoryOrder(list)
    }

    fun moveCategoryDown(index: Int) {
        val list = _categoryOrder.value.toMutableList()
        if (index < 0 || index >= list.lastIndex) return
        val item = list.removeAt(index)
        list.add(index + 1, item)
        _categoryOrder.value = list
        stationRepo.saveCategoryOrder(list)
    }

    fun moveCategoryToTop(index: Int) {
        val list = _categoryOrder.value.toMutableList()
        if (index <= 0 || index >= list.size) return
        val item = list.removeAt(index)
        list.add(0, item)
        _categoryOrder.value = list
        stationRepo.saveCategoryOrder(list)
    }

    fun resetCategoryOrder() {
        val defaults = stationRepo.defaultCategoryOrder()
        _categoryOrder.value = defaults
        stationRepo.saveCategoryOrder(defaults)
    }

    private fun recordRecent(station: RadioStation) {
        val updated = _recentIds.value.toMutableList()
        updated.removeAll { it == station.id }
        updated.add(0, station.id)
        val trimmed = updated.take(24)
        _recentIds.value = trimmed
        stationRepo.saveRecentIds(trimmed)
    }

    // MARK: - Playback Controls

    fun playStation(station: RadioStation, queue: List<RadioStation> = _allStations.value) {
        val finalQueue = when {
            queue.size > 1 -> queue
            _allStations.value.isNotEmpty() -> _allStations.value
            else -> listOf(station)
        }
        val startIdx = finalQueue.indexOfFirst { it.id == station.id }.coerceAtLeast(0)
        activeStationQueue = finalQueue
        retryCount = 0
        recordRecent(station)
        stationRepo.saveLastPlayedStationId(station.id)

        _playback.update {
            it.copy(
                isRadio = true,
                isLocal = false,
                currentStation = station,
                currentLocalTrack = null,
                liveStreamTitle = null,
                isBuffering = true,
                errorMessage = null,
                positionMs = 0L,
                durationMs = 0L
            )
        }

        runWithController { ctrl ->
            val mediaItems = finalQueue.map { st ->
                val extras = Bundle().apply { putString(EXTRA_KIND, KIND_RADIO) }
                MediaItem.Builder()
                    .setMediaId(st.id)
                    .setUri(st.url)
                    .setMediaMetadata(
                        MediaMetadata.Builder()
                            .setTitle(st.name)
                            .setArtist("${st.category} · ${st.badgeText}")
                            .setExtras(extras)
                            .build()
                    )
                    .build()
            }
            ctrl.volume = 1f
            ambientPlayer.setMasterFade(1f)
            ctrl.repeatMode = Player.REPEAT_MODE_ALL
            ctrl.shuffleModeEnabled = false
            ctrl.setMediaItems(mediaItems, startIdx, 0L)
            ctrl.prepare()
            ctrl.play()
        }
    }

    fun playRandomStation() {
        val list = _allStations.value
        val curId = _playback.value.currentStation?.id
        val candidates = list.filter { it.id != curId }
        val picked = (if (candidates.isNotEmpty()) candidates else list).randomOrNull() ?: return
        playStation(picked, list)
    }

    fun playLocalTrack(track: LocalTrack, queue: List<LocalTrack> = _localTracks.value) {
        val finalQueue = if (queue.isNotEmpty()) queue else listOf(track)
        val startIdx = finalQueue.indexOfFirst { it.id == track.id }.coerceAtLeast(0)
        activeLocalQueue = finalQueue
        retryCount = 0

        _playback.update {
            it.copy(
                isRadio = false,
                isLocal = true,
                currentStation = null,
                currentLocalTrack = track,
                liveStreamTitle = null,
                isBuffering = false,
                errorMessage = null,
                positionMs = 0L,
                durationMs = track.durationMs
            )
        }

        runWithController { ctrl ->
            val mediaItems = finalQueue.map { tr ->
                val extras = Bundle().apply { putString(EXTRA_KIND, KIND_LOCAL) }
                MediaItem.Builder()
                    .setMediaId(tr.id)
                    .setUri(Uri.parse(tr.uriString))
                    .setMediaMetadata(
                        MediaMetadata.Builder()
                            .setTitle(tr.title)
                            .setArtist("${tr.artist} · ${tr.formatBadge}")
                            .setExtras(extras)
                            .build()
                    )
                    .build()
            }
            ctrl.volume = 1f
            ambientPlayer.setMasterFade(1f)
            applyLocalPlayModeToController(ctrl, _playback.value.localPlayMode)
            ctrl.setMediaItems(mediaItems, startIdx, 0L)
            ctrl.prepare()
            ctrl.play()
        }
    }

    fun togglePlayPause() {
        val ctrl = mediaController
        val cur = _playback.value
        if (cur.currentStation == null && cur.currentLocalTrack == null) {
            val firstFav = favoriteStations().firstOrNull() ?: _allStations.value.firstOrNull()
            if (firstFav != null) {
                playStation(firstFav)
            } else {
                _localTracks.value.firstOrNull()?.let { playLocalTrack(it) }
            }
            return
        }
        if (ctrl == null) return

        if (cur.errorMessage != null && cur.currentStation != null) {
            playStation(cur.currentStation, activeStationQueue.ifEmpty { _allStations.value })
            return
        }

        if (ctrl.mediaItemCount == 0 && cur.currentStation != null) {
            playStation(cur.currentStation, activeStationQueue.ifEmpty { _allStations.value })
            return
        }

        if (ctrl.isPlaying || cur.isBuffering) {
            ctrl.pause()
        } else {
            ctrl.volume = 1f
            ambientPlayer.setMasterFade(1f)
            ctrl.prepare()
            ctrl.play()
        }
    }

    fun playNext() {
        val ctrl = mediaController ?: return
        if (_playback.value.isRadio) {
            val count = ctrl.mediaItemCount
            if (count > 0) {
                val nextIdx = (ctrl.currentMediaItemIndex + 1) % count
                ctrl.seekTo(nextIdx, 0L)
                ctrl.prepare()
                ctrl.play()
            } else if (activeStationQueue.isNotEmpty()) {
                playStation(activeStationQueue.first(), activeStationQueue)
            }
            return
        }
        if (ctrl.hasNextMediaItem()) {
            ctrl.seekToNextMediaItem()
            ctrl.play()
        } else if (_playback.value.isLocal && activeLocalQueue.isNotEmpty()) {
            playLocalTrack(activeLocalQueue.first(), activeLocalQueue)
        }
    }

    fun playPrevious() {
        val ctrl = mediaController ?: return
        if (_playback.value.isRadio) {
            val count = ctrl.mediaItemCount
            if (count > 0) {
                val prevIdx = (ctrl.currentMediaItemIndex - 1 + count) % count
                ctrl.seekTo(prevIdx, 0L)
                ctrl.prepare()
                ctrl.play()
            } else if (activeStationQueue.isNotEmpty()) {
                playStation(activeStationQueue.last(), activeStationQueue)
            }
            return
        }
        if (_playback.value.isLocal && ctrl.currentPosition > 4000L) {
            ctrl.seekTo(0L)
            return
        }
        if (ctrl.hasPreviousMediaItem()) {
            ctrl.seekToPreviousMediaItem()
            ctrl.play()
        } else if (_playback.value.isLocal && activeLocalQueue.isNotEmpty()) {
            playLocalTrack(activeLocalQueue.last(), activeLocalQueue)
        }
    }

    fun reconnectCurrentStation() {
        val st = _playback.value.currentStation ?: return
        playStation(st, activeStationQueue.ifEmpty { _allStations.value })
    }

    fun seekTo(positionMs: Long) {
        if (!_playback.value.isLocal) return
        val clamped = positionMs.coerceIn(0L, _playback.value.durationMs.coerceAtLeast(1L))
        mediaController?.seekTo(clamped)
        _playback.update { it.copy(positionMs = clamped) }
    }

    fun cycleLocalPlayMode() {
        val next = _playback.value.localPlayMode.next()
        _playback.update { it.copy(localPlayMode = next) }
        mediaController?.let { ctrl ->
            if (_playback.value.isLocal) {
                applyLocalPlayModeToController(ctrl, next)
            }
        }
    }

    private fun applyLocalPlayModeToController(ctrl: MediaController, mode: LocalPlayMode) {
        when (mode) {
            LocalPlayMode.SEQUENCE -> {
                ctrl.shuffleModeEnabled = false
                ctrl.repeatMode = Player.REPEAT_MODE_ALL
            }
            LocalPlayMode.SHUFFLE -> {
                ctrl.shuffleModeEnabled = true
                ctrl.repeatMode = Player.REPEAT_MODE_ALL
            }
            LocalPlayMode.REPEAT_ONE -> {
                ctrl.shuffleModeEnabled = false
                ctrl.repeatMode = Player.REPEAT_MODE_ONE
            }
        }
    }

    // MARK: - Local Music Library

    fun importLocalFiles(uris: List<Uri>) {
        if (uris.isEmpty()) return
        _isImporting.value = true
        _importMessage.value = null
        viewModelScope.launch {
            val (updated, count) = withContext(Dispatchers.IO) {
                localRepo.importDocumentUris(uris, _localTracks.value)
            }
            _localTracks.value = updated
            _isImporting.value = false
            _importMessage.value = if (count > 0) "已导入 $count 首本地音频" else "未新增音频（可能已存在或格式不支持）"
        }
    }

    fun importLocalFolder(treeUri: Uri) {
        _isImporting.value = true
        _importMessage.value = null
        viewModelScope.launch {
            val (updated, count) = withContext(Dispatchers.IO) {
                localRepo.importFolderTree(treeUri, _localTracks.value)
            }
            _localTracks.value = updated
            _isImporting.value = false
            _importMessage.value = if (count > 0) "已从文件夹扫描导入 $count 首音频" else "该文件夹内未发现新的 MP3/FLAC/WAV 音频"
        }
    }

    fun deleteLocalTrack(track: LocalTrack) {
        if (_playback.value.currentLocalTrack?.id == track.id) {
            mediaController?.pause()
        }
        viewModelScope.launch {
            val updated = withContext(Dispatchers.IO) {
                localRepo.removeTrack(track, _localTracks.value)
            }
            _localTracks.value = updated
        }
    }

    fun clearImportMessage() {
        _importMessage.value = null
    }

    // MARK: - Sound FX & Ambient

    fun setEqEnabled(enabled: Boolean) = fxController.setEnabled(enabled)
    fun applyEqPreset(preset: EqPreset) = fxController.applyPreset(preset)
    fun setEqBandGain(index: Int, gainDb: Float) = fxController.setBandGain(index, gainDb)
    fun setBassBoostPercent(percent: Int) = fxController.setBassBoostPercent(percent)
    fun setReverbMode(mode: ReverbMode) = fxController.setReverbMode(mode)
    fun resetEq() = fxController.reset()

    fun setAmbientMode(mode: AmbientSoundscape) = ambientPlayer.setMode(mode)
    fun setAmbientVolume(volume: Float) = ambientPlayer.setVolume(volume)

    // MARK: - Sleep Timer (with 15s smooth fade-out)

    fun setSleepTimerMinutes(minutes: Int) {
        sleepJob?.cancel()
        sleepJob = null

        if (minutes <= 0) {
            _playback.update { it.copy(sleepRemainingSeconds = 0) }
            mediaController?.volume = 1f
            ambientPlayer.setMasterFade(1f)
            return
        }

        val totalSec = minutes * 60
        _playback.update { it.copy(sleepRemainingSeconds = totalSec) }
        mediaController?.volume = 1f
        ambientPlayer.setMasterFade(1f)

        sleepJob = viewModelScope.launch {
            var remaining = totalSec
            while (remaining > 0) {
                delay(1000L)
                remaining--
                _playback.update { it.copy(sleepRemainingSeconds = remaining) }
                if (remaining in 1..15) {
                    val ratio = remaining / 15f
                    mediaController?.volume = ratio
                    ambientPlayer.setMasterFade(ratio)
                }
            }
            mediaController?.pause()
            if (ambientPlayer.state.value.mode != AmbientSoundscape.OFF) {
                ambientPlayer.setMode(AmbientSoundscape.OFF)
            }
            mediaController?.volume = 1f
            ambientPlayer.setMasterFade(1f)
        }
    }

    private fun runWithController(block: (MediaController) -> Unit) {
        val ctrl = mediaController
        if (ctrl != null) {
            block(ctrl)
        } else {
            pendingAction = { mediaController?.let(block) }
        }
    }

    override fun onCleared() {
        sleepJob?.cancel()
        scanner.stopScan()
        mediaController?.removeListener(playerListener)
        controllerFuture?.let { MediaController.releaseFuture(it) }
        super.onCleared()
    }

    companion object {
        private const val EXTRA_KIND = "aura_kind"
        private const val KIND_RADIO = "radio"
        private const val KIND_LOCAL = "local"
    }
}
