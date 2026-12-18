import Foundation
import HappyCore
import XCTest

final class UniversalLinkTests: XCTestCase {
    @MainActor
    func testClaimedLinkDoesNotOpenTheBrowser() async throws {
        let url = try XCTUnwrap(URL(string: "https://github.com/slopus/happy"))
        var events: [String] = []
        UniversalLink.open(url, using: { attempted, done in
            XCTAssertEqual(attempted, url)
            events.append("native")
            done(true)
        }) { opened in
            events.append(opened ? "opened" : "browser")
        }
        XCTAssertEqual(events, ["native", "opened"])
    }

    @MainActor
    func testUnclaimedLinkFallsBackOnlyAfterTheAttemptFinishes() async throws {
        let url = try XCTUnwrap(URL(string: "https://example.org/page"))
        var finish: (@MainActor (Bool) -> Void)?
        var fallback = false
        UniversalLink.open(url, using: { attempted, done in
            XCTAssertEqual(attempted, url)
            finish = done
        }) { opened in
            fallback = !opened
        }
        XCTAssertFalse(fallback)
        try XCTUnwrap(finish)(false)
        XCTAssertTrue(fallback)
    }

    @MainActor
    func testAppSchemesAndComputerOnlyAddressesDoNotGoToTheSystemOpener() async throws {
        for text in ["happy://settings", "mailto:help@example.org", "ws://example.org",
                     "https://localhost:3000", "http://127.1:3000", "http://[::1]:8080",
                     "https://name.happy-loopback.invalid", "https://artifact-fixture.invalid/page",
                     "https://link.happy.page/#1/k3x9q2m7p0a4b8c1d5e6f7g2/agents/t7bgxjt05aexj73frl6ul37e",
                     "https://fixture@example.org/page"] {
            let url = try XCTUnwrap(URL(string: text))
            var fallback = false
            UniversalLink.open(url, using: { _, _ in XCTFail("Unexpected native attempt for \(text)") }) { opened in
                fallback = !opened
            }
            XCTAssertTrue(fallback, text)
        }
    }
}