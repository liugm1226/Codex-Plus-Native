import Foundation

struct InlineVisualizationDocument {
    let title: String
    let html: String
    let viewerPath: String
}

/// Materializes Codex inline visualization fragments with the same directory contract,
/// sandboxed iframe shell, CSP, and browser runtime used by the open-source Codex CLI.
final class InlineVisualizationStore: @unchecked Sendable {
    private let codexHome: URL
    private let bundle: Bundle
    private let lock = NSLock()
    private var renderedCache: [String: String] = [:]

    private let fragmentPlaceholder = "<!--__INLINE_VISUALIZATION_FRAGMENT__-->"
    private let maxFragmentBytes = 2 * 1024 * 1024
    private let shellStyle = ":root{color-scheme:light dark;background:light-dark(rgb(255 255 255), rgb(24 24 24))}html,body{margin:0}body{box-sizing:border-box;padding:1rem;background:inherit}iframe{display:block;width:100%;height:calc(100vh - 2rem);margin:0 auto;border:0}"
    private let frameCSP = "default-src 'none'; script-src 'unsafe-inline' 'unsafe-eval' 'wasm-unsafe-eval' blob: data: https://cdnjs.cloudflare.com https://cdn.jsdelivr.net https://esm.sh https://fonts.bunny.net https://fonts.googleapis.com https://fonts.gstatic.com https://unpkg.com https://persistent.oaistatic.com/plugins/visualize/; style-src 'unsafe-inline' blob: data: https://cdnjs.cloudflare.com https://cdn.jsdelivr.net https://esm.sh https://fonts.bunny.net https://fonts.googleapis.com https://fonts.gstatic.com https://unpkg.com https://persistent.oaistatic.com/plugins/visualize/charts/; img-src blob: data: https://cdnjs.cloudflare.com https://cdn.jsdelivr.net https://esm.sh https://fonts.bunny.net https://fonts.googleapis.com https://fonts.gstatic.com https://unpkg.com; font-src blob: data: https://cdnjs.cloudflare.com https://cdn.jsdelivr.net https://esm.sh https://fonts.bunny.net https://fonts.googleapis.com https://fonts.gstatic.com https://unpkg.com; media-src blob: data: https://cdnjs.cloudflare.com https://cdn.jsdelivr.net https://esm.sh https://fonts.bunny.net https://fonts.googleapis.com https://fonts.gstatic.com https://unpkg.com; worker-src blob:; connect-src blob: data:; frame-src 'none'; object-src 'none'; base-uri 'none'; form-action 'none'"

    init(codexHome: String, bundle: Bundle = .main) {
        self.codexHome = URL(fileURLWithPath: codexHome, isDirectory: true)
            .standardizedFileURL
            .resolvingSymlinksInPath()
        self.bundle = bundle
    }

    func resolve(threadID: String, file: String) throws -> InlineVisualizationDocument {
        let threadDir = try visualizationThreadDirectory(threadID: threadID)
        let fragmentURL = try resolveFragment(file: file, threadDir: threadDir)

        let values = try fragmentURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        guard values.isRegularFile == true else {
            throw SIWCError("可视化片段不是普通文件")
        }
        if let size = values.fileSize, size > maxFragmentBytes {
            throw SIWCError("可视化片段超过 2 MB 限制")
        }
        let fragment = try String(contentsOf: fragmentURL, encoding: .utf8)
        let title = fragmentURL.deletingPathExtension().lastPathComponent
            .replacingOccurrences(of: "-", with: " ")
        let document = try renderDocument(fragment: fragment, title: title)

        let viewerDir = try visualizationViewerDirectory(threadID: threadID)
        let dotViewers = viewerDir.appendingPathComponent(".codex-viewers", isDirectory: true)
        try FileManager.default.createDirectory(at: dotViewers, withIntermediateDirectories: true)
        let canonicalDotViewers = dotViewers.resolvingSymlinksInPath()
        guard canonicalDotViewers.path == dotViewers.standardizedFileURL.path else {
            throw SIWCError("可视化查看器缓存目录不能包含符号链接")
        }
        let viewerURL = dotViewers.appendingPathComponent(fragmentURL.lastPathComponent)

        lock.lock()
        let cached = renderedCache[viewerURL.path] == document
        if !cached { renderedCache[viewerURL.path] = document }
        lock.unlock()
        if !cached {
            try Data(document.utf8).write(to: viewerURL, options: .atomic)
        }

        return InlineVisualizationDocument(
            title: title.isEmpty ? "Visualization" : title,
            html: document,
            viewerPath: viewerURL.path
        )
    }

    private func resolveFragment(file: String, threadDir: URL) throws -> URL {
        let visualizationsDir = codexHome.appendingPathComponent("visualizations", isDirectory: true)
        let canonicalVisualizations = visualizationsDir.resolvingSymlinksInPath()
        let canonicalThreadDir = threadDir.resolvingSymlinksInPath()
        guard canonicalThreadDir.path == threadDir.standardizedFileURL.path,
              canonicalThreadDir.path.hasPrefix(canonicalVisualizations.path + "/") else {
            throw SIWCError("当前会话的可视化目录不可用")
        }

        let candidate: URL
        if file.hasPrefix("/") {
            let absolute = URL(fileURLWithPath: file).standardizedFileURL
            guard absolute.path.hasPrefix(canonicalThreadDir.path + "/") else {
                throw SIWCError("可视化文件必须位于当前会话目录中")
            }
            candidate = absolute
        } else {
            guard !file.isEmpty,
                  !file.contains("/"),
                  !file.contains("\\"),
                  file != ".",
                  file != ".." else {
                throw SIWCError("可视化文件名无效")
            }
            candidate = canonicalThreadDir.appendingPathComponent(file).standardizedFileURL
        }

        guard candidate.pathExtension.lowercased() == "html" else {
            throw SIWCError("仅支持 HTML 可视化片段")
        }
        let canonicalFragment = candidate.resolvingSymlinksInPath()
        guard canonicalFragment.path.hasPrefix(canonicalThreadDir.path + "/") else {
            throw SIWCError("可视化文件超出当前会话目录")
        }
        return canonicalFragment
    }

