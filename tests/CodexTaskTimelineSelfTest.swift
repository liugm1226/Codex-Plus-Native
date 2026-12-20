import Foundation

@main
struct CodexTaskTimelineSelfTest {
    static func main() {
        let payload: [String: Any] = [
            "data": [[
                "id": "turn-1",
                "status": "completed",
                "startedAt": 1_000,
                "completedAt": 1_006,
                "durationMs": 6_000,
                "items": [
                    [
                        "id": "user-1",
                        "type": "userMessage",
                        "content": [["type": "text", "text": "inspect project"]],
                    ],
                    [
                        "id": "cmd-1",
                        "type": "commandExecution",
                        "command": "ls -la",
                        "aggregatedOutput": "README.md",
                        "status": "completed",
                        "exitCode": 0,
                    ],
                    [
                        "id": "msg-commentary",
                        "type": "agentMessage",
                        "phase": "commentary",
                        "text": "Initial inspection is complete.",
                    ],
                    [
                        "id": "msg-final",
                        "type": "agentMessage",
                        "phase": "final_answer",
                        "text": "Finished.",
                    ],
                ],
            ]],
        ]
        let parsed = CodexModelParser.parseTimelineFromTurnsResponse(payload).timeline
        let commentary = parsed.items.first(where: { ($0["id"] as? String) == "msg-commentary" })
        let finalMessage = parsed.items.first(where: { ($0["id"] as? String) == "msg-final" })

        var lowUsage = CodexTokenUsageInfo()
        lowUsage.contextTokens = 170_000
        lowUsage.modelContextWindow = 200_000
        lowUsage.remainingPercent = 20

        var highUsage = lowUsage
        highUsage.remainingPercent = 55

        var missingWindowUsage = lowUsage
        missingWindowUsage.modelContextWindow = nil

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let checks: [String: Bool] = [
            "commentaryItemRetained": commentary?["type"] as? String == "agentMessage" &&
                commentary?["phase"] as? String == "commentary" &&
                commentary?["text"] as? String == "Initial inspection is complete.",
            "finalItemRetained": finalMessage?["phase"] as? String == "final_answer" &&
                finalMessage?["text"] as? String == "Finished.",
            "turnTimingPreserved": parsed.items.allSatisfy {
                ($0["_turnDurationMs"] as? Int) == 6_000 &&
                    ($0["_turnStartedAtMs"] as? Int) == 1_000_000 &&
                    ($0["_turnCompletedAtMs"] as? Int) == 1_006_000
            },
            "autoCompactWhenLowAndIdle": CodexAutoCompactionPolicy.shouldCompact(
                usage: lowUsage,
                isRunning: false,
                isCompacting: false,
                lastAttemptAt: nil,
                now: now
            ),
            "autoCompactSkipsRunning": !CodexAutoCompactionPolicy.shouldCompact(
                usage: lowUsage,
                isRunning: true,
                isCompacting: false,
                lastAttemptAt: nil,
                now: now
            ),
            "autoCompactSkipsHealthyContext": !CodexAutoCompactionPolicy.shouldCompact(
                usage: highUsage,
                isRunning: false,
                isCompacting: false,
                lastAttemptAt: nil,
                now: now
            ),
            "autoCompactRequiresContextWindow": !CodexAutoCompactionPolicy.shouldCompact(
                usage: missingWindowUsage,
                isRunning: false,
                isCompacting: false,
                lastAttemptAt: nil,
                now: now
            ),
            "autoCompactHonorsCooldown": !CodexAutoCompactionPolicy.shouldCompact(
                usage: lowUsage,
                isRunning: false,
                isCompacting: false,
                lastAttemptAt: now.addingTimeInterval(-60),
                now: now
            ),
            "autoCompactRetriesAfterCooldown": CodexAutoCompactionPolicy.shouldCompact(
                usage: lowUsage,
                isRunning: false,
                isCompacting: false,
                lastAttemptAt: now.addingTimeInterval(-301),
                now: now
            ),
        ]
        let report: [String: Any] = [
            "passed": checks.values.allSatisfy { $0 },
            "checks": checks,
        ]
        do {
            let data = try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys])
            print(String(decoding: data, as: UTF8.self))
        } catch {
            print("CodexTaskTimelineSelfTest failed: \(error.localizedDescription)")
            exit(1)
        }
        exit(checks.values.allSatisfy { $0 } ? 0 : 1)
    }
}
