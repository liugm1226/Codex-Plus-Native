import Foundation

struct SIWCModelServiceTier: Hashable {
    let id: String
    let name: String
    let description: String
}

struct SIWCModel: Identifiable, Hashable {
    let slug: String
    let displayName: String
    var description: String = ""
    var defaultReasoningEffort: String?
    var supportedReasoningEfforts: [String] = []
    var inputModalities: [String] = []
    var upgrade: String?
    var upgradeCopy: String?
    var retirementAt: Int?
    var serviceTiers: [SIWCModelServiceTier] = []
    var defaultServiceTier: String?
    var isDefault: Bool = false

    var id: String { slug }
}

struct ChatMessage: Identifiable, Equatable {
    enum Role: String {
        case user
        case assistant
        case system
    }

    let id: String
    let role: Role
    var text: String
    var isStreaming: Bool
}

struct CodexThreadTimeline {
    var messages: [ChatMessage]
    var items: [[String: Any]]
}

struct CodexQueuedMessageInfo: Identifiable, Equatable {
    let id: String
    let clientUserMessageId: String
    let text: String
}

struct CodexThreadSummary: Identifiable, Hashable {
    let id: String
    let name: String?
    let preview: String
    let cwd: String?
    var projectId: String?
    let createdAt: Int?
    let updatedAt: Int?
    let recencyAt: Int?
    let modelProvider: String?
    let model: String?

    var displayTitle: String {
        if let name, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return name
        }
        let firstPreviewLine = preview
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: "\n", maxSplits: 1, omittingEmptySubsequences: true)
            .first
            .map(String.init) ?? ""
        return firstPreviewLine.isEmpty ? "未命名会话" : firstPreviewLine
    }

    var displayPreview: String {
        preview.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var projectKey: String {
        if let projectId, !projectId.isEmpty { return projectId }
        if let cwd, !cwd.isEmpty { return cwd }
        return "ungrouped"
    }

    var projectLabel: String {
        if let cwd, !cwd.isEmpty {
            return URL(fileURLWithPath: cwd).lastPathComponent
        }
        if let projectId, !projectId.isEmpty {
            return "项目 \(projectId.prefix(8))"
        }
        return "未分组"
    }

    var shortID: String {
        String(id.prefix(8))
    }

    var sortTimestamp: Int {
        recencyAt ?? updatedAt ?? createdAt ?? 0
    }
}

struct ThreadGroup: Identifiable {
    let id: String
    let title: String
    let threads: [CodexThreadSummary]
    let projectID: String?
    let roots: [String]
    let isProject: Bool
}

struct LocalProject: Identifiable, Hashable {
    let id: String
    var name: String
    var roots: [String]
    var position: Int
    var createdAtMs: Int64
    var updatedAtMs: Int64

    var primaryRoot: String? { roots.first }

    func contains(cwd: String) -> Bool {
        let normalizedCwd = Self.normalize(cwd)
        for root in roots {
            let normalizedRoot = Self.normalize(root)
            if normalizedCwd == normalizedRoot || normalizedCwd.hasPrefix(normalizedRoot + "/") {
                return true
            }
        }
        return false
    }

    static func normalize(_ path: String) -> String {
        URL(fileURLWithPath: NSString(string: path).expandingTildeInPath)
            .standardizedFileURL
            .path
    }
}

struct CodexSkillInfo: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let scope: String
    let path: String
    let enabled: Bool
    let pluginId: String?
}

struct CodexPluginInfo: Identifiable, Hashable {
    let id: String
    let pluginID: String
    let name: String
    let version: String?
    let marketplace: String
    let marketplacePath: String
    let sourceType: String
    let sourceValue: String
    let enabled: Bool
    let installed: Bool
}

struct CodexMCPServerInfo: Identifiable, Hashable {
    let name: String
    let authStatus: String
    let runtimeStatus: String
    let toolCount: Int
    let toolsError: String?

    var id: String { name }
}

struct CodexAppInfo: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let accessible: Bool
    let enabled: Bool
    let installURL: String?
}

struct CodexHookInfo: Identifiable, Hashable {
    let id: String
    let eventName: String
    let command: String
    let sourcePath: String
    let enabled: Bool
    let isManaged: Bool
    let currentHash: String
    let trustStatus: String

    var needsTrust: Bool {
        let normalized = trustStatus.lowercased()
        return normalized == "untrusted" || normalized == "modified"
    }
}

struct CodexModelProviderInfo: Identifiable, Hashable {
    let id: String
    let name: String
    let canEdit: Bool
    let baseURL: String
    let settingsType: String
    let isDefault: Bool
}

struct CodexDotMessage: Identifiable, Equatable {
    let id: String
    let author: String
    let isOwn: Bool
    let text: String
    let createdAt: String
}

