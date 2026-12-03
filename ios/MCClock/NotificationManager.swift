import Foundation
import UserNotifications

final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    private let center = UNUserNotificationCenter.current()

    private override init() {
        super.init()
    }

    func configure() {
        center.delegate = self
        let snooze = UNNotificationAction(identifier: "snooze", title: "Snooze 10 min", options: [])
        let dismiss = UNNotificationAction(identifier: "dismiss", title: "Dismiss", options: [.destructive])
        let category = UNNotificationCategory(identifier: "alarm", actions: [snooze, dismiss], intentIdentifiers: [])
        center.setNotificationCategories([category])
    }

    func requestAuthorization() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func schedule(alarm: AlarmModel) {
        cancel(alarm: alarm, includeSnooze: false)
        guard alarm.enabled, !alarm.isSpentOneTime else { return }

        if alarm.days == 0 {
            let date = alarm.nextTriggerDate(from: alarm.createdAt)
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
            scheduleAlarmContent(alarm: alarm, identifier: "alarm-\(alarm.id)-once", components: components, repeats: false)
        } else {
            for bit in 0..<7 where (alarm.days & (1 << bit)) != 0 {
                var components = DateComponents()
                components.weekday = bit + 1
                components.hour = alarm.hour
                components.minute = alarm.minute
                scheduleAlarmContent(alarm: alarm, identifier: "alarm-\(alarm.id)-day-\(bit)", components: components, repeats: true)
            }
        }
    }

    func cancel(alarm: AlarmModel, includeSnooze: Bool = true) {
        var identifiers = ["alarm-\(alarm.id)-once"]
        identifiers += (0..<7).map { "alarm-\(alarm.id)-day-\($0)" }
        if includeSnooze { identifiers.append("snooze-\(alarm.id)") }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    func rescheduleAll(_ alarms: [AlarmModel]) {
        alarms.forEach { schedule(alarm: $0) }
    }

    func scheduleTimer(endAt: Date) {
        center.removePendingNotificationRequests(withIdentifiers: ["timer-complete"])
        let content = UNMutableNotificationContent()
        content.title = "Timer finished"
        content.body = "Your Minecraft Clock timer is done."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, endAt.timeIntervalSinceNow), repeats: false)
        center.add(UNNotificationRequest(identifier: "timer-complete", content: content, trigger: trigger))
    }

    func cancelTimer() {
        center.removePendingNotificationRequests(withIdentifiers: ["timer-complete"])
    }

    private func scheduleAlarmContent(alarm: AlarmModel, identifier: String, components: DateComponents, repeats: Bool) {
        let content = UNMutableNotificationContent()
        content.title = alarm.label.isEmpty ? "Alarm" : alarm.label
        content.body = alarm.timeText
        content.sound = .default
        content.categoryIdentifier = "alarm"
        content.userInfo = ["alarmID": alarm.id]
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: repeats)
        center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        guard response.actionIdentifier == "snooze" else { return }
        let source = response.notification.request.content
        let content = UNMutableNotificationContent()
        content.title = source.title
        content.body = "Snoozed"
        content.sound = .default
        content.categoryIdentifier = "alarm"
        content.userInfo = source.userInfo
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 600, repeats: false)
        let identifier: String
        if let alarmID = source.userInfo["alarmID"] as? NSNumber {
            identifier = "snooze-\(alarmID.int64Value)"
        } else {
            identifier = "snooze-\(UUID().uuidString)"
        }
        try? await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }
}
