import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedTab = 0

    var body: some View {
        if #available(iOS 17.0, macOS 14.0, *) {
            tabContent
                .toolbar(.tabBar, for: .tabBar)
        } else {
            TabView(selection: $selectedTab) {
                todoView.tabItem {
                    Label("Todos", systemImage: "checkmark.circle")
                }
                .tag(0)

                scheduleView.tabItem {
                    Label("Schedule", systemImage: "calendar")
                }
                .tag(1)

                gymView.tabItem {
                    Label("Gym", systemImage: "dumbbell")
                }
                .tag(2)

                journalView.tabItem {
                    Label("Journal", systemImage: "note.text")
                }
                .tag(3)
            }
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        NavigationSplitView {
            List(selection: $selectedTab) {
                Section {
                    NavigationLink(value: 0) {
                        Label("Todos", systemImage: "checkmark.circle")
                    }

                    NavigationLink(value: 1) {
                        Label("Schedule", systemImage: "calendar")
                    }

                    NavigationLink(value: 2) {
                        Label("Gym", systemImage: "dumbbell")
                    }

                    NavigationLink(value: 3) {
                        Label("Journal", systemImage: "note.text")
                    }
                }
            }
            .navigationTitle("Productivity")
            .listStyle(.sidebar)

        } detail: {
            Group {
                if selectedTab == 0 {
                    TodoListView()
                } else if selectedTab == 1 {
                    ScheduleView()
                } else if selectedTab == 2 {
                    GymView()
                } else if selectedTab == 3 {
                    JournalView()
                }
            }
        }
    }

    private var todoView: some View {
        TodoListView()
    }

    private var scheduleView: some View {
        ScheduleView()
    }

    private var gymView: some View {
        GymView()
    }

    private var journalView: some View {
        JournalView()
    }
}

#Preview {
    ContentView()
        .modelContainer(AppState.modelContainer)
        .environmentObject(AppState.shared)
}
