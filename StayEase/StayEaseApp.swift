//
//  StayEaseApp.swift
//  StayEase
//
//  Created by Abdullah Almuhairi on 04/11/2026.
//

import SwiftUI
import SwiftData
import UserNotifications

@main
struct StayEaseApp: App {
    class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
        func userNotificationCenter(_ center: UNUserNotificationCenter,
                                    willPresent notification: UNNotification,
                                    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
            completionHandler([.banner, .sound, .badge])
        }
    }
    let notificationDelegate = NotificationDelegate()
    let locationManager = LocationManager()

    init() {
        UNUserNotificationCenter.current().delegate = notificationDelegate
    }

    var body: some Scene {
        WindowGroup {
            RootView(locationManager: locationManager)
        }
        .modelContainer(for: [Hotel.self, Booking.self])
    }
}
