import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedTab) {
                Section {
                    NavigationLink(value: 0) { Label("Todos", systemImage: "checkmark.circle") }
                    NavigationLink(value: 1) { Label("Schedule", systemImage: "calendar") }
                    NavigationLink(value: 2) { Label("Gym", systemImage: "dumbbell") }
                    NavigationLink(value: 3) { Label("Journal", systemImage: "note.text") }
                }
            }
            .navigationTitle("SCHEDtrack")
            .listStyle(.sidebar)
        } detail: {
            Group {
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
}

#Preview {
    ContentView()
        .modelContainer(AppModel.container)
        .environmentObject(AppState.shared)
}
