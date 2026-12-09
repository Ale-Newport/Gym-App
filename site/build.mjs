#!/usr/bin/env node
// Builds Forge's website into _site/ from site/src. No dependencies: Node's standard library only.
//
//   node site/build.mjs            build, then check every page and link
//   node site/build.mjs --strict   also fail while any launch value in site.config.json is pending
//
// Pages are plain HTML fragments under src/pages, each opening with a JSON header comment:
//   <!--page {"title": "...", "description": "...", "alternate": "/es/privacy/"} -->
// The path under src/pages is the URL path. Tokens such as {{base}} and {{appStore}} are filled
// from site.config.json, so the App Store ID, contact details and legal identity live in one file.

import { readFileSync, writeFileSync, mkdirSync, rmSync, readdirSync, statSync, cpSync, existsSync } from "node:fs";
import { join, dirname, relative, sep } from "node:path";
import { fileURLToPath } from "node:url";

const root = dirname(fileURLToPath(import.meta.url));
const out = join(root, "..", "_site");
const strict = process.argv.includes("--strict");
const config = JSON.parse(readFileSync(join(root, "site.config.json"), "utf8"));
const base = config.basePath;

const strings = {
  en: {
    skip: "Skip to content",
    nav: { week: "The week", pro: "Forge Pro", privacy: "Privacy", support: "Support" },
    otherLanguage: "Español",
    pending: "to be confirmed before launch",
    soon: "Coming soon to the App Store",
    preorder: "Pre-order on the App Store",
    badgeAlt: "Download on the App Store",
    footer: {
      product: "Product",
      legal: "Legal",
      help: "Help",
      week: "The week",
      pro: "Forge Pro",
      subscriptions: "Subscriptions",
      privacy: "Privacy Policy",
      dataPrivacy: "Your data",
      terms: "Terms of Use",
      licenses: "Licences",
      accessibility: "Accessibility",
      support: "Support",
      faq: "FAQ",
      contact: "Contact",
      source: "Source code",
      note: "Forge gives fitness and nutrition estimates for healthy adults. It is not medical advice.",
    },
    updated: "Last updated",
  },
  es: {
    skip: "Saltar al contenido",
    nav: { week: "La semana", pro: "Forge Pro", privacy: "Privacidad", support: "Soporte" },
    otherLanguage: "English",
    pending: "pendiente de confirmar antes del lanzamiento",
    soon: "Muy pronto en el App Store",
    preorder: "Resérvala en el App Store",
    badgeAlt: "Descargar en el App Store",
    footer: {
      product: "Producto",
      legal: "Legal",
      help: "Ayuda",
      week: "La semana",
      pro: "Forge Pro",
      subscriptions: "Suscripciones",
      privacy: "Política de privacidad",
      dataPrivacy: "Tus datos",
      terms: "Condiciones de uso",
      licenses: "Licencias",
      accessibility: "Accesibilidad",
      support: "Soporte",
      faq: "Preguntas frecuentes",
      contact: "Contacto",
      source: "Código fuente",
      note: "Forge ofrece estimaciones de forma física y nutrición para adultos sanos. No es consejo médico.",
    },
    updated: "Última actualización",
  },
};

// Pages that exist in Spanish; every other Spanish link falls back to the English page.
const spanishPages = new Set(["/", "/privacy/", "/terms/", "/subscriptions/", "/support/", "/faq/"]);

// ---------------------------------------------------------------------------------------------
// Build

rmSync(out, { recursive: true, force: true });
mkdirSync(out, { recursive: true });
cpSync(join(root, "assets"), join(out, "assets"), { recursive: true });
cpSync(join(root, "src", "site.js"), join(out, "assets", "site.js"));
writeFileSync(join(out, ".nojekyll"), "");

