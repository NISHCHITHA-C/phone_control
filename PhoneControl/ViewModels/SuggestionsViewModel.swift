import SwiftUI
import Combine

@MainActor
final class SuggestionsViewModel: ObservableObject {
    @Published var suggestions: [ContentSuggestion] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var lastRefreshed: Date?

    private let aiService = AIService()
    private let youtubeService = YouTubeService()

    func refreshSuggestions(for goal: Goal?) async {
        guard let goal = goal else { return }
        isLoading = true
        errorMessage = nil

        do {
            async let aiSuggestions = aiService.getSuggestions(for: goal)
            async let youtubeSuggestions = youtubeService.searchVideos(for: goal)

            let (ai, yt) = try await (aiSuggestions, youtubeSuggestions)
            suggestions = (ai + yt).sorted { $0.relevanceScore > $1.relevanceScore }
            lastRefreshed = Date()
        } catch {
            errorMessage = "Could not load suggestions. Check your connection."
        }

        isLoading = false
    }

    func dismissSuggestion(_ suggestion: ContentSuggestion) {
        suggestions.removeAll { $0.id == suggestion.id }
    }
}
