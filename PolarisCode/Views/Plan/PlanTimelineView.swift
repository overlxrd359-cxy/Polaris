import SwiftUI

// MARK: - Plan Timeline View
// Horizontal scrollable Gantt-like timeline showing all phases

struct PlanTimelineView: View {
    var phases: [PlanPhase]
    var currentDay: Int
    var totalDays: Int

    @State private var scrollOffset: CGFloat = 0
    @State private var selectedPhaseID: UUID? = nil

    private let barHeight: CGFloat = 44
    private let dayWidth: CGFloat = 8
    private let headerHeight: CGFloat = 32
    private let labelWidth: CGFloat = 140
    private var l10n: L10n { L10n() }

    var body: some View {
        VStack(spacing: 0) {
            // Title
            HStack {
                Label(l10n.timelineTitle, systemImage: "rectangle.split.2x1")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
                Text(l10n.dayRangeText(1, totalDays))
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)

            if totalDays == 0 {
                emptyState
            } else {
                timelineContent
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.title2)
                .foregroundColor(.textTertiary)
            Text(l10n.noTimelineData)
                .font(.caption)
                .foregroundColor(.textTertiary)
        }
        .frame(height: 120)
    }

    // MARK: - Timeline Content

    private var timelineContent: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            ScrollViewReader { proxy in
                VStack(spacing: 4) {
                    // Day markers
                    dayMarkers

                    // Phase bars
                    ForEach(phases) { phase in
                        phaseBar(phase)
                            .id(phase.id)
                    }

                    // Today marker
                    todayMarker
                        .frame(width: totalWidth)
                }
                .padding(.horizontal, 16)
                .onAppear {
                    // Scroll to current position
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        if let activePhase = phases.first(where: { $0.isActive }) {
                            proxy.scrollTo(activePhase.id, anchor: .leading)
                        }
                    }
                }
            }
        }
        .frame(height: CGFloat(phases.count) * (barHeight + 4) + headerHeight + 24)
    }

    // MARK: - Day Markers

    private var dayMarkers: some View {
        ZStack(alignment: .topLeading) {
            // Background
            Rectangle()
                .fill(Color.clear)
                .frame(width: totalWidth, height: headerHeight)

            // Day labels
            ForEach(dayMarkerIndices, id: \.self) { day in
                VStack(spacing: 2) {
                    Rectangle()
                        .fill(Color.white.opacity(day == currentDay ? 0.4 : 0.1))
                        .frame(width: 1, height: 8)

                    Text("\(day)")
                        .font(.system(size: 8, design: .monospaced))
                        .foregroundColor(day == currentDay ? .accentPrimary : .textTertiary)
                }
                .offset(x: CGFloat(day - 1) * dayWidth)
            }
        }
        .padding(.leading, labelWidth + 12)
    }

    // MARK: - Phase Bar

    private func phaseBar(_ phase: PlanPhase) -> some View {
        HStack(spacing: 0) {
            // Phase label
            HStack(spacing: 6) {
                Circle()
                    .fill(phaseColor(phase))
                    .frame(width: 6, height: 6)

                Text(phase.safeTitle)
                    .font(.caption.weight(.medium))
                    .foregroundColor(phase.isActive ? .textPrimary : .textSecondary)
                    .lineLimit(1)
            }
            .frame(width: labelWidth, alignment: .leading)
            .padding(.trailing, 12)

            // Bar area
            ZStack(alignment: .leading) {
                // Background track
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white.opacity(0.04))
                    .frame(height: barHeight)

                // Phase bar
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(
                            colors: phaseBarGradient(phase),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: phaseBarWidth(phase), height: barHeight - 8)
                    .offset(x: phaseBarOffset(phase))
                    .shadow(
                        color: phase.isActive ? phaseColor(phase).opacity(0.5) : .clear,
                        radius: 6
                    )
                    .overlay {
                        if phase.isActive {
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                        }
                    }

                // Today indicator on bar
                if phase.isActive && currentDay >= phase.dayStart {
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 2)
                        .frame(height: barHeight + 4)
                        .offset(x: CGFloat(currentDay - Int(phase.dayStart)) * dayWidth)
                        .shadow(color: .white.opacity(0.6), radius: 3)
                }
            }
        }
        .frame(width: totalWidth)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedPhaseID = phase.id == selectedPhaseID ? nil : phase.id
            }
        }
        .overlay(alignment: .bottom) {
            if selectedPhaseID == phase.id {
                Text("\(phase.dayRangeString) · \(l10n.durationDays(Int(phase.durationDays)))")
                    .font(.caption2)
                    .foregroundColor(.textSecondary)
                    .padding(.top, 2)
                    .offset(y: 16)
            }
        }
    }

    // MARK: - Today Marker

    private var todayMarker: some View {
        HStack(spacing: 0) {
            Spacer().frame(width: labelWidth + 12)

            Rectangle()
                .fill(Color.accentPrimary.opacity(0.3))
                .frame(height: 1)

            // "Today" label
            Text(l10n.todayLabel)
                .font(.system(size: 7, weight: .bold))
                .foregroundColor(.accentPrimary)
                .padding(.horizontal, 4)
        }
        .offset(x: CGFloat(currentDay - 1) * dayWidth)
    }

    // MARK: - Helpers

    private var totalWidth: CGFloat {
        labelWidth + 12 + CGFloat(totalDays) * dayWidth + 60
    }

    private var dayMarkerIndices: [Int] {
        stride(from: 1, through: totalDays, by: max(1, totalDays / 20)).map { $0 }
    }

    private func phaseColor(_ phase: PlanPhase) -> Color {
        switch phase.status {
        case .completed: return .statusCompleted
        case .active: return .accentPrimary
        case .upcoming: return .textTertiary
        }
    }

    private func phaseBarGradient(_ phase: PlanPhase) -> [Color] {
        switch phase.status {
        case .completed:
            return [.statusCompleted.opacity(0.5), .statusCompleted.opacity(0.3)]
        case .active:
            return [.accentPrimary, .accentCyan]
        case .upcoming:
            return [Color.white.opacity(0.1), Color.white.opacity(0.05)]
        }
    }

    private func phaseBarWidth(_ phase: PlanPhase) -> CGFloat {
        CGFloat(phase.durationDays) * dayWidth
    }

    private func phaseBarOffset(_ phase: PlanPhase) -> CGFloat {
        CGFloat(phase.dayStart - 1) * dayWidth + 4
    }
}

