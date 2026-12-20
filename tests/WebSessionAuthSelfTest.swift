import Foundation

@MainActor
private final class MockDotRouteTransport: ChatGPTNativeRouteTransport {
    private(set) var calls: [(path: String, method: String, body: Any?)] = []
    var hasPrimaryRoom = true

    func fetch(
        id: String,
        path: String,
        method: String,
        body: Any?,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    ) {
        calls.append((path: path, method: method, body: body))
        let responseBody: [String: Any]
        switch (method, path) {
        case ("GET", "/backend-api/tbo?limit=10&include_room_preview=false"):
            var profile: [String: Any] = [
                "id": "profile-1",
                "display_name": "Dot",
                "is_primary": true,
                "scope": "private",
            ]
            if hasPrimaryRoom { profile["messaging_room_id"] = "room-1" }
            responseBody = ["items": [profile], "cursor": NSNull()]
        case ("POST", "/backend-api/tbo/profile-1/messaging-room"):
            responseBody = ["id": "profile-1", "messaging_room_id": "room-1"]
        case ("GET", "/backend-api/messaging/rooms/room-1"):
            responseBody = [
                "members": [
                    ["account_user_id": "viewer-1"],
                    ["account_user_id": "dot-1", "aeon_id": "dot"],
                ],
            ]
        case ("GET", "/backend-api/messaging/rooms/room-1/messages?limit=40"):
            responseBody = [
                "items": [
                    [
                        "id": "message-1",
                        "account_user_id": "viewer-1",
                        "content": ["text": "你好 Dot"],
                        "created_at": "2026-12-20T10:00:00Z",
                    ],
                    [
                        "id": "message-2",
                        "raw_messages": [
                            [
                                "author": ["role": "assistant"],
                                "channel": "final",
                                "recipient": "all",
                                "content": ["content_type": "multimodal_text", "parts": ["你好，", "我可以帮你。"]],
                            ],
                        ],
                        "created_at": "2026-12-20T10:00:01Z",
                    ],
                    [
                        "id": "message-deleted",
                        "account_user_id": "viewer-1",
                        "content": ["text": "应被忽略"],
                        "deleted_at": "2026-12-20T10:00:02Z",
                    ],
                ],
            ]
        default:
            responseBody = [:]
        }
        var envelope: [String: Any] = ["status": 200]
        if !responseBody.isEmpty { envelope["body"] = responseBody }
        completion(.success(envelope))
    }
}

@MainActor
private final class MockEmptyDotRouteTransport: ChatGPTNativeRouteTransport {
    func fetch(
        id: String,
        path: String,
        method: String,
        body: Any?,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    ) {
        precondition(path == "/backend-api/tbo?limit=10&include_room_preview=false")
        completion(.success(["status": 200, "body": ["items": [], "cursor": NSNull()]]))
    }
}

@main
@MainActor
struct WebSessionAuthSelfTest {
    static func main() {
        // Dynamic email-OAuth tokens omit chatgpt_account_id. They must not be
        // attached to web-session routes without an account id.
        precondition(ChatGPTNativeRouteClient.authorizationHeaders(accessToken: "", accountID: "acct-1").isEmpty)
        precondition(ChatGPTNativeRouteClient.authorizationHeaders(accessToken: "token-1", accountID: nil).isEmpty)
        precondition(ChatGPTNativeRouteClient.authorizationHeaders(accessToken: "token-1", accountID: "  ").isEmpty)

        let headers = ChatGPTNativeRouteClient.authorizationHeaders(accessToken: "token-1", accountID: "acct-1")
        precondition(headers["authorization"] == "Bearer token-1")
        precondition(headers["accountID"] == "acct-1")

        let transport = MockDotRouteTransport()
        let client = DotClient(routeClient: transport)
        var loaded: Result<DotConversationSnapshot, Error>?
        client.load { loaded = $0 }
        guard case .success(let snapshot)? = loaded else {
            fatalError("Dot web-session load failed")
        }
        precondition(snapshot.profileID == "profile-1")
        precondition(snapshot.roomID == "room-1")
        precondition(snapshot.messages.count == 2)
        precondition(snapshot.messages[0].isOwn && snapshot.messages[0].text == "你好 Dot")
        precondition(snapshot.messages[1].text == "你好，我可以帮你。")
        precondition(transport.calls.prefix(3).allSatisfy { $0.path.hasPrefix("/backend-api/") })
        precondition(transport.calls.first?.path == "/backend-api/tbo?limit=10&include_room_preview=false")

        var sent: Result<Void, Error>?
        client.send(text: "测试消息", roomID: "room-1") { sent = $0 }
        guard case .success? = sent else { fatalError("Dot web-session send failed") }
        client.markRead(roomID: "room-1")
        precondition(transport.calls.contains { $0.path == "/backend-api/messaging/rooms/room-1/messages" && $0.method == "POST" })
        precondition(transport.calls.contains { $0.path == "/backend-api/messaging/rooms/room-1/read" && $0.method == "POST" })
        if let sendCall = transport.calls.first(where: { $0.method == "POST" && $0.path == "/backend-api/messaging/rooms/room-1/messages" }),
           let body = sendCall.body as? [String: Any],
           let content = body["content"] as? [String: Any] {
            precondition(content["text"] as? String == "测试消息")
            precondition(body["idempotency_token"] as? String == body["request_id"] as? String)
        } else {
            fatalError("Dot send body missing")
        }

        // A primary Dot without a messaging room creates the room on demand.
        let roomTransport = MockDotRouteTransport()
        roomTransport.hasPrimaryRoom = false
        let roomClient = DotClient(routeClient: roomTransport)
        var roomLoaded: Result<DotConversationSnapshot, Error>?
        roomClient.load { roomLoaded = $0 }
        guard case .success(let roomSnapshot)? = roomLoaded else {
            fatalError("Dot on-demand room creation failed")
        }
        precondition(roomSnapshot.roomID == "room-1")
        precondition(roomTransport.calls.contains {
            $0.method == "POST" && $0.path == "/backend-api/tbo/profile-1/messaging-room"
        })

        // An authenticated account with no Dot is an onboarding state, not an auth error.
        let emptyClient = DotClient(routeClient: MockEmptyDotRouteTransport())
        var emptyResult: Result<DotConversationSnapshot, Error>?
        emptyClient.load { emptyResult = $0 }
        guard case .failure(let error)? = emptyResult, error is DotNotProvisionedError else {
            fatalError("Expected DotNotProvisionedError")
        }

        print("WebSessionAuthSelfTest passed=true")
    }
}
