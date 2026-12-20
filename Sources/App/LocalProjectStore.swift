import Foundation
import SQLite3

private let sqliteTransient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

final class LocalProjectStore {
    private var database: OpaquePointer?
    private let lock = NSLock()

    init(path: String) throws {
        var handle: OpaquePointer?
        let flags = SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX
        let result = sqlite3_open_v2(path, &handle, flags, nil)
        guard result == SQLITE_OK, let handle else {
            let message = handle.map { String(cString: sqlite3_errmsg($0)) } ?? "SQLite open failed"
            if let handle { sqlite3_close(handle) }
            throw LocalProjectError("无法打开项目数据库：\(message)")
        }
        database = handle
        sqlite3_busy_timeout(handle, 5000)
        sqlite3_exec(handle, "PRAGMA foreign_keys = ON;", nil, nil, nil)
    }

    deinit {
        if let database {
            sqlite3_close(database)
        }
    }

    func fetchProjects() throws -> [LocalProject] {
        try withLock {
            guard let database else { throw LocalProjectError("项目数据库未打开") }
            var projects: [LocalProject] = []
            let sql = "SELECT id, name, position, created_at_ms, updated_at_ms FROM projects ORDER BY position ASC, id ASC;"
            var statement: OpaquePointer?
            guard sqlite3_prepare_v2(database, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
                throw LocalProjectError(sqliteMessage(database))
            }
            defer { sqlite3_finalize(statement) }
            while sqlite3_step(statement) == SQLITE_ROW {
                let id = columnText(statement, 0)
                let name = columnText(statement, 1)
                let position = Int(sqlite3_column_int64(statement, 2))
                let createdAt = sqlite3_column_int64(statement, 3)
                let updatedAt = sqlite3_column_int64(statement, 4)
                let roots = try fetchRoots(projectID: id, database: database)
                projects.append(LocalProject(
                    id: id,
                    name: name,
                    roots: roots,
                    position: position,
                    createdAtMs: createdAt,
                    updatedAtMs: updatedAt
                ))
            }
            return projects
        }
    }

    @discardableResult
    func createProject(name: String, roots: [String]) throws -> LocalProject {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty, cleanName.count <= 120 else {
            throw LocalProjectError("项目名称不能为空且不能超过 120 个字符")
        }
        let normalizedRoots = uniqueNormalizedPaths(roots)
        guard !normalizedRoots.isEmpty else {
            throw LocalProjectError("项目至少需要一个本地文件夹")
        }

        return try withLock {
            guard let database else { throw LocalProjectError("项目数据库未打开") }
            try execute("BEGIN IMMEDIATE;", database: database)
            do {
                let position = try nextProjectPosition(database: database)
                let id = UUID().uuidString.lowercased()
                let now = Int64(Date().timeIntervalSince1970 * 1000)
                try insertProject(
                    id: id,
                    name: cleanName,
                    position: position,
                    createdAt: now,
                    updatedAt: now,
                    database: database
                )
                try replaceRoots(projectID: id, roots: normalizedRoots, database: database)
                try execute("COMMIT;", database: database)
                return LocalProject(
                    id: id,
                    name: cleanName,
                    roots: normalizedRoots,
                    position: position,
                    createdAtMs: now,
                    updatedAtMs: now
                )
            } catch {
                try? execute("ROLLBACK;", database: database)
                throw error
            }
        }
    }

    func renameProject(id: String, name: String) throws {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty, cleanName.count <= 120 else {
            throw LocalProjectError("项目名称不能为空且不能超过 120 个字符")
        }
        try withLock {
            guard let database else { throw LocalProjectError("项目数据库未打开") }
            let statement = try prepare("UPDATE projects SET name = ?, updated_at_ms = ? WHERE id = ?;", database: database)
            defer { sqlite3_finalize(statement) }
            bindText(statement, 1, cleanName)
            sqlite3_bind_int64(statement, 2, Int64(Date().timeIntervalSince1970 * 1000))
            bindText(statement, 3, id)
            guard sqlite3_step(statement) == SQLITE_DONE else {
                throw LocalProjectError(sqliteMessage(database))
            }
        }
    }