enum CodexPermissionMode: String, CaseIterable, Identifiable {
    case readOnly = "read-only"
    case ask = "ask"
    case fullAccess = "full-access"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .readOnly: return "只读"
        case .ask: return "请求批准"
        case .fullAccess: return "完全访问权限"
        }
    }

    var description: String {
        switch self {
        case .readOnly:
            return "只允许读取项目内容，需要写入或执行命令时再请求批准。"
        case .ask:
            return "编辑外部文件和使用互联网时始终询问"
        case .fullAccess:
            return "可不受限制地访问互联网和你电脑上的任何文件"
        }
    }

    var permissionProfileID: String {
        switch self {
        case .readOnly: return ":read-only"
        case .ask: return ":workspace"
        case .fullAccess: return ":danger-full-access"
        }
    }

    var approvalPolicy: String {
        switch self {
        case .readOnly: return "on-request"
        case .ask: return "on-request"
        case .fullAccess: return "never"
        }
    }

    static func storedValue(_ value: String?) -> CodexPermissionMode {
        guard let value, let mode = CodexPermissionMode(rawValue: value) else {
            return .ask
        }
        return mode
    }
}

struct CodexPermissionProfileInfo: Identifiable, Hashable {
    let id: String
    let allowed: Bool
    let description: String?
}

struct CodexRateLimitWindowInfo: Equatable {
    let usedPercent: Int
    let windowDurationMins: Int?
    let resetsAt: Int?
}

struct CodexRateLimitSnapshotInfo: Equatable {
    let limitId: String?
    let planType: String?
    let primary: CodexRateLimitWindowInfo?
    let secondary: CodexRateLimitWindowInfo?
    let credits: CodexRateLimitCreditsInfo?
}

struct CodexRateLimitCreditsInfo: Equatable {
    let balance: String?
    let hasCredits: Bool
    let unlimited: Bool
}

struct WeeklyRateLimitInfo: Equatable {
    var available = false
    var remainingPercent = 100
    var usedPercent = 0
    var resetsAt: Int?
    var windowDurationMins: Int?
    var limitId = ""
    var planType = ""
    var updatedAt: Int?
    var error = ""
    var primaryWindow: CodexRateLimitWindowInfo? = nil
    var secondaryWindow: CodexRateLimitWindowInfo? = nil
    var creditsBalance: String? = nil
    var creditsHasCredits = false
    var creditsUnlimited = false
    var resetCreditsAvailableCount: Int? = nil

    static let unknown = WeeklyRateLimitInfo(
        available: false,
        remainingPercent: 100,
        usedPercent: 0,
        resetsAt: nil,
        windowDurationMins: nil,
        limitId: "",
        planType: "",
        updatedAt: nil,
        error: ""
    )
}

extension WeeklyRateLimitInfo {
    /// Returns when the app should automatically re-read account availability.
    /// A future window reset is preferred; an exhausted window without a reset
    /// timestamp falls back to a short retry.
    func nextRecoveryRefreshDelay(now: TimeInterval = Date().timeIntervalSince1970) -> TimeInterval? {
        let windows = [primaryWindow, secondaryWindow].compactMap { $0 }
        guard !windows.isEmpty else { return nil }
        let futureResets = windows
            .compactMap { $0.resetsAt }
            .map(Double.init)
            .filter { $0 > now }
        if let nextReset = futureResets.min() {
            return max(1, nextReset - now + 2)
        }
        if windows.contains(where: { $0.usedPercent >= 100 }) {
            return 30
        }
        return nil
    }
}

struct CodexVoiceOptionInfo: Identifiable, Hashable {
    let voice: String
    let name: String
    let description: String?
    let accent: String?
    let previewUrl: String?

    var id: String { voice }
}

struct CodexVoiceAudioChunk: Equatable {
    let threadID: String
    let data: String
    let sampleRate: Int
    let numChannels: Int
    let samplesPerChannel: Int?
}

struct CodexAttachmentInfo: Identifiable, Hashable {
    let path: String
    let name: String
    let kind: String

    var id: String { path }
}

struct CodexPlanStepInfo: Identifiable, Equatable {
    let id: String
    var step: String
    var status: String
}

struct CodexTaskNodeInfo: Identifiable, Equatable {
    let id: String
    var kind: String
    var title: String
    var detail: String
    var status: String
    var startedAtMs: Int?
    var completedAtMs: Int?
    var exitCode: Int?
    var durationMs: Int?
}

struct CodexTokenUsageInfo: Equatable {
    var totalTokens = 0
    var inputTokens = 0
    var cachedInputTokens = 0
    var outputTokens = 0
    var reasoningOutputTokens = 0
    var contextTokens = 0
    var modelContextWindow: Int?
    var remainingPercent: Int = 100
    var updatedAt: Int?

    static let empty = CodexTokenUsageInfo()

