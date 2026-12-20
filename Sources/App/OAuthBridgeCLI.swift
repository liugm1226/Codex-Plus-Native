import Foundation

enum OAuthBridgeCLI {
    static func runSnapshot() {
        let manager = OAuthBridgeManager()
        manager.refreshAll()
        let deadline = Date().addingTimeInterval(15)
        while Date() < deadline && !manager.snapshot.loaded {
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
        guard manager.snapshot.loaded,
              let data = try? JSONSerialization.data(
                  withJSONObject: manager.snapshotDictionary,
                  options: [.prettyPrinted, .sortedKeys]
              ) else {
            fputs("ChatGPT Plus OAuth bridge snapshot unavailable\n", stderr)
            exit(2)
        }
        FileHandle.standardOutput.write(data)
        FileHandle.standardOutput.write(Data([0x0A]))
        exit(0)
    }

    static func run(arguments: [String] = CommandLine.arguments) {
        let forceRefresh = arguments.contains("--force-refresh")
        let manager = SIWCAuthManager()
        var result: Result<SIWCConnection, Error>?

        manager.bridgeSession(forceRefresh: forceRefresh) { value in
            result = value
        }

        let deadline = Date().addingTimeInterval(30)
        while result == nil && Date() < deadline {
            RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.05))
        }

        guard let result else {
            fputs("ChatGPT Plus OAuth bridge timed out\n", stderr)
            exit(2)
        }

        switch result {
        case .failure(let error):
            fputs("ChatGPT Plus OAuth unavailable: \(error.localizedDescription)\n", stderr)
            exit(2)
        case .success(let connection):
            var payload: [String: Any] = [
                "accessToken": connection.accessToken,
                "expiresAt": connection.expiresAt.timeIntervalSince1970,
                "scopes": connection.scopes,
                "email": connection.email ?? "",
                "name": connection.name ?? "",
                "planType": connection.chatgptPlanType ?? "",
            ]
            if let accountID = connection.chatgptAccountId, !accountID.isEmpty {
                payload["chatgptAccountId"] = accountID
            }
            guard let data = try? JSONSerialization.data(withJSONObject: payload, options: []) else {
                fputs("ChatGPT Plus OAuth bridge serialization failed\n", stderr)
                exit(2)
            }
            FileHandle.standardOutput.write(data)
            FileHandle.standardOutput.write(Data([0x0A]))
            exit(0)
        }
    }
}
