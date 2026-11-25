import Foundation
import SwiftData

@Model
final class GymSession {
    var name: String
    var type: WorkoutType
    var duration: Int // in minutes
    var intensity: Intensity
    var dayOfWeek: DayOfWeek
    var exercises: [Exercise]
    var isCompleted: Bool
    var completedDate: Date?

    init(
        name: String,
        type: WorkoutType = .strength,
        duration: Int = 60,
        intensity: Intensity = .moderate,
        dayOfWeek: DayOfWeek,
        exercises: [Exercise] = []
    ) {
        self.name = name
        self.type = type
        self.duration = duration
        self.intensity = intensity
        self.dayOfWeek = dayOfWeek
        self.exercises = exercises
        self.isCompleted = false
    }

    func markAsCompleted() {
        isCompleted = true
        completedDate = Date()
    }

    func resetCompletion() {
        isCompleted = false
        completedDate = nil
    }
}

@Model
final class Exercise {
    var name: String
    var sets: Int
    var reps: String // e.g., "8-12" or "30s"
    var notes: String?

    init(name: String, sets: Int = 3, reps: String = "8-12", notes: String? = nil) {
        self.name = name
        self.sets = sets
        self.reps = reps
        self.notes = notes
    }
}

enum WorkoutType: String, CaseIterable, Codable {
    case strength = "Strength"
    case cardio = "Cardio"
    case flexibility = "Flexibility"
    case hiit = "HIIT"
    case yoga = "Yoga"

    var symbol: String {
        switch self {
        case .strength: return "dumbbell"
        case .cardio: return "heart.circle"
        case .flexibility: return "figure.stretch"
        case .hiit: return "flame"
        case .yoga: return "person.crop.rectangle.fill"
        }
    }
}

enum Intensity: String, CaseIterable, Codable {
    case light = "Light"
    case moderate = "Moderate"
    case intense = "Intense"

    var color: Color {
        switch self {
        case .light: return .green
        case .moderate: return .orange
        case .intense: return .red
        }
    }
}
