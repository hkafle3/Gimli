import Foundation
import Observation
import SwiftData

/// A set logged during the live session, before the workout is saved.
struct LoggedSet: Identifiable {
    let id = UUID()
    let exercise: Exercise
    let reps: Int
    let weight: Double
    let completedAt: Date
}

/// Drives a live session: listens to the sensor, counts reps,
/// and logs a set on its own once the bar has rested for a few seconds.
@Observable
final class SessionModel {
    var exercise: Exercise = .benchPress
    var weight: Double = 95
    private(set) var reps = 0
    private(set) var trace: [Double] = []
    private(set) var loggedSets: [LoggedSet] = []
    private(set) var isLive = false
    let startedAt = Date.now

    /// Seconds of stillness after the last rep before the set is logged automatically.
    let autoLogAfter: TimeInterval = 4

    private let sensor: BarbellSensor
    private var counter = RepCounter()
    private var lastRepAt: Date?
    private let traceLength = 180   // ~6 s at 30 Hz

    var sensorName: String { sensor.displayName }

    init(sensor: BarbellSensor = MockBarbellSensor()) {
        self.sensor = sensor
    }

    func start() {
        guard !isLive else { return }
        isLive = true
        sensor.start { [weak self] sample in self?.ingest(sample) }
    }

    func stop() {
        sensor.stop()
        isLive = false
    }

    func adjustWeight(by delta: Double) {
        weight = max(0, weight + delta)
    }

    func logSet() {
        guard reps > 0 else { return }
        loggedSets.append(LoggedSet(exercise: exercise, reps: reps, weight: weight, completedAt: .now))
        counter.reset()
        reps = 0
        lastRepAt = nil
    }

    /// Saves the session as a Workout. Returns false if there was nothing to save.
    @discardableResult
    func finish(into context: ModelContext) -> Bool {
        logSet()
        stop()
        guard !loggedSets.isEmpty else { return false }

        let workout = Workout(date: startedAt, endDate: .now)
        context.insert(workout)
        for set in loggedSets {
            let lift = LiftSet(exercise: set.exercise, reps: set.reps, weight: set.weight, completedAt: set.completedAt)
            lift.workout = workout
            context.insert(lift)
        }
        try? context.save()
        return true
    }

    private func ingest(_ sample: MotionSample) {
        trace.append(sample.height)
        if trace.count > traceLength { trace.removeFirst(trace.count - traceLength) }

        if counter.ingest(sample.height) {
            reps = counter.reps
            lastRepAt = sample.time
        } else if let lastRepAt, sample.time.timeIntervalSince(lastRepAt) > autoLogAfter {
            logSet()
        }
    }
}
