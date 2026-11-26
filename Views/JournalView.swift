import SwiftUI
import SwiftData

struct JournalView: View {
    @Query(sort: \JournalEntry.createdAt, order: .reverse) private var entries: [JournalEntry]
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddSheet = false
    @State private var searchText = ""

    var filteredEntries: [JournalEntry] {
        if searchText.isEmpty { return entries }
        return entries.filter { $0.title.localizedCaseInsensitiveContains(searchText) || $0.content.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "book")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No journal entries yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Tap + to create your first entry")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(filteredEntries) { entry in
                            NavigationLink(destination: JournalDetailView(entry: entry)) {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(entry.title).fontWeight(.medium)
                                        Spacer()
                                        if entry.isFavorite {
                                            Image(systemName: "star.fill").foregroundColor(.yellow).font(.caption)
                                        }
                                    }
                                    Text(entry.content).font(.caption).foregroundColor(.secondary).lineLimit(2)
                                    HStack {
                                        Text(entry.displayDate).font(.caption2).foregroundColor(.secondary)
                                        if let mood = entry.mood {
                                            Text(mood.rawValue).font(.caption)
                                        }
                                        Spacer()
                                        Text(entry.timeAgo).font(.caption2).foregroundColor(.secondary)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete(perform: deleteEntries)
                    }
                    .searchable(text: $searchText, prompt: "Search entries")
                }
            }
            .navigationTitle("Journal")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddSheet = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingAddSheet) { AddJournalEntryView() }
        }
    }

    private func deleteEntries(offsets: IndexSet) {
        for index in offsets { modelContext.delete(filteredEntries[index]) }
    }
}

struct JournalDetailView: View {
    @Bindable var entry: JournalEntry
    @Environment(\.dismiss) private var dismiss
    @State private var isEditing = false

    var body: some View {
        Form {
            Section("Title") {
                TextField("Title", text: $entry.title)
            }
            Section("Content") {
                TextEditor(text: $entry.content).frame(minHeight: 150)
            }
            Section("Mood") {
                Picker("Mood", selection: $entry.mood) {
                    Text("None").tag(nil as Mood?)
                    ForEach(Mood.allCases, id: \.self) { mood in
                        Text(mood.rawValue).tag(mood as Mood?)
                    }
                }
            }
            Section {
                Toggle("Favorite", isOn: $entry.isFavorite)
            }
            Section("Info") {
                Text("Created: \(entry.displayDate)")
                Text(entry.timeAgo)
            }
        }
        .navigationTitle(entry.title)
        .onChange(of: entry.content) { _, new in entry.updatedAt = Date() }
        .onChange(of: entry.title) { _, _ in entry.updatedAt = Date() }
    }
}

struct AddJournalEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var content = ""
    @State private var selectedMood: Mood?
    @State private var isFavorite = false

    var body: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $title)
                TextEditor(text: $content).frame(minHeight: 120)
                Picker("Mood", selection: $selectedMood) {
                    Text("None").tag(nil as Mood?)
                    ForEach(Mood.allCases, id: \.self) { mood in Text(mood.rawValue).tag(mood as Mood?) }
                }
                Toggle("Favorite", isOn: $isFavorite)
            }
            .navigationTitle("New Entry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let entry = JournalEntry(title: title.isEmpty ? "Untitled" : title, content: content, mood: selectedMood, isFavorite: isFavorite)
                        modelContext.insert(entry)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    JournalView().modelContainer(AppModel.container)
}
