# Changelog

All notable changes to Forge are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- **Forge Pro**, an optional auto-renewable subscription (weekly and monthly, one group, one-week free trial) built on
  StoreKit 2 with on-device verification: deeper Progress insights, a programme library with
  templates, cloning and versions, and a nutrition coach. Training, logging, the exercise library,
  nutrition tracking, widgets, Health and backups stay free. A clear paywall with restore, terms
  and privacy links and a close button; Settings → Forge Pro for status, manage/cancel, refunds,
  offer codes and restore. Prices and trials come from the App Store, never from code.
- **Opt-in telemetry**: anonymous usage statistics (PostHog, EU) and crash reports (Sentry), each
  off by default with its own switch in Settings → Privacy and one question during setup. Typed
  events with no free text or health data, no session replay, no autocapture, no tracking, no ATT.
  Builds without keys send nothing.
- The MIT notices for PostHog and Sentry ship inside the app (Settings → Legal and privacy →
  Third-party licences) and read offline.
- A new website (`site/`): landing page, privacy policy, terms, subscriptions, data and privacy,
  support, FAQ, accessibility, licences and contact pages, in English with the main pages in
  Spanish; built without dependencies and deployed by a pinned GitHub Actions workflow, with
  Playwright and Lighthouse checks.
- Accessibility audits in the UI tests for Home, Settings, Forge Pro and the paywall.

### Changed

- Accent-coloured text and tinted controls use a darker (light mode) or brighter (dark mode)
  shade of the accent so they meet WCAG AA contrast; muscle badges and small disclaimers too.
- Labels on filled buttons and selected controls use near-black ink on the orange and green
  fills (white only where it reaches 4.5:1), Settings section headers and the light tertiary text
  are darker, and the website uses the same values: every text/background pair now meets WCAG AA.
- The About screen no longer says Forge contains no third-party code.
- `Tools/screenshots.sh` captures on temporary simulators it deletes afterwards.

### Fixed

- Restoring a backup no longer drops bundled foods from saved meals, recipes and log entries: the
  bundled foods they use (and favourites) now travel with the backup and are matched back to the
  local food database by catalogue id, so their calories are counted again.
- After Settings → Reset or a "Replace" restore, the bundled food database is rebuilt straight away
  instead of staying empty until the next launch.
- If the saved data cannot be opened at launch, Forge now says so on a blocking screen instead of
  silently starting an empty, unsaved session that looked like a fresh install.
- At the largest accessibility text sizes, stat rows stack instead of breaking words letter by
  letter, numbers grow with the text, exercise names and the date are no longer cut off.
- The Open Food Facts request identifies Forge with its own support page, as their terms ask.

### Changed

- Health and camera permission prompts are translated into all ten languages.
- The app and widget versions are set in one place, so they can never disagree.
- 41 unused interface strings were removed; CI now fails on unused or missing keys.

### Project

- Swift sources are formatted with the swift-format bundled in Xcode, checked in CI.
- The UI test suite runs in CI; one test no longer depends on the simulator's language.
- A test pins the 1.0 storage schema so a model change cannot ship without a migration.
- Dependabot's GitHub Actions updates wait for the maintainer to merge them.
- CodeQL runs as a workflow that builds the Swift app the same way CI does.

## [1.0.0] — 2026-11-19

The first public release: the app as prepared for the App Store, plus the project infrastructure
that makes it an open-source project.

### Training

- First-run setup in five short screens: profile, goal and level, schedule, equipment, reminders.
- `WorkoutProgrammingEngine` picks a split, allocates weekly volume per muscle group and fills
  every slot with a scored exercise, inside the user's real time budget.
- `ProgressionEngine`, `AutoregulationEngine`, `RecoveryEngine` and `DeloadEngine` adjust load,
  reps, sets and the next session from what was actually logged — and explain every change.
- Substitution ranked by the reason for the swap: machine taken, only dumbbells, easier, same muscle.
- 500 exercises, each with an original 3D-rendered animation, and instructions in ten languages.
- Live Activity for the active workout, a home-screen widget and App Intents / Shortcuts.

### Nutrition

- BMR (Mifflin-St Jeor), TDEE and macro targets per goal; weight-trend analysis by linear
  regression drives calorie adjustments the user accepts or declines.
- Bundled offline food database (594 foods from USDA FoodData Central), names translated into all
  ten languages and searchable in any of them; optional Open Food Facts barcode lookup.

### Everything else

- Ten languages across the whole interface: English, Spanish, Italian, Turkish, Russian,
  Simplified Chinese, Hindi, Polish, Korean and French.
- Fully on device: no account, no server, no analytics. Export to CSV / JSON and full versioned
  backups that restore on any device.
- 934 unit tests (Swift Testing) and UI tests (XCTest); generated App Store screenshots for
  iPhone 6.9" and iPad 13" in every language; support and privacy pages on GitHub Pages.

### Project

- MIT licence for the source code (the exercise media stays all rights reserved).
- CI on every push and pull request: localisation and tooling checks, a full-history secret scan,
  and a Release build plus the unit tests on macOS.
- Security: CodeQL, Dependabot, secret scanning with push protection, SHA-pinned GitHub-owned
  Actions with read-only tokens, branch rulesets with code-owner review, and a security policy.
- Contributor guide, code of conduct, issue and pull request templates, and Discussions.

[Unreleased]: https://github.com/Ale-Newport/Gym-App/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/Ale-Newport/Gym-App/releases/tag/v1.0.0
