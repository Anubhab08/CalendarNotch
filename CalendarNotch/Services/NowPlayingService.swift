import AppKit
import Combine
import Foundation

@MainActor
final class NowPlayingService: ObservableObject {
    static let shared = NowPlayingService()

    @Published private(set) var state = NowPlayingState()

    private var pollTimer: Timer?
    private var musicObserver: NSObjectProtocol?
    private var spotifyObserver: NSObjectProtocol?
    private var workspaceObserver: NSObjectProtocol?
    private var terminationObserver: NSObjectProtocol?

    private static let browserBundleIDs: Set<String> = [
        "com.openai.atlas",
        "com.openai.atlas.web",
        "com.google.Chrome",
        "com.microsoft.edgemac",
        "com.apple.Safari"
    ]

    private init() {}

    func startPolling() {
        refresh()
        registerObservers()

        pollTimer?.invalidate()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
            }
        }
    }

    func stopPolling() {
        pollTimer?.invalidate()
        pollTimer = nil
        unregisterObservers()
    }

    func refresh() {
        state = NowPlayingAggregator.bestState()
    }

    func togglePlayPause() {
        switch state.source {
        case .spotify:
            NowPlayingScriptRunner.runString("tell application id \"com.spotify.client\" to playpause")
        case .music:
            NowPlayingScriptRunner.runString("tell application id \"com.apple.Music\" to playpause")
        case .browser, .system, .none:
            if MediaRemoteBridge.isAvailable {
                MediaRemoteBridge.togglePlayPause()
            } else {
                MediaKeyController.playPause()
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { self.refresh() }
    }

    func nextTrack() {
        switch state.source {
        case .spotify:
            NowPlayingScriptRunner.runString("tell application id \"com.spotify.client\" to next track")
        case .music:
            NowPlayingScriptRunner.runString("tell application id \"com.apple.Music\" to next track")
        case .browser, .system, .none:
            if MediaRemoteBridge.isAvailable {
                MediaRemoteBridge.nextTrack()
            } else {
                MediaKeyController.nextTrack()
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { self.refresh() }
    }

    func previousTrack() {
        switch state.source {
        case .spotify:
            NowPlayingScriptRunner.runString("tell application id \"com.spotify.client\" to previous track")
        case .music:
            NowPlayingScriptRunner.runString("tell application id \"com.apple.Music\" to previous track")
        case .browser, .system, .none:
            if MediaRemoteBridge.isAvailable {
                MediaRemoteBridge.previousTrack()
            } else {
                MediaKeyController.previousTrack()
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { self.refresh() }
    }

    func openSourceApp() {
        switch state.source {
        case .spotify:
            NSWorkspace.shared.open(URL(string: "spotify:")!)
        case .music:
            NSWorkspace.shared.open(URL(string: "music:")!)
        case .browser:
            if !state.browserBundleID.isEmpty,
               let app = NSRunningApplication.runningApplications(withBundleIdentifier: state.browserBundleID).first {
                app.activate()
            }
        case .system:
            if !state.browserBundleID.isEmpty,
               let app = NSRunningApplication.runningApplications(withBundleIdentifier: state.browserBundleID).first {
                app.activate()
            }
        case .none:
            break
        }
    }

    private func registerObservers() {
        unregisterObservers()
        MediaRemoteNotificationObserver.install { [weak self] in
            self?.refresh()
        }

        musicObserver = DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("com.apple.Music.playerInfo"),
            object: nil,
            queue: .main
        ) { [weak self] notification in
            MusicPlayerInfoCache.update(from: notification)
            self?.refresh()
        }

        spotifyObserver = DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("com.spotify.client.PlaybackStateChanged"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.refresh()
        }

        workspaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.refresh()
        }

        terminationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didTerminateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  let bundleID = app.bundleIdentifier else { return }
            if bundleID == "com.apple.Music" {
                MusicPlayerInfoCache.clear()
            }
            if bundleID == "com.spotify.client" || Self.browserBundleIDs.contains(bundleID) {
                self?.refresh()
            }
        }
    }

    private func unregisterObservers() {
        MediaRemoteNotificationObserver.uninstall()
        if let musicObserver {
            DistributedNotificationCenter.default().removeObserver(musicObserver)
            self.musicObserver = nil
        }
        if let spotifyObserver {
            DistributedNotificationCenter.default().removeObserver(spotifyObserver)
            self.spotifyObserver = nil
        }
        if let workspaceObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(workspaceObserver)
            self.workspaceObserver = nil
        }
        if let terminationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(terminationObserver)
            self.terminationObserver = nil
        }
    }
}
