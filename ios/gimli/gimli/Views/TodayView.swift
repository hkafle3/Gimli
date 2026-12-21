import SwiftUI
import SwiftData

struct TodayView: View {
    @Query(sort: \Workout.date, order: .reverse) private var workouts: [Workout]
    @State private var showingSession = false
    @State private var showingSensorTest = false
    @AppStorage("sensorSource") private var source: SensorSource = .demo

    private var thisWeek: [Workout] {
        let start = Calendar.current.dateInterval(of: .weekOfYear, for: .now)?.start ?? .distantPast
        return workouts.filter { $0.date >= start }
    }

    var body: some View {
        ZStack {
            MistBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    header

                    Text("every rep, counted.")
                        .font(.system(size: 30, weight: .light))
                        .foregroundStyle(.white)
                        .lineSpacing(2)
                        .padding(.top, 24)

                    sensorCard

                    Button {
                        showingSession = true
                    } label: {
                        Label("Begin session", systemImage: "figure.strengthtraining.traditional")
                            .font(.title3.weight(.medium))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color(hex: 0x3D6580))

                    weekCard

                    if let last = workouts.first {
                        lastWorkoutCard(last)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 40)
            }
        }
        .fullScreenCover(isPresented: $showingSession) {
            SessionView(source: source)
        }
        .sheet(isPresented: $showingSensorTest) {
            SensorTestView()
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            GimliWordmark()
                .fill(.white)
                .frame(width: 118, height: 66)
                .accessibilityLabel("gimli")
            Spacer()
            Text(Date.now, format: .dateTime.weekday(.wide).day().month())
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(.top, 12)
    }

    private var sensorCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    Circle()
                        .fill(Color.gEmber)
                        .frame(width: 9, height: 9)
                        .shadow(color: .gEmber, radius: 6)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Barbell sensor")
                            .font(.headline)
                        Text(source == .demo ? "Demo: simulated lifts" : "Prototype board over Bluetooth")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Picker("Sensor", selection: $source) {
                    ForEach(SensorSource.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                if source == .board {
                    Button("Test sensor") { showingSensorTest = true }
                        .buttonStyle(.glass)
                }
            }
        }
    }

    private var weekCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("This week")
                    .font(.headline)
                HStack {
                    stat("\(thisWeek.count)", "workouts")
                    Spacer()
                    stat("\(thisWeek.reduce(0) { $0 + $1.sets.count })", "sets")
                    Spacer()
                    stat("\(thisWeek.reduce(0) { $0 + $1.totalReps })", "reps")
                    Spacer()
                    stat(thisWeek.reduce(0) { $0 + $1.volume }.formatted(.number.notation(.compactName)), "lb moved")
                }
            }
        }
    }

    private func lastWorkoutCard(_ workout: Workout) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 6) {
                Text("Last session")
                    .font(.headline)
                Text(workout.date, format: .dateTime.weekday(.wide).hour().minute())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(workout.exercises.map(\.name).joined(separator: " · "))
                    .font(.subheadline)
                Text("\(workout.sets.count) sets · \(workout.totalReps) reps")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 28, weight: .light))
                .contentTransition(.numericText())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    TodayView()
        .modelContainer(for: [Workout.self, LiftSet.self], inMemory: true)
}
