import Foundation
import UniformTypeIdentifiers
import WebKit

struct LocalPreviewPayload {
    let path: String
    let root: String
    let title: String
    let kind: String
    let content: String?
    let previewURL: String?
    let html: String?
    let fileExtension: String
    let mimeType: String?
    let fileSize: Int64
    let language: String?

    var dictionary: [String: Any] {
        [
            "path": path,
            "root": root,
            "title": title,
            "kind": kind,
            "content": content ?? NSNull(),
            "previewUrl": previewURL ?? NSNull(),
            "html": html ?? NSNull(),
            "extension": fileExtension,
            "mimeType": mimeType ?? NSNull(),
            "fileSize": fileSize,
            "language": language ?? NSNull(),
        ]
    }
}

final class LocalPreviewSchemeHandler: NSObject, WKURLSchemeHandler {
    static let scheme = "chatgptplus-file"

    private let lock = NSLock()
    private var allowedRoots: [String] = []

    func updateAllowedRoots(_ roots: [String]) {
        let canonical = Array(Set(roots.compactMap(Self.canonicalPath))).sorted()
        lock.lock()
        allowedRoots = canonical
        lock.unlock()
    }

    static func url(for path: String) -> URL? {
        var components = URLComponents()
        components.scheme = scheme
        components.host = "local"
        components.percentEncodedPath = encodedPath(path)
        return components.url
    }

    private static func encodedPath(_ path: String) -> String {
        let segments = path.split(separator: "/", omittingEmptySubsequences: true).map { segment -> String in
            let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-._~"))
            return String(segment).addingPercentEncoding(withAllowedCharacters: allowed) ?? String(segment)
        }
        return "/" + segments.joined(separator: "/")
    }

    private static func canonicalPath(_ path: String) -> String? {
        guard !path.isEmpty else { return nil }
        return URL(fileURLWithPath: path)
            .standardizedFileURL
            .resolvingSymlinksInPath()
            .path
    }

    private func isAllowed(_ canonicalPath: String) -> Bool {
        lock.lock()
        let roots = allowedRoots
        lock.unlock()
        return roots.contains { root in
            canonicalPath == root || canonicalPath.hasPrefix(root + "/")
        }
    }

    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url,
              url.scheme?.lowercased() == Self.scheme,
              url.host?.lowercased() == "local" else {
            fail(urlSchemeTask, status: 400, message: "Invalid local preview URL")
            return
        }

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let decodedPath = url.path
                let canonical = URL(fileURLWithPath: decodedPath)
                    .standardizedFileURL
                    .resolvingSymlinksInPath()
                    .path
                guard self.isAllowed(canonical) else {
                    self.fail(urlSchemeTask, status: 403, message: "Local preview path is outside the approved project roots")
                    return
                }

                let fileURL = URL(fileURLWithPath: canonical)
                let values = try fileURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
                guard values.isRegularFile == true else {
                    self.fail(urlSchemeTask, status: 404, message: "File not found")
                    return
                }

                let fileSize = Int64(values.fileSize ?? 0)
                let range = Self.parseRange(urlSchemeTask.request.value(forHTTPHeaderField: "Range"), fileSize: fileSize)
                let data: Data
                if let range {
                    data = try Self.readData(
                        fileURL: fileURL,
                        offset: range.lowerBound,
                        length: Int64(range.count)
                    )
                } else {
                    data = try Data(contentsOf: fileURL, options: .mappedIfSafe)
                }

