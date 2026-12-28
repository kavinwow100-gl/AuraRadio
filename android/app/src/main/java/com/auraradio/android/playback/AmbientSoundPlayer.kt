package com.auraradio.android.playback

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlin.math.sin

enum class AmbientSoundscape(val label: String, val hint: String) {
    OFF("关闭", "纯净收听"),
    BREEZE("轻风草地", "适合宫崎骏/纳格兰"),
    RAIN("细雨窗台", "适合雨夜听台"),
    FIREPLACE("暖炉微火", "适合深夜暖声"),
    VINYL("复古黑胶", "适合怀旧与 HitFM")
}

data class AmbientUiState(
    val mode: AmbientSoundscape = AmbientSoundscape.OFF,
    val volume: Float = 0.28f
)

class AmbientSoundPlayer(context: Context) {

    private val prefs = context.getSharedPreferences("auraradio_ambient_v1", Context.MODE_PRIVATE)
    private val _state = MutableStateFlow(loadInitialState())
    val state: StateFlow<AmbientUiState> = _state.asStateFlow()

    @Volatile private var activeMode: AmbientSoundscape = _state.value.mode
    @Volatile private var volume: Float = _state.value.volume
    @Volatile private var masterFade: Float = 1.0f
    @Volatile private var running: Boolean = false

    private var renderThread: Thread? = null

    fun setMode(mode: AmbientSoundscape) {
        activeMode = mode
        _state.value = _state.value.copy(mode = mode)
        prefs.edit().putString("ambient_mode", mode.name).apply()
        if (mode == AmbientSoundscape.OFF) {
            stopEngine()
        } else {
            startEngineIfNeeded()
        }
    }

    fun setVolume(vol: Float) {
        val clamped = vol.coerceIn(0.05f, 0.85f)
        volume = clamped
        _state.value = _state.value.copy(volume = clamped)
        prefs.edit().putFloat("ambient_volume", clamped).apply()
    }

    fun setMasterFade(fade: Float) {
        masterFade = fade.coerceIn(0f, 1f)
    }

    fun resumeIfConfigured() {
        if (activeMode != AmbientSoundscape.OFF) {
            startEngineIfNeeded()
        }
    }

    @Synchronized
    fun stopEngine() {
        running = false
        renderThread?.interrupt()
        renderThread = null
    }

    @Synchronized
    private fun startEngineIfNeeded() {
        if (running && renderThread?.isAlive == true) return
        running = true
        val thread = Thread({
            runAudioLoop()
        }, "AuraRadio-AmbientSynth").apply {
            isDaemon = true
            priority = Thread.NORM_PRIORITY
        }
        renderThread = thread
        thread.start()
    }

    private fun runAudioLoop() {
        val sampleRate = 44100
        val minBuf = AudioTrack.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_OUT_STEREO,
            AudioFormat.ENCODING_PCM_16BIT
        ).coerceAtLeast(4096)

