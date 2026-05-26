import NetworkExtension
import Foundation

/// VPN tunnel provider that intercepts network traffic and blocks content
/// not aligned with the user's active goal.
final class FilterDataProvider: NEPacketTunnelProvider {
    private var blockedKeywords: [String] = []
    private var allowedKeywords: [String] = []
    private var blockedCategories: [String] = []
    private var targetCategories: [String] = []
    private let sharedDefaults = UserDefaults(suiteName: "group.com.yourname.phonecontrol")
    private var dnsFilter: DNSFilter?
    private var blockCount = 0

    override func startTunnel(options: [String: NSObject]?) async throws {
        loadFilterRules(from: options)
        dnsFilter = DNSFilter(blocked: blockedKeywords, allowed: allowedKeywords)
        try configureTunnel()
    }

    override func stopTunnel(with reason: NEProviderStopReason) async {
        sharedDefaults?.set(blockCount, forKey: "filterBlockCount")
        sharedDefaults?.synchronize()
    }

    override func handleAppMessage(_ messageData: Data) async -> Data? {
        guard let message = try? JSONDecoder().decode(FilterMessage.self, from: messageData) else {
            return nil
        }

        switch message.type {
        case .updateRules:
            if let blocked = message.blockedKeywords {
                blockedKeywords = blocked
                dnsFilter = DNSFilter(blocked: blockedKeywords, allowed: allowedKeywords)
            }
        case .getStats:
            let stats = FilterStats(blockCount: blockCount, isActive: true)
            return try? JSONEncoder().encode(stats)
        }
        return nil
    }

    private func loadFilterRules(from options: [String: NSObject]?) {
        // Load from tunnel options (passed at VPN start)
        if let goalsJSON = options?["goals"] as? String,
           let data = goalsJSON.data(using: .utf8),
           let goals = try? JSONDecoder().decode([GoalData].self, from: data) {
            let activeGoal = goals.first(where: { $0.isActive })
            blockedKeywords = activeGoal?.blockedCategories.flatMap { categoryKeywords($0) } ?? []
            allowedKeywords = activeGoal?.targetCategories.flatMap { categoryKeywords($0) } ?? []
            blockedCategories = activeGoal?.blockedCategories ?? []
            targetCategories = activeGoal?.targetCategories ?? []
        }

        // Also load from shared UserDefaults as fallback
        if blockedKeywords.isEmpty {
            blockedKeywords = sharedDefaults?.stringArray(forKey: "blockedKeywords") ?? []
            allowedKeywords = sharedDefaults?.stringArray(forKey: "allowedKeywords") ?? []
        }
    }

    private func configureTunnel() throws {
        let settings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "10.0.0.1")

        // Use our own DNS to intercept lookups
        let dnsSettings = NEDNSSettings(servers: ["10.0.0.2"])
        dnsSettings.matchDomains = targetedDomains()
        settings.dnsSettings = dnsSettings

        // Route all traffic through tunnel
        let ipv4Settings = NEIPv4Settings(addresses: ["10.0.0.1"], subnetMasks: ["255.255.255.0"])
        ipv4Settings.includedRoutes = [NEIPv4Route.default()]
        settings.ipv4Settings = ipv4Settings

        let semaphore = DispatchSemaphore(value: 0)
        setTunnelNetworkSettings(settings) { error in
            semaphore.signal()
        }
        semaphore.wait()

