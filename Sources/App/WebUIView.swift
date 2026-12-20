import AppKit
import Combine
import WebKit

@MainActor
final class WebUIBridge: NSObject, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {
    private weak var model: AppModel?
    private weak var webView: WKWebView?
    private var cancellables = Set<AnyCancellable>()
    private let dictation = DictationController()
    private let visualizationStore: InlineVisualizationStore
    private let previewSchemeHandler: LocalPreviewSchemeHandler
    private let nativeRouteClient = ChatGPTNativeRouteClient()
    private var loaded = false
    private var lastStateJSON = ""
    private var pendingStatePush: DispatchWorkItem?
    private var lastStatePushUptime: TimeInterval = 0
    private var lastTranscriptFingerprint: Int?
    private var lastMessagesFingerprint: Int?
    private var lastStateThreadID: String?
    var onOpenNativeRoute: ((ChatGPTRoute) -> Void)?
    var onHideNativeRoute: (() -> Void)?
    var onSyncNativeRouteInset: ((CGFloat) -> Void)?

    init(
        model: AppModel,
        webView: WKWebView,
        previewSchemeHandler: LocalPreviewSchemeHandler
    ) {
        self.model = model
        self.webView = webView
        self.visualizationStore = InlineVisualizationStore(codexHome: model.codexHome)
        self.previewSchemeHandler = previewSchemeHandler
        previewSchemeHandler.updateAllowedRoots(model.previewAllowedRoots)
        super.init()
        self.nativeRouteClient.credentialsProvider = { [weak model] in
            guard let auth = model?.currentWebAuthorization() else { return nil }
            return (auth.accessToken, auth.accountID)
        }
        model.onFetchWebAccountProfile = { [weak self] accountID, completion in
            guard let self else { return }
            self.fetchWebAccountProfile(accountID: accountID, completion: completion)
        }
        model.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async {
                self?.previewSchemeHandler.updateAllowedRoots(model.previewAllowedRoots)
                self?.scheduleStatePush()
            }
        }
        .store(in: &cancellables)
        model.onVoiceAudioChunk = { [weak self] chunk in
            self?.pushVoiceAudio(chunk)
        }
        dictation.onUpdate = { [weak self] update in
            self?.pushDictation(update)
        }
        model.refreshAccountProfileAfterBridgeReady()
    }

    nonisolated func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        let body = message.body
        DispatchQueue.main.async { [weak self] in
            self?.handleMessage(body)
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DispatchQueue.main.async { [weak self] in
            self?.loaded = true
            self?.pushState()
        }
    }

    nonisolated func webView(
        _ webView: WKWebView,
        requestMediaCapturePermissionFor origin: WKSecurityOrigin,
        initiatedByFrame frame: WKFrameInfo,
        type: WKMediaCaptureType,
        decisionHandler: @escaping (WKPermissionDecision) -> Void
    ) {
        let isLocal = origin.host.isEmpty || origin.host == "localhost" || origin.host == "127.0.0.1"
        decisionHandler(isLocal ? .grant : .deny)
    }

    private func handleMessage(_ body: Any) {
        guard let dictionary = body as? [String: Any],
              let action = dictionary["action"] as? String,
              let model else {
            return
        }
        let payload = dictionary["payload"] as? [String: Any] ?? [:]
        let findThread: (String) -> CodexThreadSummary? = { id in
            model.threads.first(where: { $0.id == id })
                ?? model.archivedThreads.first(where: { $0.id == id })
                ?? model.threadSearchResults.first(where: { $0.thread.id == id })?.thread
                ?? (model.selectedThread?.id == id ? model.selectedThread : nil)
        }

        switch action {
        case "ready":
            loaded = true
            pushState()
        case "signIn":
            model.signIn()
        case "addAccount":
            model.addAccount()
        case "switchAccount":
            model.switchAccount(id: (payload["accountId"] as? String) ?? "")
        case "refreshAccounts":
            model.refreshAccountList()
        case "reauthorize":
            model.reauthorizeChatGPTPlan()
        case "cancelSignIn":
            model.cancelSignIn()
        case "signOut":
            model.signOut()
        case "refreshThreads":
            model.refreshThreads()
        case "searchThreads":
            model.searchThreads((payload["term"] as? String) ?? "")
        case "refreshArchivedThreads":
            model.refreshArchivedThreads()
        case "unarchiveThread":
            if let id = payload["threadId"] as? String,
               let thread = model.archivedThreads.first(where: { $0.id == id }) {
                model.setThreadArchived(thread, archived: false)
            }
        case "archiveThread":
            if let id = payload["threadId"] as? String,
               let thread = model.threads.first(where: { $0.id == id }) ?? model.selectedThread {
                model.setThreadArchived(thread, archived: true)
            }
        case "renameThread":
            if let id = payload["threadId"] as? String,
               let thread = findThread(id) {
                model.renameThread(thread, name: (payload["name"] as? String) ?? "") { [weak self] error in
                    self?.pushActionResult(action: action, error: error)
                }
            }
        case "forkThread":
            if let id = payload["threadId"] as? String,
               let thread = findThread(id) {
                model.forkThread(thread) { [weak self] error in
                    self?.pushActionResult(action: action, error: error)
                }
            }
        case "deleteThreadConfirmed":
            if let id = payload["threadId"] as? String,
               let thread = findThread(id) {
                model.deleteThread(thread) { [weak self] error in
                    self?.pushActionResult(action: action, error: error)
                }
            }
        case "startReview":
            if let target = payload["target"] as? [String: Any], !target.isEmpty {
                model.startCodeReview(
                    target: target,
                    label: (payload["label"] as? String) ?? "代码审查"
                )
            }
        case "refreshModelProviders":
            model.refreshModelProviders()
        case "setDefaultModelProvider":
            if let id = payload["providerId"] as? String,
               let provider = model.modelProviders.first(where: { $0.id == id }) {
                model.setDefaultModelProvider(provider)
            }
        case "detectExternalAgentConfig":
            model.detectExternalAgentConfig()
        case "importExternalAgentConfig":
            let indices = (payload["indices"] as? [Any] ?? []).compactMap { ($0 as? NSNumber)?.intValue }
            model.importExternalAgentConfig(indices: indices)
        case "refreshGitStatus":
            model.refreshGitStatus()
        case "openVisualization":
            let threadID = (payload["threadId"] as? String) ?? model.selectedThreadID ?? ""
            let file = (payload["file"] as? String) ?? ""
            guard !threadID.isEmpty, !file.isEmpty else {
                pushVisualizationOpened(
                    file: file,
                    result: .failure(SIWCError("可视化请求缺少会话或文件名"))
                )
                return
            }
            let store = visualizationStore
            DispatchQueue.global(qos: .userInitiated).async {
                let result: Result<InlineVisualizationDocument, Error>
                do {
                    result = .success(try store.resolve(threadID: threadID, file: file))
                } catch {
                    result = .failure(error)
                }
                DispatchQueue.main.async { [weak self] in
                    self?.pushVisualizationOpened(file: file, result: result)
                }
            }
        case "openPreview":
            let path = (payload["path"] as? String) ?? ""
            let root = payload["root"] as? String
            guard !path.isEmpty else {
                pushPreviewOpened(path: path, result: .failure(SIWCError("预览请求缺少文件路径", code: "preview_path_missing")))
                return
            }
            model.prepareLocalPreview(path: path, root: root) { [weak self] result in
                self?.pushPreviewOpened(path: path, result: result)
            }
        case "revealPath":
            guard let rawPath = payload["path"] as? String, !rawPath.isEmpty else { break }
            let root = payload["root"] as? String ?? ""
            let resolved: String
            if rawPath.hasPrefix("/") {
                resolved = URL(fileURLWithPath: rawPath).standardizedFileURL.path
            } else if !root.isEmpty {
                resolved = URL(fileURLWithPath: root, isDirectory: true)
                    .appendingPathComponent(rawPath).standardizedFileURL.path
            } else {
                resolved = URL(fileURLWithPath: rawPath).standardizedFileURL.path
            }
            NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: resolved)])
        case "copyPath":
            if let rawPath = payload["path"] as? String, !rawPath.isEmpty {
                let root = payload["root"] as? String ?? ""
                let resolved = rawPath.hasPrefix("/")
                    ? URL(fileURLWithPath: rawPath).standardizedFileURL.path
                    : URL(fileURLWithPath: root, isDirectory: true)
                        .appendingPathComponent(rawPath).standardizedFileURL.path
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(resolved, forType: .string)
                toastInfo("已复制路径")
            }
        case "refreshConversationSummary":
            let threadID = (payload["threadId"] as? String) ?? model.selectedThreadID ?? ""
            model.refreshConversationSummary(threadID: threadID)
        case "searchMentionFiles":
            model.searchMentionFiles(query: (payload["query"] as? String) ?? "")
        case "newChat":
            model.startNewChat()
        case "refreshProjects":
            model.refreshProjects()
        case "createProject":
            model.chooseProjectFolders { [weak self] paths in
                self?.pushProjectFolders(paths)
            }
        case "chooseProjectFolders":
            model.chooseProjectFolders { [weak self] paths in
                self?.pushProjectFolders(paths)
            }
        case "chooseAttachments":
            model.chooseAttachments { [weak self] attachments in
                self?.pushAttachments(attachments)
            }
        case "savePastedAttachment":
            savePastedAttachment(payload)
        case "createProjectWithData":
            let name = (payload["name"] as? String) ?? ""
            let roots = (payload["roots"] as? [String]) ?? []
            model.createProject(name: name, roots: roots) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "updateProjectWithData":
            let projectID = (payload["projectId"] as? String) ?? ""
            let name = (payload["name"] as? String) ?? ""
            let roots = (payload["roots"] as? [String]) ?? []
            model.updateProject(projectID: projectID, name: name, roots: roots) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "selectProject":
            if let id = payload["projectId"] as? String,
               let project = model.projects.first(where: { $0.id == id }) {
                model.selectProject(project)
            }
        case "clearSelectedProject":
            model.clearSelectedProject()
        case "deleteProjectConfirmed":
            let projectID = (payload["projectId"] as? String) ?? ""
            model.deleteProjectConfirmed(projectID: projectID) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "toggleProjectPinned":
            let projectID = (payload["projectId"] as? String) ?? ""
            model.toggleProjectPinned(projectID: projectID)
        case "setPrimaryRoot":
            if let id = payload["projectId"] as? String,
               let path = payload["path"] as? String,
               let project = model.projects.first(where: { $0.id == id }) {
                model.setPrimaryRoot(project: project, path: path)
            }
        case "selectThread":
            if let id = payload["threadId"] as? String,
               let thread = model.threads.first(where: { $0.id == id })
                    ?? model.threadSearchResults.first(where: { $0.thread.id == id })?.thread {
                model.selectThread(thread)
            }
        case "markThreadUnread":
            if let id = payload["threadId"] as? String { model.markThreadUnread(id) }
        case "markThreadRead":
            if let id = payload["threadId"] as? String { model.markThreadRead(id) }
        case "clearAllUnreads":
            model.markAllThreadsRead()
        case "createThread":
            model.createThread()
        case "createThreadInProject":
            if let id = payload["projectId"] as? String,
               let project = model.projects.first(where: { $0.id == id }) {
                model.createThread(in: project)
            }
        case "sendPrompt":
            if let text = payload["text"] as? String {
                let attachments = (payload["attachments"] as? [String]) ?? []
                model.sendPromptFromComposer(text, attachments: attachments)
            }
        case "selectModel":
            if let slug = payload["slug"] as? String {
                model.selectModel(slug)
            }
        case "selectReasoningEffort":
            if let effort = payload["effort"] as? String {
                model.selectReasoningEffort(effort)
            }
        case "selectServiceTier":
            if let tier = payload["tier"] as? String {
                model.selectServiceTier(tier)
            }
        case "selectDefaultModel":
            model.selectDefaultModel()
        case "selectPermission":
            if let raw = payload["mode"] as? String,
               let mode = CodexPermissionMode(rawValue: raw) {
                model.selectPermissionMode(mode)
            }
        case "refreshRateLimits":
            model.refreshRateLimits()
        case "refreshConfig":
            model.refreshConfig()
        case "oauthBridgeRefresh":
            model.oauthBridgeManager.refreshAll()
        case "oauthBridgeSaveService":
            model.oauthBridgeManager.saveService(payload: payload) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "oauthBridgeDeleteService":
            let serviceID = (payload["serviceId"] as? String) ?? ""
            model.oauthBridgeManager.deleteService(serviceID: serviceID) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "oauthBridgeStartService":
            let serviceID = (payload["serviceId"] as? String) ?? ""
            model.oauthBridgeManager.startService(serviceID: serviceID) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "oauthBridgeStopService":
            let serviceID = (payload["serviceId"] as? String) ?? ""
            model.oauthBridgeManager.stopService(serviceID: serviceID) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "oauthBridgeRestartService":
            let serviceID = (payload["serviceId"] as? String) ?? ""
            model.oauthBridgeManager.restartService(serviceID: serviceID) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "oauthBridgeRefreshModels":
            let serviceID = (payload["serviceId"] as? String) ?? ""
            model.refreshModels()
            model.oauthBridgeManager.refreshModels(serviceID: serviceID) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "oauthBridgeRefreshOAuth":
            let serviceID = (payload["serviceId"] as? String) ?? ""
            model.oauthBridgeManager.refreshOAuthSession(serviceID: serviceID) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "oauthBridgeSyncProvider":
            let serviceID = (payload["serviceId"] as? String) ?? ""
            model.oauthBridgeManager.syncProviderForService(serviceID: serviceID) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "oauthBridgeSwitchProvider":
            let providerID = (payload["providerId"] as? String) ?? ""
            let forceRestart = (payload["forceRestart"] as? Bool) ?? false
            model.oauthBridgeManager.switchCCSwitchProvider(to: providerID, forceRestart: forceRestart) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "oauthBridgeLoadLogs":
            let serviceID = (payload["serviceId"] as? String) ?? ""
            let stream = (payload["stream"] as? String) ?? "stdout"
            model.oauthBridgeManager.loadLogs(serviceID: serviceID, stream: stream)
        case "oauthBridgeClearLogs":
            model.oauthBridgeManager.clearLogs()
        case "oauthBridgeReauthorize":
            model.reauthorizeChatGPTPlan()
        case "oauthBridgeOpenCCSwitch":
            openCCSwitchApp()
        case "saveGlobalInstructions":
            let text = (payload["text"] as? String) ?? ""
            model.saveGlobalInstructions(text) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "chooseDefaultWorkingDirectory":
            model.chooseDefaultWorkingDirectory { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "setPreventSleep":
            model.setPreventSleepWhileRunning((payload["enabled"] as? Bool) ?? false)
        case "setTaskCompletionNotifications":
            model.setTaskCompletionNotificationsEnabled((payload["enabled"] as? Bool) ?? false)
        case "interruptTurn":
            let threadID = (payload["threadId"] as? String) ?? model.selectedThreadID ?? ""
            if !threadID.isEmpty { model.interruptTurn(threadID: threadID) }
        case "compactThread":
            let threadID = (payload["threadId"] as? String) ?? model.selectedThreadID ?? ""
            if !threadID.isEmpty { model.compactThread(threadID: threadID) }
        case "removeQueuedMessage":
            let threadID = (payload["threadId"] as? String) ?? model.selectedThreadID ?? ""
            let queuedID = (payload["queuedId"] as? String) ?? ""
            if !threadID.isEmpty { model.removeQueuedMessage(threadID: threadID, queuedID: queuedID) }
        case "startQueuedMessage":
            let threadID = (payload["threadId"] as? String) ?? model.selectedThreadID ?? ""
            let queuedID = (payload["queuedId"] as? String) ?? ""
            if !threadID.isEmpty { model.startQueuedMessage(threadID: threadID, queuedID: queuedID) }
        case "startVoice":
            model.startVoiceSession()
        case "stopVoice":
            model.stopVoiceSession()
        case "realtimeAppendAudio":
            let data = (payload["data"] as? String) ?? ""
            let sampleRate = (payload["sampleRate"] as? NSNumber)?.intValue ?? 24_000
            let channels = (payload["numChannels"] as? NSNumber)?.intValue ?? 1
            let samples = (payload["samplesPerChannel"] as? NSNumber)?.intValue
            model.appendRealtimeAudio(
                data: data,
                sampleRate: sampleRate,
                numChannels: channels,
                samplesPerChannel: samples
            )
        case "refreshVoiceSettings":
            model.refreshVoiceSettings()
        case "startDictation":
            dictation.start { [weak self] error in
                if let error {
                    self?.pushDictation(.init(
                        text: "",
                        isFinal: true,
                        error: error.localizedDescription,
                        isActive: false
                    ))
                }
            }
        case "stopDictation":
            dictation.stop()
        case "selectVoice":
            if let voice = payload["voice"] as? String {
                model.selectVoice(voice)
            }
        case "refreshModels":
            model.refreshModels()
        case "dismissError":
            model.dismissError()
        case "dismissInfo":
            model.dismissInfo()
        case "resolveApproval":
            let accept = (payload["accept"] as? Bool) ?? false
            model.resolveApproval(accept: accept)
        case "showCapabilities":
            model.showCapabilities()
        case "closeCapabilities":
            model.isCapabilitiesPresented = false
        case "refreshCapabilities":
            model.refreshCapabilities()
        case "toggleSkill":
            if let name = payload["name"] as? String,
               let skill = model.skills.first(where: { $0.name == name }) {
                model.toggleSkill(skill)
            }
        case "reconcilePlugins":
            model.reconcilePlugins()
        case "togglePlugin":
            if let id = payload["pluginId"] as? String,
               let plugin = model.plugins.first(where: { $0.id == id || $0.pluginID == id }) {
                model.togglePlugin(plugin)
            }
        case "uninstallPlugin":
            if let id = payload["pluginId"] as? String,
               let plugin = model.plugins.first(where: { $0.id == id || $0.pluginID == id }) {
                model.uninstallPlugin(plugin)
            }
        case "toggleApp":
            if let id = payload["appId"] as? String,
               let app = model.apps.first(where: { $0.id == id }) {
                model.toggleApp(app)
            }
        case "refreshHooks":
            model.refreshHooks()
        case "toggleHook":
            if let id = payload["hookId"] as? String,
               let hook = model.hooks.first(where: { $0.id == id }) {
                model.toggleHook(hook)
            }
        case "openDot":
            model.loadDot()
        case "refreshDot":
            model.loadDot()
        case "closeDot":
            model.closeDot()
        case "sendDotMessage":
            model.sendDotMessage((payload["text"] as? String) ?? "")
        case "installPlugin":
            let name = (payload["name"] as? String) ?? ""
            let marketplacePath = payload["marketplacePath"] as? String
            let remoteMarketplaceName = payload["remoteMarketplaceName"] as? String
            model.installPlugin(
                name: name,
                marketplacePath: marketplacePath,
                remoteMarketplaceName: remoteMarketplaceName
            ) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "addMarketplace":
            let source = (payload["source"] as? String) ?? ""
            model.addMarketplace(source: source) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "reloadMCP":
            model.reloadMCPServers { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "mcpOAuthLogin":
            model.startMCPOAuth(name: (payload["name"] as? String) ?? "")
        case "addMCP":
            let name = (payload["name"] as? String) ?? ""
            let command = (payload["command"] as? String) ?? ""
            let arguments = (payload["arguments"] as? [String]) ?? []
            let environment = (payload["environment"] as? [String: String]) ?? [:]
            let url = (payload["url"] as? String) ?? ""
            model.addMCPServer(
                name: name,
                command: command,
                arguments: arguments,
                environment: environment,
                url: url
            ) { [weak self] error in
                self?.pushActionResult(action: action, error: error)
            }
        case "openSkillsDirectory":
            model.openSkillsDirectory()
        case "openPluginsDirectory":
            model.openPluginsDirectory()
        case "openMCPConfigFile":
            model.openMCPConfigFile()
        case "openPath":
            if let path = payload["path"] as? String, !path.isEmpty {
                NSWorkspace.shared.open(URL(fileURLWithPath: path))
            }
        case "openChatGPTPage":
            if let key = payload["page"] as? String, let route = ChatGPTRoute(rawValue: key) {
                onOpenNativeRoute?(route)
            }
        case "openChatGPTWebSession":
            onOpenNativeRoute?(.webLogin)
        case "openNativeRoute":
            if let key = payload["page"] as? String, let route = ChatGPTRoute(rawValue: key) {
                onOpenNativeRoute?(route)
            }
        case "hideNativeRoute":
            onHideNativeRoute?()
        case "syncNativeRouteInset":
            if let width = payload["width"] as? NSNumber {
                onSyncNativeRouteInset?(CGFloat(truncating: width))
            }
        case "notifyNativeRouteClosed":
            webView?.evaluateJavaScript("window.__nativeRouteClosed && window.__nativeRouteClosed();", completionHandler: nil)
        case "nativeWebFetch":
            let requestID = (payload["requestId"] as? String) ?? UUID().uuidString
            let path = (payload["path"] as? String) ?? ""
            let method = (payload["method"] as? String) ?? "GET"
            nativeRouteClient.fetch(id: requestID, path: path, method: method, body: payload["body"]) { [weak self] result in
                self?.pushNativeWebFetchResult(requestID: requestID, result: result)
            }
        case "openExternalURL":
            if let raw = payload["url"] as? String,
               let url = URL(string: raw),
               let scheme = url.scheme?.lowercased(),
               ["http", "https", "mailto"].contains(scheme) {
                NSWorkspace.shared.open(url)
            }
        case "copyText":
            if let text = payload["text"] as? String {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(text, forType: .string)
            }
        default:
            break
        }
    }

    private func pushNativeWebFetchResult(
        requestID: String,
        result: Result<[String: Any], Error>
    ) {
        guard loaded, let webView else { return }
        let object: [String: Any]
        switch result {
        case .success(let dictionary):
            object = [
                "requestId": requestID,
                "ok": true,
                "status": dictionary["status"] ?? 200,
                "body": dictionary["body"] ?? NSNull(),
            ]
        case .failure(let error):
            object = [
                "requestId": requestID,
                "ok": false,
                "status": 0,
                "error": error.localizedDescription,
            ]
        }
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: []),
              let json = String(data: data, encoding: .utf8),
              let literal = jsonStringLiteral(json) else { return }
        webView.evaluateJavaScript("window.__nativeWebFetchResult && window.__nativeWebFetchResult(JSON.parse(\(literal)));", completionHandler: nil)
    }

    private func fetchWebAccountProfile(
        accountID: String,
        completion: @escaping (Result<SIWCAccountProfile, Error>) -> Void
    ) {
        guard let model,
              model.accounts.first(where: { $0.isActive })?.id == accountID else {
            completion(.failure(SIWCError("仅支持刷新当前活跃账号的头像资料", code: "profile_account_mismatch")))
            return
        }
        let profileRequestID = "account-profile-\(UUID().uuidString)"
        nativeRouteClient.fetch(id: profileRequestID, path: "/backend-api/me", method: "GET") { [weak self] result in
            if case .success(let payload) = result,
               let profile = self?.accountProfileFromWebPayload(payload) {
                completion(.success(profile))
                return
            }
            let sessionRequestID = "account-session-\(UUID().uuidString)"
            self?.nativeRouteClient.fetch(id: sessionRequestID, path: "/api/auth/session", method: "GET") { [weak self] sessionResult in
                switch sessionResult {
                case .success(let payload):
                    if let profile = self?.accountProfileFromWebPayload(payload) {
                        completion(.success(profile))
                    } else {
                        completion(.failure(SIWCError("ChatGPT 网页会话未返回账号头像资料", code: "profile_unavailable")))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }

    private func accountProfileFromWebPayload(_ payload: [String: Any]) -> SIWCAccountProfile? {
        let body = (payload["body"] as? [String: Any]) ?? payload
        let profile = (body["user"] as? [String: Any]) ?? body
        let userID = ((profile["id"] as? String) ?? (profile["user_id"] as? String) ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let rawPicture = (profile["picture"] as? String)
            ?? (profile["avatar_url"] as? String)
            ?? ""
        let picture = rawPicture.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !userID.isEmpty || !picture.isEmpty else { return nil }
        return SIWCAccountProfile(
            id: String(userID.prefix(256)),
            picture: picture.isEmpty ? nil : String(picture.prefix(2048)),
            updatedAt: Date()
        )
    }

    private func scheduleStatePush() {
        guard loaded else { return }
        let elapsed = ProcessInfo.processInfo.systemUptime - lastStatePushUptime
        if elapsed >= 0.065 {
            DispatchQueue.main.async { [weak self] in
                self?.pushState()
            }
            return
        }
        guard pendingStatePush == nil else { return }
        let delay = max(0.008, 0.065 - elapsed)
        let work = DispatchWorkItem { [weak self] in
            self?.pendingStatePush = nil
            self?.pushState()
        }
        pendingStatePush = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func pushState() {
        guard loaded, let model, let webView else { return }
        pendingStatePush?.cancel()
        pendingStatePush = nil
        lastStatePushUptime = ProcessInfo.processInfo.systemUptime
        var snapshot = snapshot(for: model)
        let threadChanged = lastStateThreadID != model.selectedThreadID
        let transcriptFingerprint = fingerprintTranscript(model.transcriptItems)
        if !threadChanged, transcriptFingerprint == lastTranscriptFingerprint {
            snapshot.removeValue(forKey: "transcript")
        } else {
            lastTranscriptFingerprint = transcriptFingerprint
        }
        let messagesFingerprint = fingerprintMessages(model.messages)
        if !threadChanged, messagesFingerprint == lastMessagesFingerprint {
            snapshot.removeValue(forKey: "messages")
        } else {
            lastMessagesFingerprint = messagesFingerprint
        }
        lastStateThreadID = model.selectedThreadID
        guard JSONSerialization.isValidJSONObject(snapshot),
              let data = try? JSONSerialization.data(withJSONObject: snapshot, options: []),
              let json = String(data: data, encoding: .utf8) else {
            return
        }
        guard json != lastStateJSON else { return }
        lastStateJSON = json
        guard let literal = jsonStringLiteral(json) else { return }
        webView.evaluateJavaScript("window.__nativeUpdateState(JSON.parse(\(literal)));", completionHandler: nil)
    }

    private func fingerprintTranscript(_ items: [[String: Any]]) -> Int {
        var hasher = Hasher()
        hasher.combine(items.count)
        for item in items {
            hasher.combine(item["id"] as? String)
            hasher.combine(item["type"] as? String)
            hasher.combine(item["phase"] as? String)
            hasher.combine(item["status"] as? String)
            hasher.combine(item["_turnStatus"] as? String)
            hasher.combine(item["_lifecycle"] as? String)
            hasher.combine(item["_streaming"] as? Bool)
            hasher.combine(item["text"] as? String)
            hasher.combine(item["command"] as? String)
            hasher.combine(item["aggregatedOutput"] as? String)
            hasher.combine(item["_output"] as? String)
            hasher.combine((item["summary"] as? [String])?.joined(separator: "\n"))
            hasher.combine((item["content"] as? [String])?.joined(separator: "\n"))
            hasher.combine((item["changes"] as? [[String: Any]])?.count)
            hasher.combine(item["exitCode"] as? Int)
            hasher.combine(item["_turnStartedAtMs"] as? Int)
            hasher.combine(item["_turnCompletedAtMs"] as? Int)
        }
        return hasher.finalize()
    }

    private func fingerprintMessages(_ items: [ChatMessage]) -> Int {
        var hasher = Hasher()
        hasher.combine(items.count)
        for item in items {
            hasher.combine(item.id)
            hasher.combine(item.role.rawValue)
            hasher.combine(item.text)
            hasher.combine(item.isStreaming)
        }
        return hasher.finalize()
    }

    private func savePastedAttachment(_ payload: [String: Any]) {
        guard let rawBase64 = payload["dataBase64"] as? String, !rawBase64.isEmpty else {
            toastInfo("粘贴图片失败：剪贴板没有可保存的图片数据")
            return
        }
        let mimeType = String((payload["mimeType"] as? String) ?? "image/png").lowercased()
        let extensionByMIME: [String: String] = [
            "image/png": "png",
            "image/jpeg": "jpg",
            "image/jpg": "jpg",
            "image/gif": "gif",
            "image/webp": "webp",
            "image/tiff": "tiff",
            "image/heic": "heic",
        ]
        guard let fileExtension = extensionByMIME[mimeType] else {
            toastInfo("粘贴图片失败：暂不支持 \(mimeType)")
            return
        }
        let cleaned = rawBase64.replacingOccurrences(of: "data:image/", with: "")
            .components(separatedBy: "base64,").last ?? rawBase64
        let normalized = cleaned.replacingOccurrences(of: "\n", with: "")
            .replacingOccurrences(of: "\r", with: "")
        guard let data = Data(base64Encoded: normalized, options: [.ignoreUnknownCharacters]) else {
            toastInfo("粘贴图片失败：图片编码无效")
            return
        }
        guard data.count > 0, data.count <= 25 * 1024 * 1024 else {
            toastInfo("粘贴图片失败：图片不能超过 25 MB")
            return
        }

        let directory = SIWCAppPaths.supportDirectory
            .appendingPathComponent("pasted-attachments", isDirectory: true)
        do {
            try FileManager.default.createDirectory(
                at: directory,
                withIntermediateDirectories: true,
                attributes: [.posixPermissions: 0o700]
            )
            let identifier = UUID().uuidString.lowercased()
            let fileURL = directory.appendingPathComponent("\(identifier).\(fileExtension)")
            try data.write(to: fileURL, options: .atomic)
            let originalName = String((payload["name"] as? String) ?? "截图").trimmingCharacters(in: .whitespacesAndNewlines)
            let name = "\(originalName.isEmpty ? "截图" : originalName).\(fileExtension)"
            pushAttachments([
                CodexAttachmentInfo(path: fileURL.path, name: name, kind: "image")
            ])
        } catch {
            toastInfo("粘贴图片失败：\(error.localizedDescription)")
        }
    }

    private func pushActionResult(action: String, error: Error?) {
        guard loaded, let webView else { return }
        let object: [String: Any] = [
            "action": action,
            "ok": error == nil,
            "error": error?.localizedDescription ?? "",
        ]
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: []),
              let json = String(data: data, encoding: .utf8),
              let literal = jsonStringLiteral(json) else {
            return
        }
        webView.evaluateJavaScript("window.__nativeActionResult(JSON.parse(\(literal)));", completionHandler: nil)
    }

    private func pushProjectFolders(_ paths: [String]) {
        guard loaded, let webView, JSONSerialization.isValidJSONObject(paths),
              let data = try? JSONSerialization.data(withJSONObject: paths, options: []),
              let json = String(data: data, encoding: .utf8),
              let literal = jsonStringLiteral(json) else {
            return
        }
        webView.evaluateJavaScript("window.__nativeProjectFoldersSelected(JSON.parse(\(literal)));", completionHandler: nil)
    }

    private func pushAttachments(_ attachments: [CodexAttachmentInfo]) {
        guard loaded, let webView else { return }
        let objects: [[String: Any]] = attachments.map { item in
            ["path": item.path, "name": item.name, "kind": item.kind]
        }
        guard JSONSerialization.isValidJSONObject(objects),
              let data = try? JSONSerialization.data(withJSONObject: objects, options: []),
              let json = String(data: data, encoding: .utf8),
              let literal = jsonStringLiteral(json) else {
            return
        }
        webView.evaluateJavaScript("window.__nativeAttachmentsSelected(JSON.parse(\(literal)));", completionHandler: nil)
    }

    private func pushVoiceAudio(_ chunk: CodexVoiceAudioChunk) {
        guard loaded, let webView else { return }
        let object: [String: Any] = [
            "threadId": chunk.threadID,
            "data": chunk.data,
            "sampleRate": chunk.sampleRate,
            "numChannels": chunk.numChannels,
            "samplesPerChannel": chunk.samplesPerChannel ?? NSNull(),
        ]
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: []),
              let json = String(data: data, encoding: .utf8),
              let literal = jsonStringLiteral(json) else {
            return
        }
        webView.evaluateJavaScript("window.__nativeVoiceAudio(JSON.parse(\(literal)));", completionHandler: nil)
    }

    private func pushDictation(_ update: DictationController.Update) {
        guard loaded, let webView else { return }
        let object: [String: Any] = [
            "text": update.text,
            "isFinal": update.isFinal,
            "error": update.error ?? "",
            "isActive": update.isActive,
        ]
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: []),
              let json = String(data: data, encoding: .utf8),
              let literal = jsonStringLiteral(json) else {
            return
        }
        webView.evaluateJavaScript("window.__nativeDictation(JSON.parse(\(literal)));", completionHandler: nil)
    }

    private func pushVisualizationOpened(
        file: String,
        result: Result<InlineVisualizationDocument, Error>
    ) {
        guard loaded, let webView else { return }
        let object: [String: Any]
        switch result {
        case .success(let document):
            object = [
                "ok": true,
                "file": file,
                "title": document.title,
                "html": document.html,
                "viewerPath": document.viewerPath,
                "error": "",
            ]
        case .failure(let error):
            object = [
                "ok": false,
                "file": file,
                "title": "",
                "html": "",
                "viewerPath": "",
                "error": error.localizedDescription,
            ]
        }
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: []),
              let json = String(data: data, encoding: .utf8),
              let literal = jsonStringLiteral(json) else {
            return
        }
        webView.evaluateJavaScript("window.__nativeVisualizationOpened(JSON.parse(\(literal)));", completionHandler: nil)
    }

    private func pushPreviewOpened(
        path: String,
        result: Result<LocalPreviewPayload, Error>
    ) {
        guard loaded, let webView else { return }
        var object: [String: Any]
        switch result {
        case .success(let payload):
            object = payload.dictionary
            object["ok"] = true
            object["requestedPath"] = path
            object["error"] = NSNull()
        case .failure(let error):
            object = [
                "ok": false,
                "requestedPath": path,
                "path": path,
                "error": error.localizedDescription,
            ]
        }
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: []),
              let json = String(data: data, encoding: .utf8),
              let literal = jsonStringLiteral(json) else {
            return
        }
        webView.evaluateJavaScript("window.__nativePreviewOpened(JSON.parse(\(literal)));", completionHandler: nil)
    }

    func notifyNativeRouteClosed() {
        guard loaded, let webView else { return }
        webView.evaluateJavaScript("window.__nativeRouteClosed && window.__nativeRouteClosed();", completionHandler: nil)
    }

    func notifyChatGPTWebAuthenticated() {
        guard loaded, let webView else { return }
        webView.evaluateJavaScript("window.__nativeWebAuthenticated && window.__nativeWebAuthenticated();", completionHandler: nil)
    }

    private func toastInfo(_ message: String) {
        guard loaded, let webView else { return }
        let object = ["message": message]
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: []),
              let json = String(data: data, encoding: .utf8),
              let literal = jsonStringLiteral(json) else { return }
        webView.evaluateJavaScript("window.__nativeToast && window.__nativeToast(JSON.parse(\(literal)));", completionHandler: nil)
    }

    private func openCCSwitchApp() {
        let url = URL(fileURLWithPath: "/Applications/CC Switch.app", isDirectory: true)
        guard FileManager.default.fileExists(atPath: url.path) else {
            toastInfo("未找到 /Applications/CC Switch.app")
            return
        }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.openApplication(at: url, configuration: configuration) { [weak self] _, error in
            guard let error else { return }
            DispatchQueue.main.async {
                self?.toastInfo("打开 CC Switch 失败：\(error.localizedDescription)")
            }
        }
    }

    private func jsonStringLiteral(_ value: String) -> String? {
        guard let data = try? JSONSerialization.data(withJSONObject: [value], options: []),
              let text = String(data: data, encoding: .utf8) else {
            return nil
        }
        return String(text.dropFirst().dropLast())
    }

    private func snapshot(for model: AppModel) -> [String: Any] {
        let threadDict: (CodexThreadSummary) -> [String: Any] = { thread in
            [
                "id": thread.id,
                "title": thread.displayTitle,
                "preview": thread.displayPreview,
                "cwd": thread.cwd ?? "",
                "projectId": thread.projectId ?? "",
                "createdAt": thread.createdAt ?? 0,
                "updatedAt": thread.updatedAt ?? 0,
                "shortId": thread.shortID,
                "hasUnreadTurn": model.isThreadUnread(thread.id),
            ]
        }
        let groups: [[String: Any]] = model.threadGroups.map { group in
            [
                "id": group.id,
                "title": group.title,
                "isProject": group.isProject,
                "projectID": group.projectID ?? NSNull(),
                "roots": group.roots,
                "threads": group.threads.map(threadDict),
            ]
        }
        let projects: [[String: Any]] = model.projects.map { project in
            [
                "id": project.id,
                "name": project.name,
                "roots": project.roots,
                "primaryRoot": project.primaryRoot ?? "",
                "position": project.position,
                "pinned": model.pinnedProjectIDs.contains(project.id),
            ]
        }
        let models: [[String: Any]] = model.models.map { model in
            [
                "slug": model.slug,
                "displayName": model.displayName,
                "description": model.description,
                "defaultReasoningEffort": model.defaultReasoningEffort ?? "",
                "supportedReasoningEfforts": model.supportedReasoningEfforts,
                "inputModalities": model.inputModalities,
                "upgrade": model.upgrade ?? "",
                "upgradeCopy": model.upgradeCopy ?? "",
                "retirementAt": model.retirementAt ?? NSNull(),
                "serviceTiers": model.serviceTiers.map { tier in
                    ["id": tier.id, "name": tier.name, "description": tier.description]
                },
                "defaultServiceTier": model.defaultServiceTier ?? "",
                "isDefault": model.isDefault,
            ]
        }
        let messages: [[String: Any]] = model.messages.map { message in
            [
                "id": message.id,
                "role": message.role.rawValue,
                "text": message.text,
                "isStreaming": message.isStreaming,
            ]
        }
        let searchResults: [[String: Any]] = model.threadSearchResults.map { result in
            [
                "id": result.id,
                "snippet": result.snippet,
                "thread": threadDict(result.thread),
            ]
        }
        let skills: [[String: Any]] = model.skills.map { skill in
            [
                "id": skill.id,
                "name": skill.name,
                "description": skill.description,
                "scope": skill.scope,
                "path": skill.path,
                "enabled": skill.enabled,
                "pluginId": skill.pluginId ?? "",
            ]
        }
        let plugins: [[String: Any]] = model.plugins.map { plugin in
            [
                "id": plugin.id,
                "pluginID": plugin.pluginID,
                "name": plugin.name,
                "version": plugin.version ?? "",
                "marketplace": plugin.marketplace,
                "sourceType": plugin.sourceType,
                "sourceValue": plugin.sourceValue,
                "enabled": plugin.enabled,
                "installed": plugin.installed,
            ]
        }
        let mcp: [[String: Any]] = model.mcpServers.map { server in
            [
                "name": server.name,
                "authStatus": server.authStatus,
                "runtimeStatus": server.runtimeStatus,
                "toolCount": server.toolCount,
                "toolsError": server.toolsError ?? "",
            ]
        }
        let apps: [[String: Any]] = model.apps.map { app in
            [
                "id": app.id,
                "name": app.name,
                "description": app.description,
                "accessible": app.accessible,
                "enabled": app.enabled,
                "installUrl": app.installURL ?? "",
            ]
        }
        let hooks: [[String: Any]] = model.hooks.map { hook in
            [
                "id": hook.id,
                "eventName": hook.eventName,
                "command": hook.command,
                "sourcePath": hook.sourcePath,
                "enabled": hook.enabled,
                "isManaged": hook.isManaged,
                "trustStatus": hook.trustStatus,
                "needsTrust": hook.needsTrust,
            ]
        }
        let modelProviders: [[String: Any]] = model.modelProviders.map { provider in
            [
                "id": provider.id,
                "name": provider.name,
                "canEdit": provider.canEdit,
                "baseURL": provider.baseURL,
                "settingsType": provider.settingsType,
                "isDefault": provider.isDefault,
            ]
        }
        var approval: Any = NSNull()
        if let prompt = model.approvalPrompt {
            approval = ["title": prompt.title, "details": prompt.details]
        }
        var selectedThread: Any = NSNull()
        if let thread = model.selectedThread {
            selectedThread = threadDict(thread)
        }
        let permissionModes: [[String: Any]] = CodexPermissionMode.allCases.map { mode in
            [
                "id": mode.rawValue,
                "label": mode.displayName,
                "description": mode.description,
                "profileId": mode.permissionProfileID,
                "approvalPolicy": mode.approvalPolicy,
            ]
        }
        let rateLimitWindow: (CodexRateLimitWindowInfo?) -> Any = { window in
            guard let window else { return NSNull() }
            var payload: [String: Any] = [
                "usedPercent": window.usedPercent,
                "remainingPercent": max(0, min(100, 100 - window.usedPercent)),
            ]
            payload["windowDurationMins"] = window.windowDurationMins ?? NSNull()
            payload["resetsAt"] = window.resetsAt ?? NSNull()
            return payload
        }
        let rateLimit: [String: Any] = [
            "available": model.rateLimitInfo.available,
            "remainingPercent": model.rateLimitInfo.remainingPercent,
            "usedPercent": model.rateLimitInfo.usedPercent,
            "resetsAt": model.rateLimitInfo.resetsAt ?? NSNull(),
            "windowDurationMins": model.rateLimitInfo.windowDurationMins ?? NSNull(),
            "limitId": model.rateLimitInfo.limitId,
            "planType": model.rateLimitInfo.planType,
            "updatedAt": model.rateLimitInfo.updatedAt ?? NSNull(),
            "error": model.rateLimitInfo.error,
            "isRefreshing": model.isRefreshingRateLimit,
            "primary": rateLimitWindow(model.rateLimitInfo.primaryWindow),
            "secondary": rateLimitWindow(model.rateLimitInfo.secondaryWindow),
            "creditsBalance": model.rateLimitInfo.creditsBalance ?? NSNull(),
            "creditsHasCredits": model.rateLimitInfo.creditsHasCredits,
            "creditsUnlimited": model.rateLimitInfo.creditsUnlimited,
            "resetCreditsAvailableCount": model.rateLimitInfo.resetCreditsAvailableCount ?? NSNull(),
        ]
        let voices: [[String: Any]] = model.voiceOptions.map { option in
            [
                "voice": option.voice,
                "name": option.name,
                "description": option.description ?? "",
                "accent": option.accent ?? "",
                "previewUrl": option.previewUrl ?? "",
            ]
        }
        let voice: [String: Any] = [
            "phase": model.voicePhase,
            "statusText": model.voiceStatusText,
            "error": model.voiceError ?? "",
            "threadId": model.voiceThreadID ?? NSNull(),
            "selected": model.voiceSelected,
            "voices": voices,
            "isRefreshingSettings": model.isRefreshingVoiceSettings,
            "userTranscript": model.voiceUserTranscript,
            "assistantTranscript": model.voiceAssistantTranscript,
            "isPresented": model.voicePhase != "idle",
        ]
        let runtimes: [[String: Any]] = model.threadRuntimes.values
            .sorted { $0.threadID < $1.threadID }
            .map { runtime in
                let plan: [[String: Any]] = runtime.planSteps.map { step in
                    ["id": step.id, "step": step.step, "status": step.status]
                }
                let nodes: [[String: Any]] = runtime.taskNodes.map { node in
                    [
                        "id": node.id,
                        "kind": node.kind,
                        "title": node.title,
                        "detail": node.detail,
                        "status": node.status,
                        "startedAtMs": node.startedAtMs ?? NSNull(),
                        "completedAtMs": node.completedAtMs ?? NSNull(),
                        "exitCode": node.exitCode ?? NSNull(),
                        "durationMs": node.durationMs ?? NSNull(),
                    ]
                }
                let queued: [[String: Any]] = runtime.queuedMessages.map { message in
                    [
                        "id": message.id,
                        "clientUserMessageId": message.clientUserMessageId,
                        "text": message.text,
                    ]
                }
                let usage: [String: Any] = [
                    "totalTokens": runtime.tokenUsage.totalTokens,
                    "inputTokens": runtime.tokenUsage.inputTokens,
                    "cachedInputTokens": runtime.tokenUsage.cachedInputTokens,
                    "outputTokens": runtime.tokenUsage.outputTokens,
                    "reasoningOutputTokens": runtime.tokenUsage.reasoningOutputTokens,
                    "contextTokens": runtime.tokenUsage.contextTokens,
                    "modelContextWindow": runtime.tokenUsage.modelContextWindow ?? NSNull(),
                    "remainingPercent": runtime.tokenUsage.remainingPercent,
                    "updatedAt": runtime.tokenUsage.updatedAt ?? NSNull(),
                ]
                return [
                    "threadId": runtime.threadID,
                    "isRunning": runtime.isRunning,
                    "activeTurnId": runtime.activeTurnID ?? NSNull(),
                    "turnStartedAtMs": runtime.turnStartedAtMs ?? NSNull(),
                    "statusText": runtime.statusText,
                    "terminalStatus": runtime.terminalStatus,
                    "planExplanation": runtime.planExplanation,
                    "planSteps": plan,
                    "taskNodes": nodes,
                    "tokenUsage": usage,
                    "isCompacting": runtime.isCompacting,
                    "queueCount": runtime.queueCount,
                    "queuedMessages": queued,
                    "lastError": runtime.lastError,
                ]
            }
        return [
            "auth": [
                "isAuthenticated": model.isAuthenticated,
                "email": model.authEmail,
                "name": model.authName,
                "statusText": model.authStatusText,
                "isSigningIn": model.isSigningIn,
                "isAddingAccount": model.isAddingAccount,
                "isSwitchingAccount": model.isSwitchingAccount,
                "hasChatGPTPlanUsage": model.hasChatGPTPlanUsage,
                "planType": model.authPlanType,
                "avatarUrl": model.currentAccountAvatarURL,
                "avatarColorKey": model.currentAccountAvatarColorKey,
                "accounts": model.accounts.map { account in
                    [
                        "id": account.id,
                        "email": account.email,
                        "name": account.name,
                        "planType": account.planType,
                        "isActive": account.isActive,
                        "avatarUrl": model.avatarURL(for: account.id),
                        "avatarColorKey": model.avatarColorKey(for: account.id),
                    ]
                },
            ],
            "connection": [
                "statusText": model.statusText,
                "isConnecting": model.isConnecting,
                "isRefreshing": model.isRefreshing,
                "isRefreshingModels": model.isRefreshingModels,
                "isLoadingThread": model.isLoadingThread,
                "isBusy": model.isBusy,
                "isActiveThreadReady": model.isActiveThreadReady,
                "selectedThreadStateLabel": model.selectedThreadStateLabel,
                "codexHome": model.codexHome,
                "codexBinary": model.codexBinary,
                "projectDatabasePath": model.projectDatabasePath,
                "selectedModelDisplayName": model.selectedModelDisplayName,
                "selectedReasoningEffort": model.selectedReasoningEffort ?? "",
                "selectedServiceTier": model.selectedServiceTier ?? "",
                "usesDefaultModel": model.usesDefaultModel,
                "defaultWorkingDirectory": model.defaultWorkingDirectory,
                "preventSleepWhileRunning": model.preventSleepWhileRunning,
                "taskCompletionNotificationsEnabled": model.taskCompletionNotificationsEnabled,
                "usesNativeChatGPTAuth": model.usesNativeChatGPTAuth,
                "nativeAuthStatus": model.nativeAuthStatusText,
            ],
            "permission": [
                "mode": model.permissionMode.rawValue,
                "label": model.permissionMode.displayName,
                "description": model.permissionMode.description,
                "modes": permissionModes,
            ],
            "rateLimit": rateLimit,
            "voice": voice,
            "runtimes": runtimes,
            "config": [
                "developerInstructions": model.developerInstructions,
                "isRefreshing": model.isRefreshingConfig,
                "modelProvider": model.modelProviderID,
            ],
            "models": models,
            "modelProviders": modelProviders,
            "canChangeDefaultModelProvider": model.canChangeDefaultModelProvider,
            "selectedModelSlug": model.selectedModelSlug ?? NSNull(),
            "projects": projects,
            "pinnedProjectIDs": model.pinnedProjectIDs,
            "selectedProjectID": model.selectedProjectID ?? NSNull(),
            "threads": model.threads.map(threadDict),
            "unreadThreadIDs": model.unreadThreadIDs,
            "unreadThreadCount": model.unreadThreadCount,
            "threadGroups": groups,
            "selectedThreadID": model.selectedThreadID ?? NSNull(),
            "selectedThread": selectedThread,
            "conversationSummary": model.conversationSummary,
            "mentionFiles": model.mentionFiles,
            "isSearchingMentionFiles": model.isSearchingMentionFiles,
            "messages": messages,
            "transcript": model.transcriptItems,
            "threadSearch": [
                "results": searchResults,
                "isSearching": model.isSearchingThreads,
                "error": model.threadSearchError ?? "",
            ],
            "archivedThreads": model.archivedThreads.map(threadDict),
            "archivedLoading": model.isRefreshingArchivedThreads,
            "hooks": hooks,
            "externalAgent": [
                "items": model.externalAgentConfigItems,
                "connectors": model.externalAgentConnectors,
                "isDetecting": model.isDetectingExternalAgentConfig,
                "isImporting": model.isImportingExternalAgentConfig,
                "message": model.externalAgentImportMessage,
                "error": model.externalAgentImportError,
            ],
            "git": [
                "path": model.gitStatusPath,
                "output": model.gitStatusOutput,
                "isRefreshing": model.isRefreshingGitStatus,
                "error": model.gitStatusError,
            ],
            "dot": [
                "profileName": model.dotProfileName,
                "messages": model.dotMessages.map { message in
                    [
                        "id": message.id,
                        "author": message.author,
                        "isOwn": message.isOwn,
                        "text": message.text,
                        "createdAt": message.createdAt,
                    ]
                },
                "error": model.dotError ?? "",
                "isLoading": model.isLoadingDot,
                "isSending": model.isSendingDot,
                "isLoaded": model.isDotLoaded,
                "needsSetup": model.dotNeedsSetup,
            ],
            "errorMessage": model.errorMessage ?? "",
            "infoMessage": model.infoMessage ?? "",
            "approvalPrompt": approval,
            "capabilities": [
                "skills": skills,
                "plugins": plugins,
                "mcpServers": mcp,
                "apps": apps,
                "isRefreshing": model.isRefreshingCapabilities,
                "error": model.capabilitiesError ?? "",
                "isPresented": model.isCapabilitiesPresented,
            ],
            "oauthBridge": model.oauthBridgeSnapshot,
        ]
    }
}

