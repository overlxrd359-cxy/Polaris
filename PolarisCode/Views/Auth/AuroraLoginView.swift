import SwiftUI

// MARK: - Aurora Login View
// Beautiful login screen with aurora borealis, meteors, and glass form

struct AuroraLoginView: View {
    @StateObject private var auth = AuthManager.shared
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var isRegistering = false
    @State private var shakeOffset: CGFloat = 0
    @State private var auroraPhase: CGFloat = 0

    var body: some View {
        ZStack {
            // Aurora background
            AuroraBackground(phase: auroraPhase)

            // Content
            HStack(spacing: 0) {
                // Left: Branding
                brandingPanel

                // Divider
                NeonDividerVertical()
                    .frame(height: 320)

                // Right: Login form
                loginFormPanel
            }
            .frame(maxWidth: 700, maxHeight: 460)
            .glass(cornerRadius: 24, borderOpacity: 0.1, shadowRadius: 30, padding: 0)
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.1), .glowCyan.opacity(0.2), .glowPurple.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: .glowPurple.opacity(0.15), radius: 40)
            .padding(40)
            .offset(x: shakeOffset)
        }
        .onAppear {
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                auroraPhase = 1.0
            }
            // Auto-fill if remembered
            if let savedUsername = UserDefaults.standard.string(forKey: "polaris.lastUsername") {
                username = savedUsername
            }
        }
    }

    // MARK: - Branding Panel (Left)

    private var brandingPanel: some View {
        VStack(spacing: 0) {
            Spacer()

            // Logo with aurora glow
            ZStack {
                ForEach(0..<3) { i in
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [.glowPurple.opacity(0.2), .clear],
                                center: .center,
                                startRadius: 5,
                                endRadius: 60
                            )
                        )
                        .frame(width: 120, height: 40)
                        .rotationEffect(.degrees(Double(i) * 120 + auroraPhase * 360))
                        .blur(radius: 8)
                }

                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 64, height: 64)

                    Image(systemName: "star.circle.fill")
                        .font(.system(size: 32, weight: .light))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.glowCyan, .glowPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: .glowCyan.opacity(0.5), radius: 12)
                }
            }
            .padding(.bottom, 24)

            // Name
            Text("Polaris")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .glowCyan, .glowPurple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .glowBlue.opacity(0.3), radius: 10)

            Text("v0.0.2")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.textTertiary)
                .padding(.bottom, 24)

            // Tagline
            VStack(spacing: 6) {
                Text("Navigate your journey")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.textSecondary)
                Text("AI-powered planning,\npersonal growth tracking.")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(.textTertiary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            // Feature dots
            HStack(spacing: 20) {
                FeatureDot(icon: "sparkle", text: "AI Planning")
                FeatureDot(icon: "chart.line.uptrend.xyaxis", text: "Progress")
                FeatureDot(icon: "lock.shield", text: "Secure")
            }
            .padding(.bottom, 24)
        }
        .frame(width: 300)
        .padding(32)
    }

    // MARK: - Login Form (Right)

    private var loginFormPanel: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(alignment: .leading, spacing: 4) {
                Text(isRegistering ? "Create Account" : "Welcome Back")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.textPrimary)

                Text(isRegistering ? "Start your journey with Polaris" : "Sign in to continue your journey")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 28)

            // Username
            VStack(alignment: .leading, spacing: 6) {
                Text("Username")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.textSecondary)
                HStack(spacing: 10) {
                    Image(systemName: "person")
                        .font(.callout)
                        .foregroundColor(.textTertiary)
                    TextField("Enter username", text: $username)
                        .textFieldStyle(.plain)
                        .font(.callout)
                        .foregroundColor(.textPrimary)
                }
                .padding(12)
                .glass(cornerRadius: 10, padding: 0)
            }
            .padding(.bottom, 16)

            // Password
            VStack(alignment: .leading, spacing: 6) {
                Text("Password")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.textSecondary)
                HStack(spacing: 10) {
                    Image(systemName: "lock")
                        .font(.callout)
                        .foregroundColor(.textTertiary)
                    SecureField("Enter password", text: $password)
                        .textFieldStyle(.plain)
                        .font(.callout)
                        .foregroundColor(.textPrimary)
                        .onSubmit { handleSubmit() }
                }
                .padding(12)
                .glass(cornerRadius: 10, padding: 0)
            }
            .padding(.bottom, 8)

            // Auto-login checkbox
            HStack {
                Toggle(isOn: $auth.autoLoginEnabled) {
                    Text("Remember me")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
                .toggleStyle(.checkbox)
                Spacer()
            }
            .padding(.bottom, 20)

            // Error
            if let error = auth.authError {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundColor(.accentPink)
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.accentPink)
                }
                .padding(10)
                .background(Color.accentPink.opacity(0.08))
                .cornerRadius(8)
                .padding(.bottom, 12)
            }

            // Buttons
            VStack(spacing: 10) {
                GlowButton(
                    title: isRegistering ? "Create Account" : "Sign In",
                    systemImage: "arrow.right",
                    action: { handleSubmit() },
                    glowColor: .accentPrimary,
                    isPrimary: true
                )

                Button(action: {
                    withAnimation(.spring(response: 0.4)) {
                        isRegistering.toggle()
                        auth.authError = nil
                    }
                }) {
                    Text(isRegistering ? "Already have an account? Sign in" : "No account? Create one")
                        .font(.caption)
                        .foregroundColor(.accentCyan)
                }
                .buttonStyle(.plain)
            }

            Spacer()
        }
        .frame(width: 300)
        .padding(32)
    }

    private func handleSubmit() {
        if isRegistering {
            _ = auth.register(username: username, password: password)
        } else {
            _ = auth.login(username: username, password: password)
        }
        if auth.isLoggedIn {
            HapticManager.strongTap()
        } else if auth.authError != nil {
            HapticManager.mediumTap()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                shakeOffset = 8
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    shakeOffset = -8
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    shakeOffset = 0
                }
            }
        }
    }
}

