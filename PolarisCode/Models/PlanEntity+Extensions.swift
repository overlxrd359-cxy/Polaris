import Foundation
import CoreData

// MARK: - PlanEntity Convenience Extensions

extension PlanEntity {

    // MARK: - Safe Unwrap Helpers

    var safeName: String { name ?? (L10n().locale == .chinese ? "未命名计划" : "Untitled Plan") }
    var safeID: UUID { id ?? UUID() }
    var safeStartDate: Date { startDate ?? Date() }
    var safeRawInput: String { rawInput ?? "" }

    // MARK: - Computed Properties

    /// Total number of days in the plan (from phases)
    var totalDays: Int {
        guard let phaseSet = phases as? Set<PlanPhase>, !phaseSet.isEmpty else { return 0 }
        return Int(phaseSet.map { $0.dayEnd }.max() ?? 0)
    }

    /// Current day number (based on start date and today)
    var currentDay: Int {
        let calendar = Calendar.current
        let start = safeStartDate
        let daysSinceStart = calendar.dateComponents([.day], from: start, to: Date()).day ?? 0
        return max(1, min(daysSinceStart + 1, totalDays))
    }

    /// Current phase based on the current day
    var currentPhase: PlanPhase? {
        guard let phaseSet = phases as? Set<PlanPhase> else { return nil }
        let day = currentDay
        return phaseSet.first { day >= $0.dayStart && day <= $0.dayEnd }
            ?? phaseSet.sorted { $0.sortOrder < $1.sortOrder }.last
    }

    /// Number of phases completed
    var completedPhaseCount: Int {
        guard let phaseSet = phases as? Set<PlanPhase> else { return 0 }
        return phaseSet.filter { $0.isCompleted }.count
    }

    /// Total number of phases
    var totalPhaseCount: Int {
        (phases as? Set<PlanPhase>)?.count ?? 0
    }

    /// Overall progress (0.0 to 1.0) — weighted average by phase duration
    var progressPercent: Double {
        guard totalDays > 0 else { return 0 }
        let allPhases = sortedPhases
        guard !allPhases.isEmpty else {
            // Fallback: simple day-based
            return min(1.0, Double(currentDay) / Double(totalDays))
        }

        // Weighted average: each phase contributes (phaseProgress * phase.durationDays / totalDays)
        var total: Double = 0
        for phase in allPhases {
            let weight = Double(phase.durationDays) / Double(self.totalDays)
            total += phase.phaseProgress * weight
        }
        return min(1.0, total)
    }

    /// Whether ANY phase has per-phase progress (not just binary complete/incomplete)
    var hasGranularProgress: Bool {
        sortedPhases.contains { $0.progressPercent > 0 && $0.progressPercent < 1.0 }
    }

    /// Sorted phases array
    var sortedPhases: [PlanPhase] {
        guard let phaseSet = phases as? Set<PlanPhase> else { return [] }
        return phaseSet.sorted { $0.sortOrder < $1.sortOrder }
    }

    /// Recent daily logs (last 7 days), newest first
    var recentLogs: [DailyLog] {
        guard let logSet = dailyLogs as? Set<DailyLog> else { return [] }
        return logSet.sorted { ($0.date ?? Date()) > ($1.date ?? Date()) }
    }

    /// Today's log, if it exists
    var todayLog: DailyLog? {
        guard let logSet = dailyLogs as? Set<DailyLog> else { return nil }
        let today = Calendar.current.startOfDay(for: Date())
        return logSet.first { log in
            guard let logDate = log.date else { return false }
            return Calendar.current.isDate(logDate, inSameDayAs: today)
        }
    }

    // MARK: - Helpers

    /// Days remaining in the plan
    var daysRemaining: Int {
        max(0, totalDays - currentDay)
    }

    /// Whether the plan is fully complete
    var isComplete: Bool {
        progressPercent >= 1.0
    }

    /// Formatted date range string
    var dateRangeString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        let start = safeStartDate
        let startStr = formatter.string(from: start)

        if let end = endDate {
            return "\(startStr) — \(formatter.string(from: end))"
        }
        if totalDays > 0,
           let calculatedEnd = Calendar.current.date(byAdding: .day, value: totalDays - 1, to: start) {
            return "\(startStr) — \(formatter.string(from: calculatedEnd))"
        }
        return startStr
    }

    // MARK: - Static Factory

    /// Create a new PlanEntity in the given context
    static func create(
        name: String,
        rawInput: String,
        startDate: Date = Date(),
        in context: NSManagedObjectContext
    ) -> PlanEntity {
        let plan = PlanEntity(context: context)
        plan.id = UUID()
        plan.name = name
        plan.rawInput = rawInput
        plan.startDate = Calendar.current.startOfDay(for: startDate)
        plan.createdAt = Date()
        return plan
    }
}
