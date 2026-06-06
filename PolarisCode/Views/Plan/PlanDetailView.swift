import SwiftUI

// MARK: - Plan Detail View
// Full plan detail page — header, timeline, phases, daily log

struct PlanDetailView: View {
    @ObservedObject var plan: PlanEntity
    @Environment(\.managedObjectContext) private var viewContext

    @State private var showTimeline = true
    @State private var showAIChat = false
    @State private var refreshID = UUID()

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header card
                headerSection
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                // Timeline (collapsible)
                if showTimeline && !plan.sortedPhases.isEmpty {
                    timelineSection
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                }

                // Phase list + Daily log (side by side on wide, stacked on narrow)
                mainContent
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 40)
            }
        }
        .background(TechBackground())
        .id(refreshID)
    }

    // MARK: - Header

    private var headerSection: some View {
        GlassCardWithHeader(
            title: plan.safeName,
            subtitle: plan.dateRangeString,
            systemImage: "calendar.badge.clock",
            glowColor: .accentPrimary
        ) {
            VStack(spacing: 16) {
                // Progress
                HStack(spacing: 24) {
                    ProgressRing(progress: plan.progressPercent, size: 100, showPercentage: true)

                    VStack(alignment: .leading, spacing: 8) {
                        infoRow(label: "Current Day", value: "Day \(plan.currentDay) of \(plan.totalDays)")
                        infoRow(label: "Phases", value: "\(plan.completedPhaseCount)/\(plan.totalPhaseCount) completed")
                        infoRow(label: "Days Remaining", value: "\(plan.daysRemaining)")
                        if let currentPhase = plan.currentPhase {
                            infoRow(label: "Current Phase", value: currentPhase.safeTitle, accent: true)
                        }
                    }
                }

                // Progress bar
                NeonDivider(opacity: 0.3)

                HStack {
                    GlowIconButton(
                        systemImage: showTimeline ? "rectangle.compress.vertical" : "rectangle.expand.vertical",
                        action: {
                            withAnimation(.spring(response: 0.4)) {
                                showTimeline.toggle()
                            }
                        },
                        size: 30
                    )

                    Spacer()

                    GlowButton(
                        title: "AI Chat",
                        systemImage: "sparkle",
                        action: { showAIChat = true },
                        isPrimary: false
                    )
                }
            }
        }
        .sheet(isPresented: $showAIChat) {
            AIChatView(plan: plan)
        }
    }

    // MARK: - Timeline Section

    private var timelineSection: some View {
        PlanTimelineView(
            phases: plan.sortedPhases,
            currentDay: plan.currentDay,
            totalDays: plan.totalDays
        )
        .padding(16)
        .glass(cornerRadius: 16)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    // MARK: - Main Content

    private var mainContent: some View {
        HStack(alignment: .top, spacing: 16) {
            // Phase cards
            phaseListSection

            // Daily log
            dailyLogSection
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Phase List

    private var phaseListSection: some View {
        VStack(spacing: 0) {
            GlassCardWithHeader(
                title: "Phases",
                subtitle: "\(plan.completedPhaseCount)/\(plan.totalPhaseCount) done",
                systemImage: "list.bullet.indent"
            ) {
                VStack(spacing: 0) {
                    if plan.sortedPhases.isEmpty {
                        emptyPhasesView
                    } else {
                        ForEach(Array(plan.sortedPhases.enumerated()), id: \.element.id) { index, phase in
                            PlanPhaseCard(
                                phase: phase,
                                isLast: index == plan.sortedPhases.count - 1,
                                currentDay: plan.currentDay,
                                onToggleComplete: {
                                    phase.toggleCompletion()
                                    plan.objectWillChange.send()
                                    saveContext()
                                    refreshID = UUID()
                                }
                            )
                        }
                    }
                }
            }
        }
        .frame(minWidth: 300, idealWidth: 400)
    }

    // MARK: - Daily Log

    private var dailyLogSection: some View {
        DailyLogView(plan: plan, onSave: {
            refreshID = UUID()
        })
        .frame(minWidth: 280, idealWidth: 340)
    }

    // MARK: - Empty Phases

    private var emptyPhasesView: some View {
        VStack(spacing: 10) {
            Image(systemName: "square.stack.3d.up.slash")
                .font(.title2)
                .foregroundColor(.textTertiary)
            Text("No phases yet")
                .font(.callout)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }

    // MARK: - Helper Views

    private func infoRow(label: String, value: String, accent: Bool = false) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundColor(.textTertiary)
                .frame(width: 80, alignment: .leading)
            Text(value)
                .font(.callout.weight(.medium))
                .foregroundColor(accent ? .accentPrimary : .textPrimary)
        }
    }

    // MARK: - Actions

    private func saveContext() {
        try? viewContext.save()
    }
}

// MARK: - Preview
#if DEBUG
struct PlanDetailView_Previews: PreviewProvider {
    static var previews: some View {
        PlanDetailView(plan: previewPlan())
    }

    static func previewPlan() -> PlanEntity {
        let ctx = PersistenceController.preview.viewContext
        let req = NSFetchRequest<PlanEntity>(entityName: "PlanEntity")
        return (try? ctx.fetch(req).first) ?? PlanEntity(context: ctx)
    }
}
#endif
