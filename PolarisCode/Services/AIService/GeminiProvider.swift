import Foundation

// MARK: - Google Gemini Provider

struct GeminiProvider: AIServiceProtocol {
    let provider: AIProvider = .gemini
    let apiKey: String
    let model: String
    let baseURL: String

    private var generateURL: URL {
        URL(string: "\(baseURL)/models/\(model):generateContent?key=\(apiKey)")!
    }

    private var streamURL: URL {
        URL(string: "\(baseURL)/models/\(model):streamGenerateContent?alt=sse&key=\(apiKey)")!
    }

    // MARK: - Parse Plan

    func parsePlan(text: String) async throws -> ParsedPlan {
        let prompt = """
        You are a plan parsing assistant. Given a user's study/work plan in free text,
        extract the structure into JSON.

        Rules:
        1. Give the plan a concise, descriptive name.
        2. Break it into logical phases/modules. Each phase has: title, description, dayStart, dayEnd.
        3. Number days starting from 1.
        4. If weeks are mentioned, assume 7 days/week.
        5. Phases should be sequential and not overlap.
        6. Calculate totalDays as the max dayEnd.

        Return ONLY valid JSON (no markdown code blocks):
        {
          "name": "Plan Name",
          "phases": [
            {"title": "Phase Title", "description": "Details", "dayStart": 1, "dayEnd": 7}
          ],
          "totalDays": 30
        }

        Plan text:
        \(text)
        """

        let response = try await makeGeminiRequest(prompt: prompt, streaming: false)
        return try parseJSONResponse(response)
    }

    // MARK: - Chat

    func chat(messages: [AIChatMessage], context: AIChatContext) async throws -> AsyncStream<String> {
        let systemPrompt = buildSystemPrompt(context: context)
        var conversationText = "\(systemPrompt)\n\n"
        for msg in messages {
            conversationText += "\(msg.role.rawValue): \(msg.content)\n"
        }
        conversationText += "assistant: "

        return AsyncStream { continuation in
            Task {
                do {
                    let fullText = try await makeGeminiRequest(prompt: conversationText, streaming: true) { chunk in
                        continuation.yield(chunk)
                    }
                    continuation.yield(fullText)
                    continuation.finish()
                } catch {
                    continuation.finish()
                }
            }
        }
    }

    // MARK: - Analyze Progress

    func analyzeProgress(todaySummary: String, context: AIChatContext) async throws -> AIAnalysisResult {
        let prompt = """
        You are a supportive study/work coach. Analyze the user's daily progress.

        Plan: \(context.planName)
        Current Day: \(context.currentDay) of \(context.totalDays)
        Progress: \(Int(context.progressPercent * 100))%

        Today's summary:
        \(todaySummary)

        Return ONLY valid JSON (no markdown):
        {
          "summary": "Brief analysis",
          "suggestions": ["Suggestion 1", "Suggestion 2"],
          "nextSteps": ["Step 1", "Step 2"],
          "encouragement": "Encouraging message"
        }
        """

        let response = try await makeGeminiRequest(prompt: prompt, streaming: false)
        return try parseJSONResponse(response)
    }

    // MARK: - Analyze Daily Progress

    func analyzeDailyProgress(
        todaySummary: String,
        phases: [PhaseProgressInfo],
        context: AIChatContext
    ) async throws -> DailyProgressResult {
        let phasesJSON = phases.map { p in
            "{phaseIndex:\(p.index), title:\"\(p.title)\", currentProgress:\(String(format:"%.2f",p.currentProgress)), isActive:\(p.isActive)}"
        }.joined(separator: ",")

        let prompt = """
        Analyze the user's daily progress and estimate phase progress updates.
        RULES: Only update phases worked on. Conservative estimate (10-30% per typical day).
        Return ONLY valid JSON: {"feedback":"...","phaseUpdates":[{"phaseIndex":0,"newProgress":0.35,"reasoning":"..."}]}

        Plan: \(context.planName) | Day \(context.currentDay)/\(context.totalDays)
        Phases: [\(phasesJSON)]
        Today's log: \(todaySummary)
        """

        let response = try await makeGeminiRequest(prompt: prompt, streaming: false)
        return try parseJSONResponse(response)
    }

