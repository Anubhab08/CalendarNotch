import AppKit
import Foundation
import MediaPlayer

enum NowPlayingSource: String, Equatable {
    case spotify
    case music
    case system
    case none
}

struct NowPlayingState: Equatable {
    var source: NowPlayingSource = .none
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

    static func urlImage(for trackID: String, url: URL?) -> NSImage? {
        guard !trackID.isEmpty, let cached = images[trackID] else { return nil }
        return cached
    }

    static func store(_ image: NSImage, for trackID: String) {
        guard !trackID.isEmpty else { return }
        images[trackID] = image
    }
}

// MARK: - Spotify

struct SpotifyNowPlayingProvider: NowPlayingProvider {
    func fetch() -> NowPlayingState? {
        let script = """
        set isRunning to false
        set isPlaying to false
        set trackTitle to ""
        set trackArtist to ""
        set trackID to ""
        set artwork to ""

        tell application "System Events"
            set isRunning to (name of processes) contains "Spotify"
        end tell

        if isRunning then
            tell application "Spotify"
                set trackTitle to name of current track
                set trackArtist to artist of current track
                set trackID to id of current track
                set artwork to artwork url of current track
                set isPlaying to (player state as string) is "playing"
            end tell
        end if

        return isRunning & "||" & isPlaying & "||" & trackTitle & "||" & trackArtist & "||" & trackID & "||" & artwork
        """

        guard let result = NowPlayingScriptRunner.runString(script), !result.isEmpty else { return nil }
        let parts = result.components(separatedBy: "||")
        guard parts.count >= 6, parts[0] == "true", !parts[2].isEmpty else { return nil }

        let trackID = "spotify:\(parts[4])"
        var state = NowPlayingState(
            source: .spotify,
            isPlaying: parts[1] == "true",
            title: parts[2],
            artist: parts[3],
            artworkURL: URL(string: parts[5]),
            trackID: trackID
        )

        if state.artwork == nil, let cached = NowPlayingArtworkCache.urlImage(for: trackID, url: state.artworkURL) {
            state.artwork = cached
        }

        return state
    }
}

// MARK: - Apple Music

struct MusicNowPlayingProvider: NowPlayingProvider {
    func fetch() -> NowPlayingState? {
        let script = """
        set isRunning to false
        set isPlaying to false
        set trackTitle to ""
        set trackArtist to ""
        set trackID to ""

        tell application "System Events"
            set isRunning to (name of processes) contains "Music"
        end tell

        if isRunning then
            tell application "Music"
                set trackTitle to name of current track
                set trackArtist to artist of current track
                set trackID to id of current track
                set isPlaying to (player state as string) is "playing"
            end tell
        end if

        return isRunning & "||" & isPlaying & "||" & trackTitle & "||" & trackArtist & "||" & trackID
        """

        guard let result = NowPlayingScriptRunner.runString(script), !result.isEmpty else { return nil }
        let parts = result.components(separatedBy: "||")
        guard parts.count >= 5, parts[0] == "true", !parts[2].isEmpty else { return nil }

        let trackID = "music:\(parts[4])"
        var state = NowPlayingState(
            source: .music,
            isPlaying: parts[1] == "true",
            title: parts[2],
            artist: parts[3],
            trackID: trackID
        )

        if let artwork = fetchArtwork() {
            state.artwork = NowPlayingArtworkCache.image(for: trackID, artwork: artwork)
        } else {
            state.artwork = NowPlayingArtworkCache.image(for: trackID, artwork: nil)
        }

        return state
    }

    private func fetchArtwork() -> NSImage? {
        let script = """
        tell application "Music"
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
        if error != nil {
            if let err = error {
                print("CalendarNotch: AppleScript error — grant Automation access in System Settings. \(err)")
            }
            return nil
        }
        return output.stringValue
    }

    static func runData(_ source: String) -> Data? {
        var error: NSDictionary?
        guard let script = NSAppleScript(source: source) else { return nil }
        let output = script.executeAndReturnError(&error)
        if error != nil { return nil }
        return output.data
    }
}
