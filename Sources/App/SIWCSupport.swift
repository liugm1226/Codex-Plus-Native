import CryptoKit
import Foundation
import Security

struct SIWCError: Error, LocalizedError {
    let code: String?
    let message: String
    let retryable: Bool

    init(_ message: String, code: String? = nil, retryable: Bool = false) {
        self.code = code
        self.message = message
        self.retryable = retryable
    }

    var errorDescription: String? { message }

    var isSessionInvalidated: Bool {
        let normalizedCode = (code ?? "").lowercased()
        let normalizedMessage = message.lowercased()
        return normalizedCode == "invalid_grant" ||
            normalizedCode == "session_invalidated" ||
            normalizedCode == "refresh_token_missing" ||
            normalizedMessage.contains("refresh token has been invalidated") ||
            normalizedMessage.contains("fresh sign-in is required") ||
            normalizedMessage.contains("invalid_grant") ||
            normalizedMessage.contains("登录会话已失效") ||
            normalizedMessage.contains("需要重新登录")
    }
}

struct SIWCConnection: Codable {
    var email: String?
    var name: String?
    var subject: String
    var clientId: String
    var hostId: String
    var idToken: String
    var accessToken: String
    var refreshToken: String
    var tokenType: String
    var expiresAt: Date
    var earliestRefreshAt: String?
    var scopes: [String]
    var savedAt: Date
    var chatgptAccountId: String? = nil
    var chatgptPlanType: String? = nil
    var accountLookupStatus: String? = nil

    var hasOfficialCodexAuthorization: Bool {
        scopes.contains("api.connectors.invoke") || scopes.contains("api.connectors.read")
    }

    var hasChatGPTPlanUsage: Bool {
        hasOfficialCodexAuthorization || scopes.contains("chatgpt.tokens.use.direct")
    }

    /// Short, stable local identifier used for account switching and per-account
    /// runtime directories. Never use raw tokens or email addresses as object keys.
    var accountKey: String {
        let identity = subject.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? (email ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            : subject.trimmingCharacters(in: .whitespacesAndNewlines)
        let digest = SHA256.hash(data: Data(identity.utf8))
        return digest.prefix(12).map { String(format: "%02x", $0) }.joined()
    }
}

struct SIWCAccountSummary: Codable {
    let id: String
    let email: String
    let name: String
    let planType: String
    let isActive: Bool
}

struct SIWCAccountProfile: Codable, Equatable {
    var id: String
    var picture: String?
    var updatedAt: Date
}

/// Backwards-compatible wrapper stored in the existing Keychain item. Older
/// installations decode as one account; saving any mutation upgrades to v2.
struct SIWCCredentialStore: Codable {
    var version: Int = 2
    var activeAccountKey: String
    var accounts: [SIWCConnection]

    func connection(id: String) -> SIWCConnection? {
        accounts.first { $0.accountKey == id }
    }

    var activeConnection: SIWCConnection? {
        connection(id: activeAccountKey) ?? accounts.first
    }

    mutating func upsert(_ connection: SIWCConnection, activate: Bool) {
        let key = connection.accountKey
        if let index = accounts.firstIndex(where: { $0.accountKey == key }) {
            accounts[index] = connection
        } else {
            accounts.append(connection)
        }
        if activate || activeAccountKey.isEmpty || accounts.first(where: { $0.accountKey == activeAccountKey }) == nil {
            activeAccountKey = key
        }
    }

    var summaries: [SIWCAccountSummary] {
        let active = activeConnection?.accountKey ?? activeAccountKey
        return accounts.map { connection in
            SIWCAccountSummary(
                id: connection.accountKey,
                email: connection.email ?? "",
                name: connection.name ?? "",
                planType: connection.chatgptPlanType ?? "",
                isActive: connection.accountKey == active
            )
        }
    }
}

enum SIWCOAuthRegistrationPolicy {
    /// Official Codex OAuth application client used by the current first-party
    /// simplified authorization flow.
    static let officialClientID = "app_EMoamEEZ73f0CkXaXp7hrann"
    static let officialOriginator = "codex_cli_rs"
    /// Legacy dynamic-registration placeholder; never send this to the
    /// authorization endpoint.
    static let placeholderClientID = "dynamic_agent_client"
    static let version = 1

    static func isValidClientID(_ value: String) -> Bool {
        guard !value.isEmpty,
              value.count <= 255,
              value != placeholderClientID else {
            return false
        }
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-.")
        return value.unicodeScalars.allSatisfy { allowed.contains($0) }
    }
}

struct SIWCOAuthRegistration: Codable, Equatable {
    let version: Int
    let hostId: String
    let clientId: String
}

final class SIWCRegistrationStore {
    private let fileURL: URL

