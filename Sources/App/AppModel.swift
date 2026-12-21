import AppKit
import Combine
import Foundation

struct ApprovalPrompt: Identifiable {
    let id = UUID()
    let rpcID: Any
    let title: String
    let details: String
    let acceptResult: Any
    let declineResult: Any
}

@MainActor
final class AppModel: ObservableObject {
    @Published var statusText = "未连接"
    @Published var codexHome: String
    @Published var codexBinary: String
    @Published var projects: [LocalProject] = []
    @Published var selectedProjectID: String?
    @Published var threads: [CodexThreadSummary] = []
    @Published var threadSearchResults: [CodexThreadSearchResult] = []
    @Published var isSearchingThreads = false
    @Published var threadSearchError: String?
    @Published var archivedThreads: [CodexThreadSummary] = []
    @Published var isRefreshingArchivedThreads = false
    @Published var selectedThreadID: String?
    @Published var selectedThread: CodexThreadSummary?
    @Published var conversationSummary: [String: Any] = [:]
    @Published var messages: [ChatMessage] = []
    @Published var transcriptItems: [[String: Any]] = []
    @Published var mentionFiles: [[String: Any]] = []
    @Published var isSearchingMentionFiles = false
    @Published var threadRuntimes: [String: CodexThreadRuntimeInfo] = [:]
    @Published var developerInstructions = ""
    @Published var modelProviderID = "openai"
    @Published var modelProviders: [CodexModelProviderInfo] = []
    @Published var canChangeDefaultModelProvider = false
    @Published var isRefreshingConfig = false
    @Published var defaultWorkingDirectory: String
    @Published var preventSleepWhileRunning: Bool
    @Published var taskCompletionNotificationsEnabled: Bool
    @Published private(set) var unreadThreadIDs: [String] = []
    @Published var dotProfileName = ""
    @Published var dotMessages: [CodexDotMessage] = []
    @Published var dotError: String?
    @Published var isLoadingDot = false
    @Published var isSendingDot = false
    @Published var isDotLoaded = false
    @Published var dotNeedsSetup = false
    @Published var composerText = ""
    @Published var isConnecting = false
    @Published var isRefreshing = false
    @Published var isLoadingThread = false
    @Published var isBusy = false
    @Published var activeThreadID: String?
    @Published var errorMessage: String?
    @Published var infoMessage: String?
    @Published var approvalPrompt: ApprovalPrompt?
    @Published var lastStderr = ""

    @Published var isAuthenticated = false
    @Published var authEmail = ""
    @Published var authName = ""
    @Published var authStatusText = "未登录 ChatGPT"
    @Published var isSigningIn = false
    @Published var hasChatGPTPlanUsage = false
    @Published var authPlanType = ""
    @Published var accounts: [SIWCAccountSummary] = []
    @Published var isAddingAccount = false
    @Published var isSwitchingAccount = false
    @Published var nativeAuthStatusText = "等待检查套餐认证"
    @Published var models: [SIWCModel] = []
    @Published var selectedModelSlug: String?
    @Published var selectedReasoningEffort: String?
    @Published var selectedServiceTier: String?
    @Published var usesDefaultModel = true
    @Published var isRefreshingModels = false

    @Published var permissionMode: CodexPermissionMode
    @Published var permissionProfiles: [CodexPermissionProfileInfo] = []
    @Published var rateLimitInfo = WeeklyRateLimitInfo.unknown
    @Published var isRefreshingRateLimit = false

    @Published var voicePhase = "idle"
    @Published var voiceStatusText = "轻点麦克风开始语音对话"
    @Published var voiceError: String?
    @Published var voiceThreadID: String?
    @Published var voiceSelected = ""
    @Published var voiceOptions: [CodexVoiceOptionInfo] = []
    @Published var isRefreshingVoiceSettings = false
    @Published var voiceUserTranscript = ""
    @Published var voiceAssistantTranscript = ""

    @Published var skills: [CodexSkillInfo] = []
    @Published var plugins: [CodexPluginInfo] = []
    @Published var mcpServers: [CodexMCPServerInfo] = []
    @Published var apps: [CodexAppInfo] = []
    @Published var hooks: [CodexHookInfo] = []
    @Published var isRefreshingCapabilities = false
    @Published var capabilitiesError: String?
    @Published var isCapabilitiesPresented = false
    @Published var externalAgentConfigItems: [[String: Any]] = []
    @Published var externalAgentConnectors: [[String: Any]] = []
    @Published var isDetectingExternalAgentConfig = false
    @Published var isImportingExternalAgentConfig = false
    @Published var externalAgentImportMessage = ""
    @Published var externalAgentImportError = ""
    @Published var gitStatusOutput = ""
    @Published var gitStatusPath = ""
    @Published var isRefreshingGitStatus = false
    @Published var gitStatusError = ""
    @Published var pinnedProjectIDs: [String] = []
    @Published var accountProfiles: [String: SIWCAccountProfile] = [:]

    private let client = CodexAppServerClient()
    private let authManager = SIWCAuthManager()
    private var didStart = false
    private var isShuttingDown = false
    private var activeTurnID: String?
    private var activeAccessToken: String?
    private var activeChatGPTAccountID: String?
    private var activeUsesNativeChatGPTAuth = false
    private var tokenRefreshTimer: Timer?
    private var rateLimitRecoveryTimer: Timer?
    private var tokenRefreshRetryCount = 0
    private var sessionIdentityInFlight = Set<String>()
    private var mentionSearchGeneration = 0
    private var threadLoadGeneration = 0
    private var loadedThreadIDs = Set<String>()
    private var runningThreadIDs = Set<String>()
    private var runningTurnByThread: [String: String] = [:]
    private var autoCompactAttempts: [String: Date] = [:]
    private var unreadTracker = UnreadThreadTracker()
    private var activeUnreadAccountKey = ""
    private var unreadActivationObservers: [NSObjectProtocol] = []
    private var transcriptCache: [String: [[String: Any]]] = [:]
    private var transcriptCacheOrder: [String] = []
    private var messageCache: [String: [ChatMessage]] = [:]
    private var voiceStopFallback: DispatchWorkItem?
    private var suppressNextExitNotification = false
    private var configuredModelSlug: String?
    private var configuredReasoningEffort: String?
    private var configuredServiceTier: String?
    private var isSyncingCapabilityPlugins = false
    private var sleepActivity: NSObjectProtocol?
    private let dotClient = DotClient()
    private let webQuotaClient = ChatGPTWebQuotaClient()
    let oauthBridgeManager = OAuthBridgeManager()
    private var dotRoomID: String?
    private var dotRefreshTimer: Timer?
    private let baseCodexHome: String
    private var pinnedProjectTimestamps: [String: Double] = [:]
    private var profileFetchInFlight = Set<String>()
    private static let pinnedProjectsDefaultsPrefix = "local.chatgpt.plus.pinned-projects."
    private static let accountProfilesDefaultsKey = "local.chatgpt.plus.account-profiles-v1"
    private static let unreadThreadIDsDefaultsKey = "local.chatgpt.plus.unread-thread-ids-v1"
    var onVoiceAudioChunk: ((CodexVoiceAudioChunk) -> Void)?
    var onFetchWebAccountProfile: ((String, @escaping (Result<SIWCAccountProfile, Error>) -> Void) -> Void)?

    init() {
        let baseCodexHome = CodexAppServerClient.defaultCodexHome()
        self.baseCodexHome = baseCodexHome
        self.codexHome = baseCodexHome
        let savedDirectory = UserDefaults.standard.string(forKey: "local.chatgpt.plus.default-working-directory")
        defaultWorkingDirectory = savedDirectory ?? FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Documents", isDirectory: true)
            .appendingPathComponent("ChatGPT Plus", isDirectory: true)
            .path
        preventSleepWhileRunning = UserDefaults.standard.object(forKey: "local.chatgpt.plus.prevent-sleep") as? Bool ?? false
        taskCompletionNotificationsEnabled = UserDefaults.standard.object(forKey: "local.chatgpt.plus.notify-on-complete") as? Bool ?? true
        permissionMode = CodexPermissionMode.storedValue(
            UserDefaults.standard.string(forKey: "local.chatgpt.plus.permission-mode")
        )
        codexBinary = CodexAppServerClient.resolveCodexBinary()
        configureClient()
        installUnreadActivationObservers()
        loadCachedAccountProfiles()
        if let connection = authManager.currentConnection() {
            applyConnection(connection)
            codexHome = codexHome(for: connection, migrateLegacyActiveAccount: true)
        }
        accounts = authManager.accountSummaries()
        oauthBridgeManager.onChange = { [weak self] in
            self?.objectWillChange.send()
        }
    }

    private func configureClient() {
        client.callbackQueue = .main
        client.onNotification = { [weak self] method, params in
            self?.handleNotification(method, params)
        }
        client.onServerRequest = { [weak self] rpcID, method, params in
            self?.handleServerRequest(rpcID, method, params)
        }
        client.onStderr = { [weak self] text in
            self?.lastStderr = text
        }
        client.onExit = { [weak self] status in
            guard let self, !self.isShuttingDown else { return }
            if self.suppressNextExitNotification {
                self.suppressNextExitNotification = false
                return
            }
            self.statusText = "独立本地运行时已退出"
            self.errorMessage = "独立 app-server 退出 (status=\(status))"
        }
    }

    var projectDatabasePath: String {
        (codexHome as NSString).appendingPathComponent("state_5.sqlite")
    }

    private func stopClientSilently() {
        guard client.isRunning else { return }
        suppressNextExitNotification = true
        client.stopAndWait()
    }

    var usesNativeChatGPTAuth: Bool {
        activeUsesNativeChatGPTAuth
    }

    var oauthBridgeSnapshot: [String: Any] {
        oauthBridgeManager.snapshotDictionary
    }

    var selectedThreadRuntime: CodexThreadRuntimeInfo? {
        guard let selectedThreadID else { return nil }
        return threadRuntimes[selectedThreadID]
    }

    func runtime(for threadID: String) -> CodexThreadRuntimeInfo {
        threadRuntimes[threadID] ?? .idle(threadID: threadID)
    }

    private func updateRuntime(
        _ threadID: String,
        _ mutate: (inout CodexThreadRuntimeInfo) -> Void
    ) {
        var runtime = threadRuntimes[threadID] ?? .idle(threadID: threadID)
        mutate(&runtime)
        threadRuntimes[threadID] = runtime
        if runtime.isRunning {
            runtime.terminalStatus = ""
            runningThreadIDs.insert(threadID)
        } else {
            runningThreadIDs.remove(threadID)
        }
        if selectedThreadID == threadID {
            isBusy = runtime.isRunning
        }
        updateSleepActivity()
    }

    /// Mirrors Codex desktop's per-thread in-memory view state: switching
    /// threads does not discard the live transcript or final messages of
    /// another running thread. Cache size stays bounded while running threads
    /// are retained.
    private func storeTranscript(_ items: [[String: Any]], for threadID: String) {
        guard !threadID.isEmpty else { return }
        transcriptCache[threadID] = items
        transcriptCacheOrder.removeAll { $0 == threadID }
        transcriptCacheOrder.append(threadID)
        if selectedThreadID == threadID {
            transcriptItems = items
        }
        var excess = transcriptCacheOrder.count - 24
        while excess > 0, let index = transcriptCacheOrder.firstIndex(where: { candidate in
            candidate != selectedThreadID && !runningThreadIDs.contains(candidate)
        }) {
            let evicted = transcriptCacheOrder.remove(at: index)
            transcriptCache.removeValue(forKey: evicted)
            messageCache.removeValue(forKey: evicted)
            excess -= 1
        }
    }

    private func storeMessages(_ items: [ChatMessage], for threadID: String) {
        guard !threadID.isEmpty else { return }
        messageCache[threadID] = items
        if selectedThreadID == threadID {
            messages = items
        }
    }

    private func mutateMessages(
        _ threadID: String,
        _ mutate: (inout [ChatMessage]) -> Void
    ) {
        var items = messageCache[threadID] ?? (selectedThreadID == threadID ? messages : [])
        mutate(&items)
        storeMessages(items, for: threadID)
    }

    private func mutateTranscript(
        _ threadID: String,
        _ mutate: (inout [[String: Any]]) -> Void
    ) {
        var items = transcriptCache[threadID] ?? (selectedThreadID == threadID ? transcriptItems : [])
        mutate(&items)
        storeTranscript(items, for: threadID)
    }

    private func updateSleepActivity() {
        let hasRunningTasks = threadRuntimes.values.contains(where: { $0.isRunning })
        if preventSleepWhileRunning && hasRunningTasks {
            if sleepActivity == nil {
                sleepActivity = ProcessInfo.processInfo.beginActivity(
                    options: [.userInitiated, .idleSystemSleepDisabled],
                    reason: "ChatGPT Plus 正在执行本地任务"
                )
            }
        } else if let sleepActivity {
            ProcessInfo.processInfo.endActivity(sleepActivity)
            self.sleepActivity = nil
        }
    }

    func setPreventSleepWhileRunning(_ enabled: Bool) {
        preventSleepWhileRunning = enabled
        UserDefaults.standard.set(enabled, forKey: "local.chatgpt.plus.prevent-sleep")
        updateSleepActivity()
    }

