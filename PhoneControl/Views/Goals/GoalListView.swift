import SwiftUI

struct GoalListView: View {
    @EnvironmentObject var goalViewModel: GoalViewModel
    @State private var showingAddGoal = false
    @State private var goalToEdit: Goal?

    var body: some View {
        NavigationView {
            Group {
                if goalViewModel.goals.isEmpty {
                    emptyState
                } else {
                    goalsList
                }
            }
            .navigationTitle("My Goals")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddGoal = true }) {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                }
            }
            .sheet(isPresented: $showingAddGoal) {
                AddGoalView()
            }
            .sheet(item: $goalToEdit) { goal in
                AddGoalView(editingGoal: goal)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 24) {
            Image(systemName: "target")
                .font(.system(size: 60))
                .foregroundColor(.purple)
            Text("Set Your Goals")
                .font(.title2)
                .fontWeight(.bold)
            Text("Define what matters to you. FocusFlow will block distracting content and surface what helps you grow.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Text("Quick Start")
                .font(.headline)
                .padding(.top)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Goal.presets) { preset in
                        PresetGoalCard(goal: preset) {
                            goalViewModel.addGoal(preset)
                        }
                    }
                }
                .padding(.horizontal)
            }

            Button("Create Custom Goal") {
                showingAddGoal = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
        }
        .padding()
    }

    private var goalsList: some View {
        ScrollView {
            VStack(spacing: 16) {
                if goalViewModel.goals.count > 1 {
                    Text("Tap a goal to make it active")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                ForEach(goalViewModel.goals) { goal in
                    GoalCard(
                        goal: goal,
                        isActive: goal.id == goalViewModel.activeGoal?.id,
                        onActivate: { goalViewModel.setActiveGoal(goal) },
                        onEdit: { goalToEdit = goal },
                        onDelete: { goalViewModel.deleteGoal(goal) }
                    )
                }

                Button(action: { showingAddGoal = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Another Goal")
                    }
                    .font(.subheadline)
                    .foregroundColor(.purple)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple.opacity(0.08))
                    .cornerRadius(16)
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }
}

struct GoalCard: View {
    let goal: Goal
    let isActive: Bool
    let onActivate: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Text(goal.emoji)
                    .font(.system(size: 36))
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(goal.title)
                            .font(.headline)
                        if isActive {
                            Text("ACTIVE")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(goal.color.color)
                                .cornerRadius(6)
                        }
                    }
                    Text(goal.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()

                Menu {
                    Button("Edit", action: onEdit)
                    if !isActive {
                        Button("Set Active", action: onActivate)
                    }
                    Button("Delete", role: .destructive, action: onDelete)
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.secondary)
                }
            }

            Divider()

            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("TARGETS")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fontWeight(.semibold)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(goal.targetCategories.prefix(4), id: \.self) { cat in
                                CategoryChip(category: cat, style: .allow)
                            }
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("BLOCKS")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fontWeight(.semibold)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(goal.blockedCategories.prefix(3), id: \.self) { cat in
                                CategoryChip(category: cat, style: .block)
                            }
                        }
                    }
                }
            }

            HStack {
                Image(systemName: "clock")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("Daily limit: \(goal.dailyWatchLimitMinutes) min")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                if !isActive {
                    Button("Activate") {
                        onActivate()
                    }
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(goal.color.color)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(isActive ? goal.color.color.opacity(0.5) : Color.clear, lineWidth: 2)
                )
        )
    }
}

struct CategoryChip: View {
    let category: ContentCategory
    enum Style { case allow, block }
    let style: Style

    var body: some View {
        HStack(spacing: 2) {
            Text(category.emoji)
                .font(.caption2)
            Text(category.rawValue)
                .font(.caption2)
                .lineLimit(1)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(style == .allow ? Color.green.opacity(0.15) : Color.red.opacity(0.15))
        .foregroundColor(style == .allow ? .green : .red)
        .cornerRadius(8)
    }
}

struct PresetGoalCard: View {
    let goal: Goal
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 8) {
                Text(goal.emoji)
                    .font(.system(size: 32))
                Text(goal.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                Text(goal.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            .frame(width: 140, height: 130)
            .padding()
            .background(goal.color.color.opacity(0.1))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(goal.color.color.opacity(0.3), lineWidth: 1)
            )
        }
    }
}
