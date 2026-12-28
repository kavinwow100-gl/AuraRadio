package com.auraradio.android.playback

import android.content.Context
import android.media.audiofx.BassBoost
import android.media.audiofx.Equalizer
import android.media.audiofx.PresetReverb
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlin.math.roundToInt

enum class EqPreset(
    val label: String,
    val gains5BandDb: List<Float>,
    val defaultBassPercent: Int,
    val defaultReverb: ReverbMode
) {
    FLAT("原声", listOf(0f, 0f, 0f, 0f, 0f), 0, ReverbMode.OFF),
    HITFM("HitFM 动感", listOf(5.5f, 2.5f, -1.0f, 3.5f, 5.0f), 45, ReverbMode.SMALL_ROOM),
    VOCAL("人声清晰", listOf(-2.5f, 1.5f, 5.0f, 4.0f, 1.0f), 0, ReverbMode.OFF),
    BASS_BOOST("重低音", listOf(8.0f, 5.0f, 1.0f, -0.5f, 1.5f), 75, ReverbMode.OFF),
    WARM_NIGHT("深夜暖声", listOf(3.0f, 2.5f, 1.0f, -2.0f, -4.0f), 20, ReverbMode.SMALL_ROOM),
    CONCERT_HALL("音乐厅", listOf(2.5f, 1.5f, 0.5f, 2.5f, 4.0f), 25, ReverbMode.LARGE_HALL),
    CUSTOM("自定义", listOf(0f, 0f, 0f, 0f, 0f), 0, ReverbMode.OFF);

    companion object {
        val selectablePresets = listOf(FLAT, HITFM, VOCAL, BASS_BOOST, WARM_NIGHT, CONCERT_HALL)
    }
}

enum class ReverbMode(val label: String, val presetValue: Short) {
    OFF("关闭", PresetReverb.PRESET_NONE),
    SMALL_ROOM("暖色小室", PresetReverb.PRESET_SMALLROOM),
    MEDIUM_HALL("中厅声场", PresetReverb.PRESET_MEDIUMHALL),
    LARGE_HALL("音乐厅", PresetReverb.PRESET_LARGEHALL)
}

data class EqUiState(
    val enabled: Boolean = true,
    val preset: EqPreset = EqPreset.FLAT,
    val bandLabels: List<String> = listOf("60Hz", "230Hz", "910Hz", "3.6k", "14k"),
    val bandGainsDb: List<Float> = listOf(0f, 0f, 0f, 0f, 0f),
    val bassBoostPercent: Int = 0,
    val reverbMode: ReverbMode = ReverbMode.OFF,
    val hardwareAttached: Boolean = false
)

class AudioFxController(context: Context) {

    private val prefs = context.getSharedPreferences("auraradio_audiofx_v1", Context.MODE_PRIVATE)
    private var equalizer: Equalizer? = null
    private var bassBoost: BassBoost? = null
    private var presetReverb: PresetReverb? = null
    private var attachedSessionId: Int = 0
    private var minLevelMb: Short = -1500
    private var maxLevelMb: Short = 1500

    private val _state = MutableStateFlow(loadInitialState())
    val state: StateFlow<EqUiState> = _state.asStateFlow()

    @Synchronized
    fun attachToAudioSession(sessionId: Int) {
        if (sessionId <= 0 || sessionId == attachedSessionId) return
        release()
        attachedSessionId = sessionId

        var eqAttached = false
        try {
            val eq = Equalizer(0, sessionId)
            val range = eq.bandLevelRange
            if (range.size >= 2) {
                minLevelMb = range[0]
                maxLevelMb = range[1]
            }
            val count = eq.numberOfBands.toInt().coerceAtLeast(1)
            val labels = List(count) { idx ->
                val hz = eq.getCenterFreq(idx.toShort()) / 1000
                if (hz >= 1000) {
                    val khz = hz / 1000f
                    if (khz % 1f == 0f) "${khz.toInt()}k" else "%.1fk".format(khz)
                } else {
                    "${hz}Hz"
                }
            }
            val currentGains = _state.value.bandGainsDb
            val resizedGains = List(count) { idx ->
                currentGains.getOrElse(idx) { 0f }
            }
            equalizer = eq
            eqAttached = true
            _state.value = _state.value.copy(
                bandLabels = labels,
                bandGainsDb = resizedGains,
                hardwareAttached = true
            )
        } catch (_: Exception) {
            equalizer = null
        }

        try {
            bassBoost = BassBoost(0, sessionId)
        } catch (_: Exception) {
            bassBoost = null
        }

        try {
            presetReverb = PresetReverb(0, sessionId)
        } catch (_: Exception) {
            presetReverb = null
        }

        if (!eqAttached) {
            _state.value = _state.value.copy(hardwareAttached = false)
        }
        applyAllToHardware()
    }

