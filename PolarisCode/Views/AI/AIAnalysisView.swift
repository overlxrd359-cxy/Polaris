import SwiftUI

// MARK: - AI Analysis View
// Displays AI-parsed plan results with loading state and editable phases

struct AIAnalysisView: View {
    @Binding var parsedPlan: ParsedPlan?
    @Binding var planName: String
    var isLoading: Bool
    private var l10n: L10n { L10n() }

    var body: some View {
        VStack(spacing: 16) {
            // Section Header
            HStack {
                Image(systemName: "sparkle.magnifyingglass")
                    .foregroundColor(.accentPrimary)
                    .pulsingGlow(color: .accentPrimary, minRadius: 2, maxRadius: 8)
                Text(l10n.aiAnalysisTitle)
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
                if isLoading {
                    ProgressView()
                        .scaleEffect(0.7)
                }
            }

            if isLoading {
                loadingState
            } else if let plan = parsedPlan, !plan.phases.isEmpty {
                parsedResultView(plan)
            } else if !isLoading {
                emptyState
            }
        }
        .padding(20)
        .glass(cornerRadius: 16)
    }

    // MARK: - Loading State

    private var loadingState: some View {
        VStack(spacing: 20) {
            // Animated dots
            HStack(spacing: 8) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(Color.accentPrimary)
                        .frame(width: 8, height: 8)
                        .scaleEffect(loadingDotScale(index: i))
                        .animation(
                            .easeInOut(duration: 0.6).repeatForever(autoreverses: true).delay(Double(i) * 0.2),
                            value: loadingDotScale(index: i)
                        )
                }
            }

            Text(l10n.aiAnalyzing)
                .font(.callout)
                .foregroundColor(.textSecondary)

            Text(l10n.extractingPhases)
                .font(.caption)
                .foregroundColor(.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }

    @State private var dotAnimation = false
    private func loadingDotScale(index: Int) -> CGFloat {
        dotAnimation ? 1.3 : 0.7
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "text.badge.plus")
                .font(.system(size: 32))
                .foregroundColor(.textTertiary)
            Text(l10n.enterPlanPrompt)
                .font(.callout)
                .foregroundColor(.textTertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    // MARK: - Parsed Result

    private func parsedResultView(_ plan: ParsedPlan) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Overview
            HStack(spacing: 20) {
                StatBadge(icon: "calendar", label: l10n.duration, value: l10n.durationDays(plan.totalDays))
                StatBadge(icon: "square.stack.3d.up", label: l10n.phases, value: "\(plan.phases.count)")
                StatBadge(icon: "clock", label: l10n.estimatedEnd, value: estimatedEndDate(from: plan))
            }

            NeonDivider(opacity: 0.3)

            // Phase Cards
            VStack(spacing: 10) {
                ForEach(Array(plan.phases.enumerated()), id: \.element.id) { index, phase in
                    HStack(alignment: .top, spacing: 14) {
                        // Phase number badge
                        ZStack {
                            Circle()
                                .fill(Color.accentPrimary.opacity(0.2))
                                .frame(width: 32, height: 32)

                            Text("\(index + 1)")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.accentPrimary)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(phase.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.textPrimary)

                            Text(phase.description)
                                .font(.caption)
                                .foregroundColor(.textSecondary)
                                .lineLimit(2)

                            Text(l10n.dayRangeAI(phase.dayStart, phase.dayEnd))
                                .font(.caption2)
                                .foregroundColor(.textTertiary)
                        }

                        Spacer()

                        // Duration badge
                        Text(l10n.durationDays(phase.dayEnd - phase.dayStart + 1))
                            .font(.caption2.weight(.medium))
                            .foregroundColor(.accentCyan)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.accentCyan.opacity(0.1))
                            .cornerRadius(4)
                    }
                    .padding(12)
                    .subtleGlass(cornerRadius: 10)

                    if index < plan.phases.count - 1 {
                        // Connector line
                        HStack(spacing: 0) {
                            Spacer().frame(width: 30)
                            Rectangle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 2, height: 8)
                            Spacer()
                        }
                    }
                }
            }
        }
    }

    private func estimatedEndDate(from plan: ParsedPlan) -> String {
        let start = Date()
        guard let end = Calendar.current.date(byAdding: .day, value: plan.totalDays - 1, to: start) else {
            return "N/A"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: end)
    }
}

// MARK: - Stat Badge

private struct StatBadge: View {
    var icon: String
    var label: String
    var value: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.accentPrimary)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.textPrimary)
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.textTertiary)
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
struct AIAnalysisView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()
            ScrollView {
                AIAnalysisView(
                    parsedPlan: .constant(ParsedPlan(
                        name: "iOS Dev Roadmap",
                        phases: [
                            .init(title: "Swift Fundamentals", description: "Learn syntax, optionals, closures", dayStart: 1, dayEnd: 7),
                            .init(title: "SwiftUI Basics", description: "Views, modifiers, state management", dayStart: 8, dayEnd: 14),
                            .init(title: "Networking", description: "URLSession, async/await, API integration", dayStart: 15, dayEnd: 21),
                        ],
                        totalDays: 21
                    )),
                    planName: .constant("iOS Dev"),
                    isLoading: false
                )
                .padding(20)
            }
        }
        .preferredColorScheme(.dark)
    }
}
#endif
