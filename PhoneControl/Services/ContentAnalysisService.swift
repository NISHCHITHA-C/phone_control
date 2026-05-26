import Foundation

/// Analyzes content URLs and metadata to classify them into categories.
/// Used by both the main app and the Network Extension via shared UserDefaults.
final class ContentAnalysisService {
    static let shared = ContentAnalysisService()
    private let aiService = AIService()

    private init() {}

    func analyze(url: String, title: String = "", description: String = "") async -> ContentAnalysisResult {
        let platform = detectPlatform(from: url)
        let videoId = extractVideoId(from: url, platform: platform)

        var category: ContentCategory?
        var finalTitle = title

        if let id = videoId, platform == .youtube, !id.isEmpty {
            if let metadata = try? await YouTubeService().getVideoMetadata(videoId: id) {
                finalTitle = metadata.title
                category = await aiService.classifyContent(
                    title: metadata.title,
                    description: metadata.description,
                    url: url
                )
            }
        }

        if category == nil {
            category = classifyByKeywords(url: url, title: finalTitle, description: description)
        }

        return ContentAnalysisResult(
            url: url,
            platform: platform,
            videoId: videoId,
            title: finalTitle,
            detectedCategory: category
        )
    }

    func classifyByKeywords(url: String, title: String, description: String) -> ContentCategory? {
        let text = (url + " " + title + " " + description).lowercased()
        var bestMatch: (category: ContentCategory, count: Int)?

        for category in ContentCategory.allCases {
            let matchCount = category.keywords.filter { text.contains($0) }.count
            if matchCount > 0 {
                if bestMatch == nil || matchCount > bestMatch!.count {
                    bestMatch = (category, matchCount)
                }
            }
        }

        return bestMatch?.category
    }

    func detectPlatform(from url: String) -> WatchSession.Platform {
        let lower = url.lowercased()
        if lower.contains("youtube.com") || lower.contains("youtu.be") {
            return .youtube
        } else if lower.contains("instagram.com") {
            return .instagram
        } else if lower.contains("tiktok.com") {
            return .tiktok
        }
        return .unknown
    }

    func extractVideoId(from url: String, platform: WatchSession.Platform) -> String? {
        switch platform {
        case .youtube:
            if let range = url.range(of: "v=") {
                let after = String(url[range.upperBound...])
                return String(after.prefix(while: { $0 != "&" && $0 != "#" }))
            }
            if url.contains("youtu.be/") || url.contains("shorts/") {
                let components = url.components(separatedBy: "/")
                return components.last?.components(separatedBy: "?").first
            }
        case .instagram:
            if url.contains("/reel/") || url.contains("/reels/") {
                let components = url.components(separatedBy: "/")
                if let reelIndex = components.firstIndex(where: { $0 == "reel" || $0 == "reels" }) {
                    return components[safe: reelIndex + 1]
                }
            }
        default:
            break
        }
        return nil
    }
}

struct ContentAnalysisResult {
    let url: String
    let platform: WatchSession.Platform
    let videoId: String?
    let title: String
    let detectedCategory: ContentCategory?
}

extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
