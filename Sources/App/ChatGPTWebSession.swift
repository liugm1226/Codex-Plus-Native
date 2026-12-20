import Foundation
import WebKit

struct ChatGPTWebAuth {
    let accessToken: String
    let expiresAt: Date
    let accountID: String?

    init(accessToken: String, expiresAt: Date, accountID: String? = nil) {
        self.accessToken = accessToken
        self.expiresAt = expiresAt
        self.accountID = accountID
    }

    var remainingSeconds: Int {
        max(0, Int(floor(expiresAt.timeIntervalSinceNow)))
    }
}

enum ChatGPTWebSessionError: LocalizedError {
    case missingToken
    case tokenExpired
    case navigationFailed(String)
    case linkSessionFailed(String)
    case usageRequestFailed(String)
    case webSessionRequired
    case invalidResponse
    case timedOut

    var errorDescription: String? {
        switch self {
        case .missingToken:
            return "当前 ChatGPT Plus 登录没有可用的网页会话令牌，请重新登录后再试。"
        case .tokenExpired:
            return "当前 ChatGPT Plus 登录令牌已过期，正在刷新后重试。"
        case .navigationFailed(let reason):
            return "无法连接 ChatGPT 网页会话：\(reason)"
        case .linkSessionFailed(let reason):
            return "无法将当前 ChatGPT Plus 登录态关联到网页会话：\(reason)"
        case .usageRequestFailed(let reason):
            return "读取 ChatGPT 套餐额度失败：\(reason)"
        case .webSessionRequired:
            return "需要先在本机完成一次 ChatGPT 网页会话登录，才能读取实时套餐额度。现有邮箱 OAuth 登录不会被修改。"
        case .invalidResponse:
            return "ChatGPT 返回了无法识别的套餐额度数据。"
        case .timedOut:
            return "连接 ChatGPT 网页会话超时，请检查网络后重试。"
        }
    }
}

@MainActor
final class ChatGPTWebQuotaClient: NSObject, WKNavigationDelegate {
    private static let sessionURL = URL(string: "https://chatgpt.com/api/auth/session")!
    private var webView: WKWebView?
    private var completion: ((Result<[String: Any], Error>) -> Void)?
    private var timeoutWorkItem: DispatchWorkItem?
    private var directFailure: Error?

