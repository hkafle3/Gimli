import SwiftUI

/// Which sensor a session uses. Remembered between launches.
enum SensorSource: String, CaseIterable, Identifiable {
    case demo, board
    var id: String { rawValue }
    var title: String { self == .demo ? "Demo" : "Prototype board" }

    func makeSensor() -> BarbellSensor {
        self == .demo ? MockBarbellSensor() : BLEBarbellSensor()
    }
}

/// Live view of the prototype board: connection, raw readings and the filtered bar height.
struct SensorTestView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var sensor = BLEBarbellSensor()
    @State private var trace: [Double] = []

    var body: some View {
        NavigationStack {
            ZStack {
                MistBackground(deep: true)

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        statusCard
                        if let reading = sensor.latest {
                            heightCard
                            readingsCard(reading)
                        } else {
                            howToCard
                        }
                    }
                    .padding(22)
                }
            }
            .navigationTitle("Sensor test")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .onAppear {
            sensor.start { sample in
                trace.append(sample.height)
                if trace.count > 180 { trace.removeFirst(trace.count - 180) }
            }
        }
        .onDisappear { sensor.stop() }
    }

    private var statusCard: some View {
        GlassCard {
            HStack(spacing: 14) {
                Circle()
                    .fill(sensor.isConnected ? Color.green : Color.gEmber)
                    .frame(width: 9, height: 9)
                VStack(alignment: .leading, spacing: 2) {
                    Text(sensor.statusText).font(.headline)
                    Text(sensor.isConnected ? "\(sensor.packetsPerSecond) readings per second" : BLEBarbellSensor.deviceName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
        }
    }

    private var howToCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Turn the board on").font(.headline)
                Text("Power it over USB or battery and keep it near your phone. There's nothing to pair in Settings: Gimli finds it by name.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var heightCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Bar height (filtered)").font(.headline)
                MotionTrace(values: trace)
                    .frame(height: 90)
                Text("Move the board up and down. Reps count when the line swings from bottom to top.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func readingsCard(_ r: IMUReading) -> some View {
        let e = r.eulerDegrees
        return GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Live readings").font(.headline)
                row("Roll · pitch · yaw", String(format: "%+.0f° %+.0f° %+.0f°", e.roll, e.pitch, e.yaw))
                row("Vertical acceleration", String(format: "%+.2f m/s²", r.verticalAcceleration))
                row("Linear acceleration", String(format: "%+.2f %+.2f %+.2f", r.ax, r.ay, r.az))
                row("Rotation speed", String(format: "%.2f rad/s", r.rotationSpeed))
            }
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).monospacedDigit()
        }
        .font(.subheadline)
    }
}

#Preview {
    SensorTestView()
}