    @Synchronized
    fun setEnabled(enabled: Boolean) {
        _state.value = _state.value.copy(enabled = enabled)
        applyAllToHardware()
        persist()
    }

    @Synchronized
    fun applyPreset(preset: EqPreset) {
        val bandCount = _state.value.bandLabels.size
        val mapped = List(bandCount) { idx ->
            val srcIdx = ((idx.toFloat() / maxOf(1, bandCount - 1)) * (preset.gains5BandDb.size - 1)).roundToInt()
                .coerceIn(0, preset.gains5BandDb.lastIndex)
            preset.gains5BandDb[srcIdx]
        }
        _state.value = _state.value.copy(
            enabled = true,
            preset = preset,
            bandGainsDb = mapped,
            bassBoostPercent = preset.defaultBassPercent,
            reverbMode = preset.defaultReverb
        )
        applyAllToHardware()
        persist()
    }

    @Synchronized
    fun setBandGain(index: Int, gainDb: Float) {
        val list = _state.value.bandGainsDb.toMutableList()
        if (index !in list.indices) return
        list[index] = gainDb.coerceIn(-12f, 12f)
        _state.value = _state.value.copy(
            preset = EqPreset.CUSTOM,
            bandGainsDb = list
        )
        applyAllToHardware()
        persist()
    }

    @Synchronized
    fun setBassBoostPercent(percent: Int) {
        _state.value = _state.value.copy(
            bassBoostPercent = percent.coerceIn(0, 100),
            preset = EqPreset.CUSTOM
        )
        applyAllToHardware()
        persist()
    }

    @Synchronized
    fun setReverbMode(mode: ReverbMode) {
        _state.value = _state.value.copy(reverbMode = mode)
        applyAllToHardware()
        persist()
    }

    @Synchronized
    fun reset() {
        applyPreset(EqPreset.FLAT)
    }

    @Synchronized
    fun release() {
        try { equalizer?.release() } catch (_: Exception) {}
        try { bassBoost?.release() } catch (_: Exception) {}
        try { presetReverb?.release() } catch (_: Exception) {}
        equalizer = null
        bassBoost = null
        presetReverb = null
        attachedSessionId = 0
    }

    private fun applyAllToHardware() {
        val s = _state.value
        try {
            equalizer?.let { eq ->
                eq.enabled = s.enabled
                val bands = eq.numberOfBands.toInt()
                for (i in 0 until bands) {
                    val db = s.bandGainsDb.getOrElse(i) { 0f }
                    val mb = (db * 100f).roundToInt()
                        .coerceIn(minLevelMb.toInt(), maxLevelMb.toInt())
                        .toShort()
                    eq.setBandLevel(i.toShort(), mb)
                }
            }
        } catch (_: Exception) {
        }

        try {
            bassBoost?.let { bb ->
                val active = s.enabled && s.bassBoostPercent > 0
                bb.enabled = active
                if (bb.strengthSupported) {
                    bb.setStrength((s.bassBoostPercent * 10).coerceIn(0, 1000).toShort())
                }
            }
        } catch (_: Exception) {
        }

        try {
            presetReverb?.let { rv ->
                val active = s.enabled && s.reverbMode != ReverbMode.OFF
                rv.preset = s.reverbMode.presetValue
                rv.enabled = active
            }
        } catch (_: Exception) {
        }
    }

    private fun loadInitialState(): EqUiState {
        val enabled = prefs.getBoolean("eq_enabled", true)
        val presetName = prefs.getString("eq_preset", EqPreset.FLAT.name)
        val preset = EqPreset.entries.firstOrNull { it.name == presetName } ?: EqPreset.FLAT
        val gainsRaw = prefs.getString("eq_gains", null)
        val gains = gainsRaw?.split(",")?.mapNotNull { it.toFloatOrNull() }
            ?.takeIf { it.isNotEmpty() } ?: preset.gains5BandDb
        val bass = prefs.getInt("eq_bass", preset.defaultBassPercent)
        val reverbName = prefs.getString("eq_reverb", preset.defaultReverb.name)
        val reverb = ReverbMode.entries.firstOrNull { it.name == reverbName } ?: ReverbMode.OFF
        return EqUiState(
            enabled = enabled,
            preset = preset,
            bandGainsDb = gains,
            bassBoostPercent = bass,
            reverbMode = reverb
        )
    }

    private fun persist() {
        val s = _state.value
        prefs.edit()
            .putBoolean("eq_enabled", s.enabled)
            .putString("eq_preset", s.preset.name)
            .putString("eq_gains", s.bandGainsDb.joinToString(","))
            .putInt("eq_bass", s.bassBoostPercent)
            .putString("eq_reverb", s.reverbMode.name)
            .apply()
    }
}