    func deleteProject(id: String) throws {
        try withLock {
            guard let database else { throw LocalProjectError("项目数据库未打开") }
            try execute("BEGIN IMMEDIATE;", database: database)
            do {
                let detach = try prepare("UPDATE threads SET project_id = NULL WHERE project_id = ?;", database: database)
                defer { sqlite3_finalize(detach) }
                bindText(detach, 1, id)
                guard sqlite3_step(detach) == SQLITE_DONE else { throw LocalProjectError(sqliteMessage(database)) }
                try execute("DELETE FROM project_roots WHERE project_id = \(quoted(id));", database: database)
                try execute("DELETE FROM projects WHERE id = \(quoted(id));", database: database)
                try execute("COMMIT;", database: database)
            } catch {
                try? execute("ROLLBACK;", database: database)
                throw error
            }
        }
    }

    func addRoot(projectID: String, path: String) throws {
        let normalized = LocalProject.normalize(path)
        try withLock {
            guard let database else { throw LocalProjectError("项目数据库未打开") }
            var roots = try fetchRoots(projectID: projectID, database: database)
            guard !roots.contains(normalized) else { return }
            roots.append(normalized)
            try execute("BEGIN IMMEDIATE;", database: database)
            do {
                try replaceRoots(projectID: projectID, roots: roots, database: database)
                try touchProject(projectID: projectID, database: database)
                try execute("COMMIT;", database: database)
            } catch {
                try? execute("ROLLBACK;", database: database)
                throw error
            }
        }
    }

    func setPrimaryRoot(projectID: String, path: String) throws {
        let normalized = LocalProject.normalize(path)
        try withLock {
            guard let database else { throw LocalProjectError("项目数据库未打开") }
            var roots = try fetchRoots(projectID: projectID, database: database)
            guard let index = roots.firstIndex(of: normalized) else {
                throw LocalProjectError("所选文件夹不属于该项目")
            }
            let primary = roots.remove(at: index)
            roots.insert(primary, at: 0)
            try execute("BEGIN IMMEDIATE;", database: database)
            do {
                try replaceRoots(projectID: projectID, roots: roots, database: database)
                try touchProject(projectID: projectID, database: database)
                try execute("COMMIT;", database: database)
            } catch {
                try? execute("ROLLBACK;", database: database)
                throw error
            }
        }
    }

    func assignThread(threadID: String, projectID: String?) throws {
        try withLock {
            guard let database else { throw LocalProjectError("项目数据库未打开") }
            let statement = try prepare("UPDATE threads SET project_id = ? WHERE id = ?;", database: database)
            defer { sqlite3_finalize(statement) }
            if let projectID {
                bindText(statement, 1, projectID)
            } else {
                sqlite3_bind_null(statement, 1)
            }
            bindText(statement, 2, threadID)
            guard sqlite3_step(statement) == SQLITE_DONE else {
                throw LocalProjectError(sqliteMessage(database))
            }
        }
    }

    func assignMatchingThreads(project: LocalProject) throws -> Int {
        try withLock {
            guard let database else { throw LocalProjectError("项目数据库未打开") }
            let statement = try prepare("SELECT id, cwd FROM threads WHERE project_id IS NULL;", database: database)
            defer { sqlite3_finalize(statement) }
            var matchingIDs: [String] = []
            while sqlite3_step(statement) == SQLITE_ROW {
                let threadID = columnText(statement, 0)
                let cwd = columnText(statement, 1)
                if project.contains(cwd: cwd) {
                    matchingIDs.append(threadID)
                }
            }
            guard !matchingIDs.isEmpty else { return 0 }
            try execute("BEGIN IMMEDIATE;", database: database)
            do {
                for threadID in matchingIDs {
                    let update = try prepare("UPDATE threads SET project_id = ? WHERE id = ?;", database: database)
                    defer { sqlite3_finalize(update) }
                    bindText(update, 1, project.id)
                    bindText(update, 2, threadID)
                    guard sqlite3_step(update) == SQLITE_DONE else { throw LocalProjectError(sqliteMessage(database)) }
                }
                try execute("COMMIT;", database: database)
                return matchingIDs.count
            } catch {
                try? execute("ROLLBACK;", database: database)
                throw error
            }
        }
    }

    func project(matching cwd: String, in projects: [LocalProject]) -> LocalProject? {
        let normalizedCwd = LocalProject.normalize(cwd)
        var best: (LocalProject, Int)?
        for project in projects {
            for root in project.roots {
                let normalizedRoot = LocalProject.normalize(root)
                if normalizedCwd == normalizedRoot || normalizedCwd.hasPrefix(normalizedRoot + "/") {
                    if best == nil || normalizedRoot.count > best!.1 {
                        best = (project, normalizedRoot.count)
                    }
                }
            }
        }
        return best?.0
    }

