import { defineConfig, devices } from "@playwright/test";

// SITE_URL=https://ale-newport.github.io runs the same checks against the published site.
const live = process.env.SITE_URL;

export default defineConfig({
  testDir: "tests",
  testMatch: "*.spec.mjs",
  fullyParallel: true,
  reporter: [["list"]],
  use: { baseURL: live ?? "http://localhost:4173" },
  webServer: live
    ? undefined
    : { command: "node build.mjs && node serve.mjs 4173", url: "http://localhost:4173/Gym-App/", reuseExistingServer: !process.env.CI },
  projects: [
    { name: "desktop", use: { ...devices["Desktop Chrome"] } },
    { name: "phone", use: { ...devices["iPhone 15"], browserName: "chromium" } },
  ],
});