    init(fileURL: URL = SIWCAppPaths.registrationFile) {
        self.fileURL = fileURL
    }

    func load(expectedHostID: String) -> SIWCOAuthRegistration? {
        guard let data = try? Data(contentsOf: fileURL),
              let record = try? JSONDecoder().decode(SIWCOAuthRegistration.self, from: data),
              record.version == SIWCOAuthRegistrationPolicy.version,
              record.hostId == expectedHostID,
              SIWCOAuthRegistrationPolicy.isValidClientID(record.clientId) else {
            return nil
        }
        return record
    }

    func save(clientID: String, hostID: String) throws {
        guard SIWCOAuthRegistrationPolicy.isValidClientID(clientID) else {
            throw SIWCError("无法保存无效的 ChatGPT OAuth 客户端注册号", code: "invalid_client_id")
        }
        guard !hostID.isEmpty, hostID.count <= 255 else {
            throw SIWCError("无法保存无效的 ChatGPT OAuth host ID", code: "invalid_host_id")
        }

        let directory = fileURL.deletingLastPathComponent()
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let record = SIWCOAuthRegistration(
                version: SIWCOAuthRegistrationPolicy.version,
                hostId: hostID,
                clientId: clientID
            )
            let data = try JSONEncoder().encode(record)
            try data.write(to: fileURL, options: .atomic)
            try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: fileURL.path)
        } catch {
            throw SIWCError("无法保存 ChatGPT OAuth 客户端注册信息：\(error.localizedDescription)", code: "registration_write_failed")
        }
    }

    func delete() throws {
        do {
            try FileManager.default.removeItem(at: fileURL)
        } catch CocoaError.fileNoSuchFile {
            return
        } catch {
            throw SIWCError("无法删除 ChatGPT OAuth 客户端注册信息：\(error.localizedDescription)", code: "registration_delete_failed")
        }
    }
}

enum SIWCJWTAuthClaims {
    static func decodePayload(_ token: String) -> [String: Any]? {
        let segments = token.split(separator: ".", omittingEmptySubsequences: false)
        guard segments.count == 3,
              let payloadData = SIWCBase64URL.decode(String(segments[1])) else {
            return nil
        }
        return SIWCJSON.object(payloadData)
    }

    static func parse(_ token: String) -> (accountId: String?, planType: String?) {
        guard let payload = decodePayload(token) else {
            return (nil, nil)
        }
        return parse(payload: payload)
    }

    static func parse(payload: [String: Any]) -> (accountId: String?, planType: String?) {
        let auth = payload["https://api.openai.com/auth"] as? [String: Any] ?? [:]
        let accountId = (auth["chatgpt_account_id"] as? String)
            ?? (payload["chatgpt_account_id"] as? String)
        let planType = (auth["chatgpt_plan_type"] as? String)
            ?? (payload["chatgpt_plan_type"] as? String)
        return (accountId?.isEmpty == false ? accountId : nil,
                planType?.isEmpty == false ? planType : nil)
    }

    static func parseAvatarIdentity(
        accessToken: String,
        idToken: String
    ) -> (userId: String?, picture: String?) {
        var userID: String?
        var picture: String?

        if let payload = decodePayload(accessToken) {
            let auth = payload["https://api.openai.com/auth"] as? [String: Any] ?? [:]
            for key in ["chatgpt_user_id", "user_id"] {
                if userID == nil, let value = (auth[key] as? String) ?? (payload[key] as? String),
                   !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    userID = value
                    break
                }
            }
        }

        if let payload = decodePayload(idToken) {
            let auth = payload["https://api.openai.com/auth"] as? [String: Any] ?? [:]
            let profile = payload["https://api.openai.com/profile"] as? [String: Any] ?? [:]
            if userID == nil {
                for key in ["chatgpt_user_id", "user_id", "sub"] {
                    if let value = (auth[key] as? String) ?? (payload[key] as? String),
                       !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        userID = value
                        break
                    }
                }
            }
            let rawPicture = (profile["picture"] as? String) ?? (payload["picture"] as? String) ?? ""
            let trimmedPicture = rawPicture.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmedPicture.isEmpty { picture = trimmedPicture }
        }

        return (
            userID.map { String($0.prefix(256)) },
            picture.map { String($0.prefix(2048)) }
        )
    }

    static func describeClaimShape(_ token: String) -> String {
        let segments = token.split(separator: ".", omittingEmptySubsequences: false)
        guard segments.count == 3,
              let payloadData = SIWCBase64URL.decode(String(segments[1])),
              let payload = SIWCJSON.object(payloadData) else {
            return "non-jwt"
        }
        let topKeys = payload.keys.sorted().joined(separator: ",")
        let auth: String
        if let authDictionary = payload["https://api.openai.com/auth"] as? [String: Any] {
            auth = authDictionary.keys.sorted().joined(separator: ",")
        } else {
            auth = "none"
        }
        return "top=[\(topKeys)] auth=[\(auth)]"
    }
}

