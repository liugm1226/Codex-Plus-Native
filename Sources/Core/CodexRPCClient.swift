import Foundation

struct CodexRPCError: Error, LocalizedError {
    let code: Int?
    let message: String
    let data: Any?

    var errorDescription: String? {
        message
    }
}

final class CodexAppServerClient {
    private final class PendingCall {
        let completion: (Result<Any, Error>) -> Void
        var timer: DispatchWorkItem?

        init(completion: @escaping (Result<Any, Error>) -> Void) {
            self.completion = completion
        }
    }

    private let lock = NSLock()
    private var process: Process?
    private var stdinPipe: Pipe?
    private var stdoutPipe: Pipe?
    private var stderrPipe: Pipe?
    private var stdoutBuffer = Data()
    private var stderrBuffer = ""
    private var nextRequestID = 1
    private var pending: [Int: PendingCall] = [:]
    private var stopping = false

    var callbackQueue: DispatchQueue = .main
    var onNotification: ((String, [String: Any]) -> Void)?
    var onServerRequest: ((Any, String, [String: Any]) -> Void)?
    var onExit: ((Int32) -> Void)?
    var onStderr: ((String) -> Void)?

    private static let allThreadSourceKinds: [String] = [
        "cli",
        "vscode",
        "exec",
        "appServer",
        "subAgent",
        "subAgentReview",
        "subAgentCompact",
        "subAgentThreadSpawn",
        "subAgentOther",
        "unknown",
    ]

    static func defaultCodexHome() -> String {
        if let value = ProcessInfo.processInfo.environment["CODEX_HOME"], !value.isEmpty {
            return NSString(string: value).expandingTildeInPath
        }
        let applicationSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support", isDirectory: true)
        return applicationSupport
            .appendingPathComponent("ChatGPT Plus", isDirectory: true)
            .appendingPathComponent("codex-home", isDirectory: true)
            .path
    }

    static func resolveCodexBinary() -> String {
        let environment = ProcessInfo.processInfo.environment
        let localCodex = environment["HOME"].map { "\($0)/.local/bin/codex" }
        let candidates: [String?] = [
            environment["CODEX_PLUS_CODEX_BIN"],
            "/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex",
            "/usr/local/bin/codex",
            "/opt/homebrew/bin/codex",
            localCodex,
        ]

        for candidate in candidates.compactMap({ $0 }) where !candidate.isEmpty {
            if FileManager.default.isExecutableFile(atPath: candidate) {
                return candidate
            }
        }
        return "codex"
    }

    var isRunning: Bool {
        lock.lock()
        defer { lock.unlock() }
        return process?.isRunning == true
    }