    static func remainingPercent(contextTokens: Int, contextWindow: Int?) -> Int {
        guard let contextWindow, contextWindow > 12_000 else { return 0 }
        let effectiveWindow = contextWindow - 12_000
        let used = max(0, contextTokens - 12_000)
        let remaining = max(0, effectiveWindow - used)
        return max(0, min(100, Int((Double(remaining) / Double(effectiveWindow) * 100).rounded())))
    }
}

enum CodexAutoCompactionPolicy {
    /// Proactively compact once the remaining usable context reaches 30%.
    /// This leaves enough room for the summarization turn and the next request.
    static let remainingPercentThreshold = 30
    static let retryCooldown: TimeInterval = 300

    static func shouldCompact(
        usage: CodexTokenUsageInfo,
        isRunning: Bool,
        isCompacting: Bool,
        lastAttemptAt: Date?,
        now: Date = Date()
    ) -> Bool {
        guard !isRunning, !isCompacting else { return false }
        guard let window = usage.modelContextWindow, window > 12_000 else { return false }
        guard usage.remainingPercent <= remainingPercentThreshold else { return false }
        if let lastAttemptAt, now.timeIntervalSince(lastAttemptAt) < retryCooldown {
            return false
        }
        return true
    }
}

struct CodexThreadRuntimeInfo: Equatable {
    var threadID: String
    var isRunning = false
    var activeTurnID: String?
    var turnStartedAtMs: Int?
    var statusText = "就绪"
    var terminalStatus = ""
    var planExplanation = ""
    var planSteps: [CodexPlanStepInfo] = []
    var taskNodes: [CodexTaskNodeInfo] = []
    var tokenUsage = CodexTokenUsageInfo.empty
    var isCompacting = false
    var queueCount = 0
    var queuedMessages: [CodexQueuedMessageInfo] = []
    var lastError = ""

    static func idle(threadID: String) -> CodexThreadRuntimeInfo {
        CodexThreadRuntimeInfo(threadID: threadID)
    }
}

struct CodexThreadSearchResult: Identifiable, Equatable {
    let thread: CodexThreadSummary
    let snippet: String

    var id: String { thread.id }
}

enum CodexRuntimeParser {
    private static func intValue(_ value: Any?) -> Int? {
        if let number = value as? NSNumber { return number.intValue }
        if let string = value as? String { return Int(string) }
        return nil
    }

    private static func stringValue(_ value: Any?) -> String? {
        guard let string = value as? String, !string.isEmpty else { return nil }
        return string
    }

    static func parsePlan(_ value: Any?) -> [CodexPlanStepInfo] {
        guard let entries = value as? [[String: Any]] else { return [] }
        return entries.enumerated().compactMap { index, entry in
            guard let step = stringValue(entry["step"]) else { return nil }
            return CodexPlanStepInfo(
                id: "plan-\(index)",
                step: step,
                status: stringValue(entry["status"]) ?? "pending"
            )
        }
    }

