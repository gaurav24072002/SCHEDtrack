import SwiftUI
import SwiftData

struct ScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ScheduleItem.dayOfWeek) var scheduleItems: [ScheduleItem]

    @State private var showingAddSheet = false
    @State private var editingItem: ScheduleItem?

    var groupedItems: [DayOfWeek: [ScheduleItem]] {
        Dictionary(grouping: scheduleItems.filter { !$0.isCompleted }, by: { $0.dayOfWeek })
    }

    var body: some View {
        NavigationStack {
            Group {
                if scheduleItems.isEmpty {
                    emptyStateView
                } else {
                    listView
                }
            }
            .navigationTitle("Schedule")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddScheduleItemView()
            }
            .sheet(item: $editingItem) { item in
                EditScheduleItemView(scheduleItem: item)
            }
        }
    }

    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("No schedule yet")
                .font(.headline)
                .foregroundColor(.secondary)

            Text("Tap the + button to create your daily timetable")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var listView: some View {
        List {
            ForEach(DayOfWeek.allCases, id: \.self) { day in
                if let items = groupedItems[day], !items.isEmpty {
                    Section(header: DayHeader(day: day)) {
                        ForEach(items) { item in
                            ScheduleItemRow(item: item)
                                .contextMenu {
                                    Button(action: { editingItem = item }) {
                                        Label("Edit", systemImage: "pencil")
                                    }

                                    Button(role: .destructive, action: { deleteItem(item) }) {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }
            }
        }
    }

    private func deleteItem(_ item: ScheduleItem) {
        modelContext.delete(item)
    }
}

struct DayHeader: View {
    let day: DayOfWeek

    var body: some View {
        HStack {
            Text(day.fullDisplayName)
                .fontWeight(.semibold)

            Spacer()

            Text(day == DayOfWeek.today ? "Today" : "")
                .font(.caption2)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(day == DayOfWeek.today ? Color.blue.opacity(0.1) : Color.clear)
                .cornerRadius(4)
        }
        .foregroundColor(day == DayOfWeek.today ? .blue : .primary)
    }
}

struct ScheduleItemRow: View {
    let item: ScheduleItem

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.startDisplayTime)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(item.endDisplayTime)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(width: 50)

            Rectangle()
                .fill(item.color)
                .frame(width: 4)

            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .fontWeight(.medium)

                if let description = item.itemDescription, !description.isEmpty {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            // Recurring badge
            if item.isRecurring {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }


}

struct AddScheduleItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @AppStorage("newScheduleTitle") private var title = ""
    @AppStorage("newScheduleDescription") private var itemDescription = ""
    @State private var selectedDay: DayOfWeek = .monday
    @State private var startTimeHour = 9
    @State private var startTimeMinute = 0
    @State private var endTimeHour = 10
    @State private var endTimeMinute = 0
    @State private var selectedColor: ScheduleColor = .blue
    @State private var isRecurring = false

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Event Details")) {
                    TextField("Event title", text: $title)

                    TextEditor(text: $itemDescription)
                        .frame(minHeight: 60)
                }

                Section(header: Text("Day of Week")) {
                    Picker("Day", selection: $selectedDay) {
                        ForEach(DayOfWeek.allCases, id: \.self) { day in
                            Text(day.fullDisplayName).tag(day)
                        }
                    }
                }

                Section(header: Text("Time")) {
                    HStack {
                        Picker("Start", selection: $startTimeHour) {
                            ForEach(0..<24, id: \.self) { hour in
                                Text(String(format: "%02d:00", hour)).tag(hour)
                            }
                        }

                        Picker("Minutes", selection: $startTimeMinute) {
                                Text("00").tag(0)
                                Text("15").tag(15)
                                Text("30").tag(30)
                                Text("45").tag(45)
                            }
                    }

                    HStack {
                        Picker("End", selection: $endTimeHour) {
                            ForEach(0..<24, id: \.self) { hour in
                                Text(String(format: "%02d:00", hour)).tag(hour)
                            }
                        }

                        Picker("Minutes", selection: $endTimeMinute) {
                            Text("00").tag(0)
                            Text("15").tag(15)
                            Text("30").tag(30)
                            Text("45").tag(45)
                        }
                    }
                }

                Section(header: Text("Color")) {
                    Picker("Color", selection: $selectedColor) {
                        ForEach(ScheduleColor.allCases, id: \.self) { color in
                            HStack {
                                Circle()
                                    .fill(color.swiftUIColor)
                                    .frame(width: 20, height: 20)
                                Text(color.rawValue.capitalized)
                            }
                            .tag(color)
                        }
                    }
                }

                Section(header: Text("Options")) {
                    Toggle("Recurring event", isOn: $isRecurring)
                }
            }
            .navigationTitle("New Schedule Item")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        clearForm()
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        createScheduleItem()
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func clearForm() {
        title = ""
        itemDescription = ""
        selectedDay = .monday
        startTimeHour = 9
        startTimeMinute = 0
        endTimeHour = 10
        endTimeMinute = 0
        selectedColor = .blue
        isRecurring = false
    }

    private func createScheduleItem() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        let startMinutes = startTimeHour * 60 + startTimeMinute
        let endMinutes = endTimeHour * 60 + endTimeMinute

        let scheduleItem = ScheduleItem(
            title: trimmedTitle,
            itemDescription: itemDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : itemDescription,
            startTime: startMinutes,
            endTime: endMinutes,
            dayOfWeek: selectedDay,
            color: selectedColor.rawValue,
            isRecurring: isRecurring
        )

        modelContext.insert(scheduleItem)

        clearForm()
    }
}

