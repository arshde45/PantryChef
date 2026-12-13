//
//  NotificationManager.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Uses the UserNotifications framework to schedule and cancel the "timer done" notification.
//

import UIKit
import UserNotifications

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {

    static let shared = NotificationManager()
    let timerNotificationID = "pantrychef.timer"

    func requestPermission()
    {
        Task {
            do {
                let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
                print("Notification permission granted: \(granted)")
            } catch {
                print("Notification permission error: \(error)")
            }
        }
    }

    func scheduleTimerDone(seconds: Int, label: String)
    {
        cancelTimerDone()

        if seconds <= 0 {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "Time's up!"
        content.body = "Your \(label) timer is done."
        content.sound = UNNotificationSound.default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        let request = UNNotificationRequest(identifier: timerNotificationID, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    func cancelTimerDone()
    {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [timerNotificationID])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [timerNotificationID])
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        return [.banner, .sound, .list]
    }
}
