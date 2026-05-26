import Foundation

final class AIService {
    private let apiKey: String
    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model = "claude-sonnet-4-6"

    init() {
        self.apiKey = UserDefaults.standard.string(forKey: "claudeAPIKey") ?? ""
    }

    func getSuggestions(for goal: Goal) async throws -> [ContentSuggestion] {
        guard !apiKey.isEmpty else {
            return makeFallbackSuggestions(for: goal)
        }

        let prompt = buildSuggestionsPrompt(for: goal)
        let response = try await callClaude(prompt: prompt)
        return parseSuggestionsResponse(response, goal: goal)
    }

    func classifyContent(title: String, description: String, url: String) async -> ContentCategory? {
        guard !apiKey.isEmpty else {
            return classifyLocally(title: title, description: description)
        }

        let prompt = """
        Classify this social media content into exactly one category.

        Title: \(title)
        Description: \(description)
        URL: \(url)

        Categories: \(ContentCategory.allCases.map { $0.rawValue }.joined(separator: ", "))

        Respond with ONLY the category name, nothing else.
        """

        guard let response = try? await callClaude(prompt: prompt) else {
            return classifyLocally(title: title, description: description)
        }

        let trimmed = response.trimmingCharacters(in: .whitespacesAndNewlines)
        return ContentCategory.allCases.first { $0.rawValue.lowercased() == trimmed.lowercased() }
    }

    func analyzeGoalAlignment(session: WatchSession, goal: Goal) async -> Double {
        guard let category = session.detectedCategory else { return 0.0 }
        if goal.targetCategories.contains(category) { return 1.0 }
        if goal.blockedCategories.contains(category) { return 0.0 }
        return 0.5
    }

    private func callClaude(prompt: String) async throws -> String {
        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let body: [String: Any] = [
            "model": model,
            "max_tokens": 1024,
            "messages": [["role": "user", "content": prompt]]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let content = (json?["content"] as? [[String: Any]])?.first
        return content?["text"] as? String ?? ""
    }

    private func buildSuggestionsPrompt(for goal: Goal) -> String {
        """
        You are a content recommendation assistant helping someone achieve their personal goals.

        User's Goal: \(goal.title)
        Goal Description: \(goal.description)
        Target Content Categories: \(goal.targetCategories.map { $0.rawValue }.joined(separator: ", "))

        Generate 6 specific YouTube video/channel recommendations that would directly help with this goal.
        Format as JSON array with these fields per item:
        - title: specific video or channel name
        - channelName: creator/channel name
        - description: why this helps the goal (1 sentence)
        - category: one of the target categories
        - searchQuery: YouTube search query to find it
        - duration: estimated video length

        Return ONLY the JSON array, no other text.
        """
    }

    private func parseSuggestionsResponse(_ response: String, goal: Goal) -> [ContentSuggestion] {
        guard let data = response.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return makeFallbackSuggestions(for: goal)
        }

        return json.compactMap { item -> ContentSuggestion? in
            guard let title = item["title"] as? String,
                  let channel = item["channelName"] as? String,
                  let desc = item["description"] as? String,
                  let catName = item["category"] as? String,
                  let query = item["searchQuery"] as? String else {
                return nil
            }

            let category = ContentCategory.allCases.first { $0.rawValue == catName }
                ?? goal.targetCategories.first ?? .education
            let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

            return ContentSuggestion(
                title: title,
                channelName: channel,
                thumbnailURL: "",
                contentURL: "https://www.youtube.com/results?search_query=\(encoded)",
                platform: .youtube,
                category: category,
                relevanceScore: Double.random(in: 0.8...1.0),
                goalAlignment: goal.title,
                description: desc,
                duration: item["duration"] as? String ?? "Unknown"
            )
        }
    }

    private func classifyLocally(title: String, description: String) -> ContentCategory? {
        let text = (title + " " + description).lowercased()
        return ContentCategory.allCases.first { category in
            category.keywords.contains { text.contains($0) }
        }
    }

    private func makeFallbackSuggestions(for goal: Goal) -> [ContentSuggestion] {
        goal.targetCategories.prefix(3).map { category in
            ContentSuggestion(
                title: "Top \(category.rawValue) Content",
                channelName: "Search on YouTube",
                thumbnailURL: "",
                contentURL: "https://www.youtube.com/results?search_query=\(category.rawValue.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")",
                platform: .youtube,
                category: category,
                relevanceScore: 0.7,
                goalAlignment: goal.title,
                description: "Find goal-aligned content in \(category.rawValue)",
                duration: "Varies"
            )
        }
    }
}
