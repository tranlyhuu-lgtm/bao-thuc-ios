import Foundation
import UserNotifications

final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    func configure() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.setNotificationCategories([UNNotificationCategory(identifier: "ALARM", actions: [], intentIdentifiers: [])])
    }

    func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func schedule(_ alarm: Alarm) async throws {
        cancel(_ alarm)
        let content = UNMutableNotificationContent()
        content.title = alarm.label.isEmpty ? "Báo thức" : alarm.label
        content.body = "Đã đến giờ báo thức"
        content.categoryIdentifier = "ALARM"
        content.sound = sound(for: alarm.soundFile)

        var components = DateComponents()
        components.hour = alarm.hour
        components.minute = alarm.minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: alarm.repeatsDaily)
        let request = UNNotificationRequest(identifier: alarm.id.uuidString, content: content, trigger: trigger)
        try await UNUserNotificationCenter.current().add(request)
    }

    func cancel(_ alarm: Alarm) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [alarm.id.uuidString])
    }

    private func sound(for fileName: String) -> UNNotificationSound {
        guard fileName != "default", SoundLibrary.builtIn.contains(where: { $0.id == fileName }) else { return .default }
        return UNNotificationSound(named: UNNotificationSoundName(rawValue: fileName))
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
