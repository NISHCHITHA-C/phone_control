import Foundation

enum ContentCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    // Productive
    case programming = "Programming"
    case technology = "Technology"
    case tutorials = "Tutorials"
    case education = "Education"
    case science = "Science"
    case history = "History"
    case philosophy = "Philosophy"
    case business = "Business"
    case finance = "Finance"
    case entrepreneurship = "Entrepreneurship"
    case productivity = "Productivity"
    case fitness = "Fitness"
    case health = "Health"
    case nutrition = "Nutrition"
    case wellness = "Wellness"
    case art = "Art"
    case music = "Music"
    case design = "Design"
    case photography = "Photography"
    case cooking = "Cooking"
    case language = "Language Learning"
    case news = "News & Current Events"
    case selfImprovement = "Self Improvement"

    // Distracting
    case gaming = "Gaming"
    case entertainment = "Entertainment"
    case gossip = "Gossip & Drama"
    case junkFood = "Junk Food"
    case memes = "Memes"
    case sports = "Sports"
    case fashion = "Fashion"
    case travel = "Travel"
    case comedy = "Comedy"
    case beauty = "Beauty"
    case celebrity = "Celebrity"
    case prank = "Pranks"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .programming: return "💻"
        case .technology: return "⚙️"
        case .tutorials: return "📚"
        case .education: return "🎓"
        case .science: return "🔬"
        case .history: return "📜"
        case .philosophy: return "🧠"
        case .business: return "💼"
        case .finance: return "💰"
        case .entrepreneurship: return "🚀"
        case .productivity: return "⚡"
        case .fitness: return "💪"
        case .health: return "❤️"
        case .nutrition: return "🥗"
        case .wellness: return "🧘"
        case .art: return "🎨"
        case .music: return "🎵"
        case .design: return "✏️"
        case .photography: return "📷"
        case .cooking: return "🍳"
        case .language: return "🌍"
        case .news: return "📰"
        case .selfImprovement: return "⭐"
        case .gaming: return "🎮"
        case .entertainment: return "🎭"
        case .gossip: return "💬"
        case .junkFood: return "🍔"
        case .memes: return "😂"
        case .sports: return "⚽"
        case .fashion: return "👗"
        case .travel: return "✈️"
        case .comedy: return "😄"
        case .beauty: return "💄"
        case .celebrity: return "⭐"
        case .prank: return "🎭"
        }
    }

    var isProductive: Bool {
        switch self {
        case .programming, .technology, .tutorials, .education, .science, .history,
             .philosophy, .business, .finance, .entrepreneurship, .productivity,
             .fitness, .health, .nutrition, .wellness, .art, .music, .design,
             .photography, .cooking, .language, .news, .selfImprovement:
            return true
        default:
            return false
        }
    }

    var keywords: [String] {
        switch self {
        case .programming: return ["code", "programming", "software", "developer", "python", "swift", "javascript", "tutorial", "github", "algorithm", "data structure"]
        case .technology: return ["tech", "technology", "AI", "machine learning", "robotics", "gadget", "innovation", "startup"]
        case .tutorials: return ["tutorial", "how to", "learn", "guide", "tips", "tricks", "explained"]
        case .education: return ["education", "learn", "study", "school", "university", "knowledge", "lecture"]
        case .science: return ["science", "physics", "chemistry", "biology", "experiment", "research", "space", "NASA"]
        case .fitness: return ["workout", "exercise", "fitness", "gym", "training", "bodybuilding", "cardio", "yoga"]
        case .health: return ["health", "medical", "wellness", "doctor", "medicine", "mental health"]
        case .business: return ["business", "entrepreneur", "startup", "company", "strategy", "marketing", "sales"]
        case .finance: return ["finance", "investing", "stocks", "crypto", "money", "wealth", "budget", "economy"]
        case .gaming: return ["gaming", "game", "gamer", "esports", "playstation", "xbox", "nintendo", "twitch"]
        case .entertainment: return ["entertainment", "movie", "series", "show", "celebrity", "Hollywood"]
        case .gossip: return ["drama", "gossip", "beef", "tea", "exposed", "caught", "cheating", "fight"]
        case .memes: return ["meme", "funny", "lol", "trending", "viral", "hilarious"]
        default: return [rawValue.lowercased()]
        }
    }
}
