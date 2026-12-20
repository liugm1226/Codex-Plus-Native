import Foundation

struct DotConversationSnapshot {
    let profileID: String
    let profileName: String
    let roomID: String
    let messages: [CodexDotMessage]
}

final class DotClient {
    private let baseURL = URL(string: "https://chatgpt.com/backend-api")!
    private let session: URLSession

    init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpShouldSetCookies = false
        configuration.httpCookieStorage = nil
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 30
        session = URLSession(configuration: configuration)
    }

    func load(
        accessToken: String,
        accountID: String,
        completion: @escaping (Result<DotConversationSnapshot, Error>) -> Void
    ) {
        fetchPrimary(accessToken: accessToken, accountID: accountID) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let profile):
                self.resolveRoom(profile: profile, accessToken: accessToken, accountID: accountID) { roomResult in
                    switch roomResult {
                    case .failure(let error):
                        completion(.failure(error))
                    case .success(let roomID):
                        self.fetchRoomMembers(roomID: roomID, accessToken: accessToken, accountID: accountID) { result in
                            switch result {
                            case .failure(let error):
                                completion(.failure(error))
                            case .success(let members):
                                self.fetchMessages(roomID: roomID, accessToken: accessToken, accountID: accountID) { messageResult in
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
        accessToken: String,
        accountID: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        let requestID = UUID().uuidString.lowercased()
        let body: [String: Any] = [
            "content": ["text": text, "attachments": []],
            "request_id": requestID,
            "idempotency_token": requestID,
        ]
        var request = authenticatedRequest(
            path: "/messaging/rooms/\(roomID)/messages",
            method: "POST",
            accessToken: accessToken,
            accountID: accountID
        )
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        perform(request, expected: 200...299, completion: completion)
    }

    func markRead(roomID: String, accessToken: String, accountID: String) {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let body: [String: Any] = ["last_read_at": formatter.string(from: Date())]
        var request = authenticatedRequest(
            path: "/messaging/rooms/\(roomID)/read",
            method: "POST",
            accessToken: accessToken,
            accountID: accountID
        )
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        session.dataTask(with: request) { _, _, _ in }.resume()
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

    private func fetchPrimary(
        accessToken: String,
        accountID: String,
        completion: @escaping (Result<Profile, Error>) -> Void
    ) {
        let request = authenticatedRequest(path: "/tbo/primary", method: "GET", accessToken: accessToken, accountID: accountID)
        performJSON(request) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let object):
                guard let profile = object["profile"] as? [String: Any],
                      let id = profile["id"] as? String, !id.isEmpty else {
                    completion(.failure(SIWCError("当前 ChatGPT 账号没有可用的 Dot 会话")))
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

    private func resolveRoom(
        profile: Profile,
        accessToken: String,
        accountID: String,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        if !profile.isShared, let roomID = profile.roomID, !roomID.isEmpty {
            completion(.success(roomID))
            return
        }
        let request = authenticatedRequest(
            path: "/messaging/dots/\(profile.id)/dm",
            method: "POST",
            accessToken: accessToken,
            accountID: accountID
        )
        performJSON(request) { result in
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
    }

    private func fetchRoomMembers(
        roomID: String,
        accessToken: String,
        accountID: String,
        completion: @escaping (Result<(viewer: String?, dotMember: String?), Error>) -> Void
    ) {
        let request = authenticatedRequest(
            path: "/messaging/rooms/\(roomID)",
            method: "GET",
            accessToken: accessToken,
            accountID: accountID
        )
        performJSON(request) { result in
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
        accessToken: String,
        accountID: String,
        completion: @escaping (Result<[RawMessage], Error>) -> Void
    ) {
        let request = authenticatedRequest(
            path: "/messaging/rooms/\(roomID)/messages?limit=40",
            method: "GET",
            accessToken: accessToken,
            accountID: accountID
        )
        performJSON(request) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let object):
                let items = object["items"] as? [[String: Any]] ?? []
                let messages = items.compactMap { item -> RawMessage? in
                    if item["deleted_at"] != nil, !(item["deleted_at"] is NSNull) { return nil }
                    guard let id = item["id"] as? String,
                          let content = item["content"] as? [String: Any],
                          let text = content["text"] as? String, !text.isEmpty else { return nil }
                    return RawMessage(
                        id: id,
                        accountUserID: item["account_user_id"] as? String,
                        text: text,
                        createdAt: (item["created_at"] as? String) ?? ""
                    )
                }
                .sorted { $0.createdAt < $1.createdAt }
                completion(.success(messages))
            }
        }
    }

    private func authenticatedRequest(
        path: String,
        method: String,
        accessToken: String,
        accountID: String
    ) -> URLRequest {
        let pieces = path.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
        let relativePath = pieces.first.map(String.init) ?? path
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)!
        components.path = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            + "/"
            + relativePath.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        if pieces.count > 1 {
            components.percentEncodedQuery = String(pieces[1])
        }
        let url = components.url!
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue(accountID, forHTTPHeaderField: "chatgpt-account-id")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("ChatGPT Plus Native", forHTTPHeaderField: "User-Agent")
        return request
    }

    private func performJSON(_ request: URLRequest, completion: @escaping (Result<[String: Any], Error>) -> Void) {
        let task = session.dataTask(with: request) { data, response, error in
            let finish: (Result<[String: Any], Error>) -> Void = { result in
                DispatchQueue.main.async { completion(result) }
            }
            if let error {
                finish(.failure(SIWCError("Dot 网络请求失败：\(error.localizedDescription)")))
                return
            }
            guard let http = response as? HTTPURLResponse else {
                finish(.failure(SIWCError("Dot 返回了无效的 HTTP 响应")))
                return
            }
            guard (200...299).contains(http.statusCode) else {
                finish(.failure(SIWCError("Dot 服务请求失败（HTTP \(http.statusCode)）")))
                return
            }
            guard let data, let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                finish(.failure(SIWCError("Dot 响应格式无效")))
                return
            }
            finish(.success(object))
        }
        task.resume()
    }

    private func perform(_ request: URLRequest, expected: ClosedRange<Int>, completion: @escaping (Result<Void, Error>) -> Void) {
        let task = session.dataTask(with: request) { _, response, error in
            let result: Result<Void, Error>
            if let error {
                result = .failure(SIWCError("Dot 发送失败：\(error.localizedDescription)"))
            } else if let http = response as? HTTPURLResponse, expected.contains(http.statusCode) {
                result = .success(())
            } else {
                let status = (response as? HTTPURLResponse)?.statusCode ?? -1
                result = .failure(SIWCError("Dot 发送失败（HTTP \(status)）"))
            }
            DispatchQueue.main.async { completion(result) }
        }
        task.resume()
    }
}
