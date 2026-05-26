import Foundation

struct WatchSession: Identifiable, Codable {
    let id: UUID
    let platform: Platform
    let contentURL: String
    let contentTitle: String
    let detectedCategory: ContentCategory?
    let wasBlocked: Bool
    let startedAt: Date
    let durationSeconds: Int

    enum Platform: String, Codable {
        case youtube = "YouTube"
        case instagram = "Instagram"
        case tiktok = "TikTok"
        case unknown = "Unknown"

        var icon: String {
            switch self {
            case .youtube: return "play.rectangle.fill"
            case .instagram: return "camera.fill"
            case .tiktok: return "music.note"
            case .unknown: return "questionmark.circle"
            }
        }
    }
}

struct ContentSuggestion: Identifiable, Codable {
    let id: UUID
    let title: String
    let channelName: String
    let thumbnailURL: String
    let contentURL: String
    let platform: WatchSession.Platform
    let category: ContentCategory
    let relevanceScore: Double
    let goalAlignment: String
    let description: String
    let duration: String

    init(id: UUID = UUID(), title: String, channelName: String, thumbnailURL: String,
         contentURL: String, platform: WatchSession.Platform, category: ContentCategory,
         relevanceScore: Double, goalAlignment: String, description: String, duration: String) {
        self.id = id
        self.title = title
        self.channelName = channelName
        self.thumbnailURL = thumbnailURL
        self.contentURL = contentURL
        self.platform = platform
        self.category = category
        self.relevanceScore = relevanceScore
        self.goalAlignment = goalAlignment
        self.description = description
        self.duration = duration
    }
}

struct DailyStats: Codable {
    var date: Date
    var totalWatchMinutes: Int
    var blockedCount: Int
    var allowedCount: Int
    var categoryBreakdown: [String: Int]
    var platformBreakdown: [String: Int]
    var goalsAlignedPercentage: Double
}
