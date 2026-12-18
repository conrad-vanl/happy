import Foundation

/// Ask the system for an app, not a browser. The caller owns the fallback,
/// including which network a page uses and where it is presented.
public enum UniversalLink {
    public static func canOpen(_ url: URL) -> Bool {
        guard BrowserPolicy.Loopback.shown(url) == url, BrowserPolicy.opensLocally(url), let host = url.host,
              !BrowserPolicy.normalize(host).hasSuffix(".invalid") else { return false }
        let text = url.absoluteString
        return CloudInviteLink(url: url) == nil && HappyShareLink.parse(text) == nil && CloudWebLink.parse(text) == nil
    }

    @MainActor
    public static func open(_ url: URL, using opener: (URL, @escaping @MainActor (Bool) -> Void) -> Void,
                            completion: @escaping @MainActor (Bool) -> Void) {
        guard canOpen(url) else { return completion(false) }
        opener(url, completion)
    }
}