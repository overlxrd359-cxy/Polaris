import Foundation
import CoreData

// MARK: - DailyLog Convenience Extensions

extension DailyLog {

    // MARK: - Computed Properties

    /// Formatted date string
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date ?? Date())
    }

    /// Relative date description (e.g., "Today", "Yesterday", "3 days ago")
    var relativeDate: String {
        let logDate = date ?? Date()
        let calendar = Calendar.current
        if calendar.isDateInToday(logDate) {
            return "Today"
        } else if calendar.isDateInYesterday(logDate) {
            return "Yesterday"
        } else {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .full
            return formatter.localizedString(for: logDate, relativeTo: Date())
        }
    }

    /// Day number relative to the plan start
    var dayNumber: Int {
        guard let plan = plan, let logDate = date else { return 0 }
        let calendar = Calendar.current
        let start = plan.startDate ?? Date()
        let days = calendar.dateComponents([.day], from: start, to: logDate).day ?? 0
        return days + 1
    }

    /// Whether this log has AI-generated notes
    var hasAIAnalysis: Bool {
        guard let notes = aiNotes, !notes.isEmpty else { return false }
        return true
    }

    // MARK: - Static Factory

    /// Create a new daily log for today
    static func createToday(
        summary: String,
        isComplete: Bool = false,
        for plan: PlanEntity,
        in context: NSManagedObjectContext
    ) -> DailyLog {
        let log = DailyLog(context: context)
        log.id = UUID()
        log.date = Date()
        log.summary = summary
        log.isComplete = isComplete
        log.plan = plan
        return log
    }
}
