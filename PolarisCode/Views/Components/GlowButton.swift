import SwiftUI

// MARK: - Glow Button
// A button with pulsing glow and glass styling

struct GlowButton: View {
    var title: String
    var systemImage: String?
    var action: () -> Void
    var glowColor: Color = .accentPrimary
    var isPrimary: Bool = true

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.body.weight(.medium))
                }
                Text(title)
                    .font(.body.weight(.medium))
            }
            .foregroundColor(isPrimary ? .white : .textPrimary)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background {
                if isPrimary {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(glowColor.opacity(isHovering ? 0.9 : 0.8))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(glowColor, lineWidth: 1)
                        }
                } else {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(
                                    ThemeManager.shared.isDarkMode
                                        ? Color.white.opacity(isHovering ? 0.2 : 0.1)
                                        : Color.black.opacity(isHovering ? 0.15 : 0.08),
                                    lineWidth: 1
                                )
                        }
                }
            }
            .shadow(
                color: isPrimary ? glowColor.opacity(isHovering ? 0.5 : 0.2) : Color.clear,
                radius: isHovering ? 12 : 4,
                x: 0,
                y: 0
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.2)) {
                isHovering = hovering
            }
        }
    }
}

// MARK: - Icon Button (small, icon-only)
struct GlowIconButton: View {
    var systemImage: String
    var action: () -> Void
    var color: Color = .accentPrimary
    var size: CGFloat = 32

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.medium))
                .foregroundColor(isHovering ? color : .textSecondary)
                .frame(width: size, height: size)
                .background {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(color.opacity(isHovering ? 0.15 : 0))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(color.opacity(isHovering ? 0.3 : 0), lineWidth: 1)
                        }
                }
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.2)) {
                isHovering = hovering
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
struct GlowButton_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()

            HStack(spacing: 20) {
                GlowButton(title: "Create Plan", systemImage: "plus", action: {})
                GlowButton(title: "Settings", systemImage: "gear", action: {}, isPrimary: false)
                GlowIconButton(systemImage: "ellipsis.circle", action: {})
            }
        }
        .preferredColorScheme(.dark)
    }
}
#endif
