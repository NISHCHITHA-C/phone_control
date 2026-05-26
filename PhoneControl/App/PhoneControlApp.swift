import SwiftUI
import FamilyControls

@main
struct PhoneControlApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var goalViewModel = GoalViewModel()
    @StateObject private var filterViewModel = FilterViewModel()

    var body: some Scene {
        WindowGroup {
            if appState.hasCompletedOnboarding {
                MainTabView()
                    .environmentObject(appState)
                    .environmentObject(goalViewModel)
                    .environmentObject(filterViewModel)
            } else {
                OnboardingView()
                    .environmentObject(appState)
                    .environmentObject(goalViewModel)
                    .environmentObject(filterViewModel)
            }
        }
    }
}