    func start(codexHome: String, codexBinary: String? = nil, accessToken: String? = nil) throws {
        lock.lock()
        if process?.isRunning == true {
            lock.unlock()
            return
        }
        stopping = false
        lock.unlock()

        let binary = codexBinary ?? Self.resolveCodexBinary()
        if binary.contains("/") && !FileManager.default.isExecutableFile(atPath: binary) {
            throw CodexRPCError(code: nil, message: "找不到可执行的 Codex: \(binary)", data: nil)
        }

        if !FileManager.default.fileExists(atPath: codexHome) {
            do {
                try FileManager.default.createDirectory(atPath: codexHome, withIntermediateDirectories: true)
            } catch {
                throw CodexRPCError(code: nil, message: "无法创建专用 CODEX_HOME: \(codexHome)：\(error.localizedDescription)", data: nil)
            }
        }

        let process = Process()
        process.executableURL = binary.contains("/")
            ? URL(fileURLWithPath: binary)
            : URL(fileURLWithPath: "/usr/bin/env")
        // Keep Codex app-server's native thread lifecycle so background turns
        // remain resident when the user switches conversations. The previous
        // forced zero-delay unload contradicted the desktop client's
        // multi-thread concurrency and cache behavior.
        var appServerArguments = ["app-server", "--listen", "stdio://"]
        if let accessToken, !accessToken.isEmpty {
            appServerArguments += [
                "-c", "model_provider=\"openai_chatgpt_plan\"",
                "-c", "model_providers.openai_chatgpt_plan.name=\"ChatGPT plan\"",
                "-c", "model_providers.openai_chatgpt_plan.base_url=\"https://api.openai.com/v1\"",
                "-c", "model_providers.openai_chatgpt_plan.env_key=\"ACCESS_TOKEN\"",
                "-c", "model_providers.openai_chatgpt_plan.wire_api=\"responses\"",
                "-c", "model_providers.openai_chatgpt_plan.requires_openai_auth=false",
                "-c", "model_providers.openai_chatgpt_plan.supports_websockets=false",
            ]
        }
        process.arguments = binary.contains("/")
            ? appServerArguments
            : [binary] + appServerArguments

        var environment = ProcessInfo.processInfo.environment
        environment["CODEX_HOME"] = codexHome
        if let accessToken, !accessToken.isEmpty {
            environment["ACCESS_TOKEN"] = accessToken
        }
        process.environment = environment

        let stdinPipe = Pipe()
        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        process.standardInput = stdinPipe
        process.standardOutput = stdoutPipe
        process.standardError = stderrPipe

        stdoutPipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            if !data.isEmpty {
                self?.consumeStdout(data)
            }
        }
        stderrPipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            if !data.isEmpty, let text = String(data: data, encoding: .utf8) {
                self?.consumeStderr(text)
            }
        }
        process.terminationHandler = { [weak self] finished in
            self?.handleExit(status: finished.terminationStatus)
        }

        do {
            try process.run()
        } catch {
            throw CodexRPCError(code: nil, message: "启动 codex app-server 失败: \(error.localizedDescription)", data: nil)
        }

        lock.lock()
        self.process = process
        self.stdinPipe = stdinPipe
        self.stdoutPipe = stdoutPipe
        self.stderrPipe = stderrPipe
        stdoutBuffer.removeAll(keepingCapacity: false)
        stderrBuffer = ""
        lock.unlock()
    }

    func stop() {
        let runningProcess: Process?
        let inputPipe: Pipe?
        lock.lock()
        stopping = true
        runningProcess = process
        inputPipe = stdinPipe
        lock.unlock()

        guard let runningProcess, runningProcess.isRunning else { return }
        try? inputPipe?.fileHandleForWriting.close()

        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 0.8) { [weak self, weak runningProcess] in
            guard let self, let runningProcess, runningProcess.isRunning else { return }
            let shouldTerminate: Bool
            self.lock.lock()
            shouldTerminate = self.stopping
            self.lock.unlock()
            if shouldTerminate {
                runningProcess.terminate()
            }
        }
    }

    func stopAndWait() {
        lock.lock()
        stopping = true
        let runningProcess = process
        let inputPipe = stdinPipe
        lock.unlock()

        guard let runningProcess, runningProcess.isRunning else { return }
        try? inputPipe?.fileHandleForWriting.close()

        let gracefulDeadline = Date().addingTimeInterval(2.0)
        while runningProcess.isRunning && Date() < gracefulDeadline {
            usleep(50_000)
        }
        if runningProcess.isRunning {
            runningProcess.terminate()
        }
        let terminateDeadline = Date().addingTimeInterval(1.0)
        while runningProcess.isRunning && Date() < terminateDeadline {
            usleep(50_000)
        }
        if runningProcess.isRunning {
            kill(runningProcess.processIdentifier, SIGKILL)
        }
    }

    func initialize(completion: @escaping (Result<Any, Error>) -> Void) {
        let params: [String: Any] = [
            "clientInfo": [
                "name": "ChatGPT Plus",
                "title": "ChatGPT Plus",
                "version": "1.0.0",
            ],
            "capabilities": [
                "experimentalApi": true,
            ],
        ]
        request(method: "initialize", params: params) { [weak self] result in
            switch result {
            case .success(let value):
                self?.notify(method: "initialized", params: [:])
                completion(.success(value))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func loginChatGPTAuthTokens(
        accessToken: String,
        accountID: String,
        planType: String?,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        var params: [String: Any] = [
            "type": "chatgptAuthTokens",
            "accessToken": accessToken,
            "chatgptAccountId": accountID,
        ]
        if let planType, !planType.isEmpty {
            params["chatgptPlanType"] = planType
        }
        request(method: "account/login/start", params: params) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func listPermissionProfiles(
        cwd: String? = nil,
        completion: @escaping (Result<[CodexPermissionProfileInfo], Error>) -> Void
    ) {
        var params: [String: Any] = [:]
        if let cwd, !cwd.isEmpty { params["cwd"] = cwd }
        request(method: "permissionProfile/list", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let entries = dictionary["data"] as? [[String: Any]] else {
                    completion(.failure(CodexRPCError(code: nil, message: "permissionProfile/list 返回格式无效", data: value)))
                    return
                }
                let profiles = entries.compactMap { entry -> CodexPermissionProfileInfo? in
                    guard let id = entry["id"] as? String, !id.isEmpty else { return nil }
                    return CodexPermissionProfileInfo(
                        id: id,
                        allowed: (entry["allowed"] as? Bool) ?? true,
                        description: entry["description"] as? String
                    )
                }
                completion(.success(profiles))
            }
        }
    }

    func listModels(
        limit: Int = 100,
        completion: @escaping (Result<[SIWCModel], Error>) -> Void
    ) {
        request(
            method: "model/list",
            params: ["limit": limit, "includeHidden": false]
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let rows = dictionary["data"] as? [[String: Any]] else {
                    completion(.failure(CodexRPCError(code: nil, message: "model/list 返回格式无效", data: value)))
                    return
                }
                let models = rows.compactMap { row -> SIWCModel? in
                    let slug = (row["model"] as? String) ?? (row["id"] as? String)
                    guard let slug, !slug.isEmpty else { return nil }
                    let efforts = (row["supportedReasoningEfforts"] as? [[String: Any]] ?? []).compactMap {
                        ($0["reasoningEffort"] as? String) ?? ($0["id"] as? String)
                    }
                    let upgradeInfo = row["upgradeInfo"] as? [String: Any]
                    let tiers = (row["serviceTiers"] as? [[String: Any]] ?? []).compactMap { tier -> SIWCModelServiceTier? in
                        guard let id = tier["id"] as? String, !id.isEmpty else { return nil }
                        return SIWCModelServiceTier(
                            id: id,
                            name: (tier["name"] as? String) ?? id,
                            description: (tier["description"] as? String) ?? ""
                        )
                    }
                    return SIWCModel(
                        slug: slug,
                        displayName: (row["displayName"] as? String) ?? slug,
                        description: (row["description"] as? String) ?? "",
                        defaultReasoningEffort: row["defaultReasoningEffort"] as? String,
                        supportedReasoningEfforts: efforts,
                        inputModalities: (row["inputModalities"] as? [String]) ?? [],
                        upgrade: row["upgrade"] as? String,
                        upgradeCopy: upgradeInfo?["upgradeCopy"] as? String,
                        retirementAt: (upgradeInfo?["retirementAt"] as? NSNumber)?.intValue,
                        serviceTiers: tiers,
                        defaultServiceTier: row["defaultServiceTier"] as? String,
                        isDefault: (row["isDefault"] as? Bool) ?? false
                    )
                }
                completion(.success(models))
            }
        }
    }

    func readRateLimits(completion: @escaping (Result<WeeklyRateLimitInfo, Error>) -> Void) {
        request(
            method: "account/rateLimits/read",
            params: ["excludeResetCreditDetails": true]
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                completion(.success(CodexRateLimitParser.parseWeekly(value)))
            }
        }
    }

    func readVoiceSettings(
        spokenLanguage: String? = "zh-CN",
        completion: @escaping (Result<(selected: String?, voices: [CodexVoiceOptionInfo]), Error>) -> Void
    ) {
        var params: [String: Any] = [:]
        if let spokenLanguage, !spokenLanguage.isEmpty {
            params["spokenLanguage"] = spokenLanguage
        }
        request(method: "account/voiceSettings/read", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let rawVoices = dictionary["voices"] as? [[String: Any]] else {
                    completion(.failure(CodexRPCError(code: nil, message: "account/voiceSettings/read 返回格式无效", data: value)))
                    return
                }
                let voices = rawVoices.compactMap { item -> CodexVoiceOptionInfo? in
                    guard let voice = item["voice"] as? String, !voice.isEmpty else { return nil }
                    return CodexVoiceOptionInfo(
                        voice: voice,
                        name: (item["name"] as? String) ?? voice,
                        description: item["description"] as? String,
                        accent: item["accent"] as? String,
                        previewUrl: item["previewUrl"] as? String
                    )
                }
                completion(.success((dictionary["selected"] as? String, voices)))
            }
        }
    }

    func writeVoiceSetting(
        voice: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(method: "account/voiceSettings/write", params: ["voice": voice]) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func listThreads(
        limit: Int = 100,
        maxPages: Int = 10,
        archived: Bool = false,
        completion: @escaping (Result<[CodexThreadSummary], Error>) -> Void
    ) {
        var collected: [CodexThreadSummary] = []
        var seen = Set<String>()

        func fetchPage(cursor: String?, pages: Int) {
            var params: [String: Any] = [
                "limit": limit,
                "sortKey": "updated_at",
                "sortDirection": "desc",
                "sourceKinds": Self.allThreadSourceKinds,
                "useStateDbOnly": true,
            ]
            if archived { params["archived"] = true }
            if let cursor, !cursor.isEmpty {
                params["cursor"] = cursor
            }

            request(method: "thread/list", params: params) { result in
                switch result {
                case .failure(let error):
                    completion(.failure(error))
                case .success(let value):
                    let parsed = CodexModelParser.parseThreadList(value)
                    for thread in parsed.threads where seen.insert(thread.id).inserted {
                        collected.append(thread)
                    }
                    if let next = parsed.nextCursor, !next.isEmpty, pages + 1 < maxPages {
                        fetchPage(cursor: next, pages: pages + 1)
                    } else {
                        completion(.success(collected.sorted { $0.sortTimestamp > $1.sortTimestamp }))
                    }
                }
            }
        }

        fetchPage(cursor: nil, pages: 0)
    }

    func setThreadArchived(
        threadID: String,
        archived: Bool,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(
            method: archived ? "thread/archive" : "thread/unarchive",
            params: ["threadId": threadID]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func deleteThread(
        threadID: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(method: "thread/delete", params: ["threadId": threadID]) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func forkThread(
        threadID: String,
        model: String? = nil,
        cwd: String? = nil,
        permissionsProfile: String? = nil,
        approvalPolicy: String? = nil,
        reasoningEffort: String? = nil,
        serviceTier: String? = nil,
        completion: @escaping (Result<CodexThreadSummary, Error>) -> Void
    ) {
        var params: [String: Any] = ["threadId": threadID, "ephemeral": false]
        if let model, !model.isEmpty { params["model"] = model }
        if let cwd, !cwd.isEmpty { params["cwd"] = cwd }
        if let permissionsProfile, !permissionsProfile.isEmpty { params["permissions"] = permissionsProfile }
        if let approvalPolicy, !approvalPolicy.isEmpty { params["approvalPolicy"] = approvalPolicy }
        if let reasoningEffort, !reasoningEffort.isEmpty {
            params["config"] = ["model_reasoning_effort": reasoningEffort]
        }
        if let serviceTier, !serviceTier.isEmpty { params["serviceTier"] = serviceTier }
        request(method: "thread/fork", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                if let thread = CodexModelParser.parseThreadStart(value) {
                    completion(.success(thread))
                } else {
                    completion(.failure(CodexRPCError(code: nil, message: "thread/fork 返回格式无效", data: value)))
                }
            }
        }
    }

    func startReview(
        threadID: String,
        target: [String: Any],
        completion: @escaping (Result<String?, Error>) -> Void
    ) {
        request(
            method: "review/start",
            params: [
                "threadId": threadID,
                "target": target,
                "delivery": "inline",
            ]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success(let value): completion(.success(CodexModelParser.parseTurnStartID(value)))
            }
        }
    }

    func searchThreads(
        term: String,
        limit: Int = 50,
        completion: @escaping (Result<[CodexThreadSearchResult], Error>) -> Void
    ) {
        request(
            method: "thread/search",
            params: [
                "searchTerm": term,
                "limit": limit,
                "currentAccountOnly": false,
            ]
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let rows = dictionary["data"] as? [[String: Any]] else {
                    completion(.failure(CodexRPCError(code: nil, message: "thread/search 返回格式无效", data: value)))
                    return
                }
                let parsed = rows.compactMap { row -> CodexThreadSearchResult? in
                    guard let thread = CodexModelParser.parseThread(row["thread"]) else { return nil }
                    return CodexThreadSearchResult(
                        thread: thread,
                        snippet: (row["snippet"] as? String) ?? thread.preview
                    )
                }
                completion(.success(parsed))
            }
        }
    }

    func readThread(threadID: String, completion: @escaping (Result<CodexThreadSummary, Error>) -> Void) {
        request(method: "thread/read", params: ["threadId": threadID, "includeTurns": false]) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                if let thread = CodexModelParser.parseThreadRead(value) {
                    completion(.success(thread))
                } else {
                    completion(.failure(CodexRPCError(code: nil, message: "thread/read 返回格式无效", data: value)))
                }
            }
        }
    }

    func listMessages(
        threadID: String,
        limit: Int = 100,
        maxPages: Int = 10,
        completion: @escaping (Result<[ChatMessage], Error>) -> Void
    ) {
        listThreadTimeline(threadID: threadID, limit: limit, maxPages: maxPages) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success(let timeline): completion(.success(timeline.messages))
            }
        }
    }

    func listThreadTimeline(
        threadID: String,
        limit: Int = 100,
        maxPages: Int = 10,
        completion: @escaping (Result<CodexThreadTimeline, Error>) -> Void
    ) {
        var collectedMessages: [ChatMessage] = []
        var collectedItems: [[String: Any]] = []
        var seenMessages = Set<String>()
        var seenItems = Set<String>()

        func fetchPage(cursor: String?, pages: Int) {
            var params: [String: Any] = [
                "threadId": threadID,
                "limit": limit,
                "sortDirection": "asc",
                "itemsView": "full",
            ]
            if let cursor, !cursor.isEmpty {
                params["cursor"] = cursor
            }

            request(method: "thread/turns/list", params: params) { [weak self] result in
                switch result {
                case .failure:
                    if pages == 0 {
                        self?.fallbackReadTimeline(threadID: threadID, completion: completion)
                    } else {
                        completion(.success(CodexThreadTimeline(
                            messages: collectedMessages,
                            items: collectedItems
                        )))
                    }
                case .success(let value):
                    let parsed = CodexModelParser.parseTimelineFromTurnsResponse(value)
                    for message in parsed.timeline.messages where seenMessages.insert(message.id).inserted {
                        collectedMessages.append(message)
                    }
                    for item in parsed.timeline.items {
                        let id = (item["id"] as? String) ?? ""
                        let turnID = (item["turnId"] as? String) ?? ""
                        let key = turnID.isEmpty ? id : "\(turnID):\(id)"
                        if key.isEmpty || seenItems.insert(key).inserted {
                            collectedItems.append(item)
                        }
                    }
                    if let next = parsed.nextCursor, !next.isEmpty, pages + 1 < maxPages {
                        fetchPage(cursor: next, pages: pages + 1)
                    } else {
                        completion(.success(CodexThreadTimeline(
                            messages: collectedMessages,
                            items: collectedItems
                        )))
                    }
                }
            }
        }

        fetchPage(cursor: nil, pages: 0)
    }

    private func fallbackReadTimeline(
        threadID: String,
        completion: @escaping (Result<CodexThreadTimeline, Error>) -> Void
    ) {
        request(method: "thread/read", params: ["threadId": threadID, "includeTurns": true]) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                completion(.success(CodexModelParser.parseTimelineFromThreadRead(value)))
            }
        }
    }

    func resumeThread(threadID: String, completion: @escaping (Result<CodexThreadSummary, Error>) -> Void) {
        request(method: "thread/resume", params: ["threadId": threadID]) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                if let thread = CodexModelParser.parseThreadResume(value) {
                    completion(.success(thread))
                } else {
                    completion(.failure(CodexRPCError(code: nil, message: "thread/resume 返回格式无效", data: value)))
                }
            }
        }
    }

    func startThread(
        cwd: String,
        model: String? = nil,
        projectId: String? = nil,
        permissionsProfile: String? = nil,
        approvalPolicy: String? = nil,
        reasoningEffort: String? = nil,
        serviceTier: String? = nil,
        completion: @escaping (Result<CodexThreadSummary, Error>) -> Void
    ) {
        var params: [String: Any] = ["cwd": cwd, "ephemeral": false]
        if let model, !model.isEmpty {
            params["model"] = model
        }
        if let projectId, !projectId.isEmpty {
            params["projectId"] = projectId
        }
        if let permissionsProfile, !permissionsProfile.isEmpty {
            params["permissions"] = permissionsProfile
        }
        if let approvalPolicy, !approvalPolicy.isEmpty {
            params["approvalPolicy"] = approvalPolicy
        }
        if let reasoningEffort, !reasoningEffort.isEmpty {
            params["config"] = ["model_reasoning_effort": reasoningEffort]
        }
        if let serviceTier, !serviceTier.isEmpty {
            params["serviceTier"] = serviceTier
        }
        request(method: "thread/start", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                if let thread = CodexModelParser.parseThreadStart(value) {
                    completion(.success(thread))
                } else {
                    completion(.failure(CodexRPCError(code: nil, message: "thread/start 返回格式无效", data: value)))
                }
            }
        }
    }

    func startTurn(
        threadID: String,
        text: String,
        clientUserMessageId: String? = nil,
        model: String? = nil,
        permissionsProfile: String? = nil,
        approvalPolicy: String? = nil,
        reasoningEffort: String? = nil,
        serviceTier: String? = nil,
        attachments: [String] = [],
        completion: @escaping (Result<String?, Error>) -> Void
    ) {
        let input = Self.buildUserInput(text: text, attachments: attachments)
        var params: [String: Any] = [
            "threadId": threadID,
            "input": input,
        ]
        if let clientUserMessageId, !clientUserMessageId.isEmpty {
            params["clientUserMessageId"] = clientUserMessageId
        }
        if let model, !model.isEmpty {
            params["model"] = model
        }
        if let permissionsProfile, !permissionsProfile.isEmpty {
            params["permissions"] = permissionsProfile
        }
        if let approvalPolicy, !approvalPolicy.isEmpty {
            params["approvalPolicy"] = approvalPolicy
        }
        if let reasoningEffort, !reasoningEffort.isEmpty {
            params["effort"] = reasoningEffort
        }
        if let serviceTier, !serviceTier.isEmpty {
            params["serviceTier"] = serviceTier
        }
        request(method: "turn/start", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                completion(.success(CodexModelParser.parseTurnStartID(value)))
            }
        }
    }

    private static func buildUserInput(text: String, attachments: [String]) -> [[String: Any]] {
        let imageExtensions: Set<String> = ["png", "jpg", "jpeg", "gif", "webp", "heic", "tif", "tiff", "bmp"]
        let audioExtensions: Set<String> = ["wav", "mp3", "m4a", "aac", "flac", "ogg", "opus"]
        let textExtensions: Set<String> = [
            "txt", "md", "markdown", "json", "jsonl", "csv", "tsv", "xml", "yaml", "yml", "toml", "ini",
            "properties", "java", "kt", "kts", "swift", "m", "mm", "js", "jsx", "ts", "tsx", "vue",
            "py", "rb", "go", "rs", "c", "cc", "cpp", "h", "hpp", "cs", "html", "css", "scss", "less",
            "sh", "bash", "zsh", "sql", "log", "gradle", "xml", "plist",
        ]
        let maxTextAttachmentBytes = 256 * 1024
        var mediaInputs: [[String: Any]] = []
        var contextBlocks: [String] = []

        for rawPath in attachments where !rawPath.isEmpty {
            let path = LocalProject.normalize(rawPath)
            guard FileManager.default.fileExists(atPath: path) else { continue }
            let url = URL(fileURLWithPath: path)
            let ext = url.pathExtension.lowercased()
            if imageExtensions.contains(ext) {
                mediaInputs.append(["type": "localImage", "path": path])
                contextBlocks.append("Image attachment: \(path)")
                continue
            }
            if audioExtensions.contains(ext) {
                mediaInputs.append(["type": "localAudio", "path": path])
                contextBlocks.append("Audio attachment: \(path)")
                continue
            }
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            if textExtensions.contains(ext), size > 0, size <= maxTextAttachmentBytes,
               let data = try? Data(contentsOf: url), !data.contains(0),
               let content = String(data: data, encoding: .utf8) {
                contextBlocks.append("Attached file: \(path)\n--- BEGIN FILE ---\n\(content)\n--- END FILE ---")
            } else {
                contextBlocks.append("Attached local file: \(path) (binary or large file; inspect it with local tools when needed)")
            }
        }

        let combinedText = contextBlocks.isEmpty
            ? text
            : "\(text)\n\n[Local attachments]\n\(contextBlocks.joined(separator: "\n\n"))"
        var input: [[String: Any]] = [["type": "text", "text": combinedText]]
        input.append(contentsOf: mediaInputs)
        return input
    }

    func startRealtime(
        threadID: String,
        voiceSessionID: String? = nil,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        var params: [String: Any] = [
            "threadId": threadID,
            "outputModality": "audio",
            "transport": ["type": "websocket"],
            "version": "v2",
            "includeStartupContext": true,
        ]
        if let voiceSessionID, !voiceSessionID.isEmpty {
            params["voiceSessionId"] = voiceSessionID
        }
        request(method: "thread/realtime/start", params: params) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func appendRealtimeAudio(
        threadID: String,
        data: String,
        sampleRate: Int,
        numChannels: Int,
        samplesPerChannel: Int?,
        completion: ((Result<Void, Error>) -> Void)? = nil
    ) {
        var audio: [String: Any] = [
            "data": data,
            "sampleRate": sampleRate,
            "numChannels": numChannels,
        ]
        if let samplesPerChannel {
            audio["samplesPerChannel"] = samplesPerChannel
        }
        request(
            method: "thread/realtime/appendAudio",
            params: ["threadId": threadID, "audio": audio]
        ) { result in
            switch result {
            case .failure(let error): completion?(.failure(error))
            case .success: completion?(.success(()))
            }
        }
    }

    func stopRealtime(
        threadID: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(method: "thread/realtime/stop", params: ["threadId": threadID]) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func interruptTurn(
        threadID: String,
        turnID: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(
            method: "turn/interrupt",
            params: ["threadId": threadID, "turnId": turnID]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func compactThread(
        threadID: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(method: "thread/compact/start", params: ["threadId": threadID]) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func listThreadQueue(
        threadID: String,
        completion: @escaping (Result<Int, Error>) -> Void
    ) {
        listThreadQueueItems(threadID: threadID) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success(let items): completion(.success(items.count))
            }
        }
    }

    func listThreadQueueItems(
        threadID: String,
        limit: Int = 100,
        completion: @escaping (Result<[CodexQueuedMessageInfo], Error>) -> Void
    ) {
        request(
            method: "thread/queue/list",
            params: ["threadId": threadID, "limit": limit]
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let data = dictionary["data"] as? [[String: Any]] else {
                    completion(.failure(CodexRPCError(code: nil, message: "thread/queue/list 返回格式无效", data: value)))
                    return
                }
                completion(.success(data.compactMap(Self.parseQueuedSubmission)))
            }
        }
    }

    func addThreadQueue(
        threadID: String,
        text: String,
        clientUserMessageId: String,
        attachments: [String] = [],
        completion: @escaping (Result<CodexQueuedMessageInfo, Error>) -> Void
    ) {
        request(
            method: "thread/queue/add",
            params: [
                "threadId": threadID,
                "input": Self.buildUserInput(text: text, attachments: attachments),
                "clientUserMessageId": clientUserMessageId,
            ]
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let queued = Self.parseQueuedSubmission(dictionary["queuedSubmission"]) else {
                    completion(.failure(CodexRPCError(code: nil, message: "thread/queue/add 返回格式无效", data: value)))
                    return
                }
                completion(.success(queued))
            }
        }
    }

    func deleteThreadQueueItem(
        threadID: String,
        queuedSubmissionID: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(
            method: "thread/queue/delete",
            params: [
                "threadId": threadID,
                "queuedSubmissionId": queuedSubmissionID,
            ]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func startThreadQueueItem(
        threadID: String,
        queuedSubmissionID: String? = nil,
        completion: @escaping (Result<String?, Error>) -> Void
    ) {
        var params: [String: Any] = ["threadId": threadID]
        if let queuedSubmissionID, !queuedSubmissionID.isEmpty {
            params["queuedSubmissionId"] = queuedSubmissionID
        }
        request(method: "thread/queue/start", params: params) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success(let value): completion(.success(CodexModelParser.parseTurnStartID(value)))
            }
        }
    }

    private static func parseQueuedSubmission(_ value: Any?) -> CodexQueuedMessageInfo? {
        guard let dictionary = value as? [String: Any],
              let id = dictionary["id"] as? String, !id.isEmpty else {
            return nil
        }
        let blocks = dictionary["input"] as? [[String: Any]] ?? []
        let text = blocks.compactMap { block -> String? in
            switch block["type"] as? String {
            case "text": return block["text"] as? String
            case "localImage", "image": return "[图片]"
            case "localAudio", "audio": return "[音频]"
            case "skill": return "[技能: \((block["name"] as? String) ?? "skill")]"
            case "mention": return "[@\((block["name"] as? String) ?? "mention")]"
            default: return nil
            }
        }.filter { !$0.isEmpty }.joined(separator: " ")
        return CodexQueuedMessageInfo(
            id: id,
            clientUserMessageId: (dictionary["clientUserMessageId"] as? String) ?? "",
            text: text.isEmpty ? "附件消息" : text
        )
    }

    func readConfig(
        cwd: String? = nil,
        includeLayers: Bool = false,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    ) {
        var params: [String: Any] = ["includeLayers": includeLayers]
        if let cwd, !cwd.isEmpty { params["cwd"] = cwd }
        request(method: "config/read", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any] else {
                    completion(.failure(CodexRPCError(code: nil, message: "config/read 返回格式无效", data: value)))
                    return
                }
                completion(.success(dictionary))
            }
        }
    }

    func listModelProviders(
        completion: @escaping (Result<(providers: [CodexModelProviderInfo], defaultProviderID: String, canChangeDefault: Bool), Error>) -> Void
    ) {
        request(method: "modelProvider/list", params: [:]) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let rows = dictionary["data"] as? [[String: Any]] else {
                    completion(.failure(CodexRPCError(code: nil, message: "modelProvider/list 返回格式无效", data: value)))
                    return
                }
                let defaultID = (dictionary["defaultProviderId"] as? String) ?? ""
                let canChange = (dictionary["canChangeDefault"] as? Bool) ?? false
                let providers = rows.compactMap { row -> CodexModelProviderInfo? in
                    guard let id = row["id"] as? String, !id.isEmpty else { return nil }
                    let settings = row["settings"] as? [String: Any] ?? [:]
                    return CodexModelProviderInfo(
                        id: id,
                        name: (row["name"] as? String) ?? id,
                        canEdit: (row["canEdit"] as? Bool) ?? false,
                        baseURL: (row["baseUrl"] as? String) ?? "",
                        settingsType: (settings["type"] as? String) ?? "",
                        isDefault: id == defaultID
                    )
                }
                completion(.success((providers, defaultID, canChange)))
            }
        }
    }

    func setDefaultModelProvider(
        providerID: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(
            method: "modelProvider/default/set",
            params: ["providerId": providerID]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func detectExternalAgentConfig(
        cwds: [String] = [],
        includeHome: Bool = true,
        maxSessionAgeDays: Int? = nil,
        maxSessions: Int? = nil,
        migrationSource: String? = nil,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    ) {
        var params: [String: Any] = ["includeHome": includeHome]
        if !cwds.isEmpty { params["cwds"] = cwds }
        if let maxSessionAgeDays { params["maxSessionAgeDays"] = maxSessionAgeDays }
        if let maxSessions { params["maxSessions"] = maxSessions }
        if let migrationSource, !migrationSource.isEmpty {
            params["migrationSource"] = migrationSource
        }
        request(method: "externalAgentConfig/detect", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                if let dictionary = value as? [String: Any] {
                    completion(.success(dictionary))
                } else {
                    completion(.failure(CodexRPCError(code: nil, message: "externalAgentConfig/detect 返回格式无效", data: value)))
                }
            }
        }
    }

    func importExternalAgentConfig(
        items: [[String: Any]],
        migrationSource: String? = nil,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        var params: [String: Any] = [
            "migrationItems": items,
            "source": "chatgpt_plus_native",
        ]
        if let migrationSource, !migrationSource.isEmpty {
            params["migrationSource"] = migrationSource
        }
        request(method: "externalAgentConfig/import", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let importID = dictionary["importId"] as? String,
                      !importID.isEmpty else {
                    completion(.failure(CodexRPCError(code: nil, message: "externalAgentConfig/import 未返回导入编号", data: value)))
                    return
                }
                completion(.success(importID))
            }
        }
    }

    func runGitStatus(
        cwd: String,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        request(
            method: "command/exec",
            params: [
                "command": ["git", "-C", cwd, "status", "--short", "--branch"],
                "cwd": cwd,
                "timeoutMs": 8_000,
            ]
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any] else {
                    completion(.failure(CodexRPCError(code: nil, message: "command/exec 返回格式无效", data: value)))
                    return
                }
                let exitCode = (dictionary["exitCode"] as? NSNumber)?.intValue ?? -1
                let stdout = (dictionary["stdout"] as? String) ?? ""
                let stderr = (dictionary["stderr"] as? String) ?? ""
                if exitCode == 0 {
                    completion(.success(stdout.trimmingCharacters(in: .whitespacesAndNewlines)))
                } else {
                    let message = stderr.trimmingCharacters(in: .whitespacesAndNewlines)
                    completion(.failure(CodexRPCError(
                        code: exitCode,
                        message: message.isEmpty ? "git status 退出码 \(exitCode)" : message,
                        data: value
                    )))
                }
            }
        }
    }

    func writeConfigValue(
        keyPath: String,
        value: Any,
        mergeStrategy: String = "replace",
        reloadUserConfig: Bool = true,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        let edit: [String: Any] = [
            "keyPath": keyPath,
            "mergeStrategy": mergeStrategy,
            "value": value,
        ]
        request(
            method: "config/batchWrite",
            params: ["edits": [edit], "reloadUserConfig": reloadUserConfig]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func writeConfigValues(
        edits: [[String: Any]],
        reloadUserConfig: Bool = true,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(
            method: "config/batchWrite",
            params: ["edits": edits, "reloadUserConfig": reloadUserConfig]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func setPluginEnabled(
        pluginID: String,
        enabled: Bool,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(
            method: "config/batchWrite",
            params: [
                "edits": [[
                    "keyPath": "plugins.\(pluginID).enabled",
                    "value": enabled,
                    "mergeStrategy": "upsert",
                ]],
                "reloadUserConfig": true,
            ]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func setAppEnabled(
        appID: String,
        enabled: Bool,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(
            method: "config/batchWrite",
            params: [
                "edits": [[
                    "keyPath": "apps.\(appID).enabled",
                    "value": enabled,
                    "mergeStrategy": "upsert",
                ]],
                "reloadUserConfig": true,
            ]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func listApps(
        limit: Int = 100,
        forceRefetch: Bool = false,
        completion: @escaping (Result<[[String: Any]], Error>) -> Void
    ) {
        request(
            method: "app/list",
            params: ["limit": limit, "forceRefetch": forceRefetch]
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let apps = dictionary["data"] as? [[String: Any]] else {
                    completion(.failure(CodexRPCError(code: nil, message: "app/list 返回格式无效", data: value)))
                    return
                }
                completion(.success(apps))
            }
        }
    }

    func listHooks(
        threadID: String? = nil,
        cwds: [String] = [],
        completion: @escaping (Result<[CodexHookInfo], Error>) -> Void
    ) {
        var params: [String: Any] = [:]
        if let threadID, !threadID.isEmpty {
            params["threadId"] = threadID
        } else if !cwds.isEmpty {
            params["cwds"] = cwds
        }
        request(method: "hooks/list", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let entries = dictionary["data"] as? [[String: Any]] else {
                    completion(.failure(CodexRPCError(code: nil, message: "hooks/list 返回格式错误", data: value)))
                    return
                }
                var hooks: [CodexHookInfo] = []
                for entry in entries {
                    let rows = entry["hooks"] as? [[String: Any]] ?? []
                    for row in rows {
                        guard let key = row["key"] as? String, !key.isEmpty else { continue }
                        let command: String
                        if let rawCommand = row["command"] as? String, !rawCommand.isEmpty {
                            command = rawCommand
                        } else if let server = row["server"] as? String,
                                  let tool = row["tool"] as? String {
                            command = "\(server).\(tool)"
                        } else {
                            command = (row["tool"] as? String)
                                ?? (row["handlerType"] as? String)
                                ?? ""
                        }
                        hooks.append(CodexHookInfo(
                            id: key,
                            eventName: (row["eventName"] as? String) ?? "",
                            command: command,
                            sourcePath: (row["sourcePath"] as? String) ?? "",
                            enabled: (row["enabled"] as? Bool) ?? false,
                            isManaged: (row["isManaged"] as? Bool) ?? false,
                            currentHash: (row["currentHash"] as? String) ?? "",
                            trustStatus: (row["trustStatus"] as? String) ?? ""
                        ))
                    }
                }
                completion(.success(hooks))
            }
        }
    }

    func setHookEnabled(
        key: String,
        enabled: Bool,
        trustedHash: String? = nil,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        var state: [String: Any] = ["enabled": enabled]
        if enabled, let trustedHash, !trustedHash.isEmpty {
            state["trusted_hash"] = trustedHash
        }
        let edit: [String: Any] = [
            "keyPath": "hooks.state",
            "value": [key: state],
            "mergeStrategy": "upsert",
        ]
        request(
            method: "config/batchWrite",
            params: ["edits": [edit], "reloadUserConfig": true]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func unsubscribeThread(threadID: String, completion: @escaping (Result<Any, Error>) -> Void) {
        request(method: "thread/unsubscribe", params: ["threadId": threadID], completion: completion)
    }

    func shellCommand(threadID: String, command: String, completion: @escaping (Result<Any, Error>) -> Void) {
        request(
            method: "thread/shellCommand",
            params: ["threadId": threadID, "command": command],
            completion: completion
        )
    }

    func readFile(path: String, completion: @escaping (Result<Data, Error>) -> Void) {
        request(method: "fs/readFile", params: ["path": path]) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let encoded = dictionary["dataBase64"] as? String,
                      let data = Data(base64Encoded: encoded) else {
                    completion(.failure(CodexRPCError(code: nil, message: "fs/readFile 返回格式无效", data: value)))
                    return
                }
                completion(.success(data))
            }
        }
    }

    func readDirectory(path: String, completion: @escaping (Result<[String: Any], Error>) -> Void) {
        request(method: "fs/readDirectory", params: ["path": path]) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any] else {
                    completion(.failure(CodexRPCError(code: nil, message: "fs/readDirectory 返回格式无效", data: value)))
                    return
                }
                completion(.success(dictionary))
            }
        }
    }

    func conversationSummary(
        threadID: String,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    ) {
        request(method: "getConversationSummary", params: ["conversationId": threadID]) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let summary = dictionary["summary"] as? [String: Any] else {
                    completion(.failure(CodexRPCError(code: nil, message: "getConversationSummary 返回格式无效", data: value)))
                    return
                }
                completion(.success(summary))
            }
        }
    }

    func fuzzyFileSearch(
        query: String,
        roots: [String],
        completion: @escaping (Result<[[String: Any]], Error>) -> Void
    ) {
        guard !roots.isEmpty else {
            completion(.success([]))
            return
        }
        request(
            method: "fuzzyFileSearch",
            params: [
                "query": query,
                "roots": roots,
                "cancellationToken": "chatgpt-plus-mention",
            ],
            timeout: 12
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let rows = dictionary["files"] as? [[String: Any]] else {
                    completion(.failure(CodexRPCError(code: nil, message: "fuzzyFileSearch 返回格式无效", data: value)))
                    return
                }
                let files: [[String: Any]] = rows.compactMap { row in
                    guard let rawPath = row["path"] as? String, !rawPath.isEmpty else { return nil }
                    let root = (row["root"] as? String) ?? ""
                    let absolutePath: String
                    if rawPath.hasPrefix("/") {
                        absolutePath = rawPath
                    } else if !root.isEmpty {
                        absolutePath = (root as NSString).appendingPathComponent(rawPath)
                    } else {
                        absolutePath = rawPath
                    }
                    return [
                        "path": rawPath,
                        "absolutePath": absolutePath,
                        "root": root,
                        "fileName": (row["fileName"] as? String) ?? (rawPath as NSString).lastPathComponent,
                        "matchType": (row["matchType"] as? String) ?? "file",
                        "score": (row["score"] as? NSNumber)?.intValue ?? 0,
                    ]
                }
                completion(.success(files))
            }
        }
    }

    func renameThread(threadID: String, name: String, completion: @escaping (Result<Any, Error>) -> Void) {
        request(method: "thread/name/set", params: ["threadId": threadID, "name": name], completion: completion)
    }

    func listSkills(
        cwds: [String] = [],
        forceReload: Bool = true,
        completion: @escaping (Result<[CodexSkillInfo], Error>) -> Void
    ) {
        var params: [String: Any] = ["forceReload": forceReload]
        if !cwds.isEmpty {
            params["cwds"] = cwds
        }
        request(method: "skills/list", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                completion(.success(CodexCapabilityParser.parseSkills(value)))
            }
        }
    }

    func setSkillsExtraRoots(_ roots: [String], completion: @escaping (Result<Any, Error>) -> Void) {
        request(method: "skills/extraRoots/set", params: ["extraRoots": roots], completion: completion)
    }

    func setSkillEnabled(
        name: String,
        path: String?,
        enabled: Bool,
        completion: @escaping (Result<Any, Error>) -> Void
    ) {
        // skills/config/write accepts exactly one selector. Sending both is rejected by app-server.
        let params: [String: Any]
        if let path, !path.isEmpty {
            params = ["path": path, "enabled": enabled]
        } else {
            params = ["name": name, "enabled": enabled]
        }
        request(method: "skills/config/write", params: params, completion: completion)
    }

    func installedPlugins(completion: @escaping (Result<[CodexPluginInfo], Error>) -> Void) {
        request(method: "plugin/installed", params: [:]) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                completion(.success(CodexCapabilityParser.parsePlugins(value)))
            }
        }
    }

    func listPlugins(
        forceRefetch: Bool = false,
        completion: @escaping (Result<[CodexPluginInfo], Error>) -> Void
    ) {
        request(method: "plugin/list", params: ["forceRefetch": forceRefetch]) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                completion(.success(CodexCapabilityParser.parsePlugins(value)))
            }
        }
    }

    func installPlugin(
        name: String,
        marketplacePath: String? = nil,
        remoteMarketplaceName: String? = nil,
        completion: @escaping (Result<Any, Error>) -> Void
    ) {
        var params: [String: Any] = ["pluginName": name]
        if let marketplacePath, !marketplacePath.isEmpty {
            params["marketplacePath"] = NSString(string: marketplacePath).expandingTildeInPath
        }
        if let remoteMarketplaceName, !remoteMarketplaceName.isEmpty {
            params["remoteMarketplaceName"] = remoteMarketplaceName
        }
        params["installAttemptId"] = UUID().uuidString.lowercased()
        request(method: "plugin/install", params: params, completion: completion)
    }

    func reconcilePlugins(completion: @escaping (Result<Any, Error>) -> Void) {
        request(method: "plugin/reconcile", params: ["reason": "chatgpt-plus-native-refresh"], completion: completion)
    }

    func uninstallPlugin(
        pluginID: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        request(method: "plugin/uninstall", params: ["pluginId": pluginID]) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func addMarketplace(
        source: String,
        refName: String? = nil,
        completion: @escaping (Result<Any, Error>) -> Void
    ) {
        var params: [String: Any] = ["source": source]
        if let refName, !refName.isEmpty {
            params["refName"] = refName
        }
        request(method: "marketplace/add", params: params, completion: completion)
    }

    func listMCPServers(completion: @escaping (Result<[CodexMCPServerInfo], Error>) -> Void) {
        request(
            method: "mcpServerStatus/list",
            params: ["detail": "toolsAndAuthOnly", "limit": 100]
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                completion(.success(CodexCapabilityParser.parseMCPServers(value)))
            }
        }
    }

    func mcpOAuthLogin(
        name: String,
        threadID: String? = nil,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        var params: [String: Any] = ["name": name]
        if let threadID, !threadID.isEmpty { params["threadId"] = threadID }
        request(method: "mcpServer/oauth/login", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let url = dictionary["authorizationUrl"] as? String,
                      !url.isEmpty else {
                    completion(.failure(CodexRPCError(code: nil, message: "mcpServer/oauth/login 未返回授权地址", data: value)))
                    return
                }
                completion(.success(url))
            }
        }
    }

    func reloadMCPServers(completion: @escaping (Result<Any, Error>) -> Void) {
        request(method: "config/mcpServer/reload", params: [:], completion: completion)
    }

    func writeMCPConfig(
        name: String,
        value: [String: Any],
        completion: @escaping (Result<Any, Error>) -> Void
    ) {
        let edit: [String: Any] = [
            "keyPath": "mcp_servers.\(name)",
            "mergeStrategy": "replace",
            "value": value,
        ]
        request(
            method: "config/batchWrite",
            params: [
                "edits": [edit],
                "reloadUserConfig": true,
            ],
            completion: completion
        )
    }

    func listProjects(
        limit: Int = 100,
        completion: @escaping (Result<[LocalProject], Error>) -> Void
    ) {
        request(method: "project/list", params: ["limit": limit]) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let rawProjects = dictionary["data"] as? [Any] else {
                    completion(.failure(CodexRPCError(code: nil, message: "project/list 返回格式无效", data: value)))
                    return
                }
                let parsed = rawProjects.enumerated().compactMap { index, raw -> LocalProject? in
                    self.parseProject(raw, position: index)
                }
                completion(.success(parsed))
            }
        }
    }

    func createProject(
        name: String,
        roots: [String],
        idempotencyKey: String = UUID().uuidString.lowercased(),
        completion: @escaping (Result<LocalProject, Error>) -> Void
    ) {
        let params: [String: Any] = [
            "name": name,
            "roots": roots.map { ["path": $0] },
            "idempotencyKey": idempotencyKey,
        ]
        request(method: "project/create", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let project = self.parseProject(dictionary["project"], position: 0) else {
                    completion(.failure(CodexRPCError(code: nil, message: "project/create 返回格式无效", data: value)))
                    return
                }
                completion(.success(project))
            }
        }
    }

    func updateProject(
        projectID: String,
        name: String? = nil,
        roots: [String]? = nil,
        completion: @escaping (Result<LocalProject, Error>) -> Void
    ) {
        var params: [String: Any] = ["projectId": projectID]
        if let name { params["name"] = name }
        if let roots { params["roots"] = roots.map { ["path": $0] } }
        request(method: "project/update", params: params) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let value):
                guard let dictionary = value as? [String: Any],
                      let project = self.parseProject(dictionary["project"], position: 0) else {
                    completion(.failure(CodexRPCError(code: nil, message: "project/update 返回格式无效", data: value)))
                    return
                }
                completion(.success(project))
            }
        }
    }

    func deleteProject(projectID: String, completion: @escaping (Result<Void, Error>) -> Void) {
        request(method: "project/delete", params: ["projectId": projectID]) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    func updateThreadProject(
        threadID: String,
        projectID: String?,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        let projectValue = projectID ?? ""
        request(
            method: "thread/metadata/update",
            params: ["threadId": threadID, "projectId": projectValue]
        ) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success: completion(.success(()))
            }
        }
    }

    private func parseProject(_ value: Any?, position: Int) -> LocalProject? {
        guard let dictionary = value as? [String: Any],
              let id = dictionary["id"] as? String,
              let name = dictionary["name"] as? String else {
            return nil
        }
        let rawRoots = dictionary["roots"] as? [[String: Any]] ?? []
        let roots = rawRoots.compactMap { $0["path"] as? String }
        let createdAt = (dictionary["createdAt"] as? NSNumber)?.int64Value ?? 0
        let updatedAt = (dictionary["updatedAt"] as? NSNumber)?.int64Value ?? 0
        return LocalProject(
            id: id,
            name: name,
            roots: roots,
            position: position,
            createdAtMs: createdAt,
            updatedAtMs: updatedAt
        )
    }

    func request(
        method: String,
        params: [String: Any] = [:],
        timeout: TimeInterval = 30,
        completion: @escaping (Result<Any, Error>) -> Void
    ) {
        lock.lock()
        guard let process, process.isRunning else {
            lock.unlock()
            completion(.failure(CodexRPCError(code: nil, message: "codex app-server 未运行", data: nil)))
            return
        }
        let id = nextRequestID
        nextRequestID += 1
        let call = PendingCall(completion: completion)
        pending[id] = call
        lock.unlock()

        let timer = DispatchWorkItem { [weak self] in
            self?.timeoutRequest(id: id, method: method)
        }
        call.timer = timer
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + timeout, execute: timer)

        do {
            try writeJSONObject(["id": id, "method": method, "params": params])
        } catch {
            lock.lock()
            let removed = pending.removeValue(forKey: id)
            lock.unlock()
            removed?.timer?.cancel()
            completion(.failure(CodexRPCError(code: nil, message: "发送 JSON-RPC 请求失败: \(error.localizedDescription)", data: nil)))
        }
    }

    func notify(method: String, params: [String: Any] = [:]) {
        try? writeJSONObject(["method": method, "params": params])
    }

    func respond(id: Any, result: Any) {
        try? writeJSONObject(["id": id, "result": result])
    }

    func respondError(id: Any, code: Int, message: String) {
        try? writeJSONObject([
            "id": id,
            "error": [
                "code": code,
                "message": message,
            ],
        ])
    }

    private func writeJSONObject(_ object: [String: Any]) throws {
        guard JSONSerialization.isValidJSONObject(object) else {
            throw CodexRPCError(code: nil, message: "JSON 对象无效", data: nil)
        }
        var data = try JSONSerialization.data(withJSONObject: object, options: [])
        data.append(0x0A)

        lock.lock()
        let inputHandle = stdinPipe?.fileHandleForWriting
        lock.unlock()
        guard let inputHandle else {
            throw CodexRPCError(code: nil, message: "stdin 管道不可用", data: nil)
        }
        try inputHandle.write(contentsOf: data)
    }

    private func timeoutRequest(id: Int, method: String) {
        lock.lock()
        let call = pending.removeValue(forKey: id)
        lock.unlock()
        guard let call else { return }
        callbackQueue.async {
            call.completion(.failure(CodexRPCError(code: nil, message: "请求超时: \(method)", data: nil)))
        }
    }

    private func consumeStdout(_ data: Data) {
        lock.lock()
        stdoutBuffer.append(data)
        var lines: [Data] = []
        while let newlineIndex = stdoutBuffer.firstIndex(of: 0x0A) {
            let line = stdoutBuffer.subdata(in: 0..<newlineIndex)
            stdoutBuffer.removeSubrange(0...newlineIndex)
            if !line.isEmpty {
                lines.append(line)
            }
        }
        lock.unlock()

        for line in lines {
            processLine(line)
        }
    }

    private func consumeStderr(_ text: String) {
        lock.lock()
        stderrBuffer += text
        if stderrBuffer.count > 24_000 {
            stderrBuffer = String(stderrBuffer.suffix(24_000))
        }
        let snapshot = stderrBuffer
        lock.unlock()
        callbackQueue.async { [weak self] in
            self?.onStderr?(snapshot)
        }
    }

    private func processLine(_ line: Data) {
        guard let object = try? JSONSerialization.jsonObject(with: line, options: []),
              let message = object as? [String: Any] else {
            return
        }

        if let method = message["method"] as? String {
            let params = message["params"] as? [String: Any] ?? [:]
            if let id = message["id"] {
                callbackQueue.async { [weak self] in
                    guard let self else { return }
                    if let handler = self.onServerRequest {
                        handler(id, method, params)
                    } else {
                        self.respondError(id: id, code: -32601, message: "Unsupported server request: \(method)")
                    }
                }
            } else {
                callbackQueue.async { [weak self] in
                    self?.onNotification?(method, params)
                }
            }
            return
        }

        guard let number = message["id"] as? NSNumber else { return }
        let id = number.intValue

        lock.lock()
        let call = pending.removeValue(forKey: id)
        lock.unlock()
        guard let call else { return }
        call.timer?.cancel()

        if let errorObject = message["error"] as? [String: Any] {
            let error = CodexRPCError(
                code: (errorObject["code"] as? NSNumber)?.intValue,
                message: (errorObject["message"] as? String) ?? "未知 JSON-RPC 错误",
                data: errorObject["data"]
            )
            callbackQueue.async { call.completion(.failure(error)) }
        } else {
            callbackQueue.async { call.completion(.success(message["result"] ?? NSNull())) }
        }
    }

    private func handleExit(status: Int32) {
        lock.lock()
        process = nil
        stdinPipe = nil
        stdoutPipe = nil
        stderrPipe = nil
        let calls = pending.values
        pending.removeAll()
        let stderrSnapshot = stderrBuffer
        lock.unlock()

        for call in calls {
            call.timer?.cancel()
            let error = CodexRPCError(
                code: nil,
                message: "codex app-server 已退出 (status=\(status))\(stderrSnapshot.isEmpty ? "" : "\n\(stderrSnapshot)")",
                data: nil
            )
            callbackQueue.async { call.completion(.failure(error)) }
        }
        callbackQueue.async { [weak self] in
            self?.onExit?(status)
        }
    }

    deinit {
        stop()
    }
}
