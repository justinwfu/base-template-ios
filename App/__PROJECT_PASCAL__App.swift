import SwiftUI
import SwiftData

@main
struct __PROJECT_PASCAL__App: App {
    init() {
        Monitoring.start()
        Analytics.start()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Item.self])
    }
}
