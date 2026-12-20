import Foundation

@main
struct AccountStoreSelfTest {
    static func connection(subject: String, email: String, token: String) -> SIWCConnection {
        SIWCConnection(
            email: email,
            name: email.split(separator: "@").first.map(String.init),
            subject: subject,
            clientId: "dynamic_agent_client_test",
            hostId: "host-test",
            idToken: "id-\(token)",
            accessToken: "access-\(token)",
            refreshToken: "refresh-\(token)",
            tokenType: "Bearer",
            expiresAt: Date().addingTimeInterval(3600),
            earliestRefreshAt: nil,
            scopes: ["openid", "email"],
            savedAt: Date(),
            chatgptAccountId: "workspace-\(subject)",
            chatgptPlanType: "plus",
            accountLookupStatus: nil
        )
    }

    static func main() throws {
        let first = connection(subject: "subject-a", email: "a@example.com", token: "a")
        let second = connection(subject: "subject-b", email: "b@example.com", token: "b")

        var store = SIWCCredentialStore(activeAccountKey: first.accountKey, accounts: [first])
        store.upsert(second, activate: false)
        precondition(store.activeConnection?.accountKey == first.accountKey)
        precondition(store.accounts.count == 2)
        precondition(store.summaries.filter(\.isActive).map(\.id) == [first.accountKey])

        store.upsert(second, activate: true)
        precondition(store.activeConnection?.accountKey == second.accountKey)
        precondition(store.accounts.first?.accountKey == first.accountKey)

        let encoded = try JSONEncoder().encode(store)
        let decoded = try JSONDecoder().decode(SIWCCredentialStore.self, from: encoded)
        precondition(decoded.activeAccountKey == second.accountKey)
        precondition(decoded.accounts.count == 2)

        let legacy = try JSONEncoder().encode(first)
        let legacyConnection = try JSONDecoder().decode(SIWCConnection.self, from: legacy)
        precondition(legacyConnection.accountKey == first.accountKey)

        print("passed=true accounts=\(decoded.accounts.count) active=\(decoded.activeAccountKey == second.accountKey)")
    }
}