                let mime = Self.mimeType(for: fileURL.pathExtension)
                var headers: [String: String] = [
                    "Content-Type": mime,
                    "Content-Length": String(data.count),
                    "Accept-Ranges": "bytes",
                    "Cache-Control": "no-store",
                    "X-Content-Type-Options": "nosniff",
                ]
                let status: Int
                if let range {
                    status = 206
                    headers["Content-Range"] = "bytes \(range.lowerBound)-\(range.upperBound)/\(fileSize)"
                } else {
                    status = 200
                }
                guard let response = HTTPURLResponse(
                    url: url,
                    statusCode: status,
                    httpVersion: "HTTP/1.1",
                    headerFields: headers
                ) else {
                    self.fail(urlSchemeTask, status: 500, message: "Could not create preview response")
                    return
                }
                urlSchemeTask.didReceive(response)
                urlSchemeTask.didReceive(data)
                urlSchemeTask.didFinish()
            } catch {
                self.fail(urlSchemeTask, status: 500, message: error.localizedDescription)
            }
        }
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}

    private func fail(_ task: WKURLSchemeTask, status: Int, message: String) {
        guard let url = task.request.url,
              let response = HTTPURLResponse(
                url: url,
                statusCode: status,
                httpVersion: "HTTP/1.1",
                headerFields: ["Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store"]
              ) else {
            return
        }
        task.didReceive(response)
        task.didReceive(Data(message.utf8))
        task.didFinish()
    }

    private static func parseRange(_ header: String?, fileSize: Int64) -> Range<Int64>? {
        guard let header, header.lowercased().hasPrefix("bytes="), fileSize > 0 else { return nil }
        let value = String(header.dropFirst("bytes=".count)).split(separator: ",", maxSplits: 1).first ?? ""
        let parts = value.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)
        guard parts.count == 2 else { return nil }
        if parts[0].isEmpty {
            guard let suffix = Int64(parts[1]), suffix > 0 else { return nil }
            let length = min(suffix, fileSize)
            return (fileSize - length)..<fileSize
        }
        guard let start = Int64(parts[0]), start >= 0, start < fileSize else { return nil }
        let requestedEnd = parts[1].isEmpty ? fileSize - 1 : (Int64(parts[1]) ?? fileSize - 1)
        let end = min(max(start, requestedEnd), fileSize - 1)
        return start..<(end + 1)
    }

    private static func readData(fileURL: URL, offset: Int64, length: Int64) throws -> Data {
        let handle = try FileHandle(forReadingFrom: fileURL)
        defer { try? handle.close() }
        try handle.seek(toOffset: UInt64(offset))
        return try handle.read(upToCount: Int(max(0, length))) ?? Data()
    }

    private static func mimeType(for fileExtension: String) -> String {
        guard !fileExtension.isEmpty,
              let type = UTType(filenameExtension: fileExtension),
              let mime = type.preferredMIMEType else {
            return "application/octet-stream"
        }
        return mime
    }
}

final class LocalPreviewStore {
    private static let maxTextBytes = 5 * 1024 * 1024
    private static let maxSpreadsheetRows = 500
    private static let maxSpreadsheetColumns = 80
    private static let markdownExtensions: Set<String> = ["md", "markdown", "mdx"]
    private static let codeExtensions: Set<String> = [
        "swift", "java", "kt", "kts", "scala", "groovy", "js", "mjs", "cjs", "jsx", "ts", "tsx",
        "py", "rb", "go", "rs", "c", "cc", "cpp", "h", "hpp", "cs", "php", "sh", "bash", "zsh",
        "fish", "sql", "graphql", "gql", "css", "scss", "sass", "less", "xml", "json", "jsonl",
        "yaml", "yml", "toml", "ini", "conf", "properties", "gradle", "dockerfile", "makefile",
    ]
    private static let plainTextExtensions: Set<String> = ["txt", "log", "env", "gitignore", "editorconfig"]
    private static let imageExtensions: Set<String> = [
        "png", "jpg", "jpeg", "gif", "webp", "bmp", "tif", "tiff", "svg", "heic", "avif",
    ]
    private static let videoExtensions: Set<String> = ["mp4", "mov", "m4v", "webm", "avi", "mkv"]
    private static let audioExtensions: Set<String> = ["mp3", "wav", "m4a", "aac", "flac", "ogg", "opus"]
    private static let webExtensions: Set<String> = ["html", "htm", "xhtml"]
    private static let documentExtensions: Set<String> = ["doc", "docx", "rtf", "rtfd", "odt"]
    private static let quickLookExtensions: Set<String> = ["xls", "numbers", "ppt", "pptx", "key", "pages"]