    func setTaskCompletionNotificationsEnabled(_ enabled: Bool) {
        taskCompletionNotificationsEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: "local.chatgpt.plus.notify-on-complete")
        if enabled {
            TaskNotificationManager.shared.requestAuthorizationIfNeeded()
        }
    }

    var unreadThreadCount: Int { unreadTracker.count }

    func isThreadUnread(_ threadID: String) -> Bool {
        unreadTracker.contains(threadID)
    }

    func setThreadUnread(_ threadID: String, _ unread: Bool) {
        let changed = unread ? unreadTracker.markUnread(threadID) : unreadTracker.markRead(threadID)
        guard changed else { return }
        unreadThreadIDs = unreadTracker.orderedThreadIDs
        persistUnreadState()
        updateDockBadge()
    }

    func markThreadUnread(_ threadID: String) {
        setThreadUnread(threadID, true)
    }

    func markThreadRead(_ threadID: String) {
        setThreadUnread(threadID, false)
    }

    func markAllThreadsRead() {
        guard unreadTracker.clear() > 0 else { return }
        unreadThreadIDs = []
        persistUnreadState()
        updateDockBadge()
    }

    private func installUnreadActivationObservers() {
        let names: [Notification.Name] = [
            NSApplication.didBecomeActiveNotification,
            NSApplication.didUnhideNotification,
            NSWindow.didBecomeKeyNotification,
        ]
        for name in names {
            let token = NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.markSelectedThreadReadIfVisible()
                }
            }
            unreadActivationObservers.append(token)
        }
    }

    private func isActivelyViewingThread(_ threadID: String) -> Bool {
        guard selectedThreadID == threadID, NSApp.isActive else { return false }
        return NSApp.windows.contains { window in
            window.isVisible && !window.isMiniaturized && window.isKeyWindow
        }
    }

    private func markSelectedThreadReadIfVisible() {
        guard let threadID = selectedThreadID, isActivelyViewingThread(threadID) else { return }
        setThreadUnread(threadID, false)
    }

    private func loadUnreadState(for accountKey: String) {
        activeUnreadAccountKey = accountKey
        var store: [String: [String]] = [:]
        if let data = UserDefaults.standard.data(forKey: Self.unreadThreadIDsDefaultsKey),
           let decoded = try? JSONDecoder().decode([String: [String]].self, from: data) {
            store = decoded
        }
        unreadTracker.replace(with: store[accountKey] ?? [])
        unreadThreadIDs = unreadTracker.orderedThreadIDs
        updateDockBadge()
    }

    private func persistUnreadState() {
        guard !activeUnreadAccountKey.isEmpty else { return }
        var store: [String: [String]] = [:]
        if let data = UserDefaults.standard.data(forKey: Self.unreadThreadIDsDefaultsKey),
           let decoded = try? JSONDecoder().decode([String: [String]].self, from: data) {
            store = decoded
        }
        let ids = unreadTracker.orderedThreadIDs
        if ids.isEmpty {
            store.removeValue(forKey: activeUnreadAccountKey)
        } else {
            store[activeUnreadAccountKey] = ids
        }
        if let data = try? JSONEncoder().encode(store) {
            UserDefaults.standard.set(data, forKey: Self.unreadThreadIDsDefaultsKey)
        }
    }

    private func updateDockBadge() {
        NSApp.dockTile.badgeLabel = unreadTracker.count > 0 ? String(unreadTracker.count) : nil
    }

    func chooseDefaultWorkingDirectory(completion: @escaping (Error?) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.prompt = "选择"
        panel.message = "选择项目外新聊天的工作目录"
        guard panel.runModal() == .OK, let url = panel.url else {
            completion(nil)
            return
        }
        let path = LocalProject.normalize(url.path)
        defaultWorkingDirectory = path
        UserDefaults.standard.set(path, forKey: "local.chatgpt.plus.default-working-directory")
        infoMessage = "项目外聊天目录已设置为：\(path)"
        completion(nil)
    }

    private func ensureDefaultWorkingDirectory() -> String? {
        let path = LocalProject.normalize(defaultWorkingDirectory)
        do {
            try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
            return path
        } catch {
            errorMessage = "无法创建默认聊天目录：\(error.localizedDescription)"
            return nil
        }
    }

    private func upsertRuntimeNode(_ node: CodexTaskNodeInfo, threadID: String) {
        updateRuntime(threadID) { runtime in
            if let index = runtime.taskNodes.firstIndex(where: { $0.id == node.id }) {
                runtime.taskNodes[index] = node
            } else {
                runtime.taskNodes.append(node)
            }
            runtime.taskNodes.sort { ($0.startedAtMs ?? 0) < ($1.startedAtMs ?? 0) }
            if node.kind == "compact" {
                runtime.isCompacting = node.status != "completed" && node.status != "failed"
            }
        }
    }

    func refreshConfig() {
        guard client.isRunning, !isRefreshingConfig else { return }
        isRefreshingConfig = true
        client.readConfig(cwd: selectedThread?.cwd) { [weak self] result in
            guard let self else { return }
            self.isRefreshingConfig = false
            if case .success(let response) = result,
               let config = response["config"] as? [String: Any] {
                self.developerInstructions = (config["developer_instructions"] as? String)
                    ?? (config["instructions"] as? String)
                    ?? ""
                self.configuredModelSlug = config["model"] as? String
                self.configuredReasoningEffort = config["model_reasoning_effort"] as? String
                self.configuredServiceTier = config["service_tier"] as? String
                self.modelProviderID = (config["model_provider"] as? String) ?? "openai"
                self.usesDefaultModel = self.configuredModelSlug == nil
                self.applyConfiguredModelSelection()
            }
        }
    }

    func refreshModelProviders() {
        guard client.isRunning else { return }
        client.listModelProviders { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            case .success(let response):
                self.modelProviders = response.providers
                self.canChangeDefaultModelProvider = response.canChangeDefault
                if !response.defaultProviderID.isEmpty {
                    self.modelProviderID = response.defaultProviderID
                }
            }
        }
    }

    func setDefaultModelProvider(_ provider: CodexModelProviderInfo) {
        guard canChangeDefaultModelProvider else {
            errorMessage = "当前提供商由托管配置或登录体系固定，不能在此修改。"
            return
        }
        guard !provider.isDefault else { return }
        client.setDefaultModelProvider(providerID: provider.id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                self.modelProviderID = provider.id
                self.infoMessage = "默认模型提供商已切换为：\(provider.name)"
                self.refreshConfig()
                self.refreshModelProviders()
                self.refreshModels()
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func detectExternalAgentConfig() {
        guard client.isRunning, !isDetectingExternalAgentConfig else { return }
        isDetectingExternalAgentConfig = true
        externalAgentImportError = ""
        externalAgentImportMessage = ""
        let cwds = Array(Set(projects.flatMap(\.roots) + [selectedThread?.cwd].compactMap { $0 }))
        client.detectExternalAgentConfig(
            cwds: cwds,
            includeHome: true,
            maxSessionAgeDays: 3650,
            maxSessions: 200
        ) { [weak self] result in
            guard let self else { return }
            self.isDetectingExternalAgentConfig = false
            switch result {
            case .success(let response):
                self.externalAgentConfigItems = response["items"] as? [[String: Any]] ?? []
                self.externalAgentConnectors = response["connectors"] as? [[String: Any]] ?? []
                if self.externalAgentConfigItems.isEmpty && self.externalAgentConnectors.isEmpty {
                    self.externalAgentImportMessage = "官方检测未发现可导入的其他智能体配置。"
                }
            case .failure(let error):
                self.externalAgentImportError = error.localizedDescription
            }
        }
    }

    func importExternalAgentConfig(indices: [Int]) {
        guard client.isRunning, !isImportingExternalAgentConfig else { return }
        let selected = indices.sorted().compactMap { index -> [String: Any]? in
            guard index >= 0, index < externalAgentConfigItems.count else { return nil }
            return externalAgentConfigItems[index]
        }
        guard !selected.isEmpty else {
            externalAgentImportError = "请至少选择一项要导入的配置。"
            return
        }
        isImportingExternalAgentConfig = true
        externalAgentImportError = ""
        externalAgentImportMessage = ""
        client.importExternalAgentConfig(items: selected) { [weak self] result in
            guard let self else { return }
            self.isImportingExternalAgentConfig = false
            switch result {
            case .success(let importID):
                self.externalAgentImportMessage = "已通过官方迁移流程提交导入（任务：\(importID)）"
                self.refreshConfig()
                self.refreshCapabilities()
                self.refreshHooks()
                self.refreshModelProviders()
            case .failure(let error):
                self.externalAgentImportError = error.localizedDescription
            }
        }
    }

    func refreshGitStatus() {
        guard client.isRunning, !isRefreshingGitStatus else { return }
        let cwd = selectedThread?.cwd
            ?? selectedProject?.primaryRoot
            ?? LocalProject.normalize(defaultWorkingDirectory)
        guard !cwd.isEmpty else { return }
        isRefreshingGitStatus = true
        gitStatusPath = cwd
        gitStatusError = ""
        client.runGitStatus(cwd: cwd) { [weak self] result in
            guard let self else { return }
            self.isRefreshingGitStatus = false
            switch result {
            case .success(let output):
                self.gitStatusOutput = output
            case .failure(let error):
                self.gitStatusOutput = ""
                self.gitStatusError = error.localizedDescription
            }
        }
    }

    private func applyConfiguredModelSelection() {
        guard !models.isEmpty else { return }
        if let configuredModelSlug,
           let model = models.first(where: { $0.slug == configuredModelSlug }) {
            selectedModelSlug = model.slug
            if let configuredReasoningEffort,
               model.supportedReasoningEfforts.contains(configuredReasoningEffort) {
                selectedReasoningEffort = configuredReasoningEffort
            }
            if let configuredServiceTier,
               model.serviceTiers.contains(where: { $0.id == configuredServiceTier }) {
                selectedServiceTier = configuredServiceTier
            } else {
                selectedServiceTier = model.defaultServiceTier
            }
        } else if models.contains(where: { $0.isDefault }) {
            let model = models.first(where: { $0.isDefault })
            selectedModelSlug = model?.slug
            selectedServiceTier = model?.defaultServiceTier
        }
    }

    func saveGlobalInstructions(_ text: String, completion: @escaping (Error?) -> Void) {
        let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines)
        client.writeConfigValue(
            keyPath: "developer_instructions",
            value: normalized,
            mergeStrategy: "replace",
            reloadUserConfig: true
        ) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                completion(error)
            case .success:
                self.developerInstructions = normalized
                self.infoMessage = "全局指令已写入专属 Codex 配置"
                completion(nil)
            }
        }
    }

    func loadDot(silent: Bool = false) {
        // Dot is a ChatGPT web-session capability. Dynamic email-OAuth tokens
        // intentionally omit chatgpt_account_id, so the presence of a ChatGPT
        // login is sufficient here; DotClient uses the app-private web session.
        guard isAuthenticated, authManager.currentConnection() != nil else {
            dotError = "请先登录 ChatGPT 账号后再连接 Dot"
            dotMessages = []
            isDotLoaded = false
            dotNeedsSetup = false
            return
        }
        if !silent { isLoadingDot = true }
        dotError = nil
        dotNeedsSetup = false
        dotClient.load { [weak self] result in
            guard let self else { return }
            self.isLoadingDot = false
            switch result {
            case .failure(let error):
                if error is DotNotProvisionedError {
                    self.dotProfileName = ""
                    self.dotRoomID = nil
                    self.dotMessages = []
                    self.dotError = nil
                    self.isDotLoaded = false
                    self.dotNeedsSetup = true
                    self.closeDot()
                    return
                }
                self.dotError = error.localizedDescription
                self.isDotLoaded = false
                self.dotNeedsSetup = false
            case .success(let snapshot):
                self.dotProfileName = snapshot.profileName
                self.dotRoomID = snapshot.roomID
                self.dotMessages = snapshot.messages
                self.isDotLoaded = true
                self.dotError = nil
                self.dotNeedsSetup = false
                self.dotClient.markRead(roomID: snapshot.roomID)
                self.scheduleDotPolling()
            }
        }
    }

    func handleChatGPTWebAuthentication() {
        refreshRateLimits()
        if dotError != nil || dotNeedsSetup || isDotLoaded || isLoadingDot {
            loadDot(silent: isDotLoaded)
        }
    }

    private func scheduleDotPolling() {
        guard dotRefreshTimer == nil else { return }
        dotRefreshTimer = Timer.scheduledTimer(withTimeInterval: 4, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                self?.loadDot(silent: true)
            }
        }
    }

    func closeDot() {
        dotRefreshTimer?.invalidate()
        dotRefreshTimer = nil
    }

    func sendDotMessage(_ rawText: String) {
        let text = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let roomID = dotRoomID, authManager.currentConnection() != nil else { return }
        isSendingDot = true
        dotError = nil
        dotClient.send(text: text, roomID: roomID) { [weak self] result in
            guard let self else { return }
            self.isSendingDot = false
            switch result {
            case .failure(let error):
                self.dotError = error.localizedDescription
            case .success:
                self.loadDot(silent: true)
            }
        }
    }

    func interruptTurn(threadID: String) {
        guard let turnID = runtime(for: threadID).activeTurnID, !turnID.isEmpty else { return }
        client.interruptTurn(threadID: threadID, turnID: turnID) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                self.updateRuntime(threadID) { runtime in
                    runtime.statusText = "正在停止"
                }
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func compactThread(threadID: String, automatic: Bool = false) {
        client.compactThread(threadID: threadID) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                self.updateRuntime(threadID) { runtime in
                    runtime.isCompacting = true
                    runtime.statusText = automatic ? "正在自动压缩上下文" : "正在压缩上下文"
                }
            case .failure(let error):
                if automatic {
                    self.lastStderr = "Automatic compaction failed: \(error.localizedDescription)"
                } else {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func maybeAutoCompact(threadID: String) {
        guard threadID == selectedThreadID, threadID == activeThreadID else { return }
        let runtime = runtime(for: threadID)
        guard runtime.queueCount == 0, runtime.queuedMessages.isEmpty else { return }
        if let window = runtime.tokenUsage.modelContextWindow,
           window > 12_000,
           runtime.tokenUsage.remainingPercent > CodexAutoCompactionPolicy.remainingPercentThreshold {
            autoCompactAttempts.removeValue(forKey: threadID)
            return
        }
        guard CodexAutoCompactionPolicy.shouldCompact(
            usage: runtime.tokenUsage,
            isRunning: runtime.isRunning,
            isCompacting: runtime.isCompacting,
            lastAttemptAt: autoCompactAttempts[threadID]
        ) else { return }
        autoCompactAttempts[threadID] = Date()
        compactThread(threadID: threadID, automatic: true)
    }

    var threadGroups: [ThreadGroup] {
        var groups: [ThreadGroup] = []
        var assignedThreads = Set<String>()

        for project in projects.sorted(by: { $0.position < $1.position }) {
            let projectThreads = threads.filter { thread in
                if thread.projectId == project.id { return true }
                guard thread.projectId == nil, let cwd = thread.cwd else { return false }
                return project.contains(cwd: cwd)
            }
            .sorted { $0.sortTimestamp > $1.sortTimestamp }
            projectThreads.forEach { assignedThreads.insert($0.id) }
            groups.append(ThreadGroup(
                id: "project:\(project.id)",
                title: project.name,
                threads: projectThreads,
                projectID: project.id,
                roots: project.roots,
                isProject: true
            ))
        }

        let remaining = threads.filter { !assignedThreads.contains($0.id) }
        let grouped = Dictionary(grouping: remaining, by: \.projectKey)
        let looseGroups = grouped.map { key, value in
            ThreadGroup(
                id: "loose:\(key)",
                title: value.first?.projectLabel ?? "未分组",
                threads: value.sorted { $0.sortTimestamp > $1.sortTimestamp },
                projectID: nil,
                roots: [],
                isProject: false
            )
        }
        .sorted { lhs, rhs in
            let left = lhs.threads.first?.sortTimestamp ?? 0
            let right = rhs.threads.first?.sortTimestamp ?? 0
            if left == right { return lhs.title < rhs.title }
            return left > right
        }
        return groups + looseGroups
    }

    var selectedProject: LocalProject? {
        guard let selectedProjectID else { return nil }
        return projects.first(where: { $0.id == selectedProjectID })
    }

    var previewAllowedRoots: [String] {
        var roots = projects.flatMap(\.roots)
        if let cwd = selectedThread?.cwd, !cwd.isEmpty {
            roots.append(cwd)
        }
        if let projectRoot = selectedProject?.primaryRoot {
            roots.append(projectRoot)
        }
        if !defaultWorkingDirectory.isEmpty {
            roots.append(defaultWorkingDirectory)
        }
        return Array(Set(roots.map(LocalProject.normalize).filter { !$0.isEmpty })).sorted()
    }

    var isActiveThreadReady: Bool {
        selectedThreadID != nil && activeThreadID == selectedThreadID
    }

    var canSend: Bool {
        isActiveThreadReady &&
            !isBusy &&
            !composerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var selectedThreadStateLabel: String {
        guard selectedThread != nil else { return "未选择会话" }
        if isLoadingThread { return "正在加载本地会话..." }
        if isActiveThreadReady { return isBusy ? "本地会话执行中" : "本地会话已就绪" }
        return "会话尚未激活"
    }

    var selectedModelDisplayName: String {
        if let selectedModelSlug,
           let model = models.first(where: { $0.slug == selectedModelSlug }) {
            return model.displayName
        }
        return "未选择模型"
    }

    func connect() {
        guard !didStart else { return }
        didStart = true
        isConnecting = true
        errorMessage = nil

        guard authManager.isSignedIn else {
            didStart = false
            isConnecting = false
            isAuthenticated = false
            statusText = "未登录 ChatGPT"
            authStatusText = "请先使用 ChatGPT 账号登录"
            return
        }

        statusText = "正在刷新 ChatGPT 登录..."
        authManager.refreshIfNeeded(force: false) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                if self.isSessionInvalidated(error) {
                    self.handleSessionInvalidated()
                    return
                }
                self.didStart = false
                self.isConnecting = false
                self.statusText = "登录刷新失败"
                self.authStatusText = "无法刷新 ChatGPT 登录，请检查网络或代理后重试"
                self.errorMessage = "刷新 ChatGPT 登录令牌失败：\(error.localizedDescription)"
            case .success(let optionalConnection):
                guard let connection = optionalConnection else {
                    self.didStart = false
                    self.isConnecting = false
                    self.isAuthenticated = false
                    self.statusText = "未登录 ChatGPT"
                    return
                }
                self.applyConnection(connection)
                guard connection.hasChatGPTPlanUsage else {
                    self.didStart = false
                    self.isConnecting = false
                    self.statusText = "未授权使用 ChatGPT 套餐"
                    self.errorMessage = "ChatGPT 登录成功，但没有获得使用套餐进行 AI 请求的权限。请重新登录并在授权页允许使用 ChatGPT 套餐。"
                    return
                }
                self.refreshModels {
                    self.startAppServer(connection: connection)
                }
            }
        }
    }

    func signIn() {
        guard !isSigningIn else { return }
        isAddingAccount = false
        isSigningIn = true
        errorMessage = nil
        infoMessage = nil
        authStatusText = "正在打开系统浏览器完成 ChatGPT 登录与套餐授权..."
        authManager.signIn(openBrowser: { [weak self] url in
            self?.openAuthorizationURL(url)
        }) { [weak self] result in
            guard let self else { return }
            self.isSigningIn = false
            switch result {
            case .failure(let error):
                self.authStatusText = "ChatGPT 登录未完成"
                self.errorMessage = error.localizedDescription
            case .success(let connection):
                self.applyConnection(connection)
                self.codexHome = self.codexHome(for: connection, migrateLegacyActiveAccount: true)
                self.accounts = self.authManager.accountSummaries()
                guard connection.hasChatGPTPlanUsage else {
                    self.authStatusText = "已登录，但未授权使用 ChatGPT 套餐"
                    self.errorMessage = "登录成功，但未允许当前应用使用 ChatGPT 套餐。请重新登录并在授权页允许“使用 ChatGPT 套餐”。"
                    return
                }
                self.didStart = true
                self.refreshModels {
                    self.startAppServer(connection: connection)
                    self.oauthBridgeManager.refreshRunningSessions()
                }
            }
        }
    }

    func cancelSignIn() {
        authManager.cancelSignIn()
        isSigningIn = false
        isAddingAccount = false
        authStatusText = "已取消 ChatGPT 登录"
    }

    func reauthorizeChatGPTPlan() {
        infoMessage = "正在打开 ChatGPT 套餐重新授权页，授权完成后将自动启用官方额度与实时语音"
        signIn()
    }

    private func openAuthorizationURL(_ url: URL) {
        let chromeURL = URL(fileURLWithPath: "/Applications/Google Chrome.app", isDirectory: true)
        if FileManager.default.fileExists(atPath: chromeURL.path) {
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true
            NSWorkspace.shared.open([url], withApplicationAt: chromeURL, configuration: configuration) { _, _ in }
        } else {
            NSWorkspace.shared.open(url)
        }
    }

    private func applyConnection(_ connection: SIWCConnection) {
        tokenRefreshRetryCount = 0
        isAuthenticated = true
        hasChatGPTPlanUsage = connection.hasChatGPTPlanUsage
        authEmail = connection.email ?? ""
        authName = connection.name ?? ""
        authStatusText = connection.hasChatGPTPlanUsage
            ? "已登录 ChatGPT，套餐授权可用"
            : "已登录 ChatGPT，但套餐使用未授权"
        authPlanType = connection.chatgptPlanType ?? ""
        accounts = authManager.accountSummaries()
        loadUnreadState(for: connection.accountKey)
        loadPinnedProjects()
        seedAccountProfilesFromTokenClaims()
        refreshAccountProfilesIfNeeded()
    }

    private func codexHome(for connection: SIWCConnection, migrateLegacyActiveAccount: Bool) -> String {
        let key = connection.accountKey
        let defaultsKey = "local.chatgpt.plus.account-codex-homes"
        var mapping = UserDefaults.standard.dictionary(forKey: defaultsKey) as? [String: String] ?? [:]
        if let existing = mapping[key], !existing.isEmpty {
            return existing
        }
        let path = migrateLegacyActiveAccount
            ? baseCodexHome
            : (baseCodexHome as NSString).appendingPathComponent("accounts/\(key)")
        mapping[key] = path
        UserDefaults.standard.set(mapping, forKey: defaultsKey)
        return path
    }

    private func currentAccountID() -> String {
        authManager.currentConnection()?.accountKey ?? ""
    }

    var currentAccountAvatarURL: String {
        guard isAuthenticated else { return "" }
        return avatarURL(for: currentAccountID())
    }

    var currentAccountAvatarColorKey: String {
        guard isAuthenticated else { return "" }
        return avatarColorKey(for: currentAccountID())
    }

    func avatarURL(for accountID: String) -> String {
        let raw = (accountProfiles[accountID]?.picture ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return "" }
        let lower = raw.lowercased()
        if lower.hasPrefix("https://") || lower.hasPrefix("http://") || lower.hasPrefix("data:image/") {
            return String(raw.prefix(2048))
        }
        if raw.hasPrefix("/") {
            return String(("https://chatgpt.com" + raw).prefix(2048))
        }
        return ""
    }

    func avatarColorKey(for accountID: String) -> String {
        let profileID = (accountProfiles[accountID]?.id ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !profileID.isEmpty { return String(profileID.prefix(256)) }
        if let identity = authManager.accountIdentity(for: accountID) {
            return identity
        }
        return String(accountID.prefix(256))
    }

    private func loadCachedAccountProfiles() {
        guard let data = UserDefaults.standard.data(forKey: Self.accountProfilesDefaultsKey),
              let decoded = try? JSONDecoder().decode([String: SIWCAccountProfile].self, from: data) else {
            return
        }
        accountProfiles = decoded
    }

    private func saveCachedAccountProfiles() {
        guard let data = try? JSONEncoder().encode(accountProfiles) else { return }
        UserDefaults.standard.set(data, forKey: Self.accountProfilesDefaultsKey)
    }

    private func seedAccountProfilesFromTokenClaims() {
        var changed = false
        for account in accounts {
            let claims = authManager.accountAvatarIdentity(for: account.id)
            var profile = accountProfiles[account.id] ?? SIWCAccountProfile(
                id: "",
                picture: nil,
                updatedAt: Date(timeIntervalSince1970: 0)
            )
            if profile.id.isEmpty, let userID = claims.userId, !userID.isEmpty {
                profile.id = String(userID.prefix(256))
                changed = true
            }
            if profile.picture == nil, let picture = claims.picture, !picture.isEmpty {
                profile.picture = String(picture.prefix(2048))
                changed = true
            }
            accountProfiles[account.id] = profile
        }
        if changed { saveCachedAccountProfiles() }
    }

    private func applyFetchedAccountProfile(_ profile: SIWCAccountProfile, accountID: String) {
        accountProfiles[accountID] = profile
        saveCachedAccountProfiles()
    }

    func refreshAccountProfileAfterBridgeReady() {
        refreshAccountProfilesIfNeeded()
    }

    private func refreshAccountProfilesIfNeeded() {
        for account in accounts {
            refreshAccountProfileIfNeeded(accountID: account.id, force: false)
        }
    }

    private func refreshAccountProfileIfNeeded(accountID: String, force: Bool) {
        let normalized = accountID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty, !profileFetchInFlight.contains(normalized) else { return }
        if !force, let cached = accountProfiles[normalized],
           Date().timeIntervalSince(cached.updatedAt) < 300 {
            return
        }
        profileFetchInFlight.insert(normalized)
        authManager.fetchAccountProfile(accountID: normalized) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let profile):
                self.profileFetchInFlight.remove(normalized)
                self.applyFetchedAccountProfile(profile, accountID: normalized)
            case .failure:
                guard normalized == self.currentAccountID(), let webFetch = self.onFetchWebAccountProfile else {
                    self.profileFetchInFlight.remove(normalized)
                    return
                }
                webFetch(normalized) { [weak self] webResult in
                    guard let self else { return }
                    self.profileFetchInFlight.remove(normalized)
                    if case .success(let profile) = webResult {
                        self.applyFetchedAccountProfile(profile, accountID: normalized)
                    }
                }
            }
        }
    }

    private func pinnedProjectsDefaultsKey(for accountID: String) -> String {
        let safe = accountID
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "/", with: "_")
        return Self.pinnedProjectsDefaultsPrefix + String(safe.prefix(64))
    }

    private func loadPinnedProjects() {
        let accountID = currentAccountID()
        guard !accountID.isEmpty else {
            pinnedProjectIDs = []
            pinnedProjectTimestamps = [:]
            return
        }
        let raw = UserDefaults.standard.dictionary(forKey: pinnedProjectsDefaultsKey(for: accountID)) ?? [:]
        var timestamps: [String: Double] = [:]
        for (projectID, value) in raw {
            if let number = value as? NSNumber {
                timestamps[projectID] = number.doubleValue
            }
        }
        pinnedProjectTimestamps = timestamps
        pinnedProjectIDs = timestamps
            .sorted { lhs, rhs in
                if lhs.value == rhs.value { return lhs.key < rhs.key }
                return lhs.value > rhs.value
            }
            .map { $0.key }
    }

    private func persistPinnedProjects() {
        let accountID = currentAccountID()
        guard !accountID.isEmpty else { return }
        let key = pinnedProjectsDefaultsKey(for: accountID)
        if pinnedProjectIDs.isEmpty {
            pinnedProjectTimestamps = [:]
            UserDefaults.standard.removeObject(forKey: key)
            return
        }
        var persist: [String: Double] = [:]
        for (index, projectID) in pinnedProjectIDs.enumerated() {
            persist[projectID] = pinnedProjectTimestamps[projectID]
                ?? (Date().timeIntervalSince1970 - Double(index) * 0.000_001)
        }
        pinnedProjectTimestamps = persist
        UserDefaults.standard.set(persist, forKey: key)
    }

    func toggleProjectPinned(projectID: String) {
        let normalized = projectID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty,
              projects.contains(where: { $0.id == normalized }) else { return }
        if pinnedProjectIDs.contains(normalized) {
            pinnedProjectIDs.removeAll { $0 == normalized }
            pinnedProjectTimestamps.removeValue(forKey: normalized)
            infoMessage = "已取消置顶项目"
        } else {
            pinnedProjectIDs.removeAll { $0 == normalized }
            pinnedProjectIDs.insert(normalized, at: 0)
            pinnedProjectTimestamps[normalized] = Date().timeIntervalSince1970
            infoMessage = "项目已置顶"
        }
        persistPinnedProjects()
    }

    private func prunePinnedProjects(against loaded: [LocalProject]) {
        let validIDs = Set(loaded.map(\.id))
        let pruned = pinnedProjectIDs.filter { validIDs.contains($0) }
        let prunedTimestamps = pinnedProjectTimestamps.filter { validIDs.contains($0.key) }
        guard pruned != pinnedProjectIDs || prunedTimestamps != pinnedProjectTimestamps else { return }
        pinnedProjectIDs = pruned
        pinnedProjectTimestamps = prunedTimestamps
        persistPinnedProjects()
    }

    func addAccount() {
        guard !isSigningIn else { return }
        isAddingAccount = true
        isSigningIn = true
        errorMessage = nil
        infoMessage = nil
        authStatusText = "正在打开系统浏览器添加 ChatGPT 账号..."
        authManager.signIn(activateOnSuccess: false, openBrowser: { [weak self] url in
            self?.openAuthorizationURL(url)
        }) { [weak self] result in
            guard let self else { return }
            self.isSigningIn = false
            self.isAddingAccount = false
            switch result {
            case .failure(let error):
                self.authStatusText = "添加账号未完成"
                self.errorMessage = error.localizedDescription
            case .success(let connection):
                self.accounts = self.authManager.accountSummaries()
                self.refreshAccountProfileIfNeeded(accountID: connection.accountKey, force: true)
                self.authStatusText = "已添加账号，当前账号保持不变"
                let label = connection.email ?? connection.name ?? "ChatGPT 账号"
                self.infoMessage = "已添加 \(label)，未切换当前账号"
            }
        }
    }

    func refreshAccountList() {
        authManager.refreshAccountSummaries()
        accounts = authManager.accountSummaries()
        refreshAccountProfilesIfNeeded()
    }

    func switchAccount(id: String) {
        let targetID = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetID.isEmpty, targetID != currentAccountID() else { return }
        guard !isSwitchingAccount, !isSigningIn else { return }
        guard runningThreadIDs.isEmpty && !isBusy else {
            errorMessage = "当前账号仍有任务运行。请先停止或等待任务完成，再切换账号。"
            return
        }
        isSwitchingAccount = true
        errorMessage = nil
        infoMessage = nil
        statusText = "正在切换 ChatGPT 账号..."
        resetVoiceSession()
        closeDot()
        tokenRefreshTimer?.invalidate()
        tokenRefreshTimer = nil
        authManager.activateAccount(id: targetID) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                self.isSwitchingAccount = false
                self.statusText = "账号切换失败"
                self.errorMessage = error.localizedDescription
            case .success(let connection):
                self.transitionToAccount(connection, message: "已切换到 \(connection.email ?? connection.name ?? "ChatGPT 账号")")
            }
        }
    }

    private func transitionToAccount(_ connection: SIWCConnection, message: String) {
        resetVoiceSession()
        closeDot()
        tokenRefreshTimer?.invalidate()
        tokenRefreshTimer = nil
        stopClientSilently()
        activeAccessToken = nil
        activeChatGPTAccountID = nil
        activeUsesNativeChatGPTAuth = false
        resetAccountScopedState()
        applyConnection(connection)
        codexHome = codexHome(for: connection, migrateLegacyActiveAccount: false)
        accounts = authManager.accountSummaries()
        didStart = true
        isSwitchingAccount = false
        isAddingAccount = false
        infoMessage = message
        startAppServer(connection: connection)
        oauthBridgeManager.refreshRunningSessions()
    }

    private func resetAccountScopedState() {
        threadLoadGeneration &+= 1
        loadedThreadIDs.removeAll()
        runningThreadIDs.removeAll()
        runningTurnByThread.removeAll()
        autoCompactAttempts.removeAll()
        unreadTracker.clear()
        unreadThreadIDs = []
        activeUnreadAccountKey = ""
        updateDockBadge()
        activeThreadID = nil
        activeTurnID = nil
        projects = []
        pinnedProjectIDs = []
        pinnedProjectTimestamps = [:]
        selectedProjectID = nil
        threads = []
        threadSearchResults = []
        isSearchingThreads = false
        threadSearchError = nil
        archivedThreads = []
        isRefreshingArchivedThreads = false
        selectedThreadID = nil
        selectedThread = nil
        conversationSummary = [:]
        messages = []
        transcriptItems = []
        transcriptCache.removeAll()
        transcriptCacheOrder.removeAll()
        messageCache.removeAll()
        mentionFiles = []
        isSearchingMentionFiles = false
        threadRuntimes.removeAll()
        developerInstructions = ""
        modelProviderID = "openai"
        modelProviders = []
        canChangeDefaultModelProvider = false
        isRefreshingConfig = false
        models = []
        selectedModelSlug = nil
        selectedReasoningEffort = nil
        selectedServiceTier = nil
        usesDefaultModel = true
        configuredModelSlug = nil
        configuredReasoningEffort = nil
        configuredServiceTier = nil
        permissionProfiles = []
        clearRateLimitRecoveryTimer()
        rateLimitInfo = .unknown
        skills = []
        plugins = []
        mcpServers = []
        apps = []
        hooks = []
        capabilitiesError = nil
        isCapabilitiesPresented = false
        externalAgentConfigItems = []
        externalAgentConnectors = []
        externalAgentImportMessage = ""
        dotProfileName = ""
        dotMessages = []
        dotError = nil
        isLoadingDot = false
        isSendingDot = false
        isDotLoaded = false
        dotNeedsSetup = false
        composerText = ""
        isConnecting = true
        isRefreshing = false
        isLoadingThread = false
        isBusy = false
        approvalPrompt = nil
        errorMessage = nil
        infoMessage = nil
        voiceOptions = []
        voiceSelected = ""
        voiceUserTranscript = ""
        voiceAssistantTranscript = ""
    }

    private func isSessionInvalidated(_ error: Error) -> Bool {
        (error as? SIWCError)?.isSessionInvalidated == true
    }

    private func handleSessionInvalidated() {
        tokenRefreshTimer?.invalidate()
        tokenRefreshTimer = nil
        tokenRefreshRetryCount = 0
        authManager.refreshAccountSummaries()
        if let fallback = authManager.currentConnection() {
            transitionToAccount(
                fallback,
                message: "当前账号登录已失效，已切换到 \(fallback.email ?? fallback.name ?? "其他已保存账号")"
            )
            return
        }
        stopClientSilently()

        didStart = false
        isConnecting = false
        activeAccessToken = nil
        activeChatGPTAccountID = nil
        activeUsesNativeChatGPTAuth = false
        loadedThreadIDs.removeAll()
        runningThreadIDs.removeAll()
        runningTurnByThread.removeAll()
        autoCompactAttempts.removeAll()
        ownsActiveThread = false
        isBusy = false
        isRefreshingModels = false
        isRefreshingRateLimit = false
        isRefreshingVoiceSettings = false
        isRefreshingCapabilities = false
        approvalPrompt = nil

        isAuthenticated = false
        hasChatGPTPlanUsage = false
        authEmail = ""
        authName = ""
        authStatusText = "ChatGPT 登录已失效，请重新使用 ChatGPT 账号登录。"
        authPlanType = ""
        nativeAuthStatusText = "登录会话已失效，需要重新授权 ChatGPT 套餐"
        clearRateLimitRecoveryTimer()
        rateLimitInfo = .unknown
        voiceOptions = []
        voiceSelected = ""
        models = []
        selectedModelSlug = nil
        selectedReasoningEffort = nil
        selectedServiceTier = nil
        usesDefaultModel = true
        projects = []
        pinnedProjectIDs = []
        pinnedProjectTimestamps = [:]
        selectedProjectID = nil
        threads = []
        archivedThreads = []
        threadSearchResults = []
        selectedThreadID = nil
        selectedThread = nil
        activeThreadID = nil
        messages = []
        transcriptItems = []
        threadRuntimes.removeAll()
        skills = []
        plugins = []
        mcpServers = []
        apps = []
        hooks = []
        dotProfileName = ""
        dotMessages = []
        dotError = nil
        isDotLoaded = false
        dotNeedsSetup = false
        infoMessage = nil
        closeDot()
        resetVoiceSession()
        statusText = "ChatGPT 登录已失效"
        errorMessage = "ChatGPT 登录会话已失效，请点击“使用 ChatGPT 登录”重新授权。"
    }

    private func startAppServer(
        connection: SIWCConnection,
        forceCompatibilityMode: Bool = false,
        completion: (() -> Void)? = nil
    ) {
        isConnecting = true
        statusText = "正在连接 ChatGPT Plus 模型与本地运行时..."
        errorMessage = nil
        loadedThreadIDs.removeAll()
        runningThreadIDs.removeAll()
        runningTurnByThread.removeAll()
        autoCompactAttempts.removeAll()
        threadRuntimes.removeAll()
        activeThreadID = nil
        if client.isRunning {
            stopClientSilently()
        }
        let accountID = connection.chatgptAccountId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let canUseNativeAuth = !forceCompatibilityMode && !accountID.isEmpty
        if forceCompatibilityMode {
            nativeAuthStatusText = "当前使用兼容模式"
        } else if accountID.isEmpty {
            if let detail = connection.accountLookupStatus, !detail.isEmpty {
                nativeAuthStatusText = "尚未解析到 ChatGPT 账号标识（\(detail)）"
            } else {
                nativeAuthStatusText = "当前登录令牌缺少 chatgpt_account_id，请重新授权 ChatGPT 套餐一次"
            }
        } else {
            nativeAuthStatusText = "正在启用官方 ChatGPT 套餐认证"
        }
        do {
            try client.start(
                codexHome: codexHome,
                codexBinary: codexBinary,
                accessToken: canUseNativeAuth ? nil : connection.accessToken
            )
        } catch {
            isConnecting = false
            statusText = "本地运行时启动失败"
            errorMessage = error.localizedDescription
            return
        }

        client.initialize { [weak self] result in
            guard let self else { return }
            self.isConnecting = false
            switch result {
            case .failure(let error):
                self.didStart = false
                self.statusText = "连接失败"
                self.errorMessage = error.localizedDescription
            case .success:
                let finishStartup: () -> Void = {
                    self.activeAccessToken = connection.accessToken
                    self.activeChatGPTAccountID = canUseNativeAuth ? accountID : nil
                    self.activeUsesNativeChatGPTAuth = canUseNativeAuth
                    self.statusText = canUseNativeAuth ? "已连接 ChatGPT Plus" : "已连接 ChatGPT Plus（兼容模式）"
                    self.scheduleTokenRefresh()
                    self.refreshPermissionProfiles()
                    self.refreshModels()
                    self.refreshProjects {
                        self.refreshThreads(completion: completion)
                        self.refreshCapabilities()
                        self.refreshHooks()
                        self.refreshRateLimits()
                        self.refreshVoiceSettings()
                        self.refreshConfig()
                        self.refreshModelProviders()
                    }
                }
                guard canUseNativeAuth else {
                    finishStartup()
                    return
                }
                self.client.loginChatGPTAuthTokens(
                    accessToken: connection.accessToken,
                    accountID: accountID,
                    planType: connection.chatgptPlanType
                ) { result in
                    switch result {
                    case .success:
                        self.nativeAuthStatusText = "官方 ChatGPT 套餐认证已启用"
                        finishStartup()
                    case .failure(let error):
                        self.nativeAuthStatusText = "官方套餐认证失败：\(error.localizedDescription)"
                        self.infoMessage = "官方 ChatGPT 套餐认证不可用，正在切换兼容模式：\(error.localizedDescription)"
                        self.stopClientSilently()
                        self.startAppServer(
                            connection: connection,
                            forceCompatibilityMode: true,
                            completion: completion
                        )
                    }
                }
            }
        }
    }

    func refreshModels(completion: @escaping () -> Void = {}) {
        guard !isRefreshingModels else {
            completion()
            return
        }
        isRefreshingModels = true
        let applyResult: (Result<[SIWCModel], Error>) -> Void = { [weak self] result in
            guard let self else { return }
            self.isRefreshingModels = false
            switch result {
            case .failure(let error):
                if self.isSessionInvalidated(error) {
                    self.handleSessionInvalidated()
                    return
                }
                self.errorMessage = error.localizedDescription
            case .success(let loadedModels):
                self.models = loadedModels
                let configured = (self.usesDefaultModel ? nil : self.configuredModelSlug).flatMap { slug in
                    loadedModels.first(where: { $0.slug == slug })
                }
                let current = self.selectedModelSlug.flatMap { slug in
                    loadedModels.first(where: { $0.slug == slug })
                }
                let fallback = loadedModels.first(where: { $0.isDefault }) ?? loadedModels.first
                let selectedModel = configured ?? current ?? fallback
                self.selectedModelSlug = selectedModel?.slug
                if let model = selectedModel {
                    let options = model.supportedReasoningEfforts
                    let configuredEffort = self.configuredReasoningEffort.flatMap { options.contains($0) ? $0 : nil }
                    let currentEffort = self.selectedReasoningEffort.flatMap { options.contains($0) ? $0 : nil }
                    self.selectedReasoningEffort = configuredEffort ?? currentEffort ?? model.defaultReasoningEffort ?? options.first
                    let tiers = model.serviceTiers.map(\.id)
                    let configuredTier = self.configuredServiceTier.flatMap { tiers.contains($0) ? $0 : nil }
                    let currentTier = self.selectedServiceTier.flatMap { tiers.contains($0) ? $0 : nil }
                    self.selectedServiceTier = configuredTier ?? currentTier ?? model.defaultServiceTier
                }
            }
            completion()
        }
        if client.isRunning {
            client.listModels(completion: applyResult)
        } else {
            authManager.listModels(completion: applyResult)
        }
    }

    func selectModel(_ slug: String) {
        guard let model = models.first(where: { $0.slug == slug }) else { return }
        usesDefaultModel = false
        selectedModelSlug = slug
        let options = model.supportedReasoningEfforts
        if let current = selectedReasoningEffort, options.contains(current) {
            selectedReasoningEffort = current
        } else {
            selectedReasoningEffort = model.defaultReasoningEffort ?? options.first
        }
        if let currentTier = selectedServiceTier,
           model.serviceTiers.contains(where: { $0.id == currentTier }) {
            selectedServiceTier = currentTier
        } else {
            selectedServiceTier = model.defaultServiceTier
        }
        persistModelSettings()
    }

    func selectReasoningEffort(_ effort: String) {
        guard let model = models.first(where: { $0.slug == selectedModelSlug }),
              model.supportedReasoningEfforts.contains(effort) else { return }
        selectedReasoningEffort = effort
        persistModelSettings()
    }

    func selectDefaultModel() {
        guard let model = models.first(where: { $0.isDefault }) ?? models.first else { return }
        usesDefaultModel = true
        selectedModelSlug = model.slug
        selectedReasoningEffort = model.defaultReasoningEffort ?? model.supportedReasoningEfforts.first
        selectedServiceTier = model.defaultServiceTier
        persistModelSettings()
    }

    func selectServiceTier(_ tier: String) {
        guard let model = models.first(where: { $0.slug == selectedModelSlug }),
              (tier.isEmpty || model.serviceTiers.contains(where: { $0.id == tier })) else { return }
        selectedServiceTier = tier.isEmpty ? nil : tier
        persistModelSettings()
    }

    private func persistModelSettings() {
        guard client.isRunning else { return }
        var edits: [[String: Any]] = []
        if usesDefaultModel {
            edits.append(["keyPath": "model", "mergeStrategy": "replace", "value": NSNull()])
        } else if let selectedModelSlug, !selectedModelSlug.isEmpty {
            edits.append(["keyPath": "model", "mergeStrategy": "replace", "value": selectedModelSlug])
        }
        if let selectedReasoningEffort, !selectedReasoningEffort.isEmpty {
            edits.append(["keyPath": "model_reasoning_effort", "mergeStrategy": "replace", "value": selectedReasoningEffort])
        }
        if let selectedServiceTier, !selectedServiceTier.isEmpty {
            edits.append(["keyPath": "service_tier", "mergeStrategy": "replace", "value": selectedServiceTier])
        } else {
            edits.append(["keyPath": "service_tier", "mergeStrategy": "replace", "value": NSNull()])
        }
        guard !edits.isEmpty else { return }
        client.writeConfigValues(edits: edits, reloadUserConfig: true) { _ in }
    }

    var activePermissionProfileID: String {
        if let profile = permissionProfiles.first(where: { $0.id == permissionMode.permissionProfileID && $0.allowed }) {
            return profile.id
        }
        return permissionMode.permissionProfileID
    }

    var activeApprovalPolicy: String {
        permissionMode.approvalPolicy
    }

    func refreshPermissionProfiles() {
        guard client.isRunning else { return }
        client.listPermissionProfiles(cwd: selectedThread?.cwd) { [weak self] result in
            guard let self else { return }
            if case .success(let profiles) = result {
                self.permissionProfiles = profiles
            }
        }
    }

    func selectPermissionMode(_ mode: CodexPermissionMode) {
        permissionMode = mode
        UserDefaults.standard.set(mode.rawValue, forKey: "local.chatgpt.plus.permission-mode")
        infoMessage = "权限模式已切换为：\(mode.displayName)"
    }

    func refreshRateLimits() {
        guard !isRefreshingRateLimit else { return }
        guard let connection = authManager.currentConnection() else {
            clearRateLimitRecoveryTimer()
            rateLimitInfo = WeeklyRateLimitInfo.unknown
            rateLimitInfo.error = "请先登录 ChatGPT Plus 账号"
            return
        }
        isRefreshingRateLimit = true
        if client.isRunning, activeUsesNativeChatGPTAuth {
            client.readRateLimits { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let snapshot):
                    self.applyRateLimitSnapshot(snapshot)
                case .failure:
                    self.refreshWebRateLimits(for: connection)
                }
            }
        } else {
            refreshWebRateLimits(for: connection)
        }
    }

    func currentWebAuthorization() -> ChatGPTWebAuth? {
        guard let connection = authManager.currentConnection(), !connection.accessToken.isEmpty else {
            return nil
        }
        return ChatGPTWebAuth(
            accessToken: connection.accessToken,
            expiresAt: connection.expiresAt,
            accountID: connection.chatgptAccountId
        )
    }

    private func refreshWebRateLimits(for connection: SIWCConnection) {
        let auth = ChatGPTWebAuth(
            accessToken: connection.accessToken,
            expiresAt: connection.expiresAt,
            accountID: connection.chatgptAccountId
        )
        webQuotaClient.fetchUsage(auth: auth) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let usage):
                let snapshot = CodexRateLimitParser.parseWeekly(usage)
                if snapshot.available {
                    self.applyRateLimitSnapshot(snapshot)
                } else {
                    self.isRefreshingRateLimit = false
                    self.rateLimitInfo = snapshot
                }
            case .failure(let error):
                self.isRefreshingRateLimit = false
                self.rateLimitInfo = WeeklyRateLimitInfo.unknown
                self.rateLimitInfo.error = error.localizedDescription
            }
        }
    }

    private func applyRateLimitSnapshot(_ snapshot: WeeklyRateLimitInfo) {
        isRefreshingRateLimit = false
        rateLimitInfo = snapshot
        if !snapshot.planType.isEmpty {
            authPlanType = snapshot.planType
        }
        scheduleRateLimitRecoveryRefresh(for: snapshot)
    }

    private func clearRateLimitRecoveryTimer() {
        rateLimitRecoveryTimer?.invalidate()
        rateLimitRecoveryTimer = nil
    }

    private func scheduleRateLimitRecoveryRefresh(for snapshot: WeeklyRateLimitInfo) {
        clearRateLimitRecoveryTimer()
        guard let delay = snapshot.nextRecoveryRefreshDelay() else { return }
        let interval = min(max(1, delay), 24 * 60 * 60)
        rateLimitRecoveryTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self else { return }
                self.rateLimitRecoveryTimer = nil
                self.refreshRateLimits()
                // Bridge services cache their own OAuth session. Refresh them at
                // the same reset boundary so consumers see recovered quota
                // without requiring logout and reauthorization.
                self.oauthBridgeManager.refreshRunningSessions()
            }
        }
    }

    func refreshVoiceSettings() {
        guard client.isRunning, !isRefreshingVoiceSettings else { return }
        guard activeUsesNativeChatGPTAuth else { return }
        isRefreshingVoiceSettings = true
        client.readVoiceSettings { [weak self] result in
            guard let self else { return }
            self.isRefreshingVoiceSettings = false
            switch result {
            case .success(let settings):
                self.voiceOptions = settings.voices
                self.voiceSelected = settings.selected ?? settings.voices.first?.voice ?? ""
            case .failure:
                if self.voiceOptions.isEmpty {
                    self.voiceSelected = ""
                }
            }
        }
    }

    func selectVoice(_ voice: String) {
        let trimmed = voice.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        client.writeVoiceSetting(voice: trimmed) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                self.voiceSelected = trimmed
                self.infoMessage = "语音已切换为：\(self.voiceOptions.first(where: { $0.voice == trimmed })?.name ?? trimmed)"
            case .failure(let error):
                self.voiceError = error.localizedDescription
            }
        }
    }

    func startVoiceSession() {
        guard isAuthenticated, hasChatGPTPlanUsage else {
            voicePhase = "error"
            voiceError = "请先使用已购买 ChatGPT 套餐的账号登录。"
            voiceStatusText = "语音不可用"
            return
        }
        guard client.isRunning else {
            voicePhase = "error"
            voiceError = "本地 app-server 尚未连接。"
            return
        }
        guard activeUsesNativeChatGPTAuth else {
            voicePhase = "error"
            voiceError = "当前运行时处于兼容模式，无法接入官方 ChatGPT Realtime 语音。"
            return
        }
        if voicePhase == "starting" || voicePhase == "listening" || voicePhase == "speaking" || voicePhase == "thinking" {
            return
        }

        voiceError = nil
        voiceUserTranscript = ""
        voiceAssistantTranscript = ""
        if let activeThreadID, activeThreadID == selectedThreadID {
            beginVoiceSession(threadID: activeThreadID)
            return
        }
        if let project = selectedProject, let root = project.primaryRoot {
            startNewThread(cwd: root, preferredProjectID: project.id) { [weak self] thread in
                self?.beginVoiceSession(threadID: thread.id)
            }
            return
        }
        if let defaultPath = ensureDefaultWorkingDirectory() {
            startNewThread(
                cwd: defaultPath,
                preferredProjectID: projectMatching(cwd: defaultPath)?.id
            ) { [weak self] thread in
                self?.beginVoiceSession(threadID: thread.id)
            }
        }
    }

    private func beginVoiceSession(threadID: String) {
        voiceStopFallback?.cancel()
        voiceStopFallback = nil
        voiceThreadID = threadID
        voicePhase = "starting"
        voiceStatusText = "正在连接实时语音..."
        voiceError = nil
        voiceUserTranscript = ""
        voiceAssistantTranscript = ""

        client.startRealtime(threadID: threadID, voiceSessionID: UUID().uuidString.lowercased()) { [weak self] result in
            guard let self else { return }
            guard case .failure(let error) = result else { return }
            if self.voiceThreadID == threadID {
                self.voicePhase = "error"
                self.voiceStatusText = "无法启动语音"
                self.voiceError = error.localizedDescription
            }
        }
    }

    func stopVoiceSession() {
        guard let threadID = voiceThreadID else {
            resetVoiceSession()
            return
        }
        voicePhase = "stopping"
        voiceStatusText = "正在结束语音对话..."
        voiceStopFallback?.cancel()
        let fallback = DispatchWorkItem { [weak self] in
            guard let self, self.voicePhase == "stopping" else { return }
            self.resetVoiceSession()
        }
        voiceStopFallback = fallback
        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: fallback)
        client.stopRealtime(threadID: threadID) { [weak self] result in
            guard let self else { return }
            if case .failure(let error) = result, self.voicePhase == "stopping" {
                self.voicePhase = "error"
                self.voiceStatusText = "结束语音失败"
                self.voiceError = error.localizedDescription
                self.voiceStopFallback?.cancel()
                self.voiceStopFallback = nil
            }
        }
    }

    func appendRealtimeAudio(
        data: String,
        sampleRate: Int,
        numChannels: Int,
        samplesPerChannel: Int?
    ) {
        guard let threadID = voiceThreadID,
              voicePhase == "listening" || voicePhase == "speaking" || voicePhase == "thinking",
              !data.isEmpty,
              data.count <= 96_000,
              sampleRate >= 8_000,
              sampleRate <= 96_000,
              numChannels > 0,
              numChannels <= 2 else {
            return
        }
        client.appendRealtimeAudio(
            threadID: threadID,
            data: data,
            sampleRate: sampleRate,
            numChannels: numChannels,
            samplesPerChannel: samplesPerChannel
        )
    }

    private func resetVoiceSession() {
        voiceStopFallback?.cancel()
        voiceStopFallback = nil
        voicePhase = "idle"
        voiceStatusText = "轻点麦克风开始语音对话"
        voiceThreadID = nil
        voiceUserTranscript = ""
        voiceAssistantTranscript = ""
        voiceError = nil
    }

    private func scheduleTokenRefresh() {
        tokenRefreshTimer?.invalidate()
        guard let connection = authManager.currentConnection() else { return }
        let interval = max(30, connection.expiresAt.timeIntervalSinceNow - 300)
        tokenRefreshTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                self?.refreshTokenAndRestartIfNeeded()
            }
        }
    }

    private func refreshTokenAndRestartIfNeeded() {
        guard !isShuttingDown else { return }
        authManager.refreshIfNeeded(force: true) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                if self.isSessionInvalidated(error) {
                    self.handleSessionInvalidated()
                    return
                }
                self.tokenRefreshRetryCount += 1
                if self.tokenRefreshRetryCount <= 3 {
                    self.errorMessage = "刷新 ChatGPT 登录令牌失败（第 \(self.tokenRefreshRetryCount)/3 次），稍后自动重试：\(error.localizedDescription)"
                    self.tokenRefreshTimer?.invalidate()
                    self.tokenRefreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: false) { [weak self] _ in
                        DispatchQueue.main.async {
                            self?.refreshTokenAndRestartIfNeeded()
                        }
                    }
                } else {
                    self.errorMessage = "刷新 ChatGPT 登录令牌已连续失败，请检查网络或代理后重新打开应用。"
                }
            case .success(let optionalConnection):
                guard let connection = optionalConnection, connection.hasChatGPTPlanUsage else { return }
                self.tokenRefreshRetryCount = 0
                self.applyConnection(connection)
                self.scheduleTokenRefresh()
                if connection.accessToken != self.activeAccessToken {
                    self.restartAppServerKeepingSelection(connection: connection)
                }
            }
        }
    }

    private func restartAppServerKeepingSelection(connection: SIWCConnection) {
        let previousThread = selectedThread
        loadedThreadIDs.removeAll()
        runningThreadIDs.removeAll()
        runningTurnByThread.removeAll()
        ownsActiveThread = false
        stopClientSilently()
        selectedThreadID = nil
        selectedThread = nil
        activeThreadID = nil
        messages = []
        transcriptItems = []
        startAppServer(connection: connection) { [weak self] in
            guard let self, let previousThread else { return }
            self.selectThread(previousThread)
        }
    }

    private var ownsActiveThread: Bool {
        get { activeThreadID != nil && activeThreadID == selectedThreadID }
        set {
            if !newValue && activeThreadID == selectedThreadID {
                activeThreadID = nil
            }
        }
    }

    func refreshProjects(completion: (() -> Void)? = nil) {
        guard client.isRunning else {
            completion?()
            return
        }
        client.listProjects { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            case .success(let loaded):
                self.projects = loaded
                self.prunePinnedProjects(against: loaded)
                if let selectedProjectID, !loaded.contains(where: { $0.id == selectedProjectID }) {
                    self.selectedProjectID = nil
                }
            }
            completion?()
        }
    }

    func chooseProjectFolders(completion: @escaping ([String]) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true
        panel.canCreateDirectories = true
        panel.prompt = "添加"
        panel.message = "选择一个或多个源文件夹"
        guard panel.runModal() == .OK, !panel.urls.isEmpty else {
            completion([])
            return
        }
        completion(panel.urls.map { LocalProject.normalize($0.path) })
    }

    func chooseAttachments(completion: @escaping ([CodexAttachmentInfo]) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.canCreateDirectories = false
        panel.prompt = "添加"
        panel.message = "选择要附加的文件"
        guard panel.runModal() == .OK, !panel.urls.isEmpty else {
            completion([])
            return
        }
        let imageExtensions: Set<String> = ["png", "jpg", "jpeg", "gif", "webp", "heic", "tif", "tiff", "bmp"]
        let audioExtensions: Set<String> = ["wav", "mp3", "m4a", "aac", "flac", "ogg", "opus"]
        let items = panel.urls.map { url -> CodexAttachmentInfo in
            let ext = url.pathExtension.lowercased()
            let kind = imageExtensions.contains(ext) ? "image" : (audioExtensions.contains(ext) ? "audio" : "file")
            return CodexAttachmentInfo(
                path: LocalProject.normalize(url.path),
                name: url.lastPathComponent,
                kind: kind
            )
        }
        completion(items)
    }

    func createProject(
        name: String,
        roots: [String],
        completion: @escaping (Error?) -> Void
    ) {
        guard client.isRunning else {
            completion(SIWCError("本地 app-server 尚未连接，请先完成登录。"))
            return
        }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedRoots = Array(Set(roots.map(LocalProject.normalize))).filter { !$0.isEmpty }
        guard !trimmedName.isEmpty else {
            completion(SIWCError("请输入项目名称"))
            return
        }
        guard !normalizedRoots.isEmpty else {
            completion(SIWCError("请至少添加一个源文件夹"))
            return
        }
        client.createProject(name: trimmedName, roots: normalizedRoots) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                completion(error)
            case .success(let project):
                self.projects.append(project)
                self.projects.sort { $0.position < $1.position }
                self.selectedProjectID = project.id
                self.refreshThreads()
                self.infoMessage = "已创建本地项目：\(project.name)"
                completion(nil)
            }
        }
    }

    func updateProject(
        projectID: String,
        name: String,
        roots: [String],
        completion: @escaping (Error?) -> Void
    ) {
        guard client.isRunning else {
            completion(SIWCError("本地 app-server 尚未连接，请先完成登录。"))
            return
        }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedRoots = Array(Set(roots.map(LocalProject.normalize))).filter { !$0.isEmpty }
        guard !trimmedName.isEmpty else {
            completion(SIWCError("请输入项目名称"))
            return
        }
        guard !normalizedRoots.isEmpty else {
            completion(SIWCError("请至少保留一个源文件夹"))
            return
        }
        client.updateProject(projectID: projectID, name: trimmedName, roots: normalizedRoots) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                completion(error)
            case .success:
                self.refreshProjects()
                self.refreshThreads()
                self.infoMessage = "项目已更新：\(trimmedName)"
                completion(nil)
            }
        }
    }

    func selectProject(_ project: LocalProject) {
        selectedProjectID = project.id
        infoMessage = "当前项目：\(project.name)（主目录：\(project.primaryRoot ?? "未设置")）"
    }

    func clearSelectedProject() {
        selectedProjectID = nil
        infoMessage = "不在项目中工作"
    }

    func startNewChat() {
        if voicePhase != "idle" {
            stopVoiceSession()
        }
        selectedThread = nil
        selectedThreadID = nil
        activeThreadID = nil
        messages = []
        transcriptItems = []
        composerText = ""
        errorMessage = nil
        infoMessage = nil
        isBusy = false
    }

    func setPrimaryRoot(project: LocalProject, path: String) {
        let normalized = LocalProject.normalize(path)
        let roots = [normalized] + project.roots.filter { LocalProject.normalize($0) != normalized }
        client.updateProject(projectID: project.id, name: nil, roots: roots) { [weak self] result in
            switch result {
            case .failure(let error): self?.errorMessage = error.localizedDescription
            case .success:
                self?.refreshProjects()
                self?.infoMessage = "已将 \(path) 设为项目主目录"
            }
        }
    }

    func deleteProjectConfirmed(projectID: String, completion: @escaping (Error?) -> Void) {
        guard let project = projects.first(where: { $0.id == projectID }) else {
            completion(SIWCError("项目不存在或已删除"))
            return
        }
        client.deleteProject(projectID: project.id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                completion(error)
            case .success:
                if self.selectedProjectID == project.id { self.selectedProjectID = nil }
                self.pinnedProjectIDs.removeAll { $0 == project.id }
                self.pinnedProjectTimestamps.removeValue(forKey: project.id)
                self.persistPinnedProjects()
                self.refreshProjects()
                self.refreshThreads()
                self.infoMessage = "已删除项目：\(project.name)"
                completion(nil)
            }
        }
    }

    func refreshThreads(completion: (() -> Void)? = nil) {
        guard client.isRunning, !isRefreshing else {
            completion?()
            return
        }
        isRefreshing = true
        client.listThreads(limit: 100) { [weak self] result in
            guard let self else { return }
            self.isRefreshing = false
            switch result {
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            case .success(let loadedThreads):
                self.threads = loadedThreads
                if let selectedID = self.selectedThreadID,
                   let updated = self.threads.first(where: { $0.id == selectedID }) {
                    self.selectedThread = updated
                }
            }
            completion?()
        }
    }

    func searchThreads(_ rawTerm: String) {
        let term = rawTerm.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else {
            threadSearchResults = []
            threadSearchError = nil
            isSearchingThreads = false
            return
        }
        guard client.isRunning else {
            threadSearchError = "本地 app-server 尚未连接"
            return
        }
        isSearchingThreads = true
        threadSearchError = nil
        client.searchThreads(term: term) { [weak self] result in
            guard let self else { return }
            self.isSearchingThreads = false
            switch result {
            case .failure(let error):
                self.threadSearchError = error.localizedDescription
                self.threadSearchResults = []
            case .success(let rows):
                self.threadSearchResults = rows
            }
        }
    }

    func refreshArchivedThreads() {
        guard client.isRunning, !isRefreshingArchivedThreads else { return }
        isRefreshingArchivedThreads = true
        client.listThreads(limit: 100, archived: true) { [weak self] result in
            guard let self else { return }
            self.isRefreshingArchivedThreads = false
            switch result {
            case .failure(let error):
                self.threadSearchError = error.localizedDescription
            case .success(let loaded):
                self.archivedThreads = loaded
            }
        }
    }

    func setThreadArchived(_ thread: CodexThreadSummary, archived: Bool) {
        client.setThreadArchived(threadID: thread.id, archived: archived) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                if archived {
                    self.markThreadRead(thread.id)
                }
                if archived && self.selectedThreadID == thread.id {
                    self.startNewChat()
                }
                self.refreshArchivedThreads()
                self.refreshThreads()
                self.infoMessage = archived ? "会话已归档" : "会话已恢复到最近列表"
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func renameThread(_ thread: CodexThreadSummary, name: String, completion: @escaping (Error?) -> Void) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            completion(SIWCError("会话名称不能为空"))
            return
        }
        let normalized = SessionArchiveSupport.normalizedSessionName(trimmed, createdAt: thread.createdAt)
        let targetName = SessionArchiveSupport.availableSessionName(
            baseName: normalized,
            cwd: thread.cwd,
            threadID: thread.id
        )
        client.renameThread(threadID: thread.id, name: targetName) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                completion(error)
            case .success:
                SessionArchiveSupport.moveOwnedArchive(
                    cwd: thread.cwd,
                    from: thread.name,
                    to: targetName,
                    threadID: thread.id
                )
                let updated = CodexThreadSummary(
                    id: thread.id,
                    name: targetName,
                    preview: thread.preview,
                    cwd: thread.cwd,
                    projectId: thread.projectId,
                    createdAt: thread.createdAt,
                    updatedAt: thread.updatedAt,
                    recencyAt: thread.recencyAt,
                    modelProvider: thread.modelProvider,
                    model: thread.model
                )
                self.replaceThreadInList(updated)
                if self.selectedThreadID == updated.id { self.selectedThread = updated }
                do {
                    try SessionArchiveSupport.prepareArchive(
                        cwd: updated.cwd,
                        sessionName: targetName,
                        threadID: updated.id,
                        createdAt: updated.createdAt
                    )
                } catch {
                    self.errorMessage = "会话已重命名，但归档目录创建失败：\(error.localizedDescription)"
                }
                self.infoMessage = "会话已重命名为：\(targetName)"
                completion(nil)
            }
        }
    }

    private func ensureSessionIdentity(
        threadID: String,
        prompt: String? = nil,
        recordPrompt: Bool = false
    ) {
        guard client.isRunning, !sessionIdentityInFlight.contains(threadID) else { return }
        guard let thread = threads.first(where: { $0.id == threadID })
            ?? (selectedThread?.id == threadID ? selectedThread : nil) else { return }

        let desiredBaseName = SessionArchiveSupport.sessionName(
            existingTitle: thread.name,
            prompt: prompt,
            fallback: thread.displayTitle,
            createdAt: thread.createdAt
        )
        let targetName = SessionArchiveSupport.availableSessionName(
            baseName: desiredBaseName,
            cwd: thread.cwd,
            threadID: thread.id
        )

        let prepareArchive: () -> Void = { [weak self] in
            guard let self else { return }
            do {
                try SessionArchiveSupport.prepareArchive(
                    cwd: thread.cwd,
                    sessionName: targetName,
                    threadID: thread.id,
                    createdAt: thread.createdAt,
                    prompt: recordPrompt ? prompt : nil
                )
            } catch {
                self.errorMessage = "会话归档目录创建失败：\(error.localizedDescription)"
            }
        }

        if thread.name == targetName {
            prepareArchive()
            return
        }

        sessionIdentityInFlight.insert(threadID)
        client.renameThread(threadID: threadID, name: targetName) { [weak self] result in
            guard let self else { return }
            self.sessionIdentityInFlight.remove(threadID)
            switch result {
            case .failure(let error):
                self.errorMessage = "会话标题自动规范化失败：\(error.localizedDescription)"
            case .success:
                SessionArchiveSupport.moveOwnedArchive(
                    cwd: thread.cwd,
                    from: thread.name,
                    to: targetName,
                    threadID: thread.id
                )
                let updated = CodexThreadSummary(
                    id: thread.id,
                    name: targetName,
                    preview: thread.preview,
                    cwd: thread.cwd,
                    projectId: thread.projectId,
                    createdAt: thread.createdAt,
                    updatedAt: thread.updatedAt,
                    recencyAt: thread.recencyAt,
                    modelProvider: thread.modelProvider,
                    model: thread.model
                )
                self.replaceThreadInList(updated)
                if self.selectedThreadID == updated.id {
                    self.selectedThread = updated
                }
                prepareArchive()
            }
        }
    }

    func forkThread(_ thread: CodexThreadSummary, completion: @escaping (Error?) -> Void) {
        guard client.isRunning else {
            completion(SIWCError("本地 app-server 尚未连接"))
            return
        }
        client.forkThread(
            threadID: thread.id,
            model: selectedModelSlug,
            cwd: thread.cwd,
            permissionsProfile: activePermissionProfileID,
            approvalPolicy: activeApprovalPolicy,
            reasoningEffort: selectedReasoningEffort,
            serviceTier: selectedServiceTier
        ) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                completion(error)
            case .success(let forked):
                self.threads.removeAll { $0.id == forked.id }
                self.threads.insert(forked, at: 0)
                self.threadRuntimes[forked.id] = .idle(threadID: forked.id)
                self.selectedThreadID = forked.id
                self.selectedThread = forked
                self.activeThreadID = forked.id
                self.loadedThreadIDs.insert(forked.id)
                self.storeMessages([], for: forked.id)
                self.storeTranscript([], for: forked.id)
                self.isBusy = false
                self.infoMessage = "已通过官方 thread/fork 创建会话副本"
                self.client.listThreadTimeline(threadID: forked.id) { [weak self] result in
                    guard let self, self.selectedThreadID == forked.id,
                          case .success(let timeline) = result else { return }
                    self.storeMessages(timeline.messages, for: forked.id)
                    self.storeTranscript(timeline.items, for: forked.id)
                }
                completion(nil)
            }
        }
    }

    func deleteThread(_ thread: CodexThreadSummary, completion: @escaping (Error?) -> Void) {
        guard client.isRunning else {
            completion(SIWCError("本地 app-server 尚未连接"))
            return
        }
        client.deleteThread(threadID: thread.id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                completion(error)
            case .success:
                self.threads.removeAll { $0.id == thread.id }
                self.archivedThreads.removeAll { $0.id == thread.id }
                self.threadRuntimes.removeValue(forKey: thread.id)
                self.runningThreadIDs.remove(thread.id)
                self.runningTurnByThread.removeValue(forKey: thread.id)
                self.markThreadRead(thread.id)
                self.loadedThreadIDs.remove(thread.id)
                if self.selectedThreadID == thread.id { self.startNewChat() }
                self.refreshThreads()
                self.infoMessage = "会话已删除"
                completion(nil)
            }
        }
    }

    func startCodeReview(target: [String: Any], label: String) {
        guard let threadID = selectedThreadID, isActiveThreadReady else {
            errorMessage = "请先打开并激活一个本地会话，再开始代码审查。"
            return
        }
        guard client.isRunning, !isBusy else {
            if isBusy { errorMessage = "当前会话正在执行任务，请等待完成或停止后再开始代码审查。" }
            return
        }
        updateRuntime(threadID) { runtime in
            runtime.isRunning = true
            runtime.statusText = label
            runtime.lastError = ""
        }
        client.startReview(threadID: threadID, target: target) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let turnID):
                if let turnID { self.runningTurnByThread[threadID] = turnID }
                self.updateRuntime(threadID) { runtime in
                    runtime.activeTurnID = turnID ?? runtime.activeTurnID
                }
                self.infoMessage = "已通过官方 review/start 启动：\(label)"
            case .failure(let error):
                self.updateRuntime(threadID) { runtime in
                    runtime.isRunning = false
                    runtime.statusText = "代码审查启动失败"
                    runtime.lastError = error.localizedDescription
                }
                self.errorMessage = error.localizedDescription
            }
        }
    }

    private func projectMatching(cwd: String) -> LocalProject? {
        let normalizedCwd = LocalProject.normalize(cwd)
        return projects
            .flatMap { project in
                project.roots.map { (project, LocalProject.normalize($0)) }
            }
            .filter { normalizedCwd == $0.1 || normalizedCwd.hasPrefix($0.1 + "/") }
            .max { $0.1.count < $1.1.count }?
            .0
    }

    func openThreadFromNotification(_ rawThreadID: String) {
        let threadID = rawThreadID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !threadID.isEmpty else { return }
        if let thread = threads.first(where: { $0.id == threadID })
            ?? archivedThreads.first(where: { $0.id == threadID })
            ?? (selectedThread?.id == threadID ? selectedThread : nil) {
            selectThread(thread)
            return
        }
        refreshThreads { [weak self] in
            guard let self else { return }
            if let thread = self.threads.first(where: { $0.id == threadID })
                ?? self.archivedThreads.first(where: { $0.id == threadID }) {
                self.selectThread(thread)
            }
        }
    }

    func selectThread(_ thread: CodexThreadSummary) {
        if voicePhase != "idle" && voiceThreadID != thread.id {
            stopVoiceSession()
        }
        markThreadRead(thread.id)
        if selectedThreadID == thread.id && activeThreadID == thread.id {
            return
        }
        threadLoadGeneration &+= 1
        let generation = threadLoadGeneration
        selectedThreadID = thread.id
        selectedThread = thread
        if let projectID = thread.projectId, !projectID.isEmpty {
            selectedProjectID = projectID
        } else if let cwd = thread.cwd, !cwd.isEmpty {
            selectedProjectID = projectMatching(cwd: cwd)?.id
        } else {
            selectedProjectID = nil
        }
        conversationSummary = [:]
        activeThreadID = nil
        messages = messageCache[thread.id] ?? []
        transcriptItems = transcriptCache[thread.id] ?? []
        composerText = ""
        errorMessage = nil
        infoMessage = nil
        isLoadingThread = true
        isBusy = runningThreadIDs.contains(thread.id)

        client.resumeThread(threadID: thread.id) { [weak self] result in
            guard let self, generation == self.threadLoadGeneration else { return }
            switch result {
            case .success(let resumed):
                self.activeThreadID = thread.id
                self.loadedThreadIDs.insert(thread.id)
                self.selectedThread = resumed
                self.replaceThreadInList(resumed)
                self.ensureSessionIdentity(threadID: resumed.id)
                self.refreshConversationSummary(threadID: resumed.id)
                if self.threadRuntimes[thread.id] == nil {
                    self.threadRuntimes[thread.id] = .idle(threadID: thread.id)
                }
                self.refreshPermissionProfiles()
                self.refreshConfig()
                self.refreshThreadQueue(threadID: thread.id)
                self.isBusy = self.runningThreadIDs.contains(thread.id)
                self.client.listThreadTimeline(threadID: thread.id) { [weak self] timelineResult in
                    guard let self, generation == self.threadLoadGeneration else { return }
                    self.isLoadingThread = false
                    switch timelineResult {
                    case .success(let timeline):
                        self.storeMessages(timeline.messages, for: thread.id)
                        self.storeTranscript(timeline.items, for: thread.id)
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                    }
                }
            case .failure(let error):
                self.isLoadingThread = false
                self.activeThreadID = nil
                self.isBusy = false
                let message = error.localizedDescription
                if message.contains("already has an active writer") {
                    self.errorMessage = "该会话正在被另一个 ChatGPT Plus Native 实例使用，请关闭另一个实例后重试。"
                } else {
                    self.errorMessage = message
                }
            }
        }
    }

    func createThread() {
        guard isAuthenticated, hasChatGPTPlanUsage else {
            errorMessage = "请先使用 ChatGPT 账号登录并允许使用 ChatGPT 套餐。"
            return
        }
        guard client.isRunning else {
            errorMessage = "本地 app-server 尚未连接"
            return
        }
        if let project = selectedProject {
            createThread(in: project)
        } else if let defaultPath = ensureDefaultWorkingDirectory() {
            startNewThread(
                cwd: defaultPath,
                preferredProjectID: projectMatching(cwd: defaultPath)?.id
            )
        }
    }

    func createThread(in project: LocalProject) {
        selectedProjectID = project.id
        guard isAuthenticated, hasChatGPTPlanUsage else {
            errorMessage = "请先使用 ChatGPT 账号登录并允许使用 ChatGPT 套餐。"
            return
        }
        guard client.isRunning else {
            errorMessage = "本地 app-server 尚未连接"
            return
        }
        guard let root = project.primaryRoot else {
            errorMessage = "该项目尚未设置主目录。"
            return
        }
        startNewThread(cwd: root, preferredProjectID: project.id)
    }

    func sendPromptFromComposer(_ rawText: String, attachments: [String] = []) {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        let text = trimmed.isEmpty && !attachments.isEmpty ? "请查看我附加的文件。" : trimmed
        guard !text.isEmpty else { return }
        if isActiveThreadReady {
            composerText = text
            sendMessage(attachments: attachments)
            return
        }
        guard isAuthenticated, hasChatGPTPlanUsage else {
            errorMessage = "请先使用 ChatGPT 账号登录并允许使用 ChatGPT 套餐。"
            return
        }
        guard client.isRunning else {
            errorMessage = "本地 app-server 尚未连接"
            return
        }
        if let project = selectedProject, let root = project.primaryRoot {
            startNewThread(
                cwd: root,
                preferredProjectID: project.id,
                initialText: text,
                initialAttachments: attachments
            )
        } else if let defaultPath = ensureDefaultWorkingDirectory() {
            startNewThread(
                cwd: defaultPath,
                preferredProjectID: projectMatching(cwd: defaultPath)?.id,
                initialText: text,
                initialAttachments: attachments
            )
        }
    }

    private func presentNewThreadPanel(
        initialText: String? = nil,
        initialAttachments: [String] = [],
        completion: ((CodexThreadSummary) -> Void)? = nil
    ) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.prompt = "创建会话"
        panel.message = "选择该会话使用的本地项目文件夹"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let projectID = projectMatching(cwd: url.path)?.id
        startNewThread(
            cwd: url.path,
            preferredProjectID: projectID,
            initialText: initialText,
            initialAttachments: initialAttachments,
            completion: completion
        )
    }

    private func startNewThread(
        cwd: String,
        preferredProjectID: String?,
        initialText: String? = nil,
        initialAttachments: [String] = [],
        completion: ((CodexThreadSummary) -> Void)? = nil
    ) {
        guard let selectedModelSlug, !selectedModelSlug.isEmpty else {
            errorMessage = "尚未加载可用模型，请先刷新模型列表后再新建会话。"
            refreshModels()
            return
        }
        threadLoadGeneration &+= 1
        let generation = threadLoadGeneration
        isLoadingThread = true
        errorMessage = nil
        let projectID = preferredProjectID ?? projectMatching(cwd: cwd)?.id
        client.startThread(
            cwd: cwd,
            model: selectedModelSlug,
            projectId: projectID,
            permissionsProfile: activePermissionProfileID,
            approvalPolicy: activeApprovalPolicy,
            reasoningEffort: selectedReasoningEffort,
            serviceTier: selectedServiceTier
        ) { [weak self] result in
            guard let self, generation == self.threadLoadGeneration else { return }
            self.isLoadingThread = false
            switch result {
            case .success(let thread):
                self.threads.removeAll { $0.id == thread.id }
                self.threads.insert(thread, at: 0)
                self.selectedThreadID = thread.id
                self.selectedThread = thread
                self.activeThreadID = thread.id
                self.loadedThreadIDs.insert(thread.id)
                self.threadRuntimes[thread.id] = .idle(threadID: thread.id)
                self.conversationSummary = [:]
                self.refreshConversationSummary(threadID: thread.id)
                self.storeMessages([], for: thread.id)
                self.storeTranscript([], for: thread.id)
                self.composerText = ""
                self.isBusy = false
                self.statusText = "已创建本地会话"
                self.infoMessage = "已在 \(cwd) 创建本地会话"
                if let projectID {
                    self.selectedProjectID = projectID
                }
                self.refreshThreads()
                if let initialText {
                    self.composerText = initialText
                    self.sendMessage(attachments: initialAttachments)
                }
                completion?(thread)
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func sendMessage(attachments: [String] = []) {
        let text = composerText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isActiveThreadReady, let threadID = selectedThreadID, !text.isEmpty else { return }
        if isBusy {
            composerText = ""
            client.addThreadQueue(
                threadID: threadID,
                text: text,
                clientUserMessageId: "queue-\(UUID().uuidString.lowercased())",
                attachments: attachments
            ) { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let queued):
                    self.ensureSessionIdentity(threadID: threadID, prompt: text, recordPrompt: true)
                    self.updateRuntime(threadID) { runtime in
                        if !runtime.queuedMessages.contains(where: { $0.id == queued.id }) {
                            runtime.queuedMessages.append(queued)
                        }
                        runtime.queueCount = runtime.queuedMessages.count
                    }
                    self.infoMessage = "消息已加入队列"
                    self.refreshThreadQueue(threadID: threadID)
                case .failure(let error):
                    self.composerText = text
                    self.errorMessage = error.localizedDescription
                }
            }
            return
        }
        guard let selectedModelSlug, !selectedModelSlug.isEmpty else {
            errorMessage = "尚未选择可用模型，请先刷新或选择模型。"
            return
        }

        let localMessageID = "local-\(UUID().uuidString)"
        let attachmentSummary = attachments
            .map { URL(fileURLWithPath: $0).lastPathComponent }
            .joined(separator: "、")
        let displayedText = attachmentSummary.isEmpty ? text : "\(text)\n\n附件：\(attachmentSummary)"
        messages.append(ChatMessage(id: localMessageID, role: .user, text: displayedText, isStreaming: false))
        transcriptItems.append([
            "id": localMessageID,
            "type": "userMessage",
            "turnId": "pending",
            "clientId": localMessageID,
            "content": optimisticUserContent(text: text, attachments: attachments),
            "_optimistic": true,
            "_streaming": false,
            "_lifecycle": "started",
        ])
        storeMessages(messages, for: threadID)
        storeTranscript(transcriptItems, for: threadID)
        composerText = ""
        isBusy = true
        runningThreadIDs.insert(threadID)
        ensureSessionIdentity(threadID: threadID, prompt: text, recordPrompt: true)
        updateRuntime(threadID) { runtime in
            runtime.isRunning = true
            runtime.activeTurnID = nil
            runtime.turnStartedAtMs = Int(Date().timeIntervalSince1970 * 1000)
            runtime.statusText = "正在启动任务"
            runtime.planExplanation = ""
            runtime.planSteps = []
            runtime.taskNodes = []
            runtime.lastError = ""
        }
        errorMessage = nil

        client.startTurn(
            threadID: threadID,
            text: text,
            clientUserMessageId: localMessageID,
            model: selectedModelSlug,
            permissionsProfile: activePermissionProfileID,
            approvalPolicy: activeApprovalPolicy,
            reasoningEffort: selectedReasoningEffort,
            serviceTier: selectedServiceTier,
            attachments: attachments
        ) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let turnID):
                self.activeTurnID = turnID
                if let turnID { self.runningTurnByThread[threadID] = turnID }
                if let turnID {
                    self.updateRuntime(threadID) { runtime in
                        runtime.activeTurnID = runtime.activeTurnID ?? turnID
                        runtime.isRunning = true
                    }
                }
            case .failure(let error):
                self.runningThreadIDs.remove(threadID)
                self.isBusy = false
                self.updateRuntime(threadID) { runtime in
                    runtime.isRunning = false
                    runtime.activeTurnID = nil
                    runtime.statusText = "启动失败"
                    runtime.lastError = error.localizedDescription
                }
                self.mutateMessages(threadID) { $0.removeAll { $0.id == localMessageID } }
                self.mutateTranscript(threadID) { $0.removeAll { ($0["id"] as? String) == localMessageID } }
                self.composerText = text
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func refreshConversationSummary(threadID: String) {
        guard client.isRunning, !threadID.isEmpty else { return }
        client.conversationSummary(threadID: threadID) { [weak self] result in
            guard let self, self.selectedThreadID == threadID else { return }
            guard case .success(let summary) = result else { return }
            self.conversationSummary = summary
        }
    }

    func searchMentionFiles(query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let roots: [String]
        if let cwd = selectedThread?.cwd, !cwd.isEmpty {
            roots = [cwd]
        } else if let selectedProject {
            roots = selectedProject.roots
        } else if !defaultWorkingDirectory.isEmpty {
            roots = [defaultWorkingDirectory]
        } else {
            roots = []
        }
        mentionSearchGeneration &+= 1
        let generation = mentionSearchGeneration
        guard client.isRunning, !roots.isEmpty else {
            mentionFiles = []
            isSearchingMentionFiles = false
            return
        }
        isSearchingMentionFiles = true
        if trimmed.isEmpty {
            let root = roots[0]
            client.readDirectory(path: root) { [weak self] result in
                guard let self, generation == self.mentionSearchGeneration else { return }
                self.isSearchingMentionFiles = false
                guard case .success(let dictionary) = result,
                      let entries = dictionary["entries"] as? [[String: Any]] else {
                    self.mentionFiles = []
                    return
                }
                let sorted = entries.sorted { lhs, rhs in
                    let leftDir = (lhs["isDirectory"] as? Bool) ?? false
                    let rightDir = (rhs["isDirectory"] as? Bool) ?? false
                    if leftDir != rightDir { return leftDir && !rightDir }
                    let leftName = (lhs["fileName"] as? String) ?? ""
                    let rightName = (rhs["fileName"] as? String) ?? ""
                    return leftName.localizedCaseInsensitiveCompare(rightName) == .orderedAscending
                }
                self.mentionFiles = sorted.prefix(40).compactMap { entry in
                    guard let name = entry["fileName"] as? String, !name.isEmpty else { return nil }
                    let absolute = (root as NSString).appendingPathComponent(name)
                    return [
                        "path": name,
                        "absolutePath": absolute,
                        "root": root,
                        "fileName": name,
                        "matchType": ((entry["isDirectory"] as? Bool) ?? false) ? "directory" : "file",
                        "score": 0,
                    ]
                }
            }
            return
        }
        client.fuzzyFileSearch(query: trimmed, roots: roots) { [weak self] result in
            guard let self, generation == self.mentionSearchGeneration else { return }
            self.isSearchingMentionFiles = false
            switch result {
            case .success(let files):
                self.mentionFiles = Array(files.prefix(40))
            case .failure:
                self.mentionFiles = []
            }
        }
    }

    func prepareLocalPreview(
        path: String,
        root: String?,
        completion: @escaping (Result<LocalPreviewPayload, Error>) -> Void
    ) {
        let allowedRoots = previewAllowedRoots
        let fallbackRoot = selectedThread?.cwd
            ?? selectedProject?.primaryRoot
            ?? defaultWorkingDirectory
        let effectiveRoot = (root?.isEmpty == false ? root : fallbackRoot)
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let resolved = try LocalPreviewStore.resolveAuthorized(
                    path: path,
                    root: effectiveRoot,
                    allowedRoots: allowedRoots
                )
                DispatchQueue.main.async { [weak self] in
                    guard let self else { return }
                    let finalize: (Data?) -> Void = { preloadedTextData in
                        DispatchQueue.global(qos: .userInitiated).async {
                            let result = Result {
                                try LocalPreviewStore.prepare(
                                    fileURL: resolved.fileURL,
                                    rootPath: resolved.rootPath,
                                    preloadedTextData: preloadedTextData
                                )
                            }
                            DispatchQueue.main.async { completion(result) }
                        }
                    }
                    if self.client.isRunning,
                       LocalPreviewStore.shouldReadWithAppServer(path: resolved.fileURL.path) {
                        self.client.readFile(path: resolved.fileURL.path) { result in
                            switch result {
                            case .success(let data):
                                finalize(data)
                            case .failure:
                                finalize(nil)
                            }
                        }
                    } else {
                        finalize(nil)
                    }
                }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func refreshThreadQueue(threadID: String) {
        guard client.isRunning, !threadID.isEmpty else { return }
        client.listThreadQueueItems(threadID: threadID) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                self.updateRuntime(threadID) { runtime in
                    runtime.lastError = error.localizedDescription
                }
            case .success(let items):
                self.updateRuntime(threadID) { runtime in
                    runtime.queuedMessages = items
                    runtime.queueCount = items.count
                }
            }
        }
    }

    func removeQueuedMessage(threadID: String, queuedID: String) {
        guard !threadID.isEmpty, !queuedID.isEmpty else { return }
        client.deleteThreadQueueItem(threadID: threadID, queuedSubmissionID: queuedID) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                self.updateRuntime(threadID) { runtime in
                    runtime.queuedMessages.removeAll { $0.id == queuedID }
                    runtime.queueCount = runtime.queuedMessages.count
                }
                self.refreshThreadQueue(threadID: threadID)
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func startQueuedMessage(threadID: String, queuedID: String) {
        guard !threadID.isEmpty, !queuedID.isEmpty else { return }
        if runningThreadIDs.contains(threadID) {
            errorMessage = "当前会话仍在执行任务，请等待完成或先手动停止。"
            return
        }
        client.startThreadQueueItem(threadID: threadID, queuedSubmissionID: queuedID) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let turnID):
                self.runningThreadIDs.insert(threadID)
                self.updateRuntime(threadID) { runtime in
                    runtime.isRunning = true
                    runtime.activeTurnID = turnID
                    runtime.turnStartedAtMs = Int(Date().timeIntervalSince1970 * 1000)
                    runtime.statusText = "正在启动排队任务"
                }
                if let turnID { self.runningTurnByThread[threadID] = turnID }
                self.refreshThreadQueue(threadID: threadID)
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func refreshCapabilities(completion: (() -> Void)? = nil) {
        guard client.isRunning else {
            completion?()
            return
        }
        // One-way, additive migration: preserve everything already present in
        // the independent Plus CODEX_HOME and copy only missing Codex skills
        // and plugin payloads. The source ~/.codex directory is never mutated.
        _ = CapabilitySyncService.syncAdditive(
            destinationCodexHome: URL(fileURLWithPath: codexHome, isDirectory: true)
        )
        isRefreshingCapabilities = true
        capabilitiesError = nil
        let group = DispatchGroup()
        var errors: [String] = []
        let cwds = Array(Set(projects.flatMap(\.roots)))

        group.enter()
        client.listSkills(cwds: cwds) { [weak self] result in
            guard let self else { group.leave(); return }
            switch result {
            case .success(let loaded): self.skills = loaded
            case .failure(let error): errors.append("Skills: \(error.localizedDescription)")
            }
            group.leave()
        }

        group.enter()
        client.listPlugins(forceRefetch: false) { [weak self] result in
            guard let self else { group.leave(); return }
            switch result {
            case .success(let loaded):
                self.synchronizeCuratedPluginsIfNeeded(loaded) { finalPlugins in
                    self.plugins = finalPlugins
                    let installedBefore = loaded.filter(\.installed).count
                    let installedAfter = finalPlugins.filter(\.installed).count
                    guard installedAfter != installedBefore else {
                        group.leave()
                        return
                    }
                    self.client.listSkills(cwds: cwds) { [weak self] skillsResult in
                        guard let self else { group.leave(); return }
                        if case .success(let refreshed) = skillsResult {
                            self.skills = refreshed
                        }
                        group.leave()
                    }
                }
                return
            case .failure(let listError):
                self.client.installedPlugins { [weak self] fallback in
                    guard let self else { group.leave(); return }
                    switch fallback {
                    case .success(let loaded): self.plugins = loaded
                    case .failure: errors.append("Plugins: \(listError.localizedDescription)")
                    }
                    group.leave()
                }
                return
            }
        }

        group.enter()
        client.listMCPServers { [weak self] result in
            guard let self else { group.leave(); return }
            switch result {
            case .success(let loaded): self.mcpServers = loaded
            case .failure(let error): errors.append("MCP: \(error.localizedDescription)")
            }
            group.leave()
        }

        group.enter()
        client.listApps { [weak self] result in
            guard let self else { group.leave(); return }
            switch result {
            case .success(let rows):
                self.apps = rows.compactMap { row in
                    guard let id = row["id"] as? String, !id.isEmpty else { return nil }
                    return CodexAppInfo(
                        id: id,
                        name: (row["name"] as? String) ?? id,
                        description: (row["description"] as? String) ?? "",
                        accessible: (row["isAccessible"] as? Bool) ?? true,
                        enabled: (row["isEnabled"] as? Bool) ?? false,
                        installURL: row["installUrl"] as? String
                    )
                }
            case .failure(let error):
                if self.activeUsesNativeChatGPTAuth {
                    errors.append("Apps: \(error.localizedDescription)")
                }
            }
            group.leave()
        }

        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            self.isRefreshingCapabilities = false
            if !errors.isEmpty {
                self.capabilitiesError = errors.joined(separator: "\n")
            }
            completion?()
        }
    }

    private func synchronizeCuratedPluginsIfNeeded(
        _ loaded: [CodexPluginInfo],
        completion: @escaping ([CodexPluginInfo]) -> Void
    ) {
        guard !isSyncingCapabilityPlugins else {
            completion(loaded)
            return
        }
        let desiredPluginIDs = CapabilitySyncService.curatedPluginIDsInstalledInSource()
        let missing = loaded.filter { plugin in
            desiredPluginIDs.contains(plugin.pluginID) &&
                !plugin.installed &&
                !plugin.marketplacePath.isEmpty
        }
        guard !missing.isEmpty else {
            completion(loaded)
            return
        }
        isSyncingCapabilityPlugins = true
        var installErrors: [String] = []

        func finish(_ plugins: [CodexPluginInfo]) {
            isSyncingCapabilityPlugins = false
            if !installErrors.isEmpty {
                capabilitiesError = installErrors.joined(separator: "\n")
            }
            completion(plugins)
        }

        func installNext(_ index: Int) {
            guard index < missing.count else {
                client.listPlugins(forceRefetch: false) { result in
                    switch result {
                    case .success(let refreshed): finish(refreshed)
                    case .failure: finish(loaded)
                    }
                }
                return
            }
            let plugin = missing[index]
            client.installPlugin(
                name: plugin.name,
                marketplacePath: plugin.marketplacePath
            ) { result in
                if case .failure(let error) = result {
                    installErrors.append("Plugins: \(plugin.name): \(error.localizedDescription)")
                }
                DispatchQueue.main.async {
                    installNext(index + 1)
                }
            }
        }

        installNext(0)
    }

    func toggleSkill(_ skill: CodexSkillInfo) {
        client.setSkillEnabled(name: skill.name, path: skill.path, enabled: !skill.enabled) { [weak self] result in
            switch result {
            case .success:
                self?.refreshCapabilities()
            case .failure(let error):
                self?.capabilitiesError = error.localizedDescription
            }
        }
    }

    func togglePlugin(_ plugin: CodexPluginInfo) {
        client.setPluginEnabled(pluginID: plugin.pluginID, enabled: !plugin.enabled) { [weak self] result in
            switch result {
            case .success:
                self?.refreshCapabilities()
            case .failure(let error):
                self?.capabilitiesError = error.localizedDescription
            }
        }
    }

    func uninstallPlugin(_ plugin: CodexPluginInfo) {
        client.uninstallPlugin(pluginID: plugin.pluginID) { [weak self] result in
            switch result {
            case .success:
                self?.refreshCapabilities()
            case .failure(let error):
                self?.capabilitiesError = error.localizedDescription
            }
        }
    }

    func toggleApp(_ app: CodexAppInfo) {
        client.setAppEnabled(appID: app.id, enabled: !app.enabled) { [weak self] result in
            switch result {
            case .success:
                self?.refreshCapabilities()
            case .failure(let error):
                self?.capabilitiesError = error.localizedDescription
            }
        }
    }

    func refreshHooks() {
        guard client.isRunning else { return }
        client.listHooks(threadID: activeThreadID, cwds: Array(Set(projects.flatMap(\.roots)))) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let loaded):
                self.hooks = loaded
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func toggleHook(_ hook: CodexHookInfo) {
        guard !hook.isManaged else {
            errorMessage = "该 Hook 由托管配置管理，不能在客户端中切换。"
            return
        }
        let nextEnabled = !hook.enabled
        let trustedHash: String? = (nextEnabled && hook.needsTrust) ? hook.currentHash : nil
        client.setHookEnabled(key: hook.id, enabled: nextEnabled, trustedHash: trustedHash) { [weak self] result in
            switch result {
            case .success:
                self?.refreshHooks()
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
            }
        }
    }

    func reconcilePlugins() {
        client.reconcilePlugins { [weak self] result in
            switch result {
            case .success:
                self?.refreshCapabilities()
            case .failure(let error):
                self?.capabilitiesError = error.localizedDescription
            }
        }
    }

    func addMarketplace(source: String, completion: @escaping (Error?) -> Void) {
        let trimmed = source.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            completion(SIWCError("请输入 Marketplace 的 Git URL 或本地路径"))
            return
        }
        client.addMarketplace(source: trimmed) { [weak self] result in
            switch result {
            case .failure(let error):
                completion(error)
            case .success:
                self?.refreshCapabilities { completion(nil) }
            }
        }
    }

    func installPlugin(
        name: String,
        marketplacePath: String?,
        remoteMarketplaceName: String?,
        completion: @escaping (Error?) -> Void
    ) {
        client.installPlugin(
            name: name,
            marketplacePath: marketplacePath,
            remoteMarketplaceName: remoteMarketplaceName
        ) { [weak self] result in
            switch result {
            case .failure(let error):
                completion(error)
            case .success:
                self?.client.reconcilePlugins { _ in
                    self?.refreshCapabilities { completion(nil) }
                }
            }
        }
    }

    func reloadMCPServers(completion: @escaping (Error?) -> Void = { _ in }) {
        client.reloadMCPServers { [weak self] result in
            switch result {
            case .failure(let error):
                completion(error)
            case .success:
                self?.refreshCapabilities { completion(nil) }
            }
        }
    }

    func addMCPServer(
        name: String,
        command: String,
        arguments: [String],
        environment: [String: String],
        url: String,
        completion: @escaping (Error?) -> Void
    ) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty,
              trimmedName.range(of: "^[A-Za-z0-9_-]{1,64}$", options: .regularExpression) != nil else {
            completion(SIWCError("MCP 名称只能包含字母、数字、下划线或短横线，长度不超过 64"))
            return
        }

        var value: [String: Any] = [:]
        if !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            value["url"] = url.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            let trimmedCommand = command.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedCommand.isEmpty else {
                completion(SIWCError("stdio MCP 需要填写 command"))
                return
            }
            value["command"] = trimmedCommand
            value["args"] = arguments
            if !environment.isEmpty {
                value["env"] = environment
            }
        }

        client.writeMCPConfig(name: trimmedName, value: value) { [weak self] result in
            switch result {
            case .failure(let error):
                completion(error)
            case .success:
                self?.reloadMCPServers { error in
                    completion(error)
                }
            }
        }
    }

    func startMCPOAuth(name: String) {
        client.mcpOAuthLogin(name: name, threadID: activeThreadID) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let urlString):
                if let url = URL(string: urlString) {
                    NSWorkspace.shared.open(url)
                    self.infoMessage = "已打开 \(name) 的 MCP OAuth 授权页"
                } else {
                    self.capabilitiesError = "MCP OAuth 返回的授权地址无效"
                }
            case .failure(let error):
                self.capabilitiesError = error.localizedDescription
            }
        }
    }

    func openSkillsDirectory() {
        let path = (codexHome as NSString).appendingPathComponent("skills")
        try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
        NSWorkspace.shared.open(URL(fileURLWithPath: path, isDirectory: true))
    }

    func openPluginsDirectory() {
        let path = (codexHome as NSString).appendingPathComponent("plugins")
        try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
        NSWorkspace.shared.open(URL(fileURLWithPath: path, isDirectory: true))
    }

    func openMCPConfigFile() {
        let path = (codexHome as NSString).appendingPathComponent("config.toml")
        if !FileManager.default.fileExists(atPath: path) {
            try? Data("# ChatGPT Plus Native MCP configuration\n".utf8).write(to: URL(fileURLWithPath: path), options: .atomic)
        }
        NSWorkspace.shared.open(URL(fileURLWithPath: path))
    }

    func showCapabilities() {
        isCapabilitiesPresented = true
        refreshCapabilities()
    }

    func dismissError() {
        errorMessage = nil
    }

    func dismissInfo() {
        infoMessage = nil
    }

    func resolveApproval(accept: Bool) {
        guard let prompt = approvalPrompt else { return }
        approvalPrompt = nil
        client.respond(id: prompt.rpcID, result: accept ? prompt.acceptResult : prompt.declineResult)
    }

    func signOut() {
        resetVoiceSession()
        closeDot()
        tokenRefreshTimer?.invalidate()
        tokenRefreshTimer = nil
        stopClientSilently()
        didStart = false
        activeAccessToken = nil
        activeChatGPTAccountID = nil
        activeUsesNativeChatGPTAuth = false
        authManager.disconnect { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let next):
                if let next {
                    self.transitionToAccount(
                        next,
                        message: "已退出原账号，并切换到 \(next.email ?? next.name ?? "ChatGPT 账号")"
                    )
                } else {
                    self.completeSignedOut()
                    self.infoMessage = "已退出 ChatGPT 登录"
                }
            case .failure(let error):
                if let next = self.authManager.currentConnection() {
                    self.transitionToAccount(
                        next,
                        message: "已退出原账号并切换到 \(next.email ?? next.name ?? "ChatGPT 账号")，但远程撤销未确认"
                    )
                } else {
                    self.completeSignedOut()
                    self.errorMessage = "已清除本地登录，但远程撤销未确认：\(error.localizedDescription)"
                }
            }
        }
    }

    private func completeSignedOut() {
        stopClientSilently()
        resetAccountScopedState()
        oauthBridgeManager.refreshAll()
        isAuthenticated = false
        hasChatGPTPlanUsage = false
        authEmail = ""
        authName = ""
        authStatusText = "未登录 ChatGPT"
        authPlanType = ""
        nativeAuthStatusText = "等待检查套餐认证"
        accounts = []
        didStart = false
        isConnecting = false
        statusText = "未登录 ChatGPT"
    }

    func shutdown() {
        isShuttingDown = true
        resetVoiceSession()
        closeDot()
        tokenRefreshTimer?.invalidate()
        tokenRefreshTimer = nil
        authManager.cancelSignIn()
        for observer in unreadActivationObservers {
            NotificationCenter.default.removeObserver(observer)
        }
        unreadActivationObservers.removeAll()
        stopClientSilently()
    }

    private func replaceThreadInList(_ thread: CodexThreadSummary) {
        if let index = threads.firstIndex(where: { $0.id == thread.id }) {
            threads[index] = thread
        } else {
            threads.insert(thread, at: 0)
        }
    }

    private func transcriptUserText(_ item: [String: Any]) -> String {
        let content = item["content"] as? [[String: Any]] ?? []
        return content.compactMap { block -> String? in
            switch block["type"] as? String {
            case "text":
                return block["text"] as? String
            case "localImage", "image":
                return "[图片]"
            case "localAudio", "audio":
                return "[音频]"
            case "skill":
                return "[技能: \((block["name"] as? String) ?? "skill")]"
            case "mention":
                return "[@\((block["name"] as? String) ?? "mention")]"
            default:
                return nil
            }
        }.joined()
    }

    private func normalizedTranscriptItem(
        _ raw: Any?,
        lifecycle: String,
        turnID: String?
    ) -> [String: Any]? {
        guard var item = raw as? [String: Any],
              let type = item["type"] as? String, !type.isEmpty else {
            return nil
        }
        if item["id"] == nil {
            item["id"] = UUID().uuidString.lowercased()
        }
        if item["turnId"] == nil, let turnID, !turnID.isEmpty {
            item["turnId"] = turnID
        }
        item["_lifecycle"] = lifecycle
        item["_streaming"] = lifecycle == "started" && type != "userMessage"
        return item
    }

    private func upsertTranscriptItem(
        threadID: String,
        _ raw: Any?,
        lifecycle: String,
        turnID: String? = nil
    ) {
        guard var incoming = normalizedTranscriptItem(raw, lifecycle: lifecycle, turnID: turnID) else {
            return
        }
        let incomingID = incoming["id"] as? String ?? UUID().uuidString.lowercased()
        let clientID = incoming["clientId"] as? String
        mutateTranscript(threadID) { items in
            var index = items.lastIndex(where: { ($0["id"] as? String) == incomingID })

            if index == nil, let clientID, !clientID.isEmpty {
                index = items.lastIndex(where: {
                    ($0["id"] as? String) == clientID || ($0["clientId"] as? String) == clientID
                })
            }
            if index == nil, (incoming["type"] as? String) == "userMessage" {
                let incomingText = transcriptUserText(incoming)
                index = items.lastIndex(where: {
                    ($0["_optimistic"] as? Bool) == true && transcriptUserText($0) == incomingText
                })
            }

            if let index {
                var existing = items[index]
                for (key, value) in incoming {
                    if key.hasPrefix("_") {
                        existing[key] = value
                        continue
                    }
                    if value is NSNull, existing[key] != nil { continue }
                    if let text = value as? String, text.isEmpty,
                       let previous = existing[key] as? String, !previous.isEmpty {
                        continue
                    }
                    existing[key] = value
                }
                existing["_optimistic"] = false
                items[index] = existing
            } else {
                incoming["_optimistic"] = false
                items.append(incoming)
            }
        }
    }

    private func updateTranscriptItem(
        threadID: String,
        id: String,
        createType: String? = nil,
        turnID: String? = nil,
        lifecycle: String = "started",
        _ mutate: (inout [String: Any]) -> Void
    ) {
        mutateTranscript(threadID) { items in
            if let index = items.lastIndex(where: { ($0["id"] as? String) == id }) {
                mutate(&items[index])
                return
            }
            guard let createType else { return }
            var item: [String: Any] = [
                "id": id,
                "type": createType,
                "_lifecycle": lifecycle,
                "_streaming": lifecycle == "started",
            ]
            if let turnID, !turnID.isEmpty { item["turnId"] = turnID }
            mutate(&item)
            items.append(item)
        }
    }

    private func appendTranscriptString(
        threadID: String,
        itemID: String,
        type: String,
        field: String,
        delta: String,
        turnID: String?
    ) {
        guard !delta.isEmpty else { return }
        updateTranscriptItem(threadID: threadID, id: itemID, createType: type, turnID: turnID) { item in
            let previous = item[field] as? String ?? ""
            item[field] = previous + delta
            item["_streaming"] = true
            if item["_lifecycle"] == nil { item["_lifecycle"] = "started" }
        }
    }

    private func appendTranscriptArrayText(
        threadID: String,
        itemID: String,
        type: String,
        field: String,
        index: Int,
        delta: String,
        turnID: String?
    ) {
        updateTranscriptItem(threadID: threadID, id: itemID, createType: type, turnID: turnID) { item in
            var values = item[field] as? [String] ?? []
            let safeIndex = max(0, index)
            while values.count <= safeIndex { values.append("") }
            if !delta.isEmpty { values[safeIndex] += delta }
            item[field] = values
            item["_streaming"] = true
            if item["_lifecycle"] == nil { item["_lifecycle"] = "started" }
        }
    }

    private func setTranscriptField(
        threadID: String,
        itemID: String,
        type: String,
        field: String,
        value: Any,
        turnID: String?
    ) {
        updateTranscriptItem(threadID: threadID, id: itemID, createType: type, turnID: turnID) { item in
            item[field] = value
        }
    }

    private func upsertSyntheticTranscriptItem(
        threadID: String,
        id: String,
        type: String,
        fields: [String: Any],
        streaming: Bool = false
    ) {
        var incoming = fields
        incoming["id"] = id
        incoming["type"] = type
        incoming["_streaming"] = streaming
        incoming["_lifecycle"] = streaming ? "started" : "completed"
        incoming["_synthetic"] = true
        mutateTranscript(threadID) { items in
            if let index = items.lastIndex(where: { ($0["id"] as? String) == id }) {
                items[index] = incoming
            } else {
                items.append(incoming)
            }
        }
    }

    private func appendTranscriptNotice(
        threadID: String,
        id: String = UUID().uuidString.lowercased(),
        level: String,
        message: String
    ) {
        guard !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        upsertSyntheticTranscriptItem(
            threadID: threadID,
            id: id,
            type: "notice",
            fields: ["level": level, "message": message]
        )
    }

    private func optimisticUserContent(text: String, attachments: [String]) -> [[String: Any]] {
        let imageExtensions: Set<String> = ["png", "jpg", "jpeg", "gif", "webp", "heic", "tif", "tiff", "bmp"]
        let audioExtensions: Set<String> = ["wav", "mp3", "m4a", "aac", "flac", "ogg", "opus"]
        var content: [[String: Any]] = [["type": "text", "text": text]]
        for rawPath in attachments where !rawPath.isEmpty {
            let path = LocalProject.normalize(rawPath)
            let url = URL(fileURLWithPath: path)
            let ext = url.pathExtension.lowercased()
            if imageExtensions.contains(ext) {
                content.append(["type": "localImage", "path": path])
            } else if audioExtensions.contains(ext) {
                content.append(["type": "localAudio", "path": path])
            } else {
                content.append([
                    "type": "file",
                    "path": path,
                    "name": url.lastPathComponent,
                ])
            }
        }
        return content
    }

    private func taskNotificationTitle(for threadID: String) -> String {
        let thread = threads.first(where: { $0.id == threadID })
            ?? (selectedThread?.id == threadID ? selectedThread : nil)
            ?? archivedThreads.first(where: { $0.id == threadID })
        return thread?.displayTitle ?? "ChatGPT Plus"
    }

    private func taskNotificationBody(for status: String) -> String {
        switch status.lowercased() {
        case "failed":
            return "任务执行失败，点击查看会话。"
        case "interrupted":
            return "任务已中断，点击查看会话。"
        default:
            return "任务已完成，点击查看会话。"
        }
    }

    private func handleNotification(_ method: String, _ params: [String: Any]) {
        switch method {
        case "turn/started":
            guard let threadID = params["threadId"] as? String else { return }
            if isActivelyViewingThread(threadID) {
                markThreadRead(threadID)
            }
            runningThreadIDs.insert(threadID)
            let turn = params["turn"] as? [String: Any]
            let turnID = turn?["id"] as? String
            if let turnID {
                runningTurnByThread[threadID] = turnID
            }
            let startedAtMs = ((turn?["startedAt"] as? NSNumber)?.intValue ?? (turn?["startedAtMs"] as? NSNumber)?.intValue).map {
                $0 > 10_000_000_000 ? $0 : $0 * 1_000
            } ?? Int(Date().timeIntervalSince1970 * 1000)
            updateRuntime(threadID) { runtime in
                runtime.isRunning = true
                runtime.activeTurnID = turnID ?? runtime.activeTurnID
                runtime.turnStartedAtMs = startedAtMs
                runtime.statusText = "执行中"
                runtime.terminalStatus = ""
                runtime.planExplanation = ""
                runtime.planSteps = []
                runtime.taskNodes = []
                runtime.lastError = ""
            }
            mutateTranscript(threadID) { items in
                for index in items.indices {
                    let itemTurnID = (items[index]["turnId"] as? String) ?? (items[index]["_turnId"] as? String) ?? ""
                    guard itemTurnID == "pending" || itemTurnID == turnID || itemTurnID.isEmpty else { continue }
                    if let turnID { items[index]["_turnId"] = turnID; items[index]["turnId"] = turnID }
                    items[index]["_turnStartedAtMs"] = startedAtMs
                    items[index]["_turnStatus"] = "inProgress"
                }
            }
            if threadID == selectedThreadID { isBusy = true }
            refreshThreadQueue(threadID: threadID)

        case "item/started":
            guard let threadID = params["threadId"] as? String else { return }
            if let node = CodexRuntimeParser.parseTaskNode(
                item: params["item"],
                lifecycleStatus: "running"
            ) {
                upsertRuntimeNode(node, threadID: threadID)
            }
            upsertTranscriptItem(
                threadID: threadID,
                params["item"],
                lifecycle: "started",
                turnID: params["turnId"] as? String
            )

        case "turn/plan/updated":
            guard let threadID = params["threadId"] as? String else { return }
            let steps = CodexRuntimeParser.parsePlan(params["plan"])
            let explanation = (params["explanation"] as? String) ?? ""
            updateRuntime(threadID) { runtime in
                runtime.planSteps = steps
                runtime.planExplanation = explanation
                runtime.statusText = runtime.isRunning ? "执行计划" : runtime.statusText
            }
            let turnID = (params["turnId"] as? String) ?? runningTurnByThread[threadID] ?? "current"
            upsertSyntheticTranscriptItem(
                threadID: threadID,
                id: "turn-plan-\(turnID)",
                type: "turnPlan",
                fields: [
                    "turnId": turnID,
                    "explanation": explanation,
                    "plan": params["plan"] ?? [],
                ],
                streaming: runningThreadIDs.contains(threadID)
            )

        case "thread/tokenUsage/updated":
            guard let threadID = params["threadId"] as? String,
                  let usage = CodexRuntimeParser.parseTokenUsage(params["tokenUsage"]) else {
                return
            }
            updateRuntime(threadID) { runtime in
                runtime.tokenUsage = usage
            }
            maybeAutoCompact(threadID: threadID)

        case "thread/status/changed":
            guard let threadID = params["threadId"] as? String,
                  let status = params["status"] as? [String: Any],
                  let type = status["type"] as? String else {
                return
            }
            updateRuntime(threadID) { runtime in
                switch type {
                case "active":
                    runtime.isRunning = true
                    if runtime.statusText.isEmpty || runtime.statusText == "就绪" {
                        runtime.statusText = "执行中"
                    }
                case "idle":
                    runtime.isRunning = false
                    runtime.activeTurnID = nil
                    runtime.statusText = "就绪"
                case "systemError":
                    runtime.isRunning = false
                    runtime.statusText = "运行错误"
                default:
                    break
                }
            }

        case "thread/compacted":
            guard let threadID = params["threadId"] as? String else { return }
            updateRuntime(threadID) { runtime in
                runtime.isCompacting = false
                runtime.statusText = runtime.isRunning ? "上下文已压缩" : "就绪"
            }
            if threadID == selectedThreadID {
                infoMessage = "会话上下文已由官方 Codex 引擎完成压缩"
            }

        case "thread/queue/changed":
            guard let threadID = params["threadId"] as? String else { return }
            refreshThreadQueue(threadID: threadID)

        case "item/plan/delta":
            guard let threadID = params["threadId"] as? String else { return }
            let itemID = (params["itemId"] as? String) ?? UUID().uuidString
            appendTranscriptString(
                threadID: threadID,
                itemID: itemID,
                type: "plan",
                field: "text",
                delta: (params["delta"] as? String) ?? "",
                turnID: params["turnId"] as? String
            )

        case "item/reasoning/summaryTextDelta":
            guard let threadID = params["threadId"] as? String else { return }
            let itemID = (params["itemId"] as? String) ?? UUID().uuidString
            let index = (params["summaryIndex"] as? NSNumber)?.intValue ?? 0
            appendTranscriptArrayText(
                threadID: threadID,
                itemID: itemID,
                type: "reasoning",
                field: "summary",
                index: index,
                delta: (params["delta"] as? String) ?? "",
                turnID: params["turnId"] as? String
            )

        case "item/reasoning/textDelta":
            guard let threadID = params["threadId"] as? String else { return }
            let itemID = (params["itemId"] as? String) ?? UUID().uuidString
            let index = (params["contentIndex"] as? NSNumber)?.intValue ?? 0
            appendTranscriptArrayText(
                threadID: threadID,
                itemID: itemID,
                type: "reasoning",
                field: "content",
                index: index,
                delta: (params["delta"] as? String) ?? "",
                turnID: params["turnId"] as? String
            )

        case "item/reasoning/summaryPartAdded":
            guard let threadID = params["threadId"] as? String else { return }
            let itemID = (params["itemId"] as? String) ?? UUID().uuidString
            let index = (params["summaryIndex"] as? NSNumber)?.intValue ?? 0
            appendTranscriptArrayText(
                threadID: threadID,
                itemID: itemID,
                type: "reasoning",
                field: "summary",
                index: index,
                delta: "",
                turnID: params["turnId"] as? String
            )

        case "item/commandExecution/terminalInteraction":
            guard let threadID = params["threadId"] as? String else { return }
            let itemID = (params["itemId"] as? String) ?? UUID().uuidString
            let stdin = (params["stdin"] as? String) ?? ""
            guard !stdin.isEmpty else { return }
            updateTranscriptItem(
                threadID: threadID,
                id: itemID,
                createType: "commandExecution",
                turnID: params["turnId"] as? String
            ) { item in
                let previous = item["_stdin"] as? String ?? ""
                item["_stdin"] = previous.isEmpty ? stdin : previous + "\n" + stdin
            }

        case "item/agentMessage/delta":
            guard let threadID = params["threadId"] as? String else { return }
            let itemID = (params["itemId"] as? String) ?? UUID().uuidString
            let delta = (params["delta"] as? String) ?? ""
            appendTranscriptString(
                threadID: threadID,
                itemID: itemID,
                type: "agentMessage",
                field: "text",
                delta: delta,
                turnID: params["turnId"] as? String
            )
            mutateMessages(threadID) { items in
                if let index = items.firstIndex(where: { $0.id == itemID }) {
                    items[index].text += delta
                    items[index].isStreaming = true
                } else {
                    items.append(ChatMessage(id: itemID, role: .assistant, text: delta, isStreaming: true))
                }
            }

        case "item/completed":
            guard let threadID = params["threadId"] as? String else { return }
            if let node = CodexRuntimeParser.parseTaskNode(
                item: params["item"],
                lifecycleStatus: "completed"
            ) {
                upsertRuntimeNode(node, threadID: threadID)
                if node.kind == "compact" {
                    updateRuntime(threadID) { $0.isCompacting = false }
                }
            }
            upsertTranscriptItem(
                threadID: threadID,
                params["item"],
                lifecycle: "completed",
                turnID: params["turnId"] as? String
            )
            guard let message = CodexModelParser.parseMessage(fromItem: params["item"]),
                  message.role == .assistant else { return }
            mutateMessages(threadID) { items in
                if let index = items.firstIndex(where: { $0.id == message.id }) {
                    items[index].text = message.text
                    items[index].isStreaming = false
                } else {
                    items.append(message)
                }
            }

        case "item/commandExecution/outputDelta":
            guard let threadID = params["threadId"] as? String,
                  let itemID = params["itemId"] as? String else { return }
            let delta = (params["delta"] as? String) ?? ""
            guard !delta.isEmpty else { return }
            updateRuntime(threadID) { runtime in
                guard let index = runtime.taskNodes.firstIndex(where: { $0.id == itemID }) else { return }
                let combined = runtime.taskNodes[index].detail + delta
                runtime.taskNodes[index].detail = String(combined.suffix(4_000))
            }
            updateTranscriptItem(
                threadID: threadID,
                id: itemID,
                createType: "commandExecution",
                turnID: params["turnId"] as? String
            ) { item in
                let combined = (item["aggregatedOutput"] as? String ?? "") + delta
                item["aggregatedOutput"] = combined
            }

        case "item/fileChange/outputDelta":
            guard let threadID = params["threadId"] as? String,
                  let itemID = params["itemId"] as? String else { return }
            let delta = (params["delta"] as? String) ?? ""
            guard !delta.isEmpty else { return }
            updateRuntime(threadID) { runtime in
                guard let index = runtime.taskNodes.firstIndex(where: { $0.id == itemID }) else { return }
                let combined = runtime.taskNodes[index].detail + delta
                runtime.taskNodes[index].detail = String(combined.suffix(4_000))
            }
            appendTranscriptString(
                threadID: threadID,
                itemID: itemID,
                type: "fileChange",
                field: "_output",
                delta: delta,
                turnID: params["turnId"] as? String
            )

        case "item/fileChange/patchUpdated":
            guard let threadID = params["threadId"] as? String,
                  let itemID = params["itemId"] as? String,
                  let changes = params["changes"] else { return }
            setTranscriptField(
                threadID: threadID,
                itemID: itemID,
                type: "fileChange",
                field: "changes",
                value: changes,
                turnID: params["turnId"] as? String
            )

        case "item/mcpToolCall/progress":
            guard let threadID = params["threadId"] as? String,
                  let itemID = params["itemId"] as? String else { return }
            let message = (params["message"] as? String) ?? ""
            guard !message.isEmpty else { return }
            updateRuntime(threadID) { runtime in
                guard let index = runtime.taskNodes.firstIndex(where: { $0.id == itemID }) else { return }
                runtime.taskNodes[index].detail = String(message.suffix(2_000))
            }
            setTranscriptField(
                threadID: threadID,
                itemID: itemID,
                type: "mcpToolCall",
                field: "_progress",
                value: message,
                turnID: params["turnId"] as? String
            )

        case "turn/completed":
            guard let threadID = params["threadId"] as? String else { return }
            let turn = params["turn"] as? [String: Any]
            let turnStatus = (turn?["status"] as? String) ?? "completed"
            let errorMessage = ((turn?["error"] as? [String: Any])?["message"] as? String) ?? ""
            let completedTurnID = (turn?["id"] as? String) ?? runningTurnByThread[threadID] ?? ""
            runningThreadIDs.remove(threadID)
            runningTurnByThread.removeValue(forKey: threadID)
            updateRuntime(threadID) { runtime in
                runtime.isRunning = false
                runtime.activeTurnID = nil
                runtime.isCompacting = false
                switch turnStatus {
                case "failed":
                    runtime.statusText = "执行失败"
                    runtime.terminalStatus = "failed"
                    runtime.lastError = errorMessage
                case "interrupted":
                    runtime.statusText = "已停止"
                    runtime.terminalStatus = "interrupted"
                    runtime.lastError = errorMessage
                default:
                    runtime.statusText = "已完成"
                    runtime.terminalStatus = "completed"
                }
            }
            if threadID == selectedThreadID {
                isBusy = false
                activeTurnID = nil
            }
            mutateMessages(threadID) { items in
                for index in items.indices where items[index].role == .assistant {
                    items[index].isStreaming = false
                }
            }
            if let rawItems = turn?["items"] as? [[String: Any]] {
                for rawItem in rawItems {
                    upsertTranscriptItem(
                        threadID: threadID,
                        rawItem,
                        lifecycle: "completed",
                        turnID: completedTurnID
                    )
                }
            }
            let completedAtMs = {
                let raw = (turn?["completedAt"] as? NSNumber)?.intValue ?? (turn?["completedAtMs"] as? NSNumber)?.intValue
                return raw.map { $0 > 10_000_000_000 ? $0 : $0 * 1_000 }
            }()
            let startedAtMs = {
                let raw = (turn?["startedAt"] as? NSNumber)?.intValue ?? (turn?["startedAtMs"] as? NSNumber)?.intValue
                return raw.map { $0 > 10_000_000_000 ? $0 : $0 * 1_000 }
            }()
            let durationMs = (turn?["durationMs"] as? NSNumber)?.intValue ?? {
                guard let startedAtMs, let completedAtMs, completedAtMs >= startedAtMs else { return nil }
                return completedAtMs - startedAtMs
            }()
            mutateTranscript(threadID) { items in
                for index in items.indices {
                    let itemTurnID = (items[index]["_turnId"] as? String) ?? (items[index]["turnId"] as? String) ?? ""
                    guard completedTurnID.isEmpty || itemTurnID.isEmpty || itemTurnID == completedTurnID else { continue }
                    items[index]["_streaming"] = false
                    items[index]["_lifecycle"] = "completed"
                    if !completedTurnID.isEmpty {
                        items[index]["_turnId"] = completedTurnID
                        items[index]["_turnStatus"] = turnStatus
                    }
                    if let itemStatus = items[index]["status"] as? String,
                       ["inProgress", "in_progress", "running"].contains(itemStatus) {
                        items[index]["status"] = turnStatus == "failed"
                            ? "failed"
                            : (turnStatus == "interrupted" ? "declined" : "completed")
                    }
                    if let startedAtMs { items[index]["_turnStartedAtMs"] = startedAtMs }
                    if let completedAtMs { items[index]["_turnCompletedAtMs"] = completedAtMs }
                    if let durationMs { items[index]["_turnDurationMs"] = durationMs }
                }
            }
            if turnStatus == "failed", !errorMessage.isEmpty {
                appendTranscriptNotice(
                    threadID: threadID,
                    id: "turn-error-\(completedTurnID.isEmpty ? threadID : completedTurnID)",
                    level: "error",
                    message: errorMessage
                )
            } else if turnStatus == "interrupted" {
                appendTranscriptNotice(
                    threadID: threadID,
                    id: "turn-interrupted-\(completedTurnID.isEmpty ? threadID : completedTurnID)",
                    level: "warning",
                    message: "任务已中断"
                )
            }
            if isActivelyViewingThread(threadID) {
                markThreadRead(threadID)
            } else {
                markThreadUnread(threadID)
                if taskCompletionNotificationsEnabled {
                    let wasInactive = !NSApp.isActive
                    if wasInactive {
                        NSApp.requestUserAttention(.informationalRequest)
                    }
                    TaskNotificationManager.shared.deliverTaskCompleted(
                        threadID: threadID,
                        title: taskNotificationTitle(for: threadID),
                        body: taskNotificationBody(for: turnStatus)
                    ) { delivered in
                        if !delivered && wasInactive {
                            NSSound(named: NSSound.Name("Glass"))?.play()
                        }
                    }
                }
            }
            refreshThreads()
            refreshRateLimits()
            refreshThreadQueue(threadID: threadID)
            maybeAutoCompact(threadID: threadID)

        case "account/rateLimits/updated":
            refreshRateLimits()

        case "thread/realtime/started":
            guard let threadID = params["threadId"] as? String,
                  threadID == voiceThreadID else { return }
            voicePhase = "listening"
            voiceStatusText = "正在聆听，可直接说话"
            voiceError = nil
            voiceStopFallback?.cancel()
            voiceStopFallback = nil

        case "thread/realtime/transcript/delta":
            guard let threadID = params["threadId"] as? String,
                  threadID == voiceThreadID else { return }
            let role = (params["role"] as? String) ?? ""
            let delta = (params["delta"] as? String) ?? ""
            guard !delta.isEmpty else { return }
            if role == "user" {
                voiceUserTranscript += delta
                voicePhase = "listening"
                voiceStatusText = "正在听你说..."
            } else {
                voiceAssistantTranscript += delta
                voicePhase = "speaking"
                voiceStatusText = "ChatGPT 正在回答..."
            }

        case "thread/realtime/transcript/done":
            guard let threadID = params["threadId"] as? String,
                  threadID == voiceThreadID else { return }
            let role = (params["role"] as? String) ?? ""
            let text = (params["text"] as? String) ?? ""
            if role == "user" {
                voiceUserTranscript = text
                voicePhase = "thinking"
                voiceStatusText = "正在思考..."
            } else {
                voiceAssistantTranscript = text
                voicePhase = "speaking"
                voiceStatusText = "ChatGPT 正在回答..."
            }

        case "thread/realtime/outputAudio/delta":
            guard let threadID = params["threadId"] as? String,
                  threadID == voiceThreadID,
                  let audio = params["audio"] as? [String: Any],
                  let data = audio["data"] as? String,
                  let sampleRate = (audio["sampleRate"] as? NSNumber)?.intValue,
                  let channels = (audio["numChannels"] as? NSNumber)?.intValue else {
                return
            }
            let samples = (audio["samplesPerChannel"] as? NSNumber)?.intValue
            voicePhase = "speaking"
            voiceStatusText = "ChatGPT 正在回答..."
            onVoiceAudioChunk?(CodexVoiceAudioChunk(
                threadID: threadID,
                data: data,
                sampleRate: sampleRate,
                numChannels: channels,
                samplesPerChannel: samples
            ))

        case "thread/realtime/error":
            guard let threadID = params["threadId"] as? String,
                  threadID == voiceThreadID else { return }
            voicePhase = "error"
            voiceStatusText = "语音对话出错"
            voiceError = (params["message"] as? String) ?? "实时语音连接失败"

        case "thread/realtime/closed":
            guard let threadID = params["threadId"] as? String,
                  threadID == voiceThreadID else { return }
            resetVoiceSession()
            refreshThreads()
            if let selectedThreadID {
                client.listThreadTimeline(threadID: selectedThreadID) { [weak self] result in
                    if case .success(let timeline) = result {
                        self?.storeMessages(timeline.messages, for: threadID)
                        self?.storeTranscript(timeline.items, for: threadID)
                    }
                }
            }

        case "thread/closed":
            guard let threadID = params["threadId"] as? String else { return }
            loadedThreadIDs.remove(threadID)
            updateRuntime(threadID) { runtime in
                runtime.isRunning = false
                runtime.activeTurnID = nil
                runtime.statusText = "已关闭"
            }
            if activeThreadID == threadID {
                activeThreadID = nil
            }
            if threadID == selectedThreadID && !isBusy {
                isBusy = false
            }

        case "thread/deleted":
            guard let threadID = params["threadId"] as? String else { return }
            threads.removeAll { $0.id == threadID }
            archivedThreads.removeAll { $0.id == threadID }
            threadRuntimes.removeValue(forKey: threadID)
            runningThreadIDs.remove(threadID)
            runningTurnByThread.removeValue(forKey: threadID)
            loadedThreadIDs.remove(threadID)
            if selectedThreadID == threadID { startNewChat() }
            refreshThreads()

        case "thread/archived":
            guard let threadID = params["threadId"] as? String else { return }
            threads.removeAll { $0.id == threadID }
            if selectedThreadID == threadID { startNewChat() }
            refreshThreads()
            refreshArchivedThreads()

        case "thread/unarchived":
            guard let threadID = params["threadId"] as? String else { return }
            archivedThreads.removeAll { $0.id == threadID }
            refreshThreads()

        case "externalAgentConfig/import/progress":
            externalAgentImportMessage = "官方配置导入正在进行…"

        case "externalAgentConfig/import/completed":
            let importID = (params["importId"] as? String) ?? ""
            externalAgentImportMessage = importID.isEmpty
                ? "官方配置导入已完成"
                : "官方配置导入已完成（任务：\(importID)）"
            refreshConfig()
            refreshCapabilities()
            refreshHooks()
            refreshModelProviders()

        case "app/list/updated":
            refreshCapabilities()

        case "hook/started", "hook/completed":
            guard let threadID = params["threadId"] as? String,
                  let run = params["run"] as? [String: Any],
                  let runID = run["id"] as? String, !runID.isEmpty else { return }
            upsertSyntheticTranscriptItem(
                threadID: threadID,
                id: "hook-\(runID)",
                type: "hookRun",
                fields: [
                    "run": run,
                    "turnId": params["turnId"] ?? NSNull(),
                ],
                streaming: method == "hook/started"
            )

        case "autoApprovalReview/strictReviewRequired":
            if let threadID = params["threadId"] as? String {
                appendTranscriptNotice(
                    threadID: threadID,
                    level: "warning",
                    message: "当前请求需要额外安全审查，部分工具调用可能需要更长时间。"
                )
            }

        case "guardianWarning":
            if let threadID = params["threadId"] as? String,
               let message = params["message"] as? String, !message.isEmpty {
                appendTranscriptNotice(threadID: threadID, level: "warning", message: message)
            }

        case "model/rerouted":
            if let threadID = params["threadId"] as? String,
               threadID == selectedThreadID,
               let toModel = params["toModel"] as? String,
               !toModel.isEmpty {
                infoMessage = "服务端已将会话模型切换到：\(toModel)"
            }

        case "thread/name/updated":
            let updatedThreadID = params["threadId"] as? String
            refreshThreads { [weak self] in
                guard let self, let updatedThreadID, !updatedThreadID.isEmpty else { return }
                self.ensureSessionIdentity(threadID: updatedThreadID)
            }

        case "thread/project/updated", "project/changed":
            refreshThreads()

        case "skills/changed":
            refreshCapabilities()

        case "mcpServer/oauthLogin/completed":
            refreshCapabilities()
            let name = (params["name"] as? String) ?? "MCP Server"
            if (params["success"] as? Bool) == true {
                infoMessage = "\(name) 已完成 OAuth 登录"
            } else {
                capabilitiesError = "\(name) OAuth 登录失败：\((params["error"] as? String) ?? "未知错误")"
            }

        case "error":
            let message = ((params["error"] as? [String: Any])?["message"] as? String)
                ?? (params["message"] as? String)
            if let message, !message.isEmpty {
                errorMessage = message
            }
            if let threadID = params["threadId"] as? String {
                updateRuntime(threadID) { runtime in
                    runtime.lastError = message ?? ""
                    if !runtime.isRunning {
                        runtime.statusText = "执行失败"
                        runtime.terminalStatus = "failed"
                    }
                }
                if (params["willRetry"] as? Bool) != true,
                   let message, !message.isEmpty {
                    let turnID = (params["turnId"] as? String) ?? ""
                    appendTranscriptNotice(
                        threadID: threadID,
                        id: turnID.isEmpty ? UUID().uuidString.lowercased() : "turn-error-\(turnID)",
                        level: "error",
                        message: message
                    )
                }
            }

        case "warning":
            let warning = ((params["warning"] as? [String: Any])?["message"] as? String)
                ?? (params["message"] as? String)
            if let warning, !warning.isEmpty {
                infoMessage = warning
                if let threadID = params["threadId"] as? String {
                    appendTranscriptNotice(threadID: threadID, level: "warning", message: warning)
                }
            }

        default:
            break
        }
    }

    private func handleServerRequest(_ rpcID: Any, _ method: String, _ params: [String: Any]) {
        switch method {
        case "account/chatgptAuthTokens/refresh":
            authManager.refreshIfNeeded(force: true) { [weak self] result in
                guard let self else { return }
                switch result {
                case .failure(let error):
                    let invalidated = self.isSessionInvalidated(error)
                    self.client.respondError(
                        id: rpcID,
                        code: -32001,
                        message: "刷新 ChatGPT 套餐令牌失败：\(error.localizedDescription)"
                    )
                    if invalidated {
                        DispatchQueue.main.async { [weak self] in
                            self?.handleSessionInvalidated()
                        }
                    }
                case .success(let optionalConnection):
                    guard let connection = optionalConnection,
                          let accountID = connection.chatgptAccountId,
                          !accountID.isEmpty else {
                        self.client.respondError(id: rpcID, code: -32001, message: "ChatGPT 登录信息缺少账号标识")
                        return
                    }
                    self.activeAccessToken = connection.accessToken
                    self.activeChatGPTAccountID = accountID
                    var payload: [String: Any] = [
                        "accessToken": connection.accessToken,
                        "chatgptAccountId": accountID,
                    ]
                    if let planType = connection.chatgptPlanType, !planType.isEmpty {
                        payload["chatgptPlanType"] = planType
                    } else {
                        payload["chatgptPlanType"] = NSNull()
                    }
                    self.client.respond(id: rpcID, result: payload)
                }
            }

        case "item/commandExecution/requestApproval":
            var lines: [String] = []
            if let command = params["command"] as? String, !command.isEmpty {
                lines.append("命令：\n\(command)")
            }
            if let cwd = params["cwd"] as? String, !cwd.isEmpty {
                lines.append("工作目录：\n\(cwd)")
            }
            if let reason = params["reason"] as? String, !reason.isEmpty {
                lines.append("原因：\n\(reason)")
            }
            if lines.isEmpty { lines.append("服务端请求执行一条命令。") }
            approvalPrompt = ApprovalPrompt(
                rpcID: rpcID,
                title: "命令执行授权",
                details: lines.joined(separator: "\n\n"),
                acceptResult: ["decision": "accept"],
                declineResult: ["decision": "decline"]
            )

        case "item/fileChange/requestApproval":
            var lines: [String] = ["服务端请求修改文件。"]
            if let reason = params["reason"] as? String, !reason.isEmpty {
                lines.append("原因：\n\(reason)")
            }
            if let grantRoot = params["grantRoot"] as? String, !grantRoot.isEmpty {
                lines.append("授权目录：\n\(grantRoot)")
            }
            approvalPrompt = ApprovalPrompt(
                rpcID: rpcID,
                title: "文件修改授权",
                details: lines.joined(separator: "\n\n"),
                acceptResult: ["decision": "accept"],
                declineResult: ["decision": "decline"]
            )

        case "item/permissions/requestApproval":
            var lines: [String] = ["服务端请求临时扩大当前回合的权限。"]
            if let cwd = params["cwd"] as? String, !cwd.isEmpty {
                lines.append("工作目录：\n\(cwd)")
            }
            if let reason = params["reason"] as? String, !reason.isEmpty {
                lines.append("原因：\n\(reason)")
            }
            if let permissions = params["permissions"] as? [String: Any] {
                if let fileSystem = permissions["fileSystem"] as? [String: Any] {
                    let read = fileSystem["read"] as? [String] ?? []
                    let write = fileSystem["write"] as? [String] ?? []
                    if !read.isEmpty { lines.append("额外读取路径：\n\(read.joined(separator: "\n"))") }
                    if !write.isEmpty { lines.append("额外写入路径：\n\(write.joined(separator: "\n"))") }
                }
                if let network = permissions["network"] as? [String: Any],
                   let enabled = network["enabled"] as? Bool, enabled {
                    lines.append("额外网络权限：\n允许当前回合访问网络")
                }
            }
            let requestedPermissions = params["permissions"] as? [String: Any] ?? [:]
            approvalPrompt = ApprovalPrompt(
                rpcID: rpcID,
                title: "额外权限授权",
                details: lines.joined(separator: "\n\n"),
                acceptResult: ["permissions": requestedPermissions, "scope": "turn"],
                declineResult: ["permissions": [String: Any](), "scope": "turn"]
            )

        case "execCommandApproval":
            let command = (params["command"] as? [String])?.joined(separator: " ") ?? "未知命令"
            approvalPrompt = ApprovalPrompt(
                rpcID: rpcID,
                title: "命令执行授权",
                details: "命令：\n\(command)",
                acceptResult: ["decision": "approved"],
                declineResult: ["decision": ["denied": ["rejection": "用户拒绝执行该命令"]]]
            )

        case "applyPatchApproval":
            approvalPrompt = ApprovalPrompt(
                rpcID: rpcID,
                title: "文件修改授权",
                details: "服务端请求应用文件补丁。",
                acceptResult: ["decision": "approved"],
                declineResult: ["decision": ["denied": ["rejection": "用户拒绝应用该文件补丁"]]]
            )

        default:
            client.respondError(
                id: rpcID,
                code: -32601,
                message: "ChatGPT Plus Native 暂不支持该服务器请求: \(method)"
            )
            infoMessage = "已拒绝暂不支持的请求：\(method)"
        }
    }
}
