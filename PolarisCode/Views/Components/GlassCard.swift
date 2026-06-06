import SwiftUI

// MARK: - Glass Card
// Reusable glass-morphism card with optional glow border

struct GlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 16
    var glowBorder: Bool = false
    var padding: CGFloat = 16
    @ViewBuilder let content: () -> Content

    var body: some View {
        Group {
            if glowBorder {
                content()
                    .padding(padding)
                    .glass(cornerRadius: cornerRadius)
                    .flowingBorder(cornerRadius: cornerRadius, lineWidth: 1)
            } else {
                content()
                    .padding(padding)
                    .glass(cornerRadius: cornerRadius)
            }
        }
    }
}

// MARK: - Glass Card with Header
struct GlassCardWithHeader<Content: View>: View {
    var title: String
    var subtitle: String?
    var systemImage: String?
    var glowColor: Color? = nil
    var cornerRadius: CGFloat = 16
    var padding: CGFloat = 0
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack(spacing: 10) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.title3)
                        .foregroundColor(glowColor ?? .accentPrimary)
                        .pulsingGlow(color: glowColor ?? .accentPrimary, minRadius: 3, maxRadius: 10)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)

                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, padding > 0 ? padding + 4 : 20)
            .padding(.top, padding > 0 ? padding + 4 : 16)
            .padding(.bottom, 12)

            NeonDivider()
                .padding(.horizontal, padding > 0 ? padding + 4 : 20)

            // Content
            content()
                .padding(padding > 0 ? padding + 4 : 20)
        }
        .glass(cornerRadius: cornerRadius, padding: 0)
    }
}

// MARK: - Preview
#if DEBUG
struct GlassCard_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()

            VStack(spacing: 20) {
                GlassCard {
                    Text("Simple Glass Card")
                        .foregroundColor(.textPrimary)
                }

                GlassCard(glowBorder: true) {
                    Text("Glow Border Card")
                        .foregroundColor(.textPrimary)
                }

                GlassCardWithHeader(
                    title: "Plan Progress",
                    subtitle: "Updated 2 hours ago",
                    systemImage: "chart.line.uptrend.xyaxis"
                ) {
                    Text("Content goes here")
                        .foregroundColor(.textSecondary)
                }
            }
            .padding(40)
        }
        .preferredColorScheme(.dark)
    }
}
#endif
