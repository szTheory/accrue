// @ts-check
const { defineConfig, devices } = require("@playwright/test");

const port = process.env.ACCRUE_ADMIN_E2E_PORT || "4017";
const baseURL = `http://127.0.0.1:${port}`;
const outputDir = process.env.PLAYWRIGHT_OUTPUT_DIR || "test-results";

// Specs the default browser projects must never load: the Phase 211 visual gate runs only
// under `visual-desktop`, while the Phase 252/253/257 lab specs use the launcher-owned
// disposable-server flow and write phase-specific evidence. Without that identity, the
// specs throw at import time and crash the ordinary default listing.
const LAUNCHER_OWNED_AND_VISUAL_SPECS = [
  /admin-visual-regression-phase211\.spec\.js/,
  /subscription-visual-phase254\.spec\.js/,
  /subscription-stories-phase252\.spec\.js/,
  /subscription-compositions-phase253\.spec\.js/,
  /subscription-compositions-reconcile-phase254\.spec\.js/,
  /subscription-design-phase254\.spec\.js/,
  /phase252-review\.spec\.js/,
  /admin-commercial-recovery-phase25710\.spec\.js/,
  /admin-commercial-route-phase25712\.spec\.js/
];

module.exports = defineConfig({
  testDir: "./e2e",
  timeout: 30_000,
  expect: {
    timeout: 5_000,
    toHaveScreenshot: {
      threshold: 0.2,          // per-pixel color delta for anti-aliasing/font hinting
      maxDiffPixelRatio: 0.01, // tiny jitter budget; real color/spacing breaks still trip it
      animations: "disabled",
      caret: "hide",
      scale: "css",
    },
  },
  snapshotPathTemplate: "e2e/__screenshots__/{projectName}/{arg}{ext}",
  fullyParallel: false,
  workers: 1,
  // Phase 254 (CIQ-04, D-22): the CI json report carries each test's measured duration, so the visual
  // cells' per-cell cost can be read from the uploaded machine evidence instead of guessed.
  reporter: process.env.CI
    ? [["github"], ["html", { open: "never" }], ["json", { outputFile: process.env.PHASE254_PLAYWRIGHT_JSON || "tmp/phase254/playwright-results.json" }]]
    : [["list"]],
  use: {
    baseURL,
    trace: "retain-on-failure",
    screenshot: "only-on-failure"
  },
  webServer: {
    command: `MIX_ENV=test ACCRUE_ADMIN_E2E_PORT=${port} mix accrue_admin.e2e.server`,
    url: `${baseURL}/__e2e__/health`,
    reuseExistingServer: !process.env.CI,
    timeout: 120_000
  },
  projects: [
    {
      name: "chromium-desktop",
      // The dedicated visual-regression spec runs only under the `visual-desktop`
      // project (below) so it stays out of the default `npm run e2e` run — a
      // missing pixel baseline fails on CI, and the baselines are minted later.
      testIgnore: LAUNCHER_OWNED_AND_VISUAL_SPECS,
      use: { ...devices["Desktop Chrome"], viewport: { width: 1280, height: 900 } }
    },
    {
      name: "chromium-mobile",
      testIgnore: LAUNCHER_OWNED_AND_VISUAL_SPECS,
      use: { ...devices["Pixel 5"] }
    },
    {
      // Deterministic pixel-diff gate (Phase 211, extended by the Phase 254 subscription visual
      // cases: one owner, one snapshot folder, one mint job and one set guard). Isolated in its own project so
      // it is excluded from the default `playwright test` run and only invoked via
      // `npm run e2e:visual-regression` (baseline-guarded in CI) and the CI mint job.
      name: "visual-desktop",
      testMatch: /(?:admin-visual-regression-phase211|subscription-visual-phase254)\.spec\.js/,
      use: { ...devices["Desktop Chrome"], viewport: { width: 1280, height: 900 } }
    }
  ],
  outputDir
});
