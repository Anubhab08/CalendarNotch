import AppKit
import SwiftUI
import Combine

@MainActor
final class NotchWindowController {
    static let shared = NotchWindowController()

    private var panel: NSPanel?
    private var hostingView: NotchHostingView?
    private let viewModel = NotchViewModel()
    private var outsideClickMonitor: Any?
    private var localClickMonitor: Any?
    private var escapeKeyMonitor: Any?
    private var windowKeyObserver: NSObjectProtocol?
    private var appActivationObserver: NSObjectProtocol?
    private var cancellables = Set<AnyCancellable>()

    private init() {}

    func show() {
        guard panel == nil else { return }

        NotchGeometry.shared = NotchGeometry.detect()

        guard NotchGeometry.shared.hasNotch else {
            print("CalendarNotch: No notch detected on primary display. Not showing panel.")
            return
        }

        let hosting = NotchHostingView(rootView: AnyView(NotchView(viewModel: viewModel)))
        hosting.viewModel = viewModel
        self.hostingView = hosting

        let geometry = NotchGeometry.shared
        let panelFrame = frame(
            for: DesignTokens.notchExpandedWidth,
            height: DesignTokens.notchExpandedHeight,
            geometry: geometry
        )

        hosting.frame = NSRect(origin: .zero, size: panelFrame.size)

        let panel = NotchPanel(
            contentRect: panelFrame,
            styleMask: [.nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        panel.isFloatingPanel = true
        panel.level = .screenSaver
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.titlebarAppearsTransparent = true
        panel.titleVisibility = .hidden
        panel.isMovable = false
        panel.contentView = hosting
        panel.becomesKeyOnlyIfNeeded = true
        panel.acceptsMouseMovedEvents = true

        panel.setFrame(panelFrame, display: true)
        panel.orderFrontRegardless()

        self.panel = panel

        viewModel.$phase
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] phase in
                self?.handlePhaseChange(phase)
            }
            .store(in: &cancellables)

        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.repositionPanel()
        }
    }

    private func handlePhaseChange(_ phase: NotchExpansionPhase) {
        updateInteractionMonitors(for: phase)

        guard let panel else { return }

        switch phase {
        case .expanded:
            NSApp.activate(ignoringOtherApps: true)
            panel.makeKeyAndOrderFront(nil)
        case .collapsed:
            panel.orderFrontRegardless()
        case .expanding, .collapsing:
            break
        }
    }

    private func repositionPanel() {
        guard let panel else { return }

        NotchGeometry.shared = NotchGeometry.detect()
        guard NotchGeometry.shared.hasNotch else { return }

        let newFrame = frame(
            for: DesignTokens.notchExpandedWidth,
            height: DesignTokens.notchExpandedHeight,
            geometry: NotchGeometry.shared
        )
        panel.setFrame(newFrame, display: true)
    }

    private func frame(for width: CGFloat, height: CGFloat, geometry: NotchGeometry) -> NSRect {
        let x = geometry.centerX - width / 2
        let y = geometry.screenTopY - height
        return NSRect(x: x, y: y, width: width, height: height)
    }

    private func updateInteractionMonitors(for phase: NotchExpansionPhase) {
        removeInteractionMonitors()

        guard phase == .expanded else { return }

        outsideClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            let screenPoint = Self.screenPoint(for: event)
            DispatchQueue.main.async {
                self?.handleOutsideInteraction(at: screenPoint)
            }
        }

        localClickMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            let screenPoint = Self.screenPoint(for: event)
            DispatchQueue.main.async {
                self?.handleOutsideInteraction(at: screenPoint)
            }
            return event
        }

        escapeKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 {
                self?.viewModel.collapse()
                return nil
            }
            return event
        }

        windowKeyObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didBecomeKeyNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            self?.handleWindowBecameKey(notification)
        }

        appActivationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            self?.handleAppActivated(notification)
        }
    }

    private func handleOutsideInteraction(at screenPoint: NSPoint) {
        guard viewModel.phase == .expanded, let panel else { return }

        if panel.frame.contains(screenPoint) {
            if isPointInHeroCollapseRegion(screenPoint, panel: panel) {
                viewModel.collapseFromHeroTap()
            }
            return
        }

        viewModel.collapse()
    }

    private func isPointInHeroCollapseRegion(_ screenPoint: NSPoint, panel: NSPanel) -> Bool {
        let localPoint = panel.convertPoint(fromScreen: screenPoint)
        let hitFrame = viewModel.heroCollapseHitFrame
        guard hitFrame.width > 0, hitFrame.height > 0 else { return false }
        return hitFrame.contains(localPoint)
    }

    private func handleWindowBecameKey(_ notification: Notification) {
        guard viewModel.phase == .expanded else { return }
        guard let window = notification.object as? NSWindow else { return }
        if window !== panel {
            viewModel.collapse()
        }
    }

    private func handleAppActivated(_ notification: Notification) {
        guard viewModel.phase == .expanded else { return }
        guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
        if app.bundleIdentifier != Bundle.main.bundleIdentifier {
            viewModel.collapse()
        }
    }

    private static func screenPoint(for event: NSEvent) -> NSPoint {
        if let window = event.window {
            let rect = window.convertToScreen(NSRect(origin: event.locationInWindow, size: .zero))
            return rect.origin
        }
        return NSEvent.mouseLocation
    }

    private func removeInteractionMonitors() {
        if let monitor = outsideClickMonitor {
            NSEvent.removeMonitor(monitor)
            outsideClickMonitor = nil
        }
        if let monitor = localClickMonitor {
            NSEvent.removeMonitor(monitor)
            localClickMonitor = nil
        }
        if let monitor = escapeKeyMonitor {
            NSEvent.removeMonitor(monitor)
            escapeKeyMonitor = nil
        }
        if let observer = windowKeyObserver {
            NotificationCenter.default.removeObserver(observer)
            windowKeyObserver = nil
        }
        if let observer = appActivationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
            appActivationObserver = nil
        }
    }
}

final class NotchPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

final class NotchHostingView: NSHostingView<AnyView> {
    weak var viewModel: NotchViewModel?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        let point = event.locationInWindow

        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)

        if viewModel?.phase == .expanded, performFocusControlAction(at: point) {
            return
        }

        super.mouseDown(with: event)
    }

    private func performFocusControlAction(at point: NSPoint) -> Bool {
        guard let regions = viewModel?.focusControlRegions, !regions.isEmpty else {
            return false
        }

        let focus = FocusModeService.shared
        for region in regions where region.frame.insetBy(dx: -4, dy: -4).contains(point) {
            switch region.kind {
            case .duration(let minutes):
                guard !focus.isRunning else { continue }
                focus.setDuration(minutes)
                return true
            case .startStop:
                if focus.isEnabled { focus.stop() } else { focus.start() }
                return true
            }
        }
        return false
    }

    override var intrinsicContentSize: NSSize {
        NSSize(width: NSView.noIntrinsicMetric, height: NSView.noIntrinsicMetric)
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        if viewModel?.phase == .expanded {
            return super.hitTest(point)
        }

        guard let pill = viewModel?.pillFrame, pill.width > 0, pill.height > 0 else {
            return super.hitTest(point)
        }

        let expanded = pill.contains(point)
        if expanded {
            return super.hitTest(point)
        }
        return nil
    }
}
