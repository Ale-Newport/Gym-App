---
name: Forge
description: A no-account gym coach for iPhone and iPad, and the static website that presents it.
colors:
  # Light/dark pairs: the plain key is the light value, "-dark" the dark one, "-contrast" the
  # Increase Contrast value. Source of truth: GymApp/Core/DesignSystem/Theme.swift.
  forge-orange: "#F9531D"
  forge-orange-dark: "#E8511F"
  forge-orange-contrast: "#C63A0E"
  ember-text: "#B8350C"
  ember-text-dark: "#FF6A3D"
  ember-text-contrast: "#9E2D0A"
  ember-text-contrast-dark: "#FF8A63"
  ember-wash: "#FDEAE3"
  ember-wash-dark: "#3A1A0F"
  on-accent: "#08090A"
  web-on-accent: "#08090A"
  nutrition-green: "#1E9E62"
  nutrition-green-dark: "#35C77F"
  nutrition-wash: "#E4F4EC"
  nutrition-wash-dark: "#0E2A1D"
  recovery-blue: "#3B70D6"
  recovery-blue-dark: "#5B92F5"
  recovery-wash: "#E7EDFB"
  recovery-wash-dark: "#111E38"
  chalk-ground: "#F7F6F4"
  iron-ground: "#08090A"
  surface: "#FFFFFF"
  surface-dark: "#131517"
  surface-raised-dark: "#1B1E21"
  fill: "#EFEDEA"
  fill-dark: "#1F2225"
  fill-secondary: "#F3F1EE"
  fill-secondary-dark: "#181B1E"
  separator: "#E3E0DB"
  separator-dark: "#2A2E32"
  separator-contrast: "#8E8A84"
  separator-contrast-dark: "#70767C"
  ink: "#111213"
  ink-dark: "#F5F5F4"
  ink-secondary: "#5C5F63"
  ink-secondary-dark: "#A1A5AA"
  ink-secondary-contrast: "#3A3C3F"
  ink-secondary-contrast-dark: "#D0D3D6"
  ink-tertiary: "#6E7276"
  ink-tertiary-dark: "#80858A"
  ink-tertiary-contrast: "#55585C"
  ink-tertiary-contrast-dark: "#A9ADB2"
  success: "#1B8F4D"
  success-dark: "#35C77F"
  warning: "#B8730B"
  warning-dark: "#E8A33D"
  danger: "#C42D2D"
  danger-dark: "#F06060"
  scrim: "rgba(0, 0, 0, 0.4)"
  # Website-only values (site/src/site.css) that differ from the app's; see Colors > Known drift.
  web-ink: "#111213"
  web-ink-dark: "#F5F5F4"
  web-raised: "#EFEDEA"
  web-line: "#E3E0DB"
  web-line-dark: "#2A2E32"
  web-ink-tertiary: "#64686C"
  web-ink-tertiary-dark: "#80858A"
typography:
  # App: system text styles, sizes shown at the default Dynamic Type size; all scale with it.
  app-large-title:
    fontFamily: "SF Pro (system)"
    fontSize: "34px"
    fontWeight: 700
  app-section-title:
    fontFamily: "SF Pro (system)"
    fontSize: "20px"
    fontWeight: 600
  app-card-title:
    fontFamily: "SF Pro (system)"
    fontSize: "17px"
    fontWeight: 600
  app-body:
    fontFamily: "SF Pro (system)"
    fontSize: "17px"
    fontWeight: 400
  app-label:
    fontFamily: "SF Pro (system)"
    fontSize: "15px"
    fontWeight: 600
  app-overline:
    fontFamily: "SF Pro (system)"
    fontSize: "12px"
    fontWeight: 600
  app-numeric:
    fontFamily: "SF Pro Rounded (system)"
    fontSize: "24px"
    fontWeight: 600
    fontFeature: "tnum"
  # Website: one system stack, no web fonts.
  web-display:
    fontFamily: "-apple-system, BlinkMacSystemFont, \"SF Pro Text\", \"SF Pro Display\", \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "clamp(2.75rem, min(6.6vw, 10vh), 5.75rem)"
    fontWeight: 800
    lineHeight: 0.98
    letterSpacing: "-0.032em"
  web-headline:
    fontFamily: "-apple-system, BlinkMacSystemFont, \"SF Pro Text\", \"SF Pro Display\", \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "clamp(2rem, 4.4vw, 3.75rem)"
    fontWeight: 800
    lineHeight: 1.05
    letterSpacing: "-0.03em"
  web-title:
    fontFamily: "-apple-system, BlinkMacSystemFont, \"SF Pro Text\", \"SF Pro Display\", \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "1.5rem"
    fontWeight: 800
    lineHeight: 1.05
    letterSpacing: "-0.02em"
  web-lede:
    fontFamily: "-apple-system, BlinkMacSystemFont, \"SF Pro Text\", \"SF Pro Display\", \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "clamp(1.125rem, 1.6vw, 1.3125rem)"
    fontWeight: 400
    lineHeight: 1.5
  web-body:
    fontFamily: "-apple-system, BlinkMacSystemFont, \"SF Pro Text\", \"SF Pro Display\", \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "1.0625rem"
    fontWeight: 400
    lineHeight: 1.6
  web-small:
    fontFamily: "-apple-system, BlinkMacSystemFont, \"SF Pro Text\", \"SF Pro Display\", \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "0.9375rem"
    fontWeight: 400
  web-timer:
    fontFamily: "-apple-system, BlinkMacSystemFont, \"SF Pro Text\", \"SF Pro Display\", \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "1.75rem"
    fontWeight: 750
    lineHeight: 1.1
    letterSpacing: "-0.02em"
    fontFeature: "tnum"
