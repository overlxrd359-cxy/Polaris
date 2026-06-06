import Foundation

// MARK: - Plan Parser Service
// Text preprocessing helper — cleans and prepares raw plan text for AI parsing

struct PlanParserService {

    /// Preprocess raw plan text before sending to AI
    static func preprocess(_ text: String) -> String {
        var processed = text
            .trimmingCharacters(in: .whitespacesAndNewlines)

        // Remove excessive blank lines (keep max 1)
        while processed.contains("\n\n\n") {
            processed = processed.replacingOccurrences(of: "\n\n\n", with: "\n\n")
        }

        // Normalize bullet points
        processed = processed.replacingOccurrences(of: "\n•", with: "\n-")
        processed = processed.replacingOccurrences(of: "\n·", with: "\n-")
        processed = processed.replacingOccurrences(of: "\n✦", with: "\n-")

        // Remove markdown headers that might confuse AI
        processed = processed.replacingOccurrences(of: "^#+\\s*", with: "", options: .regularExpression)

        return processed
    }

    /// Extract potential time references from text (informational only)
    static func extractTimeHints(_ text: String) -> [String] {
        let patterns = [
            // "Week X" or "Week X-Y"
            #"Week\s+\d+(\s*[-–—to]+\s*\d+)?"#,
            // "Day X" or "Day X-Y"
            #"Day\s+\d+(\s*[-–—to]+\s*\d+)?"#,
            // "X weeks" or "X days"
            #"\d+\s*(weeks?|days?|months?)"#,
            // "Month X"
            #"Month\s+\d+"#,
        ]

        var hints: [String] = []
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                let matches = regex.matches(in: text, range: NSRange(text.startIndex..., in: text))
                hints.append(contentsOf: matches.compactMap {
                    Range($0.range, in: text).map { String(text[$0]) }
                })
            }
        }
        return hints
    }

    /// Estimate character count quality for AI parsing
    static func qualityAssessment(_ text: String) -> QualityLevel {
        let count = text.trimmingCharacters(in: .whitespacesAndNewlines).count
        let hints = extractTimeHints(text)

        switch (count, hints.count) {
        case (0..<50, _):
            return .poor
        case (50..<200, 0..<2):
            return .fair
        case (200..<500, _), (50..<200, 2...):
            return .good
        case (500..., _):
            return .excellent
        default:
            return .fair
        }
    }

    enum QualityLevel: String {
        case poor = "Poor"
        case fair = "Fair"
        case good = "Good"
        case excellent = "Excellent"

        var description: String {
            switch self {
            case .poor: return "Plan is too short. Add more detail for better results."
            case .fair: return "Plan could use more detail for precise phase detection."
            case .good: return "Good detail level. AI should parse this well."
            case .excellent: return "Excellent detail. AI will create a precise plan."
            }
        }

        var color: String {
            switch self {
            case .poor: return "accentPink"
            case .fair: return "statusInProgress"
            case .good: return "accentPrimary"
            case .excellent: return "statusCompleted"
            }
        }
    }
}
