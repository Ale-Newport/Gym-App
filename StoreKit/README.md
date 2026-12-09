# Local StoreKit testing

`Forge.storekit` mirrors the "Forge Pro" subscription group so purchases can be tested in the
Simulator and in unit tests without App Store Connect. **Its prices and the one-week trial are test
values only** — the real prices, territories and offers are set in App Store Connect, and the app
always shows what StoreKit returns. Product ids must match `AppConfig.Pro` and App Store Connect.

Run the app from Xcode (the GymApp scheme uses this file), then Debug → StoreKit → Manage
Transactions to approve Ask to Buy, refund, expire, or force billing retry and grace periods.
`GymAppTests/SubscriptionStoreTests.swift` drives the same scenarios with `SKTestSession`.
