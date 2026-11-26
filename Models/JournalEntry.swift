import Foundation
import SwiftData

@Model
final class JournalEntry {
    var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var updatedAt: Date
    var mood: Mood?
    var tags: [String]
    var isFavorite: Bool

    init(
        title: String = "Untitled",
        content: String = "",
        mood: Mood? = nil,
        tags: [String] = [],
        isFavorite: Bool = false
    ) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.mood = mood
        self.tags = tags
        self.isFavorite = isFavorite
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    func updateContent(_ newContent: String) {
        self.content = newContent
        self.updatedAt = Date()
    }

    func updateTitle(_ newTitle: String) {
        self.title = newTitle
        self.updatedAt = Date()
    }

    var displayDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: createdAt)
    }

    var timeAgo: String {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: createdAt, to: Date())

        guard let days = components.day else {
            return "Just now"
        }

        if days == 0 {
            return "Today"
        } else if days == 1 {
            return "Yesterday"
        } else if days < 7 {
            return "\(days) days ago"
        } else {
            let weeks = days / 7
            return weeks == 1 ? "1 week ago" : "\(weeks) weeks ago"
        }
    }
}

enum Mood: String, CaseIterable, Codable {
    case happy = "😊"
    case good = "🙂"
    case neutral = "😐"
    case bad = "😔"
    case sad = "😢"

    static var allMoods: [Mood] {
        return [.happy, .good, .neutral, .bad, .sad]
    }
}
