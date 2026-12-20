import Foundation

@main
struct SessionArchiveSelfTest {
    static func main() throws {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory
            .appendingPathComponent("chatgpt-plus-archive-test-\(UUID().uuidString)", isDirectory: true)
        defer { try? fileManager.removeItem(at: root) }
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)

        let createdAt = 1_797_693_600
        let firstName = SessionArchiveSupport.sessionName(
            existingTitle: nil,
            prompt: "  修复会话滚动行为 / 并统一 Markdown 布局  ",
            fallback: "未命名会话",
            createdAt: createdAt
        )
        precondition(firstName.range(of: #"^\d{8}-"#, options: .regularExpression) != nil, "日期前缀规则未生效：\(firstName)")
        precondition(!firstName.contains("/"), "标题未清理路径分隔符：\(firstName)")

        let available = SessionArchiveSupport.availableSessionName(
            baseName: firstName,
            cwd: root.path,
            threadID: "thread-a"
        )
        precondition(available == firstName)

        let archive = try SessionArchiveSupport.prepareArchive(
            cwd: root.path,
            sessionName: available,
            threadID: "thread-a",
            createdAt: createdAt,
            prompt: "请按 Markdown 格式输出，并归档本次修复记录。"
        )
        guard let archive else { preconditionFailure("归档目录未创建") }
        let index = archive.appendingPathComponent(SessionArchiveSupport.indexFileName)
        let record = archive
            .appendingPathComponent(SessionArchiveSupport.recordDirectoryName)
            .appendingPathComponent(SessionArchiveSupport.recordFileName)
        let indexText = try String(contentsOf: index, encoding: .utf8)
        let recordText = try String(contentsOf: record, encoding: .utf8)
        precondition(indexText.contains("- 会话 ID：`thread-a`"))
        precondition(recordText.contains("请按 Markdown 格式输出"))

        let collisionName = SessionArchiveSupport.availableSessionName(
            baseName: firstName,
            cwd: root.path,
            threadID: "thread-b"
        )
        precondition(collisionName == "\(firstName)-2", "同名归档未生成稳定后缀：\(collisionName)")

        let renamed = SessionArchiveSupport.normalizedSessionName("修正后的会话名", createdAt: createdAt)
        SessionArchiveSupport.moveOwnedArchive(
            cwd: root.path,
            from: available,
            to: renamed,
            threadID: "thread-a"
        )
        precondition(fileManager.fileExists(atPath: root.appendingPathComponent(renamed).path))
        precondition(!fileManager.fileExists(atPath: root.appendingPathComponent(available).path))

        print("SessionArchiveSelfTest: PASS")
        print("name=\(available)")
        print("collision=\(collisionName)")
    }
}
