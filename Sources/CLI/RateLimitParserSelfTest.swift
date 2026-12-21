import Foundation

@main
struct RateLimitParserSelfTest {
    static func main() throws {
        let json = """
        {
          "rateLimits": {
            "limitId": "codex",
            "planType": "plus",
            "primary": { "usedPercent": 4, "windowDurationMins": 300, "resetsAt": 1797700000 },
            "secondary": { "usedPercent": 1, "windowDurationMins": 10080, "resetsAt": 1798200000 },
            "credits": { "balance": "0", "hasCredits": false, "unlimited": false }
          },
          "rateLimitResetCredits": { "availableCount": 0 }
        }
        """
        let object = try JSONSerialization.jsonObject(with: Data(json.utf8))
        let parsed = CodexRateLimitParser.parseWeekly(object)
        precondition(parsed.available)
        precondition(parsed.primaryWindow?.usedPercent == 4)
        precondition(parsed.primaryWindow?.windowDurationMins == 300)
        precondition(parsed.secondaryWindow?.usedPercent == 1)
        precondition(parsed.secondaryWindow?.windowDurationMins == 10_080)
        precondition(parsed.remainingPercent == 99)
        precondition(parsed.creditsBalance == "0")
        precondition(parsed.resetCreditsAvailableCount == 0)

        let whamJSON = """
        {
          "account_id": "acct-test",
          "user_id": "user-test",
          "plan_type": "plus",
          "rate_limit": {
            "allowed": true,
            "limit_reached": false,
            "primary_window": {
              "used_percent": 39,
              "limit_window_seconds": 18000,
              "reset_after_seconds": 3600,
              "reset_at": 1797700000
            },
            "secondary_window": {
              "used_percent": 6,
              "limit_window_seconds": 604800,
              "reset_after_seconds": 86400,
              "reset_at": 1798200000
            }
          },
          "credits": { "balance": 0, "has_credits": false, "unlimited": false }
        }
        """
        let whamObject = try JSONSerialization.jsonObject(with: Data(whamJSON.utf8))
        let wham = CodexRateLimitParser.parseWeekly(whamObject)
        precondition(wham.available)
        precondition(wham.planType == "plus")
        precondition(wham.primaryWindow?.usedPercent == 39)
        precondition(wham.primaryWindow?.windowDurationMins == 300)
        precondition(wham.secondaryWindow?.usedPercent == 6)
        precondition(wham.secondaryWindow?.windowDurationMins == 10_080)
        precondition(wham.remainingPercent == 94)
        precondition(wham.creditsBalance == "0")

        let now = Date().timeIntervalSince1970
        var exhausted = WeeklyRateLimitInfo.unknown
        exhausted.available = true
        exhausted.primaryWindow = CodexRateLimitWindowInfo(usedPercent: 100, windowDurationMins: 300, resetsAt: Int(now + 3600))
        exhausted.secondaryWindow = CodexRateLimitWindowInfo(usedPercent: 20, windowDurationMins: 10_080, resetsAt: Int(now + 86_400))
        let resetDelay = exhausted.nextRecoveryRefreshDelay(now: now)
        precondition(resetDelay != nil && resetDelay! >= 3595 && resetDelay! <= 3610)

        var unknownReset = WeeklyRateLimitInfo.unknown
        unknownReset.available = true
        unknownReset.primaryWindow = CodexRateLimitWindowInfo(usedPercent: 100, windowDurationMins: 300, resetsAt: nil)
        precondition(unknownReset.nextRecoveryRefreshDelay(now: now) == 30)

        var healthy = WeeklyRateLimitInfo.unknown
        healthy.available = true
        healthy.primaryWindow = CodexRateLimitWindowInfo(usedPercent: 25, windowDurationMins: 300, resetsAt: Int(now + 120))
        let healthyDelay = healthy.nextRecoveryRefreshDelay(now: now)
        precondition(healthyDelay != nil && healthyDelay! >= 115 && healthyDelay! <= 130)
        print("RateLimitParserSelfTest: PASS")
    }
}
