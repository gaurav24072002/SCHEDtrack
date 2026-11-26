import SwiftUI
import SwiftData

@main
struct ProductivityApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(AppModel.container)
                .environmentObject(AppState.shared)
        }
        Settings {
            SettingsView()
        }
    }
}

class AppState: ObservableObject {
    static let shared = AppState()
    @Published var selectedTab: Int = 0
    @AppStorage("firstLaunch") private var firstLaunch = true
    var isFirstLaunch: Bool { firstLaunch }
    func markAsLaunched() { firstLaunch = false }
}

struct SettingsView: View {
    var body: some View {
        Form {
            Section("About") {
                Text("SCHEDtrack v1.0")
                Text("Your personal schedule & productivity app")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Settings")
        .padding()
        .frame(width: 400, height: 300)
    }
}