    private func withLock<T>(_ body: () throws -> T) rethrows -> T {
        lock.lock()
        defer { lock.unlock() }
        return try body()
    }

    private func fetchRoots(projectID: String, database: OpaquePointer) throws -> [String] {
        let statement = try prepare("SELECT path FROM project_roots WHERE project_id = ? ORDER BY position ASC;", database: database)
        defer { sqlite3_finalize(statement) }
        bindText(statement, 1, projectID)
        var roots: [String] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            roots.append(columnText(statement, 0))
        }
        return roots
    }

    private func nextProjectPosition(database: OpaquePointer) throws -> Int {
        let statement = try prepare("SELECT COALESCE(MAX(position), -1) + 1 FROM projects;", database: database)
        defer { sqlite3_finalize(statement) }
        guard sqlite3_step(statement) == SQLITE_ROW else {
            throw LocalProjectError(sqliteMessage(database))
        }
        return Int(sqlite3_column_int64(statement, 0))
    }

    private func insertProject(
        id: String,
        name: String,
        position: Int,
        createdAt: Int64,
        updatedAt: Int64,
        database: OpaquePointer
    ) throws {
        let statement = try prepare(
            "INSERT INTO projects (id, name, metadata, position, created_at_ms, updated_at_ms) VALUES (?, ?, '{}', ?, ?, ?);",
            database: database
        )
        defer { sqlite3_finalize(statement) }
        bindText(statement, 1, id)
        bindText(statement, 2, name)
        sqlite3_bind_int64(statement, 3, Int64(position))
        sqlite3_bind_int64(statement, 4, createdAt)
        sqlite3_bind_int64(statement, 5, updatedAt)
        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw LocalProjectError(sqliteMessage(database))
        }
    }

    private func replaceRoots(projectID: String, roots: [String], database: OpaquePointer) throws {
        let delete = try prepare("DELETE FROM project_roots WHERE project_id = ?;", database: database)
        defer { sqlite3_finalize(delete) }
        bindText(delete, 1, projectID)
        guard sqlite3_step(delete) == SQLITE_DONE else {
            throw LocalProjectError(sqliteMessage(database))
        }
        for (index, root) in roots.enumerated() {
            let insert = try prepare("INSERT INTO project_roots (project_id, position, path) VALUES (?, ?, ?);", database: database)
            defer { sqlite3_finalize(insert) }
            bindText(insert, 1, projectID)
            sqlite3_bind_int64(insert, 2, Int64(index))
            bindText(insert, 3, root)
            guard sqlite3_step(insert) == SQLITE_DONE else {
                throw LocalProjectError(sqliteMessage(database))
            }
        }
    }

    private func touchProject(projectID: String, database: OpaquePointer) throws {
        let statement = try prepare("UPDATE projects SET updated_at_ms = ? WHERE id = ?;", database: database)
        defer { sqlite3_finalize(statement) }
        sqlite3_bind_int64(statement, 1, Int64(Date().timeIntervalSince1970 * 1000))
        bindText(statement, 2, projectID)
        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw LocalProjectError(sqliteMessage(database))
        }
    }

    private func execute(_ sql: String, database: OpaquePointer) throws {
        var errorMessage: UnsafeMutablePointer<CChar>?
        if sqlite3_exec(database, sql, nil, nil, &errorMessage) != SQLITE_OK {
            let message = errorMessage.map { String(cString: $0) } ?? sqliteMessage(database)
            if let errorMessage { sqlite3_free(errorMessage) }
            throw LocalProjectError(message)
        }
    }

    private func prepare(_ sql: String, database: OpaquePointer) throws -> OpaquePointer {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(database, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            throw LocalProjectError(sqliteMessage(database))
        }
        return statement
    }

    private func bindText(_ statement: OpaquePointer, _ index: Int32, _ value: String) {
        sqlite3_bind_text(statement, index, value, -1, sqliteTransient)
    }

    private func columnText(_ statement: OpaquePointer, _ index: Int32) -> String {
        guard let pointer = sqlite3_column_text(statement, index) else { return "" }
        return String(cString: pointer)
    }

    private func sqliteMessage(_ database: OpaquePointer) -> String {
        String(cString: sqlite3_errmsg(database))
    }

    private func quoted(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: "''") + "'"
    }

    private func uniqueNormalizedPaths(_ paths: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for path in paths {
            let normalized = LocalProject.normalize(path)
            if seen.insert(normalized).inserted {
                result.append(normalized)
            }
        }
        return result
    }
}

struct LocalProjectError: Error, LocalizedError {
    let message: String

    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}