struct EditScheduleItemView: View {
    @Bindable var scheduleItem: ScheduleItem
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var itemDescription: String
    @State private var selectedDay: DayOfWeek
    @State private var startTimeHour: Int
    @State private var startTimeMinute: Int
    @State private var endTimeHour: Int
    @State private var endTimeMinute: Int
    @State private var selectedColor: ScheduleColor
    @State private var isRecurring: Bool

    init(scheduleItem: ScheduleItem) {
        self.scheduleItem = scheduleItem
        _title = State(initialValue: scheduleItem.title)
        _itemDescription = State(initialValue: scheduleItem.itemDescription ?? "")
        _selectedDay = State(initialValue: scheduleItem.dayOfWeek)
        _startTimeHour = State(initialValue: scheduleItem.startTimeMinutes / 60)
        _startTimeMinute = State(initialValue: scheduleItem.startTimeMinutes % 60)
        _endTimeHour = State(initialValue: scheduleItem.endTimeMinutes / 60)
        _endTimeMinute = State(initialValue: scheduleItem.endTimeMinutes % 60)
        _selectedColor = State(initialValue: ScheduleColor(rawValue: scheduleItem.colorRawValue) ?? .blue)
        _isRecurring = State(initialValue: scheduleItem.isRecurring)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Event Details")) {
                    TextField("Title", text: $title)
                    TextEditor(text: $itemDescription)
                        .frame(minHeight: 60)
                }

                Section(header: Text("Day of Week")) {
                    Picker("Day", selection: $selectedDay) {
                        ForEach(DayOfWeek.allCases, id: \.self) { day in
                            Text(day.fullDisplayName).tag(day)
                        }
                    }
                }

                Section(header: Text("Color")) {
                    Picker("Color", selection: $selectedColor) {
                        ForEach(ScheduleColor.allCases, id: \.self) { color in
                            HStack {
                                Circle()
                                    .fill(color.swiftUIColor)
                                    .frame(width: 20, height: 20)
                                Text(color.rawValue.capitalized)
                            }
                            .tag(color)
                        }
                    }
                }

                Section(header: Text("Options")) {
                    Toggle("Recurring", isOn: $isRecurring)
                }
            }
            .navigationTitle("Edit Schedule")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveChanges() }
                }
            }
        }
    }

    private func saveChanges() {
        scheduleItem.title = title
        scheduleItem.itemDescription = itemDescription.isEmpty ? nil : itemDescription
        scheduleItem.dayOfWeek = selectedDay
        scheduleItem.colorRawValue = selectedColor.rawValue
        scheduleItem.isRecurring = isRecurring
        dismiss()
    }
}

enum ScheduleColor: String, CaseIterable, Codable {
    case blue = "Blue"
    case green = "Green"
    case orange = "Orange"
    case red = "Red"
    case purple = "Purple"
    case pink = "Pink"
    case yellow = "Yellow"

    var swiftUIColor: Color {
        switch self {
        case .blue: return .blue
        case .green: return .green
        case .orange: return .orange
        case .red: return .red
        case .purple: return .purple
        case .pink: return .pink
        case .yellow: return .yellow
        }
    }
}

#Preview {
    ScheduleView()
        .modelContainer(AppModel.container)
}