final class SIWCKeychainStore {
    // v4 is accessed exclusively through a byte-stable signed helper. macOS keys
    // local-self-signed Keychain ACLs to the calling executable's CodeDirectory;
    // keeping the helper binary unchanged across app rebuilds preserves access
    // without ever showing the repeated "Always Allow" prompt. Older v1-v3 items
    // are intentionally left untouched so merely launching the app cannot prompt.
    static let service = "local.chatgpt.plus.siwc.v4"
    static let account = "profile-v1"

    static func load() throws -> SIWCConnection? {
        try loadStore()?.activeConnection
    }

    static func loadStore() throws -> SIWCCredentialStore? {
        let result = try runHelper(command: "read")
        if result.status == 2 {
            return nil
        }
        guard result.status == 0 else {
            throw SIWCError("读取 ChatGPT 登录凭据失败：\(helperMessage(result.stderr, status: result.status))", code: "keychain_read_failed")
        }
        let decoder = JSONDecoder()
        if let store = try? decoder.decode(SIWCCredentialStore.self, from: result.stdout),
           !store.accounts.isEmpty {
            return store
        }
        do {
            let connection = try decoder.decode(SIWCConnection.self, from: result.stdout)
            return SIWCCredentialStore(
                activeAccountKey: connection.accountKey,
                accounts: [connection]
            )
        } catch {
            throw SIWCError("已保存的 ChatGPT 登录凭据无法解析：\(error.localizedDescription)", code: "keychain_decode_failed")
        }
    }

    static func save(_ connection: SIWCConnection) throws {
        var store = (try? loadStore()) ?? SIWCCredentialStore(activeAccountKey: "", accounts: [])
        store.upsert(connection, activate: store.activeAccountKey.isEmpty || store.connection(id: store.activeAccountKey) == nil)
        try saveStore(store)
    }

    static func saveAccount(_ connection: SIWCConnection, activate: Bool) throws {
        var store = (try? loadStore()) ?? SIWCCredentialStore(activeAccountKey: "", accounts: [])
        store.upsert(connection, activate: activate)
        try saveStore(store)
    }

    static func saveStore(_ store: SIWCCredentialStore) throws {
        var normalized = store
        if normalized.activeAccountKey.isEmpty || normalized.connection(id: normalized.activeAccountKey) == nil {
            normalized.activeAccountKey = normalized.accounts.first?.accountKey ?? ""
        }
        let data: Data
        do {
            data = try JSONEncoder().encode(normalized)
        } catch {
            throw SIWCError("无法编码 ChatGPT 登录凭据：\(error.localizedDescription)", code: "keychain_encode_failed")
        }

        let result = try runHelper(command: "save", input: data)
        guard result.status == 0 else {
            throw SIWCError("保存 ChatGPT 登录凭据失败：\(helperMessage(result.stderr, status: result.status))", code: "keychain_save_failed")
        }
    }

    static func activateAccount(id: String) throws -> SIWCConnection? {
        guard var store = try loadStore(),
              let connection = store.connection(id: id) else {
            throw SIWCError("找不到要切换的 ChatGPT 账号", code: "account_not_found")
        }
        store.activeAccountKey = id
        try saveStore(store)
        return connection
    }

    static func removeActiveAccount() throws -> SIWCConnection? {
        guard var store = try loadStore() else { return nil }
        let activeKey = store.activeConnection?.accountKey ?? store.activeAccountKey
        store.accounts.removeAll { $0.accountKey == activeKey }
        store.activeAccountKey = store.accounts.first?.accountKey ?? ""
        if store.accounts.isEmpty {
            try delete()
            return nil
        }
        try saveStore(store)
        return store.activeConnection
    }

    static func summaries() -> [SIWCAccountSummary] {
        (try? loadStore())?.summaries ?? []
    }

    static func delete() throws {
        let result = try runHelper(command: "delete")
        guard result.status == 0 else {
            throw SIWCError("删除 ChatGPT 登录凭据失败：\(helperMessage(result.stderr, status: result.status))", code: "keychain_delete_failed")
        }
    }

