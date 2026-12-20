import Foundation

@main
struct UnreadThreadTrackerSelfTest {
    static func main() {
        var tracker = UnreadThreadTracker()
        precondition(tracker.count == 0)
        precondition(tracker.markUnread("thread-a"))
        precondition(!tracker.markUnread("thread-a"))
        precondition(tracker.markUnread(" thread-b \n"))
        precondition(tracker.contains("thread-b"))
        precondition(tracker.orderedThreadIDs == ["thread-a", "thread-b"])
        precondition(tracker.count == 2)

        precondition(!tracker.markUnread(""))
        precondition(!tracker.markUnread(String(repeating: "x", count: 257)))
        precondition(!tracker.markUnread("bad\u{0007}thread"))

        precondition(tracker.markRead("thread-a"))
        precondition(!tracker.markRead("thread-a"))
        precondition(tracker.count == 1)

        var duplicateSource = [String]()
        duplicateSource.append("same")
        duplicateSource.append("same")
        duplicateSource.append("")
        duplicateSource.append(String(repeating: "y", count: 300))
        tracker.replace(with: duplicateSource)
        precondition(tracker.orderedThreadIDs == ["same"])

        tracker.markUnread("thread-c")
        precondition(tracker.clear() == 2)
        precondition(tracker.count == 0)
        print("UnreadThreadTrackerSelfTest passed=true")
    }
}
