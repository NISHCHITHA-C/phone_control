import Foundation

final class DataManager {
    static let shared = DataManager()
    private let defaults = UserDefaults(suiteName: "group.com.yourname.phonecontrol")!

    private init() {}

    // MARK: - Goals
    func saveGoals(_ goals: [Goal]) {
        if let data = try? JSONEncoder().encode(goals) {
            defaults.set(data, forKey: "goals")
        }
    }

    func loadGoals() -> [Goal] {
        guard let data = defaults.data(forKey: "goals"),
              let goals = try? JSONDecoder().decode([Goal].self, from: data) else {
            return []
        }
        return goals
    }

    // MARK: - Sessions
    func saveSession(_ session: WatchSession) {
        var sessions = loadAllSessions()
        sessions.insert(session, at: 0)
        let trimmed = Array(sessions.prefix(500))
        if let data = try? JSONEncoder().encode(trimmed) {
            defaults.set(data, forKey: "watchSessions")
        }
    }

    func loadTodaySessions() -> [WatchSession] {
        let calendar = Calendar.current
        return loadAllSessions().filter { calendar.isDateInToday($0.startedAt) }
    }

    func loadAllSessions() -> [WatchSession] {
        guard let data = defaults.data(forKey: "watchSessions"),
              let sessions = try? JSONDecoder().decode([WatchSession].self, from: data) else {
            return []
        }
        return sessions
    }

    func clearSessions() {
        defaults.removeObject(forKey: "watchSessions")
    }

    // MARK: - Filter Rules (shared with Network Extension)
    func saveFilterRules(blocked: [String], allowed: [String]) {
        defaults.set(blocked, forKey: "blockedKeywords")
        defaults.set(allowed, forKey: "allowedKeywords")
        defaults.synchronize()
    }

    func loadFilterRules() -> (blocked: [String], allowed: [String]) {
        let blocked = defaults.stringArray(forKey: "blockedKeywords") ?? []
        let allowed = defaults.stringArray(forKey: "allowedKeywords") ?? []
        return (blocked, allowed)
    }

    // MARK: - Settings
    func saveSetting<T: Codable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    func loadSetting<T: Codable>(_ type: T.Type, key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}
