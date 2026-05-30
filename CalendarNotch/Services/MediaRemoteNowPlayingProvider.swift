import AppKit
import Foundation

// System-wide now playing via MediaRemote (same source Control Center uses).
enum MediaRemoteBridge {
    private static let frameworkPath = "/System/Library/PrivateFrameworks/MediaRemote.framework"

    private enum Command: UInt32 {
        case play = 0
        case pause = 1
        case togglePlayPause = 2
        case nextTrack = 4
        case previousTrack = 5
    }

    private typealias GetNowPlayingInfo = @convention(c) (DispatchQueue, @escaping (CFDictionary?) -> Void) -> Void
    private typealias GetApplicationPID = @convention(c) (DispatchQueue, @escaping (Int32) -> Void) -> Void
    private typealias GetApplicationIsPlaying = @convention(c) (DispatchQueue, @escaping (Bool) -> Void) -> Void
    private typealias SendCommand = @convention(c) (UInt32, CFDictionary?) -> Bool
    private typealias RegisterNotifications = @convention(c) (DispatchQueue) -> Void
    private typealias UnregisterNotifications = @convention(c) () -> Void

    private struct Core {
        let getNowPlayingInfo: GetNowPlayingInfo?
        let getApplicationPID: GetApplicationPID?
        let getApplicationIsPlaying: GetApplicationIsPlaying?
        let sendCommand: SendCommand?
        let registerNotifications: RegisterNotifications?
        let unregisterNotifications: UnregisterNotifications?
        let isAvailable: Bool

        init() {
            guard let bundle = CFBundleCreate(kCFAllocatorDefault, URL(fileURLWithPath: frameworkPath) as CFURL),
                  CFBundleLoadExecutable(bundle) else {
                getNowPlayingInfo = nil
                getApplicationPID = nil
                getApplicationIsPlaying = nil
                sendCommand = nil
                registerNotifications = nil
                unregisterNotifications = nil
                isAvailable = false
                return
            }

            getNowPlayingInfo = MediaRemoteBridge.loadFunction("MRMediaRemoteGetNowPlayingInfo", from: bundle)
            getApplicationPID = MediaRemoteBridge.loadFunction("MRMediaRemoteGetNowPlayingApplicationPID", from: bundle)
            getApplicationIsPlaying = MediaRemoteBridge.loadFunction("MRMediaRemoteGetNowPlayingApplicationIsPlaying", from: bundle)
            sendCommand = MediaRemoteBridge.loadFunction("MRMediaRemoteSendCommand", from: bundle)
            registerNotifications = MediaRemoteBridge.loadFunction("MRMediaRemoteRegisterForNowPlayingNotifications", from: bundle)
            unregisterNotifications = MediaRemoteBridge.loadFunction("MRMediaRemoteUnregisterForNowPlayingNotifications", from: bundle)
            isAvailable = getNowPlayingInfo != nil && getApplicationPID != nil && getApplicationIsPlaying != nil
        }
    }

    private static let core = Core()

    static var isAvailable: Bool { core.isAvailable }

    static func registerForNotifications(on queue: DispatchQueue) {
        core.registerNotifications?(queue)
    }

    static func unregisterForNotifications() {
        core.unregisterNotifications?()
    }

    private static func send(_ command: Command) {
        _ = core.sendCommand?(command.rawValue, nil)
    }

    static func togglePlayPause() { send(.togglePlayPause) }
    static func nextTrack() { send(.nextTrack) }
    static func previousTrack() { send(.previousTrack) }

    static let nowPlayingInfoDidChangeNotification = "com.apple.MediaRemote.nowPlayingInfoDidChange"
    static let nowPlayingApplicationDidChangeNotification = "com.apple.MediaRemote.nowPlayingApplicationDidChange"
    static let nowPlayingApplicationIsPlayingDidChangeNotification = "com.apple.MediaRemote.nowPlayingApplicationIsPlayingDidChange"

