import SwiftUI
import SwiftData

class AppModel: ObservableObject {
    static let container: ModelContainer = {
        try! ModelContainer(
            for: Todo.self, ScheduleItem.self, GymSession.self, Exercise.self, JournalEntry.self, Reminder.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: false)
        )
    }()

    let modelContext: ModelContext

    @MainActor
    init(context: ModelContext? = nil) {
        if let context {
            self.modelContext = context
        } else {
            self.modelContext = Self.container.mainContext
        }
    }

    func fetchTodos() throws -> [Todo] {
        let descriptor = FetchDescriptor<Todo>(sortBy: [SortDescriptor(\Todo.createdAt, order: .reverse)])
        return try modelContext.fetch(descriptor)
    }

    func fetchScheduleItems() throws -> [ScheduleItem] {
        let descriptor = FetchDescriptor<ScheduleItem>(sortBy: [SortDescriptor(\ScheduleItem.dayOfWeek)])
        return try modelContext.fetch(descriptor)
    }

    func fetchGymSessions() throws -> [GymSession] {
        let descriptor = FetchDescriptor<GymSession>(sortBy: [SortDescriptor(\GymSession.dayOfWeek)])
        return try modelContext.fetch(descriptor)
    }

    func fetchJournalEntries() throws -> [JournalEntry] {
        let descriptor = FetchDescriptor<JournalEntry>(sortBy: [SortDescriptor(\JournalEntry.createdAt, order: .reverse)])
        return try modelContext.fetch(descriptor)
    }

    func fetchReminders() throws -> [Reminder] {
        let descriptor = FetchDescriptor<Reminder>(
            predicate: #Predicate<Reminder> { !$0.isDelivered },
            sortBy: [SortDescriptor(\Reminder.triggerTime, order: .forward)]
        )
        return try modelContext.fetch(descriptor)
    }

    func save() throws {
        try modelContext.save()
    }
}
