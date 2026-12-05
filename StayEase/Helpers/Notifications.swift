//
//  Notifications.swift
//  StayEase
//
//  Created by Abdullah Almuhairi on 01/12/2026.
//


import Foundation
import UserNotifications

func requestNotificationPermission() {
    UNUserNotificationCenter.current().requestAuthorization(
        options: [.alert, .badge, .sound] // What kind of notifications to allow
    ) { granted, error in
        if granted {
            print("✅ Permission granted")
        } else {
            print("❌ Permission denied")
        }
    }
}

func scheduleCheckInReminder(bookingID: String, hotelName: String, checkIn: Date) {
    requestNotificationPermission()

    let content = UNMutableNotificationContent()
    content.title = "Check-in tomorrow"
    content.body = "Your stay at \(hotelName) starts on \(dateText(checkIn)). Have a great trip!"
    content.sound = .default

    var seconds = checkIn.timeIntervalSinceNow - (24 * 60 * 60)

    let demoMode = UserDefaults.standard.bool(forKey: "demoMode")
    if demoMode || seconds < 10 {
        seconds = 10
    }
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
    let request = UNNotificationRequest(identifier: bookingID, content: content, trigger: trigger)
    UNUserNotificationCenter.current().add(request)
}
func cancelReminder(bookingID: String) {
    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [bookingID])
}
func cancelAllReminders() {
    UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
}
