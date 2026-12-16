# Release checklist

Everything that still needs the owner — an account, money, a legal fact or a public decision — in
one place, in order. Nothing here has been done on your behalf. Code-side work is finished and
tested; details live in the linked docs.

## 1. Facts only you can supply

Fill these in `site/site.config.json → pending` (the website shows "to be confirmed" until then;
`npm run build:strict` refuses to build a launch site while any is missing):

| Key | What | Where it appears |
|---|---|---|
| `supportEmail` | A support address you will answer | Support, contact, accessibility pages |
| `privacyEmail` | Address for privacy and data-rights requests | Privacy policy, contact |
| `operator` | Legal name of whoever publishes the app (you or a company) | Privacy policy (controller), terms |
| `postalAddress` | Postal address required for the controller, if you choose to publish one | Privacy policy, contact |
| `governingLaw` | Jurisdiction for the terms | Terms |
| `sentryRegion` | `EU (Germany)` or `US`, once the Sentry organisation exists | Privacy policy |
| `analyticsRetention` / `diagnosticsRetention` | The retention you set in PostHog and Sentry | Privacy policy |

Also set the support URL and email in App Store Connect to match.

## 2. Services (free tiers are enough to start)

- [ ] **PostHog** — create a project in the **EU** region; disable IP capture; set retention.
      Put the project API key in `Config/Secrets.xcconfig` (`FORGE_POSTHOG_KEY`). See
      [ANALYTICS.md](ANALYTICS.md).
- [ ] **Sentry** — create an iOS project (EU region recommended); enable "Prevent storing of IP
      addresses" and server-side scrubbing; set retention. Put the DSN in `Secrets.xcconfig`
      (`FORGE_SENTRY_DSN`). For symbolicated crashes, create an auth token with
      `project:releases` scope and run `Tools/upload-dsyms.sh` after each archive with
      `SENTRY_AUTH_TOKEN`, `SENTRY_ORG`, `SENTRY_PROJECT` (and `SENTRY_URL=https://de.sentry.io`
      for EU) in your shell — never in the repo.
- [ ] Decide whether you want either at all. Shipping without keys is valid: the switches then
      explain that nothing is sent, and the App Privacy answer becomes *Data Not Collected*.

## 3. App Store Connect

- [ ] Accept the **Paid Applications** agreement and complete banking and tax (needed even for
      TestFlight purchases).
- [ ] Create the app record (see [APP_STORE.md](APP_STORE.md) §8).
- [ ] Create the subscription group *Forge Pro* with `com.alejandronewport.forge.pro.monthly` and
      `…weekly`. **Set the prices** and add to each an introductory offer: *Free*, 1 week, new
      subscribers, all territories. Add localised display names (EN, ES).
- [ ] App Privacy questionnaire as in [APP_STORE.md](APP_STORE.md) §4.
- [ ] Standard Apple EULA; Terms of Use and Privacy Policy links in the description (already in
      the text).
- [ ] Listing text (EN + ES), keywords, screenshots: [APP_STORE.md](APP_STORE.md).

## 4. Website

- [x] Settings → Pages → Source: **GitHub Actions** (deploys `site/` through `pages.yml`).
- [x] After the first deploy, delete `docs/index.html`, `docs/privacy.html`, `docs/site.css`.
- [ ] When the app is live: set `appStore.id` in `site.config.json` and add Apple's badge artwork
      (see [WEBSITE.md](WEBSITE.md#app-store-badge)).

## 5. Build, TestFlight and device checks

- [ ] `Config/Secrets.xcconfig` filled (or deliberately empty).
- [ ] `Tools/archive.sh --upload` (archive, sign, upload, then dSYMs to Sentry when configured).
      Or Product → Archive in Xcode and upload from the Organizer.
- [ ] TestFlight on a real iPhone and iPad:
  - [ ] Setup: reminders on / *Not now* (no system prompt after *Not now*).
  - [ ] A full workout with the app in the background; rest timer and Live Activity end correctly.
  - [ ] Barcode scan; Health grant and deny.
  - [ ] Sandbox: buy monthly (1-week trial shown before confirming), switch to weekly, cancel, let it expire
        (Pro locks again, nothing is lost), restore on a second device, request a refund, redeem
        an offer code.
  - [ ] Analytics and crash switches: off by default; with keys and consent, events reach PostHog
        EU and a test crash reaches Sentry under the `testflight` environment.
- [ ] Regenerate screenshots after any visual change: `Tools/screenshots.sh --all-languages`.

## 6. Submit (your decision)

Attach the subscriptions to the version, answer export compliance (already declared: no non-exempt
encryption) and submit for review. Then set `appStore.id` and redeploy the website.
