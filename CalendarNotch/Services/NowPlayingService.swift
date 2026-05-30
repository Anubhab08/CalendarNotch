import AppKit
import Combine
import Foundation

@MainActor
final class NowPlayingService: ObservableObject {
    static let shared = NowPlayingService()

    @Published private(set) var state = NowPlayingState()

    private var pollTimer: Timer?
    private var musicObserver: NSObjectProtocol?
    private var workspaceObserver: NSObjectProtocol?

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
            NowPlayingScriptRunner.runString("tell application \"Spotify\" to playpause")
        case .music:
            NowPlayingScriptRunner.runString("tell application \"Music\" to playpause")
        case .system, .none:
            MediaKeyController.playPause()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { self.refresh() }
    }

    func nextTrack() {
        switch state.source {
        case .spotify:
            NowPlayingScriptRunner.runString("tell application \"Spotify\" to next track")
        case .music:
            NowPlayingScriptRunner.runString("tell application \"Music\" to next track")
        case .system, .none:
            MediaKeyController.nextTrack()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { self.refresh() }
    }

    func previousTrack() {
        switch state.source {
        case .spotify:
            NowPlayingScriptRunner.runString("tell application \"Spotify\" to previous track")
        case .music:
            NowPlayingScriptRunner.runString("tell application \"Music\" to previous track")
        case .system, .none:
            MediaKeyController.previousTrack()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { self.refresh() }
    }

    func openSourceApp() {
        switch state.source {
        case .spotify:
            NSWorkspace.shared.open(URL(string: "spotify:")!)
        case .music:
            NSWorkspace.shared.open(URL(string: "music:")!)
        case .system, .none:
            break
        }
    }

    private func registerObservers() {
        unregisterObservers()

        musicObserver = DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("com.apple.Music.playerInfo"),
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
    }

    private func unregisterObservers() {
        if let musicObserver {
            DistributedNotificationCenter.default().removeObserver(musicObserver)
            self.musicObserver = nil
        }
        if let workspaceObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(workspaceObserver)
            self.workspaceObserver = nil
        }
    }
}
