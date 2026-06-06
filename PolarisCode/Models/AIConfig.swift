import Foundation

// MARK: - AI Provider Enum

enum AIProvider: String, CaseIterable, Codable {
    case openai = "OpenAI"
    case gemini = "Google Gemini"
    case deepseek = "DeepSeek"

    var displayName: String { rawValue }

    var defaultModel: String {
        switch self {
        case .openai: return "gpt-4o"
        case .gemini: return "gemini-2.0-flash"
        case .deepseek: return "deepseek-chat"
        }
    }

    var defaultBaseURL: String {
        switch self {
        case .openai: return "https://api.openai.com/v1"
        case .gemini: return "https://generativelanguage.googleapis.com/v1beta"
        case .deepseek: return "https://api.deepseek.com/v1"
        }
    }

    var requiresAPIKey: Bool { true }
}

// MARK: - AI Configuration

struct AIConfig: Codable {
    var activeProvider: AIProvider = .openai
    var openaiKey: String = ""
    var openaiModel: String = AIProvider.openai.defaultModel
    var geminiKey: String = ""
    var geminiModel: String = AIProvider.gemini.defaultModel
    var deepseekKey: String = ""
    var deepseekModel: String = AIProvider.deepseek.defaultModel
    var customBaseURL: String = ""

    /// AI 自动分析每日日志并推进进度
    var autoAdvanceProgress: Bool = true

    /// Whether any API key has been configured
    var hasAnyKey: Bool {
        !activeKey.isEmpty
    }

    /// Get the API key for the active provider
    var activeKey: String {
        switch activeProvider {
        case .openai: return openaiKey
        case .gemini: return geminiKey
        case .deepseek: return deepseekKey
        }
    }

    /// Get the model for the active provider
    var activeModel: String {
        switch activeProvider {
        case .openai: return openaiModel
        case .gemini: return geminiModel
        case .deepseek: return deepseekModel
        }
    }

    /// Get the base URL for the active provider
    var activeBaseURL: String {
        if !customBaseURL.isEmpty {
            return customBaseURL
        }
        return activeProvider.defaultBaseURL
    }
}

// MARK: - AI Config Manager (UserDefaults-backed)

final class AIConfigManager: ObservableObject {
    static let shared = AIConfigManager()

    @Published var config: AIConfig {
        didSet { save() }
    }

    private let storageKey = "com.planer.aiConfig"

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(AIConfig.self, from: data) {
            self.config = decoded
        } else {
            self.config = AIConfig()
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(config) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    func setKey(for provider: AIProvider, key: String) {
        switch provider {
        case .openai: config.openaiKey = key
        case .gemini: config.geminiKey = key
        case .deepseek: config.deepseekKey = key
        }
    }

    func setModel(for provider: AIProvider, model: String) {
        switch provider {
        case .openai: config.openaiModel = model
        case .gemini: config.geminiModel = model
        case .deepseek: config.deepseekModel = model
        }
    }
}
