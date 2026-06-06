import SwiftUI

// MARK: - Welcome View
// Animated landing screen with logo, tagline, keyboard hints

struct WelcomeView: View {
    var onCreatePlan: () -> Void

    private var l10n: L10n { L10n() }

    @State private var phase: CGFloat = 0
    @State private var showContent = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // App icon / logo
            logoView
                .padding(.bottom, 36)

            // App name + version
            appNameView
                .padding(.bottom, 14)

            // Tagline
            taglineView
                .padding(.bottom, 48)

            // Action button
            actionSection

            Spacer()

            // Keyboard shortcut hints
            keyboardHints
                .padding(.bottom, 24)
        }
        .padding(60)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                showContent = true
            }
        }
    }

    // MARK: - Logo

    private var logoView: some View {
        ZStack {
            // Outer rotating rings
            ForEach(0..<4) { i in
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [.glowPurple, .glowBlue, .glowCyan, .glowPink, .glowPurple],
                            center: .center
                        ),
                        lineWidth: 1.5
                    )
                    .frame(width: CGFloat(80 + i * 22), height: CGFloat(80 + i * 22))
                    .opacity(0.4 - CGFloat(i) * 0.09)
                    .rotationEffect(.degrees(phase * 360 * (i.isMultiple(of: 2) ? 1 : -1)))
            }

            // Inner glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.glowPurple.opacity(0.3), .clear],
                        center: .center,
                        startRadius: 15,
                        endRadius: 40
                    )
                )
                .frame(width: 80, height: 80)

            // Center icon
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 56, height: 56)

                Image(systemName: "sparkle.magnifyingglass")
                    .font(.system(size: 24, weight: .light))
                    .foregroundColor(.accentPrimary)
                    .symbolEffect(.pulse, options: .repeating)
                    .shadow(color: .glowPurple.opacity(0.6), radius: 10)
            }
            .shadow(color: .glowPurple.opacity(0.3), radius: 20)
        }
        .scaleEffect(showContent ? 1 : 0.8)
        .opacity(showContent ? 1 : 0)
        .animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.3), value: showContent)
    }

    // MARK: - App Name

    private var appNameView: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text("Polaris")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: ThemeManager.shared.isDarkMode
                            ? [.white, .glowCyan.opacity(0.8), .glowPurple]
                            : [Color(hex: "#1E1B4B"), Color(hex: "#3B82F6"), Color(hex: "#7C3AED")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: ThemeManager.shared.isDarkMode ? .glowBlue.opacity(0.4) : .clear, radius: ThemeManager.shared.isDarkMode ? 15 : 0)

            Text("v0.0.2")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.textTertiary)
                .padding(.bottom, 2)
        }
        .offset(y: showContent ? 0 : 10)
        .opacity(showContent ? 1 : 0)
        .animation(.easeOut(duration: 0.6).delay(0.5), value: showContent)
    }

    // MARK: - Tagline

    private var taglineView: some View {
        VStack(spacing: 6) {
            Text(l10n.appTagline)
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(.textSecondary)

            Text(l10n.appDescription)
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundColor(.textTertiary)
        }
        .offset(y: showContent ? 0 : 8)
        .opacity(showContent ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.7), value: showContent)
    }

    // MARK: - Action Section

    private var actionSection: some View {
        VStack(spacing: 20) {
            GlowButton(
                title: l10n.createPlan,
                systemImage: "plus.circle.fill",
                action: onCreatePlan,
                glowColor: .accentPrimary,
                isPrimary: true
            )

            Text(ThemeManager.shared.locale == .chinese ? "⌘N 快捷键或粘贴计划开始" : "⌘N or paste your plan to get started")
                .font(.caption)
                .foregroundColor(.textTertiary)
        }
        .offset(y: showContent ? 0 : 6)
        .opacity(showContent ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.9), value: showContent)
    }

    // MARK: - Keyboard Hints

    private var keyboardHints: some View {
        HStack(spacing: 24) {
            KeyHint(key: "⌘N", label: l10n.newPlan)
            KeyHint(key: "⌘,", label: l10n.settings)
            KeyHint(key: "⌘W", label: ThemeManager.shared.locale == .chinese ? "关闭窗口" : "Close Window")
        }
        .opacity(showContent ? 1 : 0)
        .animation(.easeOut(duration: 0.4).delay(1.1), value: showContent)
    }

    // MARK: - Continuous Animation

    private func startAnimation() {
        withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
            phase = 1.0
        }
    }
}

// MARK: - Key Hint Badge

struct KeyHint: View {
    var key: String
    var label: String

    var body: some View {
        HStack(spacing: 6) {
            Text(key)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(.textSecondary)
                .padding(.horizontal, 5)
                .padding(.vertical, 3)
                .background(
                    ThemeManager.shared.isDarkMode
                        ? Color.white.opacity(0.06)
                        : Color.black.opacity(0.06)
                )
                .cornerRadius(4)

            Text(label)
                .font(.caption2)
                .foregroundColor(.textTertiary)
        }
    }
}

// MARK: - Preview
#if DEBUG
struct WelcomeView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()
            WelcomeView(onCreatePlan: {})
        }
        .preferredColorScheme(.dark)
        .frame(width: 800, height: 600)
    }
}
#endif
