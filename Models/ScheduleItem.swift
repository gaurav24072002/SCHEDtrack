import Foundation
import SwiftData

@Model
final class ScheduleItem {
    var title: String
    var description: String?
    var startTime: DateComponents
    var endTime: DateComponents
    var dayOfWeek: DayOfWeek
    var color: Color
    var isRecurring: Bool

    @Relationship(deleteRule: .cascade)
    var reminders: [Reminder]

    init(
        title: String,
        description: String? = nil,
        startTime: DateComponents,
        endTime: DateComponents,
        dayOfWeek: DayOfWeek,
        color: Color = .blue,
        isRecurring: Bool = true
    ) {
        self.title = title
        self.description = description
        self.startTime = startTime
        self.endTime = endTime
        self.dayOfWeek = dayOfWeek
        self.color = color
        self.isRecurring = isRecurring
        self.reminders = []
    }

    var startDisplayTime: String {
        formatTime(startTime)
    }

    var endDisplayTime: String {
        formatTime(endTime)
    }

    private func formatTime(_ components: DateComponents) -> String {
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0
        return String(format: "%02d:%02d", hour, minute)
    }
}

enum DayOfWeek: Int, CaseIterable, Codable {
    case monday = 1
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday

    var displayName: String {
        switch self {
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        case .sunday: return "Sun"
        }
    }

    var fullDisplayName: String {
        switch self {
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        case .sunday: return "Sunday"
        }
    }
}
