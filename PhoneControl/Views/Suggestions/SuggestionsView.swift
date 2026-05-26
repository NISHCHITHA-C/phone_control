import SwiftUI

struct SuggestionsView: View {
    @EnvironmentObject var goalViewModel: GoalViewModel
    @StateObject private var viewModel = SuggestionsViewModel()
    @State private var selectedCategory: ContentCategory?

    var filteredSuggestions: [ContentSuggestion] {
        guard let cat = selectedCategory else { return viewModel.suggestions }
        return viewModel.suggestions.filter { $0.category == cat }
    }

    var availableCategories: [ContentCategory] {
        Array(Set(viewModel.suggestions.map { $0.category })).sorted { $0.rawValue < $1.rawValue }
    }

    var body: some View {
        NavigationView {
            Group {
                if goalViewModel.activeGoal == nil {
                    noGoalState
                } else {
                    suggestionsContent
                }
            }
            .navigationTitle("For You")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task { await viewModel.refreshSuggestions(for: goalViewModel.activeGoal) }
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .rotationEffect(.degrees(viewModel.isLoading ? 360 : 0))
                            .animation(viewModel.isLoading ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: viewModel.isLoading)
                    }
                }
            }
            .task {
                if viewModel.suggestions.isEmpty {
                    await viewModel.refreshSuggestions(for: goalViewModel.activeGoal)
                }
            }
            .onChange(of: goalViewModel.activeGoal?.id) { _ in
                Task { await viewModel.refreshSuggestions(for: goalViewModel.activeGoal) }
            }
        }
    }

    private var noGoalState: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 60))
                .foregroundColor(.purple)
            Text("Set a Goal First")
                .font(.title2)
                .fontWeight(.bold)
            Text("Once you define a goal, we'll curate content specifically for you.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }

    private var suggestionsContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let goal = goalViewModel.activeGoal {
                    goalContextBanner(goal: goal)
                }

                if !availableCategories.isEmpty {
                    categoryFilter
                }

                if viewModel.isLoading {
                    loadingState
                } else if let error = viewModel.errorMessage {
                    errorState(message: error)
                } else if filteredSuggestions.isEmpty {
                    emptyState
                } else {
                    suggestionsGrid
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private func goalContextBanner(goal: Goal) -> some View {
        HStack(spacing: 12) {
            Text(goal.emoji)
                .font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text("Curated for: \(goal.title)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                if let date = viewModel.lastRefreshed {
                    Text("Updated \(date.formatted(.relative(presentation: .named)))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(availableCategories) { cat in
                    FilterChip(
                        title: "\(cat.emoji) \(cat.rawValue)",
                        isSelected: selectedCategory == cat
                    ) {
                        selectedCategory = selectedCategory == cat ? nil : cat
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private var loadingState: some View {
        VStack(spacing: 16) {
            ForEach(0..<3) { _ in
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.secondarySystemBackground))
                    .frame(height: 140)
                    .shimmer()
            }
        }
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 40))
                .foregroundColor(.secondary)
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button("Try Again") {
                Task { await viewModel.refreshSuggestions(for: goalViewModel.activeGoal) }
            }
            .buttonStyle(.bordered)
        }
        .padding()
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundColor(.secondary)
            Text("No suggestions found")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
    }

    private var suggestionsGrid: some View {
        LazyVStack(spacing: 16) {
            ForEach(filteredSuggestions) { suggestion in
                SuggestionCard(suggestion: suggestion) {
                    viewModel.dismissSuggestion(suggestion)
                }
            }
        }
    }
}

struct SuggestionCard: View {
    let suggestion: ContentSuggestion
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                // Thumbnail placeholder
                RoundedRectangle(cornerRadius: 10)
                    .fill(suggestion.category.isProductive ? Color.green.opacity(0.2) : Color.gray.opacity(0.2))
                    .frame(width: 80, height: 80)
                    .overlay(
                        AsyncImage(url: URL(string: suggestion.thumbnailURL)) { image in
                            image.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Text(suggestion.category.emoji)
                                .font(.system(size: 30))
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 4) {
                    Text(suggestion.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .lineLimit(2)
                    Text(suggestion.channelName)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    HStack(spacing: 6) {
                        Image(systemName: suggestion.platform == .youtube ? "play.rectangle.fill" : "camera.fill")
                            .foregroundColor(suggestion.platform == .youtube ? .red : .purple)
                            .font(.caption)
                        Text(suggestion.platform.rawValue)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("·")
                            .foregroundColor(.secondary)
                        Text(suggestion.duration)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                        .font(.title3)
                }
            }

            if !suggestion.description.isEmpty {
                Text(suggestion.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            HStack {
                Label(suggestion.category.rawValue, systemImage: "tag.fill")
                    .font(.caption)
                    .foregroundColor(.green)
                Spacer()
                Link(destination: URL(string: suggestion.contentURL) ?? URL(string: "https://youtube.com")!) {
                    HStack(spacing: 4) {
                        Text("Watch")
                        Image(systemName: "arrow.up.right")
                    }
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Color.purple)
                    .cornerRadius(20)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.purple : Color(.secondarySystemBackground))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}
