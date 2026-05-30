import AppKit

enum MediaKeyController {
    private static let subtypeAuxControl: Int16 = 8
    private static let nxKeyFlag: UInt = 0xA00

    static func playPause() { post(key: 16) }
    static func nextTrack() { post(key: 17) }
    static func previousTrack() { post(key: 18) }

    private static func post(key: Int32) {
        let data1 = Int((key << 16) | (Int32(subtypeAuxControl) << 8))
        guard let event = NSEvent.otherEvent(
            with: .systemDefined,
            location: .zero,
            modifierFlags: NSEvent.ModifierFlags(rawValue: nxKeyFlag),
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            subtype: subtypeAuxControl,
            data1: data1,
            data2: -1
        ) else { return }

        event.cgEvent?.post(tap: .cghidEventTap)
    }
}
