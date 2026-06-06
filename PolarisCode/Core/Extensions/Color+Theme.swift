import SwiftUI

// MARK: - Polaris Adaptive Theme Colors

extension Color {

    // MARK: - Background
    static var themeBg: Color {
        ThemeManager.shared.isDarkMode
            ? Color(hex: "#0A0A0C")
            : Color(hex: "#F0F2F5")     // Warm light gray
    }
    static var themeBgAlt: Color {
        ThemeManager.shared.isDarkMode
            ? Color(hex: "#111115")
            : Color(hex: "#E4E7EC")
    }
    static var themeSurface: Color {
        ThemeManager.shared.isDarkMode
            ? Color(hex: "#1A1A20")
            : Color(hex: "#FFFFFF")     // Pure white cards
    }

    // MARK: - Glass
    static var glassBg: Color {
        ThemeManager.shared.isDarkMode
            ? Color.white.opacity(0.05)
            : Color.white.opacity(0.85)
    }
    static var glassBorder: Color {
        ThemeManager.shared.isDarkMode
            ? Color.white.opacity(0.08)
            : Color(hex: "#D1D5DB").opacity(0.5)
    }

    // MARK: - Accent
    static let accentPrimary = Color(hex: "#5B4CC4")     // Slightly deeper purple for light visibility
    static let accentBlue = Color(hex: "#3B7DD8")
    static let accentCyan = Color(hex: "#0090B0")        // Darker cyan
    static let accentPink = Color(hex: "#D6335A")        // Darker pink
    static let accentGreen = Color(hex: "#00A845")

    // MARK: - Glow
    static let glowPurple = Color(hex: "#7B4DE8")
    static let glowBlue = Color(hex: "#4488E8")
    static let glowCyan = Color(hex: "#059CB8")
    static let glowPink = Color(hex: "#E04078")

    // MARK: - Text
    static var textPrimary: Color {
        ThemeManager.shared.isDarkMode
            ? Color.white.opacity(0.92)
            : Color(hex: "#0F172A")     // Near-black, high contrast
    }
    static var textSecondary: Color {
        ThemeManager.shared.isDarkMode
            ? Color.white.opacity(0.60)
            : Color(hex: "#334155")     // Slate-700 — dark and readable
    }
    static var textTertiary: Color {
        ThemeManager.shared.isDarkMode
            ? Color.white.opacity(0.35)
            : Color(hex: "#64748B")     // Slate-500 — medium contrast
    }

    // MARK: - Semantic
    static let statusCompleted = Color(hex: "#059669")
    static let statusInProgress = Color(hex: "#D97706")
    static var statusPending: Color {
        ThemeManager.shared.isDarkMode
            ? Color.white.opacity(0.20)
            : Color(hex: "#CBD5E1")     // Visible light gray
    }

}

// MARK: - Hex Initializer
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
