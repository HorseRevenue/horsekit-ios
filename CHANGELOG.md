# Changelog

## 2.1.0 — 2026-12-08

Observer mode, for an app that keeps another purchases SDK while it moves over to Horse:

- **Observer mode**: `Configuration(observerMode: true)` runs Horse next to another purchases SDK
  that still sells and completes purchases. Horse finishes no transaction, sends what the Apple ID
  owns at launch and on every foreground (`restorePolicy` is treated as `.automatic`), and
  receives renewals as usual.
- **`Horse.shared.recordPurchase(productID:)`** sends a purchase another SDK just made straight
  away, credited to the paywall on screen. Never throws; a failed send is retried.

## 2.0.0 — 2026-11-29

The products are named for what they do, and the plain `HorseKit` is the one every app adds.

| 1.x | 2.0 |
| --- | --- |
| `HorseKitCore` | `HorseKit` |
| `HorseKitUI` | `HorseKitUI` (unchanged) |
| `HorseKitSearchAds` | `HorseKitSearchAds` (unchanged) |
| `HorseKit` (everything, ad tracking included) | `HorseKit` + `HorseKitUI` + `HorseKitAttribution` |

Moving from 1.x: replace `import HorseKitCore` with `import HorseKit`. An app that used the
all-in-one `HorseKit` adds the `HorseKitUI` product for paywalls and `HorseKitAttribution` for the
IDFA, ATT and ad-network helpers, and imports them where it uses them. Nothing else changed.

## 1.14.0 — 2026-11-28

First public release. Purchases and entitlements through StoreKit 2, offerings, paywalls designed
in the Horse Revenue dashboard and drawn natively (`HorseKitUI`), remote config, experiments,
win-back and promotional offers, access codes, attribution (`HorseKit`) and product analytics.

Earlier versions were released privately.