    static func resolveAuthorized(
        path: String,
        root: String?,
        allowedRoots: [String]
    ) throws -> (fileURL: URL, rootPath: String) {
        let trimmedPath = path.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPath.isEmpty else {
            throw SIWCError("缺少预览文件路径", code: "preview_path_missing")
        }
        let trimmedRoot = root?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let candidateURL: URL
        if trimmedPath.hasPrefix("/") {
            candidateURL = URL(fileURLWithPath: trimmedPath)
        } else {
            guard !trimmedRoot.isEmpty else {
                throw SIWCError("相对路径缺少项目根目录", code: "preview_root_missing")
            }
            candidateURL = URL(fileURLWithPath: trimmedRoot, isDirectory: true)
                .appendingPathComponent(trimmedPath)
        }

        let standardized = candidateURL.standardizedFileURL
        var fileURL = standardized.resolvingSymlinksInPath()
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            throw SIWCError("文件不存在：\(trimmedPath)", code: "preview_file_missing")
        }

        let canonicalAllowedRoots = Array(Set(allowedRoots.compactMap(canonicalPath))).sorted()
        var resolvedRoot: String
        var isDirectory: ObjCBool = false
        FileManager.default.fileExists(atPath: fileURL.path, isDirectory: &isDirectory)
        if isDirectory.boolValue {
            resolvedRoot = fileURL.path
            let indexCandidates = ["index.html", "index.htm", "index.xhtml"]
            guard let indexName = indexCandidates.first(where: {
                FileManager.default.fileExists(atPath: fileURL.appendingPathComponent($0).path)
            }) else {
                throw SIWCError("目录预览需要在根目录提供 index.html", code: "preview_index_missing")
            }
            fileURL = fileURL.appendingPathComponent(indexName).resolvingSymlinksInPath()
        } else {
            resolvedRoot = trimmedRoot.isEmpty ? fileURL.deletingLastPathComponent().path : trimmedRoot
            if let canonicalRoot = canonicalPath(resolvedRoot) {
                resolvedRoot = canonicalRoot
            }
        }

        let canonicalFile = fileURL.path
        guard canonicalAllowedRoots.contains(where: { rootPath in
            canonicalFile == rootPath || canonicalFile.hasPrefix(rootPath + "/")
        }) else {
            throw SIWCError("只能预览当前项目或工作区内的文件", code: "preview_outside_workspace")
        }

