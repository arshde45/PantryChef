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

    /// One shared instance, so every screen talks to the same manager.
    static let shared = NotificationManager()

    /// Fixed ID for the timer notification, so a new one replaces the old one.
    let timerNotificationID = "pantrychef.timer"

    /// Asks the user once for permission to show alerts and play sounds.
    func requestPermission()
    {
        // requestAuthorization is async, so it runs inside a Task.
        Task {
            do {
                let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
                print("Notification permission granted: \(granted)")
            } catch {
                print("Notification permission error: \(error)")
            }
        }
    }

    /// Schedules a "Time's up!" notification to fire after the given number of seconds.
    func scheduleTimerDone(seconds: Int, label: String)
    {
        // Remove any older timer first, so only one is ever pending.
        cancelTimerDone()

        // A trigger of 0 seconds would crash, so skip it.
        if seconds <= 0 {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "Time's up!"
        content.body = "Your \(label) timer is done."
        content.sound = UNNotificationSound.default

        // Fires once, even if the app is in the background or closed.
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        let request = UNNotificationRequest(identifier: timerNotificationID, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    /// Cancels the timer notification when the user pauses or resets.
    func cancelTimerDone()
    {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [timerNotificationID])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [timerNotificationID])
    }

    /// Shows the banner and plays the sound even while the app is open.
    /// nonisolated because the system calls this from a background thread.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        return [.banner, .sound, .list]
    }
}
