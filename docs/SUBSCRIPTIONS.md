# Forge Pro and StoreKit

## Decision: StoreKit 2, not RevenueCat

Forge has no account and no server, and its whole promise is that nothing about the user leaves the
device without consent. StoreKit 2 gives everything a single-app subscription needs on device —
signed transactions verified locally, `Transaction.currentEntitlements` (works offline, across
reinstalls and devices on the same Apple Account), `Transaction.updates` for renewals, refunds,
revocations and Ask to Buy, subscription status for grace period and billing retry, and Apple's own
sheets for manage, refund and offer codes. RevenueCat would add a third-party SDK, an anonymous
customer ID sent to its servers, a dashboard to run and a revenue share above a threshold, in
exchange for cross-platform receipts and server-side analytics Forge does not need. If Forge ever
gains a server or an Android version, revisit this.

## Products

| | Product ID | Period | Intro offer |
|---|---|---|---|
| Monthly | `com.alejandronewport.forge.pro.monthly` | 1 month | Free trial, 1 week |
| Weekly | `com.alejandronewport.forge.pro.weekly` | 1 week | Free trial, 1 week |

One subscription group, *Forge Pro*, monthly ranked above weekly. Apple gives each Apple Account one
introductory offer per group, so the free week is taken once, whichever plan starts it. IDs live in
`GymApp/Core/Store/AppConfig.swift`. **Prices are never in code**: the paywall formats
`Product.displayPrice` and `Product.priceFormatStyle` from the App Store. `StoreKit/Forge.storekit`
has placeholder test prices for local runs only.

## What is gated

| Free | Forge Pro |
|---|---|
| Setup, generated programme, all workouts, rest timer, swaps | Progress: strength, volume, adherence, nutrition insights |
| 500 exercises and animations | Programme library: versions, templates, clone, additional programmes |
| History, records, body weight, streaks | Nutrition coach: target proposals from the weight trend, meal suggestions |
| Nutrition targets and logging, barcode scanning | |
| Widgets, Live Activities, Health, backup/export/import | |

Gates: `ProGate` (wraps a destination; shows `ProLockedView` with a way to the paywall) and `ProBadge`
on rows. Nothing a user created is ever locked away: losing Pro hides insight screens, never data.

## Architecture

`SubscriptionStore` (`GymApp/Core/Store/SubscriptionStore.swift`, `@MainActor @Observable`, owned by
`AppEnvironment`):

- `start()` — listens to `Transaction.updates` (finishing verified transactions), then refreshes the
  entitlement and loads products.
- `refreshEntitlement()` — reads `Transaction.currentEntitlements`; trusts only `.verified`
  transactions for Forge's products that are not revoked or upgraded; keeps the longest-lasting.
- Renewal state from `Product.SubscriptionInfo.status`: `willAutoRenew`, `inGracePeriod` (access
  kept, shown in Settings), `inBillingRetryPeriod` (access lapsed, warning shown).
- **Offline / launch cache:** the last verified entitlement is cached in `UserDefaults` and honoured
  only until its own expiry date, so a subscriber sees no locks on the first frame and nobody keeps
  Pro past expiry by staying offline.
- `handle(_:)` — purchase results: verified → finish + refresh; `.pending` (Ask to Buy, SCA) → shown
  as pending, unlocked later by `Transaction.updates`; `.userCancelled`.
- `restore()` — `AppStore.sync()` then refresh. The UI says plainly that restoring a purchase does
  not restore training data.

UI: `PaywallView` (custom, so it follows the in-app language override; benefits, plans with
recurring price and monthly equivalent, trial terms from the product, renewal disclosure, Restore,
Terms, Privacy, close button; no countdowns, no pre-selected upsell tricks, no fake discounts) and
`SubscriptionSettingsView` (status, manage/cancel via `manageSubscriptionsSheet`, refund via
`refundRequestSheet`, offer codes via `offerCodeRedemption`, restore).

## Testing

- **Local, in Xcode:** the *GymApp* scheme's Run action uses `StoreKit/Forge.storekit`. Debug →
  StoreKit → Manage Transactions lets you refund, expire, fail renewals and approve Ask to Buy.
- **Unit tests:** `GymAppTests/SubscriptionStoreTests.swift` drives `SKTestSession` (purchase,
  expiry, refund, reinstall, Ask to Buy, grace period) and pins the bounded launch cache. On the
  iOS 27.2 simulator runtime, `SKTestSession` records purchases but `Product.products(for:)` and
  `Transaction.currentEntitlements` ignore it (they return nothing, even for Apple's and
  RevenueCat's reference configurations), so those tests are wrapped in
  `withKnownIssue(isIntermittent: true)`: they are reported as known issues rather than hidden, and
  pass outright on runtimes where StoreKit testing works. Re-check this on each Xcode update.
- **UI tests:** `ProAndPrivacyUITests` cover locks, the paywall's close and restore, settings, and
  a subscriber (`-uiTestPro`, Debug-only) seeing no locks.
- **Sandbox / TestFlight:** required before release — buy each plan, let a sandbox subscription
  renew and expire, cancel, restore on a second device, request a refund. See [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md).
