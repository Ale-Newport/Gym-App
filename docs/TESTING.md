# Testing

| Layer | Where | Runs | Count |
|---|---|---|---|
| Unit (Swift Testing) | `GymAppTests/` | CI on every push and PR; ~15 s locally | 959 tests, 87 suites |
| UI (XCTest) | `GymAppUITests/` | CI ("UI tests" job); ~14 min locally | 29 tests, 6 classes |
| Website e2e (Playwright) | `site/tests/site.spec.mjs` | `pages.yml` on PRs and pushes to `main` | 48 checks (desktop + phone) |
| Website quality (Lighthouse) | `site/tests/lighthouse.mjs` | locally, before a release | 5 key pages × desktop/mobile |
| Tooling and localisation | `Tools/*.py` | CI | every key defined, used and translated in 10 languages |

## Simulators: always temporary

UI tests reset the app's data (`-uiTestResetStore`), so they must never run on a simulator that
holds someone's own data. Every script here creates its own simulator and deletes it by UDID:

```bash
Tools/with-temp-sim.sh "iPhone 18 Pro" -- bash -c 'xcodebuild test -project GymApp.xcodeproj -scheme GymApp -destination "id=$SIM_UDID"'
```

`Tools/screenshots.sh` and `Tools/website-shots.sh` do the same. None of them touches a simulator
they did not create; check with `xcrun simctl list devices | grep Forge-` that nothing is left.

## Unit tests

```bash
Tools/with-temp-sim.sh "iPhone 18 Pro" -- bash -c 'xcodebuild test -project GymApp.xcodeproj -scheme GymApp -destination "id=$SIM_UDID" -only-testing:GymAppTests'
```

They cover the engines (programme generation, progression, deload, recovery, nutrition targets,
substitution), repositories and persistence (including a pinned 1.0 schema), backup/import, data
reset, localisation lookups, the telemetry consent and event-content rules
(`TelemetryTests`), and the subscription store (`SubscriptionStoreTests`).

**Known issue:** on the iOS 27.2 simulator runtime `SKTestSession` does not feed
`Product.products(for:)` or `Transaction.currentEntitlements`, so the StoreKit session tests are
wrapped in `withKnownIssue(isIntermittent: true)` and show as *known issues* (12) rather than
failures. They pass outright where StoreKit testing works. See [SUBSCRIPTIONS.md](SUBSCRIPTIONS.md).

## UI tests

| Class | Covers |
|---|---|
| `OnboardingUITests` | setup end to end, notification opt-in and "Not now", resume |
| `WorkoutUITests` | start, log sets, rest timer, swap, finish, discard |
| `NavigationUITests` | every tab, library search/filter/empty state, exercise detail, in-app language switch |
| `NutritionUITests` | food search, logging, water |
| `ProAndPrivacyUITests` | Pro lock → paywall (close, restore), subscriber sees no locks (`-uiTestPro`), Forge Pro settings, privacy switches off by default, **accessibility audit** of Home, Settings, Forge Pro and the paywall |
| `AppStoreScreenshotTests` | not assertions: generates the App Store and website screenshots |

Debug-only launch arguments (compiled out of Release): `-uiTestResetStore`, `-uiTestScenario
<name>`, `-uiTestInitialTab <tab>`, `-uiTestOpenProgram`, `-uiTestDisableAnimations`,
`-uiTestPro`.

The accessibility audit fails on any issue except two classes that the audit cannot attribute
correctly and that are checked by eye instead: contrast issues with no element (system list
chrome) or under the translucent tab bar, and "Dynamic Type partially unsupported" on system
`Link`/back-button text. They are printed as `AUDIT-WARNING` lines.

## Website

```bash
cd site
npm ci
npx playwright install chromium
npm test                 # builds, serves on :4173 and runs Playwright (desktop + phone)
npm run serve &          # then, for Lighthouse:
node tests/lighthouse.mjs            # desktop
node tests/lighthouse.mjs --mobile   # mobile; reports in site/lighthouse/
npm run test:live        # the same Playwright checks against the published site
```

The build itself (`node build.mjs`) already fails on a broken link or anchor, a missing title,
description, canonical or `h1`, an image without `alt`/size, or an unfilled token. Playwright adds:
status and one `h1` per page, language attributes, no third-party requests, no horizontal
overflow, the week rail, the pre-launch App Store line, the language switch, the 404 page, the old
`privacy.html` address, reduced motion, no-JavaScript reading and the skip link.

Last measured (2026-12-09, local server with gzip like GitHub Pages):

| Page | Desktop perf / a11y / best practices / SEO | Mobile |
|---|---|---|
| `/` | 96 / 100 / 100 / 100 | 100 / 100 / 100 / 100 |
| `/privacy/` | 98 / 100 / 100 / 100 | 100 / 100 / 100 / 100 |
| `/subscriptions/` | 99 / 100 / 100 / 100 | 100 / 100 / 100 / 100 |
| `/faq/` | 99 / 100 / 100 / 100 | 100 / 100 / 100 / 100 |
| `/es/` | 96 / 100 / 100 / 100 | 100 / 100 / 100 / 100 |

## Only on a real device

Purchases with a Sandbox account, notifications permission, background rest timer and Live
Activity, barcode scanning with the camera, and Health permissions. The checklist is in
[RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md).