    static func parseTaskNode(item value: Any?, lifecycleStatus: String) -> CodexTaskNodeInfo? {
        guard let item = value as? [String: Any],
              let id = stringValue(item["id"]),
              let type = stringValue(item["type"]) else {
            return nil
        }

        func status(default fallback: String) -> String {
            let raw = stringValue(item["status"])
            if lifecycleStatus == "completed" {
                if let raw, raw == "failed" || raw == "declined" { return raw }
                return "completed"
            }
            if let raw { return raw }
            return fallback
        }

        let node: CodexTaskNodeInfo?
        switch type {
        case "commandExecution":
            let command = stringValue(item["command"]) ?? "执行命令"
            let firstLine = command.split(separator: "\n", maxSplits: 1).first.map(String.init) ?? command
            let cwd = stringValue(item["cwd"]) ?? ""
            let output = stringValue(item["aggregatedOutput"]) ?? ""
            node = CodexTaskNodeInfo(
                id: id,
                kind: "command",
                title: firstLine.count > 88 ? String(firstLine.prefix(88)) + "…" : firstLine,
                detail: output.isEmpty ? cwd : String(output.suffix(1_800)),
                status: status(default: lifecycleStatus),
                startedAtMs: intValue(item["startedAtMs"]),
                completedAtMs: intValue(item["completedAtMs"]),
                exitCode: intValue(item["exitCode"]),
                durationMs: intValue(item["durationMs"])
            )
        case "fileChange":
            let changes = item["changes"] as? [[String: Any]] ?? []
            let paths = changes.compactMap { $0["path"] as? String }
            let title = paths.isEmpty ? "修改文件" : "修改 \(paths.count) 个文件"
            node = CodexTaskNodeInfo(
                id: id,
                kind: "file",
                title: title,
                detail: paths.prefix(8).joined(separator: "\n"),
                status: status(default: lifecycleStatus),
                startedAtMs: intValue(item["startedAtMs"]),
                completedAtMs: intValue(item["completedAtMs"]),
                exitCode: nil,
                durationMs: nil
            )
        case "mcpToolCall":
            let server = stringValue(item["server"]) ?? "MCP"
            let tool = stringValue(item["tool"]) ?? "tool"
            node = CodexTaskNodeInfo(
                id: id,
                kind: "mcp",
                title: "\(server) · \(tool)",
                detail: stringValue(item["error"].flatMap { ($0 as? [String: Any])?["message"] }) ?? "",
                status: status(default: lifecycleStatus),
                startedAtMs: intValue(item["startedAtMs"]),
                completedAtMs: intValue(item["completedAtMs"]),
                exitCode: nil,
                durationMs: intValue(item["durationMs"])
            )
        case "dynamicToolCall":
            let tool = stringValue(item["tool"]) ?? "Tool"
            node = CodexTaskNodeInfo(
                id: id,
                kind: "tool",
                title: tool,
                detail: stringValue(item["namespace"]) ?? "",
                status: status(default: lifecycleStatus),
                startedAtMs: intValue(item["startedAtMs"]),
                completedAtMs: intValue(item["completedAtMs"]),
                exitCode: nil,
                durationMs: intValue(item["durationMs"])
            )
        case "collabAgentToolCall":
            let tool = stringValue(item["tool"]) ?? "Agent"
            let prompt = stringValue(item["prompt"]) ?? ""
            node = CodexTaskNodeInfo(
                id: id,
                kind: "agent",
                title: "协作智能体 · \(tool)",
                detail: prompt,
                status: status(default: lifecycleStatus),
                startedAtMs: intValue(item["startedAtMs"]),
                completedAtMs: intValue(item["completedAtMs"]),
                exitCode: nil,
                durationMs: nil
            )
        case "subAgentActivity":
            let kind = stringValue(item["kind"]) ?? "activity"
            let path = stringValue(item["agentPath"]) ?? ""
            node = CodexTaskNodeInfo(
                id: id,
                kind: "agent",
                title: "子智能体 · \(kind)",
                detail: path,
                status: status(default: lifecycleStatus),
                startedAtMs: intValue(item["startedAtMs"]),
                completedAtMs: intValue(item["completedAtMs"]),
                exitCode: nil,
                durationMs: nil
            )
        case "webSearch":
            let query = stringValue(item["query"]) ?? "联网搜索"
            node = CodexTaskNodeInfo(
                id: id,
                kind: "web",
                title: "搜索 · \(query)",
                detail: "",
                status: status(default: lifecycleStatus),
                startedAtMs: intValue(item["startedAtMs"]),
                completedAtMs: intValue(item["completedAtMs"]),
                exitCode: nil,
                durationMs: nil
            )
        case "contextCompaction":
            node = CodexTaskNodeInfo(
                id: id,
                kind: "compact",
                title: "压缩会话上下文",
                detail: "使用官方 Codex 上下文压缩流程",
                status: status(default: lifecycleStatus),
                startedAtMs: intValue(item["startedAtMs"]),
                completedAtMs: intValue(item["completedAtMs"]),
                exitCode: nil,
                durationMs: nil
            )
        case "imageGeneration":
            node = CodexTaskNodeInfo(
                id: id,
                kind: "image",
                title: "生成图像",
                detail: "",
                status: status(default: lifecycleStatus),
                startedAtMs: intValue(item["startedAtMs"]),
                completedAtMs: intValue(item["completedAtMs"]),
                exitCode: nil,
                durationMs: nil
            )
        case "plan":
            let text = stringValue(item["text"]) ?? "执行计划"
            node = CodexTaskNodeInfo(
                id: id,
                kind: "plan",
                title: "执行计划",
                detail: text,
                status: status(default: lifecycleStatus),
                startedAtMs: intValue(item["startedAtMs"]),
                completedAtMs: intValue(item["completedAtMs"]),
                exitCode: nil,
                durationMs: nil
            )
        default:
            node = nil
        }
        return node
    }

    static func parseTokenUsage(_ value: Any?) -> CodexTokenUsageInfo? {
        guard let dictionary = value as? [String: Any],
              let total = dictionary["total"] as? [String: Any],
              let last = dictionary["last"] as? [String: Any] else {
            return nil
        }
        let contextTokens = intValue(last["totalTokens"]) ?? 0
        let window = intValue(dictionary["modelContextWindow"])
        return CodexTokenUsageInfo(
            totalTokens: intValue(total["totalTokens"]) ?? 0,
            inputTokens: intValue(total["inputTokens"]) ?? 0,
            cachedInputTokens: intValue(total["cachedInputTokens"]) ?? 0,
            outputTokens: intValue(total["outputTokens"]) ?? 0,
            reasoningOutputTokens: intValue(total["reasoningOutputTokens"]) ?? 0,
            contextTokens: contextTokens,
            modelContextWindow: window,
            remainingPercent: CodexTokenUsageInfo.remainingPercent(
                contextTokens: contextTokens,
                contextWindow: window
            ),
            updatedAt: Int(Date().timeIntervalSince1970)
        )
    }
}

