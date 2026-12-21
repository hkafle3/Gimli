import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Workout.date, order: .reverse) private var workouts: [Workout]

    var body: some View {
        NavigationStack {
            Group {
                if workouts.isEmpty {
                    ContentUnavailableView(
                        "No sessions yet",
                        systemImage: "figure.strengthtraining.traditional",
                        description: Text("Begin a session from Today. Your sets will appear here.")
                    )
                } else {
                    List {
                        ForEach(workouts) { workout in
                            NavigationLink(value: workout) {
                                WorkoutRow(workout: workout)
                            }
                        }
                        .onDelete { offsets in
                            for index in offsets { context.delete(workouts[index]) }
                        }
                    }
                }
            }
            .navigationTitle("History")
            .navigationDestination(for: Workout.self) { WorkoutDetailView(workout: $0) }
        }
    }
}

private struct WorkoutRow: View {
    let workout: Workout

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(workout.date, format: .dateTime.weekday(.wide).month().day())
                .font(.headline)
            Text(workout.exercises.map(\.name).joined(separator: " · "))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text("\(workout.sets.count) sets · \(workout.totalReps) reps · \(workout.volume.weightText) lb")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

private struct WorkoutDetailView: View {
    let workout: Workout

    var body: some View {
        List {
            ForEach(workout.exercises) { exercise in
                Section(exercise.name) {
                    let sets = workout.orderedSets.filter { $0.exercise == exercise }
                    ForEach(Array(sets.enumerated()), id: \.offset) { index, set in
                        HStack {
                            Text("Set \(index + 1)")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(set.reps) × \(set.weight.weightText) lb")
                                .monospacedDigit()
                        }
                    }
                }
            }
        }
        .navigationTitle(workout.date.formatted(.dateTime.month().day()))
    }
}
