import SwiftUI

// MARK: - Plan Detail View
// Full plan detail page — header, timeline, phases, daily log

struct PlanDetailView: View {
    @ObservedObject var plan: PlanEntity
    @Environment(\.managedObjectContext) private var viewContext
    var onDelete: (() -> Void)?

    @State private var showTimeline = true
    @State private var showAIChat = false
    @State private var showEditSheet = false
    @State private var showDeleteConfirmation = false
    @State private var deleteConfirmName = ""
    @State private var refreshID = UUID()
    private var l10n: L10n { L10n() }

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
                        infoRow(label: l10n.currentDay, value: l10n.dayOfTotal(plan.currentDay, plan.totalDays))
                        infoRow(label: l10n.phases, value: l10n.phasesCompleted(plan.completedPhaseCount, plan.totalPhaseCount))
                        infoRow(label: l10n.daysRemaining, value: "\(plan.daysRemaining)")
                        if let currentPhase = plan.currentPhase {
                            infoRow(label: l10n.currentPhase, value: currentPhase.safeTitle, accent: true)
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
                        title: l10n.edit,
                        systemImage: "pencil",
                        action: {
                            HapticManager.lightTap()
                            showEditSheet = true
                        },
                        isPrimary: false
                    )

                    GlowIconButton(
                        systemImage: "trash",
                        action: {
                            HapticManager.mediumTap()
                            deleteConfirmName = ""
                            showDeleteConfirmation = true
                        },
                        color: .accentPink,
                        size: 30
                    )

                    GlowButton(
                        title: l10n.aiChatBtn,
                        systemImage: "sparkle",
                        action: { showAIChat = true },
                        isPrimary: false
                    )
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            PlanEditView(plan: plan)
        }
        .sheet(isPresented: $showAIChat) {
            AIChatView(plan: plan)
        }
        .sheet(isPresented: $showDeleteConfirmation) {
            deleteConfirmationSheet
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
                title: l10n.phases,
                subtitle: l10n.phasesDone(plan.completedPhaseCount, plan.totalPhaseCount),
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
            Text(l10n.noPhasesYet)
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

    // MARK: - Delete Confirmation

    private var deleteConfirmationSheet: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Label(l10n.deletePlan, systemImage: "trash")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.accentPink)
                Spacer()
                GlowIconButton(systemImage: "xmark.circle.fill", action: {
                    showDeleteConfirmation = false
                }, size: 28)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 12)

            NeonDivider()

            VStack(spacing: 20) {
                // Warning icon
                ZStack {
                    Circle()
                        .fill(Color.accentPink.opacity(0.12))
                        .frame(width: 56, height: 56)
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.title)
                        .foregroundColor(.accentPink)
                }
                .padding(.top, 16)

                // Warning text
                VStack(spacing: 8) {
                    Text(l10n.deletePlan)
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                    Text(l10n.deletePlanWarning)
                        .font(.callout)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                }

                // Plan name display
                Text(plan.safeName)
                    .font(.title3.weight(.bold))
                    .foregroundColor(.accentPrimary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .glass(cornerRadius: 8)

                // Confirm input
                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.typeNameToConfirm)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.textSecondary)

                    TextField(plan.safeName, text: $deleteConfirmName)
                        .textFieldStyle(.plain)
                        .font(.callout)
                        .foregroundColor(.textPrimary)
                        .padding(12)
                        .glass(cornerRadius: 8)
                }

                // Name mismatch warning
                if !deleteConfirmName.isEmpty && deleteConfirmName != plan.safeName {
                    HStack(spacing: 6) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(.accentPink)
                        Text(l10n.namesDoNotMatch)
                            .font(.caption)
                            .foregroundColor(.accentPink)
                    }
                }

                // Action buttons
                HStack(spacing: 12) {
                    GlowButton(
                        title: l10n.cancel,
                        action: {
                            showDeleteConfirmation = false
                        },
                        isPrimary: false
                    )

                    GlowButton(
                        title: l10n.confirmDelete,
                        systemImage: "trash",
                        action: {
                            deletePlan()
                        },
                        glowColor: .accentPink,
                        isPrimary: true
                    )
                    .disabled(deleteConfirmName != plan.safeName)
                    .opacity(deleteConfirmName == plan.safeName ? 1 : 0.4)
                }
                .padding(.top, 4)
            }
            .padding(24)
        }
        .frame(width: 420)
        .background(TechBackground())
    }

    // MARK: - Delete Plan

    private func deletePlan() {
        guard deleteConfirmName == plan.safeName else { return }

        // Delete all associated phases and logs (Cascade should handle this, but be explicit)
        for phase in plan.sortedPhases {
            viewContext.delete(phase)
        }
        if let logs = plan.dailyLogs as? Set<DailyLog> {
            for log in logs {
                viewContext.delete(log)
            }
        }

        // Delete the plan itself
        viewContext.delete(plan)
        try? viewContext.save()

        HapticManager.strongTap()
        showDeleteConfirmation = false
        onDelete?()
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