@MainActor
final class WebUIController: NSViewController {
    private let model: AppModel
    private var bridge: WebUIBridge?
    private var webView: WKWebView!
    private var previewSchemeHandler: LocalPreviewSchemeHandler?
    private var routeOverlay: ChatGPTRouteOverlay?

    init(model: AppModel) {
        self.model = model
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        configuration.mediaTypesRequiringUserActionForPlayback = []
        let previewSchemeHandler = LocalPreviewSchemeHandler()
        previewSchemeHandler.updateAllowedRoots(model.previewAllowedRoots)
        configuration.setURLSchemeHandler(previewSchemeHandler, forURLScheme: LocalPreviewSchemeHandler.scheme)
        self.previewSchemeHandler = previewSchemeHandler

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsMagnification = false
        self.webView = webView

        let bridge = WebUIBridge(
            model: model,
            webView: webView,
            previewSchemeHandler: previewSchemeHandler
        )
        self.bridge = bridge
        let overlay = ChatGPTRouteOverlay(hostView: webView) { [weak model, weak bridge] in
            model?.handleChatGPTWebAuthentication()
            bridge?.notifyChatGPTWebAuthenticated()
        }
        self.routeOverlay = overlay
        bridge.onOpenNativeRoute = { [weak self] route in
            self?.routeOverlay?.show(route)
        }
        bridge.onHideNativeRoute = { [weak self] in
            self?.routeOverlay?.hide()
        }
        bridge.onSyncNativeRouteInset = { [weak self] width in
            self?.routeOverlay?.updateSidebarInset(width)
        }
        overlay.onRouteClosed = { [weak bridge] in
            bridge?.notifyNativeRouteClosed()
        }
        configuration.userContentController.add(bridge, name: "nativeBridge")
        webView.navigationDelegate = bridge
        webView.uiDelegate = bridge

        view = webView

        let rootURL = Bundle.main.resourceURL?
            .appendingPathComponent("WebUI", isDirectory: true)
        let indexURL = rootURL?.appendingPathComponent("index.html")
        if let rootURL, let indexURL, FileManager.default.fileExists(atPath: indexURL.path) {
            webView.loadFileURL(indexURL, allowingReadAccessTo: rootURL)
        } else {
            webView.loadHTMLString("<html><body style=\"background:#0d0d0d;color:#fff;font-family:-apple-system;padding:32px\"><h2>ChatGPT Plus</h2><p>WebUI resources are missing.</p></body></html>", baseURL: nil)
        }
    }

