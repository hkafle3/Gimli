import Foundation

/// Counts a rep each time the bar goes down past `low` and comes back up past `high`.
/// The two thresholds (hysteresis) stop sensor noise near one line from counting twice.
/// This is the simple baseline the trained model will replace.
struct RepCounter {
    var low = 0.25
    var high = 0.8
    private(set) var reps = 0
    private var reachedBottom = false

    /// Returns true when this sample completes a rep.
    mutating func ingest(_ height: Double) -> Bool {
        if height < low {
            reachedBottom = true
        } else if reachedBottom && height > high {
            reachedBottom = false
            reps += 1
            return true
        }
        return false
    }

    mutating func reset() {
        reps = 0
        reachedBottom = false
    }
}
