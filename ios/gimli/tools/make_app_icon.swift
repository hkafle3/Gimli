// Renders the Gimli app icon (1024 × 1024): the wordmark's axe on the website's night palette.
// Run: swift tools/make_app_icon.swift gimli/Assets.xcassets/AppIcon.appiconset/AppIcon.png
import AppKit
import CoreGraphics

let size = 1024
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.png"
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                    space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
// Flip so y goes down, like the SVG.
ctx.translateBy(x: 0, y: CGFloat(size)); ctx.scaleBy(x: 1, y: -1)

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [CGFloat((hex >> 16) & 0xFF) / 255, CGFloat((hex >> 8) & 0xFF) / 255, CGFloat(hex & 0xFF) / 255, a])!
}
func glow(_ hex: UInt32, _ alpha: CGFloat, at c: CGPoint, radius r: CGFloat) {
    let g = CGGradient(colorsSpace: space, colors: [rgb(hex, alpha), rgb(hex, 0)] as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(g, startCenter: c, startRadius: 0, endCenter: c, endRadius: r, options: [])
}

// Night sky: deep slate base, then soft glows (same colours as the website's dark mode).
ctx.setFillColor(rgb(0x0F1519)); ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))
glow(0x3D6580, 0.95, at: CGPoint(x: 560, y: 380), radius: 720)
glow(0x2E4D63, 0.80, at: CGPoint(x: 860, y: 200), radius: 520)
glow(0x2F5547, 0.85, at: CGPoint(x: 160, y: 760), radius: 560)
glow(0xD9A25E, 0.45, at: CGPoint(x: 600, y: 960), radius: 420)

// The axe from the wordmark's i (short haft). Path units: x -23…23, y -21…16, centred at (0, -2.5).
let scale: CGFloat = 13
ctx.translateBy(x: 512, y: 512 + 2.5 * scale)
ctx.scaleBy(x: scale, y: scale)
let axe = CGMutablePath()
for side: CGFloat in [-1, 1] {
    axe.move(to: CGPoint(x: 3 * side, y: -4))
    axe.addCurve(to: CGPoint(x: 12.5 * side, y: -16), control1: CGPoint(x: 8 * side, y: -4.5), control2: CGPoint(x: 11 * side, y: -9))
    axe.addQuadCurve(to: CGPoint(x: 12.5 * side, y: 16), control: CGPoint(x: 23 * side, y: 0))
    axe.addCurve(to: CGPoint(x: 3 * side, y: 4), control1: CGPoint(x: 11 * side, y: 9), control2: CGPoint(x: 8 * side, y: 4.5))
    axe.closeSubpath()
}
axe.addRect(CGRect(x: -3, y: -21, width: 6, height: 33))
ctx.addPath(axe)
ctx.setFillColor(rgb(0xFFFFFF))
ctx.fillPath()

let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
