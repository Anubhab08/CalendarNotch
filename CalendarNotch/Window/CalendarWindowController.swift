import AppKit
import SwiftUI

@MainActor
final class CalendarWindowController: NSWindowController {
    static let shared = CalendarWindowController()

    private let viewModel = CalendarViewModel()

    private init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1100, height: 720),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Calendar"
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.backgroundColor = NSColor(DesignTokens.background)
        window.isReleasedWhenClosed = false
        window.center()

        super.init(window: window)

        let content = CalendarWindowView(viewModel: viewModel)
        window.contentView = NSHostingView(rootView: content)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func open(with date: Date) {
        viewModel.selectedDate = date
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
