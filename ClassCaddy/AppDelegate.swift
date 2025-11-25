//
//  AppDelegate.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//

import UIKit
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    // MARK: - App Launch
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // Request notification permissions properly
        let center = UNUserNotificationCenter.current()
        center.delegate = self  // IMPORTANT: Needed for notifications to show
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            print("Notifications granted:", granted, "error:", String(describing: error))
        }

        return true
    }

    // MARK: - Scene Management (iOS 13+)
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration",
                                    sessionRole: connectingSceneSession.role)
    }

    func application(
        _ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>
    ) {
        // Nothing needed here for now
    }
}

// MARK: - Notification Handling
extension AppDelegate: UNUserNotificationCenterDelegate {

    /// Show alert when app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
        @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }

    /// Handle taps on delivered notifications (optional)
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }
}
