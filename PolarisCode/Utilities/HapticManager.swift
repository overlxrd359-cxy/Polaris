import AppKit

// MARK: - Haptic Feedback Manager

enum HapticManager {

    /// Light tap — subtle button press
    static func lightTap() {
        NSHapticFeedbackManager.defaultPerformer.perform(
            .alignment,
            performanceTime: .now
        )
    }

    /// Medium tap — selection change
    static func mediumTap() {
        NSHapticFeedbackManager.defaultPerformer.perform(
            .levelChange,
            performanceTime: .now
        )
    }

    /// Strong tap — significant action (save, delete, complete)
    static func strongTap() {
        NSHapticFeedbackManager.defaultPerformer.perform(
            .alignment,
            performanceTime: .now
        )
        // Double-tap for stronger feel
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            NSHapticFeedbackManager.defaultPerformer.perform(
                .levelChange,
                performanceTime: .now
            )
        }
    }
}
