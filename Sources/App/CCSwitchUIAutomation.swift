import Foundation

struct CCSwitchUIAutomationError: LocalizedError {
    let message: String
    var errorDescription: String? { message }

    init(_ message: String) {
        self.message = message
    }
}

private struct CCSwitchUIAutomationWindow {
    let pid: Int
    let windowID: Int
}

private struct CCSwitchUAProcessResult {
    let status: Int32
    let stdout: String
    let stderr: String
}

private final class CCSwitchUADataBox {
    private let lock = NSLock()
    private var data = Data()

    func set(_ value: Data) {
        lock.lock()
        data = value
        lock.unlock()
    }

    func get() -> Data {
        lock.lock()
        defer { lock.unlock() }
        return data
    }
}

final class CCSwitchUIAutomation {
    static let bundleIdentifier = "com.ccswitch.desktop"
    private let session: String

    init(session: String = "chatgpt-plus") {
        self.session = session
    }

    func switchProvider(
        appLabel: String,
        providerName: String,
        expectedProviderNames: [String] = [],
        timeout: TimeInterval = 25
    ) throws {
        defer { _ = try? cua("end_session", timeout: 5) }
        let target = try ensureWindow()
        let appElements = try readElements(target)
        guard let appButton = Self.buttonToken(in: appElements, label: appLabel) else {
            throw CCSwitchUIAutomationError("CC Switch 中未找到应用“\(appLabel)”")
        }
        try click(target, elementToken: appButton)

        // 等待 React 完成应用页切换；有预期供应商清单时，确认页面标题集合已经切换到目标应用。
        Thread.sleep(forTimeInterval: 0.5)
        let expectedHeadings = Set(expectedProviderNames.map(Self.normalized))
        if !expectedHeadings.isEmpty {
            let pageDeadline = Date().addingTimeInterval(5)
            while Date() < pageDeadline {
                let headings = Set(Self.headingLabels(in: try readElements(target)))
                if !headings.isEmpty && headings.isSubset(of: expectedHeadings) { break }
                Thread.sleep(forTimeInterval: 0.25)
            }
        } else {
            Thread.sleep(forTimeInterval: 0.4)
        }
        let deadline = Date().addingTimeInterval(max(5, timeout))
        var lastStateError = ""
        while Date() < deadline {
            do {
                let elements = try readElements(target)
                switch try Self.providerAction(in: elements, providerName: providerName) {
                case .none:
                    lastStateError = "已进入“\(appLabel)”，但未找到供应商“\(providerName)”"
                case .alreadyCurrent:
                    return
                case .enable(let token):
                    try click(target, elementToken: token)
                    if try waitUntilCurrent(target, providerName: providerName, timeout: timeout) {
                        return
                    }
                    throw CCSwitchUIAutomationError("已在 CC Switch 点击启用，但界面未确认“\(providerName)”为使用中")
                case .ambiguous:
                    throw CCSwitchUIAutomationError("“\(appLabel)”中存在多个同名供应商“\(providerName)”，无法安全自动选择")
                }
            } catch let error as CCSwitchUIAutomationError {
                lastStateError = error.message
                if error.message.contains("屏幕已锁定") { throw error }
            }
            Thread.sleep(forTimeInterval: 0.3)
        }
        throw CCSwitchUIAutomationError(lastStateError.isEmpty ? "CC Switch 未完成目标供应商切换" : lastStateError)
    }

    private func waitUntilCurrent(
        _ target: CCSwitchUIAutomationWindow,
        providerName: String,
        timeout: TimeInterval
    ) throws -> Bool {
        let deadline = Date().addingTimeInterval(max(3, timeout))
        while Date() < deadline {
            let elements = try readElements(target)
            if case .alreadyCurrent = try Self.providerAction(in: elements, providerName: providerName) {
                return true
            }
            Thread.sleep(forTimeInterval: 0.25)
        }
        return false
    }

    private func ensureWindow() throws -> CCSwitchUIAutomationWindow {
        let appsResponse = try cua("list_apps")
        let apps = (appsResponse["apps"] as? [[String: Any]]) ?? []
        if let app = apps.first(where: {
            (($0["bundle_id"] as? String) == Self.bundleIdentifier)
                || (($0["name"] as? String) == "CC Switch")
        }), (app["running"] as? Bool) == true, let pid = Self.int(app["pid"]), pid > 0 {
            if let window = try findMainWindow(pid: pid, timeout: 1.5) {
                try bringToFront(window)
                return window
            }
        }

        var launchResponse = try cua("launch_app", arguments: ["bundle_id": Self.bundleIdentifier])
        var pid = Self.int(launchResponse["pid"]) ?? 0
        var window = Self.window(in: launchResponse, pid: pid)
        let deadline = Date().addingTimeInterval(10)
        while window == nil && Date() < deadline {
            if pid <= 0 {
                launchResponse = try cua("launch_app", arguments: ["bundle_id": Self.bundleIdentifier])
                pid = Self.int(launchResponse["pid"]) ?? 0
            }
            if pid > 0 {
                window = try findMainWindow(pid: pid, timeout: 0.8)
            }
            if window == nil { Thread.sleep(forTimeInterval: 0.25) }
        }
        guard let window else {
            throw CCSwitchUIAutomationError("已请求启动 CC Switch，但未获取到主窗口")
        }
        try bringToFront(window)
        return window
    }

