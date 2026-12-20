import Foundation

struct DotConversationSnapshot {
    let profileID: String
    let profileName: String
    let roomID: String
    let messages: [CodexDotMessage]
}

/// The ChatGPT account is authenticated, but has not created a Dot yet.
/// This is an onboarding state rather than an authentication failure.
struct DotNotProvisionedError: LocalizedError {
    var errorDescription: String? {
        "当前 ChatGPT 账号尚未创建 Dot。请先在 ChatGPT 网页版完成 Dot 开通，然后点击刷新。"
    }
}

/// Dot is a ChatGPT web capability. It must use the app-private persistent
/// WKWebsiteDataStore session rather than the email-OAuth access token,
/// because dynamic email-OAuth tokens intentionally do not carry a
/// chatgpt_account_id and are rejected by the web backend.
@MainActor
final class DotClient {
    private let routeClient: any ChatGPTNativeRouteTransport

    init() {
        self.routeClient = ChatGPTNativeRouteClient()
    }

    init(routeClient: any ChatGPTNativeRouteTransport) {
        self.routeClient = routeClient
    }

    func load(completion: @escaping (Result<DotConversationSnapshot, Error>) -> Void) {
        fetchPrimary { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let profile):
                self.resolveRoom(profile: profile) { roomResult in
                    switch roomResult {
                    case .failure(let error):
                        completion(.failure(error))
                    case .success(let roomID):
                        self.fetchRoomMembers(roomID: roomID) { result in
                            switch result {
                            case .failure(let error):
                                completion(.failure(error))
                            case .success(let members):
                                self.fetchMessages(roomID: roomID) { messageResult in
                                    switch messageResult {
                                    case .failure(let error):
                                        completion(.failure(error))
                                    case .success(let rawMessages):
                                        let messages = rawMessages.map { message -> CodexDotMessage in
                                            let isOwn = message.accountUserID != nil && message.accountUserID == members.viewer
                                            let isDot = message.accountUserID != nil && message.accountUserID == members.dotMember
                                            return CodexDotMessage(
                                                id: message.id,
                                                author: isOwn ? "你" : (isDot ? profile.displayName : "Dot"),
                                                isOwn: isOwn,
                                                text: message.text,
                                                createdAt: message.createdAt
                                            )
                                        }
                                        completion(.success(DotConversationSnapshot(
                                            profileID: profile.id,
                                            profileName: profile.displayName,
                                            roomID: roomID,
                                            messages: messages
                                        )))
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    func send(
        text: String,
        roomID: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        let requestID = UUID().uuidString.lowercased()
        let body: [String: Any] = [
            "content": ["text": text, "attachments": []],
            "request_id": requestID,
            "idempotency_token": requestID,
            "timezone_offset_min": -TimeZone.current.secondsFromGMT() / 60,
        ]
        performVoid(
            path: "/backend-api/messaging/rooms/\(roomID)/messages",
            method: "POST",
            body: body,
            completion: completion
        )
    }

    func markRead(roomID: String) {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        performVoid(
            path: "/backend-api/messaging/rooms/\(roomID)/read",
            method: "POST",
            body: ["last_read_at": formatter.string(from: Date())],
            completion: { _ in }
        )
    }

    private struct Profile {
        let id: String
        let displayName: String
        let roomID: String?
        let isShared: Bool
    }

    private struct RawMessage {
        let id: String
        let accountUserID: String?
        let text: String
        let createdAt: String
    }

    private func fetchPrimary(completion: @escaping (Result<Profile, Error>) -> Void) {
        // Current ChatGPT web loads the primary Dot through the list endpoint
        // (`GET /tbo`). `/tbo/primary` only supports PUT/DELETE.
        performJSON(path: "/backend-api/tbo?limit=10&include_room_preview=false") { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let object):
                let items = object["items"] as? [[String: Any]] ?? []
                guard let profile = items.first(where: { ($0["is_primary"] as? Bool) == true }) ?? items.first,
                      let id = profile["id"] as? String, !id.isEmpty else {
                    completion(.failure(DotNotProvisionedError()))
                    return
                }
                completion(.success(Profile(
                    id: id,
                    displayName: (profile["display_name"] as? String) ?? "Dot",
                    roomID: profile["messaging_room_id"] as? String,
                    isShared: (profile["scope"] as? String) == "shared"
                )))
            }
        }
    }

    private func resolveRoom(profile: Profile, completion: @escaping (Result<String, Error>) -> Void) {
        if !profile.isShared, let roomID = profile.roomID, !roomID.isEmpty {
            completion(.success(roomID))
            return
        }
        if profile.isShared {
            // Shared Dots resolve their direct-message room by Dot id.
            performJSON(
                path: "/backend-api/messaging/dots/\(profile.id)/dm",
                method: "POST",
                body: nil
            ) { result in
                switch result {
                case .failure(let error):
                    completion(.failure(error))
                case .success(let object):
                    guard let roomID = object["id"] as? String, !roomID.isEmpty else {
                        completion(.failure(SIWCError("Dot 会话没有返回消息房间")))
                        return
                    }
                    completion(.success(roomID))
                }
            }
            return
        }
        // Current web creates the primary Dot's messaging room on demand.
        performJSON(
            path: "/backend-api/tbo/\(profile.id)/messaging-room",
            method: "POST",
            body: nil
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let object):
                guard let roomID = object["messaging_room_id"] as? String, !roomID.isEmpty else {
                    completion(.failure(SIWCError("Dot 会话没有返回消息房间")))
                    return
                }
                completion(.success(roomID))
            }
        }
    }

    private func fetchRoomMembers(
        roomID: String,
        completion: @escaping (Result<(viewer: String?, dotMember: String?), Error>) -> Void
    ) {
        performJSON(path: "/backend-api/messaging/rooms/\(roomID)") { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let object):
                let members = object["members"] as? [[String: Any]] ?? []
                let viewer = members.first(where: { ($0["aeon_id"] as? String) == nil })?["account_user_id"] as? String
                let dotMember = members.first(where: { $0["aeon_id"] as? String != nil })?["account_user_id"] as? String
                completion(.success((viewer, dotMember)))
            }
        }
    }

    private func fetchMessages(
        roomID: String,
        completion: @escaping (Result<[RawMessage], Error>) -> Void
    ) {
        performJSON(path: "/backend-api/messaging/rooms/\(roomID)/messages?limit=40") { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let object):
                let items = object["items"] as? [[String: Any]] ?? []
                let messages = items.compactMap(Self.parseMessage)
                    .sorted { $0.createdAt < $1.createdAt }
                completion(.success(messages))
            }
        }
    }

    private static func parseMessage(_ item: [String: Any]) -> RawMessage? {
        if let deleted = item["deleted_at"], !(deleted is NSNull) { return nil }
        guard let id = item["id"] as? String, !id.isEmpty else { return nil }

        let accountUserID = item["account_user_id"] as? String
        let text: String?
        if accountUserID != nil {
            text = userMessageText(item["content"])
        } else if let rawMessages = item["raw_messages"] as? [[String: Any]] {
            let visibleAssistantTexts = rawMessages.compactMap { raw -> String? in
                guard let author = raw["author"] as? [String: Any],
                      (author["role"] as? String) == "assistant" else { return nil }
                if let channel = raw["channel"] as? String, channel != "final" { return nil }
                if let recipient = raw["recipient"] as? String, recipient != "all" { return nil }
                return contentText(raw["content"])
            }
            text = visibleAssistantTexts.isEmpty ? nil : visibleAssistantTexts.joined(separator: "\n\n")
        } else {
            text = contentText(item["content"]) ?? (item["preview"] as? String)
        }
        guard let text, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        return RawMessage(
            id: id,
            accountUserID: accountUserID,
            text: text,
            createdAt: (item["created_at"] as? String) ?? ""
        )
    }

    private static func userMessageText(_ content: Any?) -> String? {
        if let object = content as? [String: Any],
           let elicitation = object["elicitation"] as? [String: Any],
           let params = elicitation["params"] as? [String: Any],
           let message = params["message"] as? String,
           !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return message
        }
        return contentText(content)
    }

    private static func contentText(_ content: Any?) -> String? {
        if let text = content as? String { return text }
        guard let object = content as? [String: Any] else { return nil }
        if let text = object["text"] as? String { return text }
        if let parts = object["parts"] as? [Any] {
            let joined = parts.compactMap { $0 as? String }.joined()
            if !joined.isEmpty { return joined }
        }
        return nil
    }

    private func performJSON(
        path: String,
        method: String = "GET",
        body: Any? = nil,
        completion: @escaping (Result<[String: Any], Error>) -> Void
    ) {
        routeClient.fetch(
            id: "dot-\(UUID().uuidString.lowercased())",
            path: path,
            method: method,
            body: body
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let envelope):
                let status = (envelope["status"] as? Int) ?? 0
                guard (200...299).contains(status) else {
                    completion(.failure(SIWCError("Dot 服务请求失败（HTTP \(status)）")))
                    return
                }
                guard let object = envelope["body"] as? [String: Any] else {
                    completion(.failure(SIWCError("Dot 响应格式无效")))
                    return
                }
                completion(.success(object))
            }
        }
    }

    private func performVoid(
        path: String,
        method: String,
        body: Any?,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        routeClient.fetch(
            id: "dot-\(UUID().uuidString.lowercased())",
            path: path,
            method: method,
            body: body
        ) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let envelope):
                let status = (envelope["status"] as? Int) ?? 0
                if (200...299).contains(status) {
                    completion(.success(()))
                } else {
                    completion(.failure(SIWCError("Dot 服务请求失败（HTTP \(status)）")))
                }
            }
        }
    }
}
