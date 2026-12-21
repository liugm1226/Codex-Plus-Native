import Foundation

@main
struct CCSwitchUIAutomationSelfTest {
    static func main() {
        let elements: [[String: Any]] = [
            ["role": "AXButton", "label": "Codex", "element_token": "s1:app"],
            ["role": "AXHeading", "label": "DeepSeek", "element_token": "s1:deepseek"],
            ["role": "AXButton", "label": "使用中", "enabled": false],
            ["role": "AXHeading", "label": "ModelGo", "element_token": "s1:modelgo"],
            ["role": "AXButton", "label": "编辑", "enabled": true],
            ["role": "AXButton", "label": "启用", "enabled": true, "element_token": "s1:enable-modelgo"],
            ["role": "AXHeading", "label": "ChatGPT Plus OAuth", "element_token": "s1:oauth"],
            ["role": "AXButton", "label": "启用", "enabled": true, "element_token": "s1:enable-oauth"],
        ]
        let duplicateElements: [[String: Any]] = [
            ["role": "AXHeading", "label": "DeepSeek"],
            ["role": "AXButton", "label": "启用", "enabled": true, "element_token": "s2:one"],
            ["role": "AXHeading", "label": " DeepSeek "],
            ["role": "AXButton", "label": "启用", "enabled": true, "element_token": "s2:two"],
        ]

        let deepSeek = try! CCSwitchUIAutomation.providerAction(in: elements, providerName: "DeepSeek")
        let modelGo = try! CCSwitchUIAutomation.providerAction(in: elements, providerName: "ModelGo")
        let duplicate = try! CCSwitchUIAutomation.providerAction(in: duplicateElements, providerName: "DeepSeek")
        let missing = try! CCSwitchUIAutomation.providerAction(in: elements, providerName: "Not Found")

        let checks: [String: Bool] = [
            "findsAppButton": CCSwitchUIAutomation.buttonToken(in: elements, label: "codex") == "s1:app",
            "recognizesCurrentProvider": deepSeek == .alreadyCurrent,
            "findsTargetProviderEnableButton": modelGo == .enable("s1:enable-modelgo"),
            "matchesProviderNameIgnoringWhitespaceAndCase": (try! CCSwitchUIAutomation.providerAction(in: elements, providerName: "  modelgo ")) == .enable("s1:enable-modelgo"),
            "rejectsDuplicateProviderNames": duplicate == .ambiguous,
            "returnsNoneForMissingProvider": missing == .none,
        ]
        let passed = checks.values.allSatisfy { $0 }
        let data = try! JSONSerialization.data(withJSONObject: ["passed": passed, "checks": checks], options: [.prettyPrinted, .sortedKeys])
        print(String(data: data, encoding: .utf8)!)
        if !passed { exit(1) }
    }
}
