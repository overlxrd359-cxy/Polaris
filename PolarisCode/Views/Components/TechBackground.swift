import SwiftUI

// MARK: - Tech Background (adaptive dark/light + optional aurora)

struct TechBackground: View {
    @StateObject private var theme = ThemeManager.shared
    @State private var particlePhase: CGFloat = 0
    @State private var auroraPhase: CGFloat = 0

    private let particleCount = 40
    private let gridSpacing: CGFloat = 40

    var body: some View {
        ZStack {
            // Base
            Color.themeBg
                .ignoresSafeArea()

            // Grid (dark mode: white lines, light mode: subtle gray)
            if theme.isDarkMode {
                GridOverlay(spacing: gridSpacing, phase: auroraPhase, color: .white)
                    .opacity(0.12)
            } else {
                GridOverlay(spacing: gridSpacing, phase: auroraPhase, color: .black)
                    .opacity(0.04)
            }

            // Aurora + meteors (if enabled, dark mode only for full effect)
            if theme.showAuroraEffect && theme.isDarkMode {
                AuroraCanvas(phase: auroraPhase)
            }

            // Particles
            if theme.isDarkMode {
                ParticleCanvas(count: particleCount, phase: particlePhase)
                    .blur(radius: 1)
            } else {
                // Lighter particles for light mode
                LightParticleCanvas(count: 20, phase: particlePhase)
                    .blur(radius: 0.5)
            }

            // Vignette
            RadialGradient(
                colors: theme.isDarkMode
                    ? [Color.clear, Color.black.opacity(0.6)]
                    : [Color.clear, Color.black.opacity(0.08)],
                center: .center,
                startRadius: 150,
                endRadius: 600
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
        .onAppear {
            withAnimation(.linear(duration: 30).repeatForever(autoreverses: false)) {
                particlePhase = 1.0
            }
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                auroraPhase = 1.0
            }
        }
    }
}

// MARK: - Grid Overlay

private struct GridOverlay: View {
    let spacing: CGFloat
    let phase: CGFloat
    let color: Color

    var body: some View {
        Canvas { context, size in
            var x: CGFloat = 0
            while x < size.width {
                let alpha = 0.3 + sin(x / 100 + phase * .pi * 2) * 0.1
                context.fill(
                    Path(CGRect(x: x, y: 0, width: 0.5, height: size.height)),
                    with: .color(color.opacity(alpha))
                )
                x += spacing
            }
            var y: CGFloat = 0
            while y < size.height {
                let alpha = 0.3 + cos(y / 100 + phase * .pi * 2) * 0.1
                context.fill(
                    Path(CGRect(x: 0, y: y, width: size.width, height: 0.5)),
                    with: .color(color.opacity(alpha))
                )
                y += spacing
            }
        }
    }
}

// MARK: - Aurora Canvas (dark mode)

private struct AuroraCanvas: View {
    var phase: CGFloat

    var body: some View {
        Canvas { context, size in
            let time = phase * .pi * 2

            // Aurora ribbons
            for i in 0..<3 {
                let baseY = size.height * (0.15 + CGFloat(i) * 0.22)
                let opacity = 0.12 - CGFloat(i) * 0.03

                var path = Path()
                path.move(to: CGPoint(x: 0, y: baseY))

                for x in stride(from: 0, through: size.width, by: 4) {
                    let progress = x / size.width
                    let wave = sin(progress * .pi * 3 + time + CGFloat(i) * 1.5) * 55
                    let wave2 = cos(progress * .pi * 2 - time * 0.7 + CGFloat(i)) * 30
                    let y = baseY + wave + wave2
                    path.addLine(to: CGPoint(x: x, y: y))
                }
                path.addLine(to: CGPoint(x: size.width, y: size.height))
                path.addLine(to: CGPoint(x: 0, y: size.height))
                path.closeSubpath()

                let hue = (0.6 + CGFloat(i) * 0.1 + phase * 0.05).truncatingRemainder(dividingBy: 1)
                context.fill(path, with: .color(Color(hue: hue, saturation: 0.7, brightness: 0.4).opacity(opacity)))
            }

            // Meteors
            for i in 0..<6 {
                let mp = (phase * 0.7 + Double(i) * 0.17).truncatingRemainder(dividingBy: 1)
                let mx = size.width * 0.1 + CGFloat(mp) * size.width * 0.95
                let my = size.height * 0.03 + CGFloat(sin(mp * .pi * 3 + Double(i))) * size.height * 0.25
                let ml: CGFloat = 30 + CGFloat(i % 3) * 25

                var meteor = Path()
                meteor.move(to: CGPoint(x: mx, y: my))
                meteor.addLine(to: CGPoint(x: mx - ml, y: my + ml * 0.5))
                meteor.closeSubpath()

                let mo = max(0, sin(mp * .pi)) * 0.2
                context.fill(meteor, with: .color(.white.opacity(mo)))
                context.fill(
                    Path(ellipseIn: CGRect(x: mx - 1.5, y: my - 1.5, width: 3, height: 3)),
                    with: .color(.white.opacity(mo * 2))
                )
            }
        }
    }
}

// MARK: - Particle Canvas (dark)

private struct ParticleCanvas: View {
    let count: Int
    let phase: CGFloat

    var body: some View {
        Canvas { context, size in
            for i in 0..<count {
                let seed = Double(i) * 137.508
                let x = CGFloat(sin(seed + phase * 0.7 + Double(i) * 0.3).truncatingRemainder(dividingBy: 2) + 1) / 2 * size.width
                let y = CGFloat(cos(seed * 1.3 + phase * 0.5 + Double(i) * 0.2).truncatingRemainder(dividingBy: 2) + 1) / 2 * size.height
                let radius = CGFloat(1 + sin(seed + phase * 2).truncatingRemainder(dividingBy: 2) * 0.5 + 0.5) * 2.5
                let opacity = 0.1 + sin(seed + phase * 1.5) * 0.05
                let hue = (seed.truncatingRemainder(dividingBy: 360) / 360 + phase * 0.1).truncatingRemainder(dividingBy: 1)
                context.fill(
                    Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                    with: .color(Color(hue: hue, saturation: 0.7, brightness: 0.9).opacity(opacity))
                )
            }
        }
    }
}

// MARK: - Light Particle Canvas

private struct LightParticleCanvas: View {
    let count: Int
    let phase: CGFloat

    var body: some View {
        Canvas { context, size in
            for i in 0..<count {
                let seed = Double(i) * 137.508
                let x = CGFloat(sin(seed + phase * 0.5 + Double(i) * 0.2).truncatingRemainder(dividingBy: 2) + 1) / 2 * size.width
                let y = CGFloat(cos(seed * 1.1 + phase * 0.4 + Double(i) * 0.3).truncatingRemainder(dividingBy: 2) + 1) / 2 * size.height
                let radius: CGFloat = 1.5
                let opacity = 0.08 + sin(seed + phase) * 0.04
                context.fill(
                    Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                    with: .color(Color(hex: "#6C8EBF").opacity(opacity))
                )
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
struct TechBackground_Previews: PreviewProvider {
    static var previews: some View {
        TechBackground()
            .frame(width: 800, height: 600)
    }
}
#endif
