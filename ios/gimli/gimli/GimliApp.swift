import SwiftUI
import SwiftData

@main
struct GimliApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)   // match the website's night palette
        }
        .modelContainer(for: [Workout.self, LiftSet.self])
    }
}
