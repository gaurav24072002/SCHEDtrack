import SwiftUI

@main
struct ProductivityApp: App {
    @SceneBuilder var body: some Scene {
        WindowGroup {
            ContentView()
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

    var isFirstLaunch: Bool {
        firstLaunch
    }

    func markAsLaunched() {
        firstLaunch = false
    }
}
