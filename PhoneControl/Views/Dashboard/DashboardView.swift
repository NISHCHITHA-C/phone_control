import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var goalViewModel: GoalViewModel
    @EnvironmentObject var filterViewModel: FilterViewModel
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    filterToggleCard
                    statsSection
                    recentActivitySection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("FocusFlow")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.purple)
                    }
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let goal = goalViewModel.activeGoal {
                HStack {
                    Text(goal.emoji)
                        .font(.system(size: 40))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Active Goal")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(goal.title)
                            .font(.title2)
                            .fontWeight(.bold)
                        Text(goal.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    Spacer()
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(goal.color.color.opacity(0.15))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(goal.color.color.opacity(0.3), lineWidth: 1)
                        )
                )
            } else {
                NavigationLink(destination: GoalListView()) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.purple)
                        Text("Set your first goal to get started")
                            .font(.subheadline)
                            .foregroundColor(.purple)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.purple)
                    }
                    .padding()
                    .background(Color.purple.opacity(0.1))
                    .cornerRadius(16)
                }
            }
        }
    }

    private var filterToggleCard: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Content Filter")
                    .font(.headline)
                Text(filterViewModel.isVPNEnabled ? "Active — blocking distractions" : "Tap to activate filter")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if filterViewModel.isConnecting {
                ProgressView()
                    .scaleEffect(0.9)
            } else {
                Toggle("", isOn: Binding(
                    get: { filterViewModel.isVPNEnabled },
                    set: { _ in
                        Task {
                            await filterViewModel.toggleVPN(goals: goalViewModel.goals)
                        }
                    }
                ))
                .labelsHidden()
                .tint(.purple)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(filterViewModel.isVPNEnabled ? Color.green.opacity(0.1) : Color(.secondarySystemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(filterViewModel.isVPNEnabled ? Color.green.opacity(0.4) : Color.clear, lineWidth: 1)
                )
        )
    }

    private var statsSection: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(
                title: "Blocked Today",
                value: "\(filterViewModel.totalBlockedToday)",
                icon: "shield.fill",
                color: .red
            )
            StatCard(
                title: "Allowed",
                value: "\(filterViewModel.totalAllowedToday)",
                icon: "checkmark.circle.fill",
                color: .green
            )
            StatCard(
                title: "Watch Time",
                value: "\(filterViewModel.dailyStats?.totalWatchMinutes ?? 0)m",
                icon: "clock.fill",
                color: .blue
            )
            StatCard(
                title: "Goal Aligned",
                value: "\(Int(filterViewModel.dailyStats?.goalsAlignedPercentage ?? 0))%",
                icon: "target",
                color: .purple
            )
        }
    }

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.headline)
                .padding(.horizontal, 2)

            if filterViewModel.recentSessions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "play.circle")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)
                    Text("No activity yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Enable the filter and start watching content")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(30)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(filterViewModel.recentSessions.prefix(10)) { session in
                        SessionRow(session: session)
                    }
                }
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

struct SessionRow: View {
    let session: WatchSession

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: session.wasBlocked ? "xmark.circle.fill" : "checkmark.circle.fill")
                .foregroundColor(session.wasBlocked ? .red : .green)
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text(session.contentTitle.isEmpty ? session.contentURL : session.contentTitle)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(session.platform.rawValue)
                    if let cat = session.detectedCategory {
                        Text("· \(cat.emoji) \(cat.rawValue)")
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }

            Spacer()

            Text(session.wasBlocked ? "Blocked" : "Allowed")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(session.wasBlocked ? .red : .green)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background((session.wasBlocked ? Color.red : Color.green).opacity(0.1))
                .cornerRadius(8)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}
