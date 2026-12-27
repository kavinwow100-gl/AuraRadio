import SwiftUI

struct ThemeBackdropView: View {
    let theme: AppTheme
    var isPlaying: Bool = false

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                switch theme {
                case .ghibli:
                    ghibliScene(time: t)
                case .nagrand:
                    nagrandScene(time: t)
                case .hitfm:
                    hitfmScene(time: t)
                case .midnightVinyl:
                    midnightVinylScene(time: t)
                }
            }
            .ignoresSafeArea()
        }
    }

    // MARK: - 1. 宫崎骏 · 风之谷晴空
    private func ghibliScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.27, green: 0.62, blue: 0.90),
                    Color(red: 0.56, green: 0.81, blue: 0.95),
                    Color(red: 0.96, green: 0.93, blue: 0.82)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Canvas { ctx, size in
                let w = size.width
                let h = size.height

                // Warm sunlight glow at upper right
                let sunCenter = CGPoint(x: w * 0.84, y: h * 0.14)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: sunCenter.x - 140, y: sunCenter.y - 140, width: 280, height: 280)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 1.0, green: 0.98, blue: 0.86).opacity(0.62), .clear]),
                        center: sunCenter,
                        startRadius: 10,
                        endRadius: 140
                    )
                )

                // Drifting hand-painted cumulus clouds
                drawGhibliCloud(ctx: &ctx, x: wrapX(base: w * 0.15, speed: 6, time: t, span: w + 260) - 130, y: h * 0.16, scale: 1.05, alpha: 0.88)
                drawGhibliCloud(ctx: &ctx, x: wrapX(base: w * 0.72, speed: 4.2, time: t, span: w + 280) - 140, y: h * 0.25, scale: 0.82, alpha: 0.78)
                drawGhibliCloud(ctx: &ctx, x: wrapX(base: w * 0.44, speed: 3.1, time: t, span: w + 300) - 150, y: h * 0.36, scale: 0.66, alpha: 0.58)

                // Distant sunlit teal-green hill
                var backHill = Path()
                backHill.move(to: CGPoint(x: 0, y: h))
                backHill.addLine(to: CGPoint(x: 0, y: h * 0.79))
                backHill.addQuadCurve(
                    to: CGPoint(x: w, y: h * 0.82),
                    control: CGPoint(x: w * 0.42, y: h * 0.71)
                )
                backHill.addLine(to: CGPoint(x: w, y: h))
                backHill.closeSubpath()
                ctx.fill(backHill, with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 0.45, green: 0.78, blue: 0.53).opacity(0.75),
                        Color(red: 0.30, green: 0.64, blue: 0.44).opacity(0.85)
                    ]),
                    startPoint: CGPoint(x: 0, y: h * 0.72),
                    endPoint: CGPoint(x: 0, y: h)
                ))

                // Foreground meadow slope
                var frontHill = Path()
                frontHill.move(to: CGPoint(x: 0, y: h))
                frontHill.addLine(to: CGPoint(x: 0, y: h * 0.88))
                frontHill.addQuadCurve(
                    to: CGPoint(x: w, y: h * 0.84),
                    control: CGPoint(x: w * 0.64, y: h * 0.78)
                )
                frontHill.addLine(to: CGPoint(x: w, y: h))
                frontHill.closeSubpath()
                ctx.fill(frontHill, with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 0.37, green: 0.72, blue: 0.42).opacity(0.82),
                        Color(red: 0.22, green: 0.53, blue: 0.36).opacity(0.92)
                    ]),
                    startPoint: CGPoint(x: 0, y: h * 0.80),
                    endPoint: CGPoint(x: 0, y: h)
                ))

                // Floating dandelion spores in summer breeze
                for i in 0..<14 {
                    let seed = Double(i) * 1.73
                    let px = wrapX(base: w * CGFloat((seed * 0.29).truncatingRemainder(dividingBy: 1.0)), speed: 12 + Double(i % 4) * 4, time: t, span: w + 40) - 20
                    let py = h * (0.22 + CGFloat((seed * 0.41).truncatingRemainder(dividingBy: 0.65))) + CGFloat(sin(t * 0.9 + seed) * 12)
                    let r = CGFloat(2.0 + Double(i % 3))
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2, height: r * 2)),
                        with: .color(Color.white.opacity(0.68))
                    )
                }
            }
        }
    }

    private func drawGhibliCloud(ctx: inout GraphicsContext, x: CGFloat, y: CGFloat, scale: CGFloat, alpha: Double) {
        let puffs: [(CGFloat, CGFloat, CGFloat)] = [
            (-52, 12, 34), (-22, -6, 46), (20, -10, 52), (56, 8, 36), (0, 14, 42)
        ]
        for puff in puffs {
            let r = puff.2 * scale
            let rect = CGRect(x: x + puff.0 * scale - r, y: y + puff.1 * scale - r, width: r * 2, height: r * 1.6)
            ctx.fill(
                Path(ellipseIn: rect),
                with: .linearGradient(
                    Gradient(colors: [
                        Color.white.opacity(alpha),
                        Color(red: 0.95, green: 0.93, blue: 0.88).opacity(alpha * 0.85)
                    ]),
                    startPoint: CGPoint(x: rect.midX, y: rect.minY),
                    endPoint: CGPoint(x: rect.midX, y: rect.maxY)
                )
            )
        }
    }

    // MARK: - 2. 魔兽世界 · 纳格兰浮空岛
    private func nagrandScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.11, blue: 0.22),
                    Color(red: 0.09, green: 0.28, blue: 0.36),
                    Color(red: 0.14, green: 0.43, blue: 0.45),
                    Color(red: 0.56, green: 0.46, blue: 0.32)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Canvas { ctx, size in
                let w = size.width
                let h = size.height

                // Twin Outland celestial moons
                let bigMoon = CGPoint(x: w * 0.78, y: h * 0.15)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: bigMoon.x - 86, y: bigMoon.y - 86, width: 172, height: 172)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.62, green: 0.95, blue: 0.88).opacity(0.35), .clear]),
                        center: bigMoon,
                        startRadius: 20,
                        endRadius: 86
                    )
                )
                ctx.fill(
                    Path(ellipseIn: CGRect(x: bigMoon.x - 36, y: bigMoon.y - 36, width: 72, height: 72)),
                    with: .linearGradient(
                        Gradient(colors: [
                            Color(red: 0.88, green: 0.98, blue: 0.95).opacity(0.55),
                            Color(red: 0.35, green: 0.72, blue: 0.76).opacity(0.22)
                        ]),
                        startPoint: CGPoint(x: bigMoon.x - 30, y: bigMoon.y - 30),
                        endPoint: CGPoint(x: bigMoon.x + 30, y: bigMoon.y + 30)
                    )
                )

                let smallMoon = CGPoint(x: w * 0.63, y: h * 0.11)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: smallMoon.x - 16, y: smallMoon.y - 16, width: 32, height: 32)),
                    with: .color(Color(red: 0.96, green: 0.84, blue: 0.62).opacity(0.45))
                )

                // Floating Nagrand sky islands with waterfalls
                let bob1 = CGFloat(sin(t * 0.65) * 6.0)
                let bob2 = CGFloat(sin(t * 0.52 + 1.9) * 5.0)
                let bob3 = CGFloat(sin(t * 0.78 + 3.4) * 4.0)

                drawNagrandIsland(ctx: &ctx, center: CGPoint(x: w * 0.22, y: h * 0.28 + bob1), width: 118, hasWaterfall: true, time: t)
                drawNagrandIsland(ctx: &ctx, center: CGPoint(x: w * 0.82, y: h * 0.37 + bob2), width: 92, hasWaterfall: true, time: t + 1.2)
                drawNagrandIsland(ctx: &ctx, center: CGPoint(x: w * 0.52, y: h * 0.21 + bob3), width: 64, hasWaterfall: false, time: t)

                // Rolling emerald prairie silhouette at the bottom
                var prairie = Path()
                prairie.move(to: CGPoint(x: 0, y: h))
                prairie.addLine(to: CGPoint(x: 0, y: h * 0.86))
                prairie.addCurve(
                    to: CGPoint(x: w, y: h * 0.83),
                    control1: CGPoint(x: w * 0.34, y: h * 0.77),
                    control2: CGPoint(x: w * 0.68, y: h * 0.90)
                )
                prairie.addLine(to: CGPoint(x: w, y: h))
                prairie.closeSubpath()
                ctx.fill(prairie, with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 0.12, green: 0.44, blue: 0.40).opacity(0.75),
                        Color(red: 0.05, green: 0.19, blue: 0.22).opacity(0.95)
                    ]),
                    startPoint: CGPoint(x: 0, y: h * 0.78),
                    endPoint: CGPoint(x: 0, y: h)
                ))

                // Ascending emerald & gold arcane fireflies
                for i in 0..<20 {
                    let seed = Double(i) * 2.17
                    let px = w * CGFloat((seed * 0.37).truncatingRemainder(dividingBy: 1.0)) + CGFloat(sin(t * 0.7 + seed) * 14)
                    let rawY = 1.0 - ((t * (0.025 + Double(i % 4) * 0.008) + seed * 0.19).truncatingRemainder(dividingBy: 1.0))
                    let py = h * CGFloat(rawY)
                    let twinkle = 0.35 + 0.55 * abs(sin(t * 1.4 + seed))
                    let color = (i % 3 == 0)
                        ? Color(red: 0.98, green: 0.82, blue: 0.44).opacity(twinkle)
                        : Color(red: 0.42, green: 0.96, blue: 0.82).opacity(twinkle)
                    let r = CGFloat(1.6 + Double(i % 3) * 0.9)
                    ctx.fill(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2, height: r * 2)), with: .color(color))
                }
            }
        }
    }

    private func drawNagrandIsland(ctx: inout GraphicsContext, center: CGPoint, width: CGFloat, hasWaterfall: Bool, time t: TimeInterval) {
        let half = width * 0.5
        let rockDepth = width * 0.52

        // Glowing cascading waterfall
        if hasWaterfall {
            let fallX = center.x + half * 0.18
            let fallWidth: CGFloat = max(4, width * 0.075)
            let fallHeight = width * 1.35
            let shimmer = 0.42 + 0.18 * sin(t * 3.2)
            let fallRect = CGRect(x: fallX - fallWidth / 2, y: center.y + 2, width: fallWidth, height: fallHeight)
            ctx.fill(
                Path(roundedRect: fallRect, cornerRadius: fallWidth / 2),
                with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 0.72, green: 0.98, blue: 0.96).opacity(shimmer),
                        Color(red: 0.44, green: 0.88, blue: 0.90).opacity(shimmer * 0.45),
                        .clear
                    ]),
                    startPoint: CGPoint(x: fallX, y: fallRect.minY),
                    endPoint: CGPoint(x: fallX, y: fallRect.maxY)
                )
            )
        }

        // Floating rock underside
        var rock = Path()
        rock.move(to: CGPoint(x: center.x - half * 0.92, y: center.y + 4))
        rock.addLine(to: CGPoint(x: center.x - half * 0.35, y: center.y + rockDepth * 0.72))
        rock.addLine(to: CGPoint(x: center.x + half * 0.05, y: center.y + rockDepth))
        rock.addLine(to: CGPoint(x: center.x + half * 0.48, y: center.y + rockDepth * 0.62))
        rock.addLine(to: CGPoint(x: center.x + half * 0.92, y: center.y + 4))
        rock.closeSubpath()
        ctx.fill(rock, with: .linearGradient(
            Gradient(colors: [
                Color(red: 0.22, green: 0.30, blue: 0.34).opacity(0.86),
                Color(red: 0.08, green: 0.14, blue: 0.20).opacity(0.92)
            ]),
            startPoint: CGPoint(x: center.x, y: center.y),
            endPoint: CGPoint(x: center.x, y: center.y + rockDepth)
        ))

        // Lush emerald plateau cap
        let capRect = CGRect(x: center.x - half, y: center.y - 10, width: width, height: 22)
        ctx.fill(
            Path(ellipseIn: capRect),
            with: .linearGradient(
                Gradient(colors: [
                    Color(red: 0.34, green: 0.82, blue: 0.62).opacity(0.92),
                    Color(red: 0.16, green: 0.56, blue: 0.46).opacity(0.90)
                ]),
                startPoint: CGPoint(x: capRect.minX, y: capRect.minY),
                endPoint: CGPoint(x: capRect.maxX, y: capRect.maxY)
            )
        )
    }

    // MARK: - 3. HitFM 88.7 · 都市霓虹电波
    private func hitfmScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.04, blue: 0.07),
                    Color(red: 0.07, green: 0.06, blue: 0.12),
                    Color(red: 0.04, green: 0.05, blue: 0.09)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Canvas { ctx, size in
                let w = size.width
                let h = size.height
                let pulse = isPlaying ? (1.0 + 0.16 * sin(t * 4.8)) : 0.72

                // Neon magenta & laser cyan studio glow pools
                let p1 = CGPoint(x: w * 0.18, y: h * 0.22)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: p1.x - 190, y: p1.y - 190, width: 380, height: 380)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 1.0, green: 0.10, blue: 0.34).opacity(0.30 * pulse), .clear]),
                        center: p1,
                        startRadius: 10,
                        endRadius: 190
                    )
                )

                let p2 = CGPoint(x: w * 0.86, y: h * 0.74)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: p2.x - 200, y: p2.y - 200, width: 400, height: 400)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.00, green: 0.90, blue: 1.00).opacity(0.24 * pulse), .clear]),
                        center: p2,
                        startRadius: 10,
                        endRadius: 200
                    )
                )

                // Subtle FM frequency dial ticks along upper-middle backdrop
                let dialY = h * 0.18
                for i in 0..<42 {
                    let x = (w / 42.0) * CGFloat(i) + 4
                    let major = (i % 5 == 0)
                    let tickH: CGFloat = major ? 16 : 8
                    let rect = CGRect(x: x, y: dialY - tickH / 2, width: 1.2, height: tickH)
                    ctx.fill(Path(rect), with: .color(Color.white.opacity(major ? 0.14 : 0.06)))
                }

                // Neon sinusoidal radio waves
                for waveIdx in 0..<3 {
                    let freq = 1.6 + Double(waveIdx) * 0.55
                    let amp: CGFloat = CGFloat((isPlaying ? 26.0 : 12.0) - Double(waveIdx) * 5.0)
                    let speed = (isPlaying ? 2.4 : 0.8) + Double(waveIdx) * 0.5
                    let baseY = h * (0.48 + CGFloat(waveIdx) * 0.03)
                    var path = Path()
                    let step: CGFloat = 8
                    var x: CGFloat = 0
                    while x <= w {
                        let norm = Double(x / w)
                        let env = sin(norm * .pi)
                        let y = baseY + CGFloat(sin(norm * .pi * 2.0 * freq + t * speed) * env) * amp
                        if x == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                        x += step
                    }
                    let strokeColor: Color = (waveIdx == 0)
                        ? Color(red: 1.0, green: 0.14, blue: 0.36).opacity(0.32)
                        : (waveIdx == 1
                            ? Color(red: 0.0, green: 0.92, blue: 1.0).opacity(0.26)
                            : Color.white.opacity(0.12))
                    ctx.stroke(path, with: .color(strokeColor), lineWidth: waveIdx == 0 ? 2.2 : 1.4)
                }
            }
        }
    }

    // MARK: - 4. 深夜电台 · 琥珀黑胶
    private func midnightVinylScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.06, green: 0.05, blue: 0.07),
                    Color(red: 0.12, green: 0.08, blue: 0.10),
                    Color(red: 0.07, green: 0.05, blue: 0.06)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Canvas { ctx, size in
                let w = size.width
                let h = size.height
                let glowCenter = CGPoint(x: w * 0.5, y: h * 0.28)
                let breathe = 0.24 + 0.05 * sin(t * 0.9)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: glowCenter.x - 220, y: glowCenter.y - 220, width: 440, height: 440)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.96, green: 0.62, blue: 0.30).opacity(breathe), .clear]),
                        center: glowCenter,
                        startRadius: 12,
                        endRadius: 220
                    )
                )

                // Soft twinkling night dust
                for i in 0..<24 {
                    let seed = Double(i) * 3.13
                    let px = w * CGFloat((seed * 0.43).truncatingRemainder(dividingBy: 1.0))
                    let py = h * CGFloat((seed * 0.29).truncatingRemainder(dividingBy: 0.85))
                    let alpha = 0.15 + 0.45 * abs(sin(t * 0.8 + seed))
                    let r = CGFloat(1.0 + Double(i % 2) * 0.8)
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2, height: r * 2)),
                        with: .color(Color(red: 1.0, green: 0.88, blue: 0.70).opacity(alpha))
                    )
                }
            }
        }
    }

    private func wrapX(base: CGFloat, speed: Double, time t: TimeInterval, span: CGFloat) -> CGFloat {
        guard span > 0 else { return base }
        let shifted = (Double(base) + t * speed).truncatingRemainder(dividingBy: Double(span))
        return CGFloat(shifted < 0 ? shifted + Double(span) : shifted)
    }
}

/// Animated live equalizer bars shown on the currently playing row & mini player.
struct LiveWaveBars: View {
    let color: Color
    let isAnimating: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            HStack(spacing: 2.5) {
                ForEach(0..<4, id: \.self) { idx in
                    let height: CGFloat = isAnimating
                        ? CGFloat(5 + 11 * abs(sin(t * (3.6 + Double(idx) * 0.7) + Double(idx) * 1.1)))
                        : 4
                    Capsule()
                        .fill(color)
                        .frame(width: 3, height: height)
                }
            }
            .frame(height: 16, alignment: .bottom)
        }
    }
}
