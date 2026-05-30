import Foundation

enum YouTubeMetadataResolver {
    static func videoID(from urlString: String) -> String? {
        guard let url = URL(string: urlString),
              let host = url.host?.lowercased() else { return nil }

        if host.contains("youtu.be") {
            let id = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            return id.isEmpty ? nil : id
        }

        guard host.contains("youtube.com") || host.contains("youtube-nocookie.com") else { return nil }

        if url.pathComponents.contains("shorts"), let id = url.pathComponents.last, !id.isEmpty, id != "shorts" {
            return id
        }

        if url.pathComponents.contains("embed"), let idx = url.pathComponents.firstIndex(of: "embed"), idx + 1 < url.pathComponents.count {
            return url.pathComponents[idx + 1]
        }

        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
           let id = components.queryItems?.first(where: { $0.name == "v" })?.value,
           !id.isEmpty {
            return id
        }

        return nil
    }

    static func thumbnailURL(for videoID: String, quality: String = "hqdefault") -> URL? {
        guard !videoID.isEmpty else { return nil }
        return URL(string: "https://i.ytimg.com/vi/\(videoID)/\(quality).jpg")
    }

    static func resolveArtworkURL(thumbnail: String?, pageURL: String?, videoID resolvedID: String?) -> URL? {
        if let thumbnail, !thumbnail.isEmpty, let url = URL(string: thumbnail) {
            return url
        }

        if let resolvedID, !resolvedID.isEmpty, let url = thumbnailURL(for: resolvedID) {
            return url
        }

        if let pageURL, let id = videoID(from: pageURL), let url = thumbnailURL(for: id) {
            return url
        }

        return nil
    }

    static func cleanTitle(_ title: String) -> String {
        title
            .replacingOccurrences(of: " - YouTube", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
