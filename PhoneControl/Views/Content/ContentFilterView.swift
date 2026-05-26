import SwiftUI

struct ContentFilterView: View {
    @EnvironmentObject var filterViewModel: FilterViewModel
    @EnvironmentObject var goalViewModel: GoalViewModel
    @EnvironmentObject var appState: AppState
    @StateObject private var screenTimeService = ScreenTimeService.shared

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    vpnSection
                    screenTimeSection
                    platformSection
                    blockedListSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Content Filter")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var vpnSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Network Filter (VPN)", systemImage: "network.badge.shield.half.filled")
                .font(.headline)

            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Filter Status")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text(statusDescription)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    statusIndicator
                }

                if filterViewModel.isConnecting {
                    ProgressView("Activating filter...")
                        .font(.caption)
                } else {
                    Button(action: {
                        Task {
                            await filterViewModel.toggleVPN(goals: goalViewModel.goals)
                        }
                    }) {
                        HStack {
                            Image(systemName: filterViewModel.isVPNEnabled ? "stop.fill" : "play.fill")
                            Text(filterViewModel.isVPNEnabled ? "Stop Filter" : "Start Filter")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(filterViewModel.isVPNEnabled ? .red : .purple)
                    .disabled(goalViewModel.activeGoal == nil)
                }

                if goalViewModel.activeGoal == nil {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text("Set an active goal before enabling the filter")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)

            Text("The filter monitors network traffic to identify and block content not aligned with your goals. A VPN profile is installed on your device.")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 4)
        }
    }

    private var screenTimeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Screen Time Integration", systemImage: "hourglass")
                .font(.headline)

            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Daily App Limits")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text(screenTimeService.isAuthorized ? "Authorized" : "Not authorized")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Circle()
                        .fill(screenTimeService.isAuthorized ? Color.green : Color.orange)
                        .frame(width: 10, height: 10)
                }

                if !screenTimeService.isAuthorized {
                    Button("Authorize Screen Time") {
                        Task {
                            await screenTimeService.requestAuthorization()
                        }
                    }
                    .font(.subheadline)
                    .foregroundColor(.purple)
                }

                if screenTimeService.isAuthorized, let goal = goalViewModel.activeGoal {
                    Button("Set \(goal.dailyWatchLimitMinutes) min daily limit") {
                        screenTimeService.setDailyLimit(minutes: goal.dailyWatchLimitMinutes, for: goal)
                    }
                    .font(.subheadline)
                    .foregroundColor(.purple)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
        }
    }

    private var platformSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Monitored Platforms", systemImage: "apps.iphone")
                .font(.headline)

            ForEach([
                ("YouTube", "play.rectangle.fill", Color.red, "Shorts & regular videos"),
                ("Instagram", "camera.fill", Color.purple, "Reels & stories"),
                ("TikTok", "music.note", Color.black, "Short-form videos")
            ], id: \.0) { name, icon, color, subtitle in
                HStack {
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .frame(width: 30)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(name)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title3)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            }
        }
    }

    private var blockedListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Active Blocking Rules", systemImage: "list.bullet.rectangle.fill")
                .font(.headline)

            if let goal = goalViewModel.activeGoal {
                VStack(spacing: 8) {
                    ForEach(goal.blockedCategories, id: \.self) { cat in
                        HStack {
                            Text(cat.emoji)
                            Text(cat.rawValue)
                                .font(.subheadline)
                            Spacer()
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.red.opacity(0.06))
                        .cornerRadius(10)
                    }
                }
            } else {
                Text("No active goal — set a goal to configure blocking rules")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
            }
        }
    }

    private var statusDescription: String {
        switch filterViewModel.vpnStatus {
        case .connected: return "Active — filtering content"
        case .connecting: return "Connecting..."
        case .disconnecting: return "Disconnecting..."
        case .disconnected: return "Inactive — all content passes through"
        case .invalid: return "Configuration error"
        case .reasserting: return "Reconnecting..."
        @unknown default: return "Unknown"
        }
    }

    private var statusIndicator: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(filterViewModel.isVPNEnabled ? Color.green : Color.gray)
                .frame(width: 10, height: 10)
                .overlay(
                    filterViewModel.isVPNEnabled ?
                    Circle()
                        .stroke(Color.green.opacity(0.3), lineWidth: 4)
                        .scaleEffect(1.5)
                        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: filterViewModel.isVPNEnabled)
                    : nil
                )
            Text(filterViewModel.isVPNEnabled ? "ON" : "OFF")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(filterViewModel.isVPNEnabled ? .green : .secondary)
        }
    }
}
