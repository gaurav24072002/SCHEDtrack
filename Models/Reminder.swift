import Foundation
import SwiftData

@Model
final class Reminder {
    var title: String
    var message: String
    var triggerTime: Date
    var isDelivered: Bool
    var reminderType: ReminderType
    var notificationID: Int? // For tracking UserNotifications

    init(
        title: String,
        message: String,
        triggerTime: Date,
        reminderType: ReminderType = .localNotification
    ) {
        self.title = title
        self.message = message
        self.triggerTime = triggerTime
        self.reminderType = reminderType
        self.isDelivered = false
    }

    func markAsDelivered(notificationID: Int? = nil) {
        self.isDelivered = true
        self.notificationID = notificationID
    }
}

enum ReminderType: String, Codable {
    case localNotification = "Local Notification"
    case whatsapp = "WhatsApp"

    var displayName: String {
        return self.rawValue
    }
}
