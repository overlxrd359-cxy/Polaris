import Foundation

// MARK: - OpenAI Provider

struct OpenAIProvider: AIServiceProtocol {
    let provider: AIProvider = .openai
    let apiKey: String
    let model: String
    let baseURL: String

    private var chatURL: URL {
        URL(string: "\(baseURL)/chat/completions")!
    }

    // MARK: - Parse Plan

    func parsePlan(text: String) async throws -> ParsedPlan {
        let systemPrompt = """
        You are a plan parsing assistant. Given a user's study/work plan in free text,
        extract the structure into a JSON format.

        Rules:
        1. Give the plan a concise, descriptive name.
        2. Break it into logical phases/modules. Each phase has: title, description, dayStart, dayEnd.
        3. Number days starting from 1. Estimate reasonable durations if not explicitly stated.
        4. If weeks are mentioned (e.g., "Week 1"), assume 7 days per week.
        5. If no time frame is given, estimate based on content complexity.
        6. Phases should be sequential and not overlap.
        7. Calculate totalDays as the max dayEnd across all phases.

        Return ONLY a JSON object with this exact structure:
        {
          "name": "Plan Name",
          "phases": [
            {
              "title": "Phase Title",
              "description": "What to do in this phase",
              "dayStart": 1,
              "dayEnd": 7
            }
          ],
          "totalDays": 30
        }
        """

        let messages: [[String: String]] = [
            ["role": "system", "content": systemPrompt],
            ["role": "user", "content": "Parse this plan into structured phases:\n\n\(text)"],
        ]

        let response = try await makeRequest(messages: messages, responseFormat: "json_object")

        guard let data = response.data(using: .utf8) else {
            throw AIServiceError.parseError("Failed to convert response to data")
        }

        let decoder = JSONDecoder()
        do {
            return try decoder.decode(ParsedPlan.self, from: data)
        } catch {
            throw AIServiceError.parseError("JSON decode failed: \(error.localizedDescription). Response: \(response.prefix(200))")
        }
    }

    // MARK: - Chat (Streaming)

    func chat(messages: [AIChatMessage], context: AIChatContext) async throws -> AsyncStream<String> {
        let systemPrompt = buildSystemPrompt(context: context)

        var apiMessages: [[String: String]] = [
            ["role": "system", "content": systemPrompt],
        ]
        for msg in messages {
            apiMessages.append(["role": msg.role.rawValue, "content": msg.content])
        }

        return AsyncStream { continuation in
            Task {
                do {
                    let streamMessages = apiMessages
                    let responseText = try await makeRequest(
                        messages: streamMessages,
                        stream: true,
                        onChunk: { chunk in
                            continuation.yield(chunk)
                        }
                    )
                    continuation.yield(responseText)
                    continuation.finish()
                } catch {
                    continuation.finish()
                }
            }
        }
    }

    // MARK: - Analyze Progress

    func analyzeProgress(todaySummary: String, context: AIChatContext) async throws -> AIAnalysisResult {
        let systemPrompt = """
        You are a supportive study/work coach. Analyze the user's daily progress and provide helpful feedback.

        Format your response as JSON:
        {
          "summary": "Brief 1-2 sentence analysis of today's progress",
          "suggestions": ["Suggestion 1", "Suggestion 2", "Suggestion 3"],
          "nextSteps": ["Next step 1", "Next step 2"],
          "encouragement": "A short encouraging message"
        }
        """

        let messages: [[String: String]] = [
            ["role": "system", "content": systemPrompt],
            ["role": "user", "content": """
            Plan: \(context.planName)
            Current Day: \(context.currentDay) of \(context.totalDays)
            Current Phase: \(context.currentPhase ?? "N/A")
            Progress: \(Int(context.progressPercent * 100))%

            Today's summary:
            \(todaySummary)
            """],
        ]

        let response = try await makeRequest(messages: messages, responseFormat: "json_object")

        guard let data = response.data(using: .utf8) else {
            throw AIServiceError.parseError("Failed to parse analysis response")
        }

        return try JSONDecoder().decode(AIAnalysisResult.self, from: data)
    }

    // MARK: - Analyze Daily Progress (Auto-Advance)

