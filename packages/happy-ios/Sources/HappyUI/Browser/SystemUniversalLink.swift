#if canImport(UIKit)
import HappyCore
import UIKit

@MainActor
enum SystemUniversalLink {
    static func open(_ url: URL, completion: @escaping @MainActor (Bool) -> Void) {
        UniversalLink.open(url, using: { url, done in
            UIApplication.shared.open(url, options: [.universalLinksOnly: true], completionHandler: done)
        }, completion: completion)
    }

    /// The user asked to leave Happy. If no app claims the link, keep the
    /// existing system open, which can open the default browser.
    static func openExternally(_ url: URL) {
        open(url) { opened in
            if !opened { UIApplication.shared.open(url) }
        }
    }
}
#endif