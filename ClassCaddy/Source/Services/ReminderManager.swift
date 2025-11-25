//
//  ReminderManager.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//

import Foundation

final class ReminderManager {
    static let shared = ReminderManager()
    private let key = "classcaddy.reminders.v1"
    private(set) var reminders: [Reminder] = []

    private init() { load() }

    func add(reminder: Reminder) {
        reminders.append(reminder)
        save()
        NotificationCenter.default.post(name: .remindersUpdated, object: nil)
    }

    func update(_ reminder: Reminder) {
        guard let i = reminders.firstIndex(where: { $0.id == reminder.id }) else { return }
        reminders[i] = reminder
        save()
        NotificationCenter.default.post(name: .remindersUpdated, object: nil)
    }

    func delete(id: String) {
        reminders.removeAll { $0.id == id }
        save()
        NotificationCenter.default.post(name: .remindersUpdated, object: nil)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(reminders) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let arr = try? JSONDecoder().decode([Reminder].self, from: data) else {
            reminders = []
            return
        }
        reminders = arr
    }
}
