import Foundation
import SwiftData

@Model
final class Todo {
    var title: String
    var itemDescription: String?
    var isCompleted: Bool
    var priority: Priority
    var createdAt: Date
    var completedAt: Date?
    var dueDate: Date?

    @Relationship(deleteRule: .cascade)
    var reminders: [Reminder]

    init(
        title: String,
        itemDescription: String? = nil,
        priority: Priority = .medium,
        dueDate: Date? = nil
    ) {
        self.title = title
        self.itemDescription = itemDescription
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

enum Priority: String, CaseIterable, Codable, Comparable {
    static func < (lhs: Priority, rhs: Priority) -> Bool {
        let order: [Priority] = [.low, .medium, .high]
        return (order.firstIndex(of: lhs) ?? 0) < (order.firstIndex(of: rhs) ?? 0)
    }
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
