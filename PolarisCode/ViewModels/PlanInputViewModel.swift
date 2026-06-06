import SwiftUI
import CoreData

// MARK: - Plan Input ViewModel

@MainActor
final class PlanInputViewModel: ObservableObject {
    @Published var planText: String = ""
    @Published var planName: String = ""
    @Published var startDate: Date = Date()
    @Published var isLoading: Bool = false
    @Published var parsedPlan: ParsedPlan?
    @Published var errorMessage: String?
    @Published var showAIAnalysis: Bool = false
    @Published var streamingText: String = ""
    @Published var userEditedName: Bool = false

    private var aiService: AIServiceProtocol?

    var hasAPIKey: Bool {
        let config = AIConfigManager.shared.config
        return !config.activeKey.isEmpty
    }

    var canParse: Bool {
        !planText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && hasAPIKey
    }

    // MARK: - Parse Plan with AI

    func parsePlan() async {
        guard canParse else {
            errorMessage = hasAPIKey ? "Please enter a plan description." : "Please configure an API key in Settings."
            return
        }

        isLoading = true
        errorMessage = nil
        streamingText = ""
        showAIAnalysis = true

        let config = AIConfigManager.shared.config
        let service = AIServiceFactory.create(
            provider: config.activeProvider,
            apiKey: config.activeKey,
            model: config.activeModel,
            baseURL: config.activeBaseURL.isEmpty ? nil : config.activeBaseURL
        )
        self.aiService = service

        do {
            let result = try await service.parsePlan(text: planText)
            withAnimation(.spring(response: 0.4)) {
                self.parsedPlan = result
                // Only auto-fill name if user hasn't manually edited it
                if !self.userEditedName {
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

    // MARK: - Save Plan

    func savePlan(context: NSManagedObjectContext) -> PlanEntity {
        let plan = PlanEntity.create(
            name: planName,
            rawInput: planText,
            startDate: startDate,
            in: context
        )

        // Create phases from parsed plan
        if let parsed = parsedPlan {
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
            plan.endDate = Calendar.current.date(
                byAdding: .day,
                value: parsed.totalDays - 1,
                to: plan.startDate ?? Date()
            )
        }

        try? context.save()
        return plan
    }

    // MARK: - Reset

    func reset() {
        planText = ""
        planName = ""
        startDate = Date()
        parsedPlan = nil
        errorMessage = nil
        isLoading = false
        showAIAnalysis = false
        streamingText = ""
        userEditedName = false
    }
}
