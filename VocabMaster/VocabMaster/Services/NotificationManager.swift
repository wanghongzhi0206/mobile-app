//
//  NotificationManager.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import Foundation
import UserNotifications

class NotificationManager: ObservableObject {
    @Published var hasPermission = false

    func requestPermission() async {
        do {
            try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            await checkPermission()
        } catch {
            print("Failed to request notification permission: \(error)")
        }
    }

    func checkPermission() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        await MainActor.run {
            hasPermission = settings.authorizationStatus == .authorized
        }
    }

    func scheduleDailyReminder(at hour: Int, minute: Int) async {
        guard hasPermission else { return }

        let content = UNMutableNotificationContent()
        content.title = "Time to Learn Words!"
        content.body = "Let's review some words to boost your vocabulary!"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "daily-reminder", content: content, trigger: trigger)

        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            print("Failed to schedule notification: \(error)")
        }
    }

    func scheduleReviewReminder(for wordCount: Int, in hours: Int) async {
        guard hasPermission else { return }

        let content = UNMutableNotificationContent()
        content.title = "Review Time!"
        content.body = "You have \(wordCount) word\(wordCount == 1 ? "" : "s") due for review."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(hours * 3600), repeats: false)
        let request = UNNotificationRequest(identifier: "review-reminder-\(UUID().uuidString)", content: content, trigger: trigger)

        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            print("Failed to schedule review reminder: \(error)")
        }
    }

    func cancelDailyReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["daily-reminder"])
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
