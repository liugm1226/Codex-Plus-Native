import Foundation

enum SessionArchiveSupport {
    static let indexFileName = "README_归档索引.md"
    static let recordDirectoryName = "01_会话记录"
    static let recordFileName = "会话记录.md"

    private static let maximumTitleLength = 24
    private static let maximumRecordedPromptLength = 20_000

    static func sessionName(
        existingTitle: String?,
        prompt: String?,
        fallback: String,
        createdAt: Int?
    ) -> String {
        let existing = existingTitle?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let source: String
        if !existing.isEmpty, existing != "未命名会话" {
            source = existing
        } else if let prompt, !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            source = prompt
        } else {
            source = fallback
        }
        return normalizedSessionName(source, createdAt: createdAt)
    }

    static func normalizedSessionName(_ raw: String, createdAt: Int?) -> String {
        let cleaned = sanitizedTitle(raw)
        if let range = cleaned.range(of: #"^\d{8}-"#, options: .regularExpression) {
            let prefix = String(cleaned[..<range.upperBound])
            let remainder = String(cleaned[range.upperBound...]).trimmingCharacters(in: CharacterSet(charactersIn: "- ._"))
            return "\(prefix)\(remainder.isEmpty ? "未命名会话" : remainder)"
        }
        return "\(sessionDateKey(createdAt: createdAt))-\(cleaned)"
    }

    static func availableSessionName(baseName: String, cwd: String?, threadID: String) -> String {
        guard let cwd, !cwd.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return baseName
        }
        let root = URL(fileURLWithPath: cwd, isDirectory: true)
        for suffix in 1...999 {
            let candidate = suffix == 1 ? baseName : "\(baseName)-\(suffix)"
            let directory = root.appendingPathComponent(candidate, isDirectory: true)
            if !FileManager.default.fileExists(atPath: directory.path) ||
                archiveBelongsTo(directory, threadID: threadID) {
                return candidate
            }
        }
        return "\(baseName)-\(String(threadID.prefix(6)))"
    }

    @discardableResult
    static func prepareArchive(
        cwd: String?,
        sessionName: String,
        threadID: String,
        createdAt: Int?,
        prompt: String? = nil,
        now: Date = Date()
    ) throws -> URL? {
        guard let cwd, !cwd.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        let fileManager = FileManager.default
        let root = URL(fileURLWithPath: cwd, isDirectory: true)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)

        let sessionDirectory = root.appendingPathComponent(sessionName, isDirectory: true)
        let recordDirectory = sessionDirectory.appendingPathComponent(recordDirectoryName, isDirectory: true)
        try fileManager.createDirectory(at: recordDirectory, withIntermediateDirectories: true)

        let indexURL = sessionDirectory.appendingPathComponent(indexFileName)
        let dateKey = sessionDateKey(createdAt: createdAt)
        let updatedText = formattedDateTime(now)
        if fileManager.fileExists(atPath: indexURL.path) {
            var existing = try String(contentsOf: indexURL, encoding: .utf8)
            existing = existing.replacingOccurrences(
                of: #"(?m)^- 更新时间：.*$"#,
                with: "- 更新时间：\(updatedText)",
                options: .regularExpression
            )
            try existing.write(to: indexURL, atomically: true, encoding: .utf8)
        } else {
            let index = """
            # \(sessionName) 归档索引

            - 会话名称：`\(sessionName)`
            - 会话 ID：`\(threadID)`
            - 归档日期：\(formattedDateKey(dateKey))
            - 工作区：`\(cwd)`
            - 更新时间：\(updatedText)

            | 路径 | 用途 | 状态 | 更新时间 |
            | --- | --- | --- | --- |
            | `\(recordDirectoryName)/\(recordFileName)` | 会话目标与用户请求记录 | 记录中 | \(updatedText) |

            """
            try index.write(to: indexURL, atomically: true, encoding: .utf8)
        }

        let recordURL = recordDirectory.appendingPathComponent(recordFileName)
        if !fileManager.fileExists(atPath: recordURL.path) {
            let header = """
            # \(sessionName) 会话记录

            - 会话名称：`\(sessionName)`
            - 会话 ID：`\(threadID)`
            - 创建日期：\(formattedDateKey(dateKey))
            - 工作区：`\(cwd)`

            """
            try header.write(to: recordURL, atomically: true, encoding: .utf8)
        }

        if let prompt, !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let trimmed = truncated(prompt, limit: maximumRecordedPromptLength)
            let section = """

            ## \(updatedText)

            ### 用户请求

            \(fencedBlock(trimmed))
            """
            let handle = try FileHandle(forWritingTo: recordURL)
            defer { try? handle.close() }
            try handle.seekToEnd()
            if let data = section.data(using: .utf8) {
                try handle.write(contentsOf: data)
            }
        }
        return sessionDirectory
    }

    static func moveOwnedArchive(
        cwd: String?,
        from oldName: String?,
        to newName: String,
        threadID: String
    ) {
        guard let cwd, !cwd.isEmpty,
              let oldName, !oldName.isEmpty, oldName != newName else {
            return
        }
        let root = URL(fileURLWithPath: cwd, isDirectory: true)
        let namedOldURL = root.appendingPathComponent(oldName, isDirectory: true)
        let oldURL: URL
        if FileManager.default.fileExists(atPath: namedOldURL.path),
           archiveBelongsTo(namedOldURL, threadID: threadID) {
            oldURL = namedOldURL
        } else if let ownedURL = ownedArchive(in: root, threadID: threadID) {
            oldURL = ownedURL
        } else {
            return
        }
        let newURL = root.appendingPathComponent(newName, isDirectory: true)
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: oldURL.path),
              !fileManager.fileExists(atPath: newURL.path) else {
            return
        }
        try? fileManager.moveItem(at: oldURL, to: newURL)
    }

    private static func ownedArchive(in root: URL, threadID: String) -> URL? {
        guard let children = try? FileManager.default.contentsOfDirectory(
            at: root,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else {
            return nil
        }
        return children
            .filter { child in
                (try? child.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true &&
                    child.lastPathComponent.range(of: #"^\d{8}-"#, options: .regularExpression) != nil &&
                    archiveBelongsTo(child, threadID: threadID)
            }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .first
    }

    private static func archiveBelongsTo(_ directory: URL, threadID: String) -> Bool {
        let indexURL = directory.appendingPathComponent(indexFileName)
        guard let text = try? String(contentsOf: indexURL, encoding: .utf8) else { return false }
        return text.contains("- 会话 ID：`\(threadID)`")
    }

    private static func sanitizedTitle(_ raw: String) -> String {
        let firstLine = raw
            .replacingOccurrences(of: "\r\n?", with: "\n", options: .regularExpression)
            .split(separator: "\n", omittingEmptySubsequences: true)
            .map(String.init)
            .first ?? ""
        var text = firstLine.trimmingCharacters(in: .whitespacesAndNewlines)
        text = text.replacingOccurrences(of: #"^(?:#{1,6}\s+|>\s+|[-*+]\s+|\d+[.)]\s+)"#, with: "", options: .regularExpression)
        text = text.replacingOccurrences(of: "`", with: "")

        var scalars: [Unicode.Scalar] = []
        let forbidden = Set("/\\:*?\"<>|".unicodeScalars)
        for scalar in text.unicodeScalars {
            if CharacterSet.controlCharacters.contains(scalar) || CharacterSet.newlines.contains(scalar) {
                scalars.append(" ")
            } else if forbidden.contains(scalar) {
                scalars.append("-")
            } else {
                scalars.append(scalar)
            }
        }
        var cleaned = String(String.UnicodeScalarView(scalars))
        cleaned = cleaned.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        cleaned = cleaned.replacingOccurrences(of: #"\s*-\s*"#, with: "-", options: .regularExpression)
        cleaned = cleaned.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: ".。,，;；-")))
        if cleaned.count > maximumTitleLength {
            cleaned = String(cleaned.prefix(maximumTitleLength))
                .trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: ".。,，;；-")))
        }
        return cleaned.isEmpty ? "未命名会话" : cleaned
    }

    private static func sessionDateKey(createdAt: Int?, now: Date = Date()) -> String {
        let raw = createdAt ?? 0
        let seconds: TimeInterval
        if raw <= 0 {
            seconds = now.timeIntervalSince1970
        } else if raw > 10_000_000_000 {
            seconds = TimeInterval(raw) / 1000
        } else {
            seconds = TimeInterval(raw)
        }
        let date = Date(timeIntervalSince1970: seconds)
        let components = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d%02d%02d", components.year ?? 1970, components.month ?? 1, components.day ?? 1)
    }

    private static func formattedDateKey(_ dateKey: String) -> String {
        guard dateKey.count == 8 else { return dateKey }
        let year = dateKey.prefix(4)
        let monthStart = dateKey.index(dateKey.startIndex, offsetBy: 4)
        let monthEnd = dateKey.index(monthStart, offsetBy: 2)
        let dayStart = monthEnd
        let dayEnd = dateKey.index(dayStart, offsetBy: 2)
        return "\(year)-\(dateKey[monthStart..<monthEnd])-\(dateKey[dayStart..<dayEnd])"
    }

    private static func formattedDateTime(_ date: Date) -> String {
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        return String(
            format: "%04d-%02d-%02d %02d:%02d",
            components.year ?? 1970,
            components.month ?? 1,
            components.day ?? 1,
            components.hour ?? 0,
            components.minute ?? 0
        )
    }

    private static func truncated(_ text: String, limit: Int) -> String {
        guard text.count > limit else { return text }
        let suffix = "\n\n（内容过长，已截断；完整内容保留在会话数据库中。）"
        return String(text.prefix(max(0, limit - suffix.count))) + suffix
    }

    private static func fencedBlock(_ text: String) -> String {
        var longestRun = 0
        var currentRun = 0
        for character in text {
            if character == "`" {
                currentRun += 1
                longestRun = max(longestRun, currentRun)
            } else {
                currentRun = 0
            }
        }
        let fence = String(repeating: "`", count: max(4, longestRun + 1))
        return "\(fence)text\n\(text)\n\(fence)"
    }
}
