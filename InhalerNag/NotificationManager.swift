import Foundation
import UserNotifications

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if !granted {
                    print("Notifications not allowed. Please enable in Settings.")
                }
            }
        }
    }
    
    func scheduleInhalerReminders(for schedule: InhalerSchedule) {
        for (idx, comp) in schedule.times.enumerated() {
            // Validate the time components before scheduling
            guard let hour = comp.hour, let minute = comp.minute,
                  hour >= 0, hour <= 23, minute >= 0, minute <= 59 else {
                print("⚠️ Skipping invalid time component for \(schedule.name): \(comp)")
                continue
            }
            
            let content = UNMutableNotificationContent()
            content.title = "Take your inhaler: \(schedule.name)"
            content.body = "Dosage: \(schedule.dosage)"
            content.sound = .default
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: comp, repeats: true)
            let request = UNNotificationRequest(identifier: "\(schedule.id)-\(idx)", content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("🔴 Failed to schedule notification for \(schedule.name): \(error)")
                } else {
                    print("✅ Scheduled notification for \(schedule.name) at \(hour):\(String(format: "%02d", minute))")
                }
            }
        }
    }
    
    func removeInhalerReminders(for schedule: InhalerSchedule) {
        let identifiers = schedule.times.indices.map { "\(schedule.id)-\($0)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    // Foreground notification support (banner, sound, etc)
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
}
