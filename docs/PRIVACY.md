# Privacy

Forge is a local-first app. The short version: **your training and nutrition data stays on your
device unless you personally send it somewhere.**

## What is stored, and where

| Data | Where it lives | Leaves the device? |
|---|---|---|
| Profile (name, date of birth, sex, height, body mass, goals) | SwiftData store in the app's Application Support directory | No |
| Training programs, workout history, every set | Same store | No |
| Body-weight entries, personal records, recovery check-ins | Same store | No |
| Food log, custom foods, saved meals, recipes, nutrition targets | Same store | No |
| Settings, language override, unit preferences | Same store and `UserDefaults` | No |
| Widget snapshot (next workout, today's macros, streak) | A small JSON file in the app's App Group container | No |
| Exercise catalogue and media | Read-only files inside the app bundle | Not applicable |

The store uses iOS Data Protection's default class for app files (*complete until first user
authentication*): it is encrypted at rest and unreadable until the device has been unlocked once
after a restart. It is included in an encrypted iCloud or Finder device backup exactly like any
other app's data. Forge does not sync through iCloud (`cloudKitDatabase: .none`).

## Analytics, crash reports and tracking

There is no tracking and no advertising: no advertising identifier, no data brokers, no App Tracking
Transparency prompt, `NSPrivacyTracking = false` and an empty tracking-domains list.

Two services are compiled in and **both are off until the user switches them on**, separately, during
setup or in Settings › Privacy. A build without keys (`Config/Secrets.xcconfig`) cannot send
anything at all, and the switches show as unavailable.

| | Share usage statistics | Send crash reports |
|---|---|---|
| Service | PostHog, EU cloud (`eu.i.posthog.com`) | Sentry (region set by the project's DSN) |
| Sends | Typed events from `AnalyticsEvent.swift` with codes, counts, flags and duration buckets; app/OS version, device model, locale; a random install ID | Crashes, app hangs, internal errors from `Diagnostics.capture`, 20 % of performance traces; app/OS version, device model, environment; navigation breadcrumbs only |
| Never sends | Profile, body data, weights, sets, food, health data, search terms, typed text, screenshots, session replay | Screenshots, view hierarchy, user, IP-derived user data, file paths (redacted), request bodies, HTTP or touch breadcrumbs |
| Configuration | No autocapture, no screen views, no session replay, no surveys, no feature flags, `personProfiles = .never`, GeoIP disabled | `sendDefaultPii = false`, `beforeSend` and `beforeBreadcrumb` scrubbers in `Telemetry.swift` |
| Withdrawing | Stops immediately; opt-out, reset of the install ID and SDK shutdown | Stops immediately; SDK closed |

`PrivacyInfo.xcprivacy` declares, all *not linked to the user* and *not used for tracking*: Product
Interaction and Device ID (analytics), Crash Data, Performance Data and Other Diagnostic Data (app
functionality). Every event and property is listed in [ANALYTICS.md](ANALYTICS.md).

## Network access

Forge is fully functional with the network switched off: browsing exercises, playing animations,
running a workout, logging sets, editing programs, searching the bundled food database and reading
your progress all work offline.

Apart from the opt-in services above and the App Store (StoreKit, handled by Apple), the app makes
exactly one kind of network request, and only when you ask it to:

**Open Food Facts** (<https://world.openfoodfacts.org>) — used when you search for a packaged
product or scan a barcode. The request contains only the search term or the barcode. It carries no
account identifier, no device identifier and no personal data. Results are cached in memory for the
session. If the request fails, the app falls back to the bundled food database. No API key exists.

Nothing else contacts a server. There is no account, no login and no sync service.

## Purchases

Forge Pro is sold through StoreKit 2. Apple handles payment; the app never sees payment details or
the buyer's identity. Entitlement is read from `Transaction.currentEntitlements` and verified on the
device (`SubscriptionStore.swift`); there is no receipt server. The last verified entitlement is
cached in `UserDefaults` only until its own expiry date, so a subscriber does not see locks flash on
launch.

## Health app

HealthKit integration is **off until you turn it on**, and every feature works without it. When you
enable it, iOS shows its own permission sheet and you choose each data type individually.

- **Read** (optional): body mass, height, active energy, steps, sleep, workouts — used to keep your
  weight trend and energy estimates current.
- **Write** (optional): completed workouts and body-mass entries you log in Forge.

Health data is read into memory to compute what is shown on screen and is never transmitted
anywhere. You can revoke access at any time in Settings → Health → Data Access & Devices, and Forge
continues to work.

## Camera

The camera is used for exactly one thing: reading a barcode on food packaging. Frames are processed
on-device by AVFoundation and are never stored, never written to disk and never uploaded. The camera
is only active while the scanner screen is open.

## Notifications

All notifications are local, scheduled on-device by `UNUserNotificationCenter`. There is no push
server and no remote notification capability. Setup offers two reminders — one on your training
days, one when a rest period ends — on the app's own screen, *before* iOS is asked for permission.
iOS is only asked if you turn at least one on, "Not now" never asks, and nothing is scheduled
without your yes at both steps. The weigh-in and meal reminders are off until you switch them on in
Settings → Notifications, and every category can be changed or turned off there at any time.

## Your data, on your terms

- **Export** (Settings → Data): training and nutrition as CSV or JSON, or a complete versioned JSON
  backup. The file is written to a temporary directory and handed to the iOS share sheet, so you
  decide where it goes.
- **Import**: restore a backup, merging with what is on the device or replacing it. Replacement asks
  for explicit confirmation first.
- **Delete**: Settings → Data → Reset removes everything from the device. Deleting the app removes
  the store with it.

## Children

Forge is a general fitness app. It is not directed at children, and it collects nothing that would
identify anyone.

## Not medical advice

Forge estimates training readiness, recommends loads and calculates energy and macronutrient
targets. These are **estimates produced by documented formulas**, not measurements, diagnoses or
medical advice. The app does not assess injuries and does not replace a doctor, a dietitian or a
coach. See `docs/ALGORITHMS.md` for exactly how every number is produced.
