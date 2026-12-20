import CryptoKit
import Darwin
import Foundation

private struct SIWCTokenResponse {
    let accessToken: String
    let refreshToken: String?
    let idToken: String?
    let tokenType: String
    let expiresAt: Date
    let earliestRefreshAt: String?
    let scopes: [String]
}

final class SIWCAuthManager {
    private let verifier = SIWCJWTVerifier()
    private let workQueue = DispatchQueue(label: "local.chatgpt.plus.siwc.auth")
    private let stateLock = NSLock()
    private let registrationStore = SIWCRegistrationStore()
    private var credentialStore: SIWCCredentialStore?
    private var callbackServer: SIWCLoopbackCallbackServer?
    private var signingIn = false

    private let authorizationEndpoint = URL(string: "https://auth.openai.com/api/accounts/authorize")!
    private let tokenEndpoint = URL(string: "https://auth.openai.com/api/accounts/oauth/token")!
    private let revocationEndpoint = URL(string: "https://auth.openai.com/api/accounts/oauth/revoke")!
    private let resource = "https://api.openai.com/v1"
    private let requestedScopes = [
        "openid",
        "profile",
        "email",
        "offline_access",
        "resource.invoke",
        "chatgpt.tokens.use.direct",
    ]
    private let appName = "ChatGPT Plus"

    init() {
        var loaded = try? SIWCKeychainStore.loadStore()
        if var store = loaded, let value = store.activeConnection {
            let idClaims = SIWCJWTAuthClaims.parse(value.idToken)
            let accessClaims = SIWCJWTAuthClaims.parse(value.accessToken)
            var enriched = value
            enriched.chatgptAccountId = accessClaims.accountId ?? idClaims.accountId ?? value.chatgptAccountId
            enriched.chatgptPlanType = accessClaims.planType ?? idClaims.planType ?? value.chatgptPlanType
            store.upsert(enriched, activate: true)
            loaded = store
        }
        credentialStore = loaded
        if let active = loaded?.activeConnection,
           SIWCOAuthRegistrationPolicy.isValidClientID(active.clientId) {
            try? registrationStore.save(clientID: active.clientId, hostID: active.hostId)
        }
    }

    var isSignedIn: Bool {
        currentConnection() != nil
    }

    var hasPlanUsage: Bool {
        currentConnection()?.hasChatGPTPlanUsage == true
    }

    func currentConnection() -> SIWCConnection? {
        stateLock.lock()
        defer { stateLock.unlock() }
        return credentialStore?.activeConnection
    }

    private func setConnection(_ value: SIWCConnection?) {
        stateLock.lock()
        if let value {
            var store = credentialStore ?? SIWCCredentialStore(activeAccountKey: value.accountKey, accounts: [])
            store.upsert(value, activate: true)
            credentialStore = store
        } else if var store = credentialStore, let active = store.activeConnection {
            store.accounts.removeAll { $0.accountKey == active.accountKey }
            store.activeAccountKey = store.accounts.first?.accountKey ?? ""
            credentialStore = store.accounts.isEmpty ? nil : store
        }
        stateLock.unlock()
    }

    private func setStore(_ value: SIWCCredentialStore?) {
        stateLock.lock()
        credentialStore = value
        stateLock.unlock()
    }

    func accountSummaries() -> [SIWCAccountSummary] {
        stateLock.lock()
        defer { stateLock.unlock() }
        return credentialStore?.summaries ?? []
    }