    private static func loadFunction<T>(_ name: String, from bundle: CFBundle) -> T? {
        guard let pointer = CFBundleGetFunctionPointerForName(bundle, name as CFString) else { return nil }
        return unsafeBitCast(pointer, to: T.self)
    }

    static func fetchSnapshot() -> (info: [String: Any], pid: Int32, isPlaying: Bool)? {
        guard core.isAvailable,
              let getNowPlayingInfo = core.getNowPlayingInfo,
              let getApplicationPID = core.getApplicationPID,
              let getApplicationIsPlaying = core.getApplicationIsPlaying else { return nil }

        let queue = DispatchQueue.global(qos: .userInitiated)
        let group = DispatchGroup()

        var infoDict: [String: Any]?
        var pid: Int32 = 0
        var isPlaying = false

        group.enter()
        getNowPlayingInfo(queue) { dictionary in
            if let dictionary {
                infoDict = dictionary as NSDictionary as? [String: Any]
            }
            group.leave()
        }

        group.enter()
        getApplicationPID(queue) { applicationPID in
            pid = applicationPID
            group.leave()
        }

        group.enter()
        getApplicationIsPlaying(queue) { playing in
            isPlaying = playing
            group.leave()
        }

        let result = group.wait(timeout: .now() + 1.5)
        guard result == .success, let infoDict else { return nil }
        return (infoDict, pid, isPlaying)
    }
}

struct MediaRemoteNowPlayingProvider: NowPlayingProvider {
    private static let browserBundleIDs: [String: String] = [
        "com.openai.atlas": "ATLAS",
        "com.openai.atlas.web": "ATLAS",
        "com.google.Chrome": "CHROME",
        "com.apple.Safari": "SAFARI",
        "com.microsoft.edgemac": "EDGE",
        "org.mozilla.firefox": "FIREFOX",
        "company.thebrowser.Browser": "ARC"
    ]

    func fetch() -> NowPlayingState? {
        guard let snapshot = MediaRemoteBridge.fetchSnapshot() else { return nil }

        let info = snapshot.info
        let title = (info["kMRMediaRemoteNowPlayingInfoTitle"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !title.isEmpty else { return nil }

        let artist = (info["kMRMediaRemoteNowPlayingInfoArtist"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let playbackRate = info["kMRMediaRemoteNowPlayingInfoPlaybackRate"] as? Double ?? 0
        let uniqueID = info["kMRMediaRemoteNowPlayingInfoUniqueIdentifier"] as? String
            ?? info["kMRMediaRemoteNowPlayingInfoContentItemIdentifier"] as? String
            ?? title

        let bundleID = NSRunningApplication(processIdentifier: snapshot.pid)?.bundleIdentifier ?? ""
        let mapped = mapSource(bundleID: bundleID)
        let trackID = "mediaremote:\(bundleID):\(uniqueID)"

        var state = NowPlayingState(
            source: mapped.source,
            browserLabel: mapped.browserLabel,
            browserBundleID: mapped.browserBundleID,
            isPlaying: snapshot.isPlaying || playbackRate > 0,
            title: YouTubeMetadataResolver.cleanTitle(title),
            artist: artist?.isEmpty == false ? artist! : "Unknown Artist",
            trackID: trackID
        )

        if let artworkData = info["kMRMediaRemoteNowPlayingInfoArtworkData"] as? Data,
           let image = NSImage(data: artworkData) {
            state.artwork = NowPlayingArtworkCache.image(for: trackID, artwork: image)
        } else {
            state.artwork = NowPlayingArtworkCache.image(for: trackID, artwork: nil)
        }

        return state
    }

    private func mapSource(bundleID: String) -> (source: NowPlayingSource, browserLabel: String, browserBundleID: String) {
        switch bundleID {
        case "com.spotify.client":
            return (.spotify, "", "")
        case "com.apple.Music":
            return (.music, "", "")
        default:
            if let label = Self.browserBundleIDs[bundleID] {
                return (.browser, label, bundleID)
            }
            return (.system, "", bundleID)
        }
    }
}
