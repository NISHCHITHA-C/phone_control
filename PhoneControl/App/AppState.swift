import SwiftUI
import FamilyControls
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool
    @Published var familyControlsAuthorized: Bool = false
    @Published var vpnEnabled: Bool = false
    @Published var isFilterActive: Bool = false

    private let defaults = UserDefaults.standard

    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }

    func completeOnboarding() {
        defaults.set(true, forKey: "hasCompletedOnboarding")
        hasCompletedOnboarding = true
    }

    func requestFamilyControlsAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            familyControlsAuthorized = true
        } catch {
            familyControlsAuthorized = false
        }
    }
}
