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

/// The Gimli wordmark, drawn exactly like the website's: thin geometric letters
/// with a double-bit axe for each i's dot. Use `.fill(...)`; keep a ~1.8 : 1 frame.
struct GimliWordmark: Shape {
    /// Stroke weight in wordmark units (the website uses 9 at large sizes; thicker reads better small).
    var weight: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        // Drawn in the website's SVG space: viewBox -12 14 462 256.
        var letters = Path()
        letters.addEllipse(in: CGRect(x: 0, y: 100, width: 100, height: 100))           // g bowl
        letters.move(to: CGPoint(x: 100, y: 100))                                         // g stem + hook
        letters.addLine(to: CGPoint(x: 100, y: 212))
        letters.addArc(center: CGPoint(x: 55.92, y: 214.84), radius: 46,
                       startAngle: .degrees(-3.7), endAngle: .degrees(164), clockwise: false)
        letters.move(to: CGPoint(x: 145, y: 100)); letters.addLine(to: CGPoint(x: 145, y: 200))   // i
        letters.move(to: CGPoint(x: 185, y: 200)); letters.addLine(to: CGPoint(x: 185, y: 100))   // m
        letters.move(to: CGPoint(x: 185, y: 140))
        letters.addArc(center: CGPoint(x: 225, y: 140), radius: 40, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        letters.addLine(to: CGPoint(x: 265, y: 200))
        letters.move(to: CGPoint(x: 265, y: 140))
        letters.addArc(center: CGPoint(x: 305, y: 140), radius: 40, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        letters.addLine(to: CGPoint(x: 345, y: 200))
        letters.move(to: CGPoint(x: 385, y: 20)); letters.addLine(to: CGPoint(x: 385, y: 200))    // l
        letters.move(to: CGPoint(x: 425, y: 100)); letters.addLine(to: CGPoint(x: 425, y: 200))   // i

        var mark = letters.strokedPath(StrokeStyle(lineWidth: weight, lineCap: .butt))
        mark.addPath(Self.axe, transform: CGAffineTransform(translationX: 145, y: 60))
        mark.addPath(Self.axe, transform: CGAffineTransform(translationX: 425, y: 60))

        let s = min(rect.width / 462, rect.height / 256)
        let dx = rect.midX - 462 * s / 2, dy = rect.midY - 256 * s / 2
        return mark.applying(
            CGAffineTransform(translationX: 12, y: -14)
                .concatenating(CGAffineTransform(scaleX: s, y: s))
                .concatenating(CGAffineTransform(translationX: dx, y: dy))
        )
    }

    /// Double-bit axe head on a short haft, centred on the i's stem.
    static let axe: Path = {
        var p = Path()
        for side in [-1.0, 1.0] as [CGFloat] {
            p.move(to: CGPoint(x: 3 * side, y: -4))
            p.addCurve(to: CGPoint(x: 12.5 * side, y: -16), control1: CGPoint(x: 8 * side, y: -4.5), control2: CGPoint(x: 11 * side, y: -9))
            p.addQuadCurve(to: CGPoint(x: 12.5 * side, y: 16), control: CGPoint(x: 23 * side, y: 0))
            p.addCurve(to: CGPoint(x: 3 * side, y: 4), control1: CGPoint(x: 11 * side, y: 9), control2: CGPoint(x: 8 * side, y: 4.5))
            p.closeSubpath()
        }
        p.addRect(CGRect(x: -3, y: -21, width: 6, height: 33))
        return p
    }()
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
