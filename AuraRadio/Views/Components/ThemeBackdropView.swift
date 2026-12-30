import SwiftUI

struct ThemeBackdropView: View {
    let theme: AppTheme
    var isPlaying: Bool = false

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                switch theme {
                case .ghibli:        ghibliScene(time: t)
                case .spiritedAway:  spiritedAwayScene(time: t)
                case .totoroNight:   totoroNightScene(time: t)
                case .laputaSky:     laputaSkyScene(time: t)
                case .nagrand:       nagrandScene(time: t)
                case .darnassus:     darnassusScene(time: t)
                case .elwynnForest:  elwynnForestScene(time: t)
                case .icecrown:      icecrownScene(time: t)
                case .hitfm:         hitfmScene(time: t)
                case .midnightVinyl: midnightVinylScene(time: t)
                case .kyotoSakura:   kyotoSakuraScene(time: t)
                case .morningMist:   morningMistScene(time: t)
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
                let w = size.width, h = size.height
                let sunCenter = CGPoint(x: w * 0.84, y: h * 0.14)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: sunCenter.x - 140, y: sunCenter.y - 140, width: 280, height: 280)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 1.0, green: 0.98, blue: 0.86).opacity(0.62), .clear]),
                        center: sunCenter, startRadius: 10, endRadius: 140
                    )
                )
                drawSoftCloud(ctx: &ctx, x: wrapX(base: w * 0.15, speed: 6, time: t, span: w + 260) - 130, y: h * 0.16, scale: 1.05, alpha: 0.88)
                drawSoftCloud(ctx: &ctx, x: wrapX(base: w * 0.72, speed: 4.2, time: t, span: w + 280) - 140, y: h * 0.25, scale: 0.82, alpha: 0.78)
                drawSoftCloud(ctx: &ctx, x: wrapX(base: w * 0.44, speed: 3.1, time: t, span: w + 300) - 150, y: h * 0.36, scale: 0.66, alpha: 0.58)

                var backHill = Path()
                backHill.move(to: CGPoint(x: 0, y: h))
                backHill.addLine(to: CGPoint(x: 0, y: h * 0.79))
                backHill.addQuadCurve(to: CGPoint(x: w, y: h * 0.82), control: CGPoint(x: w * 0.42, y: h * 0.71))
                backHill.addLine(to: CGPoint(x: w, y: h))
                backHill.closeSubpath()
                ctx.fill(backHill, with: .linearGradient(
                    Gradient(colors: [Color(red: 0.45, green: 0.78, blue: 0.53).opacity(0.75), Color(red: 0.30, green: 0.64, blue: 0.44).opacity(0.85)]),
                    startPoint: CGPoint(x: 0, y: h * 0.72), endPoint: CGPoint(x: 0, y: h)
                ))

                var frontHill = Path()
                frontHill.move(to: CGPoint(x: 0, y: h))
                frontHill.addLine(to: CGPoint(x: 0, y: h * 0.88))
                frontHill.addQuadCurve(to: CGPoint(x: w, y: h * 0.84), control: CGPoint(x: w * 0.64, y: h * 0.78))
                frontHill.addLine(to: CGPoint(x: w, y: h))
                frontHill.closeSubpath()
                ctx.fill(frontHill, with: .linearGradient(
                    Gradient(colors: [Color(red: 0.37, green: 0.72, blue: 0.42).opacity(0.82), Color(red: 0.22, green: 0.53, blue: 0.36).opacity(0.92)]),
                    startPoint: CGPoint(x: 0, y: h * 0.80), endPoint: CGPoint(x: 0, y: h)
                ))

                for i in 0..<14 {
                    let seed = Double(i) * 1.73
                    let px = wrapX(base: w * CGFloat((seed * 0.29).truncatingRemainder(dividingBy: 1.0)), speed: 12 + Double(i % 4) * 4, time: t, span: w + 40) - 20
                    let py = h * (0.22 + CGFloat((seed * 0.41).truncatingRemainder(dividingBy: 0.65))) + CGFloat(sin(t * 0.9 + seed) * 12)
                    let r = CGFloat(2.0 + Double(i % 3))
                    ctx.fill(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2, height: r * 2)), with: .color(Color.white.opacity(0.68)))
                }
            }
        }
    }

    // MARK: - 2. 宫崎骏 · 千与千寻（油屋暖灯与海上列车）
    private func spiritedAwayScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.09, blue: 0.22),
                    Color(red: 0.28, green: 0.14, blue: 0.26),
                    Color(red: 0.62, green: 0.32, blue: 0.28),
                    Color(red: 0.12, green: 0.18, blue: 0.32)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Canvas { ctx, size in
                let w = size.width, h = size.height
                let horizonY = h * 0.66

                // Warm bathhouse lanterns glow at horizon
                let lanterns: [(CGFloat, CGFloat, CGFloat)] = [(0.22, 0.56, 95), (0.50, 0.52, 130), (0.78, 0.57, 90)]
                for (i, l) in lanterns.enumerated() {
                    let cx = w * l.0, cy = h * l.1
                    let flicker = 0.45 + 0.12 * sin(t * (2.2 + Double(i) * 0.6))
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: cx - l.2, y: cy - l.2, width: l.2 * 2, height: l.2 * 2)),
                        with: .radialGradient(
                            Gradient(colors: [Color(red: 1.0, green: 0.72, blue: 0.34).opacity(flicker), .clear]),
                            center: CGPoint(x: cx, y: cy), startRadius: 6, endRadius: l.2
                        )
                    )
                }

                // Calm twilight sea + shimmering lantern reflections
                ctx.fill(
                    Path(CGRect(x: 0, y: horizonY, width: w, height: h - horizonY)),
                    with: .linearGradient(
                        Gradient(colors: [Color(red: 0.14, green: 0.20, blue: 0.38).opacity(0.88), Color(red: 0.06, green: 0.08, blue: 0.18).opacity(0.96)]),
                        startPoint: CGPoint(x: 0, y: horizonY), endPoint: CGPoint(x: 0, y: h)
                    )
                )

                for row in 0..<10 {
                    let ry = horizonY + 12 + CGFloat(row) * 20
                    let rw = CGFloat(64 - row * 4)
                    let shift = CGFloat(sin(t * 1.6 + Double(row) * 0.9) * 10)
                    let rx = w * 0.5 - rw / 2 + shift
                    ctx.fill(
                        Path(roundedRect: CGRect(x: rx, y: ry, width: rw, height: 3), cornerRadius: 1.5),
                        with: .color(Color(red: 1.0, green: 0.74, blue: 0.38).opacity(0.32 - Double(row) * 0.024))
                    )
                }

                // Drifting golden spirit embers
                for i in 0..<16 {
                    let seed = Double(i) * 1.91
                    let px = w * CGFloat((seed * 0.33).truncatingRemainder(dividingBy: 1.0)) + CGFloat(sin(t * 0.8 + seed) * 14)
                    let py = h * CGFloat(1.0 - ((t * 0.028 + seed * 0.17).truncatingRemainder(dividingBy: 1.0)))
                    let alpha = 0.30 + 0.50 * abs(sin(t * 1.5 + seed))
                    let r = CGFloat(1.8 + Double(i % 3) * 0.8)
                    ctx.fill(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2, height: r * 2)),
                             with: .color(Color(red: 1.0, green: 0.80, blue: 0.44).opacity(alpha)))
                }
            }
        }
    }

    // MARK: - 3. 宫崎骏 · 龙猫夏夜（樟树森林与萤火虫）
    private func totoroNightScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.10, blue: 0.14),
                    Color(red: 0.06, green: 0.22, blue: 0.19),
                    Color(red: 0.04, green: 0.14, blue: 0.12)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Canvas { ctx, size in
                let w = size.width, h = size.height
                // Soft summer moon
                let moon = CGPoint(x: w * 0.80, y: h * 0.15)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: moon.x - 95, y: moon.y - 95, width: 190, height: 190)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.96, green: 0.96, blue: 0.78).opacity(0.36), .clear]),
                        center: moon, startRadius: 12, endRadius: 95
                    )
                )
                ctx.fill(Path(ellipseIn: CGRect(x: moon.x - 24, y: moon.y - 24, width: 48, height: 48)),
                         with: .color(Color(red: 0.98, green: 0.96, blue: 0.82).opacity(0.65)))

                // Giant camphor forest canopy silhouette at bottom
                let mounds: [(CGFloat, CGFloat, CGFloat)] = [(0.12, 0.86, 110), (0.48, 0.84, 150), (0.86, 0.87, 120)]
                for m in mounds {
                    let rect = CGRect(x: w * m.0 - m.2, y: h * m.1 - m.2 * 0.65, width: m.2 * 2, height: m.2 * 1.4)
                    ctx.fill(Path(ellipseIn: rect), with: .color(Color(red: 0.02, green: 0.09, blue: 0.08).opacity(0.86)))
                }

                // Glowing lime-gold forest fireflies
                for i in 0..<26 {
                    let seed = Double(i) * 2.41
                    let fx = (seed * 0.37).truncatingRemainder(dividingBy: 1.0)
                    let fy = (seed * 0.43).truncatingRemainder(dividingBy: 0.70)
                    let px = w * CGFloat(fx) + CGFloat(sin(t * 0.65 + seed) * 20.0)
                    let py = h * CGFloat(0.20 + fy) + CGFloat(cos(t * 0.55 + seed) * 14.0)
                    let pulseSpeed = 1.2 + Double(i % 4) * 0.35
                    let pulse = 0.20 + 0.75 * abs(sin(t * pulseSpeed + seed))
                    let glowR = CGFloat(9 + (i % 3) * 4)
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: px - glowR, y: py - glowR, width: glowR * 2, height: glowR * 2)),
                        with: .radialGradient(
                            Gradient(colors: [Color(red: 0.78, green: 0.98, blue: 0.46).opacity(pulse * 0.45), .clear]),
                            center: CGPoint(x: px, y: py), startRadius: 1, endRadius: glowR
                        )
                    )
                    ctx.fill(Path(ellipseIn: CGRect(x: px - 2.2, y: py - 2.2, width: 4.4, height: 4.4)),
                             with: .color(Color(red: 0.94, green: 1.0, blue: 0.68).opacity(pulse)))
                }
            }
        }
    }

    // MARK: - 4. 宫崎骏 · 天空之城（拉普达云海与飞行石光）
    private func laputaSkyScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.16, green: 0.48, blue: 0.88),
                    Color(red: 0.52, green: 0.78, blue: 0.96),
                    Color(red: 0.94, green: 0.96, blue: 0.98)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Canvas { ctx, size in
                let w = size.width, h = size.height
                // Diagonal levitation crystal light rays
                for i in 0..<3 {
                    let bx = w * (0.25 + CGFloat(i) * 0.25)
                    var beam = Path()
                    beam.move(to: CGPoint(x: bx - 18, y: 0))
                    beam.addLine(to: CGPoint(x: bx + 26, y: 0))
                    beam.addLine(to: CGPoint(x: bx + 110, y: h * 0.78))
                    beam.addLine(to: CGPoint(x: bx + 32, y: h * 0.78))
                    beam.closeSubpath()
                    let alpha = 0.10 + 0.04 * sin(t * 0.9 + Double(i))
                    ctx.fill(beam, with: .linearGradient(
                        Gradient(colors: [Color(red: 0.62, green: 0.94, blue: 1.0).opacity(alpha), .clear]),
                        startPoint: CGPoint(x: bx, y: 0), endPoint: CGPoint(x: bx + 70, y: h * 0.78)
                    ))
                }

                // Distant floating Laputa silhouette
                let bob = CGFloat(sin(t * 0.55) * 5)
                let cx = w * 0.74, cy = h * 0.22 + bob
                var castle = Path()
                castle.addEllipse(in: CGRect(x: cx - 44, y: cy - 12, width: 88, height: 28))
                ctx.fill(castle, with: .color(Color(red: 0.34, green: 0.58, blue: 0.66).opacity(0.45)))
                ctx.fill(Path(CGRect(x: cx - 22, y: cy - 28, width: 44, height: 18)),
                         with: .color(Color(red: 0.44, green: 0.64, blue: 0.76).opacity(0.38)))

                // Billowing sea of clouds
                drawSoftCloud(ctx: &ctx, x: wrapX(base: w * 0.20, speed: 5.5, time: t, span: w + 320) - 160, y: h * 0.78, scale: 1.4, alpha: 0.86)
                drawSoftCloud(ctx: &ctx, x: wrapX(base: w * 0.76, speed: 4.0, time: t, span: w + 320) - 160, y: h * 0.84, scale: 1.5, alpha: 0.92)
                drawSoftCloud(ctx: &ctx, x: wrapX(base: w * 0.50, speed: 3.0, time: t, span: w + 280) - 140, y: h * 0.30, scale: 0.75, alpha: 0.68)
            }
        }
    }

    // MARK: - 5. 魔兽世界 · 纳格兰浮空岛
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
                let w = size.width, h = size.height
                let bigMoon = CGPoint(x: w * 0.78, y: h * 0.15)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: bigMoon.x - 86, y: bigMoon.y - 86, width: 172, height: 172)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.62, green: 0.95, blue: 0.88).opacity(0.35), .clear]),
                        center: bigMoon, startRadius: 20, endRadius: 86
                    )
                )
                ctx.fill(Path(ellipseIn: CGRect(x: bigMoon.x - 36, y: bigMoon.y - 36, width: 72, height: 72)),
                         with: .linearGradient(
                             Gradient(colors: [Color(red: 0.88, green: 0.98, blue: 0.95).opacity(0.55), Color(red: 0.35, green: 0.72, blue: 0.76).opacity(0.22)]),
                             startPoint: CGPoint(x: bigMoon.x - 30, y: bigMoon.y - 30), endPoint: CGPoint(x: bigMoon.x + 30, y: bigMoon.y + 30)
                         ))
                let smallMoon = CGPoint(x: w * 0.63, y: h * 0.11)
                ctx.fill(Path(ellipseIn: CGRect(x: smallMoon.x - 16, y: smallMoon.y - 16, width: 32, height: 32)),
                         with: .color(Color(red: 0.96, green: 0.84, blue: 0.62).opacity(0.45)))

                drawNagrandIsland(ctx: &ctx, center: CGPoint(x: w * 0.22, y: h * 0.28 + CGFloat(sin(t * 0.65) * 6)), width: 118, hasWaterfall: true, time: t)
                drawNagrandIsland(ctx: &ctx, center: CGPoint(x: w * 0.82, y: h * 0.37 + CGFloat(sin(t * 0.52 + 1.9) * 5)), width: 92, hasWaterfall: true, time: t + 1.2)
                drawNagrandIsland(ctx: &ctx, center: CGPoint(x: w * 0.52, y: h * 0.21 + CGFloat(sin(t * 0.78 + 3.4) * 4)), width: 64, hasWaterfall: false, time: t)

                var prairie = Path()
                prairie.move(to: CGPoint(x: 0, y: h))
                prairie.addLine(to: CGPoint(x: 0, y: h * 0.86))
                prairie.addCurve(to: CGPoint(x: w, y: h * 0.83), control1: CGPoint(x: w * 0.34, y: h * 0.77), control2: CGPoint(x: w * 0.68, y: h * 0.90))
                prairie.addLine(to: CGPoint(x: w, y: h))
                prairie.closeSubpath()
                ctx.fill(prairie, with: .linearGradient(
                    Gradient(colors: [Color(red: 0.12, green: 0.44, blue: 0.40).opacity(0.75), Color(red: 0.05, green: 0.19, blue: 0.22).opacity(0.95)]),
                    startPoint: CGPoint(x: 0, y: h * 0.78), endPoint: CGPoint(x: 0, y: h)
                ))

                for i in 0..<20 {
                    let seed = Double(i) * 2.17
                    let px = w * CGFloat((seed * 0.37).truncatingRemainder(dividingBy: 1.0)) + CGFloat(sin(t * 0.7 + seed) * 14)
                    let rawY = 1.0 - ((t * (0.025 + Double(i % 4) * 0.008) + seed * 0.19).truncatingRemainder(dividingBy: 1.0))
                    let py = h * CGFloat(rawY)
                    let twinkle = 0.35 + 0.55 * abs(sin(t * 1.4 + seed))
                    let color = (i % 3 == 0) ? Color(red: 0.98, green: 0.82, blue: 0.44).opacity(twinkle) : Color(red: 0.42, green: 0.96, blue: 0.82).opacity(twinkle)
                    let r = CGFloat(1.6 + Double(i % 3) * 0.9)
                    ctx.fill(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2, height: r * 2)), with: .color(color))
                }
            }
        }
    }

    // MARK: - 6. 魔兽世界 · 达纳苏斯（月神艾露恩与精灵紫林）
    private func darnassusScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.07, green: 0.05, blue: 0.18),
                    Color(red: 0.18, green: 0.10, blue: 0.34),
                    Color(red: 0.10, green: 0.14, blue: 0.28)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Canvas { ctx, size in
                let w = size.width, h = size.height
                // Elune silver full moon
                let moon = CGPoint(x: w * 0.24, y: h * 0.16)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: moon.x - 110, y: moon.y - 110, width: 220, height: 220)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.78, green: 0.86, blue: 1.0).opacity(0.40), Color(red: 0.60, green: 0.42, blue: 0.96).opacity(0.16), .clear]),
                        center: moon, startRadius: 14, endRadius: 110
                    )
                )
                ctx.fill(Path(ellipseIn: CGRect(x: moon.x - 32, y: moon.y - 32, width: 64, height: 64)),
                         with: .color(Color(red: 0.92, green: 0.95, blue: 1.0).opacity(0.75)))

                // Night Elf Wisps ascending softly
                for i in 0..<22 {
                    let seed = Double(i) * 2.09
                    let px = w * CGFloat((seed * 0.41).truncatingRemainder(dividingBy: 1.0)) + CGFloat(sin(t * 0.85 + seed) * 18)
                    let py = h * CGFloat(1.0 - ((t * (0.022 + Double(i % 3) * 0.009) + seed * 0.21).truncatingRemainder(dividingBy: 1.0)))
                    let pulse = 0.35 + 0.55 * abs(sin(t * 1.6 + seed))
                    let tint = (i % 2 == 0) ? Color(red: 0.52, green: 0.94, blue: 1.0) : Color(red: 0.80, green: 0.60, blue: 1.0)
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: px - 10, y: py - 10, width: 20, height: 20)),
                        with: .radialGradient(Gradient(colors: [tint.opacity(pulse * 0.42), .clear]), center: CGPoint(x: px, y: py), startRadius: 1, endRadius: 10)
                    )
                    ctx.fill(Path(ellipseIn: CGRect(x: px - 2.3, y: py - 2.3, width: 4.6, height: 4.6)), with: .color(Color.white.opacity(pulse)))
                }
            }
        }
    }

    // MARK: - 7. 魔兽世界 · 艾尔文森林（暴风城金秋林间日光）
    private func elwynnForestScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.84, blue: 0.58),
                    Color(red: 0.88, green: 0.88, blue: 0.66),
                    Color(red: 0.64, green: 0.78, blue: 0.52)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Canvas { ctx, size in
                let w = size.width, h = size.height
                // Golden sunbeams filtering through oak canopy
                for i in 0..<4 {
                    let sx = w * (0.10 + CGFloat(i) * 0.24)
                    var ray = Path()
                    ray.move(to: CGPoint(x: sx, y: 0))
                    ray.addLine(to: CGPoint(x: sx + 38, y: 0))
                    ray.addLine(to: CGPoint(x: sx + 145, y: h * 0.85))
                    ray.addLine(to: CGPoint(x: sx + 65, y: h * 0.85))
                    ray.closeSubpath()
                    let shimmer = 0.16 + 0.05 * sin(t * 0.7 + Double(i))
                    ctx.fill(ray, with: .linearGradient(
                        Gradient(colors: [Color(red: 1.0, green: 0.94, blue: 0.70).opacity(shimmer), .clear]),
                        startPoint: CGPoint(x: sx, y: 0), endPoint: CGPoint(x: sx + 100, y: h * 0.85)
                    ))
                }

                // Soft forest hills
                var hill = Path()
                hill.move(to: CGPoint(x: 0, y: h))
                hill.addLine(to: CGPoint(x: 0, y: h * 0.84))
                hill.addQuadCurve(to: CGPoint(x: w, y: h * 0.82), control: CGPoint(x: w * 0.5, y: h * 0.75))
                hill.addLine(to: CGPoint(x: w, y: h))
                hill.closeSubpath()
                ctx.fill(hill, with: .color(Color(red: 0.30, green: 0.52, blue: 0.28).opacity(0.68)))

                // Drifting golden autumn leaves
                for i in 0..<14 {
                    let seed = Double(i) * 1.83
                    let px = wrapX(base: w * CGFloat((seed * 0.31).truncatingRemainder(dividingBy: 1.0)), speed: 14, time: t, span: w + 40) - 20
                    let py = wrapX(base: h * CGFloat((seed * 0.47).truncatingRemainder(dividingBy: 1.0)), speed: 10 + Double(i % 3) * 4, time: t, span: h + 40) - 20
                    let color = (i % 2 == 0) ? Color(red: 0.88, green: 0.54, blue: 0.18).opacity(0.55) : Color(red: 0.95, green: 0.76, blue: 0.26).opacity(0.55)
                    ctx.fill(Path(ellipseIn: CGRect(x: px - 4, y: py - 2.5, width: 8, height: 5)), with: .color(color))
                }
            }
        }
    }

    // MARK: - 8. 魔兽世界 · 冰冠冰川（诺森德极光霜夜）
    private func icecrownScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.06, blue: 0.14),
                    Color(red: 0.06, green: 0.18, blue: 0.30),
                    Color(red: 0.04, green: 0.10, blue: 0.20)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Canvas { ctx, size in
                let w = size.width, h = size.height
                // Sweeping Northrend Aurora Borealis ribbons
                for band in 0..<3 {
                    var aurora = Path()
                    let baseY = h * (0.14 + CGFloat(band) * 0.07)
                    aurora.move(to: CGPoint(x: 0, y: baseY))
                    var x: CGFloat = 0
                    let speed = 0.45 + Double(band) * 0.15
                    let phaseOffset = Double(band)
                    while x <= w {
                        let norm = Double(x / w)
                        let angle = norm * Double.pi * 2.2 + t * speed + phaseOffset
                        let waveOffset = CGFloat(sin(angle) * 22.0)
                        let y = baseY + waveOffset
                        aurora.addLine(to: CGPoint(x: x, y: y))
                        x += 12
                    }
                    aurora.addLine(to: CGPoint(x: w, y: baseY + 64))
                    aurora.addLine(to: CGPoint(x: 0, y: baseY + 64))
                    aurora.closeSubpath()

                    let c1 = (band == 0) ? Color(red: 0.24, green: 0.96, blue: 0.76).opacity(0.24) : Color(red: 0.30, green: 0.76, blue: 1.0).opacity(0.20)
                    ctx.fill(aurora, with: .linearGradient(
                        Gradient(colors: [c1, .clear]),
                        startPoint: CGPoint(x: 0, y: baseY - 12), endPoint: CGPoint(x: 0, y: baseY + 66)
                    ))
                }

                // Falling crisp frost snow crystals
                for i in 0..<26 {
                    let seed = Double(i) * 2.67
                    let px = w * CGFloat((seed * 0.39).truncatingRemainder(dividingBy: 1.0)) + CGFloat(sin(t * 0.9 + seed) * 10)
                    let py = wrapX(base: h * CGFloat((seed * 0.51).truncatingRemainder(dividingBy: 1.0)), speed: 18 + Double(i % 4) * 6, time: t, span: h + 20) - 10
                    let r = CGFloat(1.4 + Double(i % 3) * 0.7)
                    ctx.fill(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2, height: r * 2)),
                             with: .color(Color(red: 0.85, green: 0.96, blue: 1.0).opacity(0.55)))
                }
            }
        }
    }

    // MARK: - 9. HitFM · 都市霓虹电波
    private func hitfmScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.03, green: 0.04, blue: 0.07), Color(red: 0.07, green: 0.06, blue: 0.12), Color(red: 0.04, green: 0.05, blue: 0.09)],
                startPoint: .top, endPoint: .bottom
            )
            Canvas { ctx, size in
                let w = size.width, h = size.height
                let pulse = isPlaying ? (1.0 + 0.16 * sin(t * 4.8)) : 0.72

                let p1 = CGPoint(x: w * 0.18, y: h * 0.22)
                ctx.fill(Path(ellipseIn: CGRect(x: p1.x - 190, y: p1.y - 190, width: 380, height: 380)),
                         with: .radialGradient(Gradient(colors: [Color(red: 1.0, green: 0.10, blue: 0.34).opacity(0.30 * pulse), .clear]), center: p1, startRadius: 10, endRadius: 190))

                let p2 = CGPoint(x: w * 0.86, y: h * 0.74)
                ctx.fill(Path(ellipseIn: CGRect(x: p2.x - 200, y: p2.y - 200, width: 400, height: 400)),
                         with: .radialGradient(Gradient(colors: [Color(red: 0.00, green: 0.90, blue: 1.00).opacity(0.24 * pulse), .clear]), center: p2, startRadius: 10, endRadius: 200))

                let dialY = h * 0.18
                for i in 0..<42 {
                    let x = (w / 42.0) * CGFloat(i) + 4
                    let major = (i % 5 == 0)
                    let tickH: CGFloat = major ? 16 : 8
                    ctx.fill(Path(CGRect(x: x, y: dialY - tickH / 2, width: 1.2, height: tickH)), with: .color(Color.white.opacity(major ? 0.14 : 0.06)))
                }

                for waveIdx in 0..<3 {
                    let freq = 1.6 + Double(waveIdx) * 0.55
                    let amp: CGFloat = CGFloat((isPlaying ? 26.0 : 12.0) - Double(waveIdx) * 5.0)
                    let speed = (isPlaying ? 2.4 : 0.8) + Double(waveIdx) * 0.5
                    let baseY = h * (0.48 + CGFloat(waveIdx) * 0.03)
                    var path = Path()
                    var x: CGFloat = 0
                    while x <= w {
                        let norm = Double(x / w)
                        let env = sin(norm * Double.pi)
                        let angle = norm * Double.pi * 2.0 * freq + t * speed
                        let offset = CGFloat(sin(angle) * env) * amp
                        let y = baseY + offset
                        if x == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
                        x += 8
                    }
                    let strokeColor: Color = (waveIdx == 0) ? Color(red: 1.0, green: 0.14, blue: 0.36).opacity(0.32) : (waveIdx == 1 ? Color(red: 0.0, green: 0.92, blue: 1.0).opacity(0.26) : Color.white.opacity(0.12))
                    ctx.stroke(path, with: .color(strokeColor), lineWidth: waveIdx == 0 ? 2.2 : 1.4)
                }
            }
        }
    }

    // MARK: - 10. 深夜黑胶
    private func midnightVinylScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.06, green: 0.05, blue: 0.07), Color(red: 0.12, green: 0.08, blue: 0.10), Color(red: 0.07, green: 0.05, blue: 0.06)],
                startPoint: .top, endPoint: .bottom
            )
            Canvas { ctx, size in
                let w = size.width, h = size.height
                let glowCenter = CGPoint(x: w * 0.5, y: h * 0.28)
                let breathe = 0.24 + 0.05 * sin(t * 0.9)
                ctx.fill(Path(ellipseIn: CGRect(x: glowCenter.x - 220, y: glowCenter.y - 220, width: 440, height: 440)),
                         with: .radialGradient(Gradient(colors: [Color(red: 0.96, green: 0.62, blue: 0.30).opacity(breathe), .clear]), center: glowCenter, startRadius: 12, endRadius: 220))
                for i in 0..<24 {
                    let seed = Double(i) * 3.13
                    let px = w * CGFloat((seed * 0.43).truncatingRemainder(dividingBy: 1.0))
                    let py = h * CGFloat((seed * 0.29).truncatingRemainder(dividingBy: 0.85))
                    let alpha = 0.15 + 0.45 * abs(sin(t * 0.8 + seed))
                    let r = CGFloat(1.0 + Double(i % 2) * 0.8)
                    ctx.fill(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2, height: r * 2)), with: .color(Color(red: 1.0, green: 0.88, blue: 0.70).opacity(alpha)))
                }
            }
        }
    }

    // MARK: - 11. 京都樱雪（落樱春风）
    private func kyotoSakuraScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.96, green: 0.82, blue: 0.88),
                    Color(red: 0.99, green: 0.93, blue: 0.95),
                    Color(red: 0.97, green: 0.88, blue: 0.92)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            Canvas { ctx, size in
                let w = size.width, h = size.height
                for i in 0..<20 {
                    let seed = Double(i) * 1.97
                    let px = wrapX(base: w * CGFloat((seed * 0.37).truncatingRemainder(dividingBy: 1.0)), speed: 15, time: t, span: w + 40) - 20
                    let py = wrapX(base: h * CGFloat((seed * 0.53).truncatingRemainder(dividingBy: 1.0)), speed: 14 + Double(i % 4) * 5, time: t, span: h + 30) - 15
                    let petalColor = (i % 2 == 0) ? Color(red: 0.94, green: 0.52, blue: 0.66).opacity(0.45) : Color.white.opacity(0.68)
                    ctx.fill(Path(ellipseIn: CGRect(x: px - 4.5, y: py - 2.6, width: 9, height: 5.2)), with: .color(petalColor))
                }
            }
        }
    }

    // MARK: - 12. 晨雾极简（清透雾蓝）
    private func morningMistScene(time t: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.84, green: 0.91, blue: 0.97),
                    Color(red: 0.94, green: 0.97, blue: 0.99),
                    Color(red: 0.88, green: 0.93, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Canvas { ctx, size in
                let w = size.width, h = size.height
                let c1 = CGPoint(x: w * 0.20 + CGFloat(sin(t * 0.3) * 20), y: h * 0.24)
                let c2 = CGPoint(x: w * 0.82 + CGFloat(cos(t * 0.25) * 18), y: h * 0.72)
                ctx.fill(Path(ellipseIn: CGRect(x: c1.x - 180, y: c1.y - 180, width: 360, height: 360)),
                         with: .radialGradient(Gradient(colors: [Color(red: 0.54, green: 0.78, blue: 0.96).opacity(0.28), .clear]), center: c1, startRadius: 10, endRadius: 180))
                ctx.fill(Path(ellipseIn: CGRect(x: c2.x - 190, y: c2.y - 190, width: 380, height: 380)),
                         with: .radialGradient(Gradient(colors: [Color(red: 0.56, green: 0.84, blue: 0.86).opacity(0.24), .clear]), center: c2, startRadius: 10, endRadius: 190))
            }
        }
    }

    // MARK: - Helpers
    private func drawSoftCloud(ctx: inout GraphicsContext, x: CGFloat, y: CGFloat, scale: CGFloat, alpha: Double) {
        let puffs: [(CGFloat, CGFloat, CGFloat)] = [(-52, 12, 34), (-22, -6, 46), (20, -10, 52), (56, 8, 36), (0, 14, 42)]
        for puff in puffs {
            let r = puff.2 * scale
            let rect = CGRect(x: x + puff.0 * scale - r, y: y + puff.1 * scale - r, width: r * 2, height: r * 1.6)
            ctx.fill(Path(ellipseIn: rect), with: .linearGradient(
                Gradient(colors: [Color.white.opacity(alpha), Color(red: 0.95, green: 0.93, blue: 0.88).opacity(alpha * 0.85)]),
                startPoint: CGPoint(x: rect.midX, y: rect.minY), endPoint: CGPoint(x: rect.midX, y: rect.maxY)
            ))
        }
    }

    private func drawNagrandIsland(ctx: inout GraphicsContext, center: CGPoint, width: CGFloat, hasWaterfall: Bool, time t: TimeInterval) {
        let half = width * 0.5
        let rockDepth = width * 0.52

        if hasWaterfall {
            let fallX = center.x + half * 0.18
            let fallWidth: CGFloat = max(4, width * 0.075)
            let fallHeight = width * 1.35
            let shimmer = 0.42 + 0.18 * sin(t * 3.2)
            let fallRect = CGRect(x: fallX - fallWidth / 2, y: center.y + 2, width: fallWidth, height: fallHeight)
            ctx.fill(Path(roundedRect: fallRect, cornerRadius: fallWidth / 2), with: .linearGradient(
                Gradient(colors: [Color(red: 0.72, green: 0.98, blue: 0.96).opacity(shimmer), Color(red: 0.44, green: 0.88, blue: 0.90).opacity(shimmer * 0.45), .clear]),
                startPoint: CGPoint(x: fallX, y: fallRect.minY), endPoint: CGPoint(x: fallX, y: fallRect.maxY)
            ))
        }

        var rock = Path()
        rock.move(to: CGPoint(x: center.x - half * 0.92, y: center.y + 4))
        rock.addLine(to: CGPoint(x: center.x - half * 0.35, y: center.y + rockDepth * 0.72))
        rock.addLine(to: CGPoint(x: center.x + half * 0.05, y: center.y + rockDepth))
        rock.addLine(to: CGPoint(x: center.x + half * 0.48, y: center.y + rockDepth * 0.62))
        rock.addLine(to: CGPoint(x: center.x + half * 0.92, y: center.y + 4))
        rock.closeSubpath()
        ctx.fill(rock, with: .linearGradient(
            Gradient(colors: [Color(red: 0.22, green: 0.30, blue: 0.34).opacity(0.86), Color(red: 0.08, green: 0.14, blue: 0.20).opacity(0.92)]),
            startPoint: CGPoint(x: center.x, y: center.y), endPoint: CGPoint(x: center.x, y: center.y + rockDepth)
        ))

        let capRect = CGRect(x: center.x - half, y: center.y - 10, width: width, height: 22)
        ctx.fill(Path(ellipseIn: capRect), with: .linearGradient(
            Gradient(colors: [Color(red: 0.34, green: 0.82, blue: 0.62).opacity(0.92), Color(red: 0.16, green: 0.56, blue: 0.46).opacity(0.90)]),
            startPoint: CGPoint(x: capRect.minX, y: capRect.minY), endPoint: CGPoint(x: capRect.maxX, y: capRect.maxY)
        ))
    }

    private func wrapX(base: CGFloat, speed: Double, time t: TimeInterval, span: CGFloat) -> CGFloat {
        guard span > 0 else { return base }
        let shifted = (Double(base) + t * speed).truncatingRemainder(dividingBy: Double(span))
        return CGFloat(shifted < 0 ? shifted + Double(span) : shifted)
    }
}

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