enum CodexRateLimitParser {
    private static func intValue(_ value: Any?) -> Int? {
        if let number = value as? NSNumber { return number.intValue }
        if let string = value as? String { return Int(string) }
        return nil
    }

    private static func parseWindow(_ value: Any?) -> CodexRateLimitWindowInfo? {
        guard let dictionary = value as? [String: Any],
              let used = intValue(dictionary["usedPercent"]) else {
            return nil
        }
        return CodexRateLimitWindowInfo(
            usedPercent: max(0, min(100, used)),
            windowDurationMins: intValue(dictionary["windowDurationMins"]),
            resetsAt: intValue(dictionary["resetsAt"])
        )
    }

    private static func parseSnapshot(_ value: Any?, fallbackLimitID: String? = nil) -> CodexRateLimitSnapshotInfo? {
        guard let dictionary = value as? [String: Any] else { return nil }
        let primary = parseWindow(dictionary["primary"])
        let secondary = parseWindow(dictionary["secondary"])
        guard primary != nil || secondary != nil else { return nil }
        let creditsDictionary = dictionary["credits"] as? [String: Any]
        let credits: CodexRateLimitCreditsInfo? = creditsDictionary.map { value in
            CodexRateLimitCreditsInfo(
                balance: value["balance"] as? String,
                hasCredits: (value["hasCredits"] as? Bool) ?? false,
                unlimited: (value["unlimited"] as? Bool) ?? false
            )
        }
        return CodexRateLimitSnapshotInfo(
            limitId: (dictionary["limitId"] as? String) ?? fallbackLimitID,
            planType: dictionary["planType"] as? String,
            primary: primary,
            secondary: secondary,
            credits: credits
        )
    }

    private static func parseWhamWindow(_ value: Any?, now: Int) -> CodexRateLimitWindowInfo? {
        guard let dictionary = value as? [String: Any],
              let used = intValue(dictionary["used_percent"]) else {
            return nil
        }
        let seconds = intValue(dictionary["limit_window_seconds"])
        let resetAt = intValue(dictionary["reset_at"])
            ?? intValue(dictionary["reset_after_seconds"]).map { now + max(0, $0) }
        return CodexRateLimitWindowInfo(
            usedPercent: max(0, min(100, used)),
            windowDurationMins: seconds.map { max(1, $0 / 60) },
            resetsAt: resetAt
        )
    }

    /// Parses `GET /backend-api/wham/usage`, which is the authoritative source used
    /// by the ChatGPT/Codex web UI. The older app-server response uses
    /// `rateLimits`/`rateLimitsByLimitId`; this endpoint uses `rate_limit`.
    private static func parseWhamSnapshot(_ root: [String: Any], now: Int) -> CodexRateLimitSnapshotInfo? {
        guard let rateLimit = root["rate_limit"] as? [String: Any] else { return nil }
        let primary = parseWhamWindow(rateLimit["primary_window"], now: now)
            ?? parseWhamWindow(rateLimit["primary"], now: now)
        let secondary = parseWhamWindow(rateLimit["secondary_window"], now: now)
            ?? parseWhamWindow(rateLimit["secondary"], now: now)
        guard primary != nil || secondary != nil else { return nil }
        let creditsDictionary = root["credits"] as? [String: Any]
        let credits: CodexRateLimitCreditsInfo? = creditsDictionary.map { value in
            let rawBalance = value["balance"]
            let balance: String?
            if let string = rawBalance as? String {
                balance = string
            } else if let number = rawBalance as? NSNumber {
                balance = number.stringValue
            } else {
                balance = nil
            }
            return CodexRateLimitCreditsInfo(
                balance: balance,
                hasCredits: (value["has_credits"] as? Bool) ?? (value["hasCredits"] as? Bool) ?? false,
                unlimited: (value["unlimited"] as? Bool) ?? false
            )
        }
        return CodexRateLimitSnapshotInfo(
            limitId: "codex",
            planType: root["plan_type"] as? String,
            primary: primary,
            secondary: secondary,
            credits: credits
        )
    }

