import Foundation
import WebKit

@main
struct LocalPreviewSelfTest {
    static func main() {
        var report: [String: Any] = ["passed": false]
        do {
            let configuration = WKWebViewConfiguration()
            configuration.setURLSchemeHandler(
                LocalPreviewSchemeHandler(),
                forURLScheme: LocalPreviewSchemeHandler.scheme
            )
            let root = FileManager.default.temporaryDirectory
                .appendingPathComponent("chatgpt-plus-preview-self-test-\(UUID().uuidString)", isDirectory: true)
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: root) }

            let markdownURL = root.appendingPathComponent("readme.md")
            try Data("# 标题\n\n正文".utf8).write(to: markdownURL)
            let htmlURL = root.appendingPathComponent("index.html")
            try Data("<!doctype html><html><body>preview</body></html>".utf8).write(to: htmlURL)
            let csvURL = root.appendingPathComponent("table.csv")
            try Data("name,value\nalpha,1\nbeta,2\n".utf8).write(to: csvURL)

            let resolvedMarkdown = try LocalPreviewStore.resolveAuthorized(
                path: "readme.md",
                root: root.path,
                allowedRoots: [root.path]
            )
            guard let schemeURL = LocalPreviewSchemeHandler.url(for: resolvedMarkdown.fileURL.path),
                  schemeURL.scheme == LocalPreviewSchemeHandler.scheme,
                  schemeURL.path == resolvedMarkdown.fileURL.path else {
                throw SIWCError("本地预览协议 URL 生成验证失败", code: "preview_scheme_url_failed")
            }
            let markdown = try LocalPreviewStore.prepare(
                fileURL: resolvedMarkdown.fileURL,
                rootPath: resolvedMarkdown.rootPath
            )
            guard markdown.kind == "markdown", markdown.content?.contains("标题") == true else {
                throw SIWCError("Markdown 预览验证失败", code: "preview_markdown_failed")
            }

            let resolvedSite = try LocalPreviewStore.resolveAuthorized(
                path: root.path,
                root: root.path,
                allowedRoots: [root.path]
            )
            let site = try LocalPreviewStore.prepare(
                fileURL: resolvedSite.fileURL,
                rootPath: resolvedSite.rootPath
            )
            guard site.kind == "site", site.previewURL?.hasPrefix("chatgptplus-file://local/") == true else {
                throw SIWCError(
                    "本地站点预览验证失败 kind=\(site.kind) url=\(site.previewURL ?? "nil") file=\(resolvedSite.fileURL.path)",
                    code: "preview_site_failed"
                )
            }

            let resolvedCSV = try LocalPreviewStore.resolveAuthorized(
                path: csvURL.path,
                root: root.path,
                allowedRoots: [root.path]
            )
            let csv = try LocalPreviewStore.prepare(
                fileURL: resolvedCSV.fileURL,
                rootPath: resolvedCSV.rootPath
            )
            guard csv.kind == "spreadsheet", csv.html?.contains("<table>") == true else {
                throw SIWCError("CSV 预览验证失败", code: "preview_csv_failed")
            }

            let outsideURL = FileManager.default.temporaryDirectory
                .appendingPathComponent("chatgpt-plus-outside-\(UUID().uuidString).txt")
            try Data("outside".utf8).write(to: outsideURL)
            defer { try? FileManager.default.removeItem(at: outsideURL) }
            do {
                _ = try LocalPreviewStore.resolveAuthorized(
                    path: outsideURL.path,
                    root: root.path,
                    allowedRoots: [root.path]
                )
                throw SIWCError("目录白名单未拦截外部文件", code: "preview_scope_failed")
            } catch let error as SIWCError where error.code == "preview_outside_workspace" {
                // Expected.
            }

            var extraResults: [[String: Any]] = []
            for path in CommandLine.arguments.dropFirst() where !path.isEmpty {
                let resolved = try LocalPreviewStore.resolveAuthorized(
                    path: path,
                    root: URL(fileURLWithPath: path).deletingLastPathComponent().path,
                    allowedRoots: [URL(fileURLWithPath: path).deletingLastPathComponent().path]
                )
                let payload = try LocalPreviewStore.prepare(
                    fileURL: resolved.fileURL,
                    rootPath: resolved.rootPath
                )
                extraResults.append([
                    "file": URL(fileURLWithPath: path).lastPathComponent,
                    "kind": payload.kind,
                    "contentLength": (payload.content ?? payload.html ?? payload.previewURL ?? "").count,
                    "hasTable": payload.html?.contains("<table>") ?? false,
                ])
            }

            report = [
                "passed": true,
                "markdown": markdown.kind,
                "site": site.kind,
                "csv": csv.kind,
                "outsideBlocked": true,
                "extra": extraResults,
            ]
        } catch {
            report = ["passed": false, "error": error.localizedDescription]
        }

        if let data = try? JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys]),
           let text = String(data: data, encoding: .utf8) {
            print(text)
        }
        exit((report["passed"] as? Bool) == true ? 0 : 1)
    }
}
