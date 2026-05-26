import SwiftUI

struct AddGoalView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var goalViewModel: GoalViewModel

    var editingGoal: Goal?

    @State private var title = ""
    @State private var description = ""
    @State private var emoji = "🎯"
    @State private var selectedColor: Goal.GoalColor = .purple
    @State private var targetCategories: Set<ContentCategory> = []
    @State private var blockedCategories: Set<ContentCategory> = []
    @State private var dailyLimitMinutes = 60
    @State private var showingEmojiPicker = false
    @State private var currentStep = 0

    private let steps = ["Basics", "Target", "Block", "Limit"]

    init(editingGoal: Goal? = nil) {
        self.editingGoal = editingGoal
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                stepIndicator
                    .padding()

                TabView(selection: $currentStep) {
                    basicsStep.tag(0)
                    targetStep.tag(1)
                    blockStep.tag(2)
                    limitStep.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)

                navigationButtons
                    .padding()
            }
            .navigationTitle(editingGoal != nil ? "Edit Goal" : "New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .onAppear(perform: loadEditingGoal)
    }

    private var stepIndicator: some View {
        HStack(spacing: 0) {
            ForEach(steps.indices, id: \.self) { i in
                HStack(spacing: 0) {
                    Circle()
                        .fill(i <= currentStep ? Color.purple : Color.gray.opacity(0.3))
                        .frame(width: 28, height: 28)
                        .overlay(
                            Text(i < currentStep ? "" : "\(i + 1)")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        )
                        .overlay(
                            i < currentStep ?
                            Image(systemName: "checkmark")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                            : nil
                        )

                    if i < steps.count - 1 {
                        Rectangle()
                            .fill(i < currentStep ? Color.purple : Color.gray.opacity(0.3))
                            .frame(height: 2)
                    }
                }
            }
        }
    }

    private var basicsStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("What's your goal?")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Give it a name and a quick description.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack(spacing: 12) {
                    Button(action: { showingEmojiPicker = true }) {
                        Text(emoji)
                            .font(.system(size: 44))
                            .frame(width: 70, height: 70)
                            .background(selectedColor.color.opacity(0.15))
                            .cornerRadius(16)
                    }

                    VStack(spacing: 8) {
                        TextField("Goal title (e.g., Learn Swift)", text: $title)
                            .textFieldStyle(.roundedBorder)
                        TextField("Short description", text: $description)
                            .textFieldStyle(.roundedBorder)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Color")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    HStack(spacing: 12) {
                        ForEach(Goal.GoalColor.allCases, id: \.self) { color in
                            Circle()
                                .fill(color.color)
                                .frame(width: 30, height: 30)
                                .overlay(
                                    selectedColor == color ?
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                    : nil
                                )
                                .onTapGesture { selectedColor = color }
                        }
                    }
                }

                if showingEmojiPicker {
                    emojiGrid
                }
            }
            .padding()
        }
    }

    private var emojiGrid: some View {
        let emojis = ["🎯","💻","💪","📈","🎨","🔬","📚","🎵","🍳","🌍","💼","🧘","📷","✏️","🚀","⭐","❤️","🧠"]
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 8) {
            ForEach(emojis, id: \.self) { e in
                Text(e)
                    .font(.title2)
                    .onTapGesture {
                        emoji = e
                        showingEmojiPicker = false
                    }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    private var targetStep: some View {
        categorySelectionStep(
            title: "What should you watch?",
            subtitle: "Select content categories that align with your goal.",
            selected: $targetCategories,
            filterProductive: true,
            selectionColor: .green
        )
    }

    private var blockStep: some View {
        categorySelectionStep(
            title: "What should be blocked?",
            subtitle: "Select content categories that distract from your goal.",
            selected: $blockedCategories,
            filterProductive: false,
            selectionColor: .red
        )
    }

    private func categorySelectionStep(
        title: String,
        subtitle: String,
        selected: Binding<Set<ContentCategory>>,
        filterProductive: Bool,
        selectionColor: Color
    ) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(ContentCategory.allCases.filter { $0.isProductive == filterProductive }) { cat in
                        CategoryToggleButton(
                            category: cat,
                            isSelected: selected.wrappedValue.contains(cat),
                            color: selectionColor
                        ) {
                            if selected.wrappedValue.contains(cat) {
                                selected.wrappedValue.remove(cat)
                            } else {
                                selected.wrappedValue.insert(cat)
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }

    private var limitStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Set a daily limit")
                .font(.title2)
                .fontWeight(.bold)
            Text("How long should you watch goal-aligned content per day?")
                .font(.subheadline)
                .foregroundColor(.secondary)

            VStack(spacing: 8) {
                Text("\(dailyLimitMinutes) minutes")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.purple)

                Slider(value: Binding(
                    get: { Double(dailyLimitMinutes) },
                    set: { dailyLimitMinutes = Int($0) }
                ), in: 15...180, step: 15)
                .tint(.purple)

                HStack {
                    Text("15 min")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("3 hours")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)

            Text("When you reach this limit, FocusFlow will remind you to take a break from screen time.")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal)

            Spacer()
        }
        .padding()
    }

    private var navigationButtons: some View {
        HStack(spacing: 12) {
            if currentStep > 0 {
                Button("Back") {
                    withAnimation { currentStep -= 1 }
                }
                .buttonStyle(.bordered)
                .tint(.secondary)
            }

            Button(currentStep < 3 ? "Continue" : (editingGoal != nil ? "Save Goal" : "Create Goal")) {
                if currentStep < 3 {
                    withAnimation { currentStep += 1 }
                } else {
                    saveGoal()
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
            .frame(maxWidth: .infinity)
            .disabled(currentStep == 0 && title.isEmpty)
        }
    }

    private func loadEditingGoal() {
        guard let goal = editingGoal else { return }
        title = goal.title
        description = goal.description
        emoji = goal.emoji
        selectedColor = goal.color
        targetCategories = Set(goal.targetCategories)
        blockedCategories = Set(goal.blockedCategories)
        dailyLimitMinutes = goal.dailyWatchLimitMinutes
    }

    private func saveGoal() {
        var goal = editingGoal ?? Goal(
            title: title,
            description: description,
            emoji: emoji,
            targetCategories: [],
            blockedCategories: [],
            dailyWatchLimitMinutes: dailyLimitMinutes,
            color: selectedColor
        )

        goal.title = title
        goal.description = description
        goal.emoji = emoji
        goal.color = selectedColor
        goal.targetCategories = Array(targetCategories)
        goal.blockedCategories = Array(blockedCategories)
        goal.dailyWatchLimitMinutes = dailyLimitMinutes

        if editingGoal != nil {
            goalViewModel.updateGoal(goal)
        } else {
            goalViewModel.addGoal(goal)
        }
        dismiss()
    }
}

struct CategoryToggleButton: View {
    let category: ContentCategory
    let isSelected: Bool
    let color: Color
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 6) {
                Text(category.emoji)
                Text(category.rawValue)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .lineLimit(1)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(color)
                        .font(.caption)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(isSelected ? color.opacity(0.12) : Color(.secondarySystemBackground))
            .foregroundColor(isSelected ? color : .primary)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected ? color.opacity(0.5) : Color.clear, lineWidth: 1.5)
            )
        }
    }
}
