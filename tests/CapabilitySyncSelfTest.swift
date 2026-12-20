import Foundation

@main
struct CapabilitySyncSelfTest {
    static func main() {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("codex-plus-capability-sync-\(UUID().uuidString)", isDirectory: true)
        let source = root.appendingPathComponent("source-codex", isDirectory: true)
        let destination = root.appendingPathComponent("destination-codex", isDirectory: true)
        let agents = root.appendingPathComponent("agents-skills", isDirectory: true)
        let fm = FileManager.default

        func write(_ value: String, to path: URL) throws {
            try fm.createDirectory(at: path.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(value.utf8).write(to: path, options: .atomic)
        }
        func skillMarkdown(_ name: String) -> String {
            """
            ---
            name: \(name)
            description: test skill
            ---

            # \(name)
            """
        }

        do {
            try write(skillMarkdown("alpha"), to: source.appendingPathComponent("skills/alpha/SKILL.md"))
            try write(skillMarkdown("shared"), to: source.appendingPathComponent("skills/beta/SKILL.md"))
            try write(skillMarkdown("keep"), to: destination.appendingPathComponent("skills/keep/SKILL.md"))
            try write(skillMarkdown("shared"), to: agents.appendingPathComponent("shared/SKILL.md"))
            try write("payload", to: source.appendingPathComponent("plugins/cache/openai-api-curated/hyperframes/abc/README.md"))
            try write("existing", to: destination.appendingPathComponent("plugins/cache/openai-api-curated/hyperframes/abc/existing.txt"))

            let first = CapabilitySyncService.syncAdditive(
                sourceCodexHome: source,
                destinationCodexHome: destination,
                agentsSkillsRoot: agents
            )
            let second = CapabilitySyncService.syncAdditive(
                sourceCodexHome: source,
                destinationCodexHome: destination,
                agentsSkillsRoot: agents
            )
            let pluginIDs = CapabilitySyncService.curatedPluginIDsInstalledInSource(sourceCodexHome: source)
            let alphaExists = fm.fileExists(atPath: destination.appendingPathComponent("skills/alpha/SKILL.md").path)
            let keepExists = fm.fileExists(atPath: destination.appendingPathComponent("skills/keep/SKILL.md").path)
            let duplicateCopied = fm.fileExists(atPath: destination.appendingPathComponent("skills/beta/SKILL.md").path)
            let payloadExists = fm.fileExists(atPath: destination.appendingPathComponent("plugins/cache/openai-api-curated/hyperframes/abc/README.md").path)
            let existingPreserved = (try? String(
                contentsOf: destination.appendingPathComponent("plugins/cache/openai-api-curated/hyperframes/abc/existing.txt"),
                encoding: .utf8
            )) == "existing"

            let checks: [String: Bool] = [
                "copiedMissingSkill": first.copiedSkillDirectories == ["alpha"],
                "skippedDuplicateCanonicalName": first.skippedSkillDirectories.contains("beta"),
                "keptExistingSkill": keepExists && !duplicateCopied,
                "copiedSkillPayload": alphaExists,
                "copiedPluginArtifact": payloadExists && existingPreserved,
                "idempotentSecondRun": second.copiedSkillDirectories.isEmpty,
                "detectedCuratedPlugin": pluginIDs.contains("hyperframes@openai-api-curated"),
            ]
            let report: [String: Any] = [
                "passed": checks.values.allSatisfy { $0 },
                "checks": checks,
            ]
            let data = try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys])
            print(String(decoding: data, as: UTF8.self))
            exit(checks.values.allSatisfy { $0 } ? 0 : 1)
        } catch {
            print("CapabilitySyncSelfTest failed: \(error.localizedDescription)")
            exit(1)
        }
    }
}
