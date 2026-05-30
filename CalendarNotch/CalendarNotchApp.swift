import SwiftUI

@main
struct CalendarNotchApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        FontRegistration.registerBundledFonts()
        NSApp.setActivationPolicy(.accessory)
        NotificationService.shared.requestAuthorization()
        NotchGeometry.shared = NotchGeometry.detect()
        FocusModeService.shared.startMonitoring()
        NotchWindowController.shared.show()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}
