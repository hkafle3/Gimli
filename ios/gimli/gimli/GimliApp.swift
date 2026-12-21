import SwiftUI
import SwiftData

@main
struct GimliApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Workout.self, LiftSet.self])
    }
}