    func openSettings() {
        webView?.evaluateJavaScript("window.__nativeOpenSettings && window.__nativeOpenSettings();", completionHandler: nil)
    }

    func focusComposer() {
        webView?.evaluateJavaScript("document.querySelector('#composer-input')?.focus();", completionHandler: nil)
    }

    func notifyNativeRouteClosed() {
        bridge?.notifyNativeRouteClosed()
    }

    deinit {
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: "nativeBridge")
    }
}

private enum ChatGPTPage: String {
    case openDot, webScheduled, webPlugins, webLogin

    var url: URL {
        switch self {
        case .openDot: return URL(string: "https://chatgpt.com/dots/home")!
        case .webScheduled: return URL(string: "https://chatgpt.com/scheduled")!
        case .webPlugins: return URL(string: "https://chatgpt.com/plugins")!
        case .webLogin: return URL(string: "https://chatgpt.com/")!
        }
    }

    var displayName: String {
        switch self {
        case .openDot: return "Dot"
        case .webScheduled: return "定时任务"
        case .webPlugins: return "插件"
        case .webLogin: return "连接 ChatGPT 网页会话"
        }
    }
}

// Keep remote content separate from the privileged local UI message handlers.
@MainActor
private final class ChatGPTPageWindow: NSObject, NSWindowDelegate, WKUIDelegate {
    private static var windows: [ChatGPTPage: ChatGPTPageWindow] = [:]
    private let page: ChatGPTPage
    private var browser: WKWebView!
    private let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1000, height: 720),
                                  styleMask: [.titled, .closable, .miniaturizable, .resizable],
                                  backing: .buffered, defer: false)
    private var onClose: (() -> Void)?

    static func show(_ page: ChatGPTPage, onClose: (() -> Void)? = nil) {
        let controller = windows[page] ?? ChatGPTPageWindow(page, onClose: onClose)
        windows[page] = controller
        controller.onClose = onClose
        controller.window.makeKeyAndOrderFront(nil)
    }

    private init(_ page: ChatGPTPage, onClose: (() -> Void)?) {
        self.page = page
        self.onClose = onClose
        super.init()
        let configuration = WKWebViewConfiguration()
        // Persistent, app-private web session store: lets the user complete the
        // normal ChatGPT email login once and reuse it across Dot/Scheduled/Plugins.
        // It is isolated from Chrome and the official Codex client.
        configuration.websiteDataStore = .default()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        browser = WKWebView(frame: .zero, configuration: configuration)
        window.delegate = self
        window.isReleasedWhenClosed = false
        window.title = "ChatGPT Plus · \(page.displayName)"
        browser.uiDelegate = self
        browser.allowsBackForwardNavigationGestures = true
        let bar = NSStackView(views: [
            NSButton(title: "后退", target: self, action: #selector(back)),
            NSButton(title: "返回功能首页", target: self, action: #selector(home)),
            NSButton(title: "刷新", target: self, action: #selector(reload)),
            NSButton(title: "在默认浏览器打开", target: self, action: #selector(external))
        ])
        if page == .webLogin {
            let hint = NSTextField(labelWithString: "在此使用 ChatGPT 邮箱登录一次；登录完成后关闭窗口，套餐额度会自动刷新。")
            hint.textColor = .secondaryLabelColor
            hint.font = NSFont.systemFont(ofSize: 12)
            bar.addArrangedSubview(hint)
        }
        let content = window.contentView!
        bar.translatesAutoresizingMaskIntoConstraints = false
        browser.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(bar)
        content.addSubview(browser)
        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: content.topAnchor, constant: 6),
            bar.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 10),
            browser.topAnchor.constraint(equalTo: bar.bottomAnchor, constant: 6),
            browser.bottomAnchor.constraint(equalTo: content.bottomAnchor),
            browser.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            browser.trailingAnchor.constraint(equalTo: content.trailingAnchor)
        ])
        window.minSize = NSSize(width: 480, height: 360)
        window.center()
        home()
    }

    @objc private func home() { browser.load(URLRequest(url: page.url)) }
    @objc private func back() { browser.goBack() }
    @objc private func reload() { browser.reload() }
    @objc private func external() { NSWorkspace.shared.open(page.url) }

    func windowWillClose(_ notification: Notification) {
        browser.stopLoading()
        let callback = onClose
        onClose = nil
        Self.windows[page] = nil
        callback?()
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if action.targetFrame == nil, action.navigationType == .linkActivated,
           let url = action.request.url, url.scheme == "https" {
            NSWorkspace.shared.open(url)
        }
        return nil
    }
}