    // MARK: - Modify Plan

    func modifyPlan(
        existingPlan: ParsedPlan,
        instructions: String,
        planName: String
    ) async throws -> ParsedPlan {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let planJSON = (try? String(data: encoder.encode(existingPlan), encoding: .utf8)) ?? "{}"

        let prompt = """
        You are a plan editing assistant. Given an existing structured study/work plan and the user's \
        modification instructions, return the modified plan in the same JSON format.

        RULES:
        1. Apply only the changes the user requests — keep everything else unchanged.
        2. If the user asks to add a phase, insert it at the correct position.
        3. If the user asks to remove/modify a phase, update it accordingly.
        4. If day durations change, adjust dayStart/dayEnd to keep phases sequential and non-overlapping.
        5. Recalculate totalDays as the max dayEnd across all phases.

        Existing plan:
        \(planJSON)

        User instructions:
        \(instructions)

        Return ONLY valid JSON (no markdown code blocks):
        {
          "name": "Plan Name",
          "phases": [
            {"title": "Phase Title", "description": "What to do", "dayStart": 1, "dayEnd": 7}
          ],
          "totalDays": 30
        }
        """

        let response = try await makeGeminiRequest(prompt: prompt, streaming: false)
        return try parseJSONResponse(response)
    }

    // MARK: - Gemini Request

    private func makeGeminiRequest(
        prompt: String,
        streaming: Bool,
        onChunk: ((String) -> Void)? = nil
    ) async throws -> String {
        let url = streaming ? streamURL : generateURL
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 120

        let body: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": 0.7,
                "maxOutputTokens": 4096,
            ],
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        if streaming, let onChunk {
            return try await streamGeminiRequest(request, onChunk: onChunk)
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.networkError("Invalid response")
        }

        guard httpResponse.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw AIServiceError.networkError("HTTP \(httpResponse.statusCode): \(body.prefix(300))")
        }

        let result = try JSONDecoder().decode(GeminiResponse.self, from: data)
        return result.candidates?.first?.content?.parts?.first?.text ?? ""
    }

    private func streamGeminiRequest(_ request: URLRequest, onChunk: @escaping (String) -> Void) async throws -> String {
        let (bytes, response) = try await URLSession.shared.bytes(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw AIServiceError.networkError("Stream HTTP error")
        }

        var fullText = ""
        for try await line in bytes.lines {
            guard line.hasPrefix("data: "), !line.hasPrefix("data: [DONE]") else { continue }
            let json = line.dropFirst(6)
            guard let data = json.data(using: .utf8) else { continue }
            if let chunk = try? JSONDecoder().decode(GeminiStreamChunk.self, from: data),
               let text = chunk.candidates?.first?.content?.parts?.first?.text {
                fullText += text
                onChunk(text)
            }
        }
        return fullText
    }

    // MARK: - Helpers

    private func parseJSONResponse<T: Decodable>(_ text: String) throws -> T {
        // Strip markdown code blocks if present
        var json = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if json.hasPrefix("```") {
            if let start = json.firstIndex(of: "\n") {
                json = String(json[json.index(after: start)...])
            }
            if json.hasSuffix("```") {
                json = String(json.dropLast(3))
            }
            json = json.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        guard let data = json.data(using: .utf8) else {
            throw AIServiceError.parseError("Data conversion failed")
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func buildSystemPrompt(context: AIChatContext) -> String {
        """
        You are a helpful study/work coach assistant. The user is following a plan called "\(context.planName)". They are on Day \(context.currentDay) of \(context.totalDays). Help them stay on track.
        """
    }
}

// MARK: - Gemini Response Models

private struct GeminiResponse: Codable {
    let candidates: [Candidate]?
    struct Candidate: Codable {
        let content: Content?
        struct Content: Codable {
            let parts: [Part]?
            struct Part: Codable {
                let text: String?
            }
        }
    }
}

private struct GeminiStreamChunk: Codable {
    let candidates: [GeminiResponse.Candidate]?
}
