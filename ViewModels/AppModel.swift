import SwiftUI
import SwiftData

class AppModel: ObservableObject {
    @MainActor
    static let container = try! ModelContainer(
        for: Todo.self, ScheduleItem.self, GymSession.self, Exercise.self, JournalEntry.self, Reminder.self,
        configurations: ModelConfiguration.schemaVersion(1)
    )

    let modelContext: ModelContext

    init(_ context: ModelContext = AppModel.container.mainContext) {
        self.modelContext = context
    }

    func fetchTodos() async throws -> [Todo] {
        let descriptor = FetchDescriptor<Todo>(sortDescriptors: [SortDescriptor(\Todo.createdAt, order: .reverse)])
        return try await modelContext.fetch(descriptor)
    }

    func fetchScheduleItems() async throws -> [ScheduleItem] {
        let descriptor = FetchDescriptor<ScheduleItem>(sortDescriptors: [SortDescriptor(\ScheduleItem.dayOfWeek)])
        return try await modelContext.fetch(descriptor)
    }

    func fetchGymSessions() async throws -> [GymSession] {
        let descriptor = FetchDescriptor<GymSession>(sortDescriptors: [SortDescriptor(\GymSession.dayOfWeek)])
        return try await modelContext.fetch(descriptor)
    }

    func fetchJournalEntries() async throws -> [JournalEntry] {
        let descriptor = FetchDescriptor<JournalEntry>(sortDescriptors: [SortDescriptor(\JournalEntry.createdAt, order: .reverse)])
        return try await modelContext.fetch(descriptor)
    }

    func fetchReminders() async throws -> [Reminder] {
        let descriptor = FetchDescriptor<Reminder>(
            predicates: [PredicateBuilder<Reminder> { !$0.isDelivered }],
            sortDescriptors: [SortDescriptor(\Reminder.triggerTime, order: .forward)]
        )
        return try await modelContext.fetch(descriptor)
    }

    func save() throws {
        try modelContext.save()
    }
}
