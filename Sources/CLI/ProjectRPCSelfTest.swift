import Foundation

private func syncRPC<T>(
    _ operation: (@escaping (Result<T, Error>) -> Void) -> Void
) -> Result<T, Error> {
    let semaphore = DispatchSemaphore(value: 0)
    var result: Result<T, Error>?
    operation { value in
        result = value
        semaphore.signal()
    }
    if semaphore.wait(timeout: .now() + 30) == .timedOut {
        return .failure(CodexRPCError(code: nil, message: "Project RPC 请求超时", data: nil))
    }
    return result ?? .failure(CodexRPCError(code: nil, message: "Project RPC 无结果", data: nil))
}

@main
struct ProjectRPCSelfTest {
    static func main() {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("codex-plus-project-rpc-\(UUID().uuidString)", isDirectory: true)
        let codexHome = root.appendingPathComponent("codex-home", isDirectory: true)
        let workspace = root.appendingPathComponent("workspace", isDirectory: true)
        var report: [String: Any] = ["passed": false]
        let client = CodexAppServerClient()
        client.callbackQueue = DispatchQueue(label: "codex-plus-project-rpc.callback")

        do {
            try FileManager.default.createDirectory(at: codexHome, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(at: workspace, withIntermediateDirectories: true)
            try client.start(codexHome: codexHome.path, accessToken: "dummy-plan-token")
            _ = try syncRPC { client.initialize(completion: $0) }.get()

            let initial = try syncRPC { client.listProjects(completion: $0) }.get()
            let created = try syncRPC {
                client.createProject(name: "RPC 项目", roots: [workspace.path], completion: $0)
            }.get()
            let listed = try syncRPC { client.listProjects(completion: $0) }.get()
            let updated = try syncRPC {
                client.updateProject(projectID: created.id, name: "RPC 项目已更新", roots: [workspace.path], completion: $0)
            }.get()
            let threadStart = try syncRPC {
                client.startThread(cwd: workspace.path, projectId: created.id, completion: $0)
            }.get()
            let threadProjectID = threadStart.projectId
            let sampleURL = workspace.appendingPathComponent("preview-sample.txt")
            try Data("preview-content".utf8).write(to: sampleURL)
            let previewData = try syncRPC { client.readFile(path: sampleURL.path, completion: $0) }.get()
            let directoryResponse = try syncRPC { client.readDirectory(path: workspace.path, completion: $0) }.get()
            let directoryEntries = directoryResponse["entries"] as? [[String: Any]] ?? []
            let fuzzyResults = try syncRPC {
                client.fuzzyFileSearch(query: "preview", roots: [workspace.path], completion: $0)
            }.get()
            let summaryResult = syncRPC { client.conversationSummary(threadID: threadStart.id, completion: $0) }
            let summary = try? summaryResult.get()
            try syncRPC { client.deleteProject(projectID: created.id, completion: $0) }.get()
            let finalProjects = try syncRPC { client.listProjects(completion: $0) }.get()

            client.stopAndWait()
            let passed = initial.isEmpty &&
                listed.contains(where: { $0.id == created.id }) &&
                updated.name == "RPC 项目已更新" &&
                threadProjectID == created.id &&
                String(data: previewData, encoding: .utf8) == "preview-content" &&
                directoryEntries.contains(where: { ($0["fileName"] as? String) == "preview-sample.txt" }) &&
                fuzzyResults.contains(where: { ($0["fileName"] as? String) == "preview-sample.txt" }) &&
                !finalProjects.contains(where: { $0.id == created.id })
            report = [
                "passed": passed,
                "initialProjectCount": initial.count,
                "createdProjectId": created.id,
                "updatedProjectName": updated.name,
                "threadProjectId": threadProjectID ?? "",
                "previewReadBytes": previewData.count,
                "directoryEntries": directoryEntries.count,
                "fuzzyMatches": fuzzyResults.count,
                "conversationSummaryChecked": summary != nil,
                "finalProjectCount": finalProjects.count,
            ]
        } catch {
            client.stopAndWait()
            report = ["passed": false, "error": error.localizedDescription]
        }

        if let data = try? JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys]),
           let text = String(data: data, encoding: .utf8) {
            print(text)
        }
        exit((report["passed"] as? Bool) == true ? 0 : 1)
    }
}
