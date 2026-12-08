import XCTest
@testable import HorseKit

/// Observer mode runs Horse next to another SDK that completes purchases. Finishing a
/// transaction it didn't sell would hide the purchase from that SDK, so the one thing this
/// mode must never do is finish one.
final class ObserverModeTests: XCTestCase {
    private func config(observer: Bool, finish: Bool = true, restore: Horse.RestorePolicy = .onRestore) -> Horse.Configuration {
        .init(apiKey: "pk_test", baseURL: URL(string: "http://127.0.0.1:1")!, finishTransactions: finish, restorePolicy: restore, analytics: .off, observerMode: observer)
    }

    func testOffByDefault() {
        let c = Horse.Configuration(apiKey: "pk_test", baseURL: URL(string: "http://127.0.0.1:1")!)
        XCTAssertFalse(c.observerMode)
        XCTAssertTrue(c.finishes)
        XCTAssertEqual(c.effectiveRestorePolicy, .onRestore)
    }

    func testObserverModeNeverFinishes() {
        XCTAssertFalse(config(observer: true).finishes)
        XCTAssertFalse(config(observer: true, finish: false).finishes)
        XCTAssertFalse(config(observer: false, finish: false).finishes, "finishTransactions: false still means the app finishes")
    }

    func testObserverModeMirrorsWhatTheAppleIDOwns() {
        XCTAssertEqual(config(observer: true).effectiveRestorePolicy, .automatic)
        XCTAssertEqual(config(observer: false, restore: .automatic).effectiveRestorePolicy, .automatic)
        // A purchase replayed on a reinstall is claimed in observer mode, as the other SDK would.
        let longAgo = Date(timeIntervalSinceNow: -86_400 * 30)
        XCTAssertTrue(Horse.shouldClaim(purchaseDate: longAgo, originalPurchaseDate: longAgo, productID: "pro.yearly", ownedProductIDs: [], policy: config(observer: true).effectiveRestorePolicy, sessionStart: Date()))
        XCTAssertFalse(Horse.shouldClaim(purchaseDate: longAgo, originalPurchaseDate: longAgo, productID: "pro.yearly", ownedProductIDs: [], policy: config(observer: false).effectiveRestorePolicy, sessionStart: Date()))
    }
}
