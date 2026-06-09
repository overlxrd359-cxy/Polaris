import SwiftUI

// MARK: - Plan Phase Card
// Individual phase card with status, progress, and interactions

struct PlanPhaseCard: View {
    @ObservedObject var phase: PlanPhase
    var isLast: Bool = false
    var currentDay: Int = 1
    var onToggleComplete: (() -> Void)?

    @State private var isHovering = false
    private var l10n: L10n { L10n() }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            // Timeline connector
            timelineIndicator

            // Card content
            cardContent
        }
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.2)) {
                isHovering = hovering
            }
        }
    }

    // MARK: - Timeline Indicator

    private var timelineIndicator: some View {
        VStack(spacing: 0) {
            // Circle indicator
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.15))
                    .frame(width: 36, height: 36)

                Circle()
                    .stroke(statusColor, lineWidth: 2)
                    .frame(width: 36, height: 36)

                if phase.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.statusCompleted)
                        .transition(.scale.combined(with: .opacity))
                } else if phase.isActive {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 10, height: 10)
                        .pulsingGlow(color: statusColor, minRadius: 2, maxRadius: 8)
                } else {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 8, height: 8)
                }
            }

            // Connector line
            if !isLast {
                Rectangle()
                    .fill(statusColor.opacity(0.2))
                    .frame(width: 2, height: 40)
            }
        }
    }

    // MARK: - Card Content

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(phase.safeTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.textPrimary)
                        .strikethrough(phase.isCompleted, color: .textTertiary)

                    Text(phase.dayRangeString)
                        .font(.caption)
                        .foregroundColor(statusColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(statusColor.opacity(0.1))
                        .cornerRadius(4)
                }

                Spacer()

                // Progress within phase
                if phase.isActive || (!phase.isCompleted && phase.phaseProgress > 0) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(Int(phase.phaseProgress * 100))%")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.accentPrimary)
                        Text(l10n.completePct)
                            .font(.caption2)
                            .foregroundColor(.textTertiary)
                    }
                } else if phase.isCompleted {
                    Text(l10n.completed)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.statusCompleted)
                } else {
                    Text(l10n.durationDays(Int(phase.durationDays)))
                        .font(.caption)
                        .foregroundColor(.textTertiary)
                }
            }

            // Description
            if !phase.safeDescription.isEmpty {
                Text(phase.safeDescription)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .lineLimit(isHovering ? nil : 2)
                    .animation(.easeOut(duration: 0.2), value: isHovering)
            }

            // Phase progress bar (when has granular progress)
            if (phase.isActive || phase.phaseProgress > 0) && !phase.isCompleted {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.08))
                            .frame(height: 3)

                        RoundedRectangle(cornerRadius: 2)
                            .fill(
                                LinearGradient(
                                    colors: [.accentPrimary, .accentCyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(
                                width: geo.size.width * CGFloat(phase.phaseProgress),
                                height: 3
                            )
                            .shadow(color: .accentPrimary.opacity(0.4), radius: 3)
                    }
                }
                .frame(height: 3)
            }

            // Toggle button (when hovering or active)
            if isHovering || phase.isActive {
                HStack {
                    if !phase.isCompleted && phase.isActive {
                        GlowButton(
                            title: l10n.markComplete,
                            systemImage: "checkmark.circle",
                            action: {
                                withAnimation(.spring(response: 0.4)) {
                                    onToggleComplete?()
                                }
                            },
                            glowColor: .statusCompleted,
                            isPrimary: true
                        )
                        .transition(.scale.combined(with: .opacity))
                    } else if phase.isCompleted {
                        GlowButton(
                            title: l10n.reopen,
                            systemImage: "arrow.uturn.backward",
                            action: { onToggleComplete?() },
                            isPrimary: false
                        )
                        .transition(.scale.combined(with: .opacity))
                    }
                }
            }
        }
        .padding(14)
        .padding(.leading, 6)
        .background {
            RoundedRectangle(cornerRadius: 12)
                .fill(isHovering ? Color.white.opacity(0.04) : Color.white.opacity(0.02))
        }
        .overlay(alignment: .leading) {
            if phase.isActive {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        LinearGradient(
                            colors: [.accentPrimary.opacity(0.4), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1
                    )
            }
        }
        .padding(.leading, 12)
        .padding(.bottom, isLast ? 0 : 8)
    }

    // MARK: - Helpers

    private var statusColor: Color {
        switch phase.status {
        case .completed: return .statusCompleted
        case .active: return .accentPrimary
        case .upcoming: return .textTertiary
        }
    }

}

// MARK: - Preview
#if DEBUG
struct PlanPhaseCard_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(0..<3) { i in
                        PlanPhaseCard(
                            phase: previewPhase(i),
                            isLast: i == 2,
                            currentDay: 10
                        )
                    }
                }
                .padding(20)
            }
        }
        .preferredColorScheme(.dark)
        .frame(width: 500, height: 500)
    }

    static func previewPhase(_ index: Int) -> PlanPhase {
        let ctx = PersistenceController.preview.viewContext
        let phase = PlanPhase(context: ctx)
        phase.title = ["Swift Fundamentals", "SwiftUI Basics", "Networking"][index]
        phase.desc = "Learn the core concepts including syntax, control flow, and data structures."
        phase.dayStart = Int32([1, 8, 15][index])
        phase.dayEnd = Int32([7, 14, 21][index])
        phase.sortOrder = Int32(index)
        phase.isCompleted = index < 1
        return phase
    }
}
#endif
