import XCTest
import SwiftUI
@_spi(HorseKitUI) @testable import HorseKit
@testable import HorseKitUI

/// StoreKit sometimes returns none of an offering's products (no answer from the App Store yet, a
/// sandbox hiccup). Stem Split's onboarding paywall then showed no plans and a button that did
/// nothing, for five minutes (Açaí #1672). The answer must not stick, and the paywall must say so
/// and keep asking.
final class MissingPricesOfferingsTests: XCTestCase {
    private func wire(_ json: String) throws -> OfferingsResponse {
        try JSONDecoder().decode(OfferingsResponse.self, from: Data(json.utf8))
    }

    private let onboarding = #"""
    {"currentOfferingId":"default","placements":{"onboarding":"onboarding"},"products":{},
     "offerings":[
       {"identifier":"default","description":"","metadata":{},"paywall":{"version":3},
        "packages":[{"identifier":"$rc_annual","platformProductIdentifier":"stemsplit.year","packageType":"annual"},
                    {"identifier":"$rc_weekly","platformProductIdentifier":"stemsplit.week","packageType":"weekly"}]},
       {"identifier":"onboarding","description":"","metadata":{},"paywall":{"version":1},
        "packages":[{"identifier":"$rc_annual","platformProductIdentifier":"stemsplit.year","packageType":"annual"}]},
       {"identifier":"info","description":"","metadata":{},"paywall":null,"packages":[]}
     ]}
    """#

    func testAnOfferingStoreKitReturnedNothingForSaysSo() throws {
        let offerings = Horse.resolve(try wire(onboarding), products: [:])
        let o = try XCTUnwrap(offerings.currentOffering(forPlacement: "onboarding"))
        XCTAssertTrue(o.availablePackages.isEmpty)
        XCTAssertEqual(o.missingProductIdentifiers, ["stemsplit.year"])
        XCTAssertTrue(o.isMissingProducts)
        XCTAssertEqual(offerings.current?.missingProductIdentifiers, ["stemsplit.year", "stemsplit.week"])
        XCTAssertTrue(offerings.current?.isMissingProducts ?? false)
    }

    func testAnOfferingThatSellsNothingIsNotMissingAnything() throws {
        let offerings = Horse.resolve(try wire(onboarding), products: [:])
        let info = try XCTUnwrap(offerings["info"])
        XCTAssertFalse(info.isMissingProducts, "no products configured: nothing to wait for")
        XCTAssertEqual(info.missingProductIdentifiers, [])
    }

    func testAnAnswerWithoutProductsIsKeptOnlyMoments() throws {
        let offerings = Horse.resolve(try wire(onboarding), products: [:])
        XCTAssertEqual(Horse.cacheLifetime(for: offerings), Horse.incompleteOfferingsLifetime)
        XCTAssertLessThanOrEqual(Horse.incompleteOfferingsLifetime, 10, "the next tap must ask StoreKit again")
    }

    func testACompleteAnswerIsKeptFiveMinutes() throws {
        let none = Horse.resolve(try wire(#"""
        {"currentOfferingId":"info","placements":{},"products":{},
         "offerings":[{"identifier":"info","description":"","metadata":{},"packages":[]}]}
        """#), products: [:])
        XCTAssertEqual(Horse.cacheLifetime(for: none), 300)
        XCTAssertEqual(Horse.cacheLifetime(for: Offerings(all: [:], current: nil, placements: [:])), 300)
    }

    func testAnOfferingMadeByTheAppIsNotMissingAnything() {
        let o = Offering(identifier: "x", serverDescription: "", metadata: [:], availablePackages: [])
        XCTAssertFalse(o.isMissingProducts)
    }
}

@MainActor
final class MissingPricesPaywallTests: XCTestCase {
    private final class Calls { var count = 0 }

    private func design(_ json: String) throws -> PaywallDesign {
        try JSONDecoder().decode(PaywallDesign.self, from: Data(json.utf8))
    }

    private let plansAndButton = #"{"content":[{"id":"t","type":"text","text":"t"}],"footer":[{"id":"p","type":"plans"},{"id":"c","type":"cta","text":{"default":"c"}}],"behavior":{"selectedPackage":"$rc_annual"}}"#

    private func plan(_ id: String) -> PaywallPackage {
        PaywallPackage(id: id, product: PaywallProductInfo(id: "app." + id, kind: .subscription, price: 40, period: .init(.year)))
    }

    private func model(_ json: String, packages: [PaywallPackage] = [], live: Bool = true, expects: Bool = true) throws -> PaywallModel {
        PaywallModel(paywall: Paywall(offeringId: "onboarding", design: try design(json)), packages: packages, placement: "onboarding", live: live, expectsPackages: expects)
    }

    func testAPaywallWithoutPricesSaysSo() throws {
        XCTAssertTrue(try model(plansAndButton).pricesMissing)
        XCTAssertFalse(try model(plansAndButton, packages: [plan("$rc_annual")]).pricesMissing)
        XCTAssertFalse(try model(plansAndButton, expects: false).pricesMissing, "an offering that sells nothing has no prices to wait for")
        XCTAssertFalse(try model(plansAndButton, live: false).pricesMissing, "a preview draws what it was given")
    }

    func testTheNoticeTakesThePlansPlace() throws {
        let d = try design(plansAndButton)
        XCTAssertEqual(PaywallModel.pricesNoticeBlock(in: d.content + d.footer), "p")
        let toggle = try design(#"{"footer":[{"id":"c","type":"cta","text":{"default":"c"}},{"id":"tt","type":"trialToggle","label":"l","onPackage":"a","offPackage":"b"}]}"#)
        XCTAssertEqual(PaywallModel.pricesNoticeBlock(in: toggle.content + toggle.footer), "tt")
        let button = try design(#"{"content":[{"id":"t","type":"text","text":"t"}],"footer":[{"id":"c","type":"cta","text":{"default":"c"}}]}"#)
        XCTAssertEqual(PaywallModel.pricesNoticeBlock(in: button.content + button.footer), "c")
    }

    func testTheButtonAsksForThePricesAndThePlansAppear() async throws {
        let m = try model(plansAndButton)
        let calls = Calls()
        m.reloadPackages = { calls.count += 1; return [self.plan("$rc_weekly"), self.plan("$rc_annual")] }
        XCTAssertNil(m.selected)

        await m.purchase()

        XCTAssertEqual(calls.count, 1, "a tap without prices asks again instead of doing nothing")
        XCTAssertFalse(m.pricesMissing)
        XCTAssertEqual(m.packages.map(\.id), ["$rc_weekly", "$rc_annual"])
        XCTAssertEqual(m.selectedID, "$rc_annual", "the design's plan is selected once it arrives")
        XCTAssertNil(m.busy, "nothing was bought: the person sees the price first")
    }

    func testTryAgainThatStillGetsNothingKeepsTheNotice() async throws {
        let m = try model(plansAndButton)
        m.reloadPackages = { nil }
        let ok = await m.retryPrices()
        XCTAssertFalse(ok)
        XCTAssertTrue(m.pricesMissing)
        XCTAssertFalse(m.loadingPrices)
    }

    func testItKeepsAskingOnABackoffUntilThePricesCome() async throws {
        let m = try model(plansAndButton)
        let calls = Calls()
        m.reloadPackages = {
            calls.count += 1
            return calls.count < 3 ? nil : [self.plan("$rc_annual")]
        }
        var slept: [TimeInterval] = []
        await m.keepRetryingPrices(sleep: { slept.append($0) })
        XCTAssertEqual(calls.count, 3)
        XCTAssertEqual(slept, [2, 4, 8])
        XCTAssertFalse(m.pricesMissing)
    }

    func testItWaitsWhileTheAppIsInTheBackground() async throws {
        let m = try model(plansAndButton)
        let calls = Calls()
        m.reloadPackages = { calls.count += 1; return [self.plan("$rc_annual")] }
        m.appActive = false
        var naps = 0
        await m.keepRetryingPrices(sleep: { _ in
            naps += 1
            if naps == 3 { m.appActive = true }
        })
        XCTAssertEqual(naps, 3)
        XCTAssertEqual(calls.count, 1, "no asking from the background")
        XCTAssertFalse(m.pricesMissing)
    }

    func testTheRetryStopsWhenThePaywallGoesAway() async throws {
        let m = try model(plansAndButton)
        let calls = Calls()
        m.reloadPackages = { calls.count += 1; return nil }
        await m.keepRetryingPrices(sleep: { _ in if calls.count == 2 { throw CancellationError() } })
        XCTAssertEqual(calls.count, 2)
    }

    func testTheBackoff() {
        XCTAssertEqual((0..<7).map(PriceRetry.delay(attempt:)), [2, 4, 8, 16, 30, 30, 30])
        XCTAssertEqual(PriceRetry.delay(attempt: 1_000), 30)
    }

    func testEveryLanguageSaysItCouldNotLoadThePrices() {
        for lang in ["en", "de", "fr", "es", "it", "pt-BR", "nl", "sv", "pl", "tr", "ru", "ja", "ko", "zh-Hans", "zh-Hant", "ar"] {
            let m = PaywallMessages.forLocale(lang)
            XCTAssertFalse(m.pricesUnavailable.isEmpty, lang)
            if lang != "en" { XCTAssertNotEqual(m.pricesUnavailable, PaywallMessages().pricesUnavailable, lang) }
        }
    }
}