    func accountIdentity(for accountID: String) -> String? {
        let normalized = accountID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return nil }
        stateLock.lock()
        defer { stateLock.unlock() }
        guard let subject = credentialStore?.connection(id: normalized)?.subject else { return nil }
        let trimmed = subject.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : String(trimmed.prefix(256))
    }

    func accountAvatarIdentity(for accountID: String) -> (userId: String?, picture: String?) {
        let normalized = accountID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return (nil, nil) }
        stateLock.lock()
        let connection = credentialStore?.connection(id: normalized)
        stateLock.unlock()
        guard let connection else { return (nil, nil) }
        return SIWCJWTAuthClaims.parseAvatarIdentity(
            accessToken: connection.accessToken,
            idToken: connection.idToken
        )
    }

    func fetchAccountProfile(
        accountID: String,
        completion: @escaping (Result<SIWCAccountProfile, Error>) -> Void
    ) {
        let normalized = accountID.trimmingCharacters(in: .whitespacesAndNewlines)
        workQueue.async { [weak self] in
            guard let self else { return }
            let deliver: (Result<SIWCAccountProfile, Error>) -> Void = { result in
                DispatchQueue.main.async { completion(result) }
            }
            guard !normalized.isEmpty else {
                deliver(.failure(SIWCError("缺少 ChatGPT 账号标识", code: "account_id_missing")))
                return
            }
            self.stateLock.lock()
            let connection = self.credentialStore?.connection(id: normalized)
            self.stateLock.unlock()
            guard let connection, !connection.accessToken.isEmpty else {
                deliver(.failure(SIWCError("找不到可读取资料的 ChatGPT 账号", code: "account_not_found")))
                return
            }
            guard let url = URL(string: "https://chatgpt.com/backend-api/me") else {
                deliver(.failure(SIWCError("ChatGPT 账号资料地址无效", code: "profile_url_invalid")))
                return
            }
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.timeoutInterval = 6
            request.setValue("Bearer \(connection.accessToken)", forHTTPHeaderField: "Authorization")
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            request.setValue("codex", forHTTPHeaderField: "OAI-App-Brand")
            request.setValue("codex_cli_rs", forHTTPHeaderField: "originator")
            if let accountID = connection.chatgptAccountId, !accountID.isEmpty {
                request.setValue(accountID, forHTTPHeaderField: "ChatGPT-Account-ID")
            }
            do {
                let (data, response) = try SIWCHTTP.perform(request, timeout: 6)
                guard response.statusCode == 200, let object = SIWCJSON.object(data) else {
                    throw SIWCError("读取 ChatGPT 账号资料失败（HTTP \(response.statusCode)）", code: "profile_request_failed")
                }
                let profile = (object["user"] as? [String: Any]) ?? object
                let userID = ((profile["id"] as? String) ?? (profile["user_id"] as? String) ?? "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                let rawPicture = (profile["picture"] as? String)
                    ?? (profile["avatar_url"] as? String)
                    ?? ""
                let picture = rawPicture.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !userID.isEmpty || !picture.isEmpty else {
                    throw SIWCError("ChatGPT 账号资料缺少头像字段", code: "profile_empty")
                }
                deliver(.success(SIWCAccountProfile(
                    id: String(userID.prefix(256)),
                    picture: picture.isEmpty ? nil : String(picture.prefix(2048)),
                    updatedAt: Date()
                )))
            } catch {
                deliver(.failure(error))
            }
        }
    }

    func refreshAccountSummaries() {
        if let store = try? SIWCKeychainStore.loadStore() {
            setStore(store)
        } else {
            setStore(nil)
        }
    }

    func cancelSignIn() {
        callbackServer?.cancel()
        callbackServer = nil
        signingIn = false
    }

    func signIn(
        activateOnSuccess: Bool = true,
        openBrowser: @escaping (URL) -> Void,
        completion: @escaping (Result<SIWCConnection, Error>) -> Void
    ) {
        guard !signingIn else {
            completion(.failure(SIWCError("ChatGPT 登录正在进行中", code: "sign_in_in_progress")))
            return
        }
        signingIn = true

        let existing = currentConnection()
        let server = SIWCLoopbackCallbackServer()
        callbackServer = server

        let redirectURL: URL
        do {
            redirectURL = try server.start()
        } catch {
            signingIn = false
            callbackServer = nil
            completion(.failure(error))
            return
        }

        let hostID: String
        do {
            hostID = try SIWCAppPaths.loadOrCreateHostID()
        } catch {
            server.cancel()
            signingIn = false
            callbackServer = nil
            completion(.failure(error))
            return
        }

        let existingClientID = existing.flatMap { connection -> String? in
            SIWCOAuthRegistrationPolicy.isValidClientID(connection.clientId) ? connection.clientId : nil
        }
        if let existingClientID {
            try? registrationStore.save(clientID: existingClientID, hostID: hostID)
        }
        let storedClientID = registrationStore.load(expectedHostID: hostID)?.clientId
        let registeredClientID = existingClientID ?? storedClientID

        let state = SIWCRandom.value()
        let nonce = SIWCRandom.value()
        let verifierValue = SIWCRandom.value(byteCount: 48)
        let challengeData = Data(SHA256.hash(data: Data(verifierValue.utf8)))
        let challenge = SIWCBase64URL.encode(challengeData)

        var components = URLComponents(url: authorizationEndpoint, resolvingAgainstBaseURL: false)
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "client_id", value: registeredClientID ?? SIWCOAuthRegistrationPolicy.placeholderClientID),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "redirect_uri", value: redirectURL.absoluteString),
            URLQueryItem(name: "scope", value: requestedScopes.joined(separator: " ")),
            URLQueryItem(name: "resource", value: resource),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "nonce", value: nonce),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "code_challenge", value: challenge),
            URLQueryItem(name: "ext_agent_host_id", value: hostID),
            URLQueryItem(name: "id_token_add_organizations", value: "true"),
        ]

        if let existing, activateOnSuccess {
            if !existing.idToken.isEmpty {
                queryItems.append(URLQueryItem(name: "id_token_hint", value: existing.idToken))
            }
            if let email = existing.email, !email.isEmpty {
                queryItems.append(URLQueryItem(name: "login_hint", value: email))
            }
        } else if registeredClientID == nil {
            queryItems.append(URLQueryItem(name: "agent_name_hint", value: appName))
        }
        components?.queryItems = queryItems

        guard let authorizationURL = components?.url else {
            server.cancel()
            signingIn = false
            callbackServer = nil
            completion(.failure(SIWCError("无法生成 ChatGPT 授权地址", code: "authorization_url_invalid")))
            return
        }

        server.waitForCallback(timeout: 300) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                self.signingIn = false
                self.callbackServer = nil
                completion(.failure(error))
            case .success(let callback):
                self.handleCallback(
                    callback,
                    expectedState: state,
                    expectedNonce: nonce,
                    codeVerifier: verifierValue,
                    redirectURI: redirectURL.absoluteString,
                    expectedClientID: registeredClientID,
                    hostID: hostID,
                    activateOnSuccess: activateOnSuccess,
                    completion: completion
                )
            }
        }

        openBrowser(authorizationURL)
    }

    private func handleCallback(
        _ callback: [String: String],
        expectedState: String,
        expectedNonce: String,
        codeVerifier: String,
        redirectURI: String,
        expectedClientID: String?,
        hostID: String,
        activateOnSuccess: Bool,
        completion: @escaping (Result<SIWCConnection, Error>) -> Void
    ) {
        guard let returnedState = callback["state"], returnedState == expectedState else {
            signingIn = false
            callbackServer = nil
            completion(.failure(SIWCError("ChatGPT 登录 state 校验失败", code: "state_mismatch")))
            return
        }

        if let error = callback["error"], !error.isEmpty {
            let description = callback["error_description"]
            signingIn = false
            callbackServer = nil
            let message = description?.isEmpty == false ? description! : "ChatGPT 登录被拒绝或未完成授权（\(error)）"
            completion(.failure(SIWCError(message, code: error)))
            return
        }

        guard let code = callback["code"], !code.isEmpty else {
            signingIn = false
            callbackServer = nil
            completion(.failure(SIWCError("ChatGPT 登录回调缺少授权码", code: "missing_code")))
            return
        }

        let callbackClientID = callback["client_id"]?.trimmingCharacters(in: .whitespacesAndNewlines)
        if let expectedClientID,
           let callbackClientID,
           !callbackClientID.isEmpty,
           callbackClientID != expectedClientID {
            signingIn = false
            callbackServer = nil
            completion(.failure(SIWCError("ChatGPT 登录返回了不同的客户端注册 ID，已拒绝覆盖现有连接", code: "client_id_mismatch")))
            return
        }

        let issuedClientID = expectedClientID ?? callbackClientID
        guard let issuedClientID, SIWCOAuthRegistrationPolicy.isValidClientID(issuedClientID) else {
            signingIn = false
            callbackServer = nil
            completion(.failure(SIWCError("ChatGPT 首次注册未返回有效的 client_id", code: "missing_client_id")))
            return
        }

        do {
            try registrationStore.save(clientID: issuedClientID, hostID: hostID)
        } catch {
            signingIn = false
            callbackServer = nil
            completion(.failure(error))
            return
        }

        workQueue.async { [weak self] in
            guard let self else { return }
            do {
                let body = self.formEncoded([
                    ("grant_type", "authorization_code"),
                    ("client_id", issuedClientID),
                    ("code", code),
                    ("code_verifier", codeVerifier),
                    ("redirect_uri", redirectURI),
                    ("resource", self.resource),
                ])
                var request = URLRequest(url: self.tokenEndpoint)
                request.httpMethod = "POST"
                request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
                request.setValue("application/json", forHTTPHeaderField: "Accept")
                request.httpBody = body

                let (data, response) = try SIWCHTTP.perform(request)
                guard response.statusCode == 200 else {
                    throw self.httpError(data: data, response: response, fallback: "ChatGPT 令牌交换失败")
                }
                let token = try self.parseTokenResponse(data: data, requireRefresh: true, fallbackScopes: nil)
                guard let idToken = token.idToken, !idToken.isEmpty else {
                    throw SIWCError("ChatGPT 令牌响应缺少 ID token", code: "missing_id_token")
                }
                let claims = try self.verifier.verify(
                    idToken: idToken,
                    expectedClientId: issuedClientID,
                    expectedNonce: expectedNonce
                )
                let accessClaims = SIWCJWTAuthClaims.parse(token.accessToken)
                var accountID = accessClaims.accountId ?? claims.chatgptAccountId
                var accountLookupStatus: String?
                if accountID == nil {
                    let resolved = self.resolveChatGPTAccountID(accessToken: token.accessToken)
                    accountID = resolved.accountID
                    accountLookupStatus = "\(resolved.status)；access \(SIWCJWTAuthClaims.describeClaimShape(token.accessToken))；id \(SIWCJWTAuthClaims.describeClaimShape(idToken))"
                }
                let now = Date()
                let connection = SIWCConnection(
                    email: claims.email,
                    name: claims.name,
                    subject: claims.subject,
                    clientId: issuedClientID,
                    hostId: hostID,
                    idToken: idToken,
                    accessToken: token.accessToken,
                    refreshToken: token.refreshToken ?? "",
                    tokenType: token.tokenType,
                    expiresAt: token.expiresAt,
                    earliestRefreshAt: token.earliestRefreshAt,
                    scopes: token.scopes,
                    savedAt: now,
                    chatgptAccountId: accountID,
                    chatgptPlanType: accessClaims.planType ?? claims.chatgptPlanType,
                    accountLookupStatus: accountLookupStatus
                )
                try SIWCKeychainStore.saveAccount(connection, activate: activateOnSuccess || self.currentConnection() == nil)
                if let store = try? SIWCKeychainStore.loadStore() {
                    self.setStore(store)
                } else {
                    self.setConnection(connection)
                }

                DispatchQueue.main.async {
                    self.signingIn = false
                    self.callbackServer = nil
                    completion(.success(connection))
                }
            } catch {
                DispatchQueue.main.async {
                    self.signingIn = false
                    self.callbackServer = nil
                    completion(.failure(error))
                }
            }
        }
    }

    func refreshIfNeeded(
        force: Bool = false,
        completion: @escaping (Result<SIWCConnection?, Error>) -> Void
    ) {
        workQueue.async { [weak self] in
            guard let self else { return }
            do {
                let refreshed = try self.refreshIfNeededSync(force: force)
                DispatchQueue.main.async { completion(.success(refreshed)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func bridgeSession(
        forceRefresh: Bool,
        completion: @escaping (Result<SIWCConnection, Error>) -> Void
    ) {
        workQueue.async { [weak self] in
            guard let self else { return }
            do {
                guard let connection = try self.refreshIfNeededSync(
                    force: forceRefresh,
                    removeIfInvalidated: false
                ) else {
                    throw SIWCError("ChatGPT Plus 尚未登录", code: "not_signed_in")
                }
                DispatchQueue.main.async { completion(.success(connection)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    private func refreshIfNeededSync(
        force: Bool,
        removeIfInvalidated: Bool = true
    ) throws -> SIWCConnection? {
        let supportDirectory = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent("Application Support", isDirectory: true)
            .appendingPathComponent("ChatGPT Plus", isDirectory: true)
        try? FileManager.default.createDirectory(at: supportDirectory, withIntermediateDirectories: true)
        let lockPath = supportDirectory.appendingPathComponent("oauth-refresh.lock").path
        let lockFD = open(lockPath, O_CREAT | O_RDWR, S_IRUSR | S_IWUSR)
        if lockFD >= 0 {
            flock(lockFD, LOCK_EX)
        }
        defer {
            if lockFD >= 0 {
                flock(lockFD, LOCK_UN)
                close(lockFD)
            }
        }
        guard let current = currentConnection() else { return nil }
        return try refreshConnectionSync(
            current,
            force: force,
            removeIfInvalidated: removeIfInvalidated
        )
    }

    private func refreshConnectionSync(
        _ current: SIWCConnection,
        force: Bool,
        removeIfInvalidated: Bool
    ) throws -> SIWCConnection {
        if !force && current.expiresAt.timeIntervalSinceNow > 300 {
            if current.chatgptAccountId == nil {
                let resolved = resolveChatGPTAccountID(accessToken: current.accessToken)
                let status = "\(resolved.status)；access \(SIWCJWTAuthClaims.describeClaimShape(current.accessToken))；id \(SIWCJWTAuthClaims.describeClaimShape(current.idToken))"
                var enriched = current
                enriched.chatgptAccountId = resolved.accountID
                enriched.accountLookupStatus = status
                if enriched.chatgptAccountId != current.chatgptAccountId || enriched.accountLookupStatus != current.accountLookupStatus {
                    try? SIWCKeychainStore.save(enriched)
                    if currentConnection()?.accountKey == current.accountKey {
                        setConnection(enriched)
                    }
                }
                return enriched
            }
            return current
        }
        guard !current.refreshToken.isEmpty else {
            if SIWCOAuthRegistrationPolicy.isValidClientID(current.clientId) {
                try? registrationStore.save(clientID: current.clientId, hostID: current.hostId)
            }
            if removeIfInvalidated {
                _ = try? SIWCKeychainStore.removeActiveAccount()
                refreshAccountSummaries()
            }
            throw SIWCError("ChatGPT 登录会话已失效，请重新登录。", code: "session_invalidated")
        }

        let body = formEncoded([
            ("grant_type", "refresh_token"),
            ("client_id", current.clientId),
            ("refresh_token", current.refreshToken),
            ("resource", resource),
        ])
        var request = URLRequest(url: tokenEndpoint)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = body

        let (data, response) = try SIWCHTTP.perform(request)
        guard response.statusCode == 200 else {
            let error = httpError(data: data, response: response, fallback: "刷新 ChatGPT 访问令牌失败")
            if error.isSessionInvalidated {
                // The OAuth grant is permanently invalid. Never keep retrying a dead refresh token.
                if SIWCOAuthRegistrationPolicy.isValidClientID(current.clientId) {
                    try? registrationStore.save(clientID: current.clientId, hostID: current.hostId)
                }
                if removeIfInvalidated {
                    _ = try? SIWCKeychainStore.removeActiveAccount()
                    refreshAccountSummaries()
                }
                throw SIWCError("ChatGPT 登录会话已失效，请重新登录。", code: "session_invalidated")
            }
            throw error
        }
        let token = try parseTokenResponse(data: data, requireRefresh: false, fallbackScopes: current.scopes)
        let newIDToken = token.idToken ?? current.idToken
        var email = current.email
        var name = current.name
        var accountID = current.chatgptAccountId
        var planType = current.chatgptPlanType
        var accountLookupStatus = current.accountLookupStatus
        if let returnedIDToken = token.idToken, !returnedIDToken.isEmpty {
            let claims = try verifier.verify(
                idToken: returnedIDToken,
                expectedClientId: current.clientId,
                expectedNonce: nil
            )
            guard claims.subject == current.subject else {
                throw SIWCError("刷新后的 ChatGPT 账号与原账号不一致", code: "account_mismatch")
            }
            email = claims.email ?? email
            name = claims.name ?? name
            accountID = claims.chatgptAccountId ?? accountID
            planType = claims.chatgptPlanType ?? planType
        }
        let accessClaims = SIWCJWTAuthClaims.parse(token.accessToken)
        accountID = accessClaims.accountId ?? accountID
        planType = accessClaims.planType ?? planType
        if accountID == nil {
            let resolved = resolveChatGPTAccountID(accessToken: token.accessToken)
            accountID = resolved.accountID
            accountLookupStatus = "\(resolved.status)；access \(SIWCJWTAuthClaims.describeClaimShape(token.accessToken))；id \(SIWCJWTAuthClaims.describeClaimShape(newIDToken))"
        }

        let updated = SIWCConnection(
            email: email,
            name: name,
            subject: current.subject,
            clientId: current.clientId,
            hostId: current.hostId,
            idToken: newIDToken,
            accessToken: token.accessToken,
            refreshToken: token.refreshToken ?? current.refreshToken,
            tokenType: token.tokenType,
            expiresAt: token.expiresAt,
            earliestRefreshAt: token.earliestRefreshAt ?? current.earliestRefreshAt,
            scopes: token.scopes,
            savedAt: Date(),
            chatgptAccountId: accountID,
            chatgptPlanType: planType,
            accountLookupStatus: accountLookupStatus
        )
        try SIWCKeychainStore.save(updated)
        if currentConnection()?.accountKey == current.accountKey {
            setConnection(updated)
        }
        return updated
    }

    /// Refreshes and activates a saved account without discarding the current
    /// account if the target cannot be refreshed. The previous active account
    /// remains untouched on disk until the switch succeeds.
    func activateAccount(
        id: String,
        completion: @escaping (Result<SIWCConnection, Error>) -> Void
    ) {
        workQueue.async { [weak self] in
            guard let self else { return }
            do {
                guard let store = try SIWCKeychainStore.loadStore(),
                      let target = store.connection(id: id) else {
                    throw SIWCError("找不到要切换的 ChatGPT 账号", code: "account_not_found")
                }
                let previousStore = store
                do {
                    let refreshed = try self.refreshConnectionSync(
                        target,
                        force: target.expiresAt.timeIntervalSinceNow <= 300,
                        removeIfInvalidated: false
                    )
                    var updatedStore = (try? SIWCKeychainStore.loadStore()) ?? previousStore
                    updatedStore.upsert(refreshed, activate: true)
                    try SIWCKeychainStore.saveStore(updatedStore)
                    self.setStore(updatedStore)
                    DispatchQueue.main.async { completion(.success(refreshed)) }
                } catch {
                    self.setStore((try? SIWCKeychainStore.loadStore()) ?? previousStore)
                    DispatchQueue.main.async { completion(.failure(error)) }
                }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func listModels(completion: @escaping (Result<[SIWCModel], Error>) -> Void) {
        workQueue.async { [weak self] in
            guard let self else { return }
            do {
                guard var connection = try self.refreshIfNeededSync(force: false) else {
                    throw SIWCError("请先使用 ChatGPT 账号登录", code: "not_signed_in")
                }
                var result = try self.fetchModels(accessToken: connection.accessToken)
                if result.response.statusCode == 401 {
                    connection = try self.refreshIfNeededSync(force: true) ?? connection
                    result = try self.fetchModels(accessToken: connection.accessToken)
                }
                guard result.response.statusCode == 200 else {
                    throw self.httpError(data: result.data, response: result.response, fallback: "读取 ChatGPT 模型列表失败")
                }
                let models = try self.parseModels(result.data)
                DispatchQueue.main.async { completion(.success(models)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    private func fetchModels(accessToken: String) throws -> (data: Data, response: HTTPURLResponse) {
        guard let url = URL(string: "https://api.openai.com/v1/models") else {
            throw SIWCError("ChatGPT 模型列表地址无效", code: "models_url_invalid")
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try SIWCHTTP.perform(request)
        return (data, response)
    }

    private func parseModels(_ data: Data) throws -> [SIWCModel] {
        guard let object = SIWCJSON.object(data),
              let rawModels = object["models"] as? [[String: Any]] else {
            throw SIWCError("ChatGPT 模型列表响应格式无效", code: "invalid_models_response")
        }
        var models: [SIWCModel] = []
        for raw in rawModels {
            guard let slug = raw["slug"] as? String, !slug.isEmpty else { continue }
            if let visibility = raw["visibility"] as? String, visibility != "list" {
                continue
            }
            let displayName = (raw["display_name"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? slug
            models.append(SIWCModel(slug: slug, displayName: displayName))
        }
        guard !models.isEmpty else {
            throw SIWCError("当前 ChatGPT 账号没有可用于本地会话的模型", code: "no_models_available")
        }
        return models
    }

    func disconnect(completion: @escaping (Result<SIWCConnection?, Error>) -> Void) {
        workQueue.async { [weak self] in
            guard let self else { return }
            let current = self.currentConnection()
            var revocationError: Error?

            if let current, !current.refreshToken.isEmpty {
                let body = self.formEncoded([
                    ("token", current.refreshToken),
                    ("token_type_hint", "refresh_token"),
                    ("client_id", current.clientId),
                ])
                var request = URLRequest(url: self.revocationEndpoint)
                request.httpMethod = "POST"
                request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
                request.httpBody = body
                do {
                    let (data, response) = try SIWCHTTP.perform(request)
                    if response.statusCode != 200 && response.statusCode != 204 {
                        revocationError = self.httpError(data: data, response: response, fallback: "撤销 ChatGPT 登录会话失败")
                    }
                } catch {
                    revocationError = error
                }
            }

            do {
                if let current, SIWCOAuthRegistrationPolicy.isValidClientID(current.clientId) {
                    try? registrationStore.save(clientID: current.clientId, hostID: current.hostId)
                }
                let next = try SIWCKeychainStore.removeActiveAccount()
                self.refreshAccountSummaries()
                DispatchQueue.main.async {
                    if let revocationError {
                        completion(.failure(revocationError))
                    } else {
                        completion(.success(next))
                    }
                }
                return
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
        }
    }

    private func resolveChatGPTAccountID(accessToken: String) -> (accountID: String?, status: String) {
        let candidates: [(String, String)] = [
            ("userinfo", "https://auth.openai.com/userinfo"),
            ("me", "https://chatgpt.com/backend-api/me"),
            ("accountsCheckV4", "https://chatgpt.com/backend-api/accounts/check/v4-2023-04-27"),
            ("accountsCheck", "https://chatgpt.com/backend-api/wham/accounts/check"),
            ("accountsCheckAlt", "https://chatgpt.com/backend-api/accounts/check"),
        ]
        let lock = NSLock()
        let group = DispatchGroup()
        let queryQueue = DispatchQueue(label: "local.chatgpt.plus.account-lookup", qos: .utility, attributes: .concurrent)
        var accountIDs = [String?](repeating: nil, count: candidates.count)
        var diagnostics = [String](repeating: "", count: candidates.count)

        for (index, candidate) in candidates.enumerated() {
            guard let url = URL(string: candidate.1) else {
                diagnostics[index] = "\(candidate.0)=invalid-url"
                continue
            }
            group.enter()
            queryQueue.async {
                defer { group.leave() }
                var request = URLRequest(url: url)
                request.httpMethod = "GET"
                request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
                request.setValue("application/json", forHTTPHeaderField: "Accept")
                request.setValue("codex_cli_rs", forHTTPHeaderField: "originator")
                do {
                    let (data, response) = try SIWCHTTP.perform(request, timeout: 6)
                    guard response.statusCode == 200,
                          let object = SIWCJSON.object(data) else {
                        lock.lock()
                        diagnostics[index] = "\(candidate.0)=\(response.statusCode)"
                        lock.unlock()
                        return
                    }
                    if let accountID = Self.findExplicitAccountID(in: object) {
                        lock.lock()
                        accountIDs[index] = accountID
                        diagnostics[index] = "\(candidate.0)=ok"
                        lock.unlock()
                    } else {
                        lock.lock()
                        diagnostics[index] = "\(candidate.0)=200(no-id)"
                        lock.unlock()
                    }
                } catch {
                    lock.lock()
                    diagnostics[index] = "\(candidate.0)=error"
                    lock.unlock()
                }
            }
        }

        _ = group.wait(timeout: .now() + 7)
        lock.lock()
        let resolved = zip(candidates, accountIDs).first(where: { $0.1 != nil })
        let diagnosticText = diagnostics.filter { !$0.isEmpty }.joined(separator: "；")
        lock.unlock()
        if let resolved, let accountID = resolved.1 {
            return (accountID, "账号标识已通过 \(resolved.0.0) 解析")
        }
        return (nil, diagnosticText)
    }

    private static func findExplicitAccountID(in value: Any, depth: Int = 0) -> String? {
        guard depth < 8 else { return nil }
        let accountKeys = ["chatgpt_account_id", "account_id", "accountId"]

        if let dictionary = value as? [String: Any] {
            for key in accountKeys {
                if let string = dictionary[key] as? String, !string.isEmpty {
                    return string
                }
            }
            for containerKey in ["accounts", "organizations", "orgs", "workspaces"] {
                if let rows = dictionary[containerKey] as? [[String: Any]] {
                    for row in rows {
                        for key in ["id", "account_id", "chatgpt_account_id", "accountId"] {
                            if let string = row[key] as? String, !string.isEmpty {
                                return string
                            }
                        }
                    }
                }
            }
            for containerKey in ["account", "current_account", "currentAccount"] {
                if let account = dictionary[containerKey] as? [String: Any] {
                    for key in ["id", "account_id", "chatgpt_account_id", "accountId"] {
                        if let string = account[key] as? String, !string.isEmpty {
                            return string
                        }
                    }
                }
            }
            for nested in dictionary.values {
                if let found = findExplicitAccountID(in: nested, depth: depth + 1) {
                    return found
                }
            }
        } else if let array = value as? [Any] {
            for nested in array {
                if let found = findExplicitAccountID(in: nested, depth: depth + 1) {
                    return found
                }
            }
        }
        return nil
    }

    private func parseTokenResponse(
        data: Data,
        requireRefresh: Bool,
        fallbackScopes: [String]?
    ) throws -> SIWCTokenResponse {
        guard let object = SIWCJSON.object(data) else {
            throw SIWCError("ChatGPT 令牌响应格式无效", code: "invalid_token_response")
        }
        guard let accessToken = object["access_token"] as? String, !accessToken.isEmpty,
              let expiresIn = SIWCJSON.number(object["expires_in"]), expiresIn > 0 else {
            throw SIWCError("ChatGPT 令牌响应缺少有效的 access_token 或 expires_in", code: "invalid_token_response")
        }
        let scopeString = object["scope"] as? String
        let scopes = scopeString?.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" }).map(String.init)
            ?? fallbackScopes
            ?? []
        guard !scopes.isEmpty else {
            throw SIWCError("ChatGPT 令牌响应缺少授权范围", code: "invalid_token_response")
        }
        let refreshToken = (object["refresh_token"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        if (requireRefresh || scopes.contains("offline_access") || scopes.contains("chatgpt.tokens.use.direct")) && refreshToken == nil, requireRefresh {
            throw SIWCError("ChatGPT 令牌响应缺少 refresh_token", code: "invalid_token_response")
        }
        let earliestRefreshAt: String?
        if let string = object["earliest_refresh_at"] as? String {
            earliestRefreshAt = string
        } else if let number = SIWCJSON.number(object["earliest_refresh_at"]) {
            earliestRefreshAt = String(number)
        } else {
            earliestRefreshAt = nil
        }
        return SIWCTokenResponse(
            accessToken: accessToken,
            refreshToken: refreshToken,
            idToken: (object["id_token"] as? String).flatMap { $0.isEmpty ? nil : $0 },
            tokenType: (object["token_type"] as? String) ?? "Bearer",
            expiresAt: Date().addingTimeInterval(expiresIn),
            earliestRefreshAt: earliestRefreshAt,
            scopes: scopes
        )
    }

    private func formEncoded(_ pairs: [(String, String)]) -> Data {
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
        return Data(pairs.map { key, value in
            let encodedKey = key.addingPercentEncoding(withAllowedCharacters: allowed) ?? key
            let encodedValue = value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
            return "\(encodedKey)=\(encodedValue)"
        }.joined(separator: "&").utf8)
    }

    private func httpError(data: Data, response: HTTPURLResponse, fallback: String) -> SIWCError {
        let object = SIWCJSON.object(data)
        let nested = object?["error"] as? [String: Any]
        let code = (nested?["code"] as? String) ?? (nested?["type"] as? String) ?? (object?["error"] as? String)
        let message = (nested?["message"] as? String)
            ?? (object?["error_description"] as? String)
            ?? (object?["detail"] as? String)
            ?? (object?["message"] as? String)
            ?? fallback
        return SIWCError(
            "\(message) (HTTP \(response.statusCode))",
            code: code,
            retryable: response.statusCode == 429 || response.statusCode >= 500
        )
    }
}
