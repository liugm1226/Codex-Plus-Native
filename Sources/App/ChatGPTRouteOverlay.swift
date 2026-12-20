import AppKit
import Foundation
import WebKit

enum ChatGPTRoute: String {
    case openDot
    case webDotSetup
    case openLibrary
    case webScheduled
    case webPlugins
    case webLogin
    case usageSettings
    case upgradePlan
    case accountProfile
    case helpCenter
    case privacyCenter
    case releaseNotes
    case termsOfUse
    case privacyPolicy
    case reportProblem

    var url: URL {
        switch self {
        case .openDot: return URL(string: "https://chatgpt.com/dots/home")!
        case .webDotSetup: return URL(string: "https://chatgpt.com/dots/new")!
        case .openLibrary: return URL(string: "https://chatgpt.com/library")!
        case .webScheduled: return URL(string: "https://chatgpt.com/scheduled")!
        case .webPlugins: return URL(string: "https://chatgpt.com/plugins")!
        case .webLogin: return URL(string: "https://chatgpt.com/")!
        case .usageSettings: return URL(string: "https://chatgpt.com/codex/settings/usage")!
        case .upgradePlan: return URL(string: "https://chatgpt.com/#pricing")!
        case .accountProfile: return URL(string: "https://chatgpt.com/#settings/Account")!
        case .helpCenter: return URL(string: "https://help.openai.com/")!
        case .privacyCenter: return URL(string: "https://privacy.openai.com/")!
        case .releaseNotes: return URL(string: "https://help.openai.com/en/articles/6825453-chatgpt-release-notes")!
        case .termsOfUse: return URL(string: "https://openai.com/policies/terms-of-use/")!
        case .privacyPolicy: return URL(string: "https://openai.com/policies/privacy-policy/")!
        case .reportProblem: return URL(string: "https://help.openai.com/")!
        }
    }

    var title: String {
        switch self {
        case .openDot: return "Dot"
        case .webDotSetup: return "开通 Dot"
        case .openLibrary: return "资料空间"
        case .webScheduled: return "定时任务"
        case .webPlugins: return "插件"
        case .webLogin: return "连接 ChatGPT 网页会话"
        case .usageSettings: return "管理用量"
        case .upgradePlan: return "升级订阅套餐"
        case .accountProfile: return "个人资料"
        case .helpCenter: return "帮助中心"
        case .privacyCenter: return "隐私中心"
        case .releaseNotes: return "更新日志"
        case .termsOfUse: return "服务条款"
        case .privacyPolicy: return "隐私政策"
        case .reportProblem: return "报告问题"
        }
    }
}

/// Hosts an official ChatGPT web route inside the main window's content area.
/// The native Plus sidebar remains interactive and the remote page receives its
/// own app-private persistent WKWebsiteDataStore session.
@MainActor
final class ChatGPTRouteOverlay: NSObject, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {
    private static let messageName = "chatgptPlusRouteBridge"

    private weak var hostView: NSView?
    private let container = NSView()
    private var webView: WKWebView!
    private var leadingConstraint: NSLayoutConstraint?
    private var currentRoute: ChatGPTRoute?
    private var closeOnAuthentication = false
    private var onAuthentication: (() -> Void)?
    var onRouteClosed: (() -> Void)?
    private var lastAuthenticationNotice = Date.distantPast

    init(hostView: NSView, onAuthentication: @escaping () -> Void) {
        self.hostView = hostView
        self.onAuthentication = onAuthentication
        super.init()

        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        let controller = WKUserContentController()
        controller.addUserScript(WKUserScript(
            source: Self.injectedScript(),
            injectionTime: .atDocumentStart,
            forMainFrameOnly: false
        ))
        controller.add(self, name: Self.messageName)
        configuration.userContentController = controller

        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsMagnification = false
        if #available(macOS 12.0, *) {
            webView.underPageBackgroundColor = .black
        }

        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.black.cgColor
        container.isHidden = true
        container.translatesAutoresizingMaskIntoConstraints = false
        webView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(webView)
        hostView.addSubview(container)

        let leading = container.leadingAnchor.constraint(equalTo: hostView.leadingAnchor, constant: 260)
        leadingConstraint = leading
        NSLayoutConstraint.activate([
            leading,
            container.trailingAnchor.constraint(equalTo: hostView.trailingAnchor),
            container.topAnchor.constraint(equalTo: hostView.topAnchor),
            container.bottomAnchor.constraint(equalTo: hostView.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            webView.topAnchor.constraint(equalTo: container.topAnchor),
            webView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ])
    }

    func updateSidebarInset(_ width: CGFloat) {
        leadingConstraint?.constant = max(0, min(420, width))
        hostView?.layoutSubtreeIfNeeded()
    }

