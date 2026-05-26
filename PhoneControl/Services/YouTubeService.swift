import Foundation

final class YouTubeService {
    private let apiKey: String
    private let baseURL = "https://www.googleapis.com/youtube/v3"

    init() {
        self.apiKey = UserDefaults.standard.string(forKey: "youtubeAPIKey") ?? ""
    }

    func searchVideos(for goal: Goal) async throws -> [ContentSuggestion] {
        guard !apiKey.isEmpty else {
            return []
        }

        var allSuggestions: [ContentSuggestion] = []

        for category in goal.targetCategories.prefix(2) {
            let query = buildSearchQuery(category: category, goal: goal)
            if let videos = try? await fetchVideos(query: query, category: category, goal: goal) {
                allSuggestions.append(contentsOf: videos)
            }
        }

        return allSuggestions
    }

    func getVideoMetadata(videoId: String) async throws -> (title: String, category: String, description: String)? {
        guard !apiKey.isEmpty else { return nil }

        let url = URL(string: "\(baseURL)/videos?part=snippet,topicDetails&id=\(videoId)&key=\(apiKey)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

        guard let items = json?["items"] as? [[String: Any]],
              let first = items.first,
              let snippet = first["snippet"] as? [String: Any] else {
            return nil
        }

        let title = snippet["title"] as? String ?? ""
        let description = snippet["description"] as? String ?? ""
        let categoryId = snippet["categoryId"] as? String ?? ""

        return (title, categoryId, description)
    }

    private func fetchVideos(query: String, category: ContentCategory, goal: Goal) async throws -> [ContentSuggestion] {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString = "\(baseURL)/search?part=snippet&q=\(encoded)&type=video&videoDuration=medium&relevanceLanguage=en&maxResults=5&key=\(apiKey)"

        guard let url = URL(string: urlString) else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let items = json?["items"] as? [[String: Any]] ?? []

        return items.compactMap { item -> ContentSuggestion? in
            guard let snippet = item["snippet"] as? [String: Any],
                  let videoId = (item["id"] as? [String: Any])?["videoId"] as? String else {
                return nil
            }

            let title = snippet["title"] as? String ?? ""
            let channelName = snippet["channelTitle"] as? String ?? ""
            let description = snippet["description"] as? String ?? ""
            let thumbnails = snippet["thumbnails"] as? [String: Any]
            let thumbnail = (thumbnails?["high"] as? [String: Any])?["url"] as? String ?? ""

            return ContentSuggestion(
                title: title,
                channelName: channelName,
                thumbnailURL: thumbnail,
                contentURL: "https://www.youtube.com/watch?v=\(videoId)",
                platform: .youtube,
                category: category,
                relevanceScore: 0.85,
                goalAlignment: goal.title,
                description: description.isEmpty ? "Goal-aligned content" : description,
                duration: "Watch now"
            )
        }
    }

    private func buildSearchQuery(category: ContentCategory, goal: Goal) -> String {
        let base = category.keywords.prefix(3).joined(separator: " ")
        return "\(base) \(goal.title.lowercased()) tutorial guide"
    }
}
