import Foundation

// MARK: - Parsed Plan Result

struct ParsedPlan: Codable {
    var name: String
    var phases: [ParsedPhase]
    var totalDays: Int

    struct ParsedPhase: Codable, Identifiable {
        var id: String { title }
        var title: String
        var description: String
        var dayStart: Int
        var dayEnd: Int
    }
}

// MARK: - AI Chat Message

struct AIChatMessage: Codable, Identifiable {
    var id: String = UUID().uuidString
    var role: MessageRole
    var content: String
    var timestamp: Date = Date()

    enum MessageRole: String, Codable {
        case user
        case assistant
        case system
    }
}

// MARK: - AI Chat Context

struct AIChatContext {
    var planName: String
    var currentDay: Int
    var totalDays: Int
    var currentPhase: String?
    var progressPercent: Double
    var recentLogs: [String]
}

// MARK: - Plan Analysis Result

struct AIAnalysisResult: Codable {
    var summary: String
    var suggestions: [String]
    var nextSteps: [String]
    var encouragement: String?
}

// MARK: - Daily Progress Analysis Result

struct DailyProgressResult: Codable {
    var feedback: String          // AI's analysis text for the user
    var phaseUpdates: [PhaseProgressUpdate]

    struct PhaseProgressUpdate: Codable {
        var phaseIndex: Int       // Index in sorted phases array (0-based)
        var newProgress: Double   // New progress value 0.0–1.0 for this phase
        var reasoning: String     // Why the AI set this progress level
    }
}

// MARK: - AI Service Protocol

protocol AIServiceProtocol {
    var provider: AIProvider { get }

    /// Parse raw plan text into structured ParsedPlan
    func parsePlan(text: String) async throws -> ParsedPlan

    /// Chat with AI about a specific plan (streaming)
    func chat(
        messages: [AIChatMessage],
        context: AIChatContext
    ) async throws -> AsyncStream<String>

    /// Analyze daily progress and get feedback
    func analyzeProgress(
        todaySummary: String,
        context: AIChatContext
    ) async throws -> AIAnalysisResult

    /// Analyze daily log and determine per-phase progress updates
    func analyzeDailyProgress(
        todaySummary: String,
        phases: [PhaseProgressInfo],
        context: AIChatContext
    ) async throws -> DailyProgressResult

    /// Modify an existing plan based on user instructions
    func modifyPlan(
        existingPlan: ParsedPlan,
        instructions: String,
        planName: String
    ) async throws -> ParsedPlan
}

// MARK: - Phase Progress Info (input for AI)

struct PhaseProgressInfo: Codable {
    var index: Int
    var title: String
    var description: String
    var dayStart: Int
    var dayEnd: Int
    var currentProgress: Double
    var isActive: Bool
}

// MARK: - AIService Factory

enum AIServiceFactory {
    static func create(provider: AIProvider, apiKey: String, model: String? = nil, baseURL: String? = nil) -> AIServiceProtocol {
        let modelName = model ?? provider.defaultModel
        let url = baseURL ?? provider.defaultBaseURL

        switch provider {
        case .openai:
            return OpenAIProvider(apiKey: apiKey, model: modelName, baseURL: url)
        case .gemini:
            return GeminiProvider(apiKey: apiKey, model: modelName, baseURL: url)
        case .deepseek:
            return DeepSeekProvider(apiKey: apiKey, model: modelName, baseURL: url)
        }
    }
}

// MARK: - AI Service Error

enum AIServiceError: LocalizedError {
    case noAPIKey
    case invalidResponse
    case networkError(String)
    case parseError(String)
    case rateLimited

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "No API key configured. Please add your API key in Settings."
        case .invalidResponse:
            return "Received an invalid response from the AI service."
        case .networkError(let msg):
            return "Network error: \(msg)"
        case .parseError(let msg):
            return "Failed to parse AI response: \(msg)"
        case .rateLimited:
            return "Rate limited. Please wait a moment and try again."
        }
    }
}
