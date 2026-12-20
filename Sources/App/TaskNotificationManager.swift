import Foundation
import UserNotifications

/// 负责 macOS 任务完成通知、前台展示与点击通知后的会话跳转回调。
final class TaskNotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = TaskNotificationManager()

    var onOpenThread: ((String) -> Void)?

    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    func requestAuthorizationIfNeeded(completion: ((Bool) -> Void)? = nil) {
        center.getNotificationSettings { [weak self] settings in
            guard let self else { return }
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                DispatchQueue.main.async { completion?(true) }
            case .notDetermined:
                self.center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                    DispatchQueue.main.async { completion?(granted) }
                }
            default:
                DispatchQueue.main.async { completion?(false) }
            }
        }
    }

    func deliverTaskCompleted(
        threadID: String,
        title: String,
        body: String,
        completion: @escaping (Bool) -> Void
    ) {
        requestAuthorizationIfNeeded { [weak self] granted in
            guard let self, granted else {
                completion(false)
                return
            }
            let content = UNMutableNotificationContent()
            content.title = title
            content.subtitle = "ChatGPT Plus"
            content.body = body
            content.sound = .default
            content.threadIdentifier = threadID
            content.userInfo = ["threadID": threadID]
            let request = UNNotificationRequest(
                identifier: "task-completed-\(threadID)-\(UUID().uuidString)",
                content: content,
                trigger: nil
            )
            self.center.add(request) { error in
                DispatchQueue.main.async { completion(error == nil) }
            }
        }
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let threadID = (response.notification.request.content.userInfo["threadID"] as? String) ?? ""
        DispatchQueue.main.async { [weak self] in
            if !threadID.isEmpty {
                self?.onOpenThread?(threadID)
            }
            completionHandler()
        }
    }
}
