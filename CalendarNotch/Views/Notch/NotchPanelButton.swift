import AppKit
import SwiftUI

/// AppKit-backed click target — SwiftUI Button fails in nonactivating NSPanel notch windows.
struct NotchPanelButton: NSViewRepresentable {
    let action: () -> Void
    var isEnabled: Bool = true

    func makeCoordinator() -> Coordinator {
        Coordinator(action: action)
    }

    func makeNSView(context: Context) -> ClickThroughHostingButton {
        let view = ClickThroughHostingButton()
        view.onClick = { context.coordinator.perform() }
        return view
    }

    func updateNSView(_ nsView: ClickThroughHostingButton, context: Context) {
        nsView.onClick = { context.coordinator.perform() }
        nsView.isEnabled = isEnabled
        context.coordinator.action = action
    }

    final class Coordinator {
        var action: () -> Void

        init(action: @escaping () -> Void) {
            self.action = action
        }

        func perform() {
            action()
        }
    }
}

extension NotchPanelButton {
    static func overlay(action: @escaping () -> Void, isEnabled: Bool = true) -> some View {
        NotchPanelButton(action: action, isEnabled: isEnabled)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

final class ClickThroughHostingButton: NSControl {
    var onClick: (() -> Void)?

    override func mouseDown(with event: NSEvent) {
        guard isEnabled else { return }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
        onClick?()
    }

    override func resetCursorRects() {
        guard isEnabled else { return }
        addCursorRect(bounds, cursor: .pointingHand)
    }
}
