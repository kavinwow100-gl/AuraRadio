package com.auraradio.android.ui.components

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.AcUnit
import androidx.compose.material.icons.rounded.Air
import androidx.compose.material.icons.rounded.Album
import androidx.compose.material.icons.rounded.ArrowDownward
import androidx.compose.material.icons.rounded.ArrowUpward
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.BatteryChargingFull
import androidx.compose.material.icons.rounded.Bedtime
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.CleaningServices
import androidx.compose.material.icons.rounded.Cloud
import androidx.compose.material.icons.rounded.DarkMode
import androidx.compose.material.icons.rounded.DeleteSweep
import androidx.compose.material.icons.rounded.Eco
import androidx.compose.material.icons.rounded.FilterVintage
import androidx.compose.material.icons.rounded.GraphicEq
import androidx.compose.material.icons.rounded.LocalFireDepartment
import androidx.compose.material.icons.rounded.NightsStay
import androidx.compose.material.icons.rounded.RadioButtonUnchecked
import androidx.compose.material.icons.rounded.RestartAlt
import androidx.compose.material.icons.rounded.Restore
import androidx.compose.material.icons.rounded.StopCircle
import androidx.compose.material.icons.rounded.SwapVert
import androidx.compose.material.icons.rounded.Train
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material.icons.rounded.VerticalAlignTop
import androidx.compose.material.icons.rounded.VolumeOff
import androidx.compose.material.icons.rounded.WaterDrop
import androidx.compose.material.icons.rounded.WbSunny
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.auraradio.android.model.AppTheme
import com.auraradio.android.model.ThemeGroup
import com.auraradio.android.playback.AmbientSoundscape
import com.auraradio.android.playback.AmbientUiState
import com.auraradio.android.playback.EqPreset
import com.auraradio.android.playback.EqUiState
import com.auraradio.android.playback.ReverbMode
import com.auraradio.android.playback.StationScanState
import com.auraradio.android.model.RadioStation
import androidx.compose.runtime.mutableStateOf
import kotlin.math.roundToInt

