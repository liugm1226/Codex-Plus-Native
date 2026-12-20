import Foundation
import WebKit

/// Uses the ChatGPT Plus app-private persistent web session to call the same
/// ChatGPT backend APIs as the official web client. The web view is never
/// presented: native views in the local WebUI render the returned data.
@MainActor
final class ChatGPTNativeRouteClient: NSObject, WKNavigationDelegate {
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
    var credentialsProvider: (() -> (accessToken: String, accountID: String?)?)?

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
        var payload: [String: Any] = [
            "path": request.path,
            "method": request.method,
        ]
        if let credentials = credentialsProvider?(), !credentials.accessToken.isEmpty {
            payload["authorization"] = "Bearer \(credentials.accessToken)"
            if let accountID = credentials.accountID, !accountID.isEmpty {
                payload["accountID"] = accountID
            }
        }
        if let body = request.body {
            payload["body"] = body
        }
        let script = """
        const body = arguments.body === undefined ? null : JSON.stringify(arguments.body);
        const headers = { Accept: "application/json" };
        if (body !== null) headers["Content-Type"] = "application/json";
        if (arguments.authorization) headers.Authorization = arguments.authorization;
        if (arguments.accountID) headers["ChatGPT-Account-ID"] = arguments.accountID;
        const response = await fetch(arguments.path, {
          method: arguments.method,
          credentials: "include",
          headers,
          body
        });
        const text = await response.text();
        let parsed = null;
        try { parsed = JSON.parse(text); } catch (_) {}
        return {
          ok: response.ok,
          status: response.status,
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
                    request.completion(.failure(SIWCError("ChatGPT 原生接口调用失败：\(error.localizedDescription)")))
                case .success(let value):
                    let dictionary = value as? [String: Any] ?? [:]
                    let ok = (dictionary["ok"] as? Bool) ?? false
                    let status = (dictionary["status"] as? Int) ?? 0
                    if ok {
                        request.completion(.success(dictionary))
                    } else if status == 401 || status == 403 {
                        request.completion(.failure(SIWCError("需要先登录 ChatGPT 网页会话（HTTP \(status)）")))
                    } else {
                        let detail = String((dictionary["text"] as? String) ?? "")
                            .replacingOccurrences(of: "\n", with: " ")
                            .trimmingCharacters(in: .whitespacesAndNewlines)
                        request.completion(.failure(SIWCError(detail.isEmpty ? "ChatGPT 接口请求失败（HTTP \(status)）" : "ChatGPT 接口请求失败（HTTP \(status)）：\(detail)")))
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
                self.cancelTimeout()
                self.executeCurrentRequest()
            } else {
                self.failCurrent("ChatGPT 网页会话尚未登录，请先在客户端内连接 ChatGPT 网页会话。")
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
