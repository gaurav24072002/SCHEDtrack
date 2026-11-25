import SwiftUI
import SwiftData

struct GymView: View {
    @Query(sort: \GymSession.dayOfWeek) private var gymSessions: [GymSession]

    @State private var showingAddSheet = false
    @State private var editingSession: GymSession?
    @State private var selectedDayFilter: DayOfWeek?

    var filteredSessions: [GymSession] {
        guard let day = selectedDayFilter else { return gymSessions }
        return gymSessions.filter { $0.dayOfWeek == day }
    }

    var completedCount: Int {
        gymSessions.filter { $0.isCompleted }.count
    }

    var body: some View {
        NavigationStack {
            Group {
                if gymSessions.isEmpty {
                    emptyStateView
                } else {
                    listView
                }
            }
            .navigationTitle("Gym Schedule")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 8) {
                        Text("\(completedCount)/\(gymSessions.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Button(action: { showingAddSheet = true }) {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddGymSessionView()
            }
            .sheet(item: $editingSession) { session in
                EditGymSessionView(gymSession: session)
            }
        }
    }

    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "dumbbell")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("No workout sessions yet")
                .font(.headline)
                .foregroundColor(.secondary)

            Text("Tap the + button to create your first workout plan")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var listView: some View {
        List {
            Section(header: workoutProgressHeader) {
                ForEach(DayOfWeek.allDays, id: \.self) { day in
                    if let sessions = groupedSessions[day], !sessions.isEmpty {
                        SessionCard(session: sessions.first!)
                            .padding(.vertical, 4)
                    }
                }
            }
        }
    }

    private var workoutProgressHeader: some View {
        HStack {
            ProgressView(value: CGFloat(completedCount), total: CGFloat(max(gymSessions.count, 1)))
                .frame(maxWidth: .infinity)

            Text("\(Int(Double(completedCount) / Double(max(gymSessions.count, 1)) * 100))%")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var groupedSessions: [DayOfWeek: [GymSession]] {
        Dictionary(grouping: gymSessions, by: { $0.dayOfWeek })
    }
}

struct SessionCard: View {
    @Binding var session: GymSession

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.name)
                        .font(.headline)

                    HStack(spacing: 8) {
                        WorkoutTypeBadge(type: session.type)
                        IntensityBadge(intensity: session.intensity)
                    }
                }

                Spacer()

                Button(action: {
                    session.toggleCompletion()
                }) {
                    Image(systemName: session.isCompleted ? "checkmark.seal.fill" : "circle")
                        .font(.title3)
                        .foregroundColor(session.isCompleted ? .green : .blue)
                }
            }

            HStack(spacing: 16) {
                Label("Duration", systemImage: "clock")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text("\(session.duration) min")
                    .font(.caption)
                    .fontWeight(.medium)

                Spacer()
            }

            if !session.exercises.isEmpty {
                Divider()

                LazyVStack(spacing: 8) {
                    ForEach(session.exercises) { exercise in
                        ExerciseRow(exercise: exercise)
                    }
                }
                .frame(maxHeight: 150)
                .scrollContentBackground(.hidden)
            }
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .contextMenu {
            Button(action: {}) {
                Label("Edit", systemImage: "pencil")
            }

            Button(role: .destructive, action: {}) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

struct WorkoutTypeBadge: View {
    let type: WorkoutType

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: type.symbol)
                .font(.caption2)

            Text(type.rawValue)
                .font(.caption2)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(type.color.opacity(0.15))
        .foregroundColor(type.color)
        .cornerRadius(4)
    }
}

struct IntensityBadge: View {
    let intensity: Intensity

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: intensity.symbol)
                .font(.caption2)

            Text(intensity.rawValue)
                .font(.caption2)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(intensity.color.opacity(0.15))
        .foregroundColor(intensity.color)
        .cornerRadius(4)
    }
}