    static func parseWeekly(_ value: Any) -> WeeklyRateLimitInfo {
        guard let dictionary = value as? [String: Any] else {
            return WeeklyRateLimitInfo(
                available: false,
                remainingPercent: 100,
                usedPercent: 0,
                resetsAt: nil,
                windowDurationMins: nil,
                limitId: "",
                planType: "",
                updatedAt: nil,
                error: "额度响应格式无效"
            )
        }

        var snapshots: [CodexRateLimitSnapshotInfo] = []
        if let byLimit = dictionary["rateLimitsByLimitId"] as? [String: Any] {
            if let codex = parseSnapshot(byLimit["codex"], fallbackLimitID: "codex") {
                snapshots.append(codex)
            }
            for key in byLimit.keys.sorted() where key != "codex" {
                if let snapshot = parseSnapshot(byLimit[key], fallbackLimitID: key) {
                    snapshots.append(snapshot)
                }
            }
        }
        if let single = parseSnapshot(dictionary["rateLimits"]) {
            snapshots.append(single)
        }
        let now = Int(Date().timeIntervalSince1970)
        if let wham = parseWhamSnapshot(dictionary, now: now) {
            snapshots.append(wham)
        }

        guard let snapshot = snapshots.first(where: { $0.limitId == "codex" }) ?? snapshots.first else {
            return WeeklyRateLimitInfo(
                available: false,
                remainingPercent: 100,
                usedPercent: 0,
                resetsAt: nil,
                windowDurationMins: nil,
                limitId: snapshots.first?.limitId ?? "",
                planType: snapshots.first?.planType ?? "",
                updatedAt: Int(Date().timeIntervalSince1970),
                error: "当前套餐未返回额度窗口"
            )
        }

        func matchesWeekly(_ window: CodexRateLimitWindowInfo?) -> Bool {
            guard let minutes = window?.windowDurationMins else { return false }
            let expected = 10_080.0
            return Double(minutes) >= expected * 0.95 && Double(minutes) <= expected * 1.05
        }
        // Mirrors codex-rs/tui weekly_status_window: primary weekly first, then secondary fallback.
        let weeklyWindow: CodexRateLimitWindowInfo?
        if matchesWeekly(snapshot.primary) {
            weeklyWindow = snapshot.primary
        } else {
            weeklyWindow = snapshot.secondary
        }
        let fallbackWindow = snapshot.primary ?? snapshot.secondary
        guard let selectedWindow = weeklyWindow ?? fallbackWindow else {
            return WeeklyRateLimitInfo(
                available: false,
                remainingPercent: 100,
                usedPercent: 0,
                resetsAt: nil,
                windowDurationMins: nil,
                limitId: snapshot.limitId ?? "",
                planType: snapshot.planType ?? "",
                updatedAt: Int(Date().timeIntervalSince1970),
                error: "当前套餐未返回额度窗口"
            )
        }

        let remaining = max(0, min(100, 100 - selectedWindow.usedPercent))
        let resetCredits = (dictionary["rateLimitResetCredits"] as? [String: Any])
            .flatMap { intValue($0["availableCount"]) }
        return WeeklyRateLimitInfo(
            available: true,
            remainingPercent: remaining,
            usedPercent: selectedWindow.usedPercent,
            resetsAt: selectedWindow.resetsAt,
            windowDurationMins: selectedWindow.windowDurationMins ?? 10_080,
            limitId: snapshot.limitId ?? "",
            planType: snapshot.planType ?? "",
            updatedAt: Int(Date().timeIntervalSince1970),
            error: "",
            primaryWindow: snapshot.primary,
            secondaryWindow: snapshot.secondary,
            creditsBalance: snapshot.credits?.balance,
            creditsHasCredits: snapshot.credits?.hasCredits ?? false,
            creditsUnlimited: snapshot.credits?.unlimited ?? false,
            resetCreditsAvailableCount: resetCredits
        )
    }
}

enum CodexModelParser {
    private static func valueString(_ any: Any?) -> String? {
        guard let value = any as? String else { return nil }
        return value
    }

    private static func valueInt(_ any: Any?) -> Int? {
        if let number = any as? NSNumber { return number.intValue }
        if let string = any as? String { return Int(string) }
        return nil
    }

    static func parseThread(_ value: Any?) -> CodexThreadSummary? {
        guard let dictionary = value as? [String: Any],
              let id = valueString(dictionary["id"]) else {
            return nil
        }

        return CodexThreadSummary(
            id: id,
            name: valueString(dictionary["name"]),
            preview: valueString(dictionary["preview"]) ?? "",
            cwd: valueString(dictionary["cwd"]),
            projectId: valueString(dictionary["projectId"]),
            createdAt: valueInt(dictionary["createdAt"]),
            updatedAt: valueInt(dictionary["updatedAt"]),
            recencyAt: valueInt(dictionary["recencyAt"]),
            modelProvider: valueString(dictionary["modelProvider"]),
            model: valueString(dictionary["model"])
        )
    }

    static func parseThreadList(_ value: Any) -> (threads: [CodexThreadSummary], nextCursor: String?) {
        guard let dictionary = value as? [String: Any] else { return ([], nil) }
        let rawThreads = dictionary["data"] as? [Any] ?? []
        return (
            rawThreads.compactMap(parseThread),
            valueString(dictionary["nextCursor"])
        )
    }

    static func parseThreadRead(_ value: Any) -> CodexThreadSummary? {
        guard let dictionary = value as? [String: Any] else { return nil }
        return parseThread(dictionary["thread"])
    }

