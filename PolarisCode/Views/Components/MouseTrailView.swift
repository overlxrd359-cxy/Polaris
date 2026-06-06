import SwiftUI
import AppKit

// MARK: - Mouse Trail Overlay
// Subtle particle trail that follows the cursor

struct MouseTrailView: View {
    @State private var mouseLocation: CGPoint = .zero
    @State private var trail: [TrailParticle] = []
    @State private var timer: Timer?

    private let maxParticles = 25
    private let particleLife: TimeInterval = 0.8

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let now = timeline.date.timeIntervalSinceReferenceDate

                // Draw trail particles
                for particle in trail {
                    let age = now - particle.birthTime
                    let life = max(0, 1 - age / particleLife)

                    if life <= 0 { continue }

                    let radius = particle.radius * life
                    let opacity = life * 0.4

                    let hue = (particle.hue + age * 0.3).truncatingRemainder(dividingBy: 1)
                    let color = Color(hue: hue, saturation: 0.7, brightness: 0.9)
                        .opacity(opacity)

                    let path = Path(ellipseIn: CGRect(
                        x: particle.x - radius,
                        y: particle.y - radius,
                        width: radius * 2,
                        height: radius * 2
                    ))

                    context.fill(path, with: .color(color))
                    context.addFilter(.blur(radius: radius * 0.8))
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            startTracking()
        }
        .onDisappear {
            stopTracking()
        }
    }

    private func startTracking() {
        // Add particle on mouse move
        NSEvent.addLocalMonitorForEvents(matching: .mouseMoved) { event in
            let loc = event.locationInWindow
            let screenHeight = NSScreen.main?.frame.height ?? 900
            // Flip Y coordinate
            let flippedY = screenHeight - loc.y

            let particle = TrailParticle(
                x: loc.x,
                y: flippedY,
                radius: CGFloat.random(in: 1.5...4),
                hue: Double.random(in: 0...1),
                birthTime: CACurrentMediaTime()
            )
            DispatchQueue.main.async {
                self.trail.append(particle)
                self.mouseLocation = CGPoint(x: loc.x, y: flippedY)
            }
            return event
        }

        // Cleanup timer
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            DispatchQueue.main.async {
                let now = CACurrentMediaTime()
                self.trail = self.trail.filter { now - $0.birthTime < self.particleLife }
                if self.trail.count > self.maxParticles {
                    self.trail.removeFirst(self.trail.count - self.maxParticles)
                }
            }
        }
    }

    private func stopTracking() {
        timer?.invalidate()
        timer = nil
        trail.removeAll()
    }
}

// MARK: - Trail Particle

private struct TrailParticle {
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
    let hue: Double
    let birthTime: TimeInterval
}

// MARK: - Interactive Glow Border
// A glow effect on glass cards that follows mouse position

struct InteractiveGlowModifier: ViewModifier {
    @State private var mouseLocation: CGPoint = .zero
    @State private var isInside = false

    var glowColor: Color = .accentPrimary
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .overlay {
                if isInside {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(
                            AngularGradient(
                                colors: [glowColor.opacity(0.5), glowColor.opacity(0.1), glowColor.opacity(0.5)],
                                center: .center
                            ),
                            lineWidth: 1.5
                        )
                        .blur(radius: 3)
                        .opacity(0.6)
                        .allowsHitTesting(false)
                }
            }
            .onHover { hovering in
                withAnimation(.easeOut(duration: 0.3)) {
                    isInside = hovering
                }
            }
            .onContinuousHover { phase in
                switch phase {
                case .active(let location):
                    mouseLocation = location
                case .ended:
                    break
                }
            }
    }
}

extension View {
    /// Interactive glow border that appears on hover
    func interactiveGlow(color: Color = .accentPrimary, cornerRadius: CGFloat = 16) -> some View {
        modifier(InteractiveGlowModifier(glowColor: color, cornerRadius: cornerRadius))
    }

    /// Apply mouse trail to the view
    func mouseTrail() -> some View {
        overlay(MouseTrailView())
    }
}

// MARK: - Preview
#if DEBUG
struct MouseTrailView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()
            VStack(spacing: 30) {
                Text("Move your mouse over this area")
                    .font(.title2)
                    .foregroundColor(.textPrimary)

                GlassCard {
                    Text("Hover me for glow")
                        .foregroundColor(.textPrimary)
                }
                .interactiveGlow()
            }
            .padding(60)
            .mouseTrail()
        }
        .frame(width: 600, height: 400)
        .preferredColorScheme(.dark)
    }
}
#endif
