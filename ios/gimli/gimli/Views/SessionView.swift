import SwiftUI
import SwiftData

/// The live screen: pick the lift, then lift. Reps count themselves and
/// each set logs itself a few seconds after the bar comes to rest.
struct SessionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var session: SessionModel

    init(source: SensorSource = .demo) {
        _session = State(initialValue: SessionModel(sensor: source.makeSensor()))
    }

    /// "Live · Demo sensor", or the board's connection state until it's streaming.
    private var statusLabel: String {
        if let board = session.sensor as? BLEBarbellSensor, !board.isConnected {
            return board.statusText
        }
        return "Live · \(session.sensorName)"
    }

    var body: some View {
        ZStack {
            MistBackground(deep: true)

            VStack(spacing: 22) {
                topBar
                exercisePicker
                Spacer(minLength: 0)
                repCounter
                MotionTrace(values: session.trace)
                    .frame(height: 70)
                    .padding(.horizontal, 4)
                weightControl
                Spacer(minLength: 0)
                setList
                bottomButtons
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
        }
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
        .sensoryFeedback(.increase, trigger: session.reps) { _, new in new > 0 }
        .sensoryFeedback(.success, trigger: session.loggedSets.count)
        .onAppear { session.start() }
        .onDisappear { session.stop() }
    }

    private var topBar: some View {
        HStack {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.gEmber)
                    .frame(width: 8, height: 8)
                    .shadow(color: .gEmber, radius: 5)
                Text(statusLabel)
                    .font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .glassEffect(.regular, in: .capsule)

            Spacer()

            Text(session.startedAt, style: .timer)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.white.opacity(0.85))
        }
    }

    private var exercisePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Exercise.allCases) { exercise in
                    let selected = exercise == session.exercise
                    Button(exercise.name) {
                        withAnimation(.snappy) { session.exercise = exercise }
                    }
                    .font(.subheadline.weight(selected ? .semibold : .regular))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .foregroundStyle(selected ? Color.gNight : .white)
                    .background(selected ? Color.white : Color.white.opacity(0.14), in: .capsule)
                }
            }
        }
        .scrollClipDisabled()
    }

    private var repCounter: some View {
        VStack(spacing: 0) {
            Text("\(session.reps)")
                .font(.system(size: 150, weight: .ultraLight))
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(session.reps)))
                .animation(.snappy, value: session.reps)
            Text(session.reps == 1 ? "rep" : "reps")
                .font(.title3.weight(.light))
                .foregroundStyle(.white.opacity(0.85))
        }
        .accessibilityElement(children: .combine)
    }

    private var weightControl: some View {
        HStack(spacing: 24) {
            Button { session.adjustWeight(by: -5) } label: {
                Image(systemName: "minus").frame(width: 44, height: 44)
            }
            .glassEffect(.regular, in: .circle)
            .accessibilityLabel("Decrease weight")

            Text("\(session.weight.weightText) lb")
                .font(.title2.weight(.light))
                .monospacedDigit()
                .frame(minWidth: 110)
                .contentTransition(.numericText(value: session.weight))
                .animation(.snappy, value: session.weight)

            Button { session.adjustWeight(by: 5) } label: {
                Image(systemName: "plus").frame(width: 44, height: 44)
            }
            .glassEffect(.regular, in: .circle)
            .accessibilityLabel("Increase weight")
        }
    }

    private var setList: some View {
        VStack(alignment: .leading, spacing: 8) {
            if session.loggedSets.isEmpty {
                Text("Sets log themselves when the bar rests.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(maxWidth: .infinity)
            } else {
                ForEach(Array(session.loggedSets.suffix(3).enumerated()), id: \.element.id) { _, set in
                    HStack {
                        Text(set.exercise.name)
                        Spacer()
                        Text("\(set.reps) × \(set.weight.weightText) lb")
                            .monospacedDigit()
                    }
                    .font(.subheadline)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                Text("\(session.loggedSets.count) sets logged")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .padding(16)
        .glassEffect(.regular, in: .rect(cornerRadius: 22))
        .animation(.snappy, value: session.loggedSets.count)
    }

    private var bottomButtons: some View {
        HStack(spacing: 12) {
            Button("Log set now") { session.logSet() }
                .buttonStyle(.glass)
                .disabled(session.reps == 0)

            Button {
                session.finish(into: context)
                dismiss()
            } label: {
                Text("Finish").frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .tint(.gStone)
        }
        .font(.headline)
        .controlSize(.large)
    }
}

/// A live line of the bar's height over the last few seconds.
struct MotionTrace: View {
    let values: [Double]

    var body: some View {
        Canvas { ctx, size in
            guard values.count > 1 else { return }
            let step = size.width / CGFloat(179)
            let offset = CGFloat(180 - values.count) * step
            var path = Path()
            for (i, v) in values.enumerated() {
                let point = CGPoint(x: offset + CGFloat(i) * step,
                                    y: size.height * (1 - CGFloat(min(max(v, 0), 1))))
                i == 0 ? path.move(to: point) : path.addLine(to: point)
            }
            ctx.stroke(path, with: .color(.white.opacity(0.9)),
                       style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    SessionView()
        .modelContainer(for: [Workout.self, LiftSet.self], inMemory: true)
}
