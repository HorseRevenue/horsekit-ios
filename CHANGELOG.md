# Changelog

## 2.2.0 — 2026-12-08

Tracking links take three calls, the same in every app:

- **`Horse.shared.handleLink(url)`**: put it first in the app's link handler. A tracking link
  (`https://<your domain>/l/maya` or `<scheme>://l/maya`) is applied and the result returned; any
  other URL returns nil and is the app's as before. `Horse.linkName(in:)` is the check on its own.
- **`Horse.shared.redeemCode(_:)`**: one code box for access codes and creators' codes. It tries an
  access code first, then the name of a tracking link (`MAYA`), and says which it was
  (`.access(…)` or `.creatorCode`).
- **`launch_paywall`** (`Horse.launchPaywallKey`), a remote config value naming the page a new
  install opens on (`default`), typically set on a creator's link with onboarding switched off.
  `Horse.shared.takeLaunchPaywall()` hands it over once per install, in its first day; in SwiftUI,
  `.presentLaunchPaywall(requiredEntitlement:)` on the main screen opens it by itself.
- **`Horse.shared.applyLink(_:via:)`**, the call underneath: this person came from one of the
  app's tracking links, because it opened the app (`.opened`) or they typed its code (`.code`).
  What the link sets in the dashboard (its paywalls and remote config) applies to them from then
  on, running experiments leave them out, and the cached offerings are cleared so the next fetch
  follows the link. Returns `.applied`, `.notFound` or `.failed`. A new install that tapped the
  link before installing needs no call: Horse matches its first launch to the tap.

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
