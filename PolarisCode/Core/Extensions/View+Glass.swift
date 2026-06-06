import SwiftUI

// MARK: - Glass Morphism View Modifier

struct GlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 16
    var borderOpacity: CGFloat = 0.08
    var shadowRadius: CGFloat = 20
    var padding: CGFloat = 0

    @StateObject private var theme = ThemeManager.shared

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                (theme.isDarkMode ? Color.white : Color.black).opacity(borderOpacity),
                                (theme.isDarkMode ? Color.white : Color.black).opacity(borderOpacity * 0.3),
                                Color.accentCyan.opacity(borderOpacity * 0.3),
                                (theme.isDarkMode ? Color.white : Color.black).opacity(borderOpacity),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.5
                    )
            }
            .shadow(
                color: theme.isDarkMode ? Color.black.opacity(0.4) : Color.black.opacity(0.08),
                radius: shadowRadius,
                x: 0,
                y: 8
            )
    }
}

// MARK: - Subtle Glass Variant

struct SubtleGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 12
    @StateObject private var theme = ThemeManager.shared

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial.opacity(0.6))
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        (theme.isDarkMode ? Color.white : Color.black).opacity(0.05),
                        lineWidth: 0.5
                    )
            }
    }
}

// MARK: - View Extensions

extension View {
    func glass(cornerRadius: CGFloat = 16, borderOpacity: CGFloat = 0.08, shadowRadius: CGFloat = 20, padding: CGFloat = 0) -> some View {
        modifier(GlassModifier(cornerRadius: cornerRadius, borderOpacity: borderOpacity, shadowRadius: shadowRadius, padding: padding))
    }

    func subtleGlass(cornerRadius: CGFloat = 12) -> some View {
        modifier(SubtleGlassModifier(cornerRadius: cornerRadius))
    }
}