    static func parseThreadStart(_ value: Any) -> CodexThreadSummary? {
        guard let dictionary = value as? [String: Any] else { return nil }
        return parseThread(dictionary["thread"] ?? value)
    }

    static func parseThreadResume(_ value: Any) -> CodexThreadSummary? {
        guard let dictionary = value as? [String: Any] else { return nil }
        return parseThread(dictionary["thread"] ?? value)
    }

    static func parseTurnStartID(_ value: Any) -> String? {
        guard let dictionary = value as? [String: Any],
              let turn = dictionary["turn"] as? [String: Any] else {
            return nil
        }
        return valueString(turn["id"])
    }

    static func parseMessagesFromTurnsResponse(_ value: Any) -> (messages: [ChatMessage], nextCursor: String?) {
        guard let dictionary = value as? [String: Any] else { return ([], nil) }
        let rawTurns = dictionary["data"] as? [Any] ?? []
        return (
            messagesFromTurns(rawTurns),
            valueString(dictionary["nextCursor"])
        )
    }

    static func parseTimelineFromTurnsResponse(
        _ value: Any
    ) -> (timeline: CodexThreadTimeline, nextCursor: String?) {
        guard let dictionary = value as? [String: Any] else {
            return (CodexThreadTimeline(messages: [], items: []), nil)
        }
        let rawTurns = dictionary["data"] as? [Any] ?? []
        return (
            CodexThreadTimeline(
                messages: messagesFromTurns(rawTurns),
                items: rawItemsFromTurns(rawTurns)
            ),
            valueString(dictionary["nextCursor"])
        )
    }

    static func parseMessagesFromThreadRead(_ value: Any) -> [ChatMessage] {
        guard let dictionary = value as? [String: Any],
              let thread = dictionary["thread"] as? [String: Any],
              let turns = thread["turns"] as? [Any] else {
            return []
        }
        return messagesFromTurns(turns)
    }

    static func parseTimelineFromThreadRead(_ value: Any) -> CodexThreadTimeline {
        guard let dictionary = value as? [String: Any],
              let thread = dictionary["thread"] as? [String: Any],
              let turns = thread["turns"] as? [Any] else {
            return CodexThreadTimeline(messages: [], items: [])
        }
        return CodexThreadTimeline(
            messages: messagesFromTurns(turns),
            items: rawItemsFromTurns(turns)
        )
    }

    static func parseMessage(fromItem value: Any?) -> ChatMessage? {
        guard let item = value as? [String: Any],
              let type = valueString(item["type"]) else {
            return nil
        }

        let id = valueString(item["id"]) ?? UUID().uuidString
        switch type {
        case "userMessage":
            let content = item["content"] as? [Any] ?? []
            let text = content.compactMap { contentText($0) }.joined()
            guard !text.isEmpty else { return nil }
            return ChatMessage(id: id, role: .user, text: text, isStreaming: false)

        case "agentMessage":
            guard let text = valueString(item["text"]), !text.isEmpty else { return nil }
            return ChatMessage(id: id, role: .assistant, text: text, isStreaming: false)

        default:
            return nil
        }
    }

    private static func messagesFromTurns(_ rawTurns: [Any]) -> [ChatMessage] {
        var messages: [ChatMessage] = []
        for rawTurn in rawTurns {
            guard let turn = rawTurn as? [String: Any],
                  let items = turn["items"] as? [Any] else {
                continue
            }
            for item in items {
                if let message = parseMessage(fromItem: item) {
                    messages.append(message)
                }
            }
        }
        return messages
    }

    private static func rawItemsFromTurns(_ rawTurns: [Any]) -> [[String: Any]] {
        var items: [[String: Any]] = []
        var seen = Set<String>()
        for rawTurn in rawTurns {
            guard let turn = rawTurn as? [String: Any] else { continue }
            let turnID = valueString(turn["id"]) ?? ""
            let turnStatus = valueString(turn["status"]) ?? "completed"
            let rawStarted = valueInt(turn["startedAt"]) ?? valueInt(turn["startedAtMs"])
            let rawCompleted = valueInt(turn["completedAt"]) ?? valueInt(turn["completedAtMs"])
            let turnStartedAtMs = rawStarted.map { $0 > 10_000_000_000 ? $0 : $0 * 1_000 }
            let turnCompletedAtMs = rawCompleted.map { $0 > 10_000_000_000 ? $0 : $0 * 1_000 }
            let turnDurationMs = valueInt(turn["durationMs"]) ?? {
                guard let turnStartedAtMs, let turnCompletedAtMs, turnCompletedAtMs >= turnStartedAtMs else { return nil }
                return turnCompletedAtMs - turnStartedAtMs
            }()
            let rawItems = turn["items"] as? [[String: Any]] ?? []
            for rawItem in rawItems {
                guard let id = valueString(rawItem["id"]), !id.isEmpty else { continue }
                let key = turnID.isEmpty ? id : "\(turnID):\(id)"
                guard seen.insert(key).inserted else { continue }
                var item = rawItem
                if item["turnId"] == nil, !turnID.isEmpty {
                    item["turnId"] = turnID
                }
                if item["_turnStatus"] == nil {
                    item["_turnStatus"] = turnStatus
                }
                if let turnStartedAtMs { item["_turnStartedAtMs"] = turnStartedAtMs }
                if let turnCompletedAtMs { item["_turnCompletedAtMs"] = turnCompletedAtMs }
                if let turnDurationMs { item["_turnDurationMs"] = turnDurationMs }
                items.append(item)
            }
        }
        return items
    }