// The stylesheet is small, so it is inlined: one less render-blocking request on the first visit.
const css = readFileSync(join(root, "src", "site.css"), "utf8").replace(/\/\*[\s\S]*?\*\//g, "").replace(/\s+/g, " ");
const layout = readFileSync(join(root, "src", "layout.html"), "utf8").replace(
  '<link rel="stylesheet" href="{{base}}/assets/site.css">',
  () => `<style>${css}</style>`,
);
const pages = walk(join(root, "src", "pages")).filter((f) => f.endsWith(".html"));
const built = [];
const problems = [];

for (const file of pages) {
  const rel = relative(join(root, "src", "pages"), file).split(sep).join("/");
  const source = readFileSync(file, "utf8");
  const match = source.match(/^<!--page\s+(\{[\s\S]*?\})\s*-->\n?/);
  if (!match) {
    problems.push(`${rel}: missing <!--page {...} --> header`);
    continue;
  }
  const meta = JSON.parse(match[1]);
  const body = source.slice(match[0].length);
  const lang = rel.startsWith("es/") ? "es" : "en";
  const urlPath = rel === "404.html" ? "/404.html" : "/" + rel.replace(/index\.html$/, "");
  const html = render(layout, { meta, body, lang, urlPath });
  const target = join(out, rel);
  mkdirSync(dirname(target), { recursive: true });
  writeFileSync(target, html);
  built.push({ urlPath, lang, meta, target });
}

// The first site served a single privacy.html; keep that address working for links already out there.
writeFileSync(
  join(out, "privacy.html"),
  `<!doctype html><html lang="en"><meta charset="utf-8"><title>Privacy Policy · Forge</title>` +
    `<link rel="canonical" href="${config.siteUrl}${base}/privacy/">` +
    `<meta http-equiv="refresh" content="0; url=${base}/privacy/">` +
    `<p>This page has moved to <a href="${base}/privacy/">${base}/privacy/</a>.</p></html>\n`,
);

const indexable = built.filter((p) => p.urlPath !== "/404.html" && !p.meta.noindex);
writeFileSync(
  join(out, "sitemap.xml"),
  `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n` +
    indexable
      .map((p) => `  <url><loc>${config.siteUrl}${base}${p.urlPath}</loc><lastmod>${config.lastUpdated}</lastmod></url>`)
      .join("\n") +
    `\n</urlset>\n`,
);
writeFileSync(join(out, "robots.txt"), `User-agent: *\nAllow: /\n\nSitemap: ${config.siteUrl}${base}/sitemap.xml\n`);

check();

if (problems.length) {
  console.error(problems.map((p) => `✗ ${p}`).join("\n"));
  process.exit(1);
}
console.log(`✓ Built ${built.length} pages into _site/ and checked every link.`);

// ---------------------------------------------------------------------------------------------
// Rendering

function render(template, { meta, body, lang, urlPath }) {
  const t = strings[lang];
  const enPath = lang === "es" ? urlPath.replace(/^\/es\//, "/") : urlPath;
  const esPath = "/es" + enPath;
  const hasSpanish = spanishPages.has(enPath);
  const alternates =
    hasSpanish && urlPath !== "/404.html"
      ? `<link rel="alternate" hreflang="en" href="${config.siteUrl}${base}${enPath}">\n` +
        `<link rel="alternate" hreflang="es" href="${config.siteUrl}${base}${esPath}">\n` +
        `<link rel="alternate" hreflang="x-default" href="${config.siteUrl}${base}${enPath}">`
      : "";
  const otherHref = lang === "en" ? (hasSpanish ? esPath : "/es/") : enPath;
  const link = (path) => (lang === "es" && spanishPages.has(path) ? `${base}/es${path}` : `${base}${path}`);

  const values = {
    lang,
    title: meta.title,
    description: meta.description,
    canonical: `${config.siteUrl}${base}${urlPath === "/404.html" ? "/" : urlPath}`,
    alternates,
    ogLocale: lang === "es" ? "es_ES" : "en_US",
    robots: meta.noindex || urlPath === "/404.html" ? `<meta name="robots" content="noindex">` : "",
    bodyClass: meta.bodyClass ?? "page",
    skip: t.skip,
    home: link("/"),
    navWeek: `${link("/")}#week`,
    navPro: link("/subscriptions/"),
    navPrivacy: link("/privacy/"),
    navSupport: link("/support/"),
    tNavWeek: t.nav.week,
    tNavPro: t.nav.pro,
    tNavPrivacy: t.nav.privacy,
    tNavSupport: t.nav.support,
    otherLang: lang === "en" ? "es" : "en",
    otherHref: base + otherHref,
    otherLanguage: t.otherLanguage,
    current: meta.nav ?? "",
    footer: footer(t, link),
    structuredData: urlPath === "/" || urlPath === "/es/" ? structuredData(lang, meta) : "",
    preload: meta.preload ? `<link rel="preload" as="image" href="${base}${meta.preload}" fetchpriority="high">` : "",
    content: body,
  };
  let html = template.replace(/\{\{(\w+)\}\}/g, (_, key) => (key in values ? values[key] : `{{${key}}}`));
  return fillTokens(html, lang, link);
}

function fillTokens(html, lang, link) {
  const t = strings[lang];
  return html
    .replace(/\{\{base\}\}/g, base)
    .replace(/\{\{link:([^}]+)\}\}/g, (_, path) => link(path))
    .replace(/\{\{year\}\}/g, String(new Date(config.lastUpdated).getFullYear()))
    .replace(/\{\{lastUpdated\}\}/g, `<time datetime="${config.lastUpdated}">${formatDate(config.lastUpdated, lang)}</time>`)
    .replace(/\{\{updatedLine\}\}/g, `<p class="updated">${t.updated}: <time datetime="${config.lastUpdated}">${formatDate(config.lastUpdated, lang)}</time></p>`)
    .replace(/\{\{repoUrl\}\}/g, config.repoUrl)
    .replace(/\{\{issuesUrl\}\}/g, config.issuesUrl)
    .replace(/\{\{copyrightHolder\}\}/g, config.copyrightHolder)
    .replace(/\{\{appStore(?::(\w+))?\}\}/g, (_, variant) => appStoreAction(lang, variant))
    .replace(/\{\{pending:(\w+)\}\}/g, (_, key) => pendingValue(key, lang));
}

function pendingValue(key, lang) {
  if (!(key in config.pending)) {
    problems.push(`Unknown pending key {{pending:${key}}}`);
    return "";
  }
  const value = config.pending[key];
  if (value == null || value === "") {
    if (strict) problems.push(`Launch value "${key}" is still pending in site.config.json`);
    return `<span class="pending">${strings[lang].pending}</span>`;
  }
  if (/email/i.test(key)) return `<a href="mailto:${value}">${value}</a>`;
  return escapeHtml(value);
}

/// The App Store action. Apple's badge only appears once the app has an App Store ID; before that,
/// a plain "coming soon" line that links nowhere, so there is never a dead download link.
function appStoreAction(lang, variant) {
  const t = strings[lang];
  const { id, preorder } = config.appStore;
  if (!id) {
    if (strict) problems.push("App Store ID is still pending in site.config.json");
    return `<p class="appstore-soon${variant === "large" ? " is-large" : ""}"><svg aria-hidden="true" viewBox="0 0 16 16"><path d="M8 1.5a6.5 6.5 0 1 0 0 13 6.5 6.5 0 0 0 0-13Zm.75 3v3.19l2.28 2.28-1.06 1.06L7.25 8.31V4.5h1.5Z"/></svg>${t.soon}</p>`;
  }
  const badge = `assets/badges/app-store-${lang}.svg`;
  if (!existsSync(join(root, badge))) problems.push(`App Store ID is set but ${badge} is missing (download it from Apple's marketing tools)`);
  const label = preorder ? t.preorder : t.badgeAlt;
  return `<a class="appstore${variant === "large" ? " is-large" : ""}" href="https://apps.apple.com/app/id${id}"><img src="${base}/${badge}" alt="${label}" width="120" height="40"></a>`;
}

function footer(t, link) {
  const f = t.footer;
  return `<div class="footer-cols">
      <nav aria-label="${f.product}"><h2>${f.product}</h2><ul>
        <li><a href="${link("/")}#week">${f.week}</a></li>
        <li><a href="${link("/subscriptions/")}">${f.subscriptions}</a></li>
        <li><a href="${config.repoUrl}">${f.source}</a></li></ul></nav>
      <nav aria-label="${f.legal}"><h2>${f.legal}</h2><ul>
        <li><a href="${link("/privacy/")}">${f.privacy}</a></li>
        <li><a href="${link("/data-privacy/")}">${f.dataPrivacy}</a></li>
        <li><a href="${link("/terms/")}">${f.terms}</a></li>
        <li><a href="${link("/licenses/")}">${f.licenses}</a></li></ul></nav>
      <nav aria-label="${f.help}"><h2>${f.help}</h2><ul>
        <li><a href="${link("/support/")}">${f.support}</a></li>
        <li><a href="${link("/faq/")}">${f.faq}</a></li>
        <li><a href="${link("/accessibility/")}">${f.accessibility}</a></li>
        <li><a href="${link("/contact/")}">${f.contact}</a></li></ul></nav>
    </div>
    <p class="footer-note">${f.note}</p>
    <p class="footer-note">© {{year}} {{copyrightHolder}}. Apple, the Apple logo, iPhone and iPad are trademarks of Apple Inc., registered in the U.S. and other countries. App Store is a service mark of Apple Inc.</p>`;
}

function structuredData(lang, meta) {
  const data = {
    "@context": "https://schema.org",
    "@type": "SoftwareApplication",
    name: "Forge",
    operatingSystem: "iOS, iPadOS",
    applicationCategory: "HealthApplication",
    description: meta.description,
    inLanguage: lang,
    url: `${config.siteUrl}${base}/`,
    image: `${config.siteUrl}${base}/assets/og.jpg`,
  };
  if (config.appStore.id) data.installUrl = `https://apps.apple.com/app/id${config.appStore.id}`;
  return `<script type="application/ld+json">${JSON.stringify(data)}</script>`;
}

function formatDate(iso, lang) {
  return new Intl.DateTimeFormat(lang === "es" ? "es-ES" : "en-GB", { day: "numeric", month: "long", year: "numeric", timeZone: "UTC" }).format(new Date(iso));
}

function escapeHtml(s) {
  return String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);
}

