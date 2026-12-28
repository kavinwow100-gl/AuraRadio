package com.auraradio.android.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.dp
import com.auraradio.android.model.AppTheme
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.sin

@Composable
fun ThemeBackdrop(
    theme: AppTheme,
    isPlaying: Boolean,
    modifier: Modifier = Modifier
) {
    var elapsedSec by remember { mutableFloatStateOf(0f) }

    LaunchedEffect(Unit) {
        val start = withFrameNanos { it }
        while (true) {
            val now = withFrameNanos { it }
            elapsedSec = (now - start) / 1_000_000_000f
        }
    }

    Canvas(modifier = modifier.fillMaxSize()) {
        when (theme) {
            AppTheme.GHIBLI -> drawGhibliScene(elapsedSec)
            AppTheme.NAGRAND -> drawNagrandScene(elapsedSec)
            AppTheme.HITFM -> drawHitFmScene(elapsedSec, isPlaying)
            AppTheme.MIDNIGHT_VINYL -> drawMidnightVinylScene(elapsedSec)
        }
    }
}

private fun DrawScope.drawGhibliScene(t: Float) {
    val w = size.width
    val h = size.height

    drawRect(
        brush = Brush.verticalGradient(
            colors = listOf(
                Color(0xFF459EE6),
                Color(0xFF8FCFF2),
                Color(0xFFF5EDD1)
            )
        )
    )

    val sunCenter = Offset(w * 0.84f, h * 0.14f)
    drawCircle(
        brush = Brush.radialGradient(
            colors = listOf(Color(0xA3FFFADB), Color.Transparent),
            center = sunCenter,
            radius = w * 0.42f
        ),
        radius = w * 0.42f,
        center = sunCenter
    )

    drawGhibliCloud(wrapX(w * 0.15f, 18f, t, w + 420f) - 210f, h * 0.16f, w * 0.0027f, 0.88f)
    drawGhibliCloud(wrapX(w * 0.72f, 12f, t, w + 460f) - 230f, h * 0.25f, w * 0.0021f, 0.78f)
    drawGhibliCloud(wrapX(w * 0.44f, 8.5f, t, w + 480f) - 240f, h * 0.36f, w * 0.0017f, 0.58f)

    val backHill = Path().apply {
        moveTo(0f, h)
        lineTo(0f, h * 0.79f)
        quadraticTo(w * 0.42f, h * 0.71f, w, h * 0.82f)
        lineTo(w, h)
        close()
    }
    drawPath(
        path = backHill,
        brush = Brush.verticalGradient(
            colors = listOf(Color(0xBF73C787), Color(0xD94CA370)),
            startY = h * 0.72f,
            endY = h
        )
    )

    val frontHill = Path().apply {
        moveTo(0f, h)
        lineTo(0f, h * 0.88f)
        quadraticTo(w * 0.64f, h * 0.78f, w, h * 0.84f)
        lineTo(w, h)
        close()
    }
    drawPath(
        path = frontHill,
        brush = Brush.verticalGradient(
            colors = listOf(Color(0xD15EB86B), Color(0xEB38875C)),
            startY = h * 0.80f,
            endY = h
        )
    )

    for (i in 0 until 14) {
        val seed = i * 1.73f
        val base = w * ((seed * 0.29f) % 1f)
        val px = wrapX(base, 28f + (i % 4) * 10f, t, w + 60f) - 30f
        val py = h * (0.22f + ((seed * 0.41f) % 0.65f)) + sin(t * 0.9f + seed) * 28f
        val r = (4.5f + (i % 3) * 2.2f)
        drawCircle(color = Color.White.copy(alpha = 0.68f), radius = r, center = Offset(px, py))
    }
}

private fun DrawScope.drawGhibliCloud(x: Float, y: Float, scale: Float, alpha: Float) {
    val puffs = listOf(
        Triple(-52f, 12f, 34f),
        Triple(-22f, -6f, 46f),
        Triple(20f, -10f, 52f),
        Triple(56f, 8f, 36f),
        Triple(0f, 14f, 42f)
    )
    for ((ox, oy, rad) in puffs) {
        val r = rad * scale
        drawOval(
            brush = Brush.verticalGradient(
                colors = listOf(
                    Color.White.copy(alpha = alpha),
                    Color(0xFFF2EDE0).copy(alpha = alpha * 0.85f)
                ),
                startY = y + oy * scale - r,
                endY = y + oy * scale + r * 0.6f
            ),
            topLeft = Offset(x + ox * scale - r, y + oy * scale - r),
            size = Size(r * 2f, r * 1.6f)
        )
    }
}

