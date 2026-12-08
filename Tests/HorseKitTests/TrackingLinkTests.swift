import Foundation
import Testing
@testable import HorseKit

@Suite struct TrackingLinkTests {
    @Test func aLinkOnAnyOfTheAppsDomainsGivesItsName() {
        #expect(Horse.linkName(in: URL(string: "https://example.com/l/maya")!) == "maya")
        #expect(Horse.linkName(in: URL(string: "https://www.example.com/l/Maya/")!) == "maya")
        #expect(Horse.linkName(in: URL(string: "https://horserevenue.app/l/maya-2?utm_source=bio")!) == "maya-2")
    }

    @Test func theAppsOwnSchemeWorksToo() {
        #expect(Horse.linkName(in: URL(string: "myapp://l/maya")!) == "maya")
        #expect(Horse.linkName(in: URL(string: "myapp://paywall/maya")!) == nil)
    }

    @Test func otherLinksAreLeftToTheApp() {
        #expect(Horse.linkName(in: URL(string: "https://example.com/")!) == nil)
        #expect(Horse.linkName(in: URL(string: "https://example.com/pricing")!) == nil)
        #expect(Horse.linkName(in: URL(string: "https://example.com/l/")!) == nil)
        #expect(Horse.linkName(in: URL(string: "https://example.com/l/maya/extra")!) == nil)
        #expect(Horse.linkName(in: URL(string: "https://example.com/blog/l/maya")!) == nil)
        #expect(Horse.linkName(in: URL(string: "https://example.com/l/a")!) == nil, "too short for a link name")
        #expect(Horse.linkName(in: URL(string: "https://example.com/l/-maya")!) == nil)
    }

    @Test func aTypedCodeIsReadLikeALinkName() {
        #expect(Horse.linkSlug(" MAYA ") == "maya")
        #expect(Horse.linkSlug("SUMMER-25") == "summer-25")
        #expect(Horse.linkSlug("ab") == nil)
        #expect(Horse.linkSlug("two words") == nil)
    }

    @Test func theLaunchPaywallIsForANewInstallAndOnlyOnce() {
        let now = Date()
        let set = RemoteConfig(values: [Horse.launchPaywallKey: .string("default")], experiments: [:], fetchedAt: now)
        let fresh = now.addingTimeInterval(-60)
        #expect(Horse.launchPaywall(in: set, taken: false, installedAt: fresh, now: now) == "default")
        #expect(Horse.launchPaywall(in: set, taken: true, installedAt: fresh, now: now) == nil, "once")
        #expect(Horse.launchPaywall(in: set, taken: false, installedAt: now.addingTimeInterval(-2 * 86_400), now: now) == nil, "an older install")
        #expect(Horse.launchPaywall(in: set, taken: false, installedAt: .distantPast, now: now) == nil, "installed before HorseKit kept the date")
        #expect(Horse.launchPaywall(in: set, taken: false, installedAt: nil, now: now) == nil)
        let empty = RemoteConfig(values: [Horse.launchPaywallKey: .string(" ")], experiments: [:], fetchedAt: now)
        #expect(Horse.launchPaywall(in: empty, taken: false, installedAt: fresh, now: now) == nil, "empty means none")
        #expect(Horse.launchPaywall(in: .empty, taken: false, installedAt: fresh, now: now) == nil)
    }
}
