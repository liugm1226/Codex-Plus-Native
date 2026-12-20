import Foundation
import SQLite3

@main
struct ProjectStoreSelfTest {
    static func main() {
        var report: [String: Any] = ["passed": false]
        do {
            guard CommandLine.arguments.count >= 2 else {
                throw LocalProjectError("Usage: project-store-self-test <state_5.sqlite>")
            }
            let dbPath = CommandLine.arguments[1]
            let store = try LocalProjectStore(path: dbPath)
            let before = try store.fetchProjects()
            let project = try store.createProject(name: "自测项目", roots: ["/tmp/codex-plus-project-a", "/tmp/codex-plus-project-b"])
            try store.renameProject(id: project.id, name: "自测项目-已改名")
            try store.setPrimaryRoot(projectID: project.id, path: "/tmp/codex-plus-project-b")
            let afterCreate = try store.fetchProjects()
            guard let loaded = afterCreate.first(where: { $0.id == project.id }),
                  loaded.name == "自测项目-已改名",
                  loaded.primaryRoot == "/private/tmp/codex-plus-project-b" || loaded.primaryRoot == "/tmp/codex-plus-project-b" else {
                throw LocalProjectError("项目创建、重命名或主目录设置验证失败")
            }

            let raw = try openRaw(dbPath)
            defer { sqlite3_close(raw) }
            let threadID = "selftest-\(UUID().uuidString.lowercased())"
            try insertThread(raw, id: threadID, cwd: "/tmp/codex-plus-project-b/subdir")
            let assignedCount = try store.assignMatchingThreads(project: loaded)
            let assignedProject = try threadProject(raw, threadID: threadID)
            guard assignedCount >= 1, assignedProject == project.id else {
                throw LocalProjectError("线程自动关联项目验证失败")
            }
            try store.assignThread(threadID: threadID, projectID: nil)
            guard try threadProject(raw, threadID: threadID) == nil else {
                throw LocalProjectError("线程解除项目关联验证失败")
            }
            try store.deleteProject(id: project.id)
            let afterDelete = try store.fetchProjects()
            guard !afterDelete.contains(where: { $0.id == project.id }) else {
                throw LocalProjectError("项目删除验证失败")
            }

            report = [
                "passed": true,
                "beforeProjectCount": before.count,
                "projectId": project.id,
                "assignedThreadCount": assignedCount,
                "afterDeleteProjectCount": afterDelete.count,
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

    private static func openRaw(_ path: String) throws -> OpaquePointer {
        var db: OpaquePointer?
        guard sqlite3_open_v2(path, &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX, nil) == SQLITE_OK,
              let db else {
            throw LocalProjectError("无法打开测试 SQLite")
        }
        return db
    }

    private static func insertThread(_ db: OpaquePointer, id: String, cwd: String) throws {
        let sql = """
        INSERT INTO threads
        (id, rollout_path, created_at, updated_at, source, model_provider, cwd, title, sandbox_policy, approval_mode)
        VALUES (?, ?, ?, ?, 'cli', 'openai_chatgpt_plan', ?, 'selftest', 'workspace-write', 'on-request');
        """
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            throw LocalProjectError(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(statement) }
        let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        sqlite3_bind_text(statement, 1, id, -1, transient)
        sqlite3_bind_text(statement, 2, "/tmp/selftest-\(id).jsonl", -1, transient)
        let now = Int64(Date().timeIntervalSince1970)
        sqlite3_bind_int64(statement, 3, now)
        sqlite3_bind_int64(statement, 4, now)
        sqlite3_bind_text(statement, 5, cwd, -1, transient)
        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw LocalProjectError(String(cString: sqlite3_errmsg(db)))
        }
    }

    private static func threadProject(_ db: OpaquePointer, threadID: String) throws -> String? {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, "SELECT project_id FROM threads WHERE id = ?;", -1, &statement, nil) == SQLITE_OK,
              let statement else {
            throw LocalProjectError(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(statement) }
        let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        sqlite3_bind_text(statement, 1, threadID, -1, transient)
        guard sqlite3_step(statement) == SQLITE_ROW else { return nil }
        if sqlite3_column_type(statement, 0) == SQLITE_NULL { return nil }
        return sqlite3_column_text(statement, 0).map { String(cString: $0) }
    }
}