private fun DrawScope.drawNagrandScene(t: Float) {
    val w = size.width
    val h = size.height

    drawRect(
        brush = Brush.linearGradient(
            colors = listOf(
                Color(0xFF0D1C38),
                Color(0xFF17475C),
                Color(0xFF246E73),
                Color(0xFF8F7552)
            ),
            start = Offset.Zero,
            end = Offset(w, h)
        )
    )

    val bigMoon = Offset(w * 0.78f, h * 0.15f)
    drawCircle(
        brush = Brush.radialGradient(
            colors = listOf(Color(0x599EF2E0), Color.Transparent),
            center = bigMoon,
            radius = w * 0.24f
        ),
        radius = w * 0.24f,
        center = bigMoon
    )
    drawCircle(
        brush = Brush.linearGradient(
            colors = listOf(Color(0x8CE0FAF2), Color(0x3859B8C2)),
            start = bigMoon - Offset(w * 0.08f, w * 0.08f),
            end = bigMoon + Offset(w * 0.08f, w * 0.08f)
        ),
        radius = w * 0.092f,
        center = bigMoon
    )

    val smallMoon = Offset(w * 0.63f, h * 0.11f)
    drawCircle(color = Color(0x73F5D69E), radius = w * 0.04f, center = smallMoon)

    val bob1 = sin(t * 0.65f) * 14f
    val bob2 = sin(t * 0.52f + 1.9f) * 12f
    val bob3 = sin(t * 0.78f + 3.4f) * 9f

    drawNagrandIsland(Offset(w * 0.22f, h * 0.28f + bob1), w * 0.30f, true, t)
    drawNagrandIsland(Offset(w * 0.82f, h * 0.37f + bob2), w * 0.23f, true, t + 1.2f)
    drawNagrandIsland(Offset(w * 0.52f, h * 0.21f + bob3), w * 0.16f, false, t)

    val prairie = Path().apply {
        moveTo(0f, h)
        lineTo(0f, h * 0.86f)
        cubicTo(w * 0.34f, h * 0.77f, w * 0.68f, h * 0.90f, w, h * 0.83f)
        lineTo(w, h)
        close()
    }
    drawPath(
        path = prairie,
        brush = Brush.verticalGradient(
            colors = listOf(Color(0xBF1F7066), Color(0xF20D3038)),
            startY = h * 0.78f,
            endY = h
        )
    )

    for (i in 0 until 20) {
        val seed = i * 2.17f
        val px = w * ((seed * 0.37f) % 1f) + sin(t * 0.7f + seed) * 28f
        val rawY = 1f - ((t * (0.025f + (i % 4) * 0.008f) + seed * 0.19f) % 1f)
        val py = h * rawY
        val twinkle = 0.35f + 0.55f * abs(sin(t * 1.4f + seed))
        val color = if (i % 3 == 0) Color(0xFFFAF070).copy(alpha = twinkle)
        else Color(0xFF6BF5D1).copy(alpha = twinkle)
        drawCircle(color = color, radius = 3.5f + (i % 3) * 1.8f, center = Offset(px, py))
    }
}

private fun DrawScope.drawNagrandIsland(center: Offset, width: Float, hasWaterfall: Boolean, t: Float) {
    val half = width * 0.5f
    val rockDepth = width * 0.52f

    if (hasWaterfall) {
        val fallX = center.x + half * 0.18f
        val fallW = maxOf(8f, width * 0.075f)
        val fallH = width * 1.35f
        val shimmer = 0.42f + 0.18f * sin(t * 3.2f)
        drawRoundRect(
            brush = Brush.verticalGradient(
                colors = listOf(
                    Color(0xFFB8FAF5).copy(alpha = shimmer),
                    Color(0xFF70E0E6).copy(alpha = shimmer * 0.45f),
                    Color.Transparent
                ),
                startY = center.y + 4f,
                endY = center.y + 4f + fallH
            ),
            topLeft = Offset(fallX - fallW / 2f, center.y + 4f),
            size = Size(fallW, fallH),
            cornerRadius = CornerRadius(fallW / 2f, fallW / 2f)
        )
    }

    val rock = Path().apply {
        moveTo(center.x - half * 0.92f, center.y + 8f)
        lineTo(center.x - half * 0.35f, center.y + rockDepth * 0.72f)
        lineTo(center.x + half * 0.05f, center.y + rockDepth)
        lineTo(center.x + half * 0.48f, center.y + rockDepth * 0.62f)
        lineTo(center.x + half * 0.92f, center.y + 8f)
        close()
    }
    drawPath(
        path = rock,
        brush = Brush.verticalGradient(
            colors = listOf(Color(0xDB384D57), Color(0xEB142433)),
            startY = center.y,
            endY = center.y + rockDepth
        )
    )

    drawOval(
        brush = Brush.linearGradient(
            colors = listOf(Color(0xEB57D19E), Color(0xE6298F75)),
            start = Offset(center.x - half, center.y - 20f),
            end = Offset(center.x + half, center.y + 24f)
        ),
        topLeft = Offset(center.x - half, center.y - width * 0.09f),
        size = Size(width, width * 0.19f)
    )
}