// MARK: - Feature Dot

struct FeatureDot: View {
    var icon: String
    var text: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.accentPrimary)
            Text(text)
                .font(.caption2)
                .foregroundColor(.textTertiary)
        }
    }
}

// MARK: - Aurora Background

struct AuroraBackground: View {
    var phase: CGFloat

    var body: some View {
        ZStack {
            // Deep dark base
            Color.themeBg
                .ignoresSafeArea()

            // Aurora waves
            Canvas { context, size in
                // Draw aurora ribbons
                let time = phase * .pi * 2

                for i in 0..<4 {
                    let baseY = size.height * (0.2 + CGFloat(i) * 0.18)
                    let opacity = 0.15 - CGFloat(i) * 0.03

                    var path = Path()
                    path.move(to: CGPoint(x: 0, y: baseY))

                    for x in stride(from: 0, through: size.width, by: 4) {
                        let progress = x / size.width
                        let wave1 = sin(progress * .pi * 3 + time + CGFloat(i) * 1.5) * 50
                        let wave2 = cos(progress * .pi * 2 - time * 0.7 + CGFloat(i)) * 35
                        let wave3 = sin(progress * .pi * 5 + time * 2) * 15
                        let y = baseY + wave1 + wave2 + wave3
                        path.addLine(to: CGPoint(x: x, y: y))
                    }

                    path.addLine(to: CGPoint(x: size.width, y: size.height))
                    path.addLine(to: CGPoint(x: 0, y: size.height))
                    path.closeSubpath()

                    let hue = (0.6 + CGFloat(i) * 0.1 + phase * 0.05).truncatingRemainder(dividingBy: 1)
                    context.fill(
                        path,
                        with: .color(Color(hue: hue, saturation: 0.8, brightness: 0.5).opacity(opacity))
                    )
                }

                // Meteors
                for i in 0..<8 {
                    let meteorPhase = (phase * 0.7 + Double(i) * 0.13).truncatingRemainder(dividingBy: 1)
                    let meteorX = size.width * 0.15 + CGFloat(meteorPhase) * size.width * 0.9
                    let meteorY = size.height * 0.05 + CGFloat(sin(meteorPhase * .pi * 3 + Double(i))) * size.height * 0.3
                    let meteorLength: CGFloat = 40 + CGFloat(i % 3) * 30

                    var meteor = Path()
                    meteor.move(to: CGPoint(x: meteorX, y: meteorY))
                    meteor.addLine(to: CGPoint(x: meteorX - meteorLength, y: meteorY + meteorLength * 0.5))
                    meteor.closeSubpath()

                    let meteorOpacity = max(0, sin(meteorPhase * .pi)) * 0.3
                    context.fill(
                        meteor,
                        with: .color(.white.opacity(meteorOpacity))
                    )

                    // Glow dot at head
                    context.fill(
                        Path(ellipseIn: CGRect(x: meteorX - 2, y: meteorY - 2, width: 4, height: 4)),
                        with: .color(.white.opacity(meteorOpacity * 2))
                    )
                }

                // Stars
                for i in 0..<50 {
                    let seed = Double(i) * 137.5
                    let starX = CGFloat((seed * 7.3).truncatingRemainder(dividingBy: 1)) * size.width
                    let starY = CGFloat((seed * 11.1).truncatingRemainder(dividingBy: 1)) * size.height
                    let twinkle = (sin(phase * .pi * 3 + Double(i) * 0.7) + 1) / 2
                    let starSize = 0.5 + twinkle * 1.5
                    let starOpacity = 0.2 + twinkle * 0.4

                    context.fill(
                        Path(ellipseIn: CGRect(x: starX, y: starY, width: starSize, height: starSize)),
                        with: .color(.white.opacity(starOpacity))
                    )
                }
            }
            .blur(radius: 0)

            // Vignette
            RadialGradient(
                colors: [.clear, .black.opacity(0.5)],
                center: .center,
                startRadius: 200,
                endRadius: 600
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Preview
#if DEBUG
struct AuroraLoginView_Previews: PreviewProvider {
    static var previews: some View {
        AuroraLoginView()
            .frame(width: 900, height: 600)
    }
}
#endif