    func analyzeDailyProgress(
        todaySummary: String,
        phases: [PhaseProgressInfo],
        context: AIChatContext
    ) async throws -> DailyProgressResult {
        let phasesJSON = phases.map { p in
            """
            {
              "phaseIndex": \(p.index),
              "title": "\(p.title)",
              "description": "\(p.description)",
              "dayRange": "Day \(p.dayStart)-\(p.dayEnd)",
              "currentProgress": \(String(format: "%.2f", p.currentProgress)),
              "isActive": \(p.isActive)
            }
            """
        }.joined(separator: ",\n")

        let systemPrompt = """
        You are a precise study/work progress analyzer. Given the user's daily log and their plan phases,
        determine how much progress was made in each relevant phase.

        RULES:
        1. If the log mentions tasks that clearly belong to a phase, increase that phase's progress.
        2. Progress should be 0.0 to 1.0 (0% to 100%).
        3. Only update phases that were actually worked on — leave others unchanged.
        4. Estimate conservatively: a typical day's work on one phase is roughly 10-30% progress,
           depending on task difficulty and completeness.
        5. If a phase is fully completed, set progress to 1.0.
        6. Provide brief reasoning for each update.

        Return ONLY valid JSON:
        {
          "feedback": "Brief analysis of today's work (1-3 sentences, encouraging)",
          "phaseUpdates": [
            {"phaseIndex": 0, "newProgress": 0.35, "reasoning": "Completed closures and enums (~35% of Phase 1)"}
          ]
        }
        """

        let messages: [[String: String]] = [
            ["role": "system", "content": systemPrompt],
            ["role": "user", "content": """
            Plan: \(context.planName)
            Day: \(context.currentDay)/\(context.totalDays)
            Current Progress: \(Int(context.progressPercent * 100))%

            Plan Phases:
            [\(phasesJSON)]

            Today's Log:
            \(todaySummary)
            """],
        ]

        let response = try await makeRequest(messages: messages, responseFormat: "json_object")

        guard let data = response.data(using: .utf8) else {
            throw AIServiceError.parseError("Failed to parse daily progress response")
        }
        return try JSONDecoder().decode(DailyProgressResult.self, from: data)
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

        let systemPrompt = """
        You are a plan editing assistant. Given an existing structured study/work plan and the user's \
        modification instructions, return the modified plan in the same JSON format.

        RULES:
        1. Apply only the changes the user requests — keep everything else unchanged.
        2. If the user asks to add a phase, insert it at the correct position.
        3. If the user asks to remove/modify a phase, update it accordingly.
        4. If day durations change, adjust dayStart/dayEnd to keep phases sequential and non-overlapping.
        5. Recalculate totalDays as the max dayEnd across all phases.
        6. Keep phase titles and descriptions clear and concise.

        Existing plan:
        \(planJSON)

        Return ONLY a valid JSON object with this exact structure:
        {
          "name": "Plan Name",
          "phases": [
            {"title": "Phase Title", "description": "What to do", "dayStart": 1, "dayEnd": 7}
          ],
          "totalDays": 30
        }
        """

        let messages: [[String: String]] = [
            ["role": "system", "content": systemPrompt],
            ["role": "user", "content": instructions],
        ]

        let response = try await makeRequest(messages: messages, responseFormat: "json_object")

        guard let data = response.data(using: .utf8) else {
            throw AIServiceError.parseError("Failed to convert response to data")
        }

        let decoder = JSONDecoder()
        do {
            return try decoder.decode(ParsedPlan.self, from: data)
        } catch {
            throw AIServiceError.parseError("JSON decode failed: \(error.localizedDescription). Response: \(response.prefix(200))")
        }
    }

    // MARK: - HTTP Request

    private func makeRequest(
        messages: [[String: String]],
        responseFormat: String? = nil,
        stream: Bool = false,
        onChunk: ((String) -> Void)? = nil
    ) async throws -> String {
        var request = URLRequest(url: chatURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 120

        var body: [String: Any] = [
            "model": model,
            "messages": messages,
            "temperature": 0.7,
            "max_tokens": 4096,
        ]

        if let format = responseFormat {
            body["response_format"] = ["type": format]
        }

        if stream {
            body["stream"] = true
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        if stream, let onChunk {
            return try await streamRequest(request, onChunk: onChunk)
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.networkError("Invalid response type")
        }

        if httpResponse.statusCode == 429 {
            throw AIServiceError.rateLimited
        }

        guard httpResponse.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw AIServiceError.networkError("HTTP \(httpResponse.statusCode): \(body.prefix(200))")
        }

        let result = try JSONDecoder().decode(OpenAIChatResponse.self, from: data)
        return result.choices.first?.message.content ?? ""
    }

    private func streamRequest(_ request: URLRequest, onChunk: @escaping (String) -> Void) async throws -> String {
        let (bytes, response) = try await URLSession.shared.bytes(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw AIServiceError.networkError("Stream HTTP error")
        }

        var fullText = ""
        for try await line in bytes.lines {
            guard line.hasPrefix("data: "), !line.hasPrefix("data: [DONE]") else { continue }
            let json = line.dropFirst(6)
            guard let data = json.data(using: .utf8),
                  let chunk = try? JSONDecoder().decode(OpenAIStreamChunk.self, from: data),
                  let content = chunk.choices.first?.delta.content else { continue }
            fullText += content
            onChunk(content)
        }
        return fullText
    }

    private func buildSystemPrompt(context: AIChatContext) -> String {
        """
        You are a helpful study/work coach assistant for the Planer app.
        The user is following a plan called "\(context.planName)".
        They are on Day \(context.currentDay) of \(context.totalDays) (\(Int(context.progressPercent * 100))% complete).
        Current phase: \(context.currentPhase ?? "N/A").
        Help them stay on track, answer questions, and provide guidance.
        Be encouraging, specific, and practical.
        """
    }
}

// MARK: - OpenAI Response Models

private struct OpenAIChatResponse: Codable {
    let choices: [Choice]
    struct Choice: Codable {
        let message: Message
        struct Message: Codable {
            let content: String?
        }
    }
}

private struct OpenAIStreamChunk: Codable {
    let choices: [Choice]
    struct Choice: Codable {
        let delta: Delta
        struct Delta: Codable {
            let content: String?
        }
    }
}