rounded:
  sm: "8px"
  md: "14px"
  lg: "20px"
  xl: "28px"
  pill: "9999px"
  web-focus: "4px"
  web-control: "12px"
  web-panel: "16px"
  web-device-phone: "36px"
  web-device-tablet: "28px"
spacing:
  spacing2: "2px"
  spacing4: "4px"
  spacing6: "6px"
  spacing8: "8px"
  spacing12: "12px"
  spacing16: "16px"
  spacing20: "20px"
  spacing24: "24px"
  spacing32: "32px"
  spacing40: "40px"
  screen: "20px"
  card: "16px"
  web-gutter: "clamp(1.25rem, 4vw, 3rem)"
components:
  button-primary:
    backgroundColor: "{colors.forge-orange}"
    textColor: "{colors.on-accent}"
    typography: "{typography.app-card-title}"
    rounded: "{rounded.md}"
    height: "56px"
    width: "100%"
  button-primary-tinted:
    backgroundColor: "rgba(249, 83, 29, 0.14)"
    textColor: "{colors.ember-text}"
    typography: "{typography.app-card-title}"
    rounded: "{rounded.md}"
    height: "56px"
    width: "100%"
  button-secondary:
    backgroundColor: "{colors.fill}"
    textColor: "{colors.ink}"
    typography: "{typography.app-label}"
    rounded: "{rounded.md}"
    height: "44px"
    width: "100%"
  chip:
    backgroundColor: "{colors.fill}"
    textColor: "{colors.ink-secondary}"
    rounded: "{rounded.pill}"
    padding: "8px 12px"
  chip-selected:
    backgroundColor: "rgba(249, 83, 29, 0.15)"
    textColor: "{colors.forge-orange}"
    rounded: "{rounded.pill}"
    padding: "8px 12px"
  card:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg}"
    padding: "{spacing.card}"
  inset-group:
    backgroundColor: "{colors.fill}"
    rounded: "{rounded.md}"
    padding: "{spacing.spacing12}"
  search-field:
    backgroundColor: "{colors.fill}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    padding: "0 12px"
    height: "44px"
  web-appstore-soon:
    backgroundColor: "{colors.surface-dark}"
    textColor: "{colors.web-ink-dark}"
    rounded: "{rounded.web-control}"
    padding: "0.95rem 1.4rem"
  web-week-day:
    backgroundColor: "{colors.iron-ground}"
    textColor: "{colors.ink-secondary-dark}"
    height: "4.25rem"
    padding: "0 0.85rem"
  web-week-day-current:
    backgroundColor: "{colors.forge-orange}"
    textColor: "{colors.web-on-accent}"
    height: "4.25rem"
    padding: "0 0.85rem"
  web-pro-band:
    backgroundColor: "{colors.forge-orange}"
    textColor: "{colors.web-on-accent}"
    padding: "clamp(4.5rem, 10vw, 8rem) clamp(1.25rem, 4vw, 3rem)"
---

