import AppKit
import Foundation

private struct BrowserMediaPayload: Decodable {
    let title: String?
    let artist: String?
    let playing: Bool?
    let url: String?
    let videoId: String?
    let thumb: String?
    let hasMedia: Bool?
}

struct BrowserNowPlayingProvider: NowPlayingProvider {
    private struct BrowserTarget {
        let bundleID: String
        let label: String
        let isChromium: Bool
    }

    private static let targets: [BrowserTarget] = [
        BrowserTarget(bundleID: "com.openai.atlas.web", label: "ATLAS", isChromium: true),
        BrowserTarget(bundleID: "com.openai.atlas", label: "ATLAS", isChromium: true),
        BrowserTarget(bundleID: "com.google.Chrome", label: "CHROME", isChromium: true),
        BrowserTarget(bundleID: "com.microsoft.edgemac", label: "EDGE", isChromium: true),
        BrowserTarget(bundleID: "com.apple.Safari", label: "SAFARI", isChromium: false)
    ]

    private static let mediaJavaScript = """
    (function(){
      var v = document.querySelector('video');
      var href = location.href || '';
      var m = href.match(/[?&]v=([^&]+)/) || href.match(/youtu\\.be\\/([^?&]+)/) || href.match(/\\/embed\\/([^?&]+)/) || href.match(/\\/shorts\\/([^?&]+)/);
      var title = (document.title || '').replace(/ - YouTube$/, '').trim();
      var channel = '';
      var owner = document.querySelector('ytd-video-owner-renderer a, .ytp-title-channel a, #channel-name a, link[itemprop=\"name\"]');
      if (owner && owner.textContent) channel = owner.textContent.trim();
      var thumb = '';
      var og = document.querySelector('meta[property=\"og:image\"]');
      if (og && og.content) thumb = og.content;
      return JSON.stringify({
        title: title,
        artist: channel || 'YouTube',
        playing: !!(v && !v.paused),
        hasMedia: !!v,
        url: href,
        videoId: m ? m[1] : null,
        thumb: thumb
      });
    })()
    """

    func fetch() -> NowPlayingState? {
        let frontmost = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        let ordered = Self.targets.sorted { lhs, rhs in
            if lhs.bundleID == frontmost { return true }
            if rhs.bundleID == frontmost { return false }
            return false
        }

        for target in ordered {
            guard NowPlayingScript.isRunning(bundleID: target.bundleID) else { continue }
            if let state = fetchFromBrowser(target) {
                return state
            }
        }
        return nil
    }

    private func fetchFromBrowser(_ target: BrowserTarget) -> NowPlayingState? {
        let script: String
        if target.isChromium {
            script = """
            set jsResult to ""
            tell application id "\(target.bundleID)"
                if not running then return ""
                try
                    tell active tab of front window
                        set jsResult to execute javascript "\(Self.escapedJavaScript(Self.mediaJavaScript))"
                    end tell
                end try
            end tell
            return jsResult
            """
        } else {
            script = """
            set jsResult to ""
            tell application id "\(target.bundleID)"
                if not running then return ""
                try
                    tell front document
                        set jsResult to do JavaScript "\(Self.escapedJavaScript(Self.mediaJavaScript))"
                    end tell
                end try
            end tell
            return jsResult
            """
        }

        guard let json = NowPlayingScriptRunner.runString(script),
              !json.isEmpty,
              json != "missing value",
              let data = json.data(using: .utf8),
              let payload = try? JSONDecoder().decode(BrowserMediaPayload.self, from: data) else {
            return nil
        }

        let title = YouTubeMetadataResolver.cleanTitle(payload.title ?? "")
        let pageURL = payload.url ?? ""
        let looksLikeYouTube = pageURL.contains("youtube.com") || pageURL.contains("youtu.be")
        guard !title.isEmpty, payload.hasMedia == true || payload.playing == true || looksLikeYouTube else { return nil }

        let videoID = payload.videoId ?? YouTubeMetadataResolver.videoID(from: pageURL)
        let trackID = "browser:\(target.bundleID):\(videoID ?? title)"
        let artworkURL = YouTubeMetadataResolver.resolveArtworkURL(
            thumbnail: payload.thumb,
            pageURL: pageURL,
            videoID: videoID
        )

        var state = NowPlayingState(
            source: .browser,
            browserLabel: target.label,
            browserBundleID: target.bundleID,
            isPlaying: payload.playing ?? false,
            title: title,
            artist: payload.artist?.isEmpty == false ? payload.artist! : "YouTube",
            artworkURL: artworkURL,
            trackID: trackID
        )

        state.artwork = NowPlayingArtworkCache.image(for: trackID, artwork: nil)
        if state.artwork == nil, let url = artworkURL {
            NowPlayingArtworkCache.fetchURL(url, trackID: trackID) { _ in
                Task { @MainActor in
                    NowPlayingService.shared.refresh()
                }
            }
        }

        return state
    }

    private static func escapedJavaScript(_ source: String) -> String {
        source
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: " ")
    }
}

private enum NowPlayingScript {
    static func isRunning(bundleID: String) -> Bool {
        NSWorkspace.shared.runningApplications.contains { $0.bundleIdentifier == bundleID }
    }
}