        return (fileURL, resolvedRoot)
    }

    static func shouldReadWithAppServer(path: String) -> Bool {
        let fileURL = URL(fileURLWithPath: path)
        let ext = fileURL.pathExtension.lowercased()
        let isText = markdownExtensions.contains(ext)
            || codeExtensions.contains(ext)
            || plainTextExtensions.contains(ext)
            || ext == "csv"
            || ext == "tsv"
        guard isText else { return false }
        let size = (try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        return size <= maxTextBytes
    }

    static func prepare(
        fileURL: URL,
        rootPath: String,
        preloadedTextData: Data? = nil
    ) throws -> LocalPreviewPayload {
        let values = try fileURL.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey])
        guard values.isRegularFile == true else {
            throw SIWCError("所选路径不是普通文件", code: "preview_not_file")
        }
        let fileSize = Int64(values.fileSize ?? 0)
        let fileExtension = fileURL.pathExtension.lowercased()
        let title = fileURL.lastPathComponent
        let mime = UTType(filenameExtension: fileExtension)?.preferredMIMEType
        let baseURL = LocalPreviewSchemeHandler.url(for: fileURL.path)?.absoluteString
        let language = languageName(for: fileExtension, fileName: fileURL.lastPathComponent)

        func payload(
            kind: String,
            content: String? = nil,
            previewURL: String? = nil,
            html: String? = nil
        ) -> LocalPreviewPayload {
            LocalPreviewPayload(
                path: fileURL.path,
                root: rootPath,
                title: title,
                kind: kind,
                content: content,
                previewURL: previewURL,
                html: html,
                fileExtension: fileExtension,
                mimeType: mime,
                fileSize: fileSize,
                language: language
            )
        }

        if markdownExtensions.contains(fileExtension) {
            return payload(kind: "markdown", content: try readText(fileURL, preloaded: preloadedTextData))
        }
        if webExtensions.contains(fileExtension) {
            guard let baseURL else {
                throw SIWCError("无法生成本地网站预览地址", code: "preview_url_invalid")
            }
            return payload(kind: "site", previewURL: baseURL)
        }
        if imageExtensions.contains(fileExtension) {
            guard let baseURL else { throw SIWCError("无法生成图片预览地址", code: "preview_url_invalid") }
            return payload(kind: "image", previewURL: baseURL)
        }
        if videoExtensions.contains(fileExtension) {
            guard let baseURL else { throw SIWCError("无法生成视频预览地址", code: "preview_url_invalid") }
            return payload(kind: "video", previewURL: baseURL)
        }
        if audioExtensions.contains(fileExtension) {
            guard let baseURL else { throw SIWCError("无法生成音频预览地址", code: "preview_url_invalid") }
            return payload(kind: "audio", previewURL: baseURL)
        }
        if fileExtension == "pdf" {
            guard let baseURL else { throw SIWCError("无法生成 PDF 预览地址", code: "preview_url_invalid") }
            return payload(kind: "pdf", previewURL: baseURL)
        }
        if fileExtension == "csv" || fileExtension == "tsv" {
            let text = try readText(fileURL, preloaded: preloadedTextData)
            let delimiter: Character = fileExtension == "tsv" ? "\t" : ","
            return payload(kind: "spreadsheet", html: htmlDocument(title: title, body: delimitedTableHTML(text, delimiter: delimiter)))
        }
        if fileExtension == "xlsx" {
            return payload(kind: "spreadsheet", html: htmlDocument(title: title, body: try xlsxTableHTML(fileURL: fileURL)))
        }
        if documentExtensions.contains(fileExtension) {
            do {
                let converted = try convertWithTextutil(fileURL)
                return payload(kind: "document", html: converted)
            } catch {
                let png = try quickLookPNG(fileURL)
                return payload(kind: "image", previewURL: "data:image/png;base64,\(png.base64EncodedString())")
            }
        }
        if quickLookExtensions.contains(fileExtension) {
            let png = try quickLookPNG(fileURL)
            return payload(kind: "image", previewURL: "data:image/png;base64,\(png.base64EncodedString())")
        }
        if codeExtensions.contains(fileExtension) || plainTextExtensions.contains(fileExtension) || language != nil {
            return payload(kind: "code", content: try readText(fileURL, preloaded: preloadedTextData))
        }
        return payload(kind: "unsupported")
    }

    private static func canonicalPath(_ path: String) -> String? {
        guard !path.isEmpty else { return nil }
        return URL(fileURLWithPath: path)
            .standardizedFileURL
            .resolvingSymlinksInPath()
            .path
    }

    private static func readText(_ url: URL, preloaded: Data? = nil) throws -> String {
        let data: Data
        if let preloaded {
            data = preloaded
        } else {
            let values = try url.resourceValues(forKeys: [.fileSizeKey])
            guard (values.fileSize ?? 0) <= maxTextBytes else {
                throw SIWCError("文本文件超过 5 MB，无法在预览区直接显示", code: "preview_text_too_large")
            }
            data = try Data(contentsOf: url)
        }
        guard data.count <= maxTextBytes else {
            throw SIWCError("文本文件超过 5 MB，无法在预览区直接显示", code: "preview_text_too_large")
        }
        guard !data.contains(0) else {
            throw SIWCError("文件不是 UTF-8 文本", code: "preview_not_text")
        }
        var text = String(data: data, encoding: .utf8)
            ?? String(data: data, encoding: .utf16)
        if text == nil {
            text = String(decoding: data, as: UTF8.self)
        }
        guard var text else {
            throw SIWCError("无法解码文本文件", code: "preview_text_decode_failed")
        }
        if text.first == "\u{FEFF}" { text.removeFirst() }
        return text
    }

    private static func languageName(for extensionName: String, fileName: String) -> String? {
        switch extensionName {
        case "swift": return "Swift"
        case "java": return "Java"
        case "kt", "kts": return "Kotlin"
        case "js", "mjs", "cjs": return "JavaScript"
        case "jsx": return "JSX"
        case "ts": return "TypeScript"
        case "tsx": return "TSX"
        case "py": return "Python"
        case "go": return "Go"
        case "rs": return "Rust"
        case "rb": return "Ruby"
        case "sh", "bash", "zsh": return "Shell"
        case "json", "jsonl": return "JSON"
        case "yaml", "yml": return "YAML"
        case "toml": return "TOML"
        case "xml": return "XML"
        case "html", "htm", "xhtml": return "HTML"
        case "css", "scss", "sass", "less": return "CSS"
        case "sql": return "SQL"
        case "c", "h": return "C"
        case "cc", "cpp", "hpp": return "C++"
        case "cs": return "C#"
        case "csv": return "CSV"
        case "tsv": return "TSV"
        case "": return fileName == "Dockerfile" || fileName == "Makefile" ? fileName : nil
        default: return nil
        }
    }

    private static func htmlDocument(title: String, body: String) -> String {
        """
        <!doctype html>
        <html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
        <style>
        :root{color-scheme:dark;--bg:#0d0d0d;--panel:#1b1b1b;--line:#303030;--text:#ededed;--muted:#9b9b9b;--accent:#7aa7ff}
        *{box-sizing:border-box}body{margin:0;padding:22px 24px 36px;background:var(--bg);color:var(--text);font:14px/1.65 -apple-system,BlinkMacSystemFont,"PingFang SC","Helvetica Neue",sans-serif}
        h1,h2,h3{font-weight:600;line-height:1.3}h1{font-size:24px;margin:24px 0 12px}h2{font-size:19px;margin:26px 0 10px;color:#f4f4f4}h3{font-size:16px;margin:18px 0 8px}
        p{margin:0 0 11px}table{border-collapse:collapse;width:max-content;min-width:100%;background:var(--panel)}th,td{border:1px solid var(--line);padding:7px 10px;vertical-align:top;white-space:pre-wrap;min-width:84px;max-width:420px}th{background:#252525;color:#fff;font-weight:600;text-align:left}tr:nth-child(even) td{background:#171717}img{max-width:100%;height:auto;border-radius:8px}.sheet-section{margin:0 0 28px}.sheet-grid{overflow:auto;border:1px solid var(--line);border-radius:10px}.muted{color:var(--muted)}a{color:var(--accent)}
        </style></head><body><article>\(body)</article></body></html>
        """
    }

    private static func escapeHTML(_ value: String) -> String {
        value
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&#39;")
    }

    private static func delimitedTableHTML(_ text: String, delimiter: Character) -> String {
        let rows = parseDelimited(text, delimiter: delimiter)
        guard !rows.isEmpty else { return "<p class=\"muted\">空表格</p>" }
        let columnCount = min(rows.map(\.count).max() ?? 0, maxSpreadsheetColumns)
        let limitedRows = rows.prefix(maxSpreadsheetRows)
        return "<div class=\"sheet-grid\"><table><tbody>" + limitedRows.map { row in
            "<tr>" + (0..<columnCount).map { index in
                let cell = index < row.count ? row[index] : ""
                return "<td>\(escapeHTML(cell))</td>"
            }.joined() + "</tr>"
        }.joined() + "</tbody></table></div>"
    }

    private static func parseDelimited(_ text: String, delimiter: Character) -> [[String]] {
        var rows: [[String]] = []
        var row: [String] = []
        var field = ""
        var inQuotes = false
        var index = text.startIndex
        while index < text.endIndex {
            let char = text[index]
            if char == "\"" {
                let next = text.index(after: index)
                if inQuotes, next < text.endIndex, text[next] == "\"" {
                    field.append("\"")
                    index = text.index(after: next)
                    continue
                }
                inQuotes.toggle()
            } else if char == delimiter && !inQuotes {
                row.append(field)
                field = ""
            } else if (char == "\n" || char == "\r") && !inQuotes {
                if char == "\r" {
                    let next = text.index(after: index)
                    if next < text.endIndex, text[next] == "\n" {
                        index = next
                    }
                }
                row.append(field)
                rows.append(row)
                row = []
                field = ""
            } else {
                field.append(char)
            }
            index = text.index(after: index)
            if rows.count >= maxSpreadsheetRows { break }
        }
        if !field.isEmpty || !row.isEmpty {
            row.append(field)
            rows.append(row)
        }
        return rows
    }

    private static func convertWithTextutil(_ fileURL: URL) throws -> String {
        let result = try runProcess("/usr/bin/textutil", ["-convert", "html", "-stdout", fileURL.path])
        guard result.status == 0,
              let html = String(data: result.stdout, encoding: .utf8),
              !html.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw SIWCError("Word/RTF 文档转换失败", code: "preview_document_failed")
        }
        var sanitized = html
            .replacingOccurrences(of: "(?is)<script\\b[^>]*>.*?</script>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "(?is)<iframe\\b[^>]*>.*?</iframe>", with: "", options: .regularExpression)
        let previewStyle = """
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <style>html,body{background:#fff;color:#111}body{max-width:920px;margin:0 auto;padding:28px 32px 48px;font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Helvetica Neue",sans-serif}img{max-width:100%;height:auto}a{color:#1668dc}</style>
        """
        if let headRange = sanitized.range(of: "<head[^>]*>", options: [.regularExpression, .caseInsensitive]) {
            sanitized.insert(contentsOf: previewStyle, at: headRange.upperBound)
        } else {
            sanitized = previewStyle + sanitized
        }
        return sanitized
    }

    private static func quickLookPNG(_ fileURL: URL) throws -> Data {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("chatgpt-plus-quicklook-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        _ = try runProcess("/usr/bin/qlmanage", ["-t", "-s", "1800", "-o", directory.path, fileURL.path])
        let children = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        guard let imageURL = children.first(where: { $0.pathExtension.lowercased() == "png" }),
              let data = try? Data(contentsOf: imageURL), !data.isEmpty else {
            throw SIWCError("该文档暂时无法生成预览", code: "preview_quicklook_failed")
        }
        return data
    }

    private static func runProcess(
        _ executable: String,
        _ arguments: [String]
    ) throws -> (status: Int32, stdout: Data, stderr: Data) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        let stdout = Pipe()
        let stderr = Pipe()
        process.standardOutput = stdout
        process.standardError = stderr
        process.standardInput = FileHandle.nullDevice
        try process.run()
        let output = stdout.fileHandleForReading.readDataToEndOfFile()
        let error = stderr.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, output, error)
    }

    private static func readZipEntry(_ archiveURL: URL, entry: String) -> Data? {
        guard let result = try? runProcess("/usr/bin/unzip", ["-p", archiveURL.path, entry]),
              result.status == 0,
              !result.stdout.isEmpty else {
            return nil
        }
        return result.stdout
    }

    private static func xlsxTableHTML(fileURL: URL) throws -> String {
        guard let workbookData = readZipEntry(fileURL, entry: "xl/workbook.xml"),
              let relationshipsData = readZipEntry(fileURL, entry: "xl/_rels/workbook.xml.rels") else {
            throw SIWCError("无法读取 Excel 工作簿结构", code: "preview_xlsx_failed")
        }
        let workbookParser = XLSXWorkbookParser()
        let workbookXML = XMLParser(data: workbookData)
        workbookXML.shouldProcessNamespaces = true
        workbookXML.delegate = workbookParser
        guard workbookXML.parse(), !workbookParser.sheets.isEmpty else {
            throw SIWCError("Excel 工作表信息无效", code: "preview_xlsx_failed")
        }
        let relationshipsParser = XLSXRelationshipsParser()
        let relationshipsXML = XMLParser(data: relationshipsData)
        relationshipsXML.shouldProcessNamespaces = true
        relationshipsXML.delegate = relationshipsParser
        _ = relationshipsXML.parse()

        var sharedStrings: [String] = []
        if let sharedData = readZipEntry(fileURL, entry: "xl/sharedStrings.xml") {
            let parser = XLSXSharedStringsParser()
            let xml = XMLParser(data: sharedData)
            xml.shouldProcessNamespaces = true
            xml.delegate = parser
            _ = xml.parse()
            sharedStrings = parser.strings
        }

        var sections: [String] = []
        for sheet in workbookParser.sheets.prefix(20) {
            guard let target = relationshipsParser.targets[sheet.relationshipID] else { continue }
            let normalizedTarget: String
            if target.hasPrefix("/") {
                normalizedTarget = String(target.dropFirst())
            } else if target.hasPrefix("xl/") {
                normalizedTarget = target
            } else {
                normalizedTarget = "xl/" + target
            }
            guard let sheetData = readZipEntry(fileURL, entry: normalizedTarget) else { continue }
            let parser = XLSXWorksheetParser(sharedStrings: sharedStrings)
            let xml = XMLParser(data: sheetData)
            xml.shouldProcessNamespaces = true
            xml.delegate = parser
            _ = xml.parse()
            sections.append("<section class=\"sheet-section\"><h2>\(escapeHTML(sheet.name))</h2>\(parser.tableHTML())</section>")
        }
        guard !sections.isEmpty else {
            throw SIWCError("未找到可预览的 Excel 工作表", code: "preview_xlsx_failed")
        }
        return sections.joined(separator: "\n")
    }
}