// MARK: - Preview
#if DEBUG
struct PlanTimelineView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()
            PlanTimelineView(
                phases: previewPhases(),
                currentDay: 12,
                totalDays: 30
            )
            .padding(20)
            .glass(cornerRadius: 16)
            .padding(20)
        }
        .preferredColorScheme(.dark)
        .frame(width: 900, height: 400)
    }

    static func previewPhases() -> [PlanPhase] {
        let ctx = PersistenceController.preview.viewContext
        return [
            { let p = PlanPhase(context: ctx); p.title = "Swift Fundamentals"; p.dayStart = 1; p.dayEnd = 7; p.sortOrder = 0; p.isCompleted = true; return p }(),
            { let p = PlanPhase(context: ctx); p.title = "SwiftUI Basics"; p.dayStart = 8; p.dayEnd = 14; p.sortOrder = 1; p.isCompleted = false; return p }(),
            { let p = PlanPhase(context: ctx); p.title = "Networking & Data"; p.dayStart = 15; p.dayEnd = 21; p.sortOrder = 2; p.isCompleted = false; return p }(),
            { let p = PlanPhase(context: ctx); p.title = "Final Project"; p.dayStart = 22; p.dayEnd = 30; p.sortOrder = 3; p.isCompleted = false; return p }(),
        ]
    }
}
#endif
