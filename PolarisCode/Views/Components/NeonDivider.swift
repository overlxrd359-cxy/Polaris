import SwiftUI

// MARK: - Neon Divider
// A glowing divider line with subtle RGB gradient

struct NeonDivider: View {
    var height: CGFloat = 1
    var glowRadius: CGFloat = 3
    var opacity: CGFloat = 0.4

    private var dividerColor: Color {
        ThemeManager.shared.isDarkMode ? .white : .black
    }

    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        dividerColor.opacity(0),
                        dividerColor.opacity(opacity),
                        Color.accentCyan.opacity(opacity * 0.8),
                        Color.accentPrimary.opacity(opacity * 0.6),
                        dividerColor.opacity(opacity),
                        dividerColor.opacity(0),
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: height)
            .shadow(
                color: Color.accentCyan.opacity(ThemeManager.shared.isDarkMode ? 0.3 : 0.15),
                radius: glowRadius,
                x: 0,
                y: 0
            )
    }
}

// MARK: - Vertical Neon Divider
struct NeonDividerVertical: View {
    var width: CGFloat = 1
    var glowRadius: CGFloat = 3
    var opacity: CGFloat = 0.4

    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0),
                        Color.white.opacity(opacity),
                        Color.accentPrimary.opacity(opacity * 0.6),
                        Color.white.opacity(opacity),
                        Color.white.opacity(0),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: width)
            .shadow(
                color: Color.accentPrimary.opacity(0.3),
                radius: glowRadius,
                x: 0,
                y: 0
            )
    }
}

// MARK: - Preview
#if DEBUG
struct NeonDivider_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.themeBg

            VStack(spacing: 40) {
                NeonDivider()
                    .frame(width: 300)

                HStack(spacing: 40) {
                    NeonDividerVertical()
                        .frame(height: 100)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
#endif
