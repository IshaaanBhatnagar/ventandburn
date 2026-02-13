import Foundation
import UserNotifications
import UIKit

/// Manages notifications and app badge for missed reminders
class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()

    @Published var missedRemindersCount: Int = 0 {
        didSet {
            updateBadge()
        }
    }

    private let notificationCenter = UNUserNotificationCenter.current()
    private let defaults = UserDefaults.standard

    // Keys for UserDefaults
    private let lastVentDateKey = "lastVentDate"
    private let reminderTimeKey = "reminderTime"
    private let remindersEnabledKey = "remindersEnabled"
    private let missedCountKey = "missedRemindersCount"

    override init() {
        super.init()
        notificationCenter.delegate = self
        loadMissedCount()
        checkForMissedReminders()
    }

    // MARK: - Permission

    func requestPermission(completion: @escaping (Bool) -> Void) {
        notificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }

    // MARK: - Badge Management

    private func updateBadge() {
        DispatchQueue.main.async {
            UNUserNotificationCenter.current().setBadgeCount(self.missedRemindersCount)
        }
        defaults.set(missedRemindersCount, forKey: missedCountKey)
    }

    func clearBadge() {
        missedRemindersCount = 0
    }

    private func loadMissedCount() {
        missedRemindersCount = defaults.integer(forKey: missedCountKey)
    }

    // MARK: - Reminder Tracking

    /// Call this when user completes a vent session
    func recordVentSession() {
        defaults.set(Date(), forKey: lastVentDateKey)
        clearBadge()
    }

    /// Check if user missed their daily reminder
    func checkForMissedReminders() {
        guard defaults.bool(forKey: remindersEnabledKey) else { return }

        let calendar = Calendar.current
        let now = Date()

        // Get last vent date
        if let lastVent = defaults.object(forKey: lastVentDateKey) as? Date {
            // Count days since last vent (excluding today)
            let daysSinceVent = calendar.dateComponents([.day], from: lastVent, to: now).day ?? 0

            if daysSinceVent > 0 {
                // User missed venting for daysSinceVent days
                missedRemindersCount = daysSinceVent
            }
        }
    }

    // MARK: - Daily Reminder Scheduling

    func scheduleDailyReminder(at hour: Int, minute: Int) {
        // Remove existing reminders
        notificationCenter.removePendingNotificationRequests(withIdentifiers: ["dailyVentReminder"])

        // Create content
        let content = UNMutableNotificationContent()
        content.title = "Time to Vent"
        content.body = "Take a moment to release what's on your mind. Your thoughts deserve to be heard."
        content.sound = .default
        content.badge = NSNumber(value: missedRemindersCount + 1)

        // Create trigger for daily at specified time
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)

        // Create request
        let request = UNNotificationRequest(
            identifier: "dailyVentReminder",
            content: content,
            trigger: trigger
        )

        notificationCenter.add(request) { error in
            if let error = error {
                print("Error scheduling reminder: \(error)")
            }
        }

        // Save settings
        defaults.set(true, forKey: remindersEnabledKey)
        defaults.set(hour * 60 + minute, forKey: reminderTimeKey)
    }

    func cancelDailyReminder() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: ["dailyVentReminder"])
        defaults.set(false, forKey: remindersEnabledKey)
    }

    var isReminderEnabled: Bool {
        defaults.bool(forKey: remindersEnabledKey)
    }

    var reminderTime: (hour: Int, minute: Int)? {
        guard isReminderEnabled else { return nil }
        let totalMinutes = defaults.integer(forKey: reminderTimeKey)
        return (totalMinutes / 60, totalMinutes % 60)
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationManager: UNUserNotificationCenterDelegate {
    // Handle notification when app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }

    // Handle notification tap
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // User tapped notification - increment missed count if they didn't vent
        checkForMissedReminders()
        completionHandler()
    }
}
