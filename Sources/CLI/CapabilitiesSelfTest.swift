import Foundation

private func syncCapabilities<T>(
    _ operation: (@escaping (Result<T, Error>) -> Void) -> Void
) -> Result<T, Error> {
    let semaphore = DispatchSemaphore(value: 0)
    var result: Result<T, Error>?
    operation { value in
        result = value
        semaphore.signal()
    }
    if semaphore.wait(timeout: .now() + 30) == .timedOut {
        return .failure(CodexRPCError(code: nil, message: "能力请求超时", data: nil))
    }
    return result ?? .failure(CodexRPCError(code: nil, message: "能力请求无结果", data: nil))
}

@main
struct CapabilitiesSelfTest {
    static func main() {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("codex-plus-capabilities-\(UUID().uuidString)", isDirectory: true)
        let codexHome = root.appendingPathComponent("codex-home", isDirectory: true)
        let extraSkillsRoot = root.appendingPathComponent("extra-skills", isDirectory: true)
        let skillDirectory = extraSkillsRoot.appendingPathComponent("selftest-skill", isDirectory: true)
        var report: [String: Any] = ["passed": false]
        let client = CodexAppServerClient()
        client.callbackQueue = DispatchQueue(label: "codex-plus-capabilities.callback")

        do {
            try FileManager.default.createDirectory(at: codexHome, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(at: skillDirectory, withIntermediateDirectories: true)
            let skillMarkdown = """
            ---
            name: selftest-skill
            description: Self test skill for ChatGPT Plus Native
            ---

            # Self Test Skill
            """
            try Data(skillMarkdown.utf8).write(
                to: skillDirectory.appendingPathComponent("SKILL.md"),
                options: .atomic
            )

            try client.start(codexHome: codexHome.path, accessToken: "dummy-plan-token")
            _ = try syncCapabilities { client.initialize(completion: $0) }.get()

            let systemSkills = try syncCapabilities { client.listSkills(completion: $0) }.get()
            _ = try syncCapabilities { client.setSkillsExtraRoots([extraSkillsRoot.path], completion: $0) }.get()
            let allSkills = try syncCapabilities { client.listSkills(forceReload: true, completion: $0) }.get()
            let foundTestSkill = allSkills.contains(where: { $0.name == "selftest-skill" })

            let pluginsResult = syncCapabilities { client.installedPlugins(completion: $0) }
            let pluginCount: Int
            switch pluginsResult {
            case .success(let plugins): pluginCount = plugins.count
            case .failure: pluginCount = -1
            }

            _ = try syncCapabilities { client.listMCPServers(completion: $0) }.get()
            _ = try syncCapabilities {
                client.writeMCPConfig(
                    name: "selftest_mcp",
                    value: ["command": "/bin/false", "args": []],
                    completion: $0
                )
            }.get()
            _ = try syncCapabilities { client.reloadMCPServers(completion: $0) }.get()
            let mcpServers = try syncCapabilities { client.listMCPServers(completion: $0) }.get()
            let foundMCP = mcpServers.contains(where: { $0.name == "selftest_mcp" })

            client.stopAndWait()
            report = [
                "passed": systemSkills.count > 0 && foundTestSkill && foundMCP,
                "systemSkillCount": systemSkills.count,
                "allSkillCount": allSkills.count,
                "foundExtraRootSkill": foundTestSkill,
                "pluginCount": pluginCount,
                "mcpServerCount": mcpServers.count,
                "foundWrittenMCP": foundMCP,
            ]
        } catch {
            client.stopAndWait()
            report = [
                "passed": false,
                "error": error.localizedDescription,
            ]
        }

        if let data = try? JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys]),
           let text = String(data: data, encoding: .utf8) {
            print(text)
        }
        exit((report["passed"] as? Bool) == true ? 0 : 1)
    }
}
