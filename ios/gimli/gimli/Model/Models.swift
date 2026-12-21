import Foundation
import SwiftData

/// The MVP lift list (see docs/exercises.md). Stored by raw value so SwiftData stays simple.
enum Exercise: String, CaseIterable, Identifiable, Codable {
    case benchPress, backSquat, deadlift, overheadPress, barbellRow, romanianDeadlift, hipThrust, frontSquat

    var id: String { rawValue }

    var name: String {
        switch self {
        case .benchPress: "Bench press"
        case .backSquat: "Back squat"
        case .deadlift: "Deadlift"
        case .overheadPress: "Overhead press"
        case .barbellRow: "Barbell row"
        case .romanianDeadlift: "Romanian deadlift"
        case .hipThrust: "Hip thrust"
        case .frontSquat: "Front squat"
        }
    }
}

@Model
final class Workout {
    var date: Date
    var endDate: Date?
    @Relationship(deleteRule: .cascade, inverse: \LiftSet.workout)
    var sets: [LiftSet] = []

    init(date: Date = .now, endDate: Date? = nil) {
        self.date = date
        self.endDate = endDate
    }

    var orderedSets: [LiftSet] { sets.sorted { $0.completedAt < $1.completedAt } }
    var totalReps: Int { sets.reduce(0) { $0 + $1.reps } }
    var volume: Double { sets.reduce(0) { $0 + Double($1.reps) * $1.weight } }

    /// Distinct exercises in the order they were first performed.
    var exercises: [Exercise] {
        var seen: [Exercise] = []
        for set in orderedSets where !seen.contains(set.exercise) { seen.append(set.exercise) }
        return seen
    }
}

@Model
final class LiftSet {
    var exerciseRaw: String
    var reps: Int
    var weight: Double
    var completedAt: Date
    var workout: Workout?

    init(exercise: Exercise, reps: Int, weight: Double, completedAt: Date = .now) {
        self.exerciseRaw = exercise.rawValue
        self.reps = reps
        self.weight = weight
        self.completedAt = completedAt
    }

    var exercise: Exercise { Exercise(rawValue: exerciseRaw) ?? .benchPress }
}
