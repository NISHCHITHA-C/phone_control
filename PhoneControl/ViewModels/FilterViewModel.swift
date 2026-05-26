import SwiftUI
import NetworkExtension
import Combine

@MainActor
final class FilterViewModel: ObservableObject {
    @Published var isVPNEnabled = false
    @Published var totalBlockedToday = 0
    @Published var totalAllowedToday = 0
    @Published var recentSessions: [WatchSession] = []
    @Published var dailyStats: DailyStats?
    @Published var vpnStatus: NEVPNStatus = .disconnected
    @Published var isConnecting = false

    private var vpnManager: NETunnelProviderManager?
    private var statusObserver: Any?

    init() {
        loadTodayStats()
        setupVPNManager()
    }

    deinit {
        if let observer = statusObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    private func setupVPNManager() {
        Task {
            await loadVPNManager()
        }
    }

    func loadVPNManager() async {
        do {
            let managers = try await NETunnelProviderManager.loadAllFromPreferences()
            if let existing = managers.first {
                vpnManager = existing
            } else {
                vpnManager = NETunnelProviderManager()
            }

            if let manager = vpnManager {
                vpnStatus = manager.connection.status
                isVPNEnabled = vpnStatus == .connected

                statusObserver = NotificationCenter.default.addObserver(
                    forName: .NEVPNStatusDidChange,
                    object: manager.connection,
                    queue: .main
                ) { [weak self] _ in
                    Task { @MainActor in
                        self?.vpnStatus = manager.connection.status
                        self?.isVPNEnabled = manager.connection.status == .connected
                    }
                }
            }
        } catch {
            print("Error loading VPN manager: \(error)")
        }
    }

    func toggleVPN(goals: [Goal]) async {
        guard !isConnecting else { return }
        isConnecting = true
        defer { isConnecting = false }

        if isVPNEnabled {
            await disconnectVPN()
        } else {
            await connectVPN(goals: goals)
        }
    }

    private func connectVPN(goals: [Goal]) async {
        guard let manager = vpnManager else { return }

        let proto = NETunnelProviderProtocol()
        proto.providerBundleIdentifier = "com.yourname.phonecontrol.ContentFilter"
        proto.serverAddress = "PhoneControl Filter"
        proto.providerConfiguration = buildProviderConfig(goals: goals)

        manager.protocolConfiguration = proto
        manager.localizedDescription = "FocusFlow Content Filter"
        manager.isEnabled = true

        do {
            try await manager.saveToPreferences()
            try manager.connection.startVPNTunnel(options: [
                "goals": encodeGoals(goals) as AnyObject
            ])
        } catch {
            print("Failed to connect VPN: \(error)")
        }
    }

    private func disconnectVPN() async {
        vpnManager?.connection.stopVPNTunnel()
    }

    private func buildProviderConfig(goals: [Goal]) -> [String: Any] {
        let activeGoal = goals.first(where: { $0.isActive })
        let blockedKeywords = activeGoal?.blockedCategories.flatMap { $0.keywords } ?? []
        let allowedKeywords = activeGoal?.targetCategories.flatMap { $0.keywords } ?? []

        return [
            "blockedKeywords": blockedKeywords,
            "allowedKeywords": allowedKeywords,
            "blockedCategories": activeGoal?.blockedCategories.map { $0.rawValue } ?? [],
            "targetCategories": activeGoal?.targetCategories.map { $0.rawValue } ?? []
        ]
    }

    private func encodeGoals(_ goals: [Goal]) -> String {
        let data = try? JSONEncoder().encode(goals)
        return String(data: data ?? Data(), encoding: .utf8) ?? ""
    }

    func recordSession(_ session: WatchSession) {
        recentSessions.insert(session, at: 0)
        if recentSessions.count > 100 {
            recentSessions = Array(recentSessions.prefix(100))
        }
        if session.wasBlocked {
            totalBlockedToday += 1
        } else {
            totalAllowedToday += 1
        }
        DataManager.shared.saveSession(session)
        updateDailyStats()
    }

    private func loadTodayStats() {
        recentSessions = DataManager.shared.loadTodaySessions()
        totalBlockedToday = recentSessions.filter { $0.wasBlocked }.count
        totalAllowedToday = recentSessions.filter { !$0.wasBlocked }.count
        updateDailyStats()
    }

    private func updateDailyStats() {
        let total = totalBlockedToday + totalAllowedToday
        let aligned = total > 0 ? Double(totalAllowedToday) / Double(total) * 100 : 100

        var categoryBreakdown: [String: Int] = [:]
        var platformBreakdown: [String: Int] = [:]

        for session in recentSessions {
            if let cat = session.detectedCategory {
                categoryBreakdown[cat.rawValue, default: 0] += 1
            }
            platformBreakdown[session.platform.rawValue, default: 0] += 1
        }

        dailyStats = DailyStats(
            date: Date(),
            totalWatchMinutes: recentSessions.reduce(0) { $0 + $1.durationSeconds } / 60,
            blockedCount: totalBlockedToday,
            allowedCount: totalAllowedToday,
            categoryBreakdown: categoryBreakdown,
            platformBreakdown: platformBreakdown,
            goalsAlignedPercentage: aligned
        )
    }
}
