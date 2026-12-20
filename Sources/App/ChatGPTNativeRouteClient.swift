import Foundation
import WebKit

@MainActor
protocol ChatGPTNativeRouteTransport: AnyObject {
    func fetch(
        id: String,
        path: String,
        method: String,
        body: Any?,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    )
}

/// Uses the ChatGPT Plus app-private persistent web session to call the same
/// ChatGPT backend APIs as the official web client. The web view is never
/// presented: native views in the local WebUI render the returned data.
@MainActor
final class ChatGPTNativeRouteClient: NSObject, WKNavigationDelegate, ChatGPTNativeRouteTransport {
    private struct PendingRequest {
        let id: String
        let path: String
        let method: String
        let body: Any?
        let completion: (Result<[String: Any], Error>) -> Void
    }

    private var webView: WKWebView?
    private var isReady = false
    private var isBooting = false
    private var currentRequest: PendingRequest?
    private var queuedRequests: [PendingRequest] = []
    private var timeoutWorkItem: DispatchWorkItem?
    private var webAccountID: String?
    private var webAccessToken: String?
    var credentialsProvider: (() -> (accessToken: String, accountID: String?)?)?

    /// Web routes accept the persistent cookie session. Only attach an OAuth
    /// bearer when both the token and ChatGPT account id are available; dynamic
    /// email-OAuth tokens intentionally omit the account id and must rely on the
    /// app-private web session instead.
    nonisolated static func authorizationHeaders(
        accessToken: String,
        accountID: String?
    ) -> [String: String] {
        let token = accessToken.trimmingCharacters(in: .whitespacesAndNewlines)
        let account = (accountID ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !token.isEmpty, !account.isEmpty else { return [:] }
        return [
            "authorization": "Bearer \(token)",
            "accountID": account,
        ]
    }

    func fetch(
        id: String,
        path: String,
        method: String = "GET",
        body: Any? = nil,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    ) {
        let cleanPath = path.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowedPath = cleanPath.hasPrefix("/backend-api/") || cleanPath == "/api/auth/session"
        guard allowedPath,
              !cleanPath.contains("://"),
              !cleanPath.contains("\n"),
              !cleanPath.contains("\r") else {
            completion(.failure(SIWCError("不支持的 ChatGPT 原生接口路径")))
            return
        }
        let cleanMethod = method.uppercased()
        guard ["GET", "POST", "PUT", "PATCH", "DELETE"].contains(cleanMethod) else {
            completion(.failure(SIWCError("不支持的 ChatGPT 原生请求方法")))
            return
        }
        queuedRequests.append(PendingRequest(
            id: id,
            path: cleanPath,
            method: cleanMethod,
            body: body,
            completion: completion
        ))
        drainIfNeeded()
    }

    private func drainIfNeeded() {
        guard currentRequest == nil, !queuedRequests.isEmpty else { return }
        currentRequest = queuedRequests.removeFirst()
        if isReady {
            executeCurrentRequest()
        } else {
            bootSessionIfNeeded()
        }
    }

    private func bootSessionIfNeeded() {
        guard !isBooting else { return }
        isBooting = true
        let configuration = WKWebViewConfiguration()
        // Separate application bundle => an isolated persistent ChatGPT session.
        configuration.websiteDataStore = .default()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = self
        webView = view
        view.load(URLRequest(url: URL(string: "https://chatgpt.com/api/auth/session")!))
        scheduleTimeout(seconds: 15)
    }

    private func executeCurrentRequest() {
        guard let request = currentRequest, let webView else { return }
        // WKWebView only creates bindings for keys present in this
        // dictionary, so always pass every parameter the script reads.
        var payload: [String: Any] = [
            "path": request.path,
            "method": request.method,
            "body": NSNull(),
            "authorization": NSNull(),
            "accountID": NSNull(),
        ]
        if let credentials = credentialsProvider?() {
            let headers = Self.authorizationHeaders(
                accessToken: credentials.accessToken,
                accountID: credentials.accountID
            )
            if let authorization = headers["authorization"] {
                payload["authorization"] = authorization
            }
            if let accountID = headers["accountID"] {
                payload["accountID"] = accountID
            }
        }
        // The app-private web session's access token and account id are the
        // credentials the official ChatGPT web client uses for these routes.
        // Prefer them over the email-OAuth connection, whose dynamic tokens
        // intentionally omit the ChatGPT account id.
        if let webAccessToken, !webAccessToken.isEmpty {
            payload["authorization"] = "Bearer \(webAccessToken)"
        }
        if let webAccountID, !webAccountID.isEmpty {
            payload["accountID"] = webAccountID
        }
        if let body = request.body, !(body is NSNull) {
            payload["body"] = body
        }
        let script = """
        // callAsyncJavaScript injects this dictionary as named parameters;
        // the function's `arguments` object is positional and does not expose
        // those keys. Always read path/method/body/authorization/accountID directly.
        const hasRequestBody = body !== undefined && body !== null;
        const routeMethod = String(method || "GET").toUpperCase();
        const routeBody = hasRequestBody && routeMethod !== "GET" && routeMethod !== "HEAD"
          ? JSON.stringify(body)
          : null;
        const routeHeaders = { Accept: "application/json" };
        if (routeBody !== null) routeHeaders["Content-Type"] = "application/json";
        if (authorization) routeHeaders.Authorization = authorization;
        if (accountID) {
          routeHeaders["ChatGPT-Account-ID"] = accountID;
          routeHeaders["X-OpenAI-Expected-Account-Id"] = accountID;
        }
        const response = await fetch(path, {
          method: routeMethod,
          credentials: "include",
          headers: routeHeaders,
          body: routeBody
        });
        const text = await response.text();
        let parsed = null;
        try { parsed = JSON.parse(text); } catch (_) {}
        return {
          ok: response.ok,
          status: response.status,
          url: response.url,
          body: parsed,
          text: parsed == null ? String(text || "").slice(0, 1400) : ""
        };
        """
        scheduleTimeout(seconds: 20)
        webView.callAsyncJavaScript(script, arguments: payload, in: nil, in: .page) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                guard let request = self.currentRequest else { return }
                self.currentRequest = nil
                self.cancelTimeout()
                switch result {
                case .failure(let error):
                    let nsError = error as NSError
                    let jsMessage = (nsError.userInfo["WKJavaScriptExceptionMessage"] as? String)?
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    let jsLine = nsError.userInfo["WKJavaScriptExceptionLineNumber"]
                    let jsColumn = nsError.userInfo["WKJavaScriptExceptionColumnNumber"]
                    let detail = [jsMessage, jsLine.map { "line \($0)" }, jsColumn.map { "column \($0)" }]
                        .compactMap { $0 }
                        .joined(separator: " · ")
                    let message = detail.isEmpty ? error.localizedDescription : "\(error.localizedDescription)（\(detail)）"
                    request.completion(.failure(SIWCError("ChatGPT 原生接口调用失败：\(message)")))
                case .success(let value):
                    let dictionary = value as? [String: Any] ?? [:]
                    let ok = (dictionary["ok"] as? Bool) ?? false
                    let status = (dictionary["status"] as? Int) ?? 0
                    if ok {
                        request.completion(.success(dictionary))
                    } else if status == 401 || status == 403 {
                        // Force a fresh session probe on the next attempt so a
                        // newly authorized web session is picked up immediately.
                        self.isReady = false
                        self.webAccessToken = nil
                        self.webAccountID = nil
                        request.completion(.failure(SIWCError("需要先连接本客户端自己的 ChatGPT 网页会话（HTTP \(status)）")))
                    } else {
                        var detail = String((dictionary["text"] as? String) ?? "")
                            .replacingOccurrences(of: "\n", with: " ")
                            .trimmingCharacters(in: .whitespacesAndNewlines)
                        if detail.isEmpty, let body = dictionary["body"], !(body is NSNull) {
                            if let bodyText = body as? String {
                                detail = bodyText
                            } else if let object = body as? [String: Any] {
                                if let message = object["detail"] as? String {
                                    detail = message
                                } else if let message = object["error"] as? String {
                                    detail = message
                                } else if let nested = object["error"] as? [String: Any],
                                          let message = nested["message"] as? String {
                                    detail = message
                                }
                            } else if JSONSerialization.isValidJSONObject(body),
                                      let data = try? JSONSerialization.data(withJSONObject: body),
                                      let encoded = String(data: data, encoding: .utf8) {
                                detail = encoded
                            }
                            detail = String(detail.prefix(600))
                        }
                        var endpoint = ""
                        if let responseURL = dictionary["url"] as? String,
                           let parsedURL = URL(string: responseURL) {
                            endpoint = parsedURL.path
                        }
                        let suffix = endpoint.isEmpty ? "" : " · 终点 \(endpoint)"
                        request.completion(.failure(SIWCError(detail.isEmpty ? "ChatGPT 接口请求失败（HTTP \(status)）\(suffix)" : "ChatGPT 接口请求失败（HTTP \(status)）\(suffix)：\(detail)")))
                    }
                }
                self.drainIfNeeded()
            }
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.isBooting = false
            self.isReady = webView.url?.host?.lowercased() == "chatgpt.com"
            if self.isReady {
                self.probeWebSession()
            } else {
                self.failCurrent("ChatGPT 网页会话尚未登录，请先在客户端内连接 ChatGPT 网页会话。")
            }
        }
    }

    /// Reads the app-private web session in memory. Account-scoped ChatGPT
    /// web APIs require the web access token and account id in addition to the
    /// session cookie. Secret values are never logged or persisted here.
    private func probeWebSession() {
        guard let webView, currentRequest != nil else { return }
        let script = """
        const sessionResponse = await fetch("/api/auth/session", {
          method: "GET",
          credentials: "include",
          headers: {
            Accept: "application/json",
            "X-OpenAI-Target-Path": "/api/auth/session",
            "X-OpenAI-Target-Route": "/api/auth/session"
          }
        });
        var session = {};
        try { session = await sessionResponse.json(); } catch (_) {}
        const accountID = session && session.account && typeof session.account.id === "string"
          ? session.account.id
          : null;
        const accessToken = session && typeof session.accessToken === "string"
          ? session.accessToken
          : null;
        return {
          ok: sessionResponse.ok,
          status: sessionResponse.status,
          url: sessionResponse.url,
          accountID,
          accessToken,
          signedIn: Boolean(session && session.user && accessToken)
        };
        """
        scheduleTimeout(seconds: 15)
        webView.callAsyncJavaScript(script, arguments: [:], in: nil, in: .page) { [weak self] result in
            DispatchQueue.main.async {
                guard let self, self.currentRequest != nil else { return }
                switch result {
                case .failure(let error):
                    let nsError = error as NSError
                    let jsMessage = (nsError.userInfo["WKJavaScriptExceptionMessage"] as? String)?
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    self.isReady = false
                    self.failCurrent("读取 ChatGPT 网页会话失败：\(jsMessage ?? error.localizedDescription)")
                    return
                case .success(let value):
                    guard let dictionary = value as? [String: Any] else {
                        self.isReady = false
                        self.failCurrent("读取 ChatGPT 网页会话返回了无法识别的数据。")
                        return
                    }
                    if let accountID = dictionary["accountID"] as? String, !accountID.isEmpty {
                        self.webAccountID = accountID
                    }
                    if let accessToken = dictionary["accessToken"] as? String, !accessToken.isEmpty {
                        self.webAccessToken = accessToken
                    }
                    if (dictionary["signedIn"] as? Bool) != true {
                        let status = (dictionary["status"] as? Int) ?? 0
                        let responseURL = (dictionary["url"] as? String) ?? ""
                        let endpoint = URL(string: responseURL)?.path ?? ""
                        self.isReady = false
                        self.webAccessToken = nil
                        self.webAccountID = nil
                        self.failCurrent("需要先在本客户端内完成 ChatGPT 网页会话授权（HTTP \(status) \(endpoint)），完成后会自动重试。")
                        return
                    }
                }
                self.cancelTimeout()
                self.executeCurrentRequest()
            }
        }
    }

    nonisolated func webView(
        _ webView: WKWebView,
        didFail navigation: WKNavigation!,
        withError error: Error
    ) {
        DispatchQueue.main.async { [weak self] in
            self?.isBooting = false
            self?.isReady = false
            self?.failCurrent("无法连接 ChatGPT 网页会话：\(error.localizedDescription)")
        }
    }

    nonisolated func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        DispatchQueue.main.async { [weak self] in
            self?.isBooting = false
            self?.isReady = false
            self?.failCurrent("无法连接 ChatGPT 网页会话：\(error.localizedDescription)")
        }
    }

    private func scheduleTimeout(seconds: TimeInterval) {
        cancelTimeout()
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.isBooting = false
            self.isReady = false
            self.failCurrent("ChatGPT 原生接口请求超时")
        }
        timeoutWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    private func cancelTimeout() {
        timeoutWorkItem?.cancel()
        timeoutWorkItem = nil
    }

    private func failCurrent(_ message: String) {
        cancelTimeout()
        guard let request = currentRequest else { return }
        currentRequest = nil
        request.completion(.failure(SIWCError(message)))
        drainIfNeeded()
    }
}
