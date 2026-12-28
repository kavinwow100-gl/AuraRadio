package com.auraradio.android.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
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
import androidx.compose.material.icons.rounded.Favorite
import androidx.compose.material.icons.rounded.FavoriteBorder
import androidx.compose.material.icons.rounded.KeyboardArrowDown
import androidx.compose.material.icons.rounded.MusicNote
import androidx.compose.material.icons.rounded.Palette
import androidx.compose.material.icons.rounded.Pause
import androidx.compose.material.icons.rounded.PlayArrow
import androidx.compose.material.icons.rounded.Radio
import androidx.compose.material.icons.rounded.Refresh
import androidx.compose.material.icons.rounded.Repeat
import androidx.compose.material.icons.rounded.RepeatOne
import androidx.compose.material.icons.rounded.Shuffle
import androidx.compose.material.icons.rounded.SkipNext
import androidx.compose.material.icons.rounded.SkipPrevious
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.auraradio.android.model.AppTheme
import com.auraradio.android.model.LocalPlayMode
import com.auraradio.android.playback.AmbientSoundscape
import com.auraradio.android.playback.AmbientUiState
import com.auraradio.android.playback.EqPreset
import com.auraradio.android.playback.EqUiState
import com.auraradio.android.viewmodel.PlaybackUiState

@Composable
fun MiniPlayerBar(
    theme: AppTheme,
    playback: PlaybackUiState,
    onTogglePlayPause: () -> Unit,
    onNext: () -> Unit,
    onExpand: () -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .shadow(elevation = 10.dp, shape = RoundedCornerShape(20.dp))
            .clip(RoundedCornerShape(20.dp))
            .background(theme.activeCardBackground)
            .border(1.dp, theme.cardBorder, RoundedCornerShape(20.dp))
            .clickable(onClick = onExpand)
            .padding(horizontal = 12.dp, vertical = 9.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(
            modifier = Modifier
                .size(44.dp)
                .clip(CircleShape)
                .background(Brush.linearGradient(listOf(theme.accent, theme.secondaryAccent))),
            contentAlignment = Alignment.Center
        ) {
            when {
                playback.isBuffering -> {
                    CircularProgressIndicator(
                        color = Color.White,
                        strokeWidth = 2.5.dp,
                        modifier = Modifier.size(20.dp)
                    )
                }
                playback.isPlaying -> {
                    LiveWaveBars(color = Color.White, isAnimating = true)
                }
                else -> {
                    Icon(
                        imageVector = if (playback.isLocal) Icons.Rounded.MusicNote else Icons.Rounded.Radio,
                        contentDescription = null,
                        tint = Color.White,
                        modifier = Modifier.size(20.dp)
                    )
                }
            }
        }

        Spacer(modifier = Modifier.width(12.dp))

        Column(modifier = Modifier.weight(1f)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    text = playback.currentTitle,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.Bold,
                    fontFamily = theme.titleFontFamily,
                    color = theme.primaryText,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f, fill = false)
                )
                if (playback.isSleepTimerActive) {
                    Spacer(modifier = Modifier.width(6.dp))
                    Text(
                        text = playback.formattedSleepRemaining,
                        fontSize = 10.sp,
                        fontWeight = FontWeight.Bold,
                        color = theme.accent,
                        modifier = Modifier
                            .clip(RoundedCornerShape(50))
                            .background(theme.accent.copy(alpha = 0.2f))
                            .padding(horizontal = 6.dp, vertical = 1.dp)
                    )
                }
            }
            Spacer(modifier = Modifier.height(2.dp))
            val subtitleText = when {
                playback.errorMessage != null -> playback.errorMessage
                playback.isBuffering -> "正在缓冲连接..."
                else -> playback.currentSubtitle
            }
            val subtitleColor = when {
                playback.errorMessage != null -> Color(0xFFFF5A5F)
                playback.isBuffering -> theme.accent
                else -> theme.secondaryText
            }
            Text(
                text = subtitleText,
                fontSize = 12.sp,
                color = subtitleColor,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }

        Spacer(modifier = Modifier.width(6.dp))

        Box(
            modifier = Modifier
                .size(38.dp)
                .clip(CircleShape)
                .background(theme.accent.copy(alpha = 0.16f))
                .clickable(onClick = onTogglePlayPause),
            contentAlignment = Alignment.Center
        ) {
            Icon(
                imageVector = if (playback.isPlaying) Icons.Rounded.Pause else Icons.Rounded.PlayArrow,
                contentDescription = "播放或暂停",
                tint = theme.primaryText,
                modifier = Modifier.size(22.dp)
            )
        }

        IconButton(onClick = onNext, modifier = Modifier.size(36.dp)) {
            Icon(
                imageVector = Icons.Rounded.SkipNext,
                contentDescription = "下一台",
                tint = theme.secondaryText,
                modifier = Modifier.size(22.dp)
            )
        }
    }
}

