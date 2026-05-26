import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @AppStorage("claudeAPIKey") private var claudeAPIKey = ""
    @AppStorage("youtubeAPIKey") private var youtubeAPIKey = ""
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("showBlockedNotifications") private var showBlockedNotifications = true
    @State private var showingAPIKeyInfo = false
    @State private var showingClearDataAlert = false

    var body: some View {
        NavigationView {
            List {
                Section("AI Integration") {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Claude API Key", systemImage: "key.fill")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        SecureField("sk-ant-...", text: $claudeAPIKey)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.none)
                        Text("Powers AI content analysis and smart suggestions")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Link("Get API key →", destination: URL(string: "https://console.anthropic.com")!)
                            .font(.caption)
                    }
                    .padding(.vertical, 4)

                    VStack(alignment: .leading, spacing: 8) {
                        Label("YouTube Data API Key", systemImage: "play.rectangle.fill")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        SecureField("AIza...", text: $youtubeAPIKey)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.none)
                        Text("Fetches video metadata and goal-aligned recommendations")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Link("Get API key →", destination: URL(string: "https://console.developers.google.com")!)
                            .font(.caption)
                    }
                    .padding(.vertical, 4)
                }

                Section("Notifications") {
                    Toggle("Enable Notifications", isOn: $notificationsEnabled)
                    Toggle("Blocked Content Alerts", isOn: $showBlockedNotifications)
                        .disabled(!notificationsEnabled)
                }

                Section("About") {
                    HStack {
                        Label("Version", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Label("Filter Mode", systemImage: "shield")
                        Spacer()
                        Text("VPN + Screen Time")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                    HStack {
                        Label("AI Model", systemImage: "sparkles")
                        Spacer()
                        Text("Claude Sonnet")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }

                Section("Data") {
                    Button(role: .destructive) {
                        showingClearDataAlert = true
                    } label: {
                        Label("Clear Watch History", systemImage: "trash")
                    }
                }

                Section("How It Works") {
                    howItWorksContent
                }
            }
            .navigationTitle("Settings")
            .alert("Clear Watch History?", isPresented: $showingClearDataAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    DataManager.shared.clearSessions()
                }
            } message: {
                Text("This will permanently delete all recorded watch sessions from today.")
            }
        }
    }

    private var howItWorksContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach([
                ("1. Define Goals", "Set what you want to achieve and what content aligns with those goals.", "target"),
                ("2. Enable Filter", "The VPN filter monitors network traffic from YouTube, Instagram, and TikTok.", "shield.fill"),
                ("3. Content Analysis", "URLs are analyzed and classified using AI + YouTube metadata.", "brain.head.profile"),
                ("4. Smart Blocking", "Content not aligned with your goals is blocked before it loads.", "xmark.shield.fill"),
                ("5. Get Suggestions", "We curate goal-aligned content so you always have something great to watch.", "sparkles")
            ], id: \.0) { step in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: step.2)
                        .foregroundColor(.purple)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.0)
                            .font(.caption)
                            .fontWeight(.semibold)
                        Text(step.1)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}
