import Darwin
import Foundation
import SQLite3

private let oauthBridgeSQLiteTransient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

struct OAuthBridgeModelInfo: Codable, Equatable, Identifiable {
    var model: String
    var displayName: String
    var contextWindow: Int?
    var inputModalities: [String]
    var reasoningLevels: [String]
    var defaultReasoningLevel: String?
    var supportsParallelToolCalls: Bool

    var id: String { model }
}

struct OAuthBridgeServiceConfig: Codable, Equatable, Identifiable {
    var id: String
    var name: String
    var host: String
    var port: Int
    var apiKey: String
    var nodePath: String
    var scriptPath: String
    var workingDirectory: String
    var launchAgentLabel: String
    var stdoutPath: String
    var stderrPath: String
    var autoStart: Bool
    var defaultModel: String
    var upstreamBaseUrl: String
    var ccSwitchProviderId: String
    var ccSwitchProviderName: String
    var cachedModels: [OAuthBridgeModelInfo]
    var modelsUpdatedAt: Double?
    var ccSwitchAppType: String? = nil
}

struct OAuthBridgeServiceView: Codable, Equatable, Identifiable {
    var id: String
    var name: String
    var ccSwitchAppType: String
    var host: String
    var port: Int
    var url: String
    var apiKeyConfigured: Bool
    var apiKeyHint: String
    var nodePath: String
    var scriptPath: String
    var workingDirectory: String
    var launchAgentLabel: String
    var stdoutPath: String
    var stderrPath: String
    var autoStart: Bool
    var defaultModel: String
    var upstreamBaseUrl: String
    var ccSwitchProviderId: String
    var ccSwitchProviderName: String
    var models: [OAuthBridgeModelInfo]
    var modelsUpdatedAt: Double?
    var loaded: Bool
    var running: Bool
    var pid: Int?
    var launchState: String
    var lastExitCode: Int?
    var reachable: Bool
    var authenticated: Bool
    var oauthEmail: String
    var oauthName: String
    var oauthPlanType: String
    var oauthExpiresAt: Double?
    var oauthError: String
    var error: String
    var linkedProviderExists: Bool
    var linkedProviderCurrent: Bool
    var linkedProviderKeyHealthy: Bool
    var linkedProviderId: String
    var linkedProviderName: String
}

struct OAuthBridgeCCSwitchView: Codable, Equatable {
    var running: Bool
    var proxyPort: Int
    var currentProviderId: String
    var currentProviderName: String
    var totalRequests: Int
    var successRequests: Int
    var failedRequests: Int
    var lastError: String
    var statusError: String
    var appPath: String
    var databasePath: String

    static let empty = OAuthBridgeCCSwitchView(
        running: false,
        proxyPort: 15721,
        currentProviderId: "",
        currentProviderName: "",
        totalRequests: 0,
        successRequests: 0,
        failedRequests: 0,
        lastError: "",
        statusError: "",
        appPath: "/Applications/CC Switch.app",
        databasePath: ""
    )
}

struct OAuthBridgeProviderView: Codable, Equatable, Identifiable {
    var id: String
    var name: String
    var isCurrent: Bool
    var category: String
    var baseURL: String
    var model: String
    var linkedServiceId: String
    var hasAPIKey: Bool
}

struct OAuthBridgeLogView: Codable, Equatable {
    var serviceId: String
    var stream: String
    var text: String
    var error: String
    var updatedAt: Double

    static let loading = OAuthBridgeLogView(serviceId: "", stream: "stdout", text: "", error: "", updatedAt: 0)
}

struct OAuthBridgeSnapshot: Codable, Equatable {
    var loaded: Bool
    var refreshing: Bool
    var operation: String
    var error: String
    var services: [OAuthBridgeServiceView]
    var ccSwitch: OAuthBridgeCCSwitchView
    var providers: [OAuthBridgeProviderView]
    var log: OAuthBridgeLogView?

    static let empty = OAuthBridgeSnapshot(
        loaded: false,
        refreshing: false,
        operation: "",
        error: "",
        services: [],
        ccSwitch: .empty,
        providers: [],
        log: nil
    )
}

private struct OAuthBridgeStoreFile: Codable {
    var version: Int = 1
    var services: [OAuthBridgeServiceConfig]
}

private struct OAuthBridgeError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
    init(_ message: String) { self.message = message }
}

private struct OAuthBridgeProcessResult {
    let status: Int32
    let stdout: String
    let stderr: String
}

private final class OAuthBridgeDataBox {
    private let lock = NSLock()
    private var value = Data()

    func set(_ data: Data) {
        lock.lock()
        value = data
        lock.unlock()
    }

    func get() -> Data {
        lock.lock()
        defer { lock.unlock() }
        return value
    }
}

private struct OAuthBridgeLaunchdState {
    var loaded: Bool
    var running: Bool
    var pid: Int?
    var state: String
    var lastExitCode: Int?
}

private struct OAuthBridgeHTTPResult {
    var status: Int
    var body: [String: Any]
}

private struct OAuthBridgeLiveStatus {
    var reachable: Bool
    var authenticated: Bool
    var email: String
    var name: String
    var planType: String
    var expiresAt: Double?
    var error: String
}

private struct CCSwitchProviderRecord {
    var id: String
    var appType: String
    var name: String
    var category: String
    var isCurrent: Bool
    var settings: [String: Any]
    var meta: [String: Any]