fun AppTheme.iconVector(): ImageVector = when (this) {
    AppTheme.GHIBLI -> Icons.Rounded.WbSunny
    AppTheme.SPIRITED_AWAY -> Icons.Rounded.Train
    AppTheme.TOTORO_NIGHT -> Icons.Rounded.Eco
    AppTheme.LAPUTA_SKY -> Icons.Rounded.Cloud
    AppTheme.NAGRAND -> Icons.Rounded.AutoAwesome
    AppTheme.DARNASSUS -> Icons.Rounded.DarkMode
    AppTheme.ELWYNN_FOREST -> Icons.Rounded.WbSunny
    AppTheme.ICECROWN -> Icons.Rounded.AcUnit
    AppTheme.HITFM -> Icons.Rounded.GraphicEq
    AppTheme.MIDNIGHT_VINYL -> Icons.Rounded.NightsStay
    AppTheme.KYOTO_SAKURA -> Icons.Rounded.FilterVintage
    AppTheme.MORNING_MIST -> Icons.Rounded.WaterDrop
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ThemePickerSheet(
    currentTheme: AppTheme,
    onSelect: (AppTheme) -> Unit,
    onDismiss: () -> Unit
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = if (currentTheme.isDark) Color(0xFF151923) else Color(0xFFFFFCF5)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .navigationBarsPadding()
                .padding(horizontal = 18.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text(
                text = "界面风格（12 套）",
                fontSize = 20.sp,
                fontWeight = FontWeight.Bold,
                color = if (currentTheme.isDark) Color.White else Color(0xFF1D2B24)
            )
            Text(
                text = "含 4 套宫崎骏动画 + 4 套魔兽世界 + 4 套经典氛围，也可单击首页右上角风格胶囊快速轮换。",
                fontSize = 12.sp,
                color = if (currentTheme.isDark) Color(0xFFA0AEC0) else Color(0xFF5A6B62)
            )

            ThemeGroup.entries.forEach { group ->
                Text(
                    text = group.label,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.Bold,
                    color = currentTheme.accent,
                    modifier = Modifier.padding(top = 4.dp)
                )
                AppTheme.entries.filter { it.group == group }.forEach { theme ->
                    val selected = theme == currentTheme
                    val cardBg = if (currentTheme.isDark) Color(0xFF1E2433) else Color(0xFFF3EFE4)
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(16.dp))
                            .background(cardBg)
                            .border(
                                width = if (selected) 2.dp else 1.dp,
                                color = if (selected) theme.accent else Color.Transparent,
                                shape = RoundedCornerShape(16.dp)
                            )
                            .clickable {
                                onSelect(theme)
                                onDismiss()
                            }
                            .padding(12.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Box(
                            modifier = Modifier
                                .size(52.dp)
                                .clip(RoundedCornerShape(14.dp))
                                .background(Brush.linearGradient(theme.previewColors)),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = theme.iconVector(),
                                contentDescription = null,
                                tint = Color.White,
                                modifier = Modifier.size(24.dp)
                            )
                        }
                        Spacer(modifier = Modifier.width(12.dp))
                        Column(modifier = Modifier.weight(1f)) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(
                                    text = theme.displayName,
                                    fontSize = 15.sp,
                                    fontWeight = FontWeight.Bold,
                                    fontFamily = theme.titleFontFamily,
                                    color = if (currentTheme.isDark) Color.White else Color(0xFF1D2B24),
                                    maxLines = 1,
                                    softWrap = false
                                )
                                Spacer(modifier = Modifier.width(8.dp))
                                Text(
                                    text = theme.shortTag,
                                    fontSize = 10.sp,
                                    fontWeight = FontWeight.SemiBold,
                                    color = theme.accent,
                                    maxLines = 1,
                                    softWrap = false,
                                    modifier = Modifier
                                        .clip(RoundedCornerShape(50))
                                        .background(theme.accent.copy(alpha = 0.16f))
                                        .padding(horizontal = 7.dp, vertical = 2.dp)
                                )
                            }
                            Spacer(modifier = Modifier.height(3.dp))
                            Text(
                                text = theme.subtitle,
                                fontSize = 12.sp,
                                color = if (currentTheme.isDark) Color(0xFFA0AEC0) else Color(0xFF5A6B62),
                                maxLines = 1
                            )
                        }
                        Icon(
                            imageVector = if (selected) Icons.Rounded.CheckCircle else Icons.Rounded.RadioButtonUnchecked,
                            contentDescription = null,
                            tint = if (selected) theme.accent else Color.Gray.copy(alpha = 0.5f),
                            modifier = Modifier.size(22.dp)
                        )
                    }
                }
            }
            Spacer(modifier = Modifier.height(10.dp))
        }
    }
}
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun EqualizerSheet(
    theme: AppTheme,
    eqState: EqUiState,
    ambientState: AmbientUiState,
    onToggleEq: (Boolean) -> Unit,
    onSelectPreset: (EqPreset) -> Unit,
    onBandGainChange: (Int, Float) -> Unit,
    onBassBoostChange: (Int) -> Unit,
    onReverbChange: (ReverbMode) -> Unit,
    onResetEq: () -> Unit,
    onSelectAmbient: (AmbientSoundscape) -> Unit,
    onAmbientVolumeChange: (Float) -> Unit,
    onDismiss: () -> Unit
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val bgColor = if (theme.isDark) Color(0xFF141822) else Color(0xFFFFFCF5)
    val cardColor = if (theme.isDark) Color(0xFF1D2332) else Color(0xFFF3EFE4)
    val textPrimary = if (theme.isDark) Color.White else Color(0xFF1D2B24)
    val textSecondary = if (theme.isDark) Color(0xFFA0AEC0) else Color(0xFF5A6B62)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = bgColor
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .navigationBarsPadding()
                .padding(horizontal = 18.dp, vertical = 6.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Rounded.Tune, contentDescription = null, tint = theme.accent)
                Spacer(modifier = Modifier.width(8.dp))
                Text("音效与氛围", fontSize = 20.sp, fontWeight = FontWeight.Bold, color = textPrimary)
                Spacer(modifier = Modifier.weight(1f))
                Text(
                    text = "电台 & 本地全实时生效",
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Bold,
                    color = theme.accent,
                    modifier = Modifier
                        .clip(RoundedCornerShape(50))
                        .background(theme.accent.copy(alpha = 0.16f))
                        .padding(horizontal = 10.dp, vertical = 4.dp)
                )
            }

            // 1. Ambient Soundscapes
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(18.dp))
                    .background(cardColor)
                    .padding(14.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Text("实景氛围白噪音叠加", fontSize = 15.sp, fontWeight = FontWeight.Bold, color = textPrimary)
                Text("听电台或离线音乐时叠加柔和白噪音，助眠、专注或营造复古黑胶感。", fontSize = 12.sp, color = textSecondary)

                val items = AmbientSoundscape.entries
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    items.chunked(2).forEach { rowItems ->
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            rowItems.forEach { mode ->
                                val active = ambientState.mode == mode
                                Row(
                                    modifier = Modifier
                                        .weight(1f)
                                        .clip(RoundedCornerShape(12.dp))
                                        .background(if (active) theme.accent else bgColor.copy(alpha = 0.65f))
                                        .clickable { onSelectAmbient(mode) }
                                        .padding(horizontal = 10.dp, vertical = 10.dp),
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    Icon(
                                        imageVector = when (mode) {
                                            AmbientSoundscape.OFF -> Icons.Rounded.VolumeOff
                                            AmbientSoundscape.BREEZE -> Icons.Rounded.Air
                                            AmbientSoundscape.RAIN -> Icons.Rounded.WaterDrop
                                            AmbientSoundscape.FIREPLACE -> Icons.Rounded.LocalFireDepartment
                                            AmbientSoundscape.VINYL -> Icons.Rounded.Album
                                        },
                                        contentDescription = null,
                                        tint = if (active) Color.White else theme.accent,
                                        modifier = Modifier.size(18.dp)
                                    )
                                    Spacer(modifier = Modifier.width(8.dp))
                                    Column {
                                        Text(
                                            text = mode.label,
                                            fontSize = 13.sp,
                                            fontWeight = FontWeight.SemiBold,
                                            color = if (active) Color.White else textPrimary
                                        )
                                        Text(
                                            text = mode.hint,
                                            fontSize = 10.sp,
                                            color = if (active) Color.White.copy(alpha = 0.85f) else textSecondary,
                                            maxLines = 1
                                        )
                                    }
                                }
                            }
                            if (rowItems.size == 1) Spacer(modifier = Modifier.weight(1f))
                        }
                    }
                }

                if (ambientState.mode != AmbientSoundscape.OFF) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text("氛围音量", fontSize = 12.sp, color = textSecondary)
                        Spacer(modifier = Modifier.weight(1f))
                        Text("${(ambientState.volume * 100).roundToInt()}%", fontSize = 12.sp, color = textSecondary)
                    }
                    Slider(
                        value = ambientState.volume,
                        onValueChange = onAmbientVolumeChange,
                        valueRange = 0.05f..0.85f,
                        colors = SliderDefaults.colors(thumbColor = theme.accent, activeTrackColor = theme.accent)
                    )
                }
            }

            // 2. Hardware DSP EQ + BassBoost + Reverb (Works for BOTH Online Radio & Local Music on Android!)
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(18.dp))
                    .background(cardColor)
                    .padding(14.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text("硬件级 DSP 均衡器 & 重低音", fontSize = 15.sp, fontWeight = FontWeight.Bold, color = textPrimary)
                        Text("适配 K80 Pro 立体声扬声器与蓝牙耳机，在线直播与本地无损实时生效", fontSize = 11.sp, color = textSecondary)
                    }
                    Switch(
                        checked = eqState.enabled,
                        onCheckedChange = onToggleEq,
                        colors = SwitchDefaults.colors(checkedThumbColor = Color.White, checkedTrackColor = theme.accent)
                    )
                }

                // Preset chips
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    EqPreset.selectablePresets.forEach { preset ->
                        val active = eqState.preset == preset
                        Text(
                            text = preset.label,
                            fontSize = 12.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = if (active) Color.White else textPrimary,
                            modifier = Modifier
                                .clip(RoundedCornerShape(50))
                                .background(if (active) theme.accent else bgColor.copy(alpha = 0.7f))
                                .clickable { onSelectPreset(preset) }
                                .padding(horizontal = 12.dp, vertical = 7.dp)
                        )
                    }
                }

                // Multi-band sliders
                eqState.bandLabels.forEachIndexed { idx, label ->
                    val gain = eqState.bandGainsDb.getOrElse(idx) { 0f }
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(label, fontSize = 12.sp, color = textSecondary, modifier = Modifier.width(44.dp))
                        Slider(
                            value = gain,
                            onValueChange = { onBandGainChange(idx, it) },
                            valueRange = -12f..12f,
                            enabled = eqState.enabled,
                            modifier = Modifier.weight(1f),
                            colors = SliderDefaults.colors(thumbColor = theme.accent, activeTrackColor = theme.accent)
                        )
                        Text(
                            text = "%+.1f".format(gain),
                            fontSize = 11.sp,
                            color = textSecondary,
                            modifier = Modifier.width(40.dp)
                        )
                    }
                }

                HorizontalDivider(color = textSecondary.copy(alpha = 0.18f))

                // BassBoost slider
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("重低音增强", fontSize = 13.sp, fontWeight = FontWeight.Medium, color = textPrimary)
                    Spacer(modifier = Modifier.weight(1f))
                    Text("${eqState.bassBoostPercent}%", fontSize = 12.sp, color = theme.accent, fontWeight = FontWeight.Bold)
                }
                Slider(
                    value = eqState.bassBoostPercent.toFloat(),
                    onValueChange = { onBassBoostChange(it.roundToInt()) },
                    valueRange = 0f..100f,
                    enabled = eqState.enabled,
                    colors = SliderDefaults.colors(thumbColor = theme.accent, activeTrackColor = theme.accent)
                )

                // Reverb presets
                Text("空间混响声场", fontSize = 13.sp, fontWeight = FontWeight.Medium, color = textPrimary)
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    ReverbMode.entries.forEach { mode ->
                        val active = eqState.reverbMode == mode
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(10.dp))
                                .background(if (active) theme.accent else bgColor.copy(alpha = 0.7f))
                                .clickable(enabled = eqState.enabled) { onReverbChange(mode) }
                                .padding(vertical = 8.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = mode.label,
                                fontSize = 11.sp,
                                fontWeight = FontWeight.SemiBold,
                                color = if (active) Color.White else textPrimary
                            )
                        }
                    }
                }

                OutlinedButton(
                    onClick = onResetEq,
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(12.dp)
                ) {
                    Icon(Icons.Rounded.RestartAlt, contentDescription = null, tint = theme.accent, modifier = Modifier.size(18.dp))
                    Spacer(modifier = Modifier.width(6.dp))
                    Text("重置为原声平坦曲线", color = theme.accent, fontSize = 13.sp)
                }
            }

            Spacer(modifier = Modifier.height(10.dp))
        }
    }
}
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SleepTimerSheet(
    theme: AppTheme,
    remainingSeconds: Int,
    formattedRemaining: String,
    onSetMinutes: (Int) -> Unit,
    onDismiss: () -> Unit
) {
    val context = LocalContext.current
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val bgColor = if (theme.isDark) Color(0xFF141822) else Color(0xFFFFFCF5)
    val cardColor = if (theme.isDark) Color(0xFF1D2332) else Color(0xFFF3EFE4)
    val textPrimary = if (theme.isDark) Color.White else Color(0xFF1D2B24)
    val textSecondary = if (theme.isDark) Color(0xFFA0AEC0) else Color(0xFF5A6B62)

    var customMinutes by remember { mutableIntStateOf(25) }
    val presets = listOf(15, 30, 45, 60, 90)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = bgColor
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .navigationBarsPadding()
                .padding(horizontal = 18.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Rounded.Bedtime, contentDescription = null, tint = theme.accent)
                Spacer(modifier = Modifier.width(8.dp))
                Text("定时关机 & 后台保活", fontSize = 20.sp, fontWeight = FontWeight.Bold, color = textPrimary)
            }

            if (remainingSeconds > 0) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(16.dp))
                        .background(theme.accent.copy(alpha = 0.16f))
                        .padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text("定时关机已开启", fontWeight = FontWeight.Bold, color = textPrimary)
                        Text("最后 15 秒自动轻柔淡出音量", fontSize = 12.sp, color = textSecondary)
                    }
                    Text(
                        text = formattedRemaining,
                        fontSize = 22.sp,
                        fontWeight = FontWeight.Bold,
                        color = theme.accent
                    )
                    Spacer(modifier = Modifier.width(10.dp))
                    OutlinedButton(onClick = { onSetMinutes(0); onDismiss() }) {
                        Text("取消", color = theme.accent)
                    }
                }
            }

            // Presets
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(16.dp))
                    .background(cardColor)
                    .padding(14.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Text("快捷定时（到期最后 15 秒渐弱淡出）", fontSize = 13.sp, color = textSecondary)
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    presets.forEach { min ->
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(12.dp))
                                .background(bgColor.copy(alpha = 0.8f))
                                .clickable {
                                    onSetMinutes(min)
                                    onDismiss()
                                }
                                .padding(vertical = 12.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text("${min}分", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = textPrimary)
                        }
                    }
                }

                HorizontalDivider(color = textSecondary.copy(alpha = 0.15f))

                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("自定义：$customMinutes 分钟", fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = textPrimary)
                    Spacer(modifier = Modifier.weight(1f))
                    OutlinedButton(
                        onClick = { if (customMinutes > 5) customMinutes -= 5 },
                        shape = CircleShape
                    ) { Text("-5", color = textPrimary) }
                    Spacer(modifier = Modifier.width(6.dp))
                    OutlinedButton(
                        onClick = { if (customMinutes < 180) customMinutes += 5 },
                        shape = CircleShape
                    ) { Text("+5", color = textPrimary) }
                }

                Button(
                    onClick = {
                        onSetMinutes(customMinutes)
                        onDismiss()
                    },
                    modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.buttonColors(containerColor = theme.accent),
                    shape = RoundedCornerShape(12.dp)
                ) {
                    Text("开启 $customMinutes 分钟定时关机", color = Color.White, fontWeight = FontWeight.Bold)
                }
            }

            // HyperOS / K80 Pro Battery Keep-Alive Helper
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(16.dp))
                    .background(cardColor)
                    .padding(14.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(Icons.Rounded.BatteryChargingFull, contentDescription = null, tint = theme.secondaryAccent)
                    Spacer(modifier = Modifier.width(6.dp))
                    Text("K80 Pro / 澎湃 OS 后台防杀设置", fontSize = 14.sp, fontWeight = FontWeight.Bold, color = textPrimary)
                }
                Text(
                    "如需整夜息屏后台听台，建议点击下方按钮把「风听电台」的省电策略设为「无限制」，并在多任务界面下拉加锁。",
                    fontSize = 12.sp,
                    color = textSecondary
                )
                OutlinedButton(
                    onClick = {
                        try {
                            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                                data = Uri.parse("package:${context.packageName}")
                            }
                            context.startActivity(intent)
                        } catch (_: Exception) {
                            val fallback = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                data = Uri.parse("package:${context.packageName}")
                            }
                            context.startActivity(fallback)
                        }
                    },
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(12.dp)
                ) {
                    Text("一键开启电池「无限制」", color = theme.accent, fontWeight = FontWeight.SemiBold)
                }
            }

            Spacer(modifier = Modifier.height(10.dp))
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CategoryOrderSheet(
    theme: AppTheme,
    categoryOrder: List<String>,
    stationCountProvider: (String) -> Int,
    onMoveUp: (Int) -> Unit,
    onMoveDown: (Int) -> Unit,
    onMoveToTop: (Int) -> Unit,
    onReset: () -> Unit,
    onDismiss: () -> Unit
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val bgColor = if (theme.isDark) Color(0xFF141822) else Color(0xFFFFFCF5)
    val cardColor = if (theme.isDark) Color(0xFF1D2332) else Color(0xFFF3EFE4)
    val textPrimary = if (theme.isDark) Color.White else Color(0xFF1D2B24)
    val textSecondary = if (theme.isDark) Color(0xFFA0AEC0) else Color(0xFF5A6B62)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = bgColor
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .navigationBarsPadding()
                .padding(horizontal = 18.dp, vertical = 6.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Rounded.SwapVert, contentDescription = null, tint = theme.accent)
                Spacer(modifier = Modifier.width(8.dp))
                Text("调整分类顺序", fontSize = 19.sp, fontWeight = FontWeight.Bold, color = textPrimary)
                Spacer(modifier = Modifier.weight(1f))
                TextButton(onClick = onReset) {
                    Text("恢复默认", color = theme.accent, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                }
            }
            Text(
                text = "点击右侧按钮可置顶、上移或下移「全部」「电视」等分类的显示顺序。",
                fontSize = 12.sp,
                color = textSecondary
            )

            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(420.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                categoryOrder.forEachIndexed { index, key ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(14.dp))
                            .background(cardColor)
                            .padding(horizontal = 14.dp, vertical = 6.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "${index + 1}",
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Bold,
                            color = theme.accent,
                            modifier = Modifier.width(24.dp)
                        )
                        Column(modifier = Modifier.weight(1f)) {
                            Text(key, fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = textPrimary)
                            Text("${stationCountProvider(key)} 个电台", fontSize = 11.sp, color = textSecondary)
                        }
                        IconButton(
                            onClick = { onMoveToTop(index) },
                            enabled = index > 0,
                            modifier = Modifier.size(34.dp)
                        ) {
                            Icon(
                                Icons.Rounded.VerticalAlignTop,
                                contentDescription = "置顶",
                                tint = if (index > 0) theme.accent else textSecondary.copy(alpha = 0.3f),
                                modifier = Modifier.size(18.dp)
                            )
                        }
                        IconButton(
                            onClick = { onMoveUp(index) },
                            enabled = index > 0,
                            modifier = Modifier.size(34.dp)
                        ) {
                            Icon(
                                Icons.Rounded.ArrowUpward,
                                contentDescription = "上移",
                                tint = if (index > 0) textPrimary else textSecondary.copy(alpha = 0.3f),
                                modifier = Modifier.size(18.dp)
                            )
                        }
                        IconButton(
                            onClick = { onMoveDown(index) },
                            enabled = index < categoryOrder.lastIndex,
                            modifier = Modifier.size(34.dp)
                        ) {
                            Icon(
                                Icons.Rounded.ArrowDownward,
                                contentDescription = "下移",
                                tint = if (index < categoryOrder.lastIndex) textPrimary else textSecondary.copy(alpha = 0.3f),
                                modifier = Modifier.size(18.dp)
                            )
                        }
                    }
                }
            }

            Button(
                onClick = onDismiss,
                modifier = Modifier.fillMaxWidth(),
                colors = ButtonDefaults.buttonColors(containerColor = theme.accent),
                shape = RoundedCornerShape(12.dp)
            ) {
                Text("完成", color = Color.White, fontWeight = FontWeight.Bold)
            }
            Spacer(modifier = Modifier.height(6.dp))
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun StationScannerSheet(
    theme: AppTheme,
    currentCategoryKey: String,
    currentCategoryStations: List<RadioStation>,
    allStations: List<RadioStation>,
    removedCount: Int,
    scanState: StationScanState,
    onStartScan: (List<RadioStation>) -> Unit,
    onStopScan: () -> Unit,
    onCleanFailed: (Set<String>) -> Unit,
    onRestoreAll: () -> Unit,
    onDismiss: () -> Unit
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val bgColor = if (theme.isDark) Color(0xFF141822) else Color(0xFFFFFCF5)
    val cardColor = if (theme.isDark) Color(0xFF1D2332) else Color(0xFFF3EFE4)
    val textPrimary = if (theme.isDark) Color.White else Color(0xFF1D2B24)
    val textSecondary = if (theme.isDark) Color(0xFFA0AEC0) else Color(0xFF5A6B62)

    var scanAll by remember { mutableStateOf(false) }
    var notice by remember { mutableStateOf<String?>(null) }
    val targetList = if (scanAll) allStations else currentCategoryStations

    ModalBottomSheet(
        onDismissRequest = {
            onStopScan()
            onDismiss()
        },
        sheetState = sheetState,
        containerColor = bgColor
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .navigationBarsPadding()
                .padding(horizontal = 18.dp, vertical = 6.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Rounded.CleaningServices, contentDescription = null, tint = theme.accent)
                Spacer(modifier = Modifier.width(8.dp))
                Text("电台扫描与清理", fontSize = 19.sp, fontWeight = FontWeight.Bold, color = textPrimary)
            }
            Text(
                text = "并发检测电台连通性，不打断当前播放。可按当前分类快速体检，或扫描全部电台并一键清理失效台。",
                fontSize = 12.sp,
                color = textSecondary
            )

            // Scope toggle
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Box(
                    modifier = Modifier
                        .weight(1f)
                        .clip(RoundedCornerShape(12.dp))
                        .background(if (!scanAll) theme.accent else cardColor)
                        .clickable(enabled = !scanState.isScanning) { scanAll = false }
                        .padding(vertical = 10.dp, horizontal = 8.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text(
                        text = "当前「$currentCategoryKey」(${currentCategoryStations.size})",
                        fontSize = 12.sp,
                        fontWeight = FontWeight.Bold,
                        color = if (!scanAll) Color.White else textPrimary,
                        maxLines = 1
                    )
                }
                Box(
                    modifier = Modifier
                        .weight(1f)
                        .clip(RoundedCornerShape(12.dp))
                        .background(if (scanAll) theme.accent else cardColor)
                        .clickable(enabled = !scanState.isScanning) { scanAll = true }
                        .padding(vertical = 10.dp, horizontal = 8.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text(
                        text = "全部电台 (${allStations.size})",
                        fontSize = 12.sp,
                        fontWeight = FontWeight.Bold,
                        color = if (scanAll) Color.White else textPrimary,
                        maxLines = 1
                    )
                }
            }

            if (scanState.isScanning) {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(14.dp))
                        .background(cardColor)
                        .padding(14.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    val progress = if (scanState.totalCount > 0) {
                        scanState.scannedCount.toFloat() / scanState.totalCount.toFloat()
                    } else 0f
                    LinearProgressIndicator(
                        progress = { progress },
                        modifier = Modifier.fillMaxWidth().height(8.dp).clip(RoundedCornerShape(4.dp)),
                        color = theme.accent
                    )
                    Row(modifier = Modifier.fillMaxWidth()) {
                        Text("已扫 ${scanState.scannedCount} / ${scanState.totalCount}", fontSize = 12.sp, color = textPrimary)
                        Spacer(modifier = Modifier.weight(1f))
                        Text("可用 ${scanState.reachableCount}", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = Color(0xFF4ADE80))
                        Spacer(modifier = Modifier.width(8.dp))
                        Text("失效 ${scanState.failedResults.size}", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = Color(0xFFFF5A5F))
                    }
                    Button(
                        onClick = onStopScan,
                        modifier = Modifier.fillMaxWidth(),
                        colors = ButtonDefaults.buttonColors(containerColor = Color(0xFFE53935)),
                        shape = RoundedCornerShape(12.dp)
                    ) {
                        Icon(Icons.Rounded.StopCircle, contentDescription = null, tint = Color.White, modifier = Modifier.size(18.dp))
                        Spacer(modifier = Modifier.width(6.dp))
                        Text("停止扫描", color = Color.White, fontWeight = FontWeight.Bold)
                    }
                }
            } else {
                Button(
                    onClick = {
                        notice = null
                        onStartScan(targetList)
                    },
                    enabled = targetList.isNotEmpty(),
                    modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.buttonColors(containerColor = theme.accent),
                    shape = RoundedCornerShape(12.dp)
                ) {
                    Text("开始扫描 ${targetList.size} 个电台", color = Color.White, fontWeight = FontWeight.Bold)
                }
            }

            if (notice != null) {
                Text(
                    text = notice!!,
                    fontSize = 13.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = Color(0xFF4ADE80),
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(12.dp))
                        .background(Color(0xFF4ADE80).copy(alpha = 0.14f))
                        .padding(12.dp)
                )
            }

            if (scanState.failedResults.isNotEmpty()) {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(16.dp))
                        .background(cardColor)
                        .padding(14.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Text("检测到 ${scanState.failedResults.size} 个失效电台", fontSize = 14.sp, fontWeight = FontWeight.Bold, color = Color(0xFFFF5A5F))
                    if (!scanState.isScanning) {
                        Button(
                            onClick = {
                                val ids = scanState.failedResults.map { it.station.id }.toSet()
                                onCleanFailed(ids)
                                notice = "已一键清理 ${ids.size} 个失效电台"
                            },
                            modifier = Modifier.fillMaxWidth(),
                            colors = ButtonDefaults.buttonColors(containerColor = Color(0xFFE53935)),
                            shape = RoundedCornerShape(12.dp)
                        ) {
                            Icon(Icons.Rounded.DeleteSweep, contentDescription = null, tint = Color.White, modifier = Modifier.size(18.dp))
                            Spacer(modifier = Modifier.width(6.dp))
                            Text("一键清理这 ${scanState.failedResults.size} 个失效电台", color = Color.White, fontWeight = FontWeight.Bold)
                        }
                    }

                    scanState.failedResults.take(40).forEach { fail ->
                        Row(
                            modifier = Modifier.fillMaxWidth().padding(vertical = 3.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text(fail.station.name, fontSize = 13.sp, fontWeight = FontWeight.Medium, color = textPrimary, maxLines = 1)
                                Text(fail.station.category, fontSize = 11.sp, color = textSecondary)
                            }
                            Text(
                                text = fail.reason,
                                fontSize = 10.sp,
                                fontWeight = FontWeight.Bold,
                                color = Color(0xFFFF5A5F),
                                modifier = Modifier
                                    .clip(RoundedCornerShape(50))
                                    .background(Color(0xFFFF5A5F).copy(alpha = 0.14f))
                                    .padding(horizontal = 8.dp, vertical = 3.dp)
                            )
                        }
                    }
                    if (scanState.failedResults.size > 40) {
                        Text("... 另有 ${scanState.failedResults.size - 40} 个失效台将一并清理", fontSize = 11.sp, color = textSecondary)
                    }
                }
            } else if (scanState.completedNormally && scanState.totalCount > 0 && notice == null) {
                Text(
                    text = "本次扫描的 ${scanState.reachableCount} 个电台全部可用！",
                    fontSize = 13.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = Color(0xFF4ADE80),
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(12.dp))
                        .background(Color(0xFF4ADE80).copy(alpha = 0.14f))
                        .padding(12.dp)
                )
            }

            if (removedCount > 0) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(14.dp))
                        .background(cardColor)
                        .padding(horizontal = 14.dp, vertical = 10.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text("已清理 $removedCount 个失效电台", fontSize = 13.sp, fontWeight = FontWeight.SemiBold, color = textPrimary)
                        Text("如因临时断网误判，可随时恢复", fontSize = 11.sp, color = textSecondary)
                    }
                    OutlinedButton(
                        onClick = {
                            onRestoreAll()
                            notice = "已恢复全部已清理的电台"
                        },
                        shape = RoundedCornerShape(10.dp)
                    ) {
                        Icon(Icons.Rounded.Restore, contentDescription = null, tint = theme.accent, modifier = Modifier.size(16.dp))
                        Spacer(modifier = Modifier.width(4.dp))
                        Text("全部恢复", color = theme.accent, fontSize = 12.sp)
                    }
                }
            }

            Spacer(modifier = Modifier.height(8.dp))
        }
    }
}
