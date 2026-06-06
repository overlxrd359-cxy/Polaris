import SwiftUI

// MARK: - Progress Ring
// Circular progress indicator with animated RGB gradient stroke

struct ProgressRing: View {
    var progress: CGFloat // 0.0 to 1.0
    var size: CGFloat = 60
    var lineWidth: CGFloat = 4
    var showPercentage: Bool = false

    @State private var animationProgress: CGFloat = 0
    @State private var hueRotation: CGFloat = 0

    private var gradient: AngularGradient {
        AngularGradient(
            colors: [
                Color.glowPurple,
                Color.glowBlue,
                Color.glowCyan,
                Color.glowPink,
                Color.glowPurple,
            ],
            center: .center,
            startAngle: .degrees(-90),
            endAngle: .degrees(270)
        )
    }

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(
                    Color.white.opacity(0.1),
                    lineWidth: lineWidth
                )

            // Progress ring
            Circle()
                .trim(from: 0, to: animationProgress)
                .stroke(
                    gradient,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .shadow(
                    color: Color.glowBlue.opacity(0.4),
                    radius: 6,
                    x: 0,
                    y: 0
                )

            // Glow dot at progress tip
            if animationProgress > 0.01 {
                Circle()
                    .fill(Color.white)
                    .frame(width: lineWidth + 2, height: lineWidth + 2)
                    .shadow(color: Color.glowCyan.opacity(0.8), radius: 4)
                    .offset(y: -(size - lineWidth * 2) / 2)
                    .rotationEffect(.degrees(360 * animationProgress - 90))
            }

            // Percentage text
            if showPercentage {
                Text("\(Int(progress * 100))%")
                    .font(.system(size: size * 0.22, weight: .bold, design: .rounded))
                    .foregroundColor(.textPrimary)
            }
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.easeOut(duration: 1.2)) {
                animationProgress = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeOut(duration: 0.8)) {
                animationProgress = newValue
            }
        }
    }
}

// MARK: - Compact Progress Badge
struct ProgressBadge: View {
    var progress: CGFloat
    var size: CGFloat = 32

    var color: Color {
        if progress >= 1.0 { return .statusCompleted }
        if progress > 0 { return .statusInProgress }
        return .textTertiary
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: 2.5)
                .frame(width: size, height: size)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: size, height: size)

            if progress >= 1.0 {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundColor(.statusCompleted)
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
struct ProgressRing_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()

            HStack(spacing: 40) {
                ProgressRing(progress: 0.65, size: 80, showPercentage: true)
                ProgressRing(progress: 0.3, size: 60)
                ProgressRing(progress: 1.0, size: 60)
                ProgressBadge(progress: 0.75, size: 36)
            }
        }
        .preferredColorScheme(.dark)
    }
}
#endif