private final class XLSXWorkbookParser: NSObject, XMLParserDelegate {
    struct Sheet {
        let name: String
        let relationshipID: String
    }

    var sheets: [Sheet] = []

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        guard elementName == "sheet" else { return }
        let name = attributeDict["name"] ?? "Sheet \(sheets.count + 1)"
        let relationshipID = attributeDict["r:id"]
            ?? attributeDict["id"]
            ?? attributeDict.first(where: { $0.key.lowercased().hasSuffix(":id") })?.value
            ?? ""
        guard !relationshipID.isEmpty else { return }
        sheets.append(Sheet(name: name, relationshipID: relationshipID))
    }
}

private final class XLSXRelationshipsParser: NSObject, XMLParserDelegate {
    var targets: [String: String] = [:]

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        guard elementName == "Relationship",
              let id = attributeDict["Id"],
              let target = attributeDict["Target"] else { return }
        targets[id] = target
    }
}

private final class XLSXSharedStringsParser: NSObject, XMLParserDelegate {
    var strings: [String] = []
    private var current = ""
    private var inSharedString = false
    private var inText = false

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        if elementName == "si" {
            current = ""
            inSharedString = true
        } else if inSharedString && elementName == "t" {
            inText = true
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        if inText { current += string }
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        if elementName == "t" {
            inText = false
        } else if elementName == "si" {
            strings.append(current)
            inSharedString = false
            current = ""
        }
    }
}

