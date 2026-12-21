import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Today", systemImage: "sun.horizon") {
                TodayView()
            }
            Tab("History", systemImage: "clock.arrow.circlepath") {
                HistoryView()
            }
        }
        .tint(.gStone)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Workout.self, LiftSet.self], inMemory: true)
}
