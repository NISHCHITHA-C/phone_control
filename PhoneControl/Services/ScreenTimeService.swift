import Foundation
import FamilyControls
import DeviceActivity
import ManagedSettings

@MainActor
final class ScreenTimeService: ObservableObject {
    static let shared = ScreenTimeService()
    private let center = AuthorizationCenter.shared
    private let store = ManagedSettingsStore()
    private let activityCenter = DeviceActivityCenter()

    @Published var isAuthorized = false
    @Published var dailyLimitSet = false

    private init() {}

    func requestAuthorization() async -> Bool {
        do {
            try await center.requestAuthorization(for: .individual)
            isAuthorized = true
            return true
        } catch {
            isAuthorized = false
            return false
        }
    }

    func setDailyLimit(minutes: Int, for goal: Goal) {
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )

        let activity = DeviceActivityName("PhoneControl.DailyLimit.\(goal.id)")

        let threshold = DateComponents(minute: minutes)
        let event = DeviceActivityEvent(threshold: threshold)

        do {
            try activityCenter.startMonitoring(
                activity,
                during: schedule,
                events: ["limit": event]
            )
            dailyLimitSet = true
        } catch {
            print("Could not set device activity limit: \(error)")
        }
    }

    func enableDistractingAppBlocking(blockedCategories: [ContentCategory]) {
        // Block apps during focus periods based on categories
        // Note: Requires Family Controls entitlement
        // This demonstrates the API - actual app selection requires UI picker
    }

    func clearAllRestrictions() {
        store.clearAllSettings()
        activityCenter.stopMonitoring(DeviceActivityCenter.activities)
        dailyLimitSet = false
    }
}
