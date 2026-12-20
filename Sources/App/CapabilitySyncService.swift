import Foundation

struct CapabilitySyncResult {
    var copiedSkillDirectories: [String] = []
    var skippedSkillDirectories: [String] = []
    var copiedPluginArtifacts: [String] = []
}

/// One-way, additive migration of local Codex capabilities into the independent
/// ChatGPT Plus CODEX_HOME. The source Codex home is never modified, and files
/// that already exist in the destination are never overwritten.
enum CapabilitySyncService {
    static func syncAdditive(
        sourceCodexHome: URL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".codex", isDirectory: true),
        destinationCodexHome: URL,
        agentsSkillsRoot: URL? = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".agents/skills", isDirectory: true)
    ) -> CapabilitySyncResult {
        var result = CapabilitySyncResult()
        let source = sourceCodexHome.standardizedFileURL
        let destination = destinationCodexHome.standardizedFileURL
        guard source.path != destination.path else { return result }

        let sourceSkills = source.appendingPathComponent("skills", isDirectory: true)
        let destinationSkills = destination.appendingPathComponent("skills", isDirectory: true)
        if FileManager.default.fileExists(atPath: sourceSkills.path) {
            var existingNames = discoverSkillNames(under: destinationSkills)
            existingNames.formUnion(
                discoverSkillNames(under: destinationSkills.appendingPathComponent(".system", isDirectory: true))
            )
            if let agentsSkillsRoot {
                existingNames.formUnion(discoverSkillNames(under: agentsSkillsRoot))
            }

            let children = directoryChildren(of: sourceSkills)
                .filter { !$0.lastPathComponent.hasPrefix(".") }
            for child in children {
                let names = discoverSkillNames(under: child)
                if names.isEmpty {
                    result.skippedSkillDirectories.append(child.lastPathComponent)
                    continue
                }
                let missingNames = names.filter { !existingNames.contains($0) }
                if missingNames.isEmpty {
                    result.skippedSkillDirectories.append(child.lastPathComponent)
                    continue
                }
                let target = destinationSkills.appendingPathComponent(child.lastPathComponent, isDirectory: true)
                do {
                    try copyMissingTree(from: child, to: target)
                    result.copiedSkillDirectories.append(child.lastPathComponent)
                    existingNames.formUnion(names)
                } catch {
                    result.skippedSkillDirectories.append(child.lastPathComponent)
                }
            }
        }

        let sourcePluginCache = source.appendingPathComponent("plugins/cache", isDirectory: true)
        let destinationPluginCache = destination.appendingPathComponent("plugins/cache", isDirectory: true)
        if FileManager.default.fileExists(atPath: sourcePluginCache.path) {
            for marketplace in directoryChildren(of: sourcePluginCache)
                where !marketplace.lastPathComponent.hasPrefix(".") {
                for plugin in directoryChildren(of: marketplace)
                    where !plugin.lastPathComponent.hasPrefix(".") {
                    let target = destinationPluginCache
                        .appendingPathComponent(marketplace.lastPathComponent, isDirectory: true)
                        .appendingPathComponent(plugin.lastPathComponent, isDirectory: true)
                    do {
                        try copyMissingTree(from: plugin, to: target)
                        result.copiedPluginArtifacts.append(
                            "\(marketplace.lastPathComponent)/\(plugin.lastPathComponent)"
                        )
                    } catch {
                        // Existing or malformed cache entries stay untouched.
                    }
                }
            }
        }

        return result
    }

    /// Returns catalog plugin IDs that are evidenced as installed or cached in
    /// the source Codex home. Only official curated plugins are auto-installed;
    /// app-managed/bundled plugin payloads are copied additively above.
    static func curatedPluginIDsInstalledInSource(
        sourceCodexHome: URL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".codex", isDirectory: true)
    ) -> Set<String> {
        var ids = Set<String>()
        let curatedCache = sourceCodexHome
            .appendingPathComponent("plugins/cache/openai-api-curated", isDirectory: true)
        for plugin in directoryChildren(of: curatedCache) where !plugin.lastPathComponent.hasPrefix(".") {
            ids.insert("\(plugin.lastPathComponent)@openai-api-curated")
        }

        let configURL = sourceCodexHome.appendingPathComponent("config.toml")
        guard let config = try? String(contentsOf: configURL, encoding: .utf8) else { return ids }
        var currentPluginID: String?
        var currentEnabled = true
        func flush() {
            if let currentPluginID, currentEnabled, currentPluginID.hasSuffix("@openai-api-curated") {
                ids.insert(currentPluginID)
            }
        }
        for rawLine in config.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("[plugins.\"") && line.hasSuffix("\"]") {
                flush()
                let start = line.index(line.startIndex, offsetBy: "[plugins.\"".count)
                let end = line.index(line.endIndex, offsetBy: -2)
                currentPluginID = String(line[start..<end])
                currentEnabled = true
            } else if line.hasPrefix("[") {
                flush()
                currentPluginID = nil
                currentEnabled = true
            } else if currentPluginID != nil, line.replacingOccurrences(of: " ", with: "") == "enabled=false" {
                currentEnabled = false
            }
        }
        flush()
        return ids
    }

    static func discoverSkillNames(under root: URL) -> Set<String> {
        var names = Set<String>()
        guard FileManager.default.fileExists(atPath: root.path) else { return names }
        let keys: [URLResourceKey] = [.isRegularFileKey, .isDirectoryKey, .isSymbolicLinkKey]
        guard let enumerator = FileManager.default.enumerator(
            at: root,
            includingPropertiesForKeys: keys,
            options: [.skipsPackageDescendants, .skipsHiddenFiles]
        ) else { return names }

        for case let file as URL in enumerator {
            if file.lastPathComponent == "SKILL.md" {
                if let name = skillFrontmatterName(at: file), !name.isEmpty {
                    names.insert(name.lowercased())
                }
            }
        }
        return names
    }

    private static func skillFrontmatterName(at url: URL) -> String? {
        guard let data = try? Data(contentsOf: url, options: [.mappedIfSafe]) else { return nil }
        let text = String(data: data.prefix(16 * 1024), encoding: .utf8) ?? ""
        let lines = text.components(separatedBy: .newlines)
        guard lines.first?.trimmingCharacters(in: .whitespaces) == "---" else { return nil }
        for line in lines.dropFirst() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed == "---" { break }
            guard trimmed.hasPrefix("name:") else { continue }
            var value = trimmed.dropFirst("name:".count).trimmingCharacters(in: .whitespaces)
            if value.hasPrefix("\""), value.hasSuffix("\""), value.count >= 2 {
                value.removeFirst()
                value.removeLast()
            } else if value.hasPrefix("'"), value.hasSuffix("'"), value.count >= 2 {
                value.removeFirst()
                value.removeLast()
            }
            return value
        }
        return nil
    }

    private static func directoryChildren(of directory: URL) -> [URL] {
        guard let children = try? FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }
        return children.filter { url in
            let values = try? url.resourceValues(forKeys: [.isDirectoryKey])
            return values?.isDirectory == true
        }
    }

    private static func copyMissingTree(from source: URL, to destination: URL) throws {
        let manager = FileManager.default
        var isDirectory: ObjCBool = false
        if !manager.fileExists(atPath: destination.path, isDirectory: &isDirectory) {
            try manager.createDirectory(
                at: destination.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try manager.copyItem(at: source, to: destination)
            return
        }
        guard isDirectory.boolValue else { return }
        guard let children = try? manager.contentsOfDirectory(
            at: source,
            includingPropertiesForKeys: nil,
            options: []
        ) else { return }
        for child in children where child.lastPathComponent != ".DS_Store" {
            let target = destination.appendingPathComponent(child.lastPathComponent)
            var targetIsDirectory: ObjCBool = false
            let exists = manager.fileExists(atPath: target.path, isDirectory: &targetIsDirectory)
            if !exists {
                try manager.copyItem(at: child, to: target)
            } else if targetIsDirectory.boolValue {
                try copyMissingTree(from: child, to: target)
            }
        }
    }
}
