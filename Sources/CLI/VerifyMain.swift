import Darwin
import Foundation

private final class EventCollector {
    private let lock = NSLock()
    private var events: [(method: String, params: [String: Any])] = []

    func append(method: String, params: [String: Any]) {
        lock.lock()
        events.append((method, params))
        lock.unlock()
    }

    func waitFor(
        method: String,
        timeout: TimeInterval,
        predicate: ([String: Any]) -> Bool = { _ in true }
    ) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            lock.lock()
            let matched = events.contains { event in
                event.method == method && predicate(event.params)
            }
            lock.unlock()
            if matched { return true }
            usleep(30_000)
        }
        return false
    }
}

private func syncResult<T>(
    timeout: TimeInterval = 30,
    _ operation: (@escaping (Result<T, Error>) -> Void) -> Void
) -> Result<T, Error> {
    let semaphore = DispatchSemaphore(value: 0)
    var result: Result<T, Error>?
    operation { value in
        result = value
        semaphore.signal()
    }
    if semaphore.wait(timeout: .now() + timeout) == .timedOut {
        return .failure(CodexRPCError(code: nil, message: "验证请求超时", data: nil))
    }
    return result ?? .failure(CodexRPCError(code: nil, message: "验证请求未返回结果", data: nil))
}

private func errorMessage(_ error: Error) -> String {
    if let rpc = error as? CodexRPCError {
        return rpc.message
    }
    return error.localizedDescription
}

