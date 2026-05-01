import SwiftUI
import SwiftData

@main
struct Exercise_TrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Goal.self, GoalRecord.self])
    }
}
