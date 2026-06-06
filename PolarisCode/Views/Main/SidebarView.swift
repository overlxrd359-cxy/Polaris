import SwiftUI
import CoreData

// MARK: - Sidebar View
// Plan list sidebar with progress indicators and actions

struct SidebarView: View {
    @StateObject private var theme = ThemeManager.shared
    var plans: [PlanEntity]
    @Binding var selectedPlanID: UUID?
    var onCreatePlan: () -> Void
    var onOpenSettings: () -> Void

    private var l10n: L10n { L10n() }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            sidebarHeader
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 12)

            NeonDivider(opacity: 0.3)
                .padding(.horizontal, 16)

            // Plan list
            if plans.isEmpty {
                emptyPlanList
            } else {
                planList
            }

            Spacer()

            // Bottom actions
            bottomActions
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
        }
        .background(
            Color.themeSurface
                .overlay {
                    Rectangle().fill(.ultraThinMaterial)
                }
        )
    }

    // MARK: - Header

    private var sidebarHeader: some View {
        VStack(spacing: 4) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "sparkle.magnifyingglass")
                        .font(.title3.weight(.light))
                        .foregroundColor(.accentPrimary)
                        .shadow(color: .glowPurple.opacity(0.6), radius: 4)

                    Text("Polaris")
                        .font(.title3.weight(.bold))
                        .foregroundColor(.textPrimary)
                }

                Spacer()

                Text("v0.0.2")
                    .font(.caption2.weight(.medium))
                    .foregroundColor(.textTertiary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.05))
                    )
            }

            Text(l10n.yourPlans)
                .font(.caption)
                .foregroundColor(.textTertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)
        }
    }

    // MARK: - Empty State

    private var emptyPlanList: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "tray")
                .font(.system(size: 32))
                .foregroundColor(.textTertiary)
            Text(l10n.noPlansYet)
                .font(.callout)
                .foregroundColor(.textSecondary)
            Text(l10n.createFirstPlan)
                .font(.caption)
                .foregroundColor(.textTertiary)
                .multilineTextAlignment(.center)
            Spacer()
        }
    }

    // MARK: - Plan List

    private var planList: some View {
        List(selection: $selectedPlanID) {
            ForEach(plans, id: \.safeID) { plan in
                PlanRowView(plan: plan)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .tag(plan.id)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    // MARK: - Bottom Actions

    private var bottomActions: some View {
        HStack(spacing: 8) {
            GlowIconButton(
                systemImage: "plus",
                action: onCreatePlan,
                color: .accentPrimary,
                size: 34
            )

            Spacer()

            GlowIconButton(
                systemImage: "gear",
                action: onOpenSettings,
                color: .textSecondary,
                size: 30
            )
        }
    }
}

// MARK: - Plan Row (Core Data version)

struct PlanRowView: View {
    @ObservedObject var plan: PlanEntity

    var body: some View {
        HStack(spacing: 12) {
            ProgressBadge(progress: plan.progressPercent, size: 36)

            VStack(alignment: .leading, spacing: 3) {
                Text(plan.safeName)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)

                Text("Day \(plan.currentDay) of \(plan.totalDays)")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            Spacer()
        }
        .padding(10)
        .subtleGlass(cornerRadius: 10)
    }
}

// MARK: - Preview
#if DEBUG
struct SidebarView_Previews: PreviewProvider {
    static var previews: some View {
        HStack(spacing: 0) {
            SidebarView(
                plans: [],
                selectedPlanID: .constant(nil),
                onCreatePlan: {},
                onOpenSettings: {}
            )
            .frame(width: 260)

            ZStack {
                TechBackground()
                WelcomeView(onCreatePlan: {})
            }
        }
        .preferredColorScheme(.dark)
        .frame(width: 800, height: 600)
    }
}
#endif
