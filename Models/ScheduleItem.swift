import Foundation
import SwiftUI
import SwiftData

@Model
final class ScheduleItem {
    var title: String
    var itemDescription: String?
    var startTimeMinutes: Int
    var endTimeMinutes: Int
    var dayOfWeek: DayOfWeek
    var isCompleted: Bool = false
    var colorRawValue: String
    var isRecurring: Bool

    @Relationship(deleteRule: .cascade)
    var reminders: [Reminder]

    init(
        title: String,
        itemDescription: String? = nil,
        startTime: Int,
        endTime: Int,
        dayOfWeek: DayOfWeek,
        color: String = "Blue",
        isRecurring: Bool = true
    ) {
        self.title = title
        self.itemDescription = itemDescription
        self.startTimeMinutes = startTime
        self.endTimeMinutes = endTime
        self.dayOfWeek = dayOfWeek
        self.colorRawValue = color
        self.isRecurring = isRecurring
        self.isCompleted = false
        self.reminders = []
    }

    var color: Color {
        ScheduleColor(rawValue: colorRawValue)?.swiftUIColor ?? .blue
    }

    var startDisplayTime: String {
        formatTime(startTimeMinutes)
    }

    var endDisplayTime: String {
        formatTime(endTimeMinutes)
    }

    private func formatTime(_ minutes: Int) -> String {
        let hour = minutes / 60
        let minute = minutes % 60
        return String(format: "%02d:%02d", hour, minute)
    }
}

enum DayOfWeek: Int, CaseIterable, Codable, Comparable {
    static func < (lhs: DayOfWeek, rhs: DayOfWeek) -> Bool { lhs.rawValue < rhs.rawValue }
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

    static var allDays: [DayOfWeek] { DayOfWeek.allCases }

    static var today: DayOfWeek {
        let weekday = Calendar.current.component(.weekday, from: Date())
        // Calendar weekday: 1=Sun, 2=Mon... -> DayOfWeek: 1=Mon...7=Sun
        let mapping: [Int: DayOfWeek] = [1: .sunday, 2: .monday, 3: .tuesday, 4: .wednesday, 5: .thursday, 6: .friday, 7: .saturday]
        return mapping[weekday] ?? .monday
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
