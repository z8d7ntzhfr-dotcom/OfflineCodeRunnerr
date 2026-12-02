import SwiftUI

@main
struct OfflineCodeRunnerApp: App {
    init() {
        OfflinePythonEngine.shared.bootstrap()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
