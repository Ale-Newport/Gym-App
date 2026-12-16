# Analytics and crash reporting

Two services, both opt-in, both off by default, both inert in a build without keys. Product
analytics answer "is the app doing its job?"; crash reporting answers "is it broken?". They never
overlap: PostHog gets product events, Sentry gets errors, and neither gets user content.

Code: `GymApp/Core/Telemetry/` — `Telemetry.swift` (consent, start/stop, sinks, scrubbing) and
`AnalyticsEvent.swift` (the only events that exist). Tests: `GymAppTests/TelemetryTests.swift`.

## Consent

| Switch (Settings › Privacy, and once during setup) | Default | Effect when turned off |
|---|---|---|
| Share usage statistics → PostHog | Off | `optOut()`, identifier reset, SDK closed; nothing queued is sent |
| Send crash reports → Sentry | Off | `SentrySDK.close()` |

Consent is stored in `UserDefaults` (`privacy.analyticsConsent`, `privacy.diagnosticsConsent`) as
undecided / granted / denied. The privacy step in setup appears only on a first run of a build that
has at least one key. No App Tracking Transparency prompt: nothing tracks.

## Keys

`Config/Forge.xcconfig` includes the git-ignored `Config/Secrets.xcconfig` (template:
`Config/Secrets.example.xcconfig`):

```
FORGE_POSTHOG_KEY = phc_…           # PostHog project API key (public by design, but keep it out of git)
FORGE_POSTHOG_HOST = https:/$()/eu.i.posthog.com
FORGE_SENTRY_DSN = https:/$()/…@….ingest.de.sentry.io/…
```

The values reach `Info.plist` (`ForgePostHogKey`, `ForgePostHogHost`, `ForgeSentryDSN`). Empty or
unexpanded values count as "no key" (`TelemetryKeys.fromBundle`). In CI, write `Secrets.xcconfig`
from repository secrets before archiving; never commit it.

Environment (`development` / `testflight` / `production`) comes from `AppTransaction` at launch and
is sent to Sentry, so TestFlight crashes never mix with production ones.

## Events

Every event is a case of `AnalyticsEvent`. Properties are only codes, counts and yes/no flags
(`AnalyticsValue`) — the type has no case for free text, numbers measured from the user's body, or
dates. `TelemetryTests.propertiesAreContentFree` pins that.

| Event | Properties | Sent from |
|---|---|---|
| `onboarding_started` | — | `OnboardingViewModel` |
| `onboarding_step_completed` | `step` (step id), `step_number` | `OnboardingViewModel.advance` |
| `onboarding_completed` | — | `OnboardingViewModel.finish` |
| `program_created` | `source`: generated, regenerated, manual, cloned, template | `OnboardingViewModel`, `ProgramViewModel` |
| `workout_started` | — | `WorkoutRepository.startSession` / `startEmptySession` |
| `workout_completed` | `duration`: lt_30m, 30_60m, 60_90m, gt_90m | `ActiveWorkoutViewModel` |
| `workout_discarded` | — | `ActiveWorkoutViewModel` |
| `feature_used` | `feature`: exercise_swapped, exercise_added, barcode_scanned, data_exported, data_imported, health_connected, exercise_animation_viewed | various |
| `search_performed` | `area`: exercises, foods; `has_results` | `ExerciseLibraryView` (after 1.5 s of no typing), `FoodSearchView` |
| `filter_applied` | `area`, `filter` (filter kind, e.g. muscle) | `ExerciseLibraryView` |
| `paywall_viewed` | `source`: settings, progress, programLibrary, nutritionCoach | `PaywallView` |
| `paywall_plan_selected` | `product_id` | `PaywallView` |
| `purchase_started` / `_cancelled` / `_pending` | `product_id` | `PaywallView` |
| `purchase_completed` | `product_id`, `is_trial` (started the free trial) | `PaywallView` |
| `purchase_failed` | `product_id`, `reason` (error domain.code) | `PaywallView` |
| `restore_started` / `restore_failed` | — | `PaywallView`, `SubscriptionSettingsView` |
| `restore_completed` | `is_pro` | same |

PostHog's own `Application Opened` / `Installed` / `Updated` lifecycle events are on (they carry
only app version and build). Screen views, autocapture, session replay, surveys, feature flags and
person profiles are off.

## Funnels to build in PostHog

1. **Activation:** `Application Installed` → `onboarding_started` → `onboarding_completed` →
   `workout_started` → `workout_completed`.
2. **Habit:** `onboarding_completed` → `program_created` → `workout_completed` (second occurrence
   within 7 days).
3. **Monetisation:** `paywall_viewed` (by `source`) → `paywall_plan_selected` → `purchase_started` →
   `purchase_completed` (split by `is_trial`: trial starts vs. direct paid purchases); watch `purchase_failed.reason` and `purchase_pending`.
4. **Setup drop-off:** `onboarding_step_completed` broken down by `step_number`.

Remember the denominator is only people who opted in; conversion rates are indicative, not census
numbers.

## Crash reporting (Sentry)

| Captured | Not captured |
|---|---|
| Crashes, app hangs (> 2 s), watchdog terminations | Screenshots, view hierarchy |
| `Diagnostics.capture(error, area:)` for persistence, store, media, export and health failures | User, IP-derived user data (`sendDefaultPii = false`) |
| 20 % of performance traces (app start, UI load) | Network, file-IO and Core Data spans; HTTP, touch and console breadcrumbs |
| Navigation and lifecycle breadcrumbs (max 30) | File paths (redacted to `<path>` by `DiagnosticsScrubber`), device name, server name, request data |

### dSYMs

Symbolicated stack traces need the dSYMs. `Tools/upload-dsyms.sh` uploads an archive's dSYMs with
`sentry-cli` when `SENTRY_AUTH_TOKEN`, `SENTRY_ORG` and `SENTRY_PROJECT` are set, and does nothing
otherwise. Run it after archiving (or add it as an Archive post-action). Never put the auth token in
the repository or the app.

## Operating it

- Set data retention in each service to the shortest period that still answers the questions above,
  then put it on the website (`site/site.config.json` → `pending.analyticsRetention`,
  `pending.diagnosticsRetention`).
- PostHog: project in the EU region; disable "Capture IP" if the plan allows.
- Sentry: enable "Prevent storing of IP addresses" and data scrubbing in project settings; choose
  the EU (`de`) region if the organisation is new.
- Adding an event: add a case to `AnalyticsEvent`, give it only `AnalyticsValue` properties, call
  `Analytics.track`, add a row above, and check it against the privacy policy.