    private static func contentText(_ value: Any) -> String? {
        guard let content = value as? [String: Any],
              let type = valueString(content["type"]) else {
            return nil
        }

        switch type {
        case "text":
            return valueString(content["text"])
        case "image", "localImage":
            return "[图片]"
        case "audio", "localAudio":
            return "[音频]"
        case "skill":
            let name = valueString(content["name"]) ?? "skill"
            return "[技能: \(name)]"
        case "mention":
            let name = valueString(content["name"]) ?? "mention"
            return "[@\(name)]"
        default:
            return nil
        }
    }
}

enum CodexCapabilityParser {
    static func parseSkills(_ value: Any) -> [CodexSkillInfo] {
        guard let dictionary = value as? [String: Any],
              let entries = dictionary["data"] as? [[String: Any]] else {
            return []
        }
        var result: [CodexSkillInfo] = []
        var seen = Set<String>()
        for entry in entries {
            let skills = entry["skills"] as? [[String: Any]] ?? []
            for skill in skills {
                guard let name = skill["name"] as? String, !name.isEmpty else { continue }
                let path = (skill["path"] as? String) ?? ""
                let id = path.isEmpty ? name : path
                guard seen.insert(id).inserted else { continue }
                result.append(CodexSkillInfo(
                    id: id,
                    name: name,
                    description: (skill["description"] as? String) ?? "",
                    scope: (skill["scope"] as? String) ?? "unknown",
                    path: path,
                    enabled: (skill["enabled"] as? Bool) ?? true,
                    pluginId: skill["pluginId"] as? String
                ))
            }
        }
        return result.sorted { lhs, rhs in
            if lhs.enabled != rhs.enabled { return lhs.enabled && !rhs.enabled }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    static func parsePlugins(_ value: Any) -> [CodexPluginInfo] {
        guard let dictionary = value as? [String: Any],
              let marketplaces = dictionary["marketplaces"] as? [[String: Any]] else {
            return []
        }
        var result: [CodexPluginInfo] = []
        var seen = Set<String>()
        for marketplace in marketplaces {
            let marketplaceName = (marketplace["name"] as? String) ?? "marketplace"
            let marketplacePath = (marketplace["path"] as? String) ?? ""
            let plugins = marketplace["plugins"] as? [[String: Any]] ?? []
            for plugin in plugins {
                guard let id = plugin["id"] as? String, !id.isEmpty else { continue }
                let key = "\(marketplaceName):\(id)"
                guard seen.insert(key).inserted else { continue }
                let source = plugin["source"] as? [String: Any] ?? [:]
                let sourceType = (source["type"] as? String) ?? "unknown"
                let sourceValue = (source["url"] as? String)
                    ?? (source["path"] as? String)
                    ?? (source["package"] as? String)
                    ?? ""
                result.append(CodexPluginInfo(
                    id: key,
                    pluginID: id,
                    name: (plugin["name"] as? String) ?? id,
                    version: (plugin["version"] as? String) ?? (plugin["localVersion"] as? String),
                    marketplace: marketplaceName,
                    marketplacePath: marketplacePath,
                    sourceType: sourceType,
                    sourceValue: sourceValue,
                    enabled: (plugin["enabled"] as? Bool) ?? false,
                    installed: (plugin["installed"] as? Bool) ?? false
                ))
            }
        }
        return result.sorted { lhs, rhs in
            if lhs.installed != rhs.installed { return lhs.installed && !rhs.installed }
            if lhs.enabled != rhs.enabled { return lhs.enabled && !rhs.enabled }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    static func parseMCPServers(_ value: Any) -> [CodexMCPServerInfo] {
        guard let dictionary = value as? [String: Any],
              let servers = dictionary["data"] as? [[String: Any]] else {
            return []
        }
        return servers.compactMap { server in
            guard let name = server["name"] as? String, !name.isEmpty else { return nil }
            let tools = server["tools"] as? [String: Any] ?? [:]
            let auth = (server["authStatus"] as? String) ?? "unknown"
            let runtime = (server["runtimeStatus"] as? String) ?? "notStarted"
            let error = server["toolsError"] as? String
            return CodexMCPServerInfo(
                name: name,
                authStatus: auth,
                runtimeStatus: runtime,
                toolCount: tools.count,
                toolsError: error
            )
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
