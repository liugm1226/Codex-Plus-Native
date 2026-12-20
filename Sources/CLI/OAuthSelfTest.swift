import Foundation

private final class TestURLBox {
    private let lock = NSLock()
    private var status: Int?
    private var errorText: String?

    func set(status: Int?, error: Error?) {
        lock.lock()
        self.status = status
        self.errorText = error?.localizedDescription
        lock.unlock()
    }

    func snapshot() -> (Int?, String?) {
        lock.lock()
        defer { lock.unlock() }
        return (status, errorText)
    }
}

@main
struct OAuthSelfTest {
    static func main() {
        var report: [String: Any] = ["passed": false]
        do {
            let server = SIWCLoopbackCallbackServer()
            let callbackBase = try server.start()
            guard var components = URLComponents(url: callbackBase, resolvingAgainstBaseURL: false) else {
                throw SIWCError("回调 URL 无效", code: "invalid_callback_url")
            }
            components.queryItems = [
                URLQueryItem(name: "code", value: "test-code"),
                URLQueryItem(name: "state", value: "test-state"),
                URLQueryItem(name: "client_id", value: "oaiapp_test"),
                URLQueryItem(name: "scope", value: "openid+profile+email+chatgpt.tokens.use.direct"),
            ]
            guard let requestURL = components.url else {
                throw SIWCError("回调请求 URL 无效", code: "invalid_callback_url")
            }

            var received: [String: String]?
            var callbackError: String?
            server.waitForCallback(timeout: 5) { result in
                switch result {
                case .success(let values):
                    received = values
                case .failure(let error):
                    callbackError = error.localizedDescription
                }
            }

            let box = TestURLBox()
            DispatchQueue.global().async {
                let semaphore = DispatchSemaphore(value: 0)
                URLSession.shared.dataTask(with: requestURL) { _, response, error in
                    box.set(status: (response as? HTTPURLResponse)?.statusCode, error: error)
                    semaphore.signal()
                }.resume()
                _ = semaphore.wait(timeout: .now() + 5)
            }

            let deadline = Date().addingTimeInterval(5)
            while received == nil && callbackError == nil && Date() < deadline {
                RunLoop.main.run(until: Date().addingTimeInterval(0.05))
            }
            guard let received else {
                throw SIWCError(callbackError ?? "未收到 OAuth 本地回调", code: "callback_missing")
            }
            guard received["code"] == "test-code",
                  received["state"] == "test-state",
                  received["client_id"] == "oaiapp_test" else {
                throw SIWCError("OAuth 回调参数解析不正确", code: "callback_values_invalid")
            }

            let hostID1 = try SIWCAppPaths.loadOrCreateHostID()
            let hostID2 = try SIWCAppPaths.loadOrCreateHostID()
            guard hostID1 == hostID2, hostID1.hasPrefix("urn:uuid:") else {
                throw SIWCError("OAuth host ID 持久化验证失败", code: "host_id_invalid")
            }

            let testDirectory = FileManager.default.temporaryDirectory
                .appendingPathComponent("chatgpt-plus-oauth-self-test-\(UUID().uuidString)", isDirectory: true)
            defer { try? FileManager.default.removeItem(at: testDirectory) }
            let registrationStore = SIWCRegistrationStore(
                fileURL: testDirectory.appendingPathComponent("siwc-oauth-registration.json", isDirectory: false)
            )
            try registrationStore.save(clientID: "oaiapp_test", hostID: hostID1)
            guard registrationStore.load(expectedHostID: hostID1)?.clientId == "oaiapp_test" else {
                throw SIWCError("OAuth 客户端注册信息持久化验证失败", code: "registration_invalid")
            }
            guard registrationStore.load(expectedHostID: "urn:uuid:00000000-0000-0000-0000-000000000000") == nil else {
                throw SIWCError("OAuth 客户端注册信息 host ID 隔离验证失败", code: "registration_host_mismatch")
            }
            guard !SIWCOAuthRegistrationPolicy.isValidClientID("dynamic_agent_client") else {
                throw SIWCError("OAuth 动态注册占位值未被拒绝", code: "placeholder_client_id_accepted")
            }
            try registrationStore.delete()
            guard registrationStore.load(expectedHostID: hostID1) == nil else {
                throw SIWCError("OAuth 客户端注册信息删除验证失败", code: "registration_delete_invalid")
            }

            let verifier = SIWCJWTVerifier()
            let discovery = try verifier.discovery()
            let (jwksData, jwksResponse) = try SIWCHTTP.perform(URLRequest(url: discovery.jwksURI))
            guard jwksResponse.statusCode == 200,
                  let jwksObject = SIWCJSON.object(jwksData),
                  let keys = jwksObject["keys"] as? [[String: Any]],
                  !keys.isEmpty else {
                throw SIWCError("无法读取 OpenAI JWKS 公钥", code: "jwks_unavailable")
            }
            for key in keys {
                _ = try verifier.validateJWKForTesting(key)
            }

            let httpState = box.snapshot()
            report = [
                "passed": true,
                "callbackCode": received["code"] ?? "",
                "callbackState": received["state"] ?? "",
                "callbackClientId": received["client_id"] ?? "",
                "callbackHTTPStatus": httpState.0 ?? 0,
                "hostId": hostID1,
                "registrationStore": "passed",
                "verifiedJWKCount": keys.count,
            ]
        } catch {
            report = [
                "passed": false,
                "error": error.localizedDescription,
            ]
        }

        if let data = try? JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys]),
           let text = String(data: data, encoding: .utf8) {
            print(text)
        }
        exit((report["passed"] as? Bool) == true ? 0 : 1)
    }
}
