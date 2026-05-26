import Foundation
import SwiftUI

struct Goal: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var description: String
    var emoji: String
    var targetCategories: [ContentCategory]
    var blockedCategories: [ContentCategory]
    var dailyWatchLimitMinutes: Int
    var isActive: Bool = true
    var createdAt: Date = Date()
    var color: GoalColor

    var progressPercentage: Double = 0.0
    var totalBlockedToday: Int = 0

    enum GoalColor: String, Codable, CaseIterable {
        case purple, blue, green, orange, red, pink, teal, indigo

        var color: Color {
            switch self {
            case .purple: return .purple
            case .blue: return .blue
            case .green: return .green
            case .orange: return .orange
            case .red: return .red
            case .pink: return .pink
            case .teal: return .teal
            case .indigo: return .indigo
            }
        }
    }
}

extension Goal {
    static let presets: [Goal] = [
        Goal(
            title: "Tech & Programming",
            description: "Learn coding, software development, and technology",
            emoji: "💻",
            targetCategories: [.programming, .technology, .tutorials],
            blockedCategories: [.gaming, .gossip, .entertainment],
            dailyWatchLimitMinutes: 60,
            color: .blue
        ),
        Goal(
            title: "Health & Fitness",
            description: "Workouts, nutrition, and healthy lifestyle",
            emoji: "💪",
            targetCategories: [.fitness, .health, .nutrition, .wellness],
            blockedCategories: [.junkFood, .gaming, .entertainment],
            dailyWatchLimitMinutes: 45,
            color: .green
        ),
        Goal(
            title: "Business & Finance",
            description: "Entrepreneurship, investing, and financial literacy",
            emoji: "📈",
            targetCategories: [.business, .finance, .entrepreneurship, .productivity],
            blockedCategories: [.gaming, .entertainment, .gossip],
            dailyWatchLimitMinutes: 60,
            color: .purple
        ),
        Goal(
            title: "Creative Arts",
            description: "Design, art, music, and creative skills",
            emoji: "🎨",
            targetCategories: [.art, .music, .design, .photography],
            blockedCategories: [.gossip],
            dailyWatchLimitMinutes: 90,
            color: .orange
        ),
        Goal(
            title: "Science & Education",
            description: "Science, history, philosophy, and learning",
            emoji: "🔬",
            targetCategories: [.science, .education, .history, .philosophy],
            blockedCategories: [.entertainment, .gossip],
            dailyWatchLimitMinutes: 60,
            color: .teal
        )
    ]
}
