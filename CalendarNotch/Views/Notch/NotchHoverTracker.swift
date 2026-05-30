import AppKit
import SwiftUI

struct NotchHoverTracker: NSViewRepresentable {
    let onHoverChange: (Bool) -> Void
    var onClick: (() -> Void)?

    func makeNSView(context: Context) -> NotchHoverTrackingView {
        let view = NotchHoverTrackingView()
        view.onHoverChange = onHoverChange
        view.onClick = onClick
        return view
    }

    func updateNSView(_ nsView: NotchHoverTrackingView, context: Context) {
        nsView.onHoverChange = onHoverChange
        nsView.onClick = onClick
    }
}

final class NotchHoverTrackingView: NSView {
    var onHoverChange: ((Bool) -> Void)?
    var onClick: (() -> Void)?
    private var trackingArea: NSTrackingArea?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea {
            removeTrackingArea(trackingArea)
        }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect, .enabledDuringMouseDrag],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        trackingArea = area
    }

    override func mouseEntered(with event: NSEvent) {
        onHoverChange?(true)
    }

    override func mouseExited(with event: NSEvent) {
        onHoverChange?(false)
    }
}