private final class XLSXWorksheetParser: NSObject, XMLParserDelegate {
    private let sharedStrings: [String]
    private var rows: [Int: [Int: String]] = [:]
    private var currentRow = 0
    private var currentColumn = 0
    private var cellType = ""
    private var cellValue = ""
    private var inlineValue = ""
    private var inValue = false
    private var inInlineText = false
    private var lastRow = 0
    private var maxColumn = 0

    init(sharedStrings: [String]) {
        self.sharedStrings = sharedStrings
    }

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        switch elementName {
        case "row":
            currentRow = Int(attributeDict["r"] ?? "") ?? (lastRow + 1)
            lastRow = currentRow
        case "c":
            let reference = attributeDict["r"] ?? ""
            currentColumn = Self.columnIndex(reference)
            maxColumn = max(maxColumn, currentColumn)
            cellType = attributeDict["t"] ?? ""
            cellValue = ""
            inlineValue = ""
        case "v":
            inValue = true
        case "t":
            if cellType == "inlineStr" { inInlineText = true }
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        if inValue { cellValue += string }
        else if inInlineText { inlineValue += string }
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        switch elementName {
        case "v":
            inValue = false
        case "t":
            inInlineText = false
        case "c":
            let decoded: String
            switch cellType {
            case "s":
                let index = Int(cellValue) ?? -1
                decoded = index >= 0 && index < sharedStrings.count ? sharedStrings[index] : ""
            case "inlineStr":
                decoded = inlineValue
            case "b":
                decoded = cellValue == "1" ? "TRUE" : "FALSE"
            default:
                decoded = cellValue
            }
            if currentRow > 0, currentColumn > 0, !decoded.isEmpty {
                var row = rows[currentRow] ?? [:]
                row[currentColumn] = decoded
                rows[currentRow] = row
            }
        default:
            break
        }
    }

    func tableHTML() -> String {
        let rowLimit = min(max(lastRow, 1), 500)
        let columnLimit = min(max(maxColumn, 1), 80)
        var html = "<div class=\"sheet-grid\"><table><tbody>"
        for rowIndex in 1...rowLimit {
            let row = rows[rowIndex] ?? [:]
            html += "<tr>"
            for columnIndex in 1...columnLimit {
                let value = row[columnIndex] ?? ""
                html += "<td>\(Self.escapeHTML(value))</td>"
            }
            html += "</tr>"
        }
        html += "</tbody></table></div>"
        return html
    }

    private static func columnIndex(_ reference: String) -> Int {
        var value = 0
        for character in reference.uppercased() {
            guard character >= "A", character <= "Z",
                  let ascii = character.asciiValue else { break }
            value = value * 26 + Int(ascii - 64)
        }
        return value
    }

    private static func escapeHTML(_ value: String) -> String {
        value
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&#39;")
    }
}
