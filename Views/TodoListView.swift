import SwiftUI
import SwiftData

struct TodoListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Todo.createdAt, order: .reverse) var todos: [Todo]
    @Query(filter: #Predicate<Todo> { $0.isCompleted == false }, sort: \Todo.priority, order: .forward) var activeTodos: [Todo]
    @Query(filter: #Predicate<Todo> { $0.isCompleted == true }, sort: \Todo.completedAt, order: .reverse) var completedTodos: [Todo]
    @AppStorage("showCompletedTodos") private var showCompleted = false

    @State private var showingAddSheet = false
    @State private var editingTodo: Todo?
    @State private var filterPriority: Priority?

    var filteredTodos: [Todo] {
        guard let priority = filterPriority else { return activeTodos }
        return activeTodos.filter { $0.priority == priority }
    }

    @State private var showClearCompletedDialog = false

    var body: some View {
        Group {
            if todos.isEmpty {
                emptyStateView
            } else {
                listView
            }
        }
        .navigationTitle("To-Do List")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: { showingAddSheet = true }) {
                    Image(systemName: "plus")
                }
            }
            ToolbarItem(placement: .secondaryAction) {
                Button(action: toggleShowCompleted) {
                    Image(systemName: showCompleted ? "checkmark.circle.fill" : "checkmark.circle")
                }
            }
            ToolbarItem(placement: .secondaryAction) {
                Picker("Filter", selection: $filterPriority) {
                    Text("All").tag(nil as Priority?)
                    Text("High").tag(Priority.high as Priority?)
                    Text("Medium").tag(Priority.medium as Priority?)
                    Text("Low").tag(Priority.low as Priority?)
                }
                .pickerStyle(.menu)
            }
            if !showCompleted && !completedTodos.isEmpty {
                ToolbarItem(placement: .destructiveAction) {
                    Button("Clear Completed", role: .destructive) {
                        showClearCompletedDialog = true
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddTodoView()
        }
        .confirmationDialog("Clear Completed", isPresented: $showClearCompletedDialog, actions: {
            Button("Remove All", role: .destructive) {
                for todo in completedTodos {
                    modelContext.delete(todo)
                }
            }
            Button("Cancel", role: .cancel) {}
        }, message: {
            Text("Remove all \(completedTodos.count) completed tasks?")
        })
    }

    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("No tasks yet")
                .font(.headline)
                .foregroundColor(.secondary)

            Text("Tap the + button to add your first task")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var listView: some View {
        List {
            Section(header: Text("Active Tasks (\(activeTodos.count))")) {
                ForEach(filteredTodos) { todo in
                    TodoRowView(todo: todo)
                        .contextMenu {
                            Button(action: { editingTodo = todo }) {
                                Label("Edit", systemImage: "pencil")
                            }

                            Button(role: .destructive, action: { deleteTodo(todo) }) {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
                .onDelete(perform: deleteTodos)
            }

            if showCompleted && !completedTodos.isEmpty {
                Section(header: Text("Completed (\(completedTodos.count))")) {
                    ForEach(completedTodos) { todo in
                        TodoRowView(todo: todo)
                            .contextMenu {
                                Button(action: { editingTodo = todo }) {
                                    Label("Edit", systemImage: "pencil")
                                }

                                Button(role: .destructive, action: { deleteTodo(todo) }) {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
    }

    private func toggleShowCompleted() {
        showCompleted.toggle()
    }

    private func deleteTodos(offsets: IndexSet) {
        for index in offsets {
            let todo = filteredTodos[index]
            modelContext.delete(todo)
        }
    }

    private func deleteTodo(_ todo: Todo) {
        modelContext.delete(todo)
    }
}

struct TodoRowView: View {
    @Bindable var todo: Todo

    var body: some View {
        HStack(spacing: 12) {
            Button(action: {
                todo.toggleCompletion()
            }) {
                Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(todo.isCompleted ? .green : .blue)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(todo.title)
                    .strikethrough(todo.isCompleted)
                    .fontWeight(todo.isCompleted ? .regular : .medium)

                if let description = todo.itemDescription, !description.isEmpty {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }

                HStack(spacing: 8) {
                    PriorityBadge(priority: todo.priority)

                    if let dueDate = todo.dueDate {
                        Text(formatDueDate(dueDate))
                            .font(.caption)
                            .foregroundColor(isOverdue(dueDate) ? .red : .secondary)
                    }
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }

    private func formatDueDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short

        if Calendar.current.isDateInToday(date) {
            return "Today"
        } else if Calendar.current.isDateInTomorrow(date) {
            return "Tomorrow"
        } else {
            return formatter.string(from: date)
        }
    }

    private func isOverdue(_ date: Date) -> Bool {
        return !todo.isCompleted && date < Date()
    }
}

struct PriorityBadge: View {
    let priority: Priority

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: priority.symbol)
                .font(.caption2)

            Text(priority.rawValue)
                .font(.caption2)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(4)
    }
}

struct AddTodoView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var itemDescription = ""
    @State private var selectedPriority: Priority = .medium
    @State private var selectedDueDate: Date?

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Task Details")) {
                    TextField("Task title", text: $title)

                    TextEditor(text: $itemDescription)
                        .frame(minHeight: 80)
                }

                Section(header: Text("Priority")) {
                    Picker("Priority Level", selection: $selectedPriority) {
                        ForEach([Priority.low, Priority.medium, Priority.high], id: \.self) { priority in
                            HStack {
                                Image(systemName: priority.symbol)
                                    .foregroundColor(priority == .high ? .red : (priority == .medium ? .orange : .green))
                                Text(priority.rawValue)
                            }
                        }
                    }
                }

                Section(header: Text("Due Date")) {
                    Toggle("Has due date", isOn: Binding(get: { selectedDueDate != nil }, set: { if $0 { selectedDueDate = Date() } else { selectedDueDate = nil } }))
                    if let dueDate = selectedDueDate {
                        DatePicker("Select due date", selection: Binding(get: { dueDate }, set: { selectedDueDate = $0 }), displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("New Task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        clearForm()
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        createTodo()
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
        selectedPriority = .medium
        selectedDueDate = nil
    }

    private func createTodo() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        let todo = Todo(
            title: trimmedTitle,
            itemDescription: itemDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : itemDescription,
            priority: selectedPriority,
            dueDate: selectedDueDate
        )

        modelContext.insert(todo)

        clearForm()
    }
}

#Preview {
    TodoListView()
        .modelContainer(AppModel.container)
}
