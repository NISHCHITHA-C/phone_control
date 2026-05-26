import SwiftUI
import Combine

@MainActor
final class GoalViewModel: ObservableObject {
    @Published var goals: [Goal] = []
    @Published var activeGoal: Goal?
    @Published var isLoading = false

    private let dataManager = DataManager.shared

    init() {
        loadGoals()
    }

    func loadGoals() {
        goals = dataManager.loadGoals()
        activeGoal = goals.first(where: { $0.isActive })
    }

    func addGoal(_ goal: Goal) {
        goals.append(goal)
        saveGoals()
        if activeGoal == nil {
            setActiveGoal(goal)
        }
    }

    func updateGoal(_ goal: Goal) {
        if let index = goals.firstIndex(where: { $0.id == goal.id }) {
            goals[index] = goal
            saveGoals()
            if activeGoal?.id == goal.id {
                activeGoal = goal
            }
        }
    }

    func deleteGoal(_ goal: Goal) {
        goals.removeAll { $0.id == goal.id }
        saveGoals()
        if activeGoal?.id == goal.id {
            activeGoal = goals.first(where: { $0.isActive })
        }
    }

    func setActiveGoal(_ goal: Goal) {
        for i in goals.indices {
            goals[i].isActive = goals[i].id == goal.id
        }
        activeGoal = goal
        saveGoals()
        NotificationCenter.default.post(name: .goalChanged, object: goal)
    }

    func shouldBlock(category: ContentCategory) -> Bool {
        guard let active = activeGoal else { return false }
        return active.blockedCategories.contains(category)
    }

    func isTargetContent(category: ContentCategory) -> Bool {
        guard let active = activeGoal else { return false }
        return active.targetCategories.contains(category)
    }

    private func saveGoals() {
        dataManager.saveGoals(goals)
    }
}

extension Notification.Name {
    static let goalChanged = Notification.Name("goalChanged")
}