        val track = try {
            AudioTrack.Builder()
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build()
                )
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setSampleRate(sampleRate)
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_STEREO)
                        .build()
                )
                .setBufferSizeInBytes(minBuf * 2)
                .setTransferMode(AudioTrack.MODE_STREAM)
                .build()
        } catch (_: Exception) {
            running = false
            return
        }

        val frameCount = 1024
        val pcm = ShortArray(frameCount * 2)

        // Lightweight procedural synthesis state (zero per-sample allocation)
        var rng = 0x1357_9BDF
        var b0 = 0f; var b1 = 0f; var b2 = 0f; var b3 = 0f; var b4 = 0f; var b5 = 0f; var b6 = 0f
        var lp1 = 0f; var lp2 = 0f; var lpR = 0f
        var lfoPhase = 0f
        var crackleEnv = 0f

        try {
            track.play()
            while (running && activeMode != AmbientSoundscape.OFF) {
                val mode = activeMode
                val gain = volume * masterFade
                for (i in 0 until frameCount) {
                    var x = rng
                    x = x xor (x shl 13)
                    x = x xor (x ushr 17)
                    x = x xor (x shl 5)
                    rng = x
                    val white = x.toFloat() / Int.MAX_VALUE.toFloat()

                    b0 = 0.99886f * b0 + white * 0.0555179f
                    b1 = 0.99332f * b1 + white * 0.0750759f
                    b2 = 0.96900f * b2 + white * 0.1538520f
                    b3 = 0.86650f * b3 + white * 0.3104856f
                    b4 = 0.55000f * b4 + white * 0.5329522f
                    b5 = -0.7616f * b5 - white * 0.0168980f
                    val pink = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362f) * 0.11f
                    b6 = white * 0.115926f

                    lfoPhase += 1f / sampleRate
                    if (lfoPhase > 1000f) lfoPhase -= 1000f

                    val outL: Float
                    val outR: Float
                    when (mode) {
                        AmbientSoundscape.BREEZE -> {
                            val swell = 0.55f + 0.45f * sin(lfoPhase * 0.42f) * sin(lfoPhase * 0.17f + 0.8f)
                            val cutoff = 0.035f + 0.045f * swell
                            lp1 += cutoff * (pink - lp1)
                            lp2 += (cutoff * 0.8f) * (lp1 - lp2)
                            lpR += (cutoff * (0.95f + 0.02f * sin(lfoPhase * 0.31f))) * (pink - lpR)
                            outL = lp2 * 1.45f * swell * gain
                            outR = lpR * 1.35f * swell * gain
                        }
                        AmbientSoundscape.RAIN -> {
                            lp1 += 0.22f * (pink - lp1)
                            val hiss = (white - lp1) * 0.10f
                            if ((rng and 0x3FFF) == 1) crackleEnv = 0.45f
                            crackleEnv *= 0.992f
                            val drop = crackleEnv * white * 0.28f
                            outL = (lp1 * 0.65f + hiss + drop) * gain
                            outR = (lp1 * 0.62f - hiss * 0.8f + drop * 0.7f) * gain
                        }
                        AmbientSoundscape.FIREPLACE -> {
                            lp1 += 0.018f * (pink - lp1)
                            lp2 += 0.012f * (lp1 - lp2)
                            if ((rng and 0x7FFF) == 7) crackleEnv = 0.85f
                            crackleEnv *= 0.982f
                            val pop = crackleEnv * (white * 0.6f)
                            outL = (lp2 * 2.1f + pop * 0.35f) * gain
                            outR = (lp2 * 2.0f + pop * 0.22f) * gain
                        }
                        AmbientSoundscape.VINYL -> {
                            lp1 += 0.14f * (pink - lp1)
                            if ((rng and 0xFFFF) == 3) crackleEnv = 0.55f
                            crackleEnv *= 0.94f
                            val tick = crackleEnv * white * 0.22f
                            outL = (lp1 * 0.22f + tick) * gain
                            outR = outL * 0.96f
                        }
                        AmbientSoundscape.OFF -> {
                            outL = 0f
                            outR = 0f
                        }
                    }

                    pcm[i * 2] = (outL.coerceIn(-0.95f, 0.95f) * Short.MAX_VALUE).toInt().toShort()
                    pcm[i * 2 + 1] = (outR.coerceIn(-0.95f, 0.95f) * Short.MAX_VALUE).toInt().toShort()
                }
                track.write(pcm, 0, pcm.size)
            }
        } catch (_: Exception) {
        } finally {
            try {
                track.stop()
                track.release()
            } catch (_: Exception) {
            }
            running = false
        }
    }

    private fun loadInitialState(): AmbientUiState {
        val modeName = prefs.getString("ambient_mode", AmbientSoundscape.OFF.name)
        val mode = AmbientSoundscape.entries.firstOrNull { it.name == modeName } ?: AmbientSoundscape.OFF
        val vol = prefs.getFloat("ambient_volume", 0.28f).coerceIn(0.05f, 0.85f)
        return AmbientUiState(mode = mode, volume = vol)
    }
}

object AudioEngineHolder {
    @Volatile private var fxController: AudioFxController? = null
    @Volatile private var ambientPlayer: AmbientSoundPlayer? = null

    fun fx(context: Context): AudioFxController {
        return fxController ?: synchronized(this) {
            fxController ?: AudioFxController(context.applicationContext).also { fxController = it }
        }
    }

    fun ambient(context: Context): AmbientSoundPlayer {
        return ambientPlayer ?: synchronized(this) {
            ambientPlayer ?: AmbientSoundPlayer(context.applicationContext).also { ambientPlayer = it }
        }
    }
}