@Composable
fun NowPlayingDialog(
    theme: AppTheme,
    playback: PlaybackUiState,
    eqState: EqUiState,
    ambientState: AmbientUiState,
    isFavorite: Boolean,
    onToggleFavorite: () -> Unit,
    onTogglePlayPause: () -> Unit,
    onPrevious: () -> Unit,
    onNext: () -> Unit,
    onSeek: (Long) -> Unit,
    onCycleLocalMode: () -> Unit,
    onReconnect: () -> Unit,
    onOpenEq: () -> Unit,
    onOpenSleepTimer: () -> Unit,
    onOpenThemePicker: () -> Unit,
    onDismiss: () -> Unit
) {
    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false)
    ) {
        var discAngle by remember { mutableFloatStateOf(0f) }
        LaunchedEffect(playback.isPlaying) {
            if (!playback.isPlaying) return@LaunchedEffect
            var last = withFrameNanos { it }
            while (true) {
                val now = withFrameNanos { it }
                val dt = (now - last) / 1_000_000_000f
                last = now
                discAngle = (discAngle + dt * 20f) % 360f
            }
        }

        var isScrubbing by remember { mutableStateOf(false) }
        var scrubMs by remember { mutableFloatStateOf(0f) }

        Box(modifier = Modifier.fillMaxSize()) {
            ThemeBackdrop(theme = theme, isPlaying = playback.isPlaying)

            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .statusBarsPadding()
                    .navigationBarsPadding()
                    .padding(horizontal = 22.dp, vertical = 14.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                // Top Bar
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(
                        modifier = Modifier
                            .size(40.dp)
                            .clip(CircleShape)
                            .background(theme.cardBackground)
                            .clickable(onClick = onDismiss),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(Icons.Rounded.KeyboardArrowDown, contentDescription = "收起", tint = theme.primaryText)
                    }

                    Spacer(modifier = Modifier.weight(1f))

                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(
                            text = when {
                                playback.isLocal -> "本地无损播放"
                                theme == AppTheme.HITFM -> "ON AIR · LIVE"
                                else -> "在线电台直播"
                            },
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Bold,
                            fontFamily = theme.titleFontFamily,
                            color = theme.accent,
                            letterSpacing = if (theme == AppTheme.HITFM) 1.6.sp else 0.4.sp
                        )
                        Text(text = theme.displayName, fontSize = 11.sp, color = theme.secondaryText)
                    }

                    Spacer(modifier = Modifier.weight(1f))

                    Box(
                        modifier = Modifier
                            .size(40.dp)
                            .clip(CircleShape)
                            .background(theme.cardBackground)
                            .clickable(onClick = onOpenThemePicker),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(Icons.Rounded.Palette, contentDescription = "切换风格", tint = theme.primaryText, modifier = Modifier.size(20.dp))
                    }
                }

                Spacer(modifier = Modifier.weight(1f))

                // Rotating vinyl / studio centerpiece
                Box(contentAlignment = Alignment.Center) {
                    Box(
                        modifier = Modifier
                            .size(246.dp)
                            .rotate(discAngle)
                            .border(
                                width = 3.dp,
                                brush = Brush.sweepGradient(
                                    listOf(theme.accent, theme.secondaryAccent, theme.accent.copy(alpha = 0.2f), theme.accent)
                                ),
                                shape = CircleShape
                            )
                    )
                    Box(
                        modifier = Modifier
                            .size(222.dp)
                            .shadow(18.dp, CircleShape)
                            .clip(CircleShape)
                            .background(theme.activeCardBackground),
                        contentAlignment = Alignment.Center
                    ) {
                        listOf(180.dp, 148.dp, 118.dp).forEach { ringSize ->
                            Box(
                                modifier = Modifier
                                    .size(ringSize)
                                    .border(1.dp, theme.primaryText.copy(alpha = 0.08f), CircleShape)
                            )
                        }
                        Box(
                            modifier = Modifier
                                .size(88.dp)
                                .clip(CircleShape)
                                .background(Brush.linearGradient(listOf(theme.accent, theme.secondaryAccent))),
                            contentAlignment = Alignment.Center
                        ) {
                            if (playback.isPlaying) {
                                LiveWaveBars(color = Color.White, isAnimating = true)
                            } else {
                                Icon(
                                    imageVector = if (playback.isLocal) Icons.Rounded.MusicNote else theme.iconVector(),
                                    contentDescription = null,
                                    tint = Color.White,
                                    modifier = Modifier.size(34.dp)
                                )
                            }
                        }
                    }
                }

                Spacer(modifier = Modifier.weight(1f))

                // Title + Favorite
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = playback.currentTitle,
                            fontSize = 23.sp,
                            fontWeight = FontWeight.Bold,
                            fontFamily = theme.titleFontFamily,
                            color = theme.primaryText,
                            maxLines = 2,
                            overflow = TextOverflow.Ellipsis
                        )
                        Spacer(modifier = Modifier.height(4.dp))
                        Text(
                            text = playback.currentSubtitle,
                            fontSize = 14.sp,
                            color = theme.secondaryText,
                            maxLines = 2,
                            overflow = TextOverflow.Ellipsis
                        )
                    }
                    if (playback.currentStation != null) {
                        Spacer(modifier = Modifier.width(10.dp))
                        Box(
                            modifier = Modifier
                                .size(48.dp)
                                .clip(CircleShape)
                                .background(theme.cardBackground)
                                .clickable(onClick = onToggleFavorite),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = if (isFavorite) Icons.Rounded.Favorite else Icons.Rounded.FavoriteBorder,
                                contentDescription = "收藏",
                                tint = if (isFavorite) theme.accent else theme.secondaryText,
                                modifier = Modifier.size(26.dp)
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(16.dp))

                // Local seek bar OR Radio status bar
                if (playback.isLocal) {
                    val maxDur = playback.durationMs.coerceAtLeast(1L).toFloat()
                    val sliderVal = if (isScrubbing) scrubMs else playback.positionMs.toFloat().coerceIn(0f, maxDur)
                    Slider(
                        value = sliderVal,
                        onValueChange = {
                            isScrubbing = true
                            scrubMs = it
                        },
                        onValueChangeFinished = {
                            isScrubbing = false
                            onSeek(scrubMs.toLong())
                        },
                        valueRange = 0f..maxDur,
                        colors = SliderDefaults.colors(thumbColor = theme.accent, activeTrackColor = theme.accent)
                    )
                    Row(modifier = Modifier.fillMaxWidth()) {
                        Text(formatMillis(sliderVal.toLong()), fontSize = 12.sp, color = theme.secondaryText)
                        Spacer(modifier = Modifier.weight(1f))
                        Text(formatMillis(playback.durationMs), fontSize = 12.sp, color = theme.secondaryText)
                    }
                } else {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(14.dp))
                            .background(theme.cardBackground)
                            .border(1.dp, theme.cardBorder, RoundedCornerShape(14.dp))
                            .padding(horizontal = 14.dp, vertical = 10.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        val dotColor = when {
                            playback.errorMessage != null -> Color(0xFFFF5A5F)
                            playback.isBuffering -> Color(0xFFFFA726)
                            playback.isPlaying -> Color(0xFF4ADE80)
                            else -> theme.secondaryText
                        }
                        Box(modifier = Modifier.size(8.dp).clip(CircleShape).background(dotColor))
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(
                            text = playback.errorMessage ?: when {
                                playback.isBuffering -> "正在连接直播流..."
                                playback.isPlaying -> "实时播放中"
                                else -> "已暂停"
                            },
                            fontSize = 12.sp,
                            color = theme.secondaryText,
                            modifier = Modifier.weight(1f)
                        )
                        if (playback.errorMessage != null) {
                            Row(
                                modifier = Modifier
                                    .clip(RoundedCornerShape(50))
                                    .background(theme.accent)
                                    .clickable(onClick = onReconnect)
                                    .padding(horizontal = 10.dp, vertical = 5.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Icon(Icons.Rounded.Refresh, contentDescription = null, tint = Color.White, modifier = Modifier.size(14.dp))
                                Spacer(modifier = Modifier.width(4.dp))
                                Text("重连", fontSize = 11.sp, fontWeight = FontWeight.Bold, color = Color.White)
                            }
                        } else if (ambientState.mode != AmbientSoundscape.OFF) {
                            Text(ambientState.mode.label, fontSize = 11.sp, fontWeight = FontWeight.Bold, color = theme.secondaryAccent)
                        }
                    }
                }

                Spacer(modifier = Modifier.height(18.dp))

                // Transport buttons
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceEvenly,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    if (playback.isLocal) {
                        IconButton(onClick = onCycleLocalMode) {
                            Icon(
                                imageVector = when (playback.localPlayMode) {
                                    LocalPlayMode.SEQUENCE -> Icons.Rounded.Repeat
                                    LocalPlayMode.SHUFFLE -> Icons.Rounded.Shuffle
                                    LocalPlayMode.REPEAT_ONE -> Icons.Rounded.RepeatOne
                                },
                                contentDescription = playback.localPlayMode.label,
                                tint = theme.secondaryText
                            )
                        }
                    }

                    IconButton(onClick = onPrevious, modifier = Modifier.size(52.dp)) {
                        Icon(Icons.Rounded.SkipPrevious, contentDescription = "上一台", tint = theme.primaryText, modifier = Modifier.size(36.dp))
                    }

                    Box(
                        modifier = Modifier
                            .size(76.dp)
                            .shadow(16.dp, CircleShape)
                            .clip(CircleShape)
                            .background(Brush.linearGradient(listOf(theme.accent, theme.secondaryAccent)))
                            .clickable(onClick = onTogglePlayPause),
                        contentAlignment = Alignment.Center
                    ) {
                        if (playback.isBuffering) {
                            CircularProgressIndicator(color = Color.White, strokeWidth = 3.dp, modifier = Modifier.size(30.dp))
                        } else {
                            Icon(
                                imageVector = if (playback.isPlaying) Icons.Rounded.Pause else Icons.Rounded.PlayArrow,
                                contentDescription = "播放/暂停",
                                tint = Color.White,
                                modifier = Modifier.size(38.dp)
                            )
                        }
                    }

                    IconButton(onClick = onNext, modifier = Modifier.size(52.dp)) {
                        Icon(Icons.Rounded.SkipNext, contentDescription = "下一台", tint = theme.primaryText, modifier = Modifier.size(36.dp))
                    }

                    if (playback.isLocal) {
                        Spacer(modifier = Modifier.size(48.dp))
                    }
                }

                Spacer(modifier = Modifier.height(22.dp))

                // Bottom Utility Pills
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    val fxActive = ambientState.mode != AmbientSoundscape.OFF || eqState.preset != EqPreset.FLAT || eqState.bassBoostPercent > 0
                    UtilityPill(
                        icon = Icons.Rounded.Tune,
                        label = if (ambientState.mode != AmbientSoundscape.OFF) ambientState.mode.label else eqState.preset.label,
                        active = fxActive,
                        theme = theme,
                        onClick = onOpenEq,
                        modifier = Modifier.weight(1f)
                    )
                    UtilityPill(
                        icon = Icons.Rounded.Bedtime,
                        label = if (playback.isSleepTimerActive) playback.formattedSleepRemaining else "定时关机",
                        active = playback.isSleepTimerActive,
                        theme = theme,
                        onClick = onOpenSleepTimer,
                        modifier = Modifier.weight(1f)
                    )
                }

                Spacer(modifier = Modifier.height(8.dp))
            }
        }
    }
}

@Composable
private fun UtilityPill(
    icon: ImageVector,
    label: String,
    active: Boolean,
    theme: AppTheme,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .clip(RoundedCornerShape(50))
            .background(if (active) theme.accent else theme.cardBackground)
            .border(1.dp, if (active) theme.accent else theme.cardBorder, RoundedCornerShape(50))
            .clickable(onClick = onClick)
            .padding(horizontal = 14.dp, vertical = 11.dp),
        horizontalArrangement = Arrangement.Center,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Icon(icon, contentDescription = null, tint = if (active) Color.White else theme.primaryText, modifier = Modifier.size(16.dp))
        Spacer(modifier = Modifier.width(6.dp))
        Text(
            text = label,
            fontSize = 12.sp,
            fontWeight = FontWeight.SemiBold,
            color = if (active) Color.White else theme.primaryText,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis
        )
    }
}

private fun formatMillis(ms: Long): String {
    if (ms <= 0L) return "0:00"
    val totalSec = (ms / 1000L).toInt()
    return "%d:%02d".format(totalSec / 60, totalSec % 60)
}
