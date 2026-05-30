import AppKit
import Foundation
import MediaPlayer

enum NowPlayingSource: String, Equatable {
    case spotify
    case music
    case browser
    case system
    case none
}

struct NowPlayingState: Equatable {
    var source: NowPlayingSource = .none
    var browserLabel: String = ""
    var browserBundleID: String = ""
    var isPlaying = false
    var title = "Not Playing"
    var artist = "Open a music app"
    var artworkURL: URL?
    var artwork: NSImage?
    var trackID: String = ""

    var sourceLabel: String {
        switch source {
        case .spotify: "SPOTIFY"
        case .music: "MUSIC"
        case .browser: browserLabel.isEmpty ? "BROWSER" : browserLabel
        case .system: "BROWSER"
        case .none: "MEDIA"
        }
    }

    var hasActiveSession: Bool {
        source != .none
    }
}

// MARK: - Provider protocol

protocol NowPlayingProvider {
    func fetch() -> NowPlayingState?
}

// MARK: - Artwork cache

enum NowPlayingArtworkCache {
    private static var images: [String: NSImage] = [:]

    static func image(for trackID: String, artwork: NSImage?) -> NSImage? {
        guard !trackID.isEmpty else { return artwork }
        if let artwork {
            images[trackID] = artwork
            return artwork
        }
        return images[trackID]
    }

    static func store(_ image: NSImage, for trackID: String) {
        guard !trackID.isEmpty else { return }
        images[trackID] = image
    }

    static func fetchURL(_ url: URL, trackID: String, completion: @escaping (NSImage?) -> Void) {
        if let cached = images[trackID] {
            completion(cached)
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data, let image = NSImage(data: data) else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            store(image, for: trackID)
            DispatchQueue.main.async { completion(image) }
        }.resume()
    }
}

// MARK: - Music notification cache

enum MusicPlayerInfoCache {
    private(set) static var state: NowPlayingState?

    static func update(from notification: Notification) {
        guard let info = notification.userInfo else { return }

        let title = info["Name"] as? String ?? info["Title"] as? String
        let artist = info["Artist"] as? String
        guard let title, !title.isEmpty else { return }

        let playerState = info["Player State"] as? String ?? ""
        let trackID = info["UniqueIdentifier"] as? String ?? info["Track ID"] as? String ?? title
        let persistentID = "music:\(trackID)"

        var next = NowPlayingState(
            source: .music,
            isPlaying: playerState.lowercased() == "playing",
            title: title,
            artist: artist ?? "Unknown Artist",
            trackID: persistentID
        )
        next.artwork = NowPlayingArtworkCache.image(for: persistentID, artwork: nil)
        state = next
    }

    static func clear() {
        state = nil
    }
}

// MARK: - Script helpers

private enum NowPlayingScript {
    static let delimiter = "\u{1E}"

    static func isRunning(bundleID: String) -> Bool {
        NSWorkspace.shared.runningApplications.contains { $0.bundleIdentifier == bundleID }
    }
}

// MARK: - Spotify

struct SpotifyNowPlayingProvider: NowPlayingProvider {
    func fetch() -> NowPlayingState? {
        guard NowPlayingScript.isRunning(bundleID: "com.spotify.client") else { return nil }

        let d = NowPlayingScript.delimiter
        let script = """
        set isPlaying to false
        set trackTitle to ""
        set trackArtist to ""
        set trackID to ""
        set artwork to ""

        tell application id "com.spotify.client"
            set trackTitle to name of current track
            set trackArtist to artist of current track
            set trackID to id of current track
            set artwork to artwork url of current track
            set isPlaying to (player state as string) is "playing"
        end tell

        return isPlaying & "\(d)" & trackTitle & "\(d)" & trackArtist & "\(d)" & trackID & "\(d)" & artwork
        """

        guard let result = NowPlayingScriptRunner.runString(script), !result.isEmpty else { return nil }
        let parts = result.components(separatedBy: NowPlayingScript.delimiter)
        guard parts.count >= 4, !parts[1].isEmpty else { return nil }

        let trackID = "spotify:\(parts[3])"
        var state = NowPlayingState(
            source: .spotify,
            isPlaying: parts[0] == "true",
            title: parts[1],
            artist: parts[2],
            artworkURL: parts.count > 4 ? URL(string: parts[4]) : nil,
            trackID: trackID
        )

        if let url = state.artworkURL {
            state.artwork = NowPlayingArtworkCache.image(for: trackID, artwork: nil)
            if state.artwork == nil {
                NowPlayingArtworkCache.fetchURL(url, trackID: trackID) { _ in
                    Task { @MainActor in
                        NowPlayingService.shared.refresh()
                    }
                }
            }
        }

        return state
    }
}

// MARK: - Apple Music

