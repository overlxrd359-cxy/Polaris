import Foundation

// MARK: - PlanPhase Convenience Extensions

extension PlanPhase {

    // MARK: - Safe Unwrap Helpers

    private var l10n: L10n { L10n() }
    var safeTitle: String { title ?? (L10n().locale == .chinese ? "未命名阶段" : "Untitled Phase") }
    var safeDescription: String { desc ?? "" }

    // MARK: - Progress

    /// Per-phase progress 0.0–1.0 (independent of isCompleted)
    var phaseProgress: Double {
        get { progressPercent }
        set {
            progressPercent = min(1.0, max(0.0, newValue))
            // Auto-mark complete when reaching 100%
            if progressPercent >= 1.0 {
                isCompleted = true
            }
        }
    }

    /// Duration in days of this phase
    var durationDays: Int {
        Int(dayEnd - dayStart + 1)
    }

    /// Weight of this phase in overall plan progress (proportional to duration)
    var weightInPlan: Double {
        guard let plan = plan else { return 0 }
        let total = Double(plan.totalDays)
        guard total > 0 else { return 0 }
        return Double(durationDays) / total
    }

    /// Formatted day range string (e.g., "Day 1–7")
    var dayRangeString: String {
        let l = L10n()
        return l.dayRangeAI(Int(dayStart), Int(dayEnd))
    }

    /// Whether this phase is currently active
    var isActive: Bool {
        guard let plan = plan else { return false }
        let currentDay = plan.currentDay
        return currentDay >= dayStart && currentDay <= dayEnd && !isCompleted
    }

    /// Whether this phase is in the future
    var isUpcoming: Bool {
        guard let plan = plan else { return false }
        return plan.currentDay < dayStart
    }

    /// Status enum for UI rendering
    enum PhaseStatus {
        case completed
        case active
        case upcoming
    }

    var status: PhaseStatus {
        if isCompleted { return .completed }
        if isActive { return .active }
        return .upcoming
    }

    // MARK: - Helpers

    /// Toggle completion
    func toggleCompletion() {
        if isCompleted {
            isCompleted = false
            progressPercent = 0.9 // nearly done but not complete
        } else {
            markComplete()
        }
    }

    /// Mark phase as complete (100%)
    func markComplete() {
        isCompleted = true
        progressPercent = 1.0
    }
}
