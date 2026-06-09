import Foundation

// MARK: - DeepSeek Provider (OpenAI-compatible API)

struct DeepSeekProvider: AIServiceProtocol {
    let provider: AIProvider = .deepseek
    let apiKey: String
    let model: String
    let baseURL: String

    // DeepSeek uses OpenAI-compatible API, so delegate to OpenAIProvider
    private let openAIProvider: OpenAIProvider

    init(apiKey: String, model: String, baseURL: String) {
        self.apiKey = apiKey
        self.model = model
        self.baseURL = baseURL
        self.openAIProvider = OpenAIProvider(apiKey: apiKey, model: model, baseURL: baseURL)
    }

    func parsePlan(text: String) async throws -> ParsedPlan {
        try await openAIProvider.parsePlan(text: text)
    }

    func chat(messages: [AIChatMessage], context: AIChatContext) async throws -> AsyncStream<String> {
        try await openAIProvider.chat(messages: messages, context: context)
    }

    func analyzeProgress(todaySummary: String, context: AIChatContext) async throws -> AIAnalysisResult {
        try await openAIProvider.analyzeProgress(todaySummary: todaySummary, context: context)
    }

    func analyzeDailyProgress(todaySummary: String, phases: [PhaseProgressInfo], context: AIChatContext) async throws -> DailyProgressResult {
        try await openAIProvider.analyzeDailyProgress(todaySummary: todaySummary, phases: phases, context: context)
    }

    func modifyPlan(existingPlan: ParsedPlan, instructions: String, planName: String) async throws -> ParsedPlan {
        try await openAIProvider.modifyPlan(existingPlan: existingPlan, instructions: instructions, planName: planName)
    }
}