private fun DrawScope.drawHitFmScene(t: Float, isPlaying: Boolean) {
    val w = size.width
    val h = size.height
    val pulse = if (isPlaying) 1f + 0.16f * sin(t * 4.8f) else 0.72f

    // OLED-optimized deep obsidian studio gradient
    drawRect(
        brush = Brush.verticalGradient(
            colors = listOf(Color(0xFF05060B), Color(0xFF100E1C), Color(0xFF06070D))
        )
    )

    val p1 = Offset(w * 0.18f, h * 0.22f)
    drawCircle(
        brush = Brush.radialGradient(
            colors = listOf(Color(0xFFFF1A57).copy(alpha = 0.30f * pulse), Color.Transparent),
            center = p1,
            radius = w * 0.52f
        ),
        radius = w * 0.52f,
        center = p1
    )

    val p2 = Offset(w * 0.86f, h * 0.74f)
    drawCircle(
        brush = Brush.radialGradient(
            colors = listOf(Color(0xFF00E6FF).copy(alpha = 0.24f * pulse), Color.Transparent),
            center = p2,
            radius = w * 0.54f
        ),
        radius = w * 0.54f,
        center = p2
    )

    val dialY = h * 0.18f
    for (i in 0 until 42) {
        val x = (w / 42f) * i + 6f
        val major = i % 5 == 0
        val tickH = if (major) 34f else 16f
        drawRect(
            color = Color.White.copy(alpha = if (major) 0.14f else 0.06f),
            topLeft = Offset(x, dialY - tickH / 2f),
            size = Size(2.5f, tickH)
        )
    }

    for (waveIdx in 0 until 3) {
        val freq = 1.6f + waveIdx * 0.55f
        val amp = (if (isPlaying) 58f else 26f) - waveIdx * 12f
        val speed = (if (isPlaying) 2.4f else 0.8f) + waveIdx * 0.5f
        val baseY = h * (0.48f + waveIdx * 0.03f)
        val path = Path()
        val step = 14f
        var x = 0f
        while (x <= w) {
            val norm = x / w
            val env = sin(norm * PI.toFloat())
            val y = baseY + sin(norm * PI.toFloat() * 2f * freq + t * speed) * env * amp
            if (x == 0f) path.moveTo(x, y) else path.lineTo(x, y)
            x += step
        }
        val color = when (waveIdx) {
            0 -> Color(0xFFFF245C).copy(alpha = 0.34f)
            1 -> Color(0xFF00EBFF).copy(alpha = 0.28f)
            else -> Color.White.copy(alpha = 0.12f)
        }
        drawPath(path = path, color = color, style = Stroke(width = if (waveIdx == 0) 4.5f else 2.8f))
    }
}

private fun DrawScope.drawMidnightVinylScene(t: Float) {
    val w = size.width
    val h = size.height

    drawRect(
        brush = Brush.verticalGradient(
            colors = listOf(Color(0xFF0B090D), Color(0xFF1C1317), Color(0xFF0D090B))
        )
    )

    val center = Offset(w * 0.5f, h * 0.28f)
    val breathe = 0.24f + 0.05f * sin(t * 0.9f)
    drawCircle(
        brush = Brush.radialGradient(
            colors = listOf(Color(0xFFF59E4D).copy(alpha = breathe), Color.Transparent),
            center = center,
            radius = w * 0.6f
        ),
        radius = w * 0.6f,
        center = center
    )

    for (i in 0 until 24) {
        val seed = i * 3.13f
        val px = w * ((seed * 0.43f) % 1f)
        val py = h * ((seed * 0.29f) % 0.85f)
        val alpha = 0.15f + 0.45f * abs(sin(t * 0.8f + seed))
        val r = 2.4f + (i % 2) * 1.6f
        drawCircle(color = Color(0xFFFFE0B3).copy(alpha = alpha), radius = r, center = Offset(px, py))
    }
}

private fun wrapX(base: Float, speed: Float, t: Float, span: Float): Float {
    if (span <= 0f) return base
    val raw = (base + t * speed) % span
    return if (raw < 0f) raw + span else raw
}

@Composable
fun LiveWaveBars(
    color: Color,
    isAnimating: Boolean,
    modifier: Modifier = Modifier
) {
    var sec by remember { mutableFloatStateOf(0f) }

    LaunchedEffect(isAnimating) {
        if (!isAnimating) return@LaunchedEffect
        val start = withFrameNanos { it }
        while (true) {
            val now = withFrameNanos { it }
            sec = (now - start) / 1_000_000_000f
        }
    }

    Row(
        modifier = modifier.height(18.dp),
        horizontalArrangement = Arrangement.spacedBy(3.dp),
        verticalAlignment = Alignment.Bottom
    ) {
        for (idx in 0 until 4) {
            val heightDp = if (isAnimating) {
                (5f + 12f * abs(sin(sec * (3.8f + idx * 0.7f) + idx * 1.1f))).dp
            } else {
                4.dp
            }
            Box(
                modifier = Modifier
                    .width(3.dp)
                    .height(heightDp)
                    .clip(RoundedCornerShape(2.dp))
                    .background(color)
            )
        }
    }
}