    private func visualizationThreadDirectory(threadID: String) throws -> URL {
        let hex = threadID.replacingOccurrences(of: "-", with: "")
        guard hex.count == 32,
              hex.allSatisfy({ $0.isHexDigit }),
              let milliseconds = UInt64(hex.prefix(12), radix: 16) else {
            throw SIWCError("当前会话 ID 无法解析可视化目录")
        }
        let date = Date(timeIntervalSince1970: Double(milliseconds) / 1000.0)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = parts.year, let month = parts.month, let day = parts.day else {
            throw SIWCError("无法生成可视化目录日期")
        }
        return codexHome
            .appendingPathComponent("visualizations", isDirectory: true)
            .appendingPathComponent(String(format: "%04d", year), isDirectory: true)
            .appendingPathComponent(String(format: "%02d", month), isDirectory: true)
            .appendingPathComponent(String(format: "%02d", day), isDirectory: true)
            .appendingPathComponent(threadID, isDirectory: true)
    }

    private func visualizationViewerDirectory(threadID: String) throws -> URL {
        let threadDir = try visualizationThreadDirectory(threadID: threadID)
        let relative = threadDir.path.replacingOccurrences(
            of: codexHome.appendingPathComponent("visualizations", isDirectory: true).path + "/",
            with: ""
        )
        return codexHome
            .appendingPathComponent("visualization-viewers", isDirectory: true)
            .appendingPathComponent(relative, isDirectory: true)
    }

    private func renderDocument(fragment: String, title: String) throws -> String {
        let webUI = bundle.resourceURL?.appendingPathComponent("WebUI", isDirectory: true)
        guard let webUI else {
            throw SIWCError("找不到 WebUI 资源目录")
        }
        let visualizeDir = webUI.appendingPathComponent("visualize", isDirectory: true)
        let kit = try String(
            contentsOf: visualizeDir.appendingPathComponent("visualize.html"),
            encoding: .utf8
        )
        let stylesheet = try String(
            contentsOf: visualizeDir.appendingPathComponent("visualize.css"),
            encoding: .utf8
        )
        let hostBridge = try String(
            contentsOf: visualizeDir.appendingPathComponent("standalone-host-bridge.js"),
            encoding: .utf8
        ).replacingOccurrences(of: "</script", with: "<\\/script")
        let shellScript = try String(
            contentsOf: visualizeDir.appendingPathComponent("standalone-shell.js"),
            encoding: .utf8
        ).replacingOccurrences(of: "</script", with: "<\\/script")

        var injections = ""
        if fragment.lowercased().contains("viz-calendar") {
            let calendarScript = try String(
                contentsOf: visualizeDir.appendingPathComponent("calendar.js"),
                encoding: .utf8
            ).replacingOccurrences(of: "</script", with: "<\\/script")
            injections += "<script>\(calendarScript)</script>"
        }
        if fragment.lowercased().contains("<dash-sources") {
            let sourcesScript = try String(
                contentsOf: visualizeDir.appendingPathComponent("dashboard-sources.js"),
                encoding: .utf8
            ).replacingOccurrences(of: "</script", with: "<\\/script")
            injections += "<script>\(sourcesScript)</script>"
        }

        guard let placeholderRange = kit.range(of: fragmentPlaceholder) else {
            throw SIWCError("可视化 Viewer 模板缺少片段占位符")
        }
        var innerKit = kit
        innerKit.replaceSubrange(placeholderRange, with: injections + fragment)
        let escapedTitle = escapeHTML(title)
        let frame = "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><meta name=\"referrer\" content=\"no-referrer\"><meta http-equiv=\"Content-Security-Policy\" content=\"\(frameCSP)\"><title>\(escapedTitle)</title><style>\(stylesheet)\nhtml>body{padding:0}</style></head><body><script type=\"application/json\" id=\"codex-visualization-widget-state\">__CODEX_VISUALIZATION_WIDGET_STATE__</script><script>\(hostBridge)</script>\(innerKit)</body></html>"

        let shellCSP = frameCSP.replacingOccurrences(of: "frame-src 'none'", with: "frame-src 'self'")
        return "<!doctype html><html lang=\"en\" data-visualize-standalone><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><meta name=\"referrer\" content=\"no-referrer\"><meta http-equiv=\"Content-Security-Policy\" content=\"\(shellCSP)\"><title>\(escapedTitle)</title><style>\(shellStyle)</style></head><body><iframe id=\"codex-visualization\" sandbox=\"allow-scripts\" referrerpolicy=\"no-referrer\" title=\"\(escapedTitle)\" data-srcdoc=\"\(escapeHTML(frame))\"></iframe><script>\(shellScript)</script></body></html>"
    }

    private func escapeHTML(_ input: String) -> String {
        input
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&#39;")
    }
}
