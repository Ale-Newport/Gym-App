// Runs Lighthouse on the built site (served locally by serve.mjs) and prints the four scores per page.
// Usage: node tests/lighthouse.mjs [--mobile]   (expects `node serve.mjs 4173` running)
import lighthouse from "lighthouse";
import * as chromeLauncher from "chrome-launcher";
import { mkdirSync, writeFileSync } from "node:fs";

const mobile = process.argv.includes("--mobile");
const pages = ["/", "/privacy/", "/subscriptions/", "/faq/", "/es/"];
const chrome = await chromeLauncher.launch({ chromeFlags: ["--headless=new", "--no-first-run"] });
const results = [];
mkdirSync(new URL("../lighthouse/", import.meta.url), { recursive: true });
try {
  for (const path of pages) {
    const { lhr, report } = await lighthouse(`http://localhost:4173/Gym-App${path}`, {
      port: chrome.port,
      output: "html",
      onlyCategories: ["performance", "accessibility", "best-practices", "seo"],
      formFactor: mobile ? "mobile" : "desktop",
      screenEmulation: mobile ? undefined : { mobile: false, width: 1350, height: 940, deviceScaleFactor: 1, disabled: false },
      throttlingMethod: "simulate",
    });
    const score = (k) => Math.round(lhr.categories[k].score * 100);
    results.push({ page: path, performance: score("performance"), accessibility: score("accessibility"), bestPractices: score("best-practices"), seo: score("seo") });
    writeFileSync(new URL(`../lighthouse/${mobile ? "mobile" : "desktop"}${path.replaceAll("/", "_") || "_"}.html`, import.meta.url), report);
  }
} finally {
  await chrome.kill();
}
console.table(results);
writeFileSync(new URL(`../lighthouse/${mobile ? "mobile" : "desktop"}.json`, import.meta.url), JSON.stringify(results, null, 2));