    private func findMainWindow(pid: Int, timeout: TimeInterval) throws -> CCSwitchUIAutomationWindow? {
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            let response = try cua("list_windows", arguments: ["pid": pid])
            if let window = Self.window(in: response, pid: pid) { return window }
            Thread.sleep(forTimeInterval: 0.2)
        } while Date() < deadline
        return nil
    }

    private func bringToFront(_ window: CCSwitchUIAutomationWindow) throws {
        _ = try cua("bring_to_front", arguments: ["pid": window.pid, "window_id": window.windowID], timeout: 8)
        Thread.sleep(forTimeInterval: 0.25)
    }

    private func readElements(_ target: CCSwitchUIAutomationWindow) throws -> [[String: Any]] {
        let response = try cua(
            "get_window_state",
            arguments: [
                "pid": target.pid,
                "window_id": target.windowID,
                "include_screenshot": false,
                "tree_format": "elements",
                "max_elements": 400,
                "max_depth": 16,
                "timeout_ms": 3000,
            ],
            timeout: 8
        )
        if let degradedReason = response["degraded_reason"] as? String,
           degradedReason.contains("screen_locked") {
            throw CCSwitchUIAutomationError("屏幕已锁定，无法自动操作 CC Switch；请解锁屏幕后重试")
        }
        let elements = (response["elements"] as? [[String: Any]]) ?? []
        guard !elements.isEmpty else {
            throw CCSwitchUIAutomationError("CC Switch 窗口当前不可读取")
        }
        return elements
    }

    private func click(_ target: CCSwitchUIAutomationWindow, elementToken: String) throws {
        let response = try cua(
            "click",
            arguments: [
                "pid": target.pid,
                "window_id": target.windowID,
                "element_token": elementToken,
            ],
            timeout: 8
        )
        if let error = response["error"] as? String, !error.isEmpty {
            throw CCSwitchUIAutomationError("点击 CC Switch 控件失败：\(error)")
        }
    }

    private func cua(_ tool: String, arguments: [String: Any] = [:], timeout: TimeInterval = 12) throws -> [String: Any] {
        guard let executable = Self.cuaDriverPath() else {
            throw CCSwitchUIAutomationError("未找到 Cua Driver，无法以界面交互方式操作 CC Switch")
        }
        var payload = arguments
        payload["session"] = session
        let payloadData = try JSONSerialization.data(withJSONObject: payload, options: [])
        let payloadJSON = String(data: payloadData, encoding: .utf8) ?? "{}"
        let result = Self.runProcess(executable, ["call", tool, payloadJSON], timeout: timeout)
        let trimmedError = result.stderr.trimmingCharacters(in: .whitespacesAndNewlines)
        guard result.status == 0 else {
            throw CCSwitchUIAutomationError(trimmedError.isEmpty ? "Cua Driver 调用失败（\(tool)）" : trimmedError)
        }
        guard let data = result.stdout.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data, options: []),
              let dictionary = object as? [String: Any] else {
            throw CCSwitchUIAutomationError("Cua Driver 返回了无法解析的结果（\(tool)）")
        }
        if let error = dictionary["error"] as? String, !error.isEmpty {
            throw CCSwitchUIAutomationError(error)
        }
        return dictionary
    }

    private static func cuaDriverPath() -> String? {
        let environment = ProcessInfo.processInfo.environment["CUA_DRIVER_PATH"]
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let candidates = [
            environment,
            "\(home)/.local/bin/cua-driver",
            "/usr/local/bin/cua-driver",
            "/opt/homebrew/bin/cua-driver",
        ].compactMap { $0 }
        return candidates.first(where: { FileManager.default.isExecutableFile(atPath: $0) })
    }

    private static func window(in response: [String: Any], pid: Int) -> CCSwitchUIAutomationWindow? {
        let windows = (response["windows"] as? [[String: Any]]) ?? []
        let candidates = windows.compactMap { item -> (window: CCSwitchUIAutomationWindow, area: Double)? in
            guard let windowID = int(item["window_id"]), windowID > 0 else { return nil }
            let windowPID = int(item["pid"]) ?? pid
            let bounds = item["bounds"] as? [String: Any]
            let width = double(bounds?["width"]) ?? 0
            let height = double(bounds?["height"]) ?? 0
            guard width >= 400, height >= 300 else { return nil }
            return (CCSwitchUIAutomationWindow(pid: windowPID, windowID: windowID), width * height)
        }
        return candidates.max(by: { $0.area < $1.area })?.window
    }

    static func buttonToken(in elements: [[String: Any]], label: String) -> String? {
        let expected = normalized(label)
        return elements.first(where: { element in
            guard (element["role"] as? String) == "AXButton" else { return false }
            return textValues(element).contains(where: { normalized($0) == expected })
        }).flatMap { $0["element_token"] as? String }
    }

    private static func headingLabels(in elements: [[String: Any]]) -> [String] {
        elements.compactMap { element in
            guard (element["role"] as? String) == "AXHeading" else { return nil }
            guard let value = textValues(element).first, !value.isEmpty else { return nil }
            return normalized(value)
        }
    }

    enum ProviderAction: Equatable {
        case enable(String)
        case alreadyCurrent
        case ambiguous
        case none
    }

    static func providerAction(in elements: [[String: Any]], providerName: String) throws -> ProviderAction {
        let expected = normalized(providerName)
        let headingIndices = elements.indices.filter { index in
            guard (elements[index]["role"] as? String) == "AXHeading" else { return false }
            return textValues(elements[index]).contains(where: { normalized($0) == expected })
        }
        guard !headingIndices.isEmpty else { return .none }
        if headingIndices.count > 1 { return .ambiguous }
        let start = headingIndices[0] + 1
        var end = elements.count
        if start < elements.count {
            end = elements[start...].firstIndex(where: { ($0["role"] as? String) == "AXHeading" }) ?? elements.count
        }
        guard start < end else { return .none }
        let row = elements[start..<end]
        if let current = row.first(where: { element in
            (element["role"] as? String) == "AXButton"
                && textValues(element).contains(where: { normalized($0) == normalized("使用中") })
        }) {
            _ = current
            return .alreadyCurrent
        }
        if let enable = row.first(where: { element in
            (element["role"] as? String) == "AXButton"
                && (element["enabled"] as? Bool) != false
                && textValues(element).contains(where: { normalized($0) == normalized("启用") })
        }), let token = enable["element_token"] as? String {
            return .enable(token)
        }
        return .none
    }

    private static func textValues(_ element: [String: Any]) -> [String] {
        ["label", "title", "description", "value"].compactMap { element[$0] as? String }
    }

    private static func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private static func int(_ value: Any?) -> Int? {
        if let number = value as? NSNumber { return number.intValue }
        if let string = value as? String { return Int(string) }
        return nil
    }

    private static func double(_ value: Any?) -> Double? {
        if let number = value as? NSNumber { return number.doubleValue }
        if let string = value as? String { return Double(string) }
        return nil
    }

    private static func runProcess(_ executable: String, _ arguments: [String], timeout: TimeInterval) -> CCSwitchUAProcessResult {
        guard FileManager.default.isExecutableFile(atPath: executable) else {
            return CCSwitchUAProcessResult(status: 127, stdout: "", stderr: "executable not found: \(executable)")
        }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe
        do {
            try process.run()
        } catch {
            return CCSwitchUAProcessResult(status: 126, stdout: "", stderr: error.localizedDescription)
        }
        let outputBox = CCSwitchUADataBox()
        let errorBox = CCSwitchUADataBox()
        let group = DispatchGroup()
        group.enter()
        DispatchQueue.global(qos: .userInitiated).async {
            outputBox.set(outputPipe.fileHandleForReading.readDataToEndOfFile())
            group.leave()
        }
        group.enter()
        DispatchQueue.global(qos: .userInitiated).async {
            errorBox.set(errorPipe.fileHandleForReading.readDataToEndOfFile())
            group.leave()
        }
        let deadline = Date().addingTimeInterval(timeout)
        while process.isRunning && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.04)
        }
        var timedOut = false
        if process.isRunning {
            timedOut = true
            process.terminate()
            Thread.sleep(forTimeInterval: 0.2)
            if process.isRunning { _ = kill(process.processIdentifier, SIGTERM) }
        }
        process.waitUntilExit()
        group.wait()
        let stdout = String(data: outputBox.get(), encoding: .utf8) ?? ""
        let stderr = String(data: errorBox.get(), encoding: .utf8) ?? ""
        return CCSwitchUAProcessResult(
            status: timedOut ? 124 : process.terminationStatus,
            stdout: stdout,
            stderr: timedOut ? "Cua Driver 调用超时（\(Int(timeout)) 秒）" : stderr
        )
    }
}
