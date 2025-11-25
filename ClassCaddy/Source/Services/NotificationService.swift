//
//  NotificationService.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//

import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()
    private let center = UNUserNotificationCenter.current()

    private init() {}

    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in completion(granted) }
    }

    func scheduleNotification(for reminder: Reminder) {
        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = "\(reminder.type.rawValue.capitalized) at \(DateFormatter.localizedString(from: reminder.date, dateStyle: .short, timeStyle: .short))"
        content.sound = .default

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: reminder.date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let req = UNNotificationRequest(identifier: reminder.id, content: content, trigger: trigger)
        center.add(req) { if let e = $0 { print("Notification schedule error:", e) } }
    }

    func cancelNotification(for reminderID: String) {
        center.removePendingNotificationRequests(withIdentifiers: [reminderID])
    }
}
