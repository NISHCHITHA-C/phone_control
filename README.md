# FocusFlow — AI-Powered Content Guardian for iPhone

An iOS app that monitors and blocks Instagram Reels, YouTube Shorts, and TikTok videos that don't align with your goals, while surfacing content that helps you grow.

## Features

- **Goal-Driven Filtering** — Define goals (e.g. "Learn Swift", "Get Fit", "Build a Business"). The app blocks content in categories that contradict your goals.
- **VPN Content Filter** — Intercepts network traffic from YouTube, Instagram, and TikTok using a packet tunnel, classifying and blocking misaligned content before it loads.
- **Screen Time Integration** — Sets daily watch limits using Apple's Family Controls framework. Sends a notification when you hit your limit.
- **AI-Powered Suggestions** — Uses Claude API to generate curated content recommendations specifically for your goal. Also pulls real YouTube videos via the YouTube Data API.
- **Activity Dashboard** — See how many pieces of content were blocked today, your total watch time, and what percentage of content was goal-aligned.
- **Onboarding** — 4-slide onboarding with quick goal presets (Tech, Fitness, Business, Creative, Science).

## Project Structure

```
PhoneControl/                    ← Main iOS app
├── App/
│   ├── PhoneControlApp.swift    ← App entry point
│   ├── AppState.swift           ← Global observable state
│   └── MainTabView.swift        ← Tab bar navigation
├── Models/
│   ├── Goal.swift               ← Goal model + 5 presets
│   ├── ContentCategory.swift    ← 35 content categories with keywords
│   └── WatchSession.swift       ← Session, suggestion, and stats models
├── ViewModels/
│   ├── GoalViewModel.swift      ← Goal CRUD + active goal management
│   ├── FilterViewModel.swift    ← VPN toggle + session recording
│   └── SuggestionsViewModel.swift ← Async suggestion loading
├── Views/
│   ├── Dashboard/DashboardView.swift    ← Stats + recent activity
│   ├── Goals/GoalListView.swift         ← Goal list + cards
│   ├── Goals/AddGoalView.swift          ← 4-step goal creation wizard
│   ├── Suggestions/SuggestionsView.swift ← AI-curated content feed
│   ├── Content/ContentFilterView.swift  ← VPN + Screen Time controls
│   ├── Settings/SettingsView.swift      ← API keys + preferences
│   └── Onboarding/OnboardingView.swift  ← Welcome slides
├── Services/
│   ├── AIService.swift          ← Claude API integration (content analysis + suggestions)
│   ├── YouTubeService.swift     ← YouTube Data API v3
│   ├── ContentAnalysisService.swift ← URL/content classification engine
│   └── ScreenTimeService.swift  ← DeviceActivity + ManagedSettings
└── Persistence/DataManager.swift ← Shared UserDefaults (app group)

NetworkFilterExtension/          ← VPN Extension (separate target)
└── FilterDataProvider.swift     ← NEPacketTunnelProvider — intercepts & blocks traffic

DeviceActivityExtension/         ← Screen Time Extension (separate target)  
└── DeviceActivityMonitor.swift  ← Daily limits + end-of-day summary
```

## How the Filtering Works

```
Instagram / YouTube / TikTok
         ↓ (all network traffic)
   VPN Tunnel (NEPacketTunnelProvider)
         ↓
   Packet inspection
         ↓
   URL extracted → platform detected → content type identified
         ↓
   Matched against blocked categories (from active goal)
         ↓
   BLOCK (packet dropped) ──── or ──── ALLOW (forwarded)
         ↓
   Session recorded to shared UserDefaults
         ↓
   Dashboard updated in real-time
```

## Setup

### Prerequisites
- Xcode 15+
- macOS 14+
- Apple Developer account ($99/year) — required for Network Extension and Family Controls entitlements
- Physical iPhone (Family Controls does not work in Simulator)

### Step-by-step Xcode setup

See `project.pbxproj.template` for detailed Xcode project creation steps.

**Quick summary:**
1. New iOS project → Bundle ID: `com.yourname.phonecontrol`
2. Add all files from `PhoneControl/` to the main target
3. Add `Network Extension` target → Bundle ID: `com.yourname.phonecontrol.ContentFilter`
4. Add `Device Activity Monitor Extension` target → Bundle ID: `com.yourname.phonecontrol.UsageMonitor`
5. Add App Group `group.com.yourname.phonecontrol` to all three targets
6. Add capabilities: Family Controls, Network Extensions, Push Notifications
7. Deploy to physical device

### API Keys (optional but recommended)

Enter in the app's Settings screen:

| Key | Where to get it | Purpose |
|-----|----------------|---------|
| Claude API Key | [console.anthropic.com](https://console.anthropic.com) | Content classification + smart suggestions |
| YouTube Data API v3 | [Google Cloud Console](https://console.developers.google.com) | Real video recommendations |

Both keys are stored in `UserDefaults` on-device only. If omitted, the app falls back to keyword-based classification and generic suggestions.

## iOS Capabilities Required

| Capability | Why |
|-----------|-----|
| `com.apple.developer.family-controls` | Screen Time API for usage limits |
| `com.apple.developer.networking.networkextension` | VPN packet tunnel for content filtering |
| `com.apple.security.application-groups` | Shared data between app ↔ extensions |
| Push Notifications | Blocked content alerts + daily summary |

## Technical Notes

### Why VPN for filtering?
iOS sandboxes every app — you cannot read what another app is displaying on screen. The only App Store-compliant way to intercept traffic from Instagram/YouTube is a VPN tunnel (`NEPacketTunnelProvider`). This is the same technique used by Freedom, 1Blocker, and similar productivity apps.

### HTTPS limitation
The VPN can see the destination host and URL path but **not the encrypted payload** (video titles, thumbnails) for HTTPS traffic. The filter handles this by:
1. Matching URL patterns (`/reels/`, `/shorts/`, `/watch?v=`)
2. Calling the YouTube Data API with the extracted video ID to get the title/category
3. Using keyword matching as a fast local fallback

### Family Controls availability
`FamilyControls` and `DeviceActivity` require iOS 16+ and a real device. The app gracefully disables Screen Time features if authorization fails.

## Content Categories

**Productive (targeted):** Programming, Technology, Tutorials, Education, Science, History, Philosophy, Business, Finance, Entrepreneurship, Productivity, Fitness, Health, Nutrition, Wellness, Art, Music, Design, Photography, Cooking, Language Learning, News, Self Improvement

**Distracting (blockable):** Gaming, Entertainment, Gossip & Drama, Junk Food, Memes, Sports, Fashion, Travel, Comedy, Beauty, Celebrity, Pranks

## License
MIT