<!-- Written by the Impeccable `document` playbook from the code (Theme.swift, Components.swift,
ScreenHeader.swift, site/src/site.css) and the review screenshots. The North Star, colour display
names and atmosphere language were inferred from PRODUCT.md and the code, not confirmed with the
owner in an interview; revise them freely. App components in the frontmatter show the light
appearance; website components show the dark default. -->

# Design System: Forge

## Overview

**Creative North Star: "The Gym-Floor Instrument"**

Forge looks like a well-made training instrument: a near-neutral body, one hot orange that means "act here", big steady numbers you can read between sets, and nothing decorative in the way. The app is native SwiftUI first: system tab bar (a sidebar on iPad), SF type through Dynamic Type, SF Symbols, system sheets and lists. Brand lives in the layer iOS leaves open: the accent tint, the warm neutrals, the rounded tabular digits and the generous gym-sized controls.

Density is moderate and glanceable. Screens are stacks of single-level cards on a warm chalk (light) or iron-black (dark) ground; grouping inside a card uses a tinted inset, never a second card. Light and dark are both deliberate, and every colour has an Increase Contrast path where it matters.

The website borrows the app's world for a Persuade surface: iron-black ground by default, heavy tightly tracked system type, real device screenshots in hairline frames, and orange owning whole fields (today's day on the week rail, the Pro band). It has no gradients, no glass and no web fonts, and works without JavaScript. PRODUCT.md binds this: "Native, not web-like; no AI-style gradients; no dark patterns in the paywall."

**Key Characteristics:**
- One warm red-orange accent on warm neutrals; green and blue are reserved for nutrition and recovery.
- Separate fill and text values of the accent, so orange text stays legible.
- System typography only; numbers in a rounded, tabular face that scales with Dynamic Type.
- Flat, hairline-bordered surfaces; shadows only on things that float.
- 56pt controls for anything touched mid-set.

## Colors

A warm, almost monochrome palette (chalk, graphite, iron black) with one high-energy orange and two quieter area colours.