struct ExerciseRow: View {
    let exercise: Exercise

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "figure.stand")
                .font(.caption2)
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.subheadline)

                Text("\(exercise.sets) sets × \(exercise.reps) reps")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                if let notes = exercise.notes, !notes.isEmpty {
                    Text("• \(notes)")
                        .font(.caption2)
                        .foregroundColor(.tertiary)
                }
            }

            Spacer()

            if exercise.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(.green)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddGymSessionView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage("newGymName") private var name = ""
    @State private var selectedType: WorkoutType = .strength
    @State private var selectedIntensity: Intensity = .moderate
    @State private var selectedDay: DayOfWeek = .monday
    @State private var duration: Int = 60

    @State private var exercises: [NewExercise] = []
    @State private var showingAddExercise = false

    struct NewExercise: Identifiable {
        let id = UUID()
        var name: String = ""
        var sets: Int = 3
        var reps: String = "8-12"
        var notes: String?
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Workout Details")) {
                    TextField("Workout name", text: $name)

                    Picker("Type", selection: $selectedType) {
                        ForEach(WorkoutType.allValues, id: \.self) { type in
                            HStack {
                                Image(systemName: type.symbol)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }

                    Picker("Intensity", selection: $selectedIntensity) {
                        ForEach(Intensity.allValues, id: \.self) { intensity in
                            HStack {
                                Image(systemName: intensity.symbol)
                                Text(intensity.rawValue.capitalized)
                            }
                            .tag(intensity)
                        }
                    }
                }

                Section(header: Text("Day of Week")) {
                    Picker("Day", selection: $selectedDay) {
                        ForEach(DayOfWeek.allDays, id: \.self) { day in
                            Text(day.fullDisplayName).tag(day)
                        }
                    }
                }

                Section(header: Text("Duration")) {
                    Stepper(value: $duration, in: 15...180, step: 15) {
                        Text("\(duration) minutes")
                    }
                }

                Section(header: Text("Exercises"), footer: Text("Add specific exercises for this workout")) {
                    List(exercises, id: \.id) { exercise in
                        HStack {
                            TextField("Exercise name", text: $exercise.name)
                                .textFieldStyle(.plain)

                            Spacer()

                            VStack(alignment: .trailing, spacing: 4) {
                                HStack {
                                    Text("\(exercise.sets)")
                                        .frame(width: 40)
                                    Text("sets")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }

                                HStack {
                                    Text("\(exercise.reps)")
                                        .frame(width: 40)
                                    Text("reps")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }

                                if let notes = exercise.notes {
                                    HStack {
                                        TextField("", text: $exercise.notes!)
                                            .frame(width: 100)
                                            .textFieldStyle(.plain)
                                    }
                                }
                            }

                            Button(role: .destructive) {
                                withAnimation {
                                    exercises.removeAll { $0.id == exercise.id }
                                }
                            } {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.red)
                            }
                        }
                    }

                    Button(action: { showingAddExercise = true }) {
                        Label("Add Exercise", systemImage: "plus")
                    }
                }
            }
            .navigationTitle("New Workout")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        clearForm()
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        createGymSession()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .sheet(isPresented: $showingAddExercise) {
                AddExerciseView(exercises: $exercises)
            }
        }
    }

    private func clearForm() {
        name = ""
        selectedType = .strength
        selectedIntensity = .moderate
        selectedDay = .monday
        duration = 60
        exercises = []
    }

    private func createGymSession() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let exerciseModels = exercises.compactMap { newExercise in
            guard !newExercise.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
            return Exercise(
                name: newExercise.name,
                sets: newExercise.sets,
                reps: newExercise.reps,
                notes: newExercise.notes
            )
        }

        let gymSession = GymSession(
            name: trimmedName,
            type: selectedType,
            duration: duration,
            intensity: selectedIntensity,
            dayOfWeek: selectedDay,
            exercises: exerciseModels
        )

        modelContext.insert(gymSession)

        clearForm()
    }
}

struct AddExerciseView: View {
    @Binding var exercises: [AddGymSessionView.NewExercise]
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var sets: Int = 3
    @State private var reps: String = "8-12"
    @State private var notes: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Exercise name", text: $name)

                    Stepper(value: $sets, in: 1...10, step: 1) {
                        Text("Sets: \(sets)")
                    }

                    TextField("Reps (e.g., 8-12, 30s)", text: $reps)

                    TextField("Notes", text: $notes)
                }
            }
            .navigationTitle("Add Exercise")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        exercises.append(.init(name: name, sets: sets, reps: reps, notes: notes?.isEmpty == true ? nil : notes))
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct EditGymSessionView: View {
    @Binding var gymSession: GymSession
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var selectedType: WorkoutType
    @State private var selectedIntensity: Intensity
    @State private var selectedDay: DayOfWeek
    @State private var duration: Int

    init(gymSession: GymSession) {
        self._gymSession = Binding(get: { gymSession }, set: { _ in })
        _name = State(initialValue: gymSession.name)
        _selectedType = State(initialValue: gymSession.type)
        _selectedIntensity = State(initialValue: gymSession.intensity)
        _selectedDay = State(initialValue: gymSession.dayOfWeek)
        _duration = State(initialValue: gymSession.duration)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Workout Details")) {
                    TextField("Name", text: $name)

                    Picker("Type", selection: $selectedType) {
                        ForEach(WorkoutType.allValues, id: \.self) { type in
                            HStack {
                                Image(systemName: type.symbol)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }

                    Picker("Intensity", selection: $selectedIntensity) {
                        ForEach(Intensity.allValues, id: \.self) { intensity in
                            HStack {
                                Image(systemName: intensity.symbol)
                                Text(intensity.rawValue.capitalized)
                            }
                            .tag(intensity)
                        }
                    }
                }

                Section(header: Text("Day of Week")) {
                    Picker("Day", selection: $selectedDay) {
                        ForEach(DayOfWeek.allDays, id: \.self) { day in
                            Text(day.fullDisplayName).tag(day)
                        }
                    }
                }

                Section(header: Text("Duration")) {
                    Stepper(value: $duration, in: 15...180, step: 15) {
                        Text("\(duration) minutes")
                    }
                }
            }
            .navigationTitle("Edit Workout")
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
        gymSession.name = name
        gymSession.type = selectedType
        gymSession.intensity = selectedIntensity
        gymSession.dayOfWeek = selectedDay
        gymSession.duration = duration
        dismiss()
    }
}

#Preview {
    GymView()
        .modelContainer(AppModel.container)
}