        startPacketHandling()
    }

    private func targetedDomains() -> [String] {
        ["youtube.com", "youtu.be", "instagram.com", "tiktok.com",
         "googlevideo.com", "ytimg.com", "cdninstagram.com"]
    }

    private func startPacketHandling() {
        packetFlow.readPacketObjects { [weak self] packets in
            self?.processPackets(packets)
        }
    }

    private func processPackets(_ packets: [NEPacket]) {
        var outgoing: [Data] = []
        var protocols: [NSNumber] = []

        for packet in packets {
            if let (host, path) = extractHTTPInfo(from: packet.data) {
                let url = "https://\(host)\(path)"
                if shouldBlock(url: url, host: host, path: path) {
                    blockCount += 1
                    recordBlockedRequest(url: url)
                    // Drop packet — don't forward
                    continue
                }
            }
            outgoing.append(packet.data)
            protocols.append(packet.protocolFamily as NSNumber)
        }

        if !outgoing.isEmpty {
            packetFlow.writePacketObjects(
                outgoing.enumerated().map { idx, data in
                    NEPacket(data: data, protocolFamily: protocols[idx].uint32Value)
                }
            )
        }

        // Continue reading
        packetFlow.readPacketObjects { [weak self] nextPackets in
            self?.processPackets(nextPackets)
        }
    }

    func shouldBlock(url: String, host: String, path: String) -> Bool {
        guard !url.isEmpty else { return false }
        let lower = (url + " " + path).lowercased()

        // Always allow non-targeted domains
        let isTargetedDomain = targetedDomains().contains(where: { lower.contains($0) })
        guard isTargetedDomain else { return false }

        // Check if it's a content request (not API infrastructure, CDN metadata, etc.)
        guard isContentRequest(path: path, host: host) else { return false }

        // Check blocked keywords
        for keyword in blockedKeywords {
            if lower.contains(keyword.lowercased()) {
                return true
            }
        }

        return false
    }

    private func isContentRequest(path: String, host: String) -> Bool {
        let lower = path.lowercased()
        // YouTube: video page, shorts, search results
        if host.contains("youtube.com") {
            return lower.contains("/watch") || lower.contains("/shorts/") ||
                   lower.contains("/results") || lower.contains("/feed")
        }
        // Instagram: reels, explore
        if host.contains("instagram.com") {
            return lower.contains("/reels/") || lower.contains("/reel/") ||
                   lower.contains("/explore") || lower.contains("/p/")
        }
        // TikTok
        if host.contains("tiktok.com") {
            return lower.contains("/@") || lower.contains("/video/") || lower == "/"
        }
        return false
    }

    private func extractHTTPInfo(from data: Data) -> (host: String, path: String)? {
        // Parse IP header to find TCP payload, then extract HTTP Host + path
        // This is a simplified implementation — a production filter would use
        // a proper packet parser or NEFilterDataProvider (MDM-only)
        guard data.count > 40 else { return nil }

        let payload = data.dropFirst(40) // Skip typical IP+TCP headers
        guard let text = String(data: payload, encoding: .utf8),
              text.hasPrefix("GET") || text.hasPrefix("POST") || text.hasPrefix("CONNECT") else {
            return nil
        }

        var host = ""
        var path = ""

        for line in text.components(separatedBy: "\r\n") {
            if line.hasPrefix("Host: ") {
                host = String(line.dropFirst(6)).trimmingCharacters(in: .whitespaces)
            }
            if line.hasPrefix("GET ") || line.hasPrefix("POST ") {
                let parts = line.components(separatedBy: " ")
                path = parts.count > 1 ? parts[1] : ""
            }
        }

        return host.isEmpty ? nil : (host, path)
    }

    private func recordBlockedRequest(url: String) {
        let entry: [String: Any] = [
            "url": url,
            "timestamp": Date().timeIntervalSince1970,
            "blocked": true
        ]

        var log = sharedDefaults?.array(forKey: "filterLog") as? [[String: Any]] ?? []
        log.insert(entry, at: 0)
        if log.count > 200 { log = Array(log.prefix(200)) }
        sharedDefaults?.set(log, forKey: "filterLog")
    }

    private func categoryKeywords(_ category: String) -> [String] {
        let map: [String: [String]] = [
            "Gaming": ["gaming", "game", "gamer", "esports", "playstation", "xbox", "nintendo", "twitch", "let's play"],
            "Entertainment": ["entertainment", "movie", "series", "show", "celebrity", "Hollywood"],
            "Gossip & Drama": ["drama", "gossip", "beef", "tea", "exposed", "caught", "cheating", "fight", "roast"],
            "Memes": ["meme", "funny", "lol", "trending", "viral", "hilarious"],
            "Junk Food": ["mukbang", "junk food", "fast food challenge"],
            "Programming": ["code", "programming", "developer", "python", "swift", "javascript", "algorithm"],
            "Technology": ["tech", "technology", "AI", "machine learning", "robotics", "gadget"],
            "Fitness": ["workout", "exercise", "fitness", "gym", "training", "bodybuilding"],
            "Business": ["business", "entrepreneur", "startup", "marketing", "sales"],
            "Finance": ["investing", "stocks", "crypto", "money", "wealth", "budget"]
        ]
        return map[category] ?? [category.lowercased()]
    }
}

// MARK: - Supporting Types

struct FilterMessage: Codable {
    let type: MessageType
    let blockedKeywords: [String]?

    enum MessageType: String, Codable {
        case updateRules
        case getStats
    }
}

struct FilterStats: Codable {
    let blockCount: Int
    let isActive: Bool
}

struct GoalData: Codable {
    let id: String
    let title: String
    let targetCategories: [String]
    let blockedCategories: [String]
    let isActive: Bool
}