### Primary
- **Forge Orange** (#F9531D light, #E8511F dark, #C63A0E with Increase Contrast in light): `appAccent`. Fills, icons, rings, progress bars, charts and the prominent primary button. On the website `--accent` is #F9531D in both themes and fills the current week-rail day, the Pro band, the skip link, selection and the tick marks.
- **Ember Text** (#B8350C light, #FF6A3D dark; #9E2D0A / #FF8A63 with Increase Contrast): `appAccentText`. The accent *as text*: links, tinted-button labels and the app-wide `.tint(...)` set on the root and tab view. The code comment requires at least 4.5:1 on every surface and on the 14% accent wash. Website equivalent: `--accent-ink` (#FF6A3D dark, #B8350C light), used for links, day names and focus rings.
- **Ember Wash** (#FDEAE3 / #3A1A0F): `appAccentMuted`, a quiet accent background.
- **On Orange**: content on a filled orange surface: iron black (#08090A, 5.3–6:1) in the app (`appOnAccent`) and on the website (`--on-accent`). The app's Increase Contrast light accent (#C63A0E) takes white instead (5.2:1). Other fills take `Color.on(fill)`: ink on the greens, white on light-mode blue and red, ink on their dark-mode variants.

### Secondary
- **Field Green** (#1E9E62 / #35C77F) with its wash (#E4F4EC / #0E2A1D): `appNutrition`. Nutrition surfaces, so food and training read as different areas.

### Tertiary
- **Recovery Blue** (#3B70D6 / #5B92F5) with its wash (#E7EDFB / #111E38): `appRecovery`. Rest, recovery and calm states: the rest-timer bar, readiness, and the `ExplanationNote` ("why the app did that").

### Neutral
- **Chalk Ground / Iron Ground** (#F7F6F4 / #08090A): `appBackground`, the screen ground. These are also the website's `--ground` and its `theme-color` meta values.
- **Card White / Graphite Surface** (#FFFFFF / #131517): `appSurface`, cards. **Graphite Raised** (#1B1E21) is `appSurfaceElevated` in dark (white in light): floating bars, the tour card, device frames on the web.
- **Warm Fill / Graphite Fill** (#EFEDEA / #1F2225), plus a secondary step (#F3F1EE / #181B1E): control backgrounds such as the secondary button, unselected chips, the search field, inset groups and progress-bar tracks.
- **Hairline** (#E3E0DB / #2A2E32; #8E8A84 / #70767C with Increase Contrast): `appSeparator`, used for card strokes at 60% opacity and dividers.
- **Ink** (#111213 / #F5F5F4), **Ink Secondary** (#5C5F63 / #A1A5AA) and **Ink Tertiary** (#6E7276 / #80858A): three text levels. Secondary and tertiary both darken (light) or lighten (dark) under Increase Contrast.
- **Scrim**: black at 40%, behind full-screen overlays such as the first-run guide.

### Status and data
- **Success** (#1B8F4D / #35C77F), **Warning Amber** (#B8730B / #E8A33D), **Danger** (#C42D2D / #F06060). Warning also marks a progress bar that runs past 100% (`warnsOnOverflow`).
- **Muscle-group palette**: 18 fixed light/dark pairs in `Color.forGroup(_:)` (Theme.swift), used for charts and volume bars. They are chosen to separate under common colour-vision deficiencies, and every chart also labels its series.

### Known drift (current fact, not a rule)
Reconciled on 2026-12-09: `site.css` now uses Theme.swift's ink, raised, line and tertiary values (the app's light tertiary moved to #64686C, 5.2:1, because #6E7276 was 4.49:1), text on orange is iron black on both, and the website's Increase Contrast mode uses the app's high-contrast accent text and separators. Remaining, by choice: the website keeps the bright accent (#F9531D) as its fill in dark mode too. The `web-*` tokens in the frontmatter predate this and now match their app counterparts.

### Named Rules
**The Fill-or-Ink Rule.** Orange as a fill uses `appAccent` / `--accent`. Orange as text, links or tint uses `appAccentText` / `--accent-ink`. Never set body-size text in the fill orange on a light surface (#F9531D on #F7F6F4 is 3.1:1).

**The Three Areas Rule.** Orange is training and action, green is nutrition, blue is recovery and explanation. Don't borrow an area colour for decoration.

**The Paired Colour Rule.** Every app colour is a light/dark pair declared in Theme.swift. Call sites use the semantic name, never a raw hex or `Color.white`.

## Typography

**Display Font:** SF Pro (system), via `-apple-system, BlinkMacSystemFont, "SF Pro Text", "SF Pro Display", "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif` on the web
**Body Font:** SF Pro (system)
**Numeric Font:** SF Pro Rounded with monospaced digits (app); `tabular-nums` on the web timer

**Character:** One family doing everything, with personality from weight and tracking rather than a brand face. In the app the type is restrained and native. On the web it is heavy (800) and tightly tracked (-0.03em) at display sizes, so headlines feel athletic and dense.

### Hierarchy
- **Large Title** (700, Large Title style): top-level screen titles in `ScreenHeader`, one line, shrinking to 70% before truncating.
- **Section Title** (600, Title 3): `SectionHeader` titles above grouped content.
- **Card Title** (600, Headline): card headings and the primary button label.
- **Body** (400, Body): running text. Secondary copy uses Subheadline or Footnote in Ink Secondary.
- **Label** (600, Subheadline): secondary-button labels and selected chips (unselected chips use 400).
- **Overline** (600, Caption, uppercased at the call site): small labels above card content, such as "SESSION DONE" and "RECOVERY", and stat-tile labels.
- **Numeric** (600, rounded, tabular): weights, reps, timers and stats, via `.appNumericFont(size)`. Most common sizes are 17 and 15; stat tiles use 24; the rest timer reaches 56. Scales relative to Body, Title 2 or Large Title depending on size.
- **Web Display** (800, clamp up to 5.75rem, line-height 0.98): the hero h1, max 12ch. The closing "Start on Monday." uses a larger clamp up to 6rem.
- **Web Headline** (800, clamp(2rem, 4.4vw, 3.75rem), line-height 1.05): day-section h2s, max 16ch, led by an Ember Text day name ("Monday.").
- **Web Body** (400, 1.0625rem / 1.6): base text. Lede 1.125–1.3125rem in ink-2; section copy capped at 34–38rem; reading pages at a 46rem column.

### Named Rules
**The Steady Digits Rule.** Any number that changes while you watch (sets, reps, kg, timers) uses tabular figures, so the layout never twitches. In the app that means the rounded numeric face, scaled with Dynamic Type.

**The System Face Rule.** No custom or web fonts, in the app or on the site. Hierarchy comes from weight, size and tracking.

## Layout

**App.** The spacing scale is 2–40pt (`Metrics.spacing2…spacing40`), mostly 4pt steps. Screens have 20pt horizontal padding (`screenPadding`) and cards have 16pt padding. Reading content is capped at 620pt on iPad (`readableWidth`). The shell is five tabs (Home, Workout, Exercises, Nutrition, Progress) with `.sidebarAdaptable`, so iPad shows a sidebar. Root screens hide the navigation bar and draw `ScreenHeader`: title and actions on one row, inside the safe area, on the ground colour. Pushed screens keep the system bar and swipe-back. Layouts adapt to Dynamic Type: `StatRow` stacks vertically at accessibility sizes, and `ScaledTileGrid` widens its minimum column with the text size. Chips wrap with `FlowLayout` (8pt gaps).

**Website.** Content is capped at 76rem with a fluid gutter of clamp(1.25rem, 4vw, 3rem). A sticky header (3.5rem) sits above a sticky seven-day week rail (4.25rem, seven columns of at least 4.5rem, scrolling sideways when narrow). The hero is a 1.35fr / 1fr grid filling the first viewport minus header and rail, so the rail always sits on the fold. Day sections are two-column (copy + device), with the media side alternating on even days, padded clamp(4.5rem, 10vw, 8.5rem) and separated by hairlines. Breakpoints: 56rem (everything single-column), 40rem (header nav collapses to the language pill), 30rem (tighter phones and footer).

### Named Rules
**The Gym Thumb Rule.** Anything used mid-set (primary buttons, rest-timer adjusters) is at least 56pt tall (`gymTapTarget`). Everything else tappable is at least 44pt (`minimumTapTarget`).

## Elevation & Depth

Depth is mostly tonal: ground, then surface, then fill, with 0.5pt hairline strokes (app cards) or 1px lines (web). Shadows are reserved for things that float over content.

### Shadow Vocabulary
- **Floating bar** (Ink at 12%, radius 18, y −4): the rest-timer bar pinned at the bottom of an active workout. A smaller version (radius 12, y −2) is used on the "rest finished" capsule.
- **Overlay card** (black at 18%, radius 24, y 8): the guided-tour card over the scrim.
- **Web float** (`--shadow`: `0 30px 60px -24px rgb(0 0 0 / 0.75), 0 12px 24px -12px rgb(0 0 0 / 0.5)` dark; warm brown at 0.35 / 0.2 in light): only the hero phone and the rest-timer dial.

### Named Rules
**The Only-Floaters Rule.** Shadows only on elements that float over other content. Cards and device frames lower down the page stay flat: "Only the hero phone floats" (site.css).

## Shapes

Continuous ("squircle") corners throughout the app on four steps: 8pt for small inner elements, 14pt for buttons, fields and inset groups, 20pt for cards and the rest bar, 28pt for the tour card. Chips and progress tracks are capsules. The website uses rounded rects for controls (12px App Store pill, 16px panels), device frames close to the real hardware (36px phone, 28px tablet), 999px pills for the language switch, and a 4px radius on focus rings. Otherwise the web is square and rule-based: hairline borders, full-bleed bands, no cards on the landing page.

## Components

### Buttons
Tactile and confident, full width and sized for the gym.
- **Shape:** gently rounded rect (14pt, continuous).
- **Primary (prominent):** orange fill, white Headline label, at least 56pt tall, full width. It shrinks to 97.5% when pressed with a quick spring (response 0.25, damping 0.7), and fades to 45% when disabled.
- **Primary (tinted):** `PrimaryButtonStyle(isProminent: false)` puts the tint at 14% behind an Ember Text label ("View summary" on Home). With a non-accent tint (Recovery Blue, for example), the label uses that tint.
- **Secondary:** Warm Fill background, Ink label in Subheadline semibold, at least 44pt tall, presses to 98%.
- **Header actions:** an icon (Title 3 SF Symbol) in Forge Orange with a 44pt hit area, optionally with a semibold tabular badge. No background.
- **Website "Coming soon to the App Store":** Graphite Surface with a hairline border, 12px radius, 650-weight label, an orange clock glyph. It becomes the official badge image once an App Store ID exists.

### Chips
- **Style:** capsule with 12×8pt padding, Subheadline type, optional leading SF Symbol at Caption size.
- **State:** unselected is Warm Fill with Ink Secondary text. Selected is the tint at 15% with a 1pt tint stroke at 50% and semibold tint text. The default tint is Forge Orange; call sites pass Recovery Blue or Warning for other meanings. `ToggleChip` adds a selection haptic and the button/selected traits.

### Cards / Containers
- **Corner Style:** 20pt continuous.
- **Background:** Card White / Graphite Surface.
- **Shadow Strategy:** none (see Elevation).
- **Border:** 0.5pt Hairline at 60% opacity.
- **Internal Padding:** 16pt.
- **Inside a card:** `InsetGroup` (Warm Fill, 14pt corners, 12pt padding) instead of a nested card.

### Inputs / Fields
- **Style:** `SearchField` is a Warm Fill rounded rect (14pt), at least 44pt tall, with a footnote magnifier and a clear button, both in Ink Tertiary. It lives in the content because root screens hide the navigation bar. Settings-shaped content uses system grouped lists and controls (toggles and pickers tinted with Ember Text).
- **Focus (web):** 2px Ember Text outline, 3px offset, 4px radius. On the orange Pro band the outline switches to iron black.

### Navigation
- **App:** system `TabView` (five tabs, SF Symbols, Ember Text tint), which becomes a sidebar on iPad. `ScreenHeader` holds the root titles.
- **Website header:** sticky, ground-coloured, hairline bottom border. Brand mark (32px icon at 8px radius plus "Forge" in 800). Nav links in Ink Secondary turn Ink on hover or when current. The language link is a hairline pill.

### Week Rail (signature, website)
A sticky `<nav>` of seven day links (bold three-letter abbreviation over a small capability label) divided by hairlines. On hover a day takes the Graphite Surface. The current day (`aria-current="true"`) becomes a solid Forge Orange cell with iron-black text. Days are plain anchors that work without JavaScript; `site.js` lights today on load and then the day being read. Colour changes ease over 0.3s with `cubic-bezier(0.16, 1, 0.3, 1)`.

### Rest Timer (signature)
- **App:** a floating Graphite Raised bar with a Recovery Blue stroke, a large rounded countdown in Recovery Blue, a 6pt blue progress bar, and 56pt "−/+" and "Skip" controls.
- **Website:** a circular dial overlapping the hero phone, with an orange ring on a line-coloured track and a tabular "1:30". It is the page's one authored motion: a real 90-second countdown that starts 1.2s after load and stays frozen at 1:30 under `prefers-reduced-motion`.

### Stats and progress
`StatTile` is an Overline label, a 24pt numeric value and an optional Caption 2 caption, read by VoiceOver as one element. `ProgressBar` is an 8pt capsule on Warm Fill that turns amber past 100% when asked. `ProgressRing` is a 10pt round-capped stroke that eases over 0.4s.

### Explanation Note
Every automatic decision carries one: a sparkles glyph and Footnote text in Ink Secondary on the tint at 8% (Recovery Blue by default), with 14pt corners.

## Do's and Don'ts

### Do:
- **Do** take every colour from Theme.swift by semantic name (`appAccent`, `appAccentText`, `appOnAccent`, `appSurface`…), and add new colours there as light/dark pairs, with Increase Contrast variants for text and separators.
- **Do** use `appAccentText` / `--accent-ink` for orange text, links and tints, and `appAccent` / `--accent` only for fills, icons and charts.
- **Do** keep mid-set controls at least 56pt (`Metrics.gymTapTarget`) and every other tappable at least 44pt.
- **Do** set numbers with `.appNumericFont(_:)` so they stay tabular and follow Dynamic Type.
- **Do** group content inside a card with `InsetGroup`. One level of card only.
- **Do** use system controls, SF Symbols, sheets and grouped lists. Brand goes through tint, type and colour.
- **Do** honour Reduce Motion and `prefers-reduced-motion`. On the web every animation is inside a `no-preference` query, and the rest dial freezes.
- **Do** show real UI-test screenshots in hairline device frames on the website.

### Don't:
- **Don't** use gradients or glassmorphism. The site brief and PRODUCT.md both rule them out.
- **Don't** ship web-shaped or reinvented controls in the app. PRODUCT.md: "Native, not web-like".
- **Don't** nest cards, or add shadows to resting cards and down-page device frames.
- **Don't** hard-code `Color.white` or hex values at call sites; use `appOnAccent` and the semantic palette.
- **Don't** use green or blue for training actions, or orange for nutrition or recovery.
- **Don't** add web fonts, a framework or trackers to the website, or anything that needs JavaScript to read or navigate.
- **Don't** use countdowns, pre-ticked options or invented numbers as visual devices. The only timer is the real rest timer.
