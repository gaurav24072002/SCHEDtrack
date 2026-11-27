import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedTab) {
                Section("Navigate") {
                    Label("Todos", systemImage: "checkmark.circle")
                        .tag(0)
                    Label("Schedule", systemImage: "calendar")
                        .tag(1)
                    Label("Gym", systemImage: "dumbbell")
                        .tag(2)
                    Label("Journal", systemImage: "note.text")
                        .tag(3)
                }
            }
            .navigationTitle("SCHEDtrack")
            .listStyle(.sidebar)
        } detail: {
            detailView
        }
    }

    @ViewBuilder
    private var detailView: some View {
        NavigationStack {
            switch selectedTab {
            case 0: TodoListView()
            case 1: ScheduleView()
            case 2: GymView()
            case 3: JournalView()
            default: TodoListView()
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(AppModel.container)
        .environmentObject(AppState.shared)
}