function walk(dir) {
  return readdirSync(dir).flatMap((name) => {
    const path = join(dir, name);
    return statSync(path).isDirectory() ? walk(path) : [path];
  });
}

// ---------------------------------------------------------------------------------------------
// Checks: every internal link and anchor resolves, every page has its metadata, nothing unfilled.

function check() {
  const files = walk(out).filter((f) => f.endsWith(".html"));
  const ids = new Map();
  for (const file of files) {
    const html = readFileSync(file, "utf8");
    ids.set(file, new Set([...html.matchAll(/\sid="([^"]+)"/g)].map((m) => m[1])));
  }
  for (const file of files) {
    const rel = relative(out, file);
    const html = readFileSync(file, "utf8");
    if (rel === "privacy.html") continue;
    if (/\{\{[^}]*\}\}/.test(html)) problems.push(`${rel}: unfilled token ${html.match(/\{\{[^}]*\}\}/)[0]}`);
    if (!/<title>[^<]+<\/title>/.test(html)) problems.push(`${rel}: no <title>`);
    if (!/<meta name="description" content="[^"]{30,}"/.test(html)) problems.push(`${rel}: no meta description`);
    if (!/<link rel="canonical"/.test(html)) problems.push(`${rel}: no canonical link`);
    const h1s = (html.match(/<h1[\s>]/g) || []).length;
    if (h1s !== 1) problems.push(`${rel}: ${h1s} <h1> elements (expected 1)`);
    for (const m of html.matchAll(/<img\b[^>]*>/g)) {
      if (!/\balt="/.test(m[0])) problems.push(`${rel}: image without alt: ${m[0].slice(0, 80)}`);
      if (!/\bwidth="\d+"/.test(m[0]) || !/\bheight="\d+"/.test(m[0])) problems.push(`${rel}: image without width/height: ${m[0].slice(0, 80)}`);
    }
    for (const m of html.matchAll(/\s(?:href|src|poster|srcset)="([^"]+)"/g)) {
      for (const raw of m[1].split(",").map((s) => s.trim().split(/\s+/)[0])) {
        if (/^(https?:|mailto:|data:)/.test(raw)) continue;
        const [pathPart, hash] = raw.split("#");
        let target;
        if (pathPart === "") target = file;
        else if (pathPart.startsWith(base + "/") || pathPart === base) {
          const p = pathPart.slice(base.length) || "/";
          target = join(out, p.endsWith("/") ? p + "index.html" : p);
        } else if (pathPart.startsWith("/")) {
          problems.push(`${rel}: root-relative link without base path: ${raw}`);
          continue;
        } else {
          target = join(dirname(file), pathPart);
        }
        if (!existsSync(target)) {
          problems.push(`${rel}: broken link ${raw}`);
          continue;
        }
        if (hash && target.endsWith(".html") && !ids.get(target)?.has(hash)) problems.push(`${rel}: missing anchor ${raw}`);
      }
    }
  }
}
