import SwiftUI
import CoreData

// MARK: - AI Chat ViewModel

@MainActor
final class AIChatViewModel: ObservableObject {
    @Published var messages: [AIChatMessage] = []
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false
    @Published var streamingText: String = ""
    @Published var errorMessage: String?

    private var aiService: AIServiceProtocol?
    private let plan: PlanEntity

    var hasAPIKey: Bool {
        !AIConfigManager.shared.config.activeKey.isEmpty
    }

    var canSend: Bool {
        !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !isLoading
            && hasAPIKey
    }

    init(plan: PlanEntity) {
        self.plan = plan
        setupService()
        addWelcomeMessage()
    }

    private func setupService() {
        let config = AIConfigManager.shared.config
        guard !config.activeKey.isEmpty else { return }
        aiService = AIServiceFactory.create(
            provider: config.activeProvider,
            apiKey: config.activeKey,
            model: config.activeModel,
            baseURL: config.activeBaseURL.isEmpty ? nil : config.activeBaseURL
        )
    }

    private func addWelcomeMessage() {
        let context = buildContext()
        let welcome = """
        👋 Hi! I'm your Planer assistant.

        You're following **\(plan.safeName)** — Day \(context.currentDay) of \(context.totalDays).

        I can help you with:
        • Understanding today's tasks
        • Breaking down complex goals
        • Reviewing your progress
        • Suggesting next steps

        What would you like help with?
        """
        messages.append(AIChatMessage(role: .assistant, content: welcome))
    }

    // MARK: - Send Message

    func sendMessage() {
        guard canSend else { return }
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        inputText = ""
        errorMessage = nil

        let userMessage = AIChatMessage(role: .user, content: text)
        messages.append(userMessage)

        // Start streaming
        isLoading = true
        streamingText = ""

        let config = AIConfigManager.shared.config
        let service = AIServiceFactory.create(
            provider: config.activeProvider,
            apiKey: config.activeKey,
            model: config.activeModel,
            baseURL: config.activeBaseURL.isEmpty ? nil : config.activeBaseURL
        )

        let context = buildContext()
        var fullResponse = ""

        Task {
            do {
                let stream = try await service.chat(messages: messages, context: context)
                for await chunk in stream {
                    fullResponse += chunk
                    streamingText = fullResponse
                }
                // Stream complete — add final message
                if !fullResponse.isEmpty {
                    messages.append(AIChatMessage(role: .assistant, content: fullResponse))
                }
                streamingText = ""
                isLoading = false
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
                streamingText = ""
            }
        }
    }

    // MARK: - Quick Actions

    func askAboutToday() {
        let logText = plan.todayLog?.summary ?? "No log yet for today."
        let prompt = """
        Here's what I did today: \(logText)

        Based on my plan (\(plan.safeName), Day \(plan.currentDay) of \(plan.totalDays)), can you:
        1. Review my progress
        2. Tell me if I'm on track
        3. Suggest what to focus on next
        """
        inputText = prompt
        sendMessage()
    }

    func askNextSteps() {
        let prompt = """
        I'm on Day \(plan.currentDay) of my plan "\(plan.safeName)".

        Current phase: \(plan.currentPhase?.safeTitle ?? "N/A")
        Progress: \(Int(plan.progressPercent * 100))%

        What should I focus on next? Break it down into specific actionable tasks.
        """
        inputText = prompt
        sendMessage()
    }

    func askForEncouragement() {
        let prompt = """
        I've been working on "\(plan.safeName)" for \(plan.currentDay) days.
        I've completed \(plan.completedPhaseCount) out of \(plan.totalPhaseCount) phases.
        Can you give me some encouragement and motivation to keep going?
        """
        inputText = prompt
        sendMessage()
    }

    // MARK: - Clear Chat

    func clearChat() {
        messages.removeAll()
        addWelcomeMessage()
        streamingText = ""
        errorMessage = nil
    }

    // MARK: - Build Context

    private func buildContext() -> AIChatContext {
        AIChatContext(
            planName: plan.safeName,
            currentDay: plan.currentDay,
            totalDays: plan.totalDays,
            currentPhase: plan.currentPhase?.safeTitle,
            progressPercent: plan.progressPercent,
            recentLogs: plan.recentLogs.prefix(5).compactMap { $0.summary }
        )
    }
}
