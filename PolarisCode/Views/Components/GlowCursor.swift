import SwiftUI
import AppKit

// MARK: - Custom Glowing Cursor
// AppKit bridge to create a custom cursor with RGB glow halo

struct GlowCursor: NSViewRepresentable {
    var color: NSColor
    var size: CGFloat = 24

    func makeNSView(context: Context) -> NSView {
        let view = CursorHostView()
        view.cursorColor = color
        view.cursorSize = size
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        guard let host = nsView as? CursorHostView else { return }
        host.cursorColor = color
        host.cursorSize = size
    }
}

// MARK: - Cursor Host View
private class CursorHostView: NSView {
    var cursorColor: NSColor = .systemPurple
    var cursorSize: CGFloat = 24
    private var trackingArea: NSTrackingArea?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let existing = trackingArea {
            removeTrackingArea(existing)
        }
        let options: NSTrackingArea.Options = [
            .mouseEnteredAndExited,
            .mouseMoved,
            .activeInActiveApp,
            .inVisibleRect,
        ]
        trackingArea = NSTrackingArea(rect: bounds, options: options, owner: self, userInfo: nil)
        if let trackingArea {
            addTrackingArea(trackingArea)
        }
    }

    override func mouseEntered(with event: NSEvent) {
        setCustomCursor()
    }

    override func mouseExited(with event: NSEvent) {
        NSCursor.arrow.set()
    }

    override func mouseMoved(with event: NSEvent) {
        // Redraw glow at new position
        setCustomCursor()
    }

    private func setCustomCursor() {
        let image = createCursorImage()
        let cursor = NSCursor(image: image, hotSpot: NSPoint(x: image.size.width / 2, y: image.size.height / 2))
        cursor.set()
    }

    private func createCursorImage() -> NSImage {
        let totalSize = NSSize(width: cursorSize * 2, height: cursorSize * 2)
        let image = NSImage(size: totalSize)

        image.lockFocus()
        defer { image.unlockFocus() }

        guard let ctx = NSGraphicsContext.current?.cgContext else { return image }

        // Outer glow halo
        let center = CGPoint(x: totalSize.width / 2, y: totalSize.height / 2)

        // Multiple glow layers
        for i in stride(from: 3, through: 0, by: -1) {
            let radius = cursorSize * 0.5 + CGFloat(i) * 1.5
            let alpha = 0.15 / CGFloat(i + 1)

            ctx.setFillColor(cursorColor.withAlphaComponent(alpha).cgColor)
            ctx.fillEllipse(in: CGRect(
                x: center.x - radius,
                y: center.y - radius,
                width: radius * 2,
                height: radius * 2
            ))
        }

        // Core dot
        let coreRadius: CGFloat = 4
        ctx.setFillColor(cursorColor.withAlphaComponent(0.9).cgColor)
        ctx.fillEllipse(in: CGRect(
            x: center.x - coreRadius,
            y: center.y - coreRadius,
            width: coreRadius * 2,
            height: coreRadius * 2
        ))

        // White center point
        let pointRadius: CGFloat = 1.5
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fillEllipse(in: CGRect(
            x: center.x - pointRadius,
            y: center.y - pointRadius,
            width: pointRadius * 2,
            height: pointRadius * 2
        ))

        return image
    }
}

// MARK: - View Modifier for Easy Cursor Application
struct GlowCursorModifier: ViewModifier {
    var color: Color = .accentPrimary

    func body(content: Content) -> some View {
        content
            .overlay {
                GlowCursor(color: NSColor(color), size: 20)
                    .allowsHitTesting(false)
            }
    }
}

extension View {
    /// Apply custom glowing cursor to a view
    func glowCursor(_ color: Color = .accentPrimary) -> some View {
        modifier(GlowCursorModifier(color: color))
    }
}

// MARK: - NSColor from SwiftUI Color
extension NSColor {
    convenience init(_ color: Color) {
        // Resolve the SwiftUI Color to get components
        let resolved = color.resolve(in: .init())
        self.init(
            red: CGFloat(resolved.red),
            green: CGFloat(resolved.green),
            blue: CGFloat(resolved.blue),
            alpha: CGFloat(resolved.opacity)
        )
    }
}
