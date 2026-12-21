import Foundation

@main
struct OAuthBridgeSwitchPersistenceSelfTest {
    static func main() {
        let target = "deepseek-target"
        let old = "chatgpt-plus-oauth"
        let checks: [String: Bool] = [
            "persistedDatabaseAndSettingsWithRunningProxy": OAuthBridgeManager.ccSwitchSelectionIsPersisted(
                databaseCurrentProviderID: target,
                settingsCurrentProviderID: target,
                targetProviderID: target,
                proxyRunning: true
            ),
            "persistedNonProxySelection": OAuthBridgeManager.ccSwitchSelectionIsPersisted(
                databaseCurrentProviderID: target,
                settingsCurrentProviderID: target,
                targetProviderID: target,
                proxyRunning: nil
            ),
            "rejectsStaleDatabase": !OAuthBridgeManager.ccSwitchSelectionIsPersisted(
                databaseCurrentProviderID: old,
                settingsCurrentProviderID: target,
                targetProviderID: target,
                proxyRunning: true
            ),
            "rejectsStaleSettings": !OAuthBridgeManager.ccSwitchSelectionIsPersisted(
                databaseCurrentProviderID: target,
                settingsCurrentProviderID: old,
                targetProviderID: target,
                proxyRunning: true
            ),
            "rejectsUnavailableProxy": !OAuthBridgeManager.ccSwitchSelectionIsPersisted(
                databaseCurrentProviderID: target,
                settingsCurrentProviderID: target,
                targetProviderID: target,
                proxyRunning: false
            ),
            "rejectsMissingPersistence": !OAuthBridgeManager.ccSwitchSelectionIsPersisted(
                databaseCurrentProviderID: nil,
                settingsCurrentProviderID: nil,
                targetProviderID: target,
                proxyRunning: nil
            ),
        ]
        let passed = checks.values.allSatisfy { $0 }
        let data = try! JSONSerialization.data(withJSONObject: ["passed": passed, "checks": checks], options: [.prettyPrinted, .sortedKeys])
        print(String(data: data, encoding: .utf8)!)
        if !passed { exit(1) }
    }
}
