package com.auraradio.android.playback

import android.app.PendingIntent
import android.content.Intent
import androidx.annotation.OptIn
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.ForwardingPlayer
import androidx.media3.common.Player
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DefaultDataSource
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory
import androidx.media3.session.MediaSession
import androidx.media3.session.MediaSessionService
import com.auraradio.android.MainActivity
import kotlin.random.Random

class RadioPlaybackService : MediaSessionService() {

    private var mediaSession: MediaSession? = null
    private lateinit var player: ExoPlayer
    private val radioHistory = ArrayDeque<Int>()

    @OptIn(UnstableApi::class)
    override fun onCreate() {
        super.onCreate()

        val httpFactory = DefaultHttpDataSource.Factory()
            .setAllowCrossProtocolRedirects(true)
            .setConnectTimeoutMs(12_000)
            .setReadTimeoutMs(15_000)
            .setUserAgent("AuraRadio-Android/1.0 (Redmi K80 Pro)")

        val dataSourceFactory = DefaultDataSource.Factory(this, httpFactory)
        val mediaSourceFactory = DefaultMediaSourceFactory(dataSourceFactory)

        val audioAttrs = AudioAttributes.Builder()
            .setUsage(C.USAGE_MEDIA)
            .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC)
            .build()

        player = ExoPlayer.Builder(this)
            .setMediaSourceFactory(mediaSourceFactory)
            .setAudioAttributes(audioAttrs, true)
            .setHandleAudioBecomingNoisy(true)
            .setWakeMode(C.WAKE_MODE_NETWORK)
            .build()

        val fx = AudioEngineHolder.fx(this)
        if (player.audioSessionId != C.AUDIO_SESSION_ID_UNSET && player.audioSessionId > 0) {
            fx.attachToAudioSession(player.audioSessionId)
        }

        player.addListener(object : Player.Listener {
            @OptIn(UnstableApi::class)
            override fun onAudioSessionIdChanged(audioSessionId: Int) {
                if (audioSessionId != C.AUDIO_SESSION_ID_UNSET && audioSessionId > 0) {
                    fx.attachToAudioSession(audioSessionId)
                }
            }
        })

        val launchIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val sessionActivityPendingIntent = PendingIntent.getActivity(
            this,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val sessionPlayer = object : ForwardingPlayer(player) {
            private fun isCurrentRadio(): Boolean {
                return currentMediaItem?.mediaMetadata?.extras?.getString("aura_kind") == "radio"
            }

            private fun seekToRandomRadioStation() {
                val count = mediaItemCount
                if (count <= 1) {
                    super.seekToNext()
                    return
                }
                val currentIdx = currentMediaItemIndex
                if (currentIdx in 0 until count) {
                    radioHistory.addLast(currentIdx)
                    if (radioHistory.size > 30) radioHistory.removeFirst()
                }
                var nextIdx = Random.nextInt(count)
                if (nextIdx == currentIdx) {
                    nextIdx = (currentIdx + 1 + Random.nextInt(count - 1)) % count
                }
                super.seekTo(nextIdx, 0L)
                super.prepare()
                super.play()
            }

            private fun seekToPreviousRadioStation() {
                val count = mediaItemCount
                while (radioHistory.isNotEmpty()) {
                    val prevIdx = radioHistory.removeLast()
                    if (prevIdx in 0 until count && prevIdx != currentMediaItemIndex) {
                        super.seekTo(prevIdx, 0L)
                        super.prepare()
                        super.play()
                        return
                    }
                }
                super.seekToPrevious()
            }

            override fun seekToNext() {
                if (isCurrentRadio()) seekToRandomRadioStation() else super.seekToNext()
            }

            override fun seekToNextMediaItem() {
                if (isCurrentRadio()) seekToRandomRadioStation() else super.seekToNextMediaItem()
            }

            override fun seekToPrevious() {
                if (isCurrentRadio()) seekToPreviousRadioStation() else super.seekToPrevious()
            }

            override fun seekToPreviousMediaItem() {
                if (isCurrentRadio()) seekToPreviousRadioStation() else super.seekToPreviousMediaItem()
            }
        }

        mediaSession = MediaSession.Builder(this, sessionPlayer)
            .setSessionActivity(sessionActivityPendingIntent)
            .build()
    }

    override fun onGetSession(controllerInfo: MediaSession.ControllerInfo): MediaSession? = mediaSession

    override fun onTaskRemoved(rootIntent: Intent?) {
        val currentPlayer = mediaSession?.player
        if (currentPlayer == null || !currentPlayer.playWhenReady || currentPlayer.mediaItemCount == 0) {
            stopSelf()
        }
    }

    override fun onDestroy() {
        AudioEngineHolder.ambient(this).stopEngine()
        AudioEngineHolder.fx(this).release()
        mediaSession?.run {
            player.release()
            release()
            mediaSession = null
        }
        super.onDestroy()
    }
}
