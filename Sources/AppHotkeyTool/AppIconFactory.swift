import AppKit

/// Draws the runtime app icon even when launched via `swift run`
/// (no bundle / no AppIcon.icns). The same drawing is reused by
/// scripts/generate_icon.swift for packaging into AppIcon.icns.
enum AppIconFactory {
    static func makeIcon(size: CGFloat = 512) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size))
        image.lockFocus()
        draw(in: NSRect(x: 0, y: 0, width: size, height: size))
        image.unlockFocus()
        image.isTemplate = false
        return image
    }

    /// Shared drawing so runtime and exported PNGs stay identical.
    static func draw(in rect: NSRect) {
        let size = rect.width

        // Rounded squircle background with a soft indigo gradient.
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

        // A keycap sitting in the middle.
        let cap = NSRect(
            x: size * 0.24, y: size * 0.26,
            width: size * 0.52, height: size * 0.46
        )
        let capPath = NSBezierPath(roundedRect: cap, xRadius: size * 0.08, yRadius: size * 0.08)
        NSColor(calibratedWhite: 0.98, alpha: 1).setFill()
        capPath.fill()

        // Inner top face of the keycap for a subtle 3D feel.
        let capTop = NSRect(
            x: size * 0.28, y: size * 0.36,
            width: size * 0.44, height: size * 0.34
        )
        NSColor(calibratedWhite: 1.0, alpha: 1).setFill()
        NSBezierPath(roundedRect: capTop, xRadius: size * 0.055, yRadius: size * 0.055).fill()

        // Lightning bolt on the keycap: "instant" app switch.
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
    }
}