    var authKey: String {
        if appType == "claude" || appType == "claude-desktop" {
            let env = settings["env"] as? [String: Any]
            let value = (env?["ANTHROPIC_AUTH_TOKEN"] as? String)
                ?? (env?["ANTHROPIC_API_KEY"] as? String)
                ?? ""
            return value.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let auth = settings["auth"] as? [String: Any]
        return (auth?["OPENAI_API_KEY"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var configText: String {
        settings["config"] as? String ?? ""
    }

    var baseURL: String {
        if appType == "claude" || appType == "claude-desktop" {
            let env = settings["env"] as? [String: Any]
            return (env?["ANTHROPIC_BASE_URL"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return OAuthBridgeManager.parseTOMLValue(configText, section: "model_providers.custom", key: "base_url") ?? ""
    }

    var model: String {
        if appType == "claude" || appType == "claude-desktop" {
            let env = settings["env"] as? [String: Any]
            if let value = env?["ANTHROPIC_MODEL"] as? String, !value.isEmpty { return value }
            if appType == "claude-desktop",
               let routes = meta["claudeDesktopModelRoutes"] as? [String: Any],
               let route = routes["claude-sonnet-5"] as? [String: Any],
               let value = route["model"] as? String {
                return value
            }
            return ""
        }
        return OAuthBridgeManager.parseTOMLValue(configText, section: "", key: "model") ?? ""
    }

    var models: [OAuthBridgeModelInfo] {
        let parsed = OAuthBridgeManager.parseModelCatalog(settings)
        if !parsed.isEmpty { return parsed }
        guard appType == "claude-desktop",
              let routes = meta["claudeDesktopModelRoutes"] as? [String: Any] else { return [] }
        var seen = Set<String>()
        var result: [OAuthBridgeModelInfo] = []
        for route in routes.values {
            guard let item = route as? [String: Any],
                  let model = item["model"] as? String,
                  !model.isEmpty,
                  seen.insert(model).inserted else { continue }
            result.append(OAuthBridgeModelInfo(
                model: model,
                displayName: (item["labelOverride"] as? String) ?? model,
                contextWindow: nil,
                inputModalities: ["text", "image"],
                reasoningLevels: [],
                defaultReasoningLevel: nil,
                supportsParallelToolCalls: true
            ))
        }
        return result
    }
}

final class OAuthBridgeManager {
    static let supportedCCSwitchAppTypes: Set<String> = ["codex", "claude", "claude-desktop"]
    private let queue = DispatchQueue(label: "local.chatgpt.plus.oauth-bridge.manager", qos: .userInitiated)
    private let servicesFileURL: URL
    private let bridgeConfigDirectory: URL
    private let bridgeLogDirectory: URL
    private let ccSwitchDirectory: URL
    private let ccSwitchBackupDirectory: URL
    private let launchAgentsDirectory: URL
    private var services: [OAuthBridgeServiceConfig] = []
    private var refreshTimer: DispatchSourceTimer?
    private var refreshInFlight = false
    private(set) var snapshot: OAuthBridgeSnapshot = .empty
    var onChange: (() -> Void)?

    static func normalizedCCSwitchAppType(_ raw: String?) -> String {
        let value = String(raw ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return supportedCCSwitchAppTypes.contains(value) ? value : "codex"
    }

    init() {
        let fileManager = FileManager.default
        let home = fileManager.homeDirectoryForCurrentUser
        let support = SIWCAppPaths.supportDirectory
        servicesFileURL = support.appendingPathComponent("oauth-bridge-services.json", isDirectory: false)
        bridgeConfigDirectory = support.appendingPathComponent("oauth-bridges", isDirectory: true)
        bridgeLogDirectory = home.appendingPathComponent("Library/Logs/ChatGPT Plus/oauth-bridges", isDirectory: true)
        ccSwitchDirectory = home.appendingPathComponent(".cc-switch", isDirectory: true)
        ccSwitchBackupDirectory = support.appendingPathComponent("cc-switch-switch-backups", isDirectory: true)
        launchAgentsDirectory = home.appendingPathComponent("Library/LaunchAgents", isDirectory: true)
        prepareDirectories()
        services = loadOrMigrateServices()
        startPolling()
    }

    deinit {
        refreshTimer?.cancel()
    }

    var snapshotDictionary: [String: Any] {
        guard let data = try? JSONEncoder().encode(snapshot),
              let object = try? JSONSerialization.jsonObject(with: data, options: []),
              let dictionary = object as? [String: Any] else {
            return [:]
        }
        return dictionary
    }

    // MARK: - Public actions

    func refreshAll() {
        setRefreshing(true, operation: "")
        queue.async { [weak self] in
            guard let self else { return }
            if self.refreshInFlight { return }
            self.refreshInFlight = true
            defer { self.refreshInFlight = false }
            self.services = self.loadServicesFromDisk()
            let next = self.buildSnapshot(services: self.services, log: nil)
            self.publish(next, completion: nil)
        }
    }

    func saveService(payload: [String: Any], completion: @escaping (Error?) -> Void) {
        DispatchQueue.main.async { [weak self] in
            self?.snapshot.operation = "正在保存桥接服务…"
            self?.onChange?()
        }
        queue.async { [weak self] in
            guard let self else { return }
            do {
                var currentServices = self.loadServicesFromDisk()
                let serviceId = (payload["serviceId"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let existing = serviceId.isEmpty ? nil : currentServices.first(where: { $0.id == serviceId })
                let oldWasLoaded = existing.map { self.launchdState(label: $0.launchAgentLabel).loaded } ?? false
                let service = try self.buildServiceConfig(payload: payload, existing: existing, allServices: currentServices)
                try self.writeServiceConfigFiles(service)
                if let index = currentServices.firstIndex(where: { $0.id == service.id }) {
                    currentServices[index] = service
                } else {
                    currentServices.append(service)
                }
                try self.saveServices(currentServices)
                self.services = currentServices

                if !service.ccSwitchProviderId.isEmpty {
                    let targetAppType = self.ccSwitchAppType(for: service)
                    let existingProvider = try self.loadCCSwitchProviders(appType: targetAppType)
                        .first(where: { $0.id == service.ccSwitchProviderId })
                    var models = service.cachedModels
                    if models.isEmpty, let existingModels = existingProvider?.models, !existingModels.isEmpty {
                        models = existingModels
                    }
                    if models.isEmpty {
                        models = [self.fallbackModel(service.defaultModel)]
                    }
                    try self.upsertProvider(for: service, models: models, existing: existingProvider)
                }

                if oldWasLoaded || existing == nil && service.autoStart {
                    try self.restartServiceInternal(service)
                }

                if payload["applyToCCSwitch"] as? Bool == true,
                   !service.ccSwitchProviderId.isEmpty,
                   self.ccSwitchAppType(for: service) == "codex" {
                    try self.switchCCSwitchProviderInternal(
                        targetProviderId: service.ccSwitchProviderId,
                        forceRestart: true,
                        services: &currentServices
                    )
                    self.services = currentServices
                }

                let next = self.buildSnapshot(services: self.services, log: nil)
                self.publish(next, completion: completion)
            } catch {
                let next = self.buildSnapshot(services: self.services, log: nil, error: error.localizedDescription)
                self.publish(next, completion: completion)
            }
        }
    }

    func deleteService(serviceID: String, completion: @escaping (Error?) -> Void) {
        queue.async { [weak self] in
            guard let self else { return }
            do {
                var currentServices = self.loadServicesFromDisk()
                guard let service = currentServices.first(where: { $0.id == serviceID }) else {
                    throw OAuthBridgeError("找不到要删除的桥接服务")
                }
                let targetAppType = self.ccSwitchAppType(for: service)
                let providers = try self.loadCCSwitchProviders(appType: targetAppType)
                if let provider = self.linkedProvider(for: service, providers: providers), provider.isCurrent {
                    throw OAuthBridgeError("当前 CC Switch 正在使用该桥接供应商，请先切换到其他供应商再删除")
                }
                try? self.stopServiceInternal(service, ignoreFailure: true)
                if !service.ccSwitchProviderId.isEmpty,
                   let provider = providers.first(where: { $0.id == service.ccSwitchProviderId }),
                   self.providerMatchesService(provider, service: service) {
                    _ = try self.backupCCSwitchState(reason: "delete-bridge-provider")
                    try self.deleteCCSwitchProvider(providerID: provider.id, appType: targetAppType)
                }
                try? FileManager.default.removeItem(at: self.bridgeConfigURL(for: service))
                try? FileManager.default.removeItem(at: self.launchAgentPlistURL(for: service))
                currentServices.removeAll { $0.id == serviceID }
                try self.saveServices(currentServices)
                self.services = currentServices
                let next = self.buildSnapshot(services: currentServices, log: nil)
                self.publish(next, completion: completion)
            } catch {
                self.publish(self.buildSnapshot(services: self.services, log: nil, error: error.localizedDescription), completion: completion)
            }
        }
    }

    func startService(serviceID: String, completion: @escaping (Error?) -> Void) {
        mutateService(serviceID: serviceID, operation: "正在启动桥接服务…", completion: completion) { manager, service in
            try manager.startServiceInternal(service)
        }
    }

    func stopService(serviceID: String, completion: @escaping (Error?) -> Void) {
        mutateService(serviceID: serviceID, operation: "正在停止桥接服务…", completion: completion) { manager, service in
            try manager.stopServiceInternal(service, ignoreFailure: false)
        }
    }

    func restartService(serviceID: String, completion: @escaping (Error?) -> Void) {
        mutateService(serviceID: serviceID, operation: "正在重启桥接服务…", completion: completion) { manager, service in
            try manager.restartServiceInternal(service)
        }
    }

    func refreshModels(serviceID: String, completion: @escaping (Error?) -> Void) {
        DispatchQueue.main.async { [weak self] in
            self?.snapshot.operation = "正在刷新模型目录…"
            self?.onChange?()
        }
        queue.async { [weak self] in
            guard let self else { return }
            do {
                var currentServices = self.loadServicesFromDisk()
                guard let index = currentServices.firstIndex(where: { $0.id == serviceID }) else {
                    throw OAuthBridgeError("找不到桥接服务")
                }
                var service = currentServices[index]
                let models = try self.fetchModelCatalog(for: service)
                guard !models.isEmpty else { throw OAuthBridgeError("桥接服务未返回可用模型") }
                service.cachedModels = models
                service.modelsUpdatedAt = Date().timeIntervalSince1970
                if service.defaultModel.isEmpty || !models.contains(where: { $0.model == service.defaultModel }) {
                    service.defaultModel = models.first?.model ?? service.defaultModel
                }
                currentServices[index] = service
                try self.writeServiceConfigFiles(service)
                try self.saveServices(currentServices)
                self.services = currentServices
                if !service.ccSwitchProviderId.isEmpty {
                    let provider = try self.loadCCSwitchProviders(appType: self.ccSwitchAppType(for: service))
                        .first(where: { $0.id == service.ccSwitchProviderId })
                    try self.upsertProvider(for: service, models: models, existing: provider)
                }
                let next = self.buildSnapshot(services: self.services, log: nil)
                self.publish(next, completion: completion)
            } catch {
                self.publish(self.buildSnapshot(services: self.services, log: nil, error: error.localizedDescription), completion: completion)
            }
        }
    }

    func refreshOAuthSession(serviceID: String, completion: @escaping (Error?) -> Void) {
        DispatchQueue.main.async { [weak self] in
            self?.snapshot.operation = "正在刷新 ChatGPT OAuth 会话…"
            self?.onChange?()
        }
        queue.async { [weak self] in
            guard let self else { return }
            do {
                guard let service = self.services.first(where: { $0.id == serviceID }) else {
                    throw OAuthBridgeError("找不到桥接服务")
                }
                _ = try self.refreshBridgeOAuth(for: service)
                let next = self.buildSnapshot(services: self.services, log: nil)
                self.publish(next, completion: completion)
            } catch {
                self.publish(self.buildSnapshot(services: self.services, log: nil, error: error.localizedDescription), completion: completion)
            }
        }
    }

    func syncProviderForService(serviceID: String, completion: @escaping (Error?) -> Void) {
        queue.async { [weak self] in
            guard let self else { return }
            do {
                let currentServices = self.loadServicesFromDisk()
                guard let service = currentServices.first(where: { $0.id == serviceID }) else {
                    throw OAuthBridgeError("找不到桥接服务")
                }
                try self.writeServiceConfigFiles(service)
                let provider = try self.loadCCSwitchProviders(appType: self.ccSwitchAppType(for: service))
                    .first(where: { $0.id == service.ccSwitchProviderId })
                try self.upsertProvider(for: service, models: service.cachedModels, existing: provider)
                self.services = currentServices
                self.publish(self.buildSnapshot(services: currentServices, log: nil), completion: completion)
            } catch {
                self.publish(self.buildSnapshot(services: self.services, log: nil, error: error.localizedDescription), completion: completion)
            }
        }
    }

    func switchCCSwitchProvider(to providerID: String, forceRestart: Bool = false, completion: @escaping (Error?) -> Void) {
        DispatchQueue.main.async { [weak self] in
            self?.snapshot.operation = "正在切换 CC Switch 供应商…"
            self?.onChange?()
        }
        queue.async { [weak self] in
            guard let self else { return }
            do {
                var currentServices = self.loadServicesFromDisk()
                try self.switchCCSwitchProviderInternal(
                    targetProviderId: providerID,
                    forceRestart: forceRestart,
                    services: &currentServices
                )
                self.services = currentServices
                self.publish(self.buildSnapshot(services: currentServices, log: nil), completion: completion)
            } catch {
                self.publish(self.buildSnapshot(services: self.services, log: nil, error: error.localizedDescription), completion: completion)
            }
        }
    }

    func loadLogs(serviceID: String, stream: String) {
        DispatchQueue.main.async { [weak self] in
            self?.snapshot.log = OAuthBridgeLogView(
                serviceId: serviceID,
                stream: stream,
                text: "正在读取日志…",
                error: "",
                updatedAt: 0
            )
            self?.onChange?()
        }
        queue.async { [weak self] in
            guard let self else { return }
            let path: String?
            if serviceID == "__ccswitch__" || stream == "ccswitch" {
                path = self.ccSwitchDirectory.appendingPathComponent("logs/cc-switch.log").path
            } else if let service = self.services.first(where: { $0.id == serviceID }) {
                path = stream == "stderr" ? service.stderrPath : service.stdoutPath
            } else {
                path = nil
            }
            var text = ""
            var errorMessage = ""
            if let path, !path.isEmpty {
                do {
                    text = try self.readLogTail(path: path)
                } catch {
                    errorMessage = "读取日志失败：\(error.localizedDescription)"
                }
            } else {
                errorMessage = "找不到日志文件"
            }
            let log = OAuthBridgeLogView(
                serviceId: serviceID,
                stream: stream,
                text: text.isEmpty && errorMessage.isEmpty ? "（暂无日志）" : text,
                error: errorMessage,
                updatedAt: Date().timeIntervalSince1970
            )
            self.publish(self.buildSnapshot(services: self.services, log: log), completion: nil)
        }
    }

    func clearLogs() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.snapshot.log = nil
            self.onChange?()
        }
    }

    func refreshRunningSessions() {
        queue.async { [weak self] in
            guard let self else { return }
            let current = self.loadServicesFromDisk()
            for service in current where self.launchdState(label: service.launchAgentLabel).running {
                _ = try? self.refreshBridgeOAuth(for: service)
            }
            self.services = current
            self.publish(self.buildSnapshot(services: current, log: nil), completion: nil)
        }
    }

    // MARK: - Service mutation helpers

    private func mutateService(
        serviceID: String,
        operation: String,
        completion: @escaping (Error?) -> Void,
        action: @escaping (OAuthBridgeManager, OAuthBridgeServiceConfig) throws -> Void
    ) {
        DispatchQueue.main.async { [weak self] in
            self?.snapshot.operation = operation
            self?.onChange?()
        }
        queue.async { [weak self] in
            guard let self else { return }
            do {
                var currentServices = self.loadServicesFromDisk()
                guard let index = currentServices.firstIndex(where: { $0.id == serviceID }) else {
                    throw OAuthBridgeError("找不到桥接服务")
                }
                let service = currentServices[index]
                try action(self, service)
                currentServices[index] = service
                self.services = currentServices
                self.publish(self.buildSnapshot(services: currentServices, log: nil), completion: completion)
            } catch {
                self.publish(self.buildSnapshot(services: self.services, log: nil, error: error.localizedDescription), completion: completion)
            }
        }
    }

    private func startServiceInternal(_ service: OAuthBridgeServiceConfig) throws {
        try writeServiceConfigFiles(service)
        try? stopServiceInternal(service, ignoreFailure: true)
        let plistURL = launchAgentPlistURL(for: service)
        let bootstrap = Self.runProcess("/bin/launchctl", ["bootstrap", "gui/\(getuid())", plistURL.path], timeout: 8)
        guard bootstrap.status == 0 else {
            throw OAuthBridgeError("启动 LaunchAgent 失败：\(Self.compactProcessError(bootstrap))")
        }
        _ = Self.runProcess("/bin/launchctl", ["enable", "gui/\(getuid())/\(service.launchAgentLabel)"], timeout: 4)
        _ = Self.runProcess("/bin/launchctl", ["kickstart", "-k", "gui/\(getuid())/\(service.launchAgentLabel)"], timeout: 5)
        let deadline = Date().addingTimeInterval(8)
        while Date() < deadline {
            if let status = try? fetchLiveStatus(for: service), status.reachable {
                return
            }
            Thread.sleep(forTimeInterval: 0.2)
        }
        try? stopServiceInternal(service, ignoreFailure: true)
        throw OAuthBridgeError("桥接服务未能在本地端口 \(service.port) 上响应")
    }

    private func stopServiceInternal(_ service: OAuthBridgeServiceConfig, ignoreFailure: Bool) throws {
        let result = Self.runProcess(
            "/bin/launchctl",
            ["bootout", "gui/\(getuid())/\(service.launchAgentLabel)"],
            timeout: 5
        )
        if result.status != 0 && !ignoreFailure {
            let state = launchdState(label: service.launchAgentLabel)
            if state.loaded {
                throw OAuthBridgeError("停止桥接服务失败：\(Self.compactProcessError(result))")
            }
        }
        let deadline = Date().addingTimeInterval(4)
        while Date() < deadline && launchdState(label: service.launchAgentLabel).loaded {
            Thread.sleep(forTimeInterval: 0.15)
        }
        if !ignoreFailure && launchdState(label: service.launchAgentLabel).loaded {
            throw OAuthBridgeError("桥接服务仍在运行，未能停止")
        }
    }

    private func restartServiceInternal(_ service: OAuthBridgeServiceConfig) throws {
        try? stopServiceInternal(service, ignoreFailure: true)
        try startServiceInternal(service)
    }

    private func buildServiceConfig(
        payload: [String: Any],
        existing: OAuthBridgeServiceConfig?,
        allServices: [OAuthBridgeServiceConfig]
    ) throws -> OAuthBridgeServiceConfig {
        let name = ((payload["name"] as? String) ?? existing?.name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.count <= 160 else { throw OAuthBridgeError("服务名称不能为空且不能超过 160 个字符") }

        let host = ((payload["host"] as? String) ?? existing?.host ?? "127.0.0.1")
            .trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard ["127.0.0.1", "localhost"].contains(host) else {
            throw OAuthBridgeError("为保证安全，桥接服务仅允许绑定本机回环地址 127.0.0.1 或 localhost")
        }

        let port = Self.intValue(payload["port"]) ?? existing?.port ?? 0
        guard (1024...65535).contains(port) else { throw OAuthBridgeError("端口必须在 1024 到 65535 之间") }
        let proxyPort = (try? readCCSwitchProxyPort()) ?? 15721
        if port == proxyPort { throw OAuthBridgeError("端口 \(port) 已被 CC Switch 本地代理占用") }
        if let duplicate = allServices.first(where: { $0.id != existing?.id && $0.port == port }) {
            throw OAuthBridgeError("端口 \(port) 已被桥接服务“\(duplicate.name)”使用")
        }

        let providedKey = ((payload["apiKey"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let apiKey: String
        if !providedKey.isEmpty {
            apiKey = providedKey
        } else if let existing, !existing.apiKey.isEmpty {
            apiKey = existing.apiKey
        } else {
            apiKey = "local-chatgpt-plus-oauth-\(UUID().uuidString.prefix(8).lowercased())"
        }
        guard apiKey.count >= 8, apiKey.count <= 256,
              !apiKey.unicodeScalars.contains(where: { CharacterSet.whitespacesAndNewlines.contains($0) || CharacterSet.controlCharacters.contains($0) }) else {
            throw OAuthBridgeError("本地密钥需为 8–256 个不含空白或控制字符的字符")
        }

        var nodePath = ((payload["nodePath"] as? String) ?? existing?.nodePath ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if nodePath.isEmpty { nodePath = resolveNodePath() }
        guard FileManager.default.isExecutableFile(atPath: nodePath) else {
            throw OAuthBridgeError("Node 可执行文件不存在：\(nodePath.isEmpty ? "未找到" : nodePath)")
        }

        let scriptPath = ((payload["scriptPath"] as? String) ?? existing?.scriptPath ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !scriptPath.isEmpty, FileManager.default.fileExists(atPath: scriptPath) else {
            throw OAuthBridgeError("bridge.mjs 脚本不存在：\(scriptPath.isEmpty ? "未配置" : scriptPath)")
        }

        let id = existing?.id ?? "oauth-bridge-\(UUID().uuidString.prefix(8).lowercased())"
        let launchAgentLabel = existing?.launchAgentLabel ?? "local.chatgpt.plus.oauth-bridge.\(id)"
        let workingDirectory = existing?.workingDirectory
            ?? (scriptPath as NSString).deletingLastPathComponent
        let stdoutPath = existing?.stdoutPath
            ?? bridgeLogDirectory.appendingPathComponent("\(id).stdout.log").path
        let stderrPath = existing?.stderrPath
            ?? bridgeLogDirectory.appendingPathComponent("\(id).stderr.log").path
        let autoStart = Self.boolValue(payload["autoStart"]) ?? existing?.autoStart ?? true
        let defaultModelInput = ((payload["defaultModel"] as? String) ?? existing?.defaultModel ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let defaultModel = defaultModelInput.isEmpty ? (existing?.cachedModels.first?.model ?? "gpt-6.3-astra") : defaultModelInput

        let rawAppType = ((payload["ccSwitchAppType"] as? String) ?? existing?.ccSwitchAppType ?? "codex")
            .trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let ccSwitchAppType = rawAppType.isEmpty ? "codex" : rawAppType
        guard Self.supportedCCSwitchAppTypes.contains(ccSwitchAppType) else {
            throw OAuthBridgeError("不支持的 CC Switch 目标应用：\(ccSwitchAppType)")
        }

        var upstreamBaseUrl = ((payload["upstreamBaseUrl"] as? String) ?? existing?.upstreamBaseUrl ?? "https://api.openai.com/v1")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        while upstreamBaseUrl.hasSuffix("/") { upstreamBaseUrl.removeLast() }
        guard let upstreamURL = URL(string: upstreamBaseUrl),
              let scheme = upstreamURL.scheme?.lowercased(),
              ["http", "https"].contains(scheme), upstreamURL.host != nil else {
            throw OAuthBridgeError("上游 API 地址无效")
        }

        let providerID = ((payload["ccSwitchProviderId"] as? String) ?? existing?.ccSwitchProviderId ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !providerID.isEmpty {
            guard providerID.count <= 160,
                  !providerID.unicodeScalars.contains(where: { CharacterSet.controlCharacters.contains($0) || CharacterSet.newlines.contains($0) }) else {
                throw OAuthBridgeError("CC Switch 供应商 ID 无效")
            }
            if let conflict = allServices.first(where: {
                $0.id != existing?.id
                    && $0.ccSwitchProviderId == providerID
                    && Self.normalizedCCSwitchAppType($0.ccSwitchAppType) == ccSwitchAppType
            }) {
                throw OAuthBridgeError("CC Switch 供应商 ID 已被桥接服务“\(conflict.name)”使用")
            }
            if let provider = try? loadCCSwitchProviders(appType: ccSwitchAppType).first(where: { $0.id == providerID }) {
                let sameAsExisting = existing?.ccSwitchProviderId == providerID
                let sameEndpoint = Self.normalizedURL(provider.baseURL) == Self.normalizedURL("http://\(host):\(port)/v1")
                    || Self.normalizedURL(provider.baseURL) == Self.normalizedURL("http://\(host):\(port)")
                if !sameAsExisting && !sameEndpoint {
                    throw OAuthBridgeError("CC Switch 中已存在供应商 ID“\(providerID)”，请更换 ID")
                }
            }
        }
        let providerNameInput = ((payload["ccSwitchProviderName"] as? String) ?? existing?.ccSwitchProviderName ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let providerName = providerNameInput.isEmpty ? name : providerNameInput
        let cachedModels = existing?.cachedModels ?? []
        return OAuthBridgeServiceConfig(
            id: id,
            name: name,
            host: host,
            port: port,
            apiKey: apiKey,
            nodePath: nodePath,
            scriptPath: scriptPath,
            workingDirectory: workingDirectory,
            launchAgentLabel: launchAgentLabel,
            stdoutPath: stdoutPath,
            stderrPath: stderrPath,
            autoStart: autoStart,
            defaultModel: defaultModel,
            upstreamBaseUrl: upstreamBaseUrl,
            ccSwitchProviderId: providerID,
            ccSwitchProviderName: providerName,
            cachedModels: cachedModels,
            modelsUpdatedAt: existing?.modelsUpdatedAt,
            ccSwitchAppType: ccSwitchAppType
        )
    }

    // MARK: - Persistence

    private func prepareDirectories() {
        let fileManager = FileManager.default
        for directory in [bridgeConfigDirectory, bridgeLogDirectory, ccSwitchBackupDirectory, launchAgentsDirectory] {
            try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }
    }

    private func loadServicesFromDisk() -> [OAuthBridgeServiceConfig] {
        guard let data = try? Data(contentsOf: servicesFileURL) else { return services }
        if let file = try? JSONDecoder().decode(OAuthBridgeStoreFile.self, from: data) {
            return file.services
        }
        if let list = try? JSONDecoder().decode([OAuthBridgeServiceConfig].self, from: data) {
            return list
        }
        return services
    }

    private func saveServices(_ services: [OAuthBridgeServiceConfig]) throws {
        try FileManager.default.createDirectory(at: servicesFileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(OAuthBridgeStoreFile(services: services))
        try data.write(to: servicesFileURL, options: .atomic)
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: servicesFileURL.path)
    }

    private func loadOrMigrateServices() -> [OAuthBridgeServiceConfig] {
        if FileManager.default.fileExists(atPath: servicesFileURL.path) {
            let loaded = loadServicesFromDisk()
            if !loaded.isEmpty { return loaded }
        }
        let migrated = migrateExistingLaunchAgents()
        if !migrated.isEmpty {
            for service in migrated { try? writeServiceConfigFiles(service) }
            try? saveServices(migrated)
        }
        return migrated
    }

    private func migrateExistingLaunchAgents() -> [OAuthBridgeServiceConfig] {
        let providers = (try? loadCCSwitchProviders()) ?? []
        let fileManager = FileManager.default
        let plistURLs = ((try? fileManager.contentsOfDirectory(
            at: launchAgentsDirectory,
            includingPropertiesForKeys: nil
        )) ?? []).filter {
            $0.lastPathComponent.hasPrefix("local.chatgpt.plus.oauth-bridge")
                && $0.pathExtension == "plist"
        }.sorted { $0.lastPathComponent < $1.lastPathComponent }

        var results: [OAuthBridgeServiceConfig] = []
        for plistURL in plistURLs {
            guard let data = try? Data(contentsOf: plistURL),
                  let plist = (try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)) as? [String: Any] else {
                continue
            }
            let label = (plist["Label"] as? String) ?? plistURL.deletingPathExtension().lastPathComponent
            let arguments = (plist["ProgramArguments"] as? [String]) ?? []
            var nodePath = arguments.first ?? resolveNodePath()
            if !FileManager.default.isExecutableFile(atPath: nodePath) { nodePath = resolveNodePath() }
            let scriptPath = arguments.dropFirst().first(where: { !$0.hasPrefix("--") }) ?? ""
            let configArgumentIndex = arguments.firstIndex(of: "--config")
            let configPath = configArgumentIndex.flatMap { index in
                arguments.indices.contains(index + 1) ? arguments[index + 1] : nil
            }
            let fileConfig = configPath.flatMap { path -> [String: Any]? in
                guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else { return nil }
                return (try? JSONSerialization.jsonObject(with: data, options: [])) as? [String: Any]
            } ?? [:]
            let suffix = label.replacingOccurrences(of: "local.chatgpt.plus.oauth-bridge.", with: "")
            let fallbackID = suffix == "local.chatgpt.plus.oauth-bridge" || suffix.isEmpty
                ? "chatgpt-plus-oauth"
                : suffix
            let serviceID = (fileConfig["serviceId"] as? String) ?? fallbackID
            let host = (fileConfig["host"] as? String) ?? "127.0.0.1"
            let configuredPort = Self.intValue(fileConfig["port"])
            let provider = providers.first(where: { $0.id == serviceID })
                ?? configuredPort.flatMap { configuredPort in
                    providers.first(where: {
                        Self.normalizedURL($0.baseURL) == Self.normalizedURL("http://\(host):\(configuredPort)/v1")
                    })
                }
                ?? providers.first(where: {
                    $0.id == "chatgpt-plus-oauth" || $0.baseURL.contains("127.0.0.1:15722")
                })
            let parsedPort = Self.port(from: provider?.baseURL ?? "") ?? configuredPort ?? 15722
            let port = Self.intValue(fileConfig["port"]) ?? parsedPort
            let apiKey = (fileConfig["apiKey"] as? String)
                ?? (provider?.authKey.isEmpty == false ? provider?.authKey : nil)
                ?? "local-chatgpt-plus-oauth"
            let models = provider?.models ?? []
            let defaultModel = (provider?.model.isEmpty == false ? provider?.model : nil)
                ?? models.first?.model
                ?? "gpt-6.3-astra"
            let workingDirectory = (plist["WorkingDirectory"] as? String)
                ?? (scriptPath.isEmpty ? "" : (scriptPath as NSString).deletingLastPathComponent)
            let stdoutPath = (plist["StandardOutPath"] as? String)
                ?? bridgeLogDirectory.appendingPathComponent("\(serviceID).stdout.log").path
            let stderrPath = (plist["StandardErrorPath"] as? String)
                ?? bridgeLogDirectory.appendingPathComponent("\(serviceID).stderr.log").path
            let name = (fileConfig["serviceName"] as? String)
                ?? (provider?.name.isEmpty == false ? provider?.name : nil)
                ?? "ChatGPT Plus OAuth"
            results.append(OAuthBridgeServiceConfig(
                id: serviceID,
                name: name,
                host: host,
                port: port,
                apiKey: apiKey,
                nodePath: nodePath,
                scriptPath: scriptPath,
                workingDirectory: workingDirectory,
                launchAgentLabel: label,
                stdoutPath: stdoutPath,
                stderrPath: stderrPath,
                autoStart: (plist["RunAtLoad"] as? Bool) ?? true,
                defaultModel: defaultModel,
                upstreamBaseUrl: (fileConfig["upstreamBaseUrl"] as? String) ?? "https://api.openai.com/v1",
                ccSwitchProviderId: provider?.id ?? "",
                ccSwitchProviderName: provider?.name ?? name,
                cachedModels: models,
                modelsUpdatedAt: nil
            ))
        }
        return results
    }

    private func bridgeConfigURL(for service: OAuthBridgeServiceConfig) -> URL {
        bridgeConfigDirectory.appendingPathComponent("\(service.id).json", isDirectory: false)
    }

    private func launchAgentPlistURL(for service: OAuthBridgeServiceConfig) -> URL {
        launchAgentsDirectory.appendingPathComponent("\(service.launchAgentLabel).plist", isDirectory: false)
    }

    private func writeServiceConfigFiles(_ service: OAuthBridgeServiceConfig) throws {
        prepareDirectories()
        let config: [String: Any] = [
            "serviceId": service.id,
            "serviceName": service.name,
            "host": service.host,
            "port": service.port,
            "apiKey": service.apiKey,
            "upstreamBaseUrl": service.upstreamBaseUrl,
            "appBinary": "/Applications/ChatGPT Plus.app/Contents/MacOS/ChatGPTPlusNative",
        ]
        let configData = try JSONSerialization.data(withJSONObject: config, options: [.prettyPrinted])
        let configURL = bridgeConfigURL(for: service)
        try configData.write(to: configURL, options: .atomic)
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: configURL.path)

        let plist: [String: Any] = [
            "Label": service.launchAgentLabel,
            "ProgramArguments": [service.nodePath, service.scriptPath, "--config", configURL.path],
            "WorkingDirectory": service.workingDirectory,
            "RunAtLoad": service.autoStart,
            "KeepAlive": true,
            "StandardOutPath": service.stdoutPath,
            "StandardErrorPath": service.stderrPath,
            "ProcessType": "Interactive",
        ]
        let plistData = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        let plistURL = launchAgentPlistURL(for: service)
        try plistData.write(to: plistURL, options: .atomic)
        try? FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: plistURL.path)
    }

    // MARK: - Runtime state

    private func launchdState(label: String) -> OAuthBridgeLaunchdState {
        let result = Self.runProcess(
            "/bin/launchctl",
            ["print", "gui/\(getuid())/\(label)"],
            timeout: 3
        )
        guard result.status == 0 else {
            return OAuthBridgeLaunchdState(loaded: false, running: false, pid: nil, state: "not_loaded", lastExitCode: nil)
        }
        var state = "loaded"
        var pid: Int?
        var lastExitCode: Int?
        for line in result.stdout.split(separator: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("state = ") {
                state = String(trimmed.dropFirst("state = ".count))
            } else if trimmed.hasPrefix("pid = ") {
                pid = Int(trimmed.dropFirst("pid = ".count))
            } else if trimmed.hasPrefix("last exit code = ") {
                lastExitCode = Int(trimmed.dropFirst("last exit code = ".count))
            }
        }
        let running = pid != nil || state == "running"
        return OAuthBridgeLaunchdState(loaded: true, running: running, pid: pid, state: state, lastExitCode: lastExitCode)
    }

    private func fetchLiveStatus(for service: OAuthBridgeServiceConfig) throws -> OAuthBridgeLiveStatus {
        let url = serviceURL(service).appendingPathComponent("status")
        let result = try Self.httpJSON(url: url, bearer: service.apiKey, timeout: 2.5)
        let body = result.body
        if result.status == 401 {
            return OAuthBridgeLiveStatus(
                reachable: true,
                authenticated: false,
                email: "",
                name: "",
                planType: "",
                expiresAt: nil,
                error: "本地密钥不匹配"
            )
        }
        let authenticated = (body["authenticated"] as? Bool) ?? false
        let expiresAt = (body["expiresAt"] as? NSNumber)?.doubleValue
        let oauthError = (body["oauthError"] as? String) ?? (body["error"] as? String) ?? ""
        return OAuthBridgeLiveStatus(
            reachable: true,
            authenticated: authenticated,
            email: (body["email"] as? String) ?? "",
            name: (body["name"] as? String) ?? "",
            planType: (body["planType"] as? String) ?? "",
            expiresAt: expiresAt,
            error: oauthError
        )
    }

    private func fetchModelCatalog(for service: OAuthBridgeServiceConfig) throws -> [OAuthBridgeModelInfo] {
        let url = serviceURL(service).appendingPathComponent("catalog")
        let result = try Self.httpJSON(url: url, bearer: service.apiKey, timeout: 20)
        guard result.status == 200 else {
            let message = Self.errorMessage(from: result.body) ?? "HTTP \(result.status)"
            throw OAuthBridgeError("刷新模型失败：\(message)")
        }
        let list = (result.body["models"] as? [[String: Any]]) ?? []
        return list.compactMap { item -> OAuthBridgeModelInfo? in
            guard let model = item["model"] as? String, !model.isEmpty else { return nil }
            let contextWindow = (item["contextWindow"] as? NSNumber)?.intValue
            let modalities = (item["inputModalities"] as? [String]) ?? ["text", "image"]
            let levels = (item["reasoningLevels"] as? [String]) ?? []
            let defaultLevel = item["defaultReasoningLevel"] as? String
            let supportsParallel = (item["supportsParallelToolCalls"] as? Bool) ?? true
            return OAuthBridgeModelInfo(
                model: model,
                displayName: (item["displayName"] as? String) ?? model,
                contextWindow: contextWindow,
                inputModalities: modalities,
                reasoningLevels: levels,
                defaultReasoningLevel: defaultLevel,
                supportsParallelToolCalls: supportsParallel
            )
        }
    }

    private func refreshBridgeOAuth(for service: OAuthBridgeServiceConfig) throws -> OAuthBridgeLiveStatus {
        let url = serviceURL(service).appendingPathComponent("oauth").appendingPathComponent("refresh")
        let result = try Self.httpJSON(url: url, method: "POST", bearer: service.apiKey, timeout: 25)
        guard result.status == 200, (result.body["authenticated"] as? Bool) == true else {
            let message = Self.errorMessage(from: result.body) ?? "ChatGPT OAuth 会话刷新失败"
            throw OAuthBridgeError(message)
        }
        return try fetchLiveStatus(for: service)
    }

    private func buildSnapshot(
        services: [OAuthBridgeServiceConfig],
        log: OAuthBridgeLogView?,
        error: String = ""
    ) -> OAuthBridgeSnapshot {
        let proxyPort = (try? readCCSwitchProxyPort()) ?? 15721
        let ccSwitchStatus = readCCSwitchProxyStatus(port: proxyPort)
        let targetAppTypes = Set(["codex"] + services.map { Self.normalizedCCSwitchAppType($0.ccSwitchAppType) })
        var providerBuckets: [String: [CCSwitchProviderRecord]] = [:]
        for targetAppType in targetAppTypes {
            providerBuckets[targetAppType] = (try? loadCCSwitchProviders(appType: targetAppType)) ?? []
        }
        var providers = providerBuckets["codex"] ?? []

        if ccSwitchStatus.running {
            for service in services where !service.ccSwitchProviderId.isEmpty {
                let targetAppType = ccSwitchAppType(for: service)
                guard let bucket = providerBuckets[targetAppType],
                      let index = bucket.firstIndex(where: { $0.id == service.ccSwitchProviderId }),
                      bucket[index].isCurrent || (targetAppType == "codex" && ccSwitchStatus.currentProviderId == service.ccSwitchProviderId),
                      bucket[index].authKey != service.apiKey,
                      providerMatchesService(bucket[index], service: service) else {
                    continue
                }
                do {
                    try Self.updateProviderAuthKey(
                        databasePath: ccSwitchDBURL.path,
                        providerID: service.ccSwitchProviderId,
                        appType: targetAppType,
                        apiKey: service.apiKey
                    )
                    providerBuckets[targetAppType] = try loadCCSwitchProviders(appType: targetAppType)
                    if targetAppType == "codex" {
                        providers = providerBuckets[targetAppType] ?? []
                    }
                } catch {
                    // Keep the stale provider visible; the next explicit refresh or switch repairs it.
                }
            }
        }

        let serviceViews = services.map { service -> OAuthBridgeServiceView in
            let launchd = self.launchdState(label: service.launchAgentLabel)
            let targetAppType = self.ccSwitchAppType(for: service)
            let linked = self.linkedProvider(for: service, providers: providerBuckets[targetAppType] ?? [])
            let live: OAuthBridgeLiveStatus?
            if launchd.loaded {
                live = try? self.fetchLiveStatus(for: service)
            } else {
                live = nil
            }
            let models = service.cachedModels.isEmpty ? (linked?.models ?? []) : service.cachedModels
            var serviceError = ""
            if launchd.loaded && !launchd.running {
                serviceError = "服务已加载但当前未运行"
            } else if !launchd.loaded {
                serviceError = "服务未启动"
            } else if live?.reachable == false {
                serviceError = "本地端口未响应"
            }
            let linkedExists = linked != nil
            let linkedCurrent = linked?.isCurrent == true
                || (targetAppType == "codex" && ccSwitchStatus.currentProviderId == service.ccSwitchProviderId && !service.ccSwitchProviderId.isEmpty)
            let keyHealthy = linked.map { $0.authKey == service.apiKey } ?? false
            return OAuthBridgeServiceView(
                id: service.id,
                name: service.name,
                ccSwitchAppType: targetAppType,
                host: service.host,
                port: service.port,
                url: self.serviceURL(service).absoluteString,
                apiKeyConfigured: !service.apiKey.isEmpty,
                apiKeyHint: Self.keyHint(service.apiKey),
                nodePath: service.nodePath,
                scriptPath: service.scriptPath,
                workingDirectory: service.workingDirectory,
                launchAgentLabel: service.launchAgentLabel,
                stdoutPath: service.stdoutPath,
                stderrPath: service.stderrPath,
                autoStart: service.autoStart,
                defaultModel: service.defaultModel,
                upstreamBaseUrl: service.upstreamBaseUrl,
                ccSwitchProviderId: service.ccSwitchProviderId,
                ccSwitchProviderName: service.ccSwitchProviderName,
                models: models,
                modelsUpdatedAt: service.modelsUpdatedAt,
                loaded: launchd.loaded,
                running: launchd.running,
                pid: launchd.pid,
                launchState: launchd.state,
                lastExitCode: launchd.lastExitCode,
                reachable: live?.reachable ?? false,
                authenticated: live?.authenticated ?? false,
                oauthEmail: live?.email ?? "",
                oauthName: live?.name ?? "",
                oauthPlanType: live?.planType ?? "",
                oauthExpiresAt: live?.expiresAt,
                oauthError: live?.error ?? "",
                error: serviceError,
                linkedProviderExists: linkedExists,
                linkedProviderCurrent: linkedCurrent,
                linkedProviderKeyHealthy: keyHealthy,
                linkedProviderId: linked?.id ?? service.ccSwitchProviderId,
                linkedProviderName: linked?.name ?? service.ccSwitchProviderName
            )
        }

        let providerViews = providers.map { provider -> OAuthBridgeProviderView in
            let service = services.first(where: {
                $0.ccSwitchProviderId == provider.id
                    || Self.normalizedURL($0.host.isEmpty ? "" : "http://\($0.host):\($0.port)/v1") == Self.normalizedURL(provider.baseURL)
            })
            return OAuthBridgeProviderView(
                id: provider.id,
                name: provider.name,
                isCurrent: provider.isCurrent || ccSwitchStatus.currentProviderId == provider.id,
                category: provider.category,
                baseURL: provider.baseURL,
                model: provider.model,
                linkedServiceId: service?.id ?? "",
                hasAPIKey: !provider.authKey.isEmpty
            )
        }

        let ccView = OAuthBridgeCCSwitchView(
            running: ccSwitchStatus.running,
            proxyPort: ccSwitchStatus.port,
            currentProviderId: ccSwitchStatus.currentProviderId,
            currentProviderName: ccSwitchStatus.currentProviderName,
            totalRequests: ccSwitchStatus.totalRequests,
            successRequests: ccSwitchStatus.successRequests,
            failedRequests: ccSwitchStatus.failedRequests,
            lastError: ccSwitchStatus.lastError,
            statusError: ccSwitchStatus.error,
            appPath: "/Applications/CC Switch.app",
            databasePath: ccSwitchDirectory.appendingPathComponent("cc-switch.db").path
        )
        return OAuthBridgeSnapshot(
            loaded: true,
            refreshing: false,
            operation: "",
            error: error,
            services: serviceViews,
            ccSwitch: ccView,
            providers: providerViews,
            log: log
        )
    }

    private func linkedProvider(for service: OAuthBridgeServiceConfig, providers: [CCSwitchProviderRecord]) -> CCSwitchProviderRecord? {
        if !service.ccSwitchProviderId.isEmpty,
           let provider = providers.first(where: { $0.id == service.ccSwitchProviderId }) {
            return provider
        }
        return providers.first(where: { providerMatchesService($0, service: service) })
    }

    private func publish(_ next: OAuthBridgeSnapshot, completion: ((Error?) -> Void)?) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            var resolved = next
            if resolved.log == nil { resolved.log = self.snapshot.log }
            self.snapshot = resolved
            self.onChange?()
            completion?(resolved.error.isEmpty ? nil : OAuthBridgeError(resolved.error))
        }
    }

    private func setRefreshing(_ refreshing: Bool, operation: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            var next = self.snapshot
            next.refreshing = refreshing
            next.operation = operation
            self.snapshot = next
            self.onChange?()
        }
    }

    private func startPolling() {
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now() + 15, repeating: 15)
        timer.setEventHandler { [weak self] in
            guard let self, !self.refreshInFlight else { return }
            self.refreshInFlight = true
            defer { self.refreshInFlight = false }
            let current = self.loadServicesFromDisk()
            self.services = current
            let next = self.buildSnapshot(services: current, log: nil)
            var previous = OAuthBridgeSnapshot.empty
            DispatchQueue.main.sync { [weak self] in
                previous = self?.snapshot ?? .empty
            }
            if next != previous {
                self.publish(next, completion: nil)
            }
        }
        refreshTimer = timer
        timer.resume()
    }

    // MARK: - CC Switch integration

    private var ccSwitchDBURL: URL {
        ccSwitchDirectory.appendingPathComponent("cc-switch.db", isDirectory: false)
    }

    private var ccSwitchSettingsURL: URL {
        ccSwitchDirectory.appendingPathComponent("settings.json", isDirectory: false)
    }

    private func loadCCSwitchProviders(appType: String = "codex") throws -> [CCSwitchProviderRecord] {
        let normalizedAppType = Self.normalizedCCSwitchAppType(appType)
        let database = try Self.openDatabase(ccSwitchDBURL.path)
        defer { sqlite3_close(database) }
        let sql = """
        SELECT id, name, category, settings_config, meta, is_current
        FROM providers
        WHERE app_type = ?
        ORDER BY CASE WHEN sort_index IS NULL THEN 1 ELSE 0 END, sort_index, name COLLATE NOCASE;
        """
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(database, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            throw OAuthBridgeError(Self.sqliteMessage(database))
        }
        defer { sqlite3_finalize(statement) }
        sqlite3_bind_text(statement, 1, normalizedAppType, -1, oauthBridgeSQLiteTransient)
        var result: [CCSwitchProviderRecord] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            let id = Self.columnText(statement, 0)
            let name = Self.columnText(statement, 1)
            let category = Self.columnText(statement, 2)
            let settingsJSON = Self.columnText(statement, 3)
            let metaJSON = Self.columnText(statement, 4)
            let isCurrent = sqlite3_column_int(statement, 5) != 0
            let settings = (try? JSONSerialization.jsonObject(with: Data(settingsJSON.utf8), options: []) as? [String: Any]) ?? [:]
            let meta = (try? JSONSerialization.jsonObject(with: Data(metaJSON.utf8), options: []) as? [String: Any]) ?? [:]
            result.append(CCSwitchProviderRecord(
                id: id,
                appType: normalizedAppType,
                name: name,
                category: category,
                isCurrent: isCurrent,
                settings: settings,
                meta: meta
            ))
        }
        return result
    }

    private func readCCSwitchProxyPort() throws -> Int {
        let database = try Self.openDatabase(ccSwitchDBURL.path)
        defer { sqlite3_close(database) }
        var statement: OpaquePointer?
        let sql = "SELECT listen_port FROM proxy_config WHERE app_type = 'codex' LIMIT 1;"
        guard sqlite3_prepare_v2(database, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            return 15721
        }
        defer { sqlite3_finalize(statement) }
        if sqlite3_step(statement) == SQLITE_ROW {
            let port = Int(sqlite3_column_int64(statement, 0))
            if port > 0 { return port }
        }
        return 15721
    }

    private func readCCSwitchSettings() -> [String: Any] {
        guard let data = try? Data(contentsOf: ccSwitchSettingsURL),
              let object = try? JSONSerialization.jsonObject(with: data, options: []),
              let dictionary = object as? [String: Any] else {
            return [:]
        }
        return dictionary
    }

    private func writeCCSwitchCurrentProvider(_ providerID: String) throws {
        var settings = readCCSwitchSettings()
        settings["currentProviderCodex"] = providerID
        let data = try JSONSerialization.data(withJSONObject: settings, options: [.prettyPrinted, .withoutEscapingSlashes])
        try data.write(to: ccSwitchSettingsURL, options: .atomic)
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: ccSwitchSettingsURL.path)
    }

    private func readCCSwitchProxyStatus(port: Int) -> (running: Bool, port: Int, currentProviderId: String, currentProviderName: String, totalRequests: Int, successRequests: Int, failedRequests: Int, lastError: String, error: String) {
        let url = URL(string: "http://127.0.0.1:\(port)/status")
        guard let url else {
            return (false, port, "", "", 0, 0, 0, "", "CC Switch 代理端口无效")
        }
        switch Self.httpJSONResult(url: url, timeout: 2.0) {
        case .failure(let error):
            let settings = readCCSwitchSettings()
            let currentID = settings["currentProviderCodex"] as? String ?? ""
            let providerName = (try? loadCCSwitchProviders().first(where: { $0.id == currentID })?.name) ?? ""
            return (false, port, currentID, providerName, 0, 0, 0, "", error.localizedDescription)
        case .success(let result):
            let body = result.body
            let running = (body["running"] as? Bool) ?? (result.status == 200)
            return (
                running,
                Int((body["port"] as? NSNumber)?.intValue ?? port),
                (body["current_provider_id"] as? String) ?? "",
                (body["current_provider"] as? String) ?? "",
                Int((body["total_requests"] as? NSNumber)?.intValue ?? 0),
                Int((body["success_requests"] as? NSNumber)?.intValue ?? 0),
                Int((body["failed_requests"] as? NSNumber)?.intValue ?? 0),
                (body["last_error"] as? String) ?? "",
                ""
            )
        }
    }

    private func selectedClaudeModels(
        for service: OAuthBridgeServiceConfig,
        models: [OAuthBridgeModelInfo]
    ) -> (primary: OAuthBridgeModelInfo, high: OAuthBridgeModelInfo, fast: OAuthBridgeModelInfo) {
        let catalog = models.isEmpty ? [fallbackModel(service.defaultModel)] : models
        let primary = catalog.first(where: { $0.model == service.defaultModel }) ?? catalog[0]
        let high = catalog.first(where: { $0.model == "gpt-6.3-astra" })
            ?? catalog.first(where: { $0.model == "gpt-6.2-sol" })
            ?? catalog.first(where: { $0.model.lowercased().contains("sol") })
            ?? primary
        let fast = catalog.first(where: { $0.model == "gpt-6-luna" })
            ?? catalog.first(where: { $0.model == "gpt-5.6-luna" })
            ?? catalog.first(where: {
                let value = $0.model.lowercased()
                return value.contains("luna") || value.contains("haiku") || value.contains("flash")
            })
            ?? primary
        return (primary, high, fast)
    }

    private func claudeDesktopMeta(
        for service: OAuthBridgeServiceConfig,
        models: [OAuthBridgeModelInfo],
        existing: CCSwitchProviderRecord?
    ) -> [String: Any] {
        let selected = selectedClaudeModels(for: service, models: models)
        func route(_ model: OAuthBridgeModelInfo) -> [String: Any] {
            var payload: [String: Any] = [
                "model": model.model,
                "labelOverride": model.displayName,
            ]
            if let window = model.contextWindow, window >= 1_000_000 {
                payload["supports1m"] = true
            }
            return payload
        }
        var meta = existing?.meta ?? [:]
        meta["claudeDesktopMode"] = "proxy"
        meta["apiFormat"] = "openai_responses"
        meta["claudeDesktopModelRoutes"] = [
            "claude-sonnet-5": route(selected.primary),
            "claude-opus-5": route(selected.high),
            "claude-haiku-4-5": route(selected.fast),
            "claude-fable-5": route(selected.high),
        ]
        meta.removeValue(forKey: "providerType")
        meta.removeValue(forKey: "authBinding")
        return meta
    }

    private func claudeCodeSettings(
        for service: OAuthBridgeServiceConfig,
        models: [OAuthBridgeModelInfo],
        existing: CCSwitchProviderRecord?
    ) -> [String: Any] {
        let selected = selectedClaudeModels(for: service, models: models)
        var env = existing?.settings["env"] as? [String: Any] ?? [:]
        env.removeValue(forKey: "ANTHROPIC_API_KEY")
        env["ANTHROPIC_BASE_URL"] = serviceBaseURLString(service)
        env["ANTHROPIC_AUTH_TOKEN"] = service.apiKey
        env["ANTHROPIC_MODEL"] = selected.primary.model
        env["ANTHROPIC_DEFAULT_SONNET_MODEL"] = selected.primary.model
        env["ANTHROPIC_DEFAULT_OPUS_MODEL"] = selected.high.model
        env["ANTHROPIC_DEFAULT_HAIKU_MODEL"] = selected.fast.model
        env["ANTHROPIC_DEFAULT_FABLE_MODEL"] = selected.high.model
        if let window = selected.primary.contextWindow, window > 0 {
            let bounded = min(max(window, 100_000), 1_000_000)
            env["CLAUDE_CODE_MAX_CONTEXT_TOKENS"] = String(bounded)
            env["CLAUDE_CODE_AUTO_COMPACT_WINDOW"] = String(bounded)
        }
        var settings = existing?.settings ?? [:]
        settings["env"] = env
        return settings
    }

    private func upsertProvider(for service: OAuthBridgeServiceConfig, models: [OAuthBridgeModelInfo], existing: CCSwitchProviderRecord?) throws {
        let providerID = service.ccSwitchProviderId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !providerID.isEmpty else { return }
        let targetAppType = ccSwitchAppType(for: service)
        let catalogModels = models.isEmpty ? [fallbackModel(service.defaultModel)] : models
        var settings: [String: Any]
        var meta: [String: Any]
        switch targetAppType {
        case "claude-desktop":
            var env = existing?.settings["env"] as? [String: Any] ?? [:]
            env.removeValue(forKey: "ANTHROPIC_API_KEY")
            env["ANTHROPIC_BASE_URL"] = serviceBaseURLString(service)
            env["ANTHROPIC_AUTH_TOKEN"] = service.apiKey
            settings = existing?.settings ?? [:]
            settings["env"] = env
            meta = claudeDesktopMeta(for: service, models: catalogModels, existing: existing)
        case "claude":
            settings = claudeCodeSettings(for: service, models: catalogModels, existing: existing)
            meta = existing?.meta ?? [:]
            meta["commonConfigEnabled"] = false
            meta["endpointAutoSelect"] = false
            meta["apiFormat"] = "openai_responses"
            meta.removeValue(forKey: "claudeDesktopMode")
            meta.removeValue(forKey: "claudeDesktopModelRoutes")
            meta.removeValue(forKey: "providerType")
        default:
            settings = existing?.settings ?? [:]
            settings["auth"] = ["OPENAI_API_KEY": service.apiKey]
            settings["config"] = makeCodexConfig(for: service)
            settings["modelCatalog"] = ["models": catalogModels.map(Self.modelCatalogDictionary)]
            meta = [
                "commonConfigEnabled": false,
                "endpointAutoSelect": true,
                "apiFormat": "openai_responses",
            ]
        }
        let settingsData = try JSONSerialization.data(withJSONObject: settings, options: [])
        let metaData = try JSONSerialization.data(withJSONObject: meta, options: [])
        let settingsJSON = String(data: settingsData, encoding: .utf8) ?? "{}"
        let metaJSON = String(data: metaData, encoding: .utf8) ?? "{}"
        let database = try Self.openDatabase(ccSwitchDBURL.path)
        defer { sqlite3_close(database) }
        let sql = """
        INSERT INTO providers (
            id, app_type, name, settings_config, website_url, category, created_at,
            sort_index, notes, icon, icon_color, meta, is_current, in_failover_queue,
            cost_multiplier, limit_daily_usd, limit_monthly_usd, provider_type
        ) VALUES (?, ?, ?, ?, 'https://chatgpt.com/', 'custom', ?, NULL, NULL, 'openai', '#10A37F', ?, 0, 0, '1.0', NULL, NULL, NULL)
        ON CONFLICT(id, app_type) DO UPDATE SET
            name = excluded.name,
            settings_config = excluded.settings_config,
            website_url = excluded.website_url,
            category = excluded.category,
            meta = excluded.meta,
            icon = excluded.icon,
            icon_color = excluded.icon_color;
        """
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(database, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            throw OAuthBridgeError(Self.sqliteMessage(database))
        }
        defer { sqlite3_finalize(statement) }
        sqlite3_bind_text(statement, 1, providerID, -1, oauthBridgeSQLiteTransient)
        sqlite3_bind_text(statement, 2, targetAppType, -1, oauthBridgeSQLiteTransient)
        let providerName = service.ccSwitchProviderName.isEmpty ? service.name : service.ccSwitchProviderName
        sqlite3_bind_text(statement, 3, providerName, -1, oauthBridgeSQLiteTransient)
        sqlite3_bind_text(statement, 4, settingsJSON, -1, oauthBridgeSQLiteTransient)
        sqlite3_bind_int64(statement, 5, Int64(Date().timeIntervalSince1970 * 1000))
        sqlite3_bind_text(statement, 6, metaJSON, -1, oauthBridgeSQLiteTransient)
        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw OAuthBridgeError("写入 CC Switch 供应商失败：\(Self.sqliteMessage(database))")
        }
    }

    private func deleteCCSwitchProvider(providerID: String, appType: String = "codex") throws {
        let database = try Self.openDatabase(ccSwitchDBURL.path)
        defer { sqlite3_close(database) }
        var statement: OpaquePointer?
        let sql = "DELETE FROM providers WHERE app_type = ? AND id = ?;"
        guard sqlite3_prepare_v2(database, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            throw OAuthBridgeError(Self.sqliteMessage(database))
        }
        defer { sqlite3_finalize(statement) }
        sqlite3_bind_text(statement, 1, Self.normalizedCCSwitchAppType(appType), -1, oauthBridgeSQLiteTransient)
        sqlite3_bind_text(statement, 2, providerID, -1, oauthBridgeSQLiteTransient)
        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw OAuthBridgeError("删除 CC Switch 供应商失败：\(Self.sqliteMessage(database))")
        }
    }

    private func switchCCSwitchProviderInternal(
        targetProviderId: String,
        forceRestart: Bool,
        services: inout [OAuthBridgeServiceConfig]
    ) throws {
        var providers = try loadCCSwitchProviders()
        guard let target = providers.first(where: { $0.id == targetProviderId }) else {
            throw OAuthBridgeError("目标 CC Switch 供应商不存在")
        }
        if target.category == "official" && (target.configText.isEmpty || target.authKey.isEmpty) {
            throw OAuthBridgeError("官方账号供应商请在 CC Switch 界面中切换，以避免影响登录状态")
        }

        if let serviceIndex = services.firstIndex(where: { $0.ccSwitchProviderId == targetProviderId || Self.normalizedURL(serviceURL($0).absoluteString) == Self.normalizedURL(target.baseURL) }) {
            var service = services[serviceIndex]
            if !launchdState(label: service.launchAgentLabel).running {
                try startServiceInternal(service)
            }
            try writeServiceConfigFiles(service)
            let existing = providers.first(where: { $0.id == targetProviderId })
            let models = service.cachedModels.isEmpty ? (existing?.models ?? [fallbackModel(service.defaultModel)]) : service.cachedModels
            if service.cachedModels.isEmpty {
                service.cachedModels = models
                services[serviceIndex] = service
                try saveServices(services)
            }
            try upsertProvider(for: service, models: models, existing: existing)
            providers = try loadCCSwitchProviders()
        }

        guard let refreshedTarget = providers.first(where: { $0.id == targetProviderId }) else {
            throw OAuthBridgeError("同步后找不到目标 CC Switch 供应商")
        }
        let desiredAuthKey = services.first(where: { $0.ccSwitchProviderId == targetProviderId })?.apiKey
            ?? refreshedTarget.authKey
        if desiredAuthKey.isEmpty && refreshedTarget.category != "official" {
            throw OAuthBridgeError("目标 CC Switch 供应商缺少 API Key")
        }

        let settings = readCCSwitchSettings()
        let previousProviderID = (settings["currentProviderCodex"] as? String)
            ?? providers.first(where: { $0.isCurrent })?.id
            ?? ""
        if !forceRestart && previousProviderID == targetProviderId {
            if let service = services.first(where: { $0.ccSwitchProviderId == targetProviderId }) {
                try restoreBridgeProviderAfterRestart(service: service)
            }
            return
        }

        let wasRunning = !Self.processIDs(named: "cc-switch").isEmpty
        try stopCCSwitch()
        let backup = try backupCCSwitchState(reason: "provider-switch")
        do {
            try Self.setCurrentProvider(
                databasePath: ccSwitchDBURL.path,
                providerID: targetProviderId
            )
            try writeCCSwitchCurrentProvider(targetProviderId)
            try startCCSwitch()
            let proxyPort = try readCCSwitchProxyPort()
            let ready = try waitForCCSwitch(providerID: targetProviderId, port: proxyPort, timeout: 25)
            guard ready else {
                throw OAuthBridgeError("CC Switch 已启动，但未切换到目标供应商")
            }
            Thread.sleep(forTimeInterval: 0.6)
            if let service = services.first(where: { $0.ccSwitchProviderId == targetProviderId }) {
                try restoreBridgeProviderAfterRestart(service: service)
            } else if !desiredAuthKey.isEmpty {
                try Self.updateProviderAuthKey(
                    databasePath: ccSwitchDBURL.path,
                    providerID: targetProviderId,
                    apiKey: desiredAuthKey
                )
            }
            let finalProviders = try loadCCSwitchProviders()
            guard let finalTarget = finalProviders.first(where: { $0.id == targetProviderId }), finalTarget.isCurrent else {
                throw OAuthBridgeError("供应商切换后数据库状态校验失败")
            }
            let proxyStatus = readCCSwitchProxyStatus(port: proxyPort)
            guard proxyStatus.running, proxyStatus.currentProviderId == targetProviderId else {
                throw OAuthBridgeError("供应商切换后代理状态校验失败：\(proxyStatus.currentProviderId)")
            }
        } catch {
            try? restoreCCSwitchBackup(backup, previousProviderID: previousProviderID)
            if wasRunning {
                try? startCCSwitch()
            }
            throw error
        }
    }

    private func restoreBridgeProviderAfterRestart(service: OAuthBridgeServiceConfig) throws {
        let existing = try loadCCSwitchProviders(appType: ccSwitchAppType(for: service))
            .first(where: { $0.id == service.ccSwitchProviderId })
        let models = service.cachedModels.isEmpty ? (existing?.models ?? [fallbackModel(service.defaultModel)]) : service.cachedModels
        try upsertProvider(for: service, models: models, existing: existing)
    }

    private func stopCCSwitch() throws {
        let pids = Self.processIDs(named: "cc-switch")
        if pids.isEmpty { return }
        _ = Self.runProcess("/usr/bin/osascript", ["-e", "tell application \"CC Switch\" to quit"], timeout: 4)
        let deadline = Date().addingTimeInterval(5)
        while Date() < deadline && !Self.processIDs(named: "cc-switch").isEmpty {
            Thread.sleep(forTimeInterval: 0.15)
        }
        for pid in Self.processIDs(named: "cc-switch") {
            _ = kill(pid, SIGTERM)
        }
        let secondDeadline = Date().addingTimeInterval(3)
        while Date() < secondDeadline && !Self.processIDs(named: "cc-switch").isEmpty {
            Thread.sleep(forTimeInterval: 0.15)
        }
        if !Self.processIDs(named: "cc-switch").isEmpty {
            throw OAuthBridgeError("CC Switch 未能正常退出，请先手动关闭后重试")
        }
    }

    private func startCCSwitch() throws {
        let result = Self.runProcess("/usr/bin/open", ["-a", "CC Switch"], timeout: 6)
        guard result.status == 0 else {
            throw OAuthBridgeError("无法启动 CC Switch：\(Self.compactProcessError(result))")
        }
    }

    private func waitForCCSwitch(providerID: String, port: Int, timeout: TimeInterval) throws -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            let status = readCCSwitchProxyStatus(port: port)
            if status.running && status.currentProviderId == providerID {
                return true
            }
            Thread.sleep(forTimeInterval: 0.25)
        }
        return false
    }

    private struct CCSwitchBackup {
        let directory: URL
        let databaseURL: URL
        let settingsURL: URL
    }

    private func backupCCSwitchState(reason: String) throws -> CCSwitchBackup {
        let fileManager = FileManager.default
        try fileManager.createDirectory(at: ccSwitchBackupDirectory, withIntermediateDirectories: true)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let directory = ccSwitchBackupDirectory.appendingPathComponent("\(formatter.string(from: Date()))-\(reason)", isDirectory: true)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        let databaseBackup = directory.appendingPathComponent("cc-switch.db")
        let settingsBackup = directory.appendingPathComponent("settings.json")
        if fileManager.fileExists(atPath: ccSwitchDBURL.path) {
            try Self.backupDatabase(from: ccSwitchDBURL.path, to: databaseBackup.path)
        }
        if fileManager.fileExists(atPath: ccSwitchSettingsURL.path) {
            try fileManager.copyItem(at: ccSwitchSettingsURL, to: settingsBackup)
        }
        pruneCCSwitchBackups(keeping: 5)
        return CCSwitchBackup(directory: directory, databaseURL: databaseBackup, settingsURL: settingsBackup)
    }

    private func pruneCCSwitchBackups(keeping count: Int) {
        guard let entries = try? FileManager.default.contentsOfDirectory(
            at: ccSwitchBackupDirectory,
            includingPropertiesForKeys: nil
        ) else { return }
        let sorted = entries.sorted { $0.lastPathComponent > $1.lastPathComponent }
        for entry in sorted.dropFirst(count) {
            try? FileManager.default.removeItem(at: entry)
        }
    }

    private func restoreCCSwitchBackup(_ backup: CCSwitchBackup, previousProviderID: String) throws {
        try stopCCSwitch()
        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: backup.databaseURL.path) {
            try fileManager.removeItem(at: ccSwitchDBURL)
            try? fileManager.removeItem(at: URL(fileURLWithPath: ccSwitchDBURL.path + "-wal"))
            try? fileManager.removeItem(at: URL(fileURLWithPath: ccSwitchDBURL.path + "-shm"))
            try fileManager.copyItem(at: backup.databaseURL, to: ccSwitchDBURL)
        }
        if fileManager.fileExists(atPath: backup.settingsURL.path) {
            try fileManager.removeItem(at: ccSwitchSettingsURL)
            try fileManager.copyItem(at: backup.settingsURL, to: ccSwitchSettingsURL)
        }
        try startCCSwitch()
        if !previousProviderID.isEmpty {
            _ = try? waitForCCSwitch(providerID: previousProviderID, port: try readCCSwitchProxyPort(), timeout: 15)
        }
    }

    // MARK: - Formatting helpers

    private func ccSwitchAppType(for service: OAuthBridgeServiceConfig) -> String {
        Self.normalizedCCSwitchAppType(service.ccSwitchAppType)
    }

    private func serviceBaseURLString(_ service: OAuthBridgeServiceConfig) -> String {
        "http://\(service.host):\(service.port)"
    }

    private func providerMatchesService(_ provider: CCSwitchProviderRecord, service: OAuthBridgeServiceConfig) -> Bool {
        let providerURL = Self.normalizedURL(provider.baseURL)
        return providerURL == Self.normalizedURL(serviceURL(service).absoluteString)
            || providerURL == Self.normalizedURL(serviceBaseURLString(service))
    }

    private func serviceURL(_ service: OAuthBridgeServiceConfig) -> URL {
        URL(string: "http://\(service.host):\(service.port)/v1")!
    }

    private func makeCodexConfig(for service: OAuthBridgeServiceConfig) -> String {
        let model = service.defaultModel.isEmpty ? "gpt-6.3-astra" : service.defaultModel
        return """
        model_provider = "custom"
        model = "\(Self.tomlEscape(model))"
        model_reasoning_effort = "high"
        disable_response_storage = true

        [model_providers.custom]
        name = "\(Self.tomlEscape(service.name))"
        base_url = "\(Self.tomlEscape(serviceURL(service).absoluteString))"
        wire_api = "responses"
        requires_openai_auth = true
        """
    }

    private func fallbackModel(_ model: String) -> OAuthBridgeModelInfo {
        let name = model.isEmpty ? "gpt-6.3-astra" : model
        return OAuthBridgeModelInfo(
            model: name,
            displayName: name,
            contextWindow: 272000,
            inputModalities: ["text", "image"],
            reasoningLevels: ["low", "medium", "high", "xhigh", "max"],
            defaultReasoningLevel: "high",
            supportsParallelToolCalls: true
        )
    }

    private func readLogTail(path: String) throws -> String {
        let url = URL(fileURLWithPath: path)
        guard FileManager.default.fileExists(atPath: path) else { return "" }
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        let end = try handle.seekToEnd()
        let maximumBytes: UInt64 = 64 * 1024
        let startOffset = end > maximumBytes ? end - maximumBytes : 0
        try handle.seek(toOffset: startOffset)
        let data = try handle.readToEnd() ?? Data()
        var text = String(data: data, encoding: .utf8) ?? String(decoding: data, as: UTF8.self)
        for secret in services.map(\.apiKey) where !secret.isEmpty {
            text = text.replacingOccurrences(of: secret, with: "[REDACTED]")
        }
        text = Self.redactLogText(text)
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        if lines.count > 600 {
            text = lines.suffix(600).joined(separator: "\n")
        }
        return text
    }

    // MARK: - Low-level helpers

    private static func openDatabase(_ path: String) throws -> OpaquePointer {
        var database: OpaquePointer?
        let flags = SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX
        let result = sqlite3_open_v2(path, &database, flags, nil)
        guard result == SQLITE_OK, let database else {
            let message = database.map { String(cString: sqlite3_errmsg($0)) } ?? "SQLite 打开失败"
            if let database { sqlite3_close(database) }
            throw OAuthBridgeError(message)
        }
        sqlite3_busy_timeout(database, 5000)
        return database
    }

    private static func backupDatabase(from sourcePath: String, to destinationPath: String) throws {
        let source = try openDatabase(sourcePath)
        defer { sqlite3_close(source) }
        var destination: OpaquePointer?
        let flags = SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_FULLMUTEX
        guard sqlite3_open_v2(destinationPath, &destination, flags, nil) == SQLITE_OK, let destination else {
            let message = destination.map { String(cString: sqlite3_errmsg($0)) } ?? "SQLite 备份打开失败"
            if let destination { sqlite3_close(destination) }
            throw OAuthBridgeError(message)
        }
        defer { sqlite3_close(destination) }
        guard let backup = sqlite3_backup_init(destination, "main", source, "main") else {
            throw OAuthBridgeError("无法创建 CC Switch 数据库备份")
        }
        sqlite3_backup_step(backup, -1)
        sqlite3_backup_finish(backup)
    }

    private static func sqliteMessage(_ database: OpaquePointer) -> String {
        String(cString: sqlite3_errmsg(database))
    }

    private static func columnText(_ statement: OpaquePointer, _ index: Int32) -> String {
        guard let pointer = sqlite3_column_text(statement, index) else { return "" }
        return String(cString: pointer)
    }

    private static func updateProviderAuthKey(
        databasePath: String,
        providerID: String,
        appType: String = "codex",
        apiKey: String
    ) throws {
        let normalizedAppType = normalizedCCSwitchAppType(appType)
        let database = try openDatabase(databasePath)
        defer { sqlite3_close(database) }
        let selectSQL = "SELECT settings_config FROM providers WHERE app_type=? AND id=? LIMIT 1;"
        var selectStatement: OpaquePointer?
        guard sqlite3_prepare_v2(database, selectSQL, -1, &selectStatement, nil) == SQLITE_OK, let selectStatement else {
            throw OAuthBridgeError(sqliteMessage(database))
        }
        defer { sqlite3_finalize(selectStatement) }
        sqlite3_bind_text(selectStatement, 1, normalizedAppType, -1, oauthBridgeSQLiteTransient)
        sqlite3_bind_text(selectStatement, 2, providerID, -1, oauthBridgeSQLiteTransient)
        guard sqlite3_step(selectStatement) == SQLITE_ROW else { return }
        let settingsJSON = columnText(selectStatement, 0)
        guard var settings = (try? JSONSerialization.jsonObject(with: Data(settingsJSON.utf8), options: []) as? [String: Any]) ?? nil else {
            throw OAuthBridgeError("CC Switch 供应商配置解析失败")
        }
        if normalizedAppType == "claude" || normalizedAppType == "claude-desktop" {
            var env = settings["env"] as? [String: Any] ?? [:]
            if env["ANTHROPIC_AUTH_TOKEN"] as? String == apiKey { return }
            env["ANTHROPIC_AUTH_TOKEN"] = apiKey
            settings["env"] = env
        } else {
            var auth = settings["auth"] as? [String: Any] ?? [:]
            if auth["OPENAI_API_KEY"] as? String == apiKey { return }
            auth["OPENAI_API_KEY"] = apiKey
            settings["auth"] = auth
        }
        let data = try JSONSerialization.data(withJSONObject: settings, options: [])
        let newJSON = String(data: data, encoding: .utf8) ?? "{}"
        let updateSQL = "UPDATE providers SET settings_config=? WHERE app_type=? AND id=?;"
        var updateStatement: OpaquePointer?
        guard sqlite3_prepare_v2(database, updateSQL, -1, &updateStatement, nil) == SQLITE_OK, let updateStatement else {
            throw OAuthBridgeError(sqliteMessage(database))
        }
        defer { sqlite3_finalize(updateStatement) }
        sqlite3_bind_text(updateStatement, 1, newJSON, -1, oauthBridgeSQLiteTransient)
        sqlite3_bind_text(updateStatement, 2, normalizedAppType, -1, oauthBridgeSQLiteTransient)
        sqlite3_bind_text(updateStatement, 3, providerID, -1, oauthBridgeSQLiteTransient)
        guard sqlite3_step(updateStatement) == SQLITE_DONE else {
            throw OAuthBridgeError(sqliteMessage(database))
        }
    }

    private static func setCurrentProvider(databasePath: String, providerID: String) throws {
        let database = try openDatabase(databasePath)
        defer { sqlite3_close(database) }
        guard sqlite3_exec(database, "BEGIN IMMEDIATE;", nil, nil, nil) == SQLITE_OK else {
            throw OAuthBridgeError(sqliteMessage(database))
        }
        do {
            var clearStatement: OpaquePointer?
            guard sqlite3_prepare_v2(database, "UPDATE providers SET is_current=0 WHERE app_type='codex';", -1, &clearStatement, nil) == SQLITE_OK, let clearStatement else {
                throw OAuthBridgeError(sqliteMessage(database))
            }
            defer { sqlite3_finalize(clearStatement) }
            guard sqlite3_step(clearStatement) == SQLITE_DONE else { throw OAuthBridgeError(sqliteMessage(database)) }
            let setSQL = "UPDATE providers SET is_current=1 WHERE app_type='codex' AND id=?;"
            var setStatement: OpaquePointer?
            guard sqlite3_prepare_v2(database, setSQL, -1, &setStatement, nil) == SQLITE_OK, let setStatement else {
                throw OAuthBridgeError(sqliteMessage(database))
            }
            defer { sqlite3_finalize(setStatement) }
            sqlite3_bind_text(setStatement, 1, providerID, -1, oauthBridgeSQLiteTransient)
            guard sqlite3_step(setStatement) == SQLITE_DONE else { throw OAuthBridgeError(sqliteMessage(database)) }
            guard sqlite3_exec(database, "COMMIT;", nil, nil, nil) == SQLITE_OK else {
                throw OAuthBridgeError(sqliteMessage(database))
            }
        } catch {
            sqlite3_exec(database, "ROLLBACK;", nil, nil, nil)
            throw error
        }
    }

    private static func httpJSON(
        url: URL,
        method: String = "GET",
        bearer: String? = nil,
        timeout: TimeInterval = 4
    ) throws -> OAuthBridgeHTTPResult {
        switch httpJSONResult(url: url, method: method, bearer: bearer, timeout: timeout) {
        case .success(let result):
            return result
        case .failure(let error):
            throw error
        }
    }

    private static func httpJSONResult(
        url: URL,
        method: String = "GET",
        bearer: String? = nil,
        timeout: TimeInterval = 4
    ) -> Result<OAuthBridgeHTTPResult, Error> {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = timeout
        configuration.timeoutIntervalForResource = timeout
        configuration.connectionProxyDictionary = [:]
        let session = URLSession(configuration: configuration)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = timeout
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let bearer, !bearer.isEmpty {
            request.setValue("Bearer \(bearer)", forHTTPHeaderField: "Authorization")
        }
        if method == "POST" {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = Data("{}".utf8)
        }
        let semaphore = DispatchSemaphore(value: 0)
        var responseData: Data?
        var response: URLResponse?
        var responseError: Error?
        let task = session.dataTask(with: request) { data, urlResponse, error in
            responseData = data
            response = urlResponse
            responseError = error
            semaphore.signal()
        }
        task.resume()
        if semaphore.wait(timeout: .now() + timeout + 1) == .timedOut {
            task.cancel()
            session.invalidateAndCancel()
            return .failure(OAuthBridgeError("本地服务请求超时"))
        }
        session.finishTasksAndInvalidate()
        if let responseError {
            return .failure(responseError)
        }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        let data = responseData ?? Data()
        if data.isEmpty {
            return .success(OAuthBridgeHTTPResult(status: status, body: [:]))
        }
        do {
            let value = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
            let body = value as? [String: Any] ?? [:]
            return .success(OAuthBridgeHTTPResult(status: status, body: body))
        } catch {
            let text = String(data: data, encoding: .utf8)?.prefix(220) ?? ""
            return .failure(OAuthBridgeError("HTTP \(status)：\(text)"))
        }
    }

    private static func runProcess(_ executable: String, _ arguments: [String], timeout: TimeInterval) -> OAuthBridgeProcessResult {
        guard FileManager.default.isExecutableFile(atPath: executable) else {
            return OAuthBridgeProcessResult(status: 127, stdout: "", stderr: "executable not found: \(executable)")
        }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe
        do {
            try process.run()
        } catch {
            return OAuthBridgeProcessResult(status: 126, stdout: "", stderr: error.localizedDescription)
        }
        let outputBox = OAuthBridgeDataBox()
        let errorBox = OAuthBridgeDataBox()
        let group = DispatchGroup()
        group.enter()
        DispatchQueue.global(qos: .userInitiated).async {
            outputBox.set(outputPipe.fileHandleForReading.readDataToEndOfFile())
            group.leave()
        }
        group.enter()
        DispatchQueue.global(qos: .userInitiated).async {
            errorBox.set(errorPipe.fileHandleForReading.readDataToEndOfFile())
            group.leave()
        }
        let deadline = Date().addingTimeInterval(timeout)
        while process.isRunning && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.04)
        }
        if process.isRunning {
            process.terminate()
            Thread.sleep(forTimeInterval: 0.2)
            if process.isRunning { _ = kill(process.processIdentifier, SIGTERM) }
        }
        process.waitUntilExit()
        group.wait()
        return OAuthBridgeProcessResult(
            status: process.terminationStatus,
            stdout: String(data: outputBox.get(), encoding: .utf8) ?? "",
            stderr: String(data: errorBox.get(), encoding: .utf8) ?? ""
        )
    }

    private static func compactProcessError(_ result: OAuthBridgeProcessResult) -> String {
        let text = result.stderr.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.isEmpty { return String(text.prefix(240)) }
        return "exit \(result.status)"
    }

    private static func processIDs(named name: String) -> [pid_t] {
        let result = runProcess("/usr/bin/pgrep", ["-x", name], timeout: 2)
        guard result.status == 0 else { return [] }
        return result.stdout.split(separator: "\n").compactMap { pid_t($0.trimmingCharacters(in: .whitespaces)) }
    }

    private static func intValue(_ value: Any?) -> Int? {
        if let number = value as? NSNumber { return number.intValue }
        if let string = value as? String { return Int(string.trimmingCharacters(in: .whitespacesAndNewlines)) }
        return nil
    }

    private static func boolValue(_ value: Any?) -> Bool? {
        if let bool = value as? Bool { return bool }
        if let number = value as? NSNumber { return number.boolValue }
        if let string = value as? String { return ["true", "1", "yes"].contains(string.lowercased()) }
        return nil
    }

    private static func normalizedURL(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/")).lowercased()
    }

    private static func port(from url: String) -> Int? {
        URL(string: url)?.port
    }

    private static func keyHint(_ key: String) -> String {
        guard key.count >= 4 else { return key.isEmpty ? "未配置" : "••••" }
        return "••••\(key.suffix(4))"
    }

    private static func tomlEscape(_ value: String) -> String {
        value.replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "\\r")
    }

