import SwiftUI

// MARK: - Animated RGB Glow Modifier
// Creates a flowing RGB glow/shadow effect that animates over time

struct RGBGlowModifier: ViewModifier {
    var radius: CGFloat = 10
    var intensity: CGFloat = 0.6
    @State private var hue: Double = 0

    func body(content: Content) -> some View {
        content
            .shadow(
                color: Color(hue: hue, saturation: 0.8, brightness: 0.9).opacity(intensity),
                radius: radius,
                x: 0,
                y: 0
            )
            .shadow(
                color: Color(hue: hue + 0.15, saturation: 0.8, brightness: 0.9).opacity(intensity * 0.5),
                radius: radius * 1.5,
                x: 0,
                y: 0
            )
            .onAppear {
                withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                    hue = 1.0
                }
            }
    }
}

// MARK: - Flowing Border Modifier (RGB animated border)
struct FlowingBorderModifier: ViewModifier {
    var cornerRadius: CGFloat = 16
    var lineWidth: CGFloat = 1.5
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        AngularGradient(
                            colors: [
                                Color.glowPurple,
                                Color.glowBlue,
                                Color.glowCyan,
                                Color.glowPink,
                                Color.glowPurple,
                            ],
                            center: .center,
                            angle: .degrees(phase * 360)
                        ),
                        lineWidth: lineWidth
                    )
            }
            .onAppear {
                withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                    phase = 1.0
                }
            }
    }
}

// MARK: - Pulsing Glow Modifier
struct PulsingGlowModifier: ViewModifier {
    var color: Color = .accentPrimary
    var minRadius: CGFloat = 2
    var maxRadius: CGFloat = 12
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .shadow(
                color: color.opacity(isPulsing ? 0.8 : 0.3),
                radius: isPulsing ? maxRadius : minRadius,
                x: 0,
                y: 0
            )
            .onAppear {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
    }
}

// MARK: - View Extensions
extension View {
    /// Animated RGB glow shadow
    func rgbGlow(radius: CGFloat = 10, intensity: CGFloat = 0.6) -> some View {
        modifier(RGBGlowModifier(radius: radius, intensity: intensity))
    }

    /// Flowing RGB border effect
    func flowingBorder(cornerRadius: CGFloat = 16, lineWidth: CGFloat = 1.5) -> some View {
        modifier(FlowingBorderModifier(cornerRadius: cornerRadius, lineWidth: lineWidth))
    }

    /// Pulsing glow for interactive elements
    func pulsingGlow(color: Color = .accentPrimary, minRadius: CGFloat = 2, maxRadius: CGFloat = 12) -> some View {
        modifier(PulsingGlowModifier(color: color, minRadius: minRadius, maxRadius: maxRadius))
    }
}
