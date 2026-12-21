import Foundation

/// One packet from the prototype board (firmware/prototype-bno08x):
/// 40 bytes = 10 little-endian Float32s.
struct IMUReading {
    var time: Date
    /// Orientation quaternion: i, j, k, real.
    var qi: Double, qj: Double, qk: Double, qr: Double
    /// Linear acceleration (gravity removed), sensor frame, m/s².
    var ax: Double, ay: Double, az: Double
    /// Rotation rate, rad/s.
    var gx: Double, gy: Double, gz: Double

    init?(packet: Data, time: Date = .now) {
        guard packet.count == 40 else { return nil }
        var v = [Double](repeating: 0, count: 10)
        packet.withUnsafeBytes { raw in
            for i in 0..<10 {
                let bits = raw.loadUnaligned(fromByteOffset: i * 4, as: UInt32.self)
                v[i] = Double(Float(bitPattern: UInt32(littleEndian: bits)))
            }
        }
        self.time = time
        (qi, qj, qk, qr) = (v[0], v[1], v[2], v[3])
        (ax, ay, az) = (v[4], v[5], v[6])
        (gx, gy, gz) = (v[7], v[8], v[9])
    }

    /// Acceleration along world "up", by rotating the sensor-frame vector with the quaternion.
    var verticalAcceleration: Double {
        // v' = v + 2w(q × v) + 2 q × (q × v), z component only.
        let (x, y, z, w) = (qi, qj, qk, qr)
        let tx = 2 * (y * az - z * ay)
        let ty = 2 * (z * ax - x * az)
        let tz = 2 * (x * ay - y * ax)
        return az + w * tz + (x * ty - y * tx)
    }

    /// Roll, pitch, yaw in degrees (for the test screen).
    var eulerDegrees: (roll: Double, pitch: Double, yaw: Double) {
        let (x, y, z, w) = (qi, qj, qk, qr)
        let roll = atan2(2 * (w * x + y * z), 1 - 2 * (x * x + y * y))
        let pitch = asin(max(-1, min(1, 2 * (w * y - z * x))))
        let yaw = atan2(2 * (w * z + x * y), 1 - 2 * (y * y + z * z))
        let d = 180 / Double.pi
        return (roll * d, pitch * d, yaw * d)
    }

    var rotationSpeed: Double { (gx * gx + gy * gy + gz * gz).squareRoot() }
}

/// Turns raw readings into the 0…1 bar height the rep counter uses.
///
/// First pass, to be tuned with recorded data: smooth the vertical acceleration,
/// integrate twice with leaks so drift dies out, then scale the last ~3 s of
/// bar position to 0…1. When the bar barely moves, it reports 0.5 so no rep counts.
struct MotionProcessor {
    private(set) var smoothedAccel = 0.0
    private(set) var velocity = 0.0
    private(set) var position = 0.0
    private(set) var range = 0.0
    private var lastTime: Date?
    private var history: [(time: Date, position: Double)] = []

    /// Smaller = smoother acceleration (0…1).
    var smoothing = 0.3
    /// Bar travel (m) below which we treat the bar as still.
    var minimumTravel = 0.08
    var window: TimeInterval = 3

    mutating func height(for reading: IMUReading) -> Double {
        let dt = lastTime.map { min(max(reading.time.timeIntervalSince($0), 0.002), 0.1) } ?? 0.01
        lastTime = reading.time

        smoothedAccel += smoothing * (reading.verticalAcceleration - smoothedAccel)
        velocity = (velocity + smoothedAccel * dt) * 0.98
        position = (position + velocity * dt) * 0.995

        history.append((reading.time, position))
        history.removeAll { reading.time.timeIntervalSince($0.time) > window }

        let positions = history.map(\.position)
        guard let low = positions.min(), let high = positions.max() else { return 0.5 }
        range = high - low
        guard range >= minimumTravel else { return 0.5 }
        return (position - low) / range
    }
}
