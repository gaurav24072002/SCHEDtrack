import Foundation
import SwiftData

@Model
final class Todo {
    var title: String
    var description: String?
    var isCompleted: Bool
    var priority: Priority
    var createdAt: Date
    var completedAt: Date?
    var dueDate: Date?

    @Relationship(deleteRule: .cascade)
    var reminders: [Reminder]

    init(
        title: String,
        description: String? = nil,
        priority: Priority = .medium,
        dueDate: Date? = nil
    ) {
        self.title = title
        self.description = description
        self.priority = priority
        self.dueDate = dueDate
        self.createdAt = Date()
        self.isCompleted = false
        self.reminders = []
    }

    func toggleCompletion() {
        if isCompleted {
            completedAt = nil
        } else {
            completedAt = Date()
        }
        isCompleted.toggle()
    }
}

enum Priority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    var symbol: String {
        switch self {
        case .low: return "circle"
        case .medium: return "circle.fill"
        case .high: return "exclamationmark.triangle.fill"
        }
    }
}
