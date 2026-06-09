import SwiftUI

// MARK: - Daily Log View
// Input today's accomplishments and track daily progress

struct DailyLogView: View {
    @ObservedObject var plan: PlanEntity
    var onSave: (() -> Void)?

    @State private var logText: String = ""
    @State private var isComplete: Bool = false
    @State private var showConfirmation = false
    @FocusState private var isFocused: Bool

    private let context = PersistenceController.shared.viewContext
    private var l10n: L10n { L10n() }

    var body: some View {
        GlassCardWithHeader(
            title: l10n.todayLog,
            subtitle: "\(l10n.dayOfTotal(plan.currentDay, plan.totalDays)) · \(Date().formatted(date: .abbreviated, time: .omitted))",
            systemImage: "pencil.and.list.clipboard"
        ) {
            VStack(spacing: 12) {
                // Existing today log
                if let todayLog = plan.todayLog {
                    existingLogView(todayLog)
                } else {
                    newLogInput
                }

                // Quick stats
                if !plan.sortedPhases.isEmpty {
                    NeonDivider(opacity: 0.3)
                    quickStats
                }
            }
        }
    }

    // MARK: - Existing Log

    private func existingLogView(_ log: DailyLog) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: log.isComplete ? "checkmark.circle.fill" : "circle.dotted")
                    .foregroundColor(log.isComplete ? .statusCompleted : .statusInProgress)
                Text(log.summary ?? l10n.noSummary)
                    .font(.callout)
                    .foregroundColor(.textPrimary)
                Spacer()
            }

            if log.hasAIAnalysis {
                HStack(spacing: 6) {
                    Image(systemName: "sparkle")
                        .font(.caption)
                        .foregroundColor(.accentPrimary)
                    Text(log.aiNotes ?? "")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                        .lineLimit(3)
                }
                .padding(10)
                .subtleGlass(cornerRadius: 8)
            }
        }
    }

    // MARK: - New Log Input

    private var newLogInput: some View {
        VStack(spacing: 10) {
            TextEditor(text: $logText)
                .font(.callout)
                .foregroundColor(.textPrimary)
                .scrollContentBackground(.hidden)
                .frame(height: 80)
                .padding(8)
                .background(Color.white.opacity(0.03))
                .cornerRadius(8)
                .focused($isFocused)
                .overlay {
                    if logText.isEmpty && !isFocused {
                        Text(l10n.whatAccomplished)
                            .font(.callout)
                            .foregroundColor(.textTertiary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .allowsHitTesting(false)
                    }
                }

            HStack {
                Toggle(isOn: $isComplete) {
                    Text(l10n.markDayComplete)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
                .toggleStyle(.checkbox)

                Spacer()

                GlowButton(title: l10n.saveLog, systemImage: "square.and.arrow.down", action: {
                    saveLog()
                }, glowColor: .accentPrimary)
                .disabled(logText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    // MARK: - Quick Stats

    private var quickStats: some View {
        HStack(spacing: 20) {
            StatItem(icon: "flag.checkered", value: "\(plan.completedPhaseCount)/\(plan.totalPhaseCount)", label: l10n.phases)
            StatItem(icon: "calendar", value: "\(plan.currentDay)/\(plan.totalDays)", label: l10n.days)
            StatItem(icon: "chart.line.uptrend.xyaxis", value: "\(Int(plan.progressPercent * 100))%", label: l10n.progress)
            StatItem(icon: "clock", value: "\(plan.daysRemaining)", label: l10n.daysRemaining)
        }
    }

    @State private var isAnalyzing = false
    @State private var aiFeedback: String?

    // MARK: - Save

    private func saveLog() {
        let summary = logText.trimmingCharacters(in: .whitespacesAndNewlines)
        _ = DailyLog.createToday(
            summary: summary,
            isComplete: isComplete,
            for: plan,
            in: context
        )
        try? context.save()
        logText = ""
        isComplete = false

        withAnimation {
            showConfirmation = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { showConfirmation = false }
        }
        onSave?()

        // Notify observers to refresh UI
        plan.objectWillChange.send()

        // Auto-advance with AI if enabled
        if AIConfigManager.shared.config.autoAdvanceProgress,
           !AIConfigManager.shared.config.activeKey.isEmpty {
            Task {
                await analyzeAndAdvance(summary: summary)
            }
        } else {
            // Manual progress: simple day-based fallback
            applySimpleProgress()
        }
    }

    /// AI analyzes the daily log and updates per-phase progress
    private func analyzeAndAdvance(summary: String) async {
        isAnalyzing = true
        defer { isAnalyzing = false }

        let config = AIConfigManager.shared.config
        let service = AIServiceFactory.create(
            provider: config.activeProvider,
            apiKey: config.activeKey,
            model: config.activeModel,
            baseURL: config.activeBaseURL.isEmpty ? nil : config.activeBaseURL
        )

        let ctx = AIChatContext(
            planName: plan.safeName,
            currentDay: plan.currentDay,
            totalDays: plan.totalDays,
            currentPhase: plan.currentPhase?.safeTitle,
            progressPercent: plan.progressPercent,
            recentLogs: plan.recentLogs.compactMap { $0.summary }
        )

        let phaseInfos = plan.sortedPhases.enumerated().map { (i, phase) in
            PhaseProgressInfo(
                index: i,
                title: phase.safeTitle,
                description: phase.safeDescription,
                dayStart: Int(phase.dayStart),
                dayEnd: Int(phase.dayEnd),
                currentProgress: phase.phaseProgress,
                isActive: phase.isActive
            )
        }

        do {
            let result = try await service.analyzeDailyProgress(
                todaySummary: summary,
                phases: phaseInfos,
                context: ctx
            )

            // Apply AI's progress updates
            let sortedPhases = plan.sortedPhases
            for update in result.phaseUpdates {
                guard update.phaseIndex >= 0,
                      update.phaseIndex < sortedPhases.count else { continue }
                let phase = sortedPhases[update.phaseIndex]
                phase.phaseProgress = update.newProgress
            }

            // Save AI feedback to today's log
            if let todayLog = plan.todayLog {
                todayLog.aiNotes = result.feedback
            }

            try? context.save()
            aiFeedback = result.feedback
            plan.objectWillChange.send()
            HapticManager.mediumTap()
        } catch {
            // Fallback: simple progress
            applySimpleProgress()
        }
    }

    /// Simple day-based progress (no AI)
    private func applySimpleProgress() {
        guard let current = plan.currentPhase, !current.isCompleted else { return }
        let elapsed = plan.currentDay - Int(current.dayStart)
        let duration = Int(current.dayEnd - current.dayStart + 1)
        guard duration > 0 else { return }
        let simpleProgress = min(0.99, Double(elapsed) / Double(duration))
        current.phaseProgress = max(current.phaseProgress, simpleProgress)
        current.plan?.objectWillChange.send()
        try? context.save()
    }
}

// MARK: - Stat Item

private struct StatItem: View {
    var icon: String
    var value: String
    var label: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(.accentPrimary)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.caption.weight(.bold))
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
struct DailyLogView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()
            DailyLogView(plan: previewPlan())
                .frame(width: 450)
                .padding(20)
        }
        .preferredColorScheme(.dark)
    }

    static func previewPlan() -> PlanEntity {
        let ctx = PersistenceController.preview.viewContext
        let req = NSFetchRequest<PlanEntity>(entityName: "PlanEntity")
        return (try? ctx.fetch(req).first) ?? PlanEntity(context: ctx)
    }
}
#endif