    func fetchUsage(
        auth: ChatGPTWebAuth,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    ) {
        finish(.failure(ChatGPTWebSessionError.invalidResponse))
        guard !auth.accessToken.isEmpty else {
            completion(.failure(ChatGPTWebSessionError.missingToken))
            return
        }
        guard auth.remainingSeconds > 0 else {
            completion(.failure(ChatGPTWebSessionError.tokenExpired))
            return
        }

        self.completion = completion
        self.directFailure = nil
        if let accountID = auth.accountID, !accountID.isEmpty {
            attemptDirectUsage(auth: auth) { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let body):
                    self.finish(.success(body))
                case .failure(let error):
                    self.directFailure = error
                    self.startWebSession()
                }
            }
        } else {
            // The dynamic email-OAuth token deliberately has no
            // chatgpt_account_id; /backend-api/wham/usage rejects it with 401.
            // Go straight to this app's isolated ChatGPT web session instead.
            startWebSession()
        }
    }

    private func attemptDirectUsage(
        auth: ChatGPTWebAuth,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    ) {
        guard let url = URL(string: "https://chatgpt.com/backend-api/wham/usage") else {
            completion(.failure(ChatGPTWebSessionError.usageRequestFailed("接口地址无效")))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 6
        request.setValue("Bearer \(auth.accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("codex", forHTTPHeaderField: "OAI-App-Brand")
        request.setValue("1", forHTTPHeaderField: "x-openai-codex-pricing-chooser")
        request.setValue("codex_cli_rs", forHTTPHeaderField: "originator")
        if let accountID = auth.accountID, !accountID.isEmpty {
            request.setValue(accountID, forHTTPHeaderField: "ChatGPT-Account-ID")
        }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpShouldSetCookies = false
        configuration.httpCookieStorage = nil
        URLSession(configuration: configuration).dataTask(with: request) { [weak self] data, response, error in
            guard self != nil else { return }
            let finish: (Result<[String: Any], Error>) -> Void = { value in
                DispatchQueue.main.async { completion(value) }
            }
            if let error {
                finish(.failure(ChatGPTWebSessionError.usageRequestFailed(error.localizedDescription)))
                return
            }
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            if (200...299).contains(status),
               let data,
               let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                finish(.success(object))
                return
            }
            var detail = "HTTP \(status)"
            if let data, !data.isEmpty, let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
                detail += " · \(text.prefix(280))"
            }
            finish(.failure(ChatGPTWebSessionError.usageRequestFailed(detail)))
        }.resume()
    }

    private func startWebSession() {
        let configuration = WKWebViewConfiguration()
        // ChatGPT Plus keeps its own isolated persistent web-session store. It is
        // never shared with Chrome or the official Codex client.
        configuration.websiteDataStore = .default()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        self.webView = webView

        let timeout = DispatchWorkItem { [weak self] in
            guard let self else { return }
            if let directFailure = self.directFailure {
                self.finish(.failure(directFailure))
            } else {
                self.finish(.failure(ChatGPTWebSessionError.timedOut))
            }
        }
        timeoutWorkItem = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + 12, execute: timeout)
        webView.load(URLRequest(url: Self.sessionURL))
    }

    private func finish(_ result: Result<[String: Any], Error>) {
        timeoutWorkItem?.cancel()
        timeoutWorkItem = nil
        let callback = completion
        completion = nil
        webView?.stopLoading()
        webView?.navigationDelegate = nil
        webView = nil
        callback?(result)
    }

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DispatchQueue.main.async { [weak self] in
            self?.fetchWhamUsage()
        }
    }

    nonisolated func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        DispatchQueue.main.async { [weak self] in
            self?.finish(.failure(ChatGPTWebSessionError.navigationFailed(error.localizedDescription)))
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        DispatchQueue.main.async { [weak self] in
            self?.finish(.failure(ChatGPTWebSessionError.navigationFailed(error.localizedDescription)))
        }
    }

    private func fetchWhamUsage() {
        guard let webView else {
            finish(.failure(ChatGPTWebSessionError.invalidResponse))
            return
        }
        let script = """
        const response = await fetch("/backend-api/wham/usage", {
          method: "GET",
          credentials: "include",
          headers: {
            "OAI-App-Brand": "codex",
            "x-openai-codex-pricing-chooser": "1"
          }
        });
        const text = await response.text();
        let body = null;
        try { body = JSON.parse(text); } catch (_) {}
        return {
          ok: response.ok,
          status: response.status,
          body: body,
          text: body == null ? String(text || "").slice(0, 800) : ""
        };
        """
        webView.callAsyncJavaScript(script, arguments: [:], in: nil, in: .page) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .failure(let error):
                    self.finish(.failure(ChatGPTWebSessionError.usageRequestFailed(error.localizedDescription)))
                case .success(let value):
                    let dictionary = value as? [String: Any] ?? [:]
                    let ok = (dictionary["ok"] as? Bool) ?? false
                    let status = (dictionary["status"] as? Int) ?? 0
                    if ok, let body = dictionary["body"] as? [String: Any] {
                        self.finish(.success(body))
                    } else if status == 401 || status == 403 {
                        self.finish(.failure(ChatGPTWebSessionError.webSessionRequired))
                    } else {
                        let text = String((dictionary["text"] as? String) ?? "")
                            .replacingOccurrences(of: "\\n", with: " ")
                            .trimmingCharacters(in: .whitespacesAndNewlines)
                        let webError = text.isEmpty ? "HTTP \(status)" : "HTTP \(status) · \(text)"
                        if let directFailure = self.directFailure {
                            self.finish(.failure(ChatGPTWebSessionError.usageRequestFailed(
                                "\(directFailure.localizedDescription)；网页会话回退：\(webError)"
                            )))
                        } else {
                            self.finish(.failure(ChatGPTWebSessionError.usageRequestFailed(webError)))
                        }
                    }
                }
            }
        }
    }
}
