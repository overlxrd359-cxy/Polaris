import SwiftUI
import CoreData

// MARK: - Plan Edit ViewModel
// Handles both manual editing and AI-assisted plan modification

@MainActor
final class PlanEditViewModel: ObservableObject {

    // MARK: - Plan Metadata (editable copies)
    @Published var planName: String
    @Published var startDate: Date
    @Published var editablePhases: [EditablePhase]

    // MARK: - AI Editing
    @Published var aiEditMode: AIEditMode = .instructions
    @Published var instructionsText: String = ""
    @Published var newPlanText: String = ""
    @Published var isLoading: Bool = false
    @Published var aiParsedPlan: ParsedPlan?
    @Published var showAIAnalysis: Bool = false
    @Published var errorMessage: String?

    private var hasModifications: Bool {
        !instructionsText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var canModifyWithAI: Bool {
        !instructionsText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && hasAPIKey
    }

    var canReparseNewPlan: Bool {
        !newPlanText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && hasAPIKey
    }

    var hasAPIKey: Bool {
        !AIConfigManager.shared.config.activeKey.isEmpty
    }

    // MARK: - EditablePhase Struct

    struct EditablePhase: Identifiable {
        var id: UUID
        var title: String
        var description: String
        var dayStart: Int
        var dayEnd: Int
    }

    enum AIEditMode: String, CaseIterable {
        case instructions
        case reparse
    }

    // MARK: - Init

    init(plan: PlanEntity) {
        self.planName = plan.safeName
        self.startDate = plan.safeStartDate
        self.editablePhases = plan.sortedPhases.map { phase in
            EditablePhase(
                id: phase.id ?? UUID(),
                title: phase.safeTitle,
                description: phase.safeDescription,
                dayStart: Int(phase.dayStart),
                dayEnd: Int(phase.dayEnd)
            )
        }
    }

    // MARK: - Manual Edit: Add / Remove Phases

    func addPhase() {
        let lastEnd = editablePhases.last?.dayEnd ?? 0
        let newPhase = EditablePhase(
            id: UUID(),
            title: "",
            description: "",
            dayStart: lastEnd + 1,
            dayEnd: lastEnd + 7
        )
        editablePhases.append(newPhase)
    }

    func removePhase(at index: Int) {
        guard editablePhases.indices.contains(index) else { return }
        editablePhases.remove(at: index)
    }

    /// Re-number phases to ensure sequential non-overlapping days
    func renumberPhases() {
        var currentDay = 1
        for i in editablePhases.indices {
            let duration = max(1, editablePhases[i].dayEnd - editablePhases[i].dayStart + 1)
            editablePhases[i].dayStart = currentDay
            editablePhases[i].dayEnd = currentDay + duration - 1
            currentDay = editablePhases[i].dayEnd + 1
        }
    }

    // MARK: - Manual Edit: Save

    func saveManualEdits(plan: PlanEntity, context: NSManagedObjectContext) {
        // Update plan metadata
        plan.name = planName
        plan.startDate = Calendar.current.startOfDay(for: startDate)

        // Get existing phases
        let existingPhases = plan.sortedPhases
        let newIDs = Set(editablePhases.map { $0.id })

        // Remove phases that were deleted
        for existing in existingPhases {
            if let id = existing.id, !newIDs.contains(id) {
                context.delete(existing)
            }
        }

        // Update or create phases
        for (index, phase) in editablePhases.enumerated() {
            if let existing = existingPhases.first(where: { $0.id == phase.id }) {
                // Update existing phase
                existing.title = phase.title
                existing.desc = phase.description
                existing.dayStart = Int32(phase.dayStart)
                existing.dayEnd = Int32(phase.dayEnd)
                existing.sortOrder = Int32(index)
            } else {
                // Create new phase
                let newPhase = PlanPhase(context: context)
                newPhase.id = phase.id
                newPhase.title = phase.title
                newPhase.desc = phase.description
                newPhase.dayStart = Int32(phase.dayStart)
                newPhase.dayEnd = Int32(phase.dayEnd)
                newPhase.sortOrder = Int32(index)
                newPhase.isCompleted = false
                newPhase.plan = plan
            }
        }

        // Update end date
        if let lastPhase = editablePhases.last {
            plan.endDate = Calendar.current.date(
                byAdding: .day,
                value: lastPhase.dayEnd - 1,
                to: plan.startDate ?? Date()
            )
        }

        try? context.save()
        plan.objectWillChange.send()
    }

    // MARK: - AI Edit: Modify with Instructions

    func modifyWithAI() async {
        guard !instructionsText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        isLoading = true
        errorMessage = nil
        showAIAnalysis = true

        // Build existing ParsedPlan from current phases
        let existingPlan = ParsedPlan(
            name: planName,
            phases: editablePhases.map { phase in
                ParsedPlan.ParsedPhase(
                    title: phase.title,
                    description: phase.description,
                    dayStart: phase.dayStart,
                    dayEnd: phase.dayEnd
                )
            },
            totalDays: editablePhases.last?.dayEnd ?? 0
        )

        let config = AIConfigManager.shared.config
        let service = AIServiceFactory.create(
            provider: config.activeProvider,
            apiKey: config.activeKey,
            model: config.activeModel,
            baseURL: config.activeBaseURL.isEmpty ? nil : config.activeBaseURL
        )

        do {
            let result = try await service.modifyPlan(
                existingPlan: existingPlan,
                instructions: instructionsText,
                planName: planName
            )
            withAnimation(.spring(response: 0.4)) {
                self.aiParsedPlan = result
                self.isLoading = false
            }
        } catch {
            withAnimation {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    // MARK: - AI Edit: Reparse New Plan

    func reparseNewPlan() async {
        guard !newPlanText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        isLoading = true
        errorMessage = nil
        showAIAnalysis = true

        let config = AIConfigManager.shared.config
        let service = AIServiceFactory.create(
            provider: config.activeProvider,
            apiKey: config.activeKey,
            model: config.activeModel,
            baseURL: config.activeBaseURL.isEmpty ? nil : config.activeBaseURL
        )

        do {
            let result = try await service.parsePlan(text: newPlanText)
            withAnimation(.spring(response: 0.4)) {
                self.aiParsedPlan = result
                // Auto-fill name from parsed result
                if !result.name.isEmpty {
                    self.planName = result.name
                }
                self.isLoading = false
            }
        } catch {
            withAnimation {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    // MARK: - AI Edit: Apply Changes

    func applyAIChanges(plan: PlanEntity, context: NSManagedObjectContext) {
        guard let parsed = aiParsedPlan else { return }

        // Update plan name
        plan.name = planName

        // Remove all existing phases
        let existingPhases = plan.sortedPhases
        for phase in existingPhases {
            context.delete(phase)
        }

        // Create new phases from AI result
        for (index, phase) in parsed.phases.enumerated() {
            let planPhase = PlanPhase(context: context)
            planPhase.id = UUID()
            planPhase.title = phase.title
            planPhase.desc = phase.description
            planPhase.dayStart = Int32(phase.dayStart)
            planPhase.dayEnd = Int32(phase.dayEnd)
            planPhase.sortOrder = Int32(index)
            planPhase.isCompleted = false
            planPhase.plan = plan
        }

        // Update end date
        if let lastPhase = parsed.phases.last {
            plan.endDate = Calendar.current.date(
                byAdding: .day,
                value: lastPhase.dayEnd - 1,
                to: plan.startDate ?? Date()
            )
        }

        try? context.save()
        plan.objectWillChange.send()
    }

    // MARK: - Reset

    func resetAI() {
        instructionsText = ""
        newPlanText = ""
        aiParsedPlan = nil
        errorMessage = nil
        isLoading = false
        showAIAnalysis = false
    }
}
