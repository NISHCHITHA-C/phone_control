import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
                .tag(0)

            GoalListView()
                .tabItem {
                    Label("Goals", systemImage: "target")
                }
                .tag(1)

            SuggestionsView()
                .tabItem {
                    Label("For You", systemImage: "sparkles")
                }
                .tag(2)

            ContentFilterView()
                .tabItem {
                    Label("Filter", systemImage: "shield.fill")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .accentColor(.purple)
    }
}