struct MusicNowPlayingProvider: NowPlayingProvider {
    func fetch() -> NowPlayingState? {
        if let cached = MusicPlayerInfoCache.state {
            return enrichWithArtwork(cached)
        }

        guard NowPlayingScript.isRunning(bundleID: "com.apple.Music") else { return nil }

        let d = NowPlayingScript.delimiter
        let script = """
        set isPlaying to false
        set trackTitle to ""
        set trackArtist to ""
        set trackID to ""

        tell application id "com.apple.Music"
            set trackTitle to name of current track
            set trackArtist to artist of current track
            set trackID to id of current track
            set isPlaying to (player state as string) is "playing"
        end tell

        return isPlaying & "\(d)" & trackTitle & "\(d)" & trackArtist & "\(d)" & trackID
        """

        guard let result = NowPlayingScriptRunner.runString(script), !result.isEmpty else { return nil }
        let parts = result.components(separatedBy: NowPlayingScript.delimiter)
        guard parts.count >= 4, !parts[1].isEmpty else { return nil }

        let trackID = "music:\(parts[3])"
        var state = NowPlayingState(
            source: .music,
            isPlaying: parts[0] == "true",
            title: parts[1],
            artist: parts[2],
            trackID: trackID
        )

        return enrichWithArtwork(state)
    }

    private func enrichWithArtwork(_ state: NowPlayingState) -> NowPlayingState {
        var enriched = state
        if let artwork = fetchArtwork() {
            enriched.artwork = NowPlayingArtworkCache.image(for: state.trackID, artwork: artwork)
        } else {
            enriched.artwork = NowPlayingArtworkCache.image(for: state.trackID, artwork: nil)
        }
        return enriched
    }

    private func fetchArtwork() -> NSImage? {
        let script = """
        tell application id "com.apple.Music"
            if (count of artwork of current track) > 0 then
                return raw data of artwork 1 of current track
            end if
        end tell
        return missing value
        """
        guard let data = NowPlayingScriptRunner.runData(script), !data.isEmpty else { return nil }
        return NSImage(data: data)
    }
}

// MARK: - System (MPNowPlayingInfoCenter)

struct SystemNowPlayingProvider: NowPlayingProvider {
    func fetch() -> NowPlayingState? {
        let info = MPNowPlayingInfoCenter.default().nowPlayingInfo
        guard let info else { return nil }

        let title = info[MPMediaItemPropertyTitle] as? String
        let artist = info[MPMediaItemPropertyArtist] as? String
        guard let title, !title.isEmpty else { return nil }

        let rate = info[MPNowPlayingInfoPropertyPlaybackRate] as? Double ?? 0
        let persistentID = info[MPMediaItemPropertyPersistentID] as? NSNumber
        let album = info[MPMediaItemPropertyAlbumTitle] as? String ?? ""
        let trackID = "system:\(persistentID?.stringValue ?? title):\(album)"

        var state = NowPlayingState(
            source: .system,
            isPlaying: rate > 0,
            title: title,
            artist: artist ?? "Unknown Artist",
            trackID: trackID
        )

        if let artworkItem = info[MPMediaItemPropertyArtwork] as? MPMediaItemArtwork,
           let image = artworkItem.image(at: CGSize(width: 200, height: 200)) {
            state.artwork = NowPlayingArtworkCache.image(for: trackID, artwork: image)
        } else {
            state.artwork = NowPlayingArtworkCache.image(for: trackID, artwork: nil)
        }

        return state
    }
}

// MARK: - Aggregator

enum NowPlayingAggregator {
    private static let providers: [NowPlayingProvider] = [
        SpotifyNowPlayingProvider(),
        MusicNowPlayingProvider(),
        BrowserNowPlayingProvider(),
        SystemNowPlayingProvider()
    ]

    static func bestState() -> NowPlayingState {
        let candidates = providers.compactMap { $0.fetch() }

        if let playing = candidates.first(where: { $0.isPlaying }) {
            return playing
        }

        if let paused = candidates.first(where: { $0.hasActiveSession }) {
            return paused
        }

        return NowPlayingState()
    }
}

// MARK: - Script runner

enum NowPlayingScriptRunner {
    @discardableResult
    static func runString(_ source: String) -> String? {
        var error: NSDictionary?
        guard let script = NSAppleScript(source: source) else { return nil }
        let output = script.executeAndReturnError(&error)
        if let error {
            let code = error[NSAppleScript.errorNumber] as? Int ?? 0
            // -1743 = user denied automation; -600 = app not running
            if code == -1743 {
                print("CalendarNotch: Grant Automation in System Settings → Privacy → Automation. For Atlas/Chrome also enable View → Developer → Allow JavaScript from Apple Events.")
            }
            return nil
        }
        return output.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func runData(_ source: String) -> Data? {
        var error: NSDictionary?
        guard let script = NSAppleScript(source: source) else { return nil }
        let output = script.executeAndReturnError(&error)
        if error != nil { return nil }
        return output.data
    }
}
