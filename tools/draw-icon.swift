// Draws the icon of the app in its three versions (light, dark, tinted) into App/Assets.xcassets. Change it here, never in
// the pictures. Run from the root of the project: swift tools/draw-icon.swift
import AppKit

let size = 1024
let folder = "App/Assets.xcassets/AppIcon.appiconset"
let space = CGColorSpace(name: CGColorSpace.sRGB)!

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    let parts = [16, 8, 0].map { CGFloat((hex >> $0) & 0xFF) / 255 }
    return CGColor(colorSpace: space, components: parts + [alpha])!
}

struct Version {
    let file: String
    /// From top to bottom. None: iOS draws its own behind.
    let background: [CGColor]?
    let track: CGColor
    /// Along the dial, from slow to fast.
    let dial: [CGColor]
    let needle: CGColor
}

let versions = [
    Version(
        file: "icon.png", background: [color(0x1B2A4A), color(0x0A1020)], track: color(0xFFFFFF, 0.14),
        dial: [color(0x2EE6C5), color(0x35A7FF), color(0x7B6CFF)], needle: color(0xFFFFFF)),
    Version(
        file: "icon-dark.png", background: nil, track: color(0xFFFFFF, 0.16),
        dial: [color(0x2EE6C5), color(0x35A7FF), color(0x7B6CFF)], needle: color(0xFFFFFF)),
    Version(
        file: "icon-tinted.png", background: nil, track: color(0xFFFFFF, 0.22),
        dial: [color(0xB0B0B0), color(0xE0E0E0)], needle: color(0xFFFFFF)),
]

/// Degrees, counterclockwise from the right: the dial opens at the bottom.
let slowest = 215.0
let fastest = -35.0
let shown = 42.0
let center = CGPoint(x: 512, y: 452)
let radius = 318.0
let width = 92.0

func point(at degrees: Double, _ distance: Double) -> CGPoint {
    let angle = degrees * .pi / 180
    return CGPoint(x: center.x + distance * cos(angle), y: center.y + distance * sin(angle))
}

func arc(from start: Double, to end: Double) -> CGPath {
    let path = CGMutablePath()
    path.addArc(
        center: center, radius: radius, startAngle: start * .pi / 180, endAngle: end * .pi / 180, clockwise: true)
    return path.copy(strokingWithWidth: width, lineCap: .round, lineJoin: .round, miterLimit: 1)
}

func draw(_ version: Version) -> CGImage {
    // Without a background the picture keeps its transparency; with one it must have none.
    let alpha: CGImageAlphaInfo = version.background == nil ? .premultipliedLast : .noneSkipLast
    let context = CGContext(
        data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: space,
        bitmapInfo: alpha.rawValue)!
    if let background = version.background {
        context.drawLinearGradient(
            CGGradient(colorsSpace: space, colors: background as CFArray, locations: nil)!,
            start: CGPoint(x: 0, y: size), end: .zero, options: [])
    }
    context.setFillColor(version.track)
    context.addPath(arc(from: slowest, to: fastest))
    context.fillPath()

    context.saveGState()
    context.addPath(arc(from: slowest, to: shown))
    context.clip()
    context.drawLinearGradient(
        CGGradient(colorsSpace: space, colors: version.dial as CFArray, locations: nil)!,
        start: CGPoint(x: center.x - radius, y: center.y),
        end: CGPoint(x: center.x + radius, y: center.y + radius * 0.6),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    context.restoreGState()

    let hub = 58.0
    let tip = 11.0
    let needle = CGMutablePath()
    needle.move(to: point(at: shown + 90, hub * 0.62))
    let end = point(at: shown, 236)
    needle.addArc(
        center: end, radius: tip, startAngle: (shown + 90) * .pi / 180, endAngle: (shown - 90) * .pi / 180,
        clockwise: true)
    needle.addLine(to: point(at: shown - 90, hub * 0.62))
    needle.closeSubpath()
    context.setFillColor(version.needle)
    context.addPath(needle)
    context.fillPath()
    context.fillEllipse(in: CGRect(x: center.x - hub, y: center.y - hub, width: hub * 2, height: hub * 2))
    return context.makeImage()!
}

guard FileManager.default.fileExists(atPath: "App") else {
    print("Run it from the root of the project.")
    exit(2)
}
try FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
for version in versions {
    let picture = NSBitmapImageRep(cgImage: draw(version)).representation(using: .png, properties: [:])!
    try picture.write(to: URL(fileURLWithPath: "\(folder)/\(version.file)"))
}
print("Icon drawn in \(folder)")