    private static func runHelper(
        command: String,
        input: Data? = nil
    ) throws -> (status: Int32, stdout: Data, stderr: Data) {
        guard let resourceURL = Bundle.main.resourceURL else {
            throw SIWCError("无法定位 ChatGPT Plus 应用资源目录", code: "keychain_helper_missing")
        }
        let helperURL = resourceURL.appendingPathComponent("ChatGPTKeychainHelper", isDirectory: false)
        guard FileManager.default.isExecutableFile(atPath: helperURL.path) else {
            throw SIWCError("ChatGPT Plus 安全凭据组件缺失", code: "keychain_helper_missing")
        }

        let process = Process()
        process.executableURL = helperURL
        process.arguments = [command]
        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        let stdinPipe = Pipe()
        process.standardOutput = stdoutPipe
        process.standardError = stderrPipe
        process.standardInput = stdinPipe
        do {
            try process.run()
        } catch {
            throw SIWCError("无法启动安全凭据组件：\(error.localizedDescription)", code: "keychain_helper_launch_failed")
        }
        if let input {
            stdinPipe.fileHandleForWriting.write(input)
        }
        stdinPipe.fileHandleForWriting.closeFile()
        let stdout = stdoutPipe.fileHandleForReading.readDataToEndOfFile()
        let stderr = stderrPipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, stdout, stderr)
    }

    private static func helperMessage(_ data: Data, status: Int32) -> String {
        let message = String(data: data, encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return message.isEmpty ? "helper exit \(status)" : message
    }
}

enum SIWCAppPaths {
    static var supportDirectory: URL {
        let base = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support", isDirectory: true)
        return base.appendingPathComponent("ChatGPT Plus", isDirectory: true)
    }

    static var hostIDFile: URL {
        supportDirectory.appendingPathComponent("siwc-host-id", isDirectory: false)
    }

    static var registrationFile: URL {
        supportDirectory.appendingPathComponent("siwc-oauth-registration.json", isDirectory: false)
    }

    static var codexHome: URL {
        supportDirectory.appendingPathComponent("codex-home", isDirectory: true)
    }

    static func loadOrCreateHostID() throws -> String {
        let fileManager = FileManager.default
        do {
            try fileManager.createDirectory(at: supportDirectory, withIntermediateDirectories: true)
        } catch {
            throw SIWCError("无法创建应用支持目录：\(error.localizedDescription)", code: "app_support_failed")
        }

        if let data = try? Data(contentsOf: hostIDFile),
           let value = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
           isValidHostID(value) {
            return value
        }

        let value = "urn:uuid:\(UUID().uuidString.lowercased())"
        do {
            try Data(value.utf8).write(to: hostIDFile, options: .atomic)
            try? fileManager.setAttributes([.posixPermissions: 0o600], ofItemAtPath: hostIDFile.path)
        } catch {
            throw SIWCError("无法保存本机 OAuth host ID：\(error.localizedDescription)", code: "host_id_write_failed")
        }
        return value
    }

    private static func isValidHostID(_ value: String) -> Bool {
        guard value.hasPrefix("urn:uuid:") else { return false }
        let raw = String(value.dropFirst("urn:uuid:".count))
        return UUID(uuidString: raw) != nil
    }
}

enum SIWCBase64URL {
    static func encode(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func decode(_ value: String) -> Data? {
        var text = value
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let remainder = text.count % 4
        if remainder != 0 {
            text += String(repeating: "=", count: 4 - remainder)
        }
        return Data(base64Encoded: text)
    }
}

enum SIWCRandom {
    static func value(byteCount: Int = 32) -> String {
        var bytes = [UInt8](repeating: 0, count: byteCount)
        let count = byteCount
        let status = bytes.withUnsafeMutableBytes { buffer in
            SecRandomCopyBytes(kSecRandomDefault, count, buffer.baseAddress!)
        }
        if status != errSecSuccess {
            for index in bytes.indices {
                bytes[index] = UInt8.random(in: 0...255)
            }
        }
        return SIWCBase64URL.encode(Data(bytes))
    }
}

enum SIWCJSON {
    static func object(_ data: Data) -> [String: Any]? {
        (try? JSONSerialization.jsonObject(with: data, options: [])) as? [String: Any]
    }

    static func string(_ value: Any?) -> String? {
        value as? String
    }

    static func number(_ value: Any?) -> Double? {
        if let number = value as? NSNumber { return number.doubleValue }
        if let string = value as? String { return Double(string) }
        return nil
    }
}
