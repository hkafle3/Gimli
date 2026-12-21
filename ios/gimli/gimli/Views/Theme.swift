import SwiftUI

/// Same palette as the website: mountain mist with a faint forge glow.
extension Color {
    static let gMist  = Color(hex: 0x8FB0C4)
    static let gStone = Color(hex: 0x6F8EA3)
    static let gSage  = Color(hex: 0xA9CBB9)
    static let gEmber = Color(hex: 0xF0C98E)
    static let gPaper = Color(hex: 0xF6F8F8)
    static let gNight = Color(hex: 0x1B2731)

    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

/// Soft, slowly drifting mesh of mist, sage and ember.
struct MistBackground: View {
    /// Deeper colours everywhere, for screens with white text top to bottom.
    var deep = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 20, paused: reduceMotion)) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            let dx = Float(sin(t / 7)) * 0.08
            let dy = Float(cos(t / 9)) * 0.06
            let dark = scheme == .dark
            MeshGradient(
                width: 3, height: 3,
                points: [
                    [0, 0], [0.5, 0], [1, 0],
                    [0, 0.5], [0.5 + dx, 0.45 + dy], [1, 0.5],
                    [0, 1], [0.5, 1], [1, 1]
                ],
                colors: dark ? Self.night : deep ? Self.deepDay : Self.day
            )
        }
        .ignoresSafeArea()
    }

    private static let night: [Color] = [
        Color(hex: 0x0F1519), Color(hex: 0x2E4D63), Color(hex: 0x0F1519),
        Color(hex: 0x2F5547), Color(hex: 0x3D6580), Color(hex: 0x2E4D63),
        Color(hex: 0x0F1519), Color(hex: 0x6B5A40), Color(hex: 0x0F1519)
    ]

    private static let day: [Color] = [
        .gPaper, .gMist, .gPaper,
        .gSage, .gStone, .gMist,
        .gPaper, .gEmber.opacity(0.7), .gPaper
    ]

    private static let deepDay: [Color] = [
        .gMist, .gStone, .gMist,
        Color(hex: 0x7FA894), .gStone, Color(hex: 0x5F8196),
        Color(hex: 0x5F8196), Color(hex: 0xB08D62), .gStone
    ]
}

/// The Gimli mark: a double-bit axe head on a short haft (matches the website favicon).
struct AxeMark: Shape {
    func path(in rect: CGRect) -> Path {
        // Drawn in a 46 × 61 box: x from -23 to 23, y from -21 to 40.
        let s = min(rect.width / 46, rect.height / 61)
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.midX + x * s, y: rect.midY + (y - 9.5) * s)
        }
        var path = Path()
        for side in [-1.0, 1.0] as [CGFloat] {
            path.move(to: p(3 * side, -4))
            path.addCurve(to: p(12.5 * side, -16), control1: p(8 * side, -4.5), control2: p(11 * side, -9))
            path.addQuadCurve(to: p(12.5 * side, 16), control: p(23 * side, 0))
            path.addCurve(to: p(3 * side, 4), control1: p(11 * side, 9), control2: p(8 * side, 4.5))
            path.closeSubpath()
        }
        path.addRect(CGRect(origin: p(-3, -21), size: CGSize(width: 6 * s, height: 61 * s)))
        return path
    }
}

/// Glass card used across the app.
struct GlassCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassEffect(.regular, in: .rect(cornerRadius: 26))
    }
}

extension Double {
    /// "95" or "97.5"
    var weightText: String {
        formatted(.number.precision(.fractionLength(0...1)))
    }
}
