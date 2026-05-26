import DeviceActivity
import ManagedSettings
import UserNotifications
import Foundation

final class FocusFlowActivityMonitor: DeviceActivityMonitor {
    private let store = ManagedSettingsStore()
    private let defaults = UserDefaults(suiteName: "group.com.yourname.phonecontrol")

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        defaults?.set(Date(), forKey: "monitoringStartedAt")
        defaults?.set(0, forKey: "sessionBlockCount")
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        let blocked = defaults?.integer(forKey: "sessionBlockCount") ?? 0
        scheduleEndOfDaySummary(blockedCount: blocked)
        store.clearAllSettings()
    }

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)

        // Notify user they've hit their daily content limit
        let content = UNMutableNotificationContent()
        content.title = "Daily Limit Reached"
        content.body = "You've hit your goal-aligned content limit for today. Take a break! 🧘"
        content.sound = .default
        content.categoryIdentifier = "LIMIT_REACHED"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "limit-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    override func deviceActivityMonitor(
        _ monitor: DeviceActivityMonitor,
        intervalDidEnd interval: DeviceActivityName
    ) {
        super.deviceActivityMonitor(monitor, intervalDidEnd: interval)
    }

    private func scheduleEndOfDaySummary(blockedCount: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Daily Summary"
        content.body = "Today FocusFlow blocked \(blockedCount) distracting pieces of content. Keep it up! 🎯"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "summary-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }
}