    func show(_ route: ChatGPTRoute) {
        let wasVisible = !container.isHidden
        currentRoute = route
        closeOnAuthentication = route == .webLogin
        container.isHidden = false
        if wasVisible, route != .webLogin, webView.url?.absoluteString == route.url.absoluteString {
            return
        }
        webView.load(URLRequest(url: route.url, cachePolicy: .reloadIgnoringLocalCacheData))
    }

    func hide() {
        let wasVisible = !container.isHidden
        closeOnAuthentication = false
        webView.stopLoading()
        container.isHidden = true
        currentRoute = nil
        if wasVisible { onRouteClosed?() }
    }

    nonisolated func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        DispatchQueue.main.async { [weak self] in
            self?.handleRouteMessage(message.body)
        }
    }

    private func handleRouteMessage(_ body: Any) {
        guard let dictionary = body as? [String: Any],
              let event = dictionary["event"] as? String,
              event == "authenticated" else { return }
        let now = Date()
        if now.timeIntervalSince(lastAuthenticationNotice) > 8 {
            lastAuthenticationNotice = now
            onAuthentication?()
        }
        if closeOnAuthentication, currentRoute == .webLogin {
            hide()
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DispatchQueue.main.async { [weak self] in
            self?.webView.evaluateJavaScript("window.dispatchEvent(new Event('chatgpt-plus-route-ready'))", completionHandler: nil)
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        DispatchQueue.main.async { [weak self] in
            self?.currentRoute = nil
        }
    }

    nonisolated func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }
        if let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" || scheme == "about" {
            decisionHandler(.allow)
        } else {
            NSWorkspace.shared.open(url)
            decisionHandler(.cancel)
        }
    }

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for action: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if let url = action.request.url {
            let host = url.host?.lowercased() ?? ""
            if host == "chatgpt.com" || host.hasSuffix(".chatgpt.com") || host == "openai.com" || host.hasSuffix(".openai.com") || host == "auth.openai.com" {
                webView.load(URLRequest(url: url))
            } else {
                NSWorkspace.shared.open(url)
            }
        }
        return nil
    }

    private static func injectedScript() -> String {
        """
        (() => {
          if (window.__chatgptPlusInjected) return;
          window.__chatgptPlusInjected = true;
          const style = document.createElement('style');
          style.id = 'chatgpt-plus-route-style';
          style.textContent = `
            :root { --spacing-token-sidebar: 0px !important; --sidebar-width: 0px !important; }
            html[data-chatgpt-plus-route='true'] #stage-slideover-sidebar,
            html[data-chatgpt-plus-route='true'] [data-testid='sidebar'],
            html[data-chatgpt-plus-route='true'] [data-testid='accounts-profile-button'] { display: none !important; }
          `;
          const attachStyle = () => {
            document.documentElement.dataset.chatgptPlusRoute = 'true';
            if (!document.getElementById('chatgpt-plus-route-style')) (document.head || document.documentElement).appendChild(style);
          };
          const hideNativeSidebar = () => {
            attachStyle();
            const selectors = [
              '#stage-slideover-sidebar',
              'nav[aria-label="Chat history"]',
              'nav[aria-label="聊天记录"]',
              'nav[aria-label="Sidebar shortcuts"]',
              '[data-testid="sidebar"]'
            ];
            for (const selector of selectors) {
              for (const node of document.querySelectorAll(selector)) {
                let candidate = node;
                for (let depth = 0; candidate && depth < 6; depth += 1, candidate = candidate.parentElement) {
                  const rect = candidate.getBoundingClientRect();
                  if (rect.left <= 30 && rect.width >= 180 && rect.width <= 360 && rect.height >= window.innerHeight * 0.55) {
                    candidate.style.setProperty('display', 'none', 'important');
                    break;
                  }
                }
              }
            }
            for (const main of document.querySelectorAll('main')) {
              main.style.marginLeft = '0px';
            }
          };
          const observer = new MutationObserver(() => hideNativeSidebar());
          if (document.documentElement) observer.observe(document.documentElement, { childList: true, subtree: true });
          window.addEventListener('chatgpt-plus-route-ready', hideNativeSidebar);
          setInterval(hideNativeSidebar, 1000);
          hideNativeSidebar();

          if (location.hostname !== 'chatgpt.com') return;
          let authenticated = false;
          const checkAuthentication = async () => {
            if (authenticated) return;
            try {
              const response = await fetch('/api/auth/session', { credentials: 'include' });
              if (response.ok) {
                const session = await response.json();
                if (session && (session.user || session.accessToken)) {
                  authenticated = true;
                  window.webkit?.messageHandlers?.chatgptPlusRouteBridge?.postMessage({ event: 'authenticated' });
                  return;
                }
              }
            } catch (_) {}
            setTimeout(checkAuthentication, 1200);
          };
          setTimeout(checkAuthentication, 400);
        })();
        """
    }

    deinit {
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: Self.messageName)
    }
}
