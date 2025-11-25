//
//  Reminder.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//

import Foundation

enum ReminderType: String, Codable {
    case exam
    case quiz
    case event
    case birthday
    case deadline
    case custom
    case classReminder // <= new case for "Class"
}

struct Reminder: Codable, Hashable {
    let id: String
    var title: String
    var date: Date
    var type: ReminderType
    var notes: String?
    var isCompleted: Bool = false

    // Hashable conformance (struct automatically synthesized, but explicit for safety)
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: Reminder, rhs: Reminder) -> Bool {
        return lhs.id == rhs.id
    }
}