    static func parseTOMLValue(_ text: String, section: String, key: String) -> String? {
        var currentSection = ""
        for rawLine in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") { continue }
            if line.hasPrefix("[") && line.hasSuffix("]") {
                currentSection = String(line.dropFirst().dropLast())
                continue
            }
            guard currentSection == section else { continue }
            guard line.hasPrefix("\(key) =") || line.hasPrefix("\(key)=") else { continue }
            let remainder = line.dropFirst(key.count).drop(while: { $0 == " " || $0 == "=" })
            let value = remainder.trimmingCharacters(in: .whitespaces)
            if value.hasPrefix("\""), value.hasSuffix("\""), value.count >= 2 {
                return String(value.dropFirst().dropLast())
            }
            return value.split(separator: "#", maxSplits: 1).first.map { String($0).trimmingCharacters(in: .whitespaces) }
        }
        return nil
    }

    static func parseModelCatalog(_ settings: [String: Any]) -> [OAuthBridgeModelInfo] {
        guard let catalog = settings["modelCatalog"] as? [String: Any],
              let list = catalog["models"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let model = item["model"] as? String, !model.isEmpty else { return nil }
            let contextWindow = (item["contextWindow"] as? NSNumber)?.intValue
            let modalities = (item["inputModalities"] as? [String]) ?? ["text", "image"]
            let levels = (item["reasoningLevels"] as? [String]) ?? []
            let defaultLevel = item["defaultReasoningLevel"] as? String
            let supportsParallel = (item["supportsParallelToolCalls"] as? Bool) ?? true
            return OAuthBridgeModelInfo(
                model: model,
                displayName: (item["displayName"] as? String) ?? model,
                contextWindow: contextWindow,
                inputModalities: modalities,
                reasoningLevels: levels,
                defaultReasoningLevel: defaultLevel,
                supportsParallelToolCalls: supportsParallel
            )
        }
    }

    private static func modelCatalogDictionary(_ model: OAuthBridgeModelInfo) -> [String: Any] {
        var dictionary: [String: Any] = [
            "model": model.model,
            "displayName": model.displayName,
            "inputModalities": model.inputModalities,
            "reasoningLevels": model.reasoningLevels,
            "supportsParallelToolCalls": model.supportsParallelToolCalls,
        ]
        if let contextWindow = model.contextWindow { dictionary["contextWindow"] = contextWindow }
        if let level = model.defaultReasoningLevel, !level.isEmpty { dictionary["defaultReasoningLevel"] = level }
        return dictionary
    }

    private static func errorMessage(from body: [String: Any]) -> String? {
        if let error = body["error"] as? [String: Any], let message = error["message"] as? String, !message.isEmpty {
            return message
        }
        if let message = body["error"] as? String, !message.isEmpty { return message }
        if let message = body["message"] as? String, !message.isEmpty { return message }
        return nil
    }

    private static func redactLogText(_ text: String) -> String {
        var result = text
        let patterns: [(String, String)] = [
            ("(?i)(Bearer\\s+)[A-Za-z0-9._~+/=-]+", "$1[REDACTED]"),
            ("sk-[A-Za-z0-9._-]{8,}", "[REDACTED]"),
            ("\"OPENAI_API_KEY\"\\s*:\\s*\"[^\"]+\"", "\"OPENAI_API_KEY\":\"[REDACTED]\""),
            ("OPENAI_API_KEY\\s*=\\s*\"[^\"]+\"", "OPENAI_API_KEY=\"[REDACTED]\""),
        ]
        for (pattern, replacement) in patterns {
            result = result.replacingOccurrences(of: pattern, with: replacement, options: .regularExpression)
        }
        return result
    }

    private func resolveNodePath() -> String {
        if let envPath = ProcessInfo.processInfo.environment["OAUTH_BRIDGE_NODE"], FileManager.default.isExecutableFile(atPath: envPath) {
            return envPath
        }
        for candidate in ["/opt/homebrew/bin/node", "/usr/local/bin/node", "/usr/bin/node"] {
            if FileManager.default.isExecutableFile(atPath: candidate) { return candidate }
        }
        if let entries = try? FileManager.default.contentsOfDirectory(atPath: "/usr/local/lib/nodejs") {
            for entry in entries.sorted().reversed() {
                let candidate = "/usr/local/lib/nodejs/\(entry)/bin/node"
                if FileManager.default.isExecutableFile(atPath: candidate) { return candidate }
            }
        }
        let result = Self.runProcess("/bin/zsh", ["-lc", "command -v node"], timeout: 3)
        if result.status == 0 {
            let path = result.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
            if FileManager.default.isExecutableFile(atPath: path) { return path }
        }
        return ""
    }
}
