import { test, expect } from "@playwright/test";
import { readFileSync } from "node:fs";

const base = "/Gym-App";
const sitemap = readFileSync(new URL("../../_site/sitemap.xml", import.meta.url), "utf8");
const pages = [...sitemap.matchAll(/<loc>[^<]*?\/Gym-App(\/[^<]*)<\/loc>/g)].map((m) => m[1]);

test("the sitemap lists the home page, the legal pages and their Spanish versions", () => {
  for (const path of ["/", "/privacy/", "/terms/", "/support/", "/faq/", "/data-privacy/", "/subscriptions/", "/accessibility/", "/licenses/", "/contact/", "/es/", "/es/privacy/"]) {
    expect(pages, path).toContain(path);
  }
});

for (const path of pages) {
  test(`${path} loads, has one heading, a language and only same-origin requests`, async ({ page, baseURL }) => {
    const origin = new URL(baseURL).origin;
    const foreign = [];
    page.on("request", (r) => {
      if (new URL(r.url()).origin !== origin) foreign.push(r.url());
    });
    const response = await page.goto(base + path);
    expect(response.status()).toBe(200);
    await expect(page.locator("h1")).toHaveCount(1);
    expect(await page.getAttribute("html", "lang")).toMatch(/^(en|es)$/);
    await expect(page.locator("footer")).toContainText(/medical advice|consejo médico/);
    // No trackers, fonts or CDNs: the site loads nothing from anywhere else.
    expect(foreign).toEqual([]);
    // Nothing overflows sideways, on any viewport.
    const overflow = await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth);
    expect(overflow).toBeLessThanOrEqual(0);
  });
}

test("the week rail jumps to each day and lights the day being read", async ({ page }, info) => {
  test.skip(info.project.name !== "desktop");
  await page.goto(base + "/");
  await page.getByRole("link", { name: /Fri/ }).click();
  await expect(page).toHaveURL(/#fri$/);
  await expect(page.locator("#fri h2")).toBeInViewport();
  await expect(page.locator('.week a[href="#fri"]')).toHaveAttribute("aria-current", "true");
});

test("before launch there is no download link, only a coming-soon line", async ({ page }) => {
  await page.goto(base + "/");
  await expect(page.locator('a[href*="apps.apple.com"]')).toHaveCount(0);
  await expect(page.locator(".appstore-soon").first()).toContainText("Coming soon to the App Store");
});

test("the language switch keeps the visitor on the same page", async ({ page }) => {
  await page.goto(base + "/privacy/");
  await page.locator(".top-nav .lang").click();
  await expect(page).toHaveURL(new RegExp(`${base}/es/privacy/$`));
  await expect(page.locator("html")).toHaveAttribute("lang", "es");
  await page.locator(".top-nav .lang").click();
  await expect(page).toHaveURL(new RegExp(`${base}/privacy/$`));
});

test("an unknown address shows the not-found page", async ({ page }) => {
  const response = await page.goto(base + "/no-such-page/");
  expect(response.status()).toBe(404);
  await expect(page.locator("h1")).toContainText("Rest day");
});

test("the first site's privacy address still reaches the policy", async ({ page }) => {
  await page.goto(base + "/privacy.html");
  await expect(page).toHaveURL(new RegExp(`${base}/privacy/$`));
});

test("with reduced motion the rest timer stands still", async ({ browser }) => {
  const context = await browser.newContext({ reducedMotion: "reduce" });
  const page = await context.newPage();
  await page.goto(base + "/");
  await page.waitForTimeout(2200);
  await expect(page.locator(".rest-time")).toHaveText("1:30");
  const animation = await page.locator(".rest-ring").evaluate((el) => getComputedStyle(el).animationName);
  expect(animation).toBe("none");
  await context.close();
});

test("everything reads and navigates without JavaScript", async ({ browser }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(base + "/");
  await expect(page.locator("#hero-title")).toBeVisible();
  await expect(page.locator("#sun h2")).toBeAttached();
  await page.goto(base + "/faq/");
  const first = page.locator("details summary").first();
  await first.click();
  await expect(page.locator("details").first()).toHaveAttribute("open", "");
  await context.close();
});

test("keyboard users can skip straight to the content", async ({ page }, info) => {
  test.skip(info.project.name !== "desktop");
  await page.goto(base + "/terms/");
  await page.keyboard.press("Tab");
  await expect(page.locator(".skip")).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(page).toHaveURL(/#main$/);
});
