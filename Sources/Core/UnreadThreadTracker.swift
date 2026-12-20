import Foundation

/// 账号内会话未读状态：与 Codex 原生客户端一致，按会话保留布尔型未读标记。
struct UnreadThreadTracker: Equatable {
    static let maximumThreadIDLength = 256
    static let maximumTrackedThreads = 10_000

    private(set) var threadIDs: Set<String> = []

    var count: Int { threadIDs.count }
    var orderedThreadIDs: [String] { threadIDs.sorted() }

    func contains(_ threadID: String) -> Bool {
        guard let normalized = Self.normalizedThreadID(threadID) else { return false }
        return threadIDs.contains(normalized)
    }

    @discardableResult
    mutating func markUnread(_ threadID: String) -> Bool {
        guard let normalized = Self.normalizedThreadID(threadID),
              threadIDs.contains(normalized) || threadIDs.count < Self.maximumTrackedThreads else {
            return false
        }
        return threadIDs.insert(normalized).inserted
    }

    @discardableResult
    mutating func markRead(_ threadID: String) -> Bool {
        guard let normalized = Self.normalizedThreadID(threadID) else { return false }
        return threadIDs.remove(normalized) != nil
    }

    @discardableResult
    mutating func clear() -> Int {
        let removed = threadIDs.count
        threadIDs.removeAll()
        return removed
    }

    mutating func replace(with storedThreadIDs: [String]) {
        var next = Set<String>()
        for threadID in storedThreadIDs {
            guard let normalized = Self.normalizedThreadID(threadID) else { continue }
            next.insert(normalized)
            if next.count >= Self.maximumTrackedThreads { break }
        }
        threadIDs = next
    }

    private static func normalizedThreadID(_ raw: String) -> String? {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty,
              value.count <= maximumThreadIDLength,
              !value.unicodeScalars.contains(where: { CharacterSet.controlCharacters.contains($0) }) else {
            return nil
        }
        return value
    }
}
