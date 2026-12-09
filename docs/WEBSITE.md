# Website

<https://ale-newport.github.io/Gym-App/> — the landing page, legal pages and support for Forge.
Source in `site/`, built to `_site/` (git-ignored) and deployed by `.github/workflows/pages.yml`.

## Layout

```
site/
  site.config.json     URLs, copyright holder, App Store id, and every value still pending
  build.mjs            the whole build: no dependencies, Node 20+
  serve.mjs            local server under /Gym-App/ with gzip, like GitHub Pages
  src/layout.html      shared <head>, header, footer
  src/site.css         the design (inlined into every page at build time)
  src/site.js          progressive enhancement only: week rail, rest timer, demo video
  src/pages/**.html    one file per page; Spanish under src/pages/es/
  assets/              screenshots (webp, 600 px + 360 px), demo video, icons, og.jpg
  tests/               Playwright spec and the Lighthouse runner
```

Pages: `/`, `/privacy/`, `/terms/`, `/subscriptions/`, `/data-privacy/`, `/support/`, `/faq/`,
`/accessibility/`, `/licenses/`, `/contact/`, `/404.html`, and Spanish versions of `/`, privacy,
terms, subscriptions, support and FAQ under `/es/`. `privacy.html` redirects to `/privacy/` so the
address already given to App Store Connect keeps working. The build also writes `sitemap.xml`,
`robots.txt`, hreflang links, canonical URLs, Open Graph data and JSON-LD.

## Writing a page

Each page starts with a header comment, then plain HTML:

```html
<!--page {"title": "…", "description": "…", "nav": "support", "alternate": "/es/support/"} -->
<section class="doc">…</section>
```

Tokens the build fills: `{{base}}`, `{{link:/path/}}` (localised, checked), `{{year}}`,
`{{lastUpdated}}`, `{{updatedLine}}`, `{{repoUrl}}`, `{{issuesUrl}}`, `{{copyrightHolder}}`,
`{{appStore}}` / `{{appStore:large}}`, and `{{pending:key}}`.

## Pending values

Facts only the owner can supply (support and privacy emails, the legal operator and address,
governing law, Sentry region, retention periods) live in `site.config.json → pending` as `null`.
A `{{pending:key}}` token renders as a visible "to be confirmed" marker, never as an invented
value. `npm run build:strict` fails while any remain: use it for the launch build.

## App Store badge

While `appStore.id` is `null` the badge component renders "Coming soon to the App Store", with no
link. When the app is live, set the id and add Apple's official badge artwork, downloaded from
Apple's [marketing resources](https://developer.apple.com/app-store/marketing/guidelines/), as
`site/assets/badges/app-store-en.svg` and `app-store-es.svg`. The build fails if the id is set and
the artwork is missing, so a half-configured badge cannot ship. Do not recolour or redraw it.

## Commands

```bash
cd site
npm ci
node build.mjs            # build and check links, titles, headings, images
node serve.mjs            # http://localhost:4173/Gym-App/
npm test                  # Playwright
npm run test:live         # Playwright against https://ale-newport.github.io/Gym-App/
node tests/lighthouse.mjs [--mobile]
```

## Deploying

`pages.yml` builds and tests on every pull request, and on pushes to `main` that touch `site/`
it also uploads `_site` and deploys it. All actions are GitHub-owned and pinned by commit SHA;
the deploy job alone gets `pages: write` and `id-token: write`.

The repository's Pages source is **GitHub Actions** (Settings → Pages), and only `main` may deploy
to the `github-pages` environment. The first site, a single page served from `docs/`, has been
removed; its `privacy.html` address redirects to `/privacy/`.

The website itself sets no cookies, loads nothing from third parties and has no analytics.
