import AppKit

func drawIcon(size: CGFloat) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()

    let rect = NSRect(x: 0, y: 0, width: size, height: size)
    let bg = NSBezierPath(
        roundedRect: rect.insetBy(dx: size * 0.05, dy: size * 0.05),
        xRadius: size * 0.225,
        yRadius: size * 0.225
    )
    let gradient = NSGradient(
        starting: NSColor(calibratedRed: 0.36, green: 0.38, blue: 0.95, alpha: 1),
        ending: NSColor(calibratedRed: 0.20, green: 0.22, blue: 0.55, alpha: 1)
    )
    gradient?.draw(in: bg, angle: -90)

    let cap = NSRect(
        x: size * 0.24, y: size * 0.26,
        width: size * 0.52, height: size * 0.46
    )
    NSColor(calibratedWhite: 0.98, alpha: 1).setFill()
    NSBezierPath(roundedRect: cap, xRadius: size * 0.08, yRadius: size * 0.08).fill()

    let capTop = NSRect(
        x: size * 0.28, y: size * 0.36,
        width: size * 0.44, height: size * 0.34
    )
    NSColor(calibratedWhite: 1.0, alpha: 1).setFill()
    NSBezierPath(roundedRect: capTop, xRadius: size * 0.055, yRadius: size * 0.055).fill()

    let bolt = NSBezierPath()
    bolt.move(to: NSPoint(x: size * 0.545, y: size * 0.635))
    bolt.line(to: NSPoint(x: size * 0.415, y: size * 0.485))
    bolt.line(to: NSPoint(x: size * 0.505, y: size * 0.485))
    bolt.line(to: NSPoint(x: size * 0.455, y: size * 0.365))
    bolt.line(to: NSPoint(x: size * 0.585, y: size * 0.515))
    bolt.line(to: NSPoint(x: size * 0.495, y: size * 0.515))
    bolt.close()
    NSColor(calibratedRed: 0.36, green: 0.38, blue: 0.95, alpha: 1).setFill()
    bolt.fill()

    image.unlockFocus()
    return image
}

func writePNG(_ image: NSImage, pixels: Int, to path: String) throws {
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixels,
        pixelsHigh: pixels,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        throw NSError(domain: "Icon", code: 1)
    }

    bitmap.size = NSSize(width: pixels, height: pixels)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    image.draw(in: NSRect(x: 0, y: 0, width: pixels, height: pixels))
    NSGraphicsContext.restoreGraphicsState()

    guard let data = bitmap.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "Icon", code: 2)
    }
    try data.write(to: URL(fileURLWithPath: path))
}

let outputDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.iconset"
try FileManager.default.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

let specs: [(name: String, pixels: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for spec in specs {
    try writePNG(drawIcon(size: CGFloat(spec.pixels)), pixels: spec.pixels, to: "\(outputDir)/\(spec.name)")
}

print("wrote \(specs.count) icons to \(outputDir)")
