import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var goalViewModel: GoalViewModel
    @State private var currentPage = 0
    @State private var showingGoalSetup = false

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "brain.head.profile",
            iconColor: .purple,
            title: "Take Back\nYour Attention",
            description: "The average person spends 2.5 hours/day on social media. FocusFlow turns that time into progress toward your goals.",
            background: Color.purple.opacity(0.08)
        ),
        OnboardingPage(
            icon: "shield.fill",
            iconColor: .blue,
            title: "AI-Powered\nContent Filter",
            description: "Our intelligent filter analyzes every video before it loads — blocking content that doesn't align with your goals.",
            background: Color.blue.opacity(0.08)
        ),
        OnboardingPage(
            icon: "sparkles",
            iconColor: .orange,
            title: "Curated Just\nFor You",
            description: "Instead of distracting content, get personalized recommendations from YouTube and Instagram that actually help you grow.",
            background: Color.orange.opacity(0.08)
        ),
        OnboardingPage(
            icon: "target",
            iconColor: .green,
            title: "Set Your Goals,\nWe'll Do the Rest",
            description: "Tell us what matters to you. FocusFlow will build your content diet around your ambitions.",
            background: Color.green.opacity(0.08)
        )
    ]

    var body: some View {
        if showingGoalSetup {
            onboardingGoalSetup
        } else {
            onboardingSlides
        }
    }

    private var onboardingSlides: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(pages.indices, id: \.self) { i in
                    OnboardingSlide(page: pages[i])
                        .tag(i)
                }
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            VStack(spacing: 16) {
                Button(currentPage < pages.count - 1 ? "Next" : "Get Started") {
                    if currentPage < pages.count - 1 {
                        withAnimation { currentPage += 1 }
                    } else {
                        withAnimation { showingGoalSetup = true }
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(.purple)
                .frame(maxWidth: .infinity)

                if currentPage < pages.count - 1 {
                    Button("Skip") {
                        withAnimation { showingGoalSetup = true }
                    }
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 40)
        }
    }

    private var onboardingGoalSetup: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("🎯")
                    .font(.system(size: 60))
                Text("Choose Your First Goal")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("You can always add more later.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 40)

            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(Goal.presets) { preset in
                        PresetGoalRow(goal: preset) {
                            goalViewModel.addGoal(preset)
                            Task { await appState.requestFamilyControlsAuthorization() }
                            appState.completeOnboarding()
                        }
                    }
                }
                .padding(.horizontal)
            }

            Button("I'll set my goal later") {
                appState.completeOnboarding()
            }
            .font(.subheadline)
            .foregroundColor(.secondary)
            .padding(.bottom, 30)
        }
    }
}

struct OnboardingPage {
    let icon: String
    let iconColor: Color
    let title: String
    let description: String
    let background: Color
}

struct OnboardingSlide: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Circle()
                .fill(page.background)
                .frame(width: 140, height: 140)
                .overlay(
                    Image(systemName: page.icon)
                        .font(.system(size: 60))
                        .foregroundColor(page.iconColor)
                )

            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 34, weight: .bold))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Text(page.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
            }

            Spacer()
        }
    }
}

struct PresetGoalRow: View {
    let goal: Goal
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 16) {
                Text(goal.emoji)
                    .font(.system(size: 36))
                    .frame(width: 54, height: 54)
                    .background(goal.color.color.opacity(0.15))
                    .cornerRadius(12)

                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(goal.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
        }
    }
}
