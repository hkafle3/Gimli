import Foundation

/// One reading from the bar. `height` is the bar's normalised vertical position
/// (1 = lockout, 0 = bottom of the rep). The real sensor will derive this from its IMU.
struct MotionSample {
    let time: Date
    let height: Double
}

/// Anything that streams bar motion: the mock below today, the Bluetooth sensor later.
protocol BarbellSensor: AnyObject {
    var displayName: String { get }
    func start(onSample: @escaping (MotionSample) -> Void)
    func stop()
}

/// Simulates a lifter doing sets of 5–8 reps with rests in between,
/// so the app can be designed and tested before the hardware exists.
final class MockBarbellSensor: BarbellSensor {
    let displayName = "Demo sensor"

    private var task: Task<Void, Never>?
    private let hz = 30.0
    private let repDuration = 3.2      // seconds per rep
    private let restDuration = 9.0     // seconds between sets

    func start(onSample: @escaping (MotionSample) -> Void) {
        stop()
        task = Task { [hz, repDuration, restDuration] in
            var elapsed = 0.0
            var repsThisSet = Int.random(in: 5...8)
            var phaseStart = 0.0
            var resting = false

            while !Task.isCancelled {
                let t = elapsed - phaseStart
                var height = 1.0

                if resting {
                    if t >= restDuration {
                        resting = false
                        phaseStart = elapsed
                        repsThisSet = Int.random(in: 5...8)
                    }
                } else {
                    let repIndex = Int(t / repDuration)
                    if repIndex >= repsThisSet {
                        resting = true
                        phaseStart = elapsed
                    } else {
                        height = Self.repHeight(at: t.truncatingRemainder(dividingBy: repDuration))
                    }
                }

                height += Double.random(in: -0.015...0.015)
                onSample(MotionSample(time: .now, height: height))

                try? await Task.sleep(for: .seconds(1 / hz))
                elapsed += 1 / hz
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }

    /// Hold at the top, lower slowly, pause, press up: one 3.2 s rep.
    private static func repHeight(at t: Double) -> Double {
        func ease(_ x: Double) -> Double { 0.5 - 0.5 * cos(.pi * min(max(x, 0), 1)) }
        switch t {
        case ..<0.6: return 1
        case ..<2.0: return 1 - ease((t - 0.6) / 1.4)
        case ..<2.3: return 0
        default:     return ease((t - 2.3) / 0.9)
        }
    }
}