@main
struct VerifyMain {
    static func main() {
        var codexHome: String?
        var explicitHome = false
        var workingDirectory: String?
        var args = Array(CommandLine.arguments.dropFirst())

        while !args.isEmpty {
            let arg = args.removeFirst()
            switch arg {
            case "--codex-home":
                if !args.isEmpty {
                    codexHome = NSString(string: args.removeFirst()).expandingTildeInPath
                    explicitHome = true
                }
            case "--cwd":
                if !args.isEmpty {
                    workingDirectory = NSString(string: args.removeFirst()).expandingTildeInPath
                }
            default:
                break
            }
        }

        let createdRoot: URL?
        let rootURL: URL
        if let codexHome {
            rootURL = URL(fileURLWithPath: codexHome, isDirectory: true)
            createdRoot = nil
        } else {
            let temporary = FileManager.default.temporaryDirectory
                .appendingPathComponent("codex-plus-native-verify-\(UUID().uuidString)", isDirectory: true)
            rootURL = temporary.appendingPathComponent("codex-home", isDirectory: true)
            createdRoot = temporary
        }

        let workspaceURL: URL
        if let workingDirectory {
            workspaceURL = URL(fileURLWithPath: workingDirectory, isDirectory: true)
        } else {
            let workspaceBase = createdRoot ?? FileManager.default.temporaryDirectory
                .appendingPathComponent("codex-plus-native-workspace-\(UUID().uuidString)", isDirectory: true)
            workspaceURL = workspaceBase.appendingPathComponent("workspace", isDirectory: true)
        }

        do {
            try FileManager.default.createDirectory(at: rootURL, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(at: workspaceURL, withIntermediateDirectories: true)
        } catch {
            printJSON(["passed": false, "error": "创建临时目录失败: \(error.localizedDescription)"])
            exit(1)
        }

        var steps: [[String: Any]] = []
        var failure: String?
        let clientA = CodexAppServerClient()
        let clientB = CodexAppServerClient()
        let planAccessToken = ProcessInfo.processInfo.environment["CODEX_PLAN_ACCESS_TOKEN"]
        let callbackQueue = DispatchQueue(label: "codex-plus-native.verify.callback")
        clientA.callbackQueue = callbackQueue
        clientB.callbackQueue = callbackQueue
        let eventsA = EventCollector()
        let eventsB = EventCollector()
        clientA.onNotification = { method, params in eventsA.append(method: method, params: params) }
        clientB.onNotification = { method, params in eventsB.append(method: method, params: params) }

        var userAgent: String?
        var threadID: String?
        var sameThreadConflictObserved = false
        var reverseConflictObserved = false
        var handoffSucceeded = false
        var timelineHasCommand = false

        do {
            try clientA.start(codexHome: rootURL.path, accessToken: planAccessToken)
            let initA = try syncResult(clientA.initialize).get()
            if let dictionary = initA as? [String: Any] {
                userAgent = dictionary["userAgent"] as? String
            }
            steps.append(["name": "client-a-initialize", "ok": true])

            try clientB.start(codexHome: rootURL.path, accessToken: planAccessToken)
            _ = try syncResult(clientB.initialize).get()
            steps.append(["name": "client-b-initialize", "ok": true])

            let started = try syncResult { completion in
                clientA.startThread(cwd: workspaceURL.path, completion: completion)
            }.get()
            threadID = started.id
            steps.append(["name": "client-a-thread-start", "ok": true, "threadId": started.id])

            _ = try syncResult { completion in
                clientA.shellCommand(threadID: started.id, command: "printf codex-plus-native-verify", completion: completion)
            }.get()
            let completed = eventsA.waitFor(method: "turn/completed", timeout: 20) { params in
                (params["threadId"] as? String) == started.id
            }
            steps.append(["name": "client-a-shell-turn", "ok": completed])

            let timeline = try syncResult { completion in
                clientA.listThreadTimeline(threadID: started.id, completion: completion)
            }.get()
            timelineHasCommand = timeline.items.contains { item in
                (item["type"] as? String) == "commandExecution"
            }
            steps.append([
                "name": "thread-timeline-items",
                "ok": timelineHasCommand,
                "itemCount": timeline.items.count,
            ])

            let readFromB = try syncResult { completion in
                clientB.readThread(threadID: started.id, completion: completion)
            }.get()
            steps.append(["name": "client-b-read-without-resume", "ok": readFromB.id == started.id])

            do {
                _ = try syncResult { completion in
                    clientB.resumeThread(threadID: started.id, completion: completion)
                }.get()
            } catch {
                let message = errorMessage(error)
                sameThreadConflictObserved = message.contains("already has an active writer")
                steps.append([
                    "name": "same-thread-writer-lock",
                    "ok": sameThreadConflictObserved,
                    "message": message,
                ])
            }

            _ = try syncResult { completion in
                clientA.unsubscribeThread(threadID: started.id, completion: completion)
            }.get()
            _ = eventsA.waitFor(method: "thread/closed", timeout: 5) { params in
                (params["threadId"] as? String) == started.id
            }

            _ = try syncResult { completion in
                clientB.resumeThread(threadID: started.id, completion: completion)
            }.get()
            handoffSucceeded = true
            steps.append(["name": "handoff-a-to-b", "ok": true, "threadId": started.id])

            do {
                _ = try syncResult { completion in
                    clientA.resumeThread(threadID: started.id, completion: completion)
                }.get()
            } catch {
                let message = errorMessage(error)
                reverseConflictObserved = message.contains("already has an active writer")
                steps.append([
                    "name": "reverse-writer-lock",
                    "ok": reverseConflictObserved,
                    "message": message,
                ])
            }

            _ = try syncResult { completion in
                clientB.unsubscribeThread(threadID: started.id, completion: completion)
            }.get()
            _ = eventsB.waitFor(method: "thread/closed", timeout: 5) { params in
                (params["threadId"] as? String) == started.id
            }

            _ = try syncResult { completion in
                clientA.resumeThread(threadID: started.id, completion: completion)
            }.get()
            steps.append(["name": "handoff-b-to-a", "ok": true, "threadId": started.id])
            _ = try syncResult { completion in
                clientA.unsubscribeThread(threadID: started.id, completion: completion)
            }.get()
            _ = eventsA.waitFor(method: "thread/closed", timeout: 5) { params in
                (params["threadId"] as? String) == started.id
            }
        } catch {
            failure = errorMessage(error)
        }

        clientA.stopAndWait()
        clientB.stopAndWait()

        let lockDirectory = rootURL.appendingPathComponent("thread-writer-locks", isDirectory: true)
        let leftoverLocks = ((try? FileManager.default.contentsOfDirectory(atPath: lockDirectory.path)) ?? [])
            .filter { $0.hasSuffix(".lock") && $0 != ".coordination.lock" }
            .sorted()

        let passed = failure == nil &&
            sameThreadConflictObserved &&
            reverseConflictObserved &&
            handoffSucceeded &&
            timelineHasCommand &&
            leftoverLocks.isEmpty

        var report: [String: Any] = [
            "passed": passed,
            "codexHome": rootURL.path,
            "workspace": workspaceURL.path,
            "userAgent": userAgent ?? "",
            "threadId": threadID ?? "",
            "leftoverThreadLocks": leftoverLocks,
            "steps": steps,
        ]
        if let failure {
            report["failure"] = failure
        }
        printJSON(report)

        if let createdRoot, !explicitHome, passed {
            try? FileManager.default.removeItem(at: createdRoot)
        }
        exit(passed ? 0 : 1)
    }

    private static func printJSON(_ object: [String: Any]) {
        if let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]),
           let text = String(data: data, encoding: .utf8) {
            print(text)
        } else {
            print("{\"passed\":false,\"error\":\"无法生成验证报告\"}")
        }
    }
}
