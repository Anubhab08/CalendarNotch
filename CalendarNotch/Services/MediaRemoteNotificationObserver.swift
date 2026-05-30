import Foundation

enum MediaRemoteNotificationObserver {
    private static var refreshHandler: (() -> Void)?
    private static let notificationNames = [
        MediaRemoteBridge.nowPlayingInfoDidChangeNotification,
        MediaRemoteBridge.nowPlayingApplicationDidChangeNotification,
        MediaRemoteBridge.nowPlayingApplicationIsPlayingDidChangeNotification
    ]

    private static let callback: CFNotificationCallback = { _, _, _, _, _ in
        DispatchQueue.main.async {
            refreshHandler?()
        }
    }

    static func install(_ handler: @escaping () -> Void) {
        refreshHandler = handler
        guard MediaRemoteBridge.isAvailable else { return }

        MediaRemoteBridge.registerForNotifications(on: DispatchQueue.main)

        let token = ObserverToken.shared
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        for name in notificationNames {
            CFNotificationCenterAddObserver(
                center,
                Unmanaged.passUnretained(token).toOpaque(),
                callback,
                name as CFString,
                nil,
                .deliverImmediately
            )
        }
    }

    static func uninstall() {
        refreshHandler = nil
        guard MediaRemoteBridge.isAvailable else { return }

        CFNotificationCenterRemoveEveryObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            Unmanaged.passUnretained(ObserverToken.shared).toOpaque()
        )
        MediaRemoteBridge.unregisterForNotifications()
    }

    private final class ObserverToken {
        static let shared = ObserverToken()
    }
}
