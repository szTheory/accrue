const crypto = require("crypto");
const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed, login, hideCaptureOnlyChrome } = require("./support/admin-visual-helpers");

test.use({ trace: "off" });

const enabled = process.env.ACCRUE_PHASE2576_REVIEW === "1";
const describePilot = enabled ? test.describe : test.describe.skip;
const ROUTE = "/billing/analytics/recovery?window=30d";
const SOURCE_FILES = [
  "lib/accrue_admin/live/analytics/recovery_live.ex",
  "lib/accrue_admin/components/at_risk_table.ex",
  "lib/accrue_admin/copy.ex",
  "storybook/_support/admin_catalog_recovery_scenarios.ex",
  "e2e/admin-recovery-phase2576.spec.js",
  "assets/css/app.css",
  "assets/css/theme.css",
  "priv/static/accrue_admin.css",
  "priv/static/fonts/Besley-normal-400-900.woff2",
  "priv/static/fonts/PublicSans-normal-400-700.woff2",
  "priv/static/brand/accrue-symbol-32-light.svg",
  "priv/static/brand/accrue-symbol-32-dark.svg",
];

describePilot("Phase 257.6 local recovery pilot", () => {
  test.describe.configure({ timeout: 180_000 });

  test("257.6 recovery pilot preserves the current queue through recorded outcomes and campaign review", async (
    { page, request },
    testInfo
  ) => {
    page.setDefaultTimeout(10_000);
    page.setDefaultNavigationTimeout(10_000);

    const stage = process.env.ACCRUE_PHASE2576_CAPTURE_STAGE || "after";
    expect(["before", "after"]).toContain(stage);
    expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");

    await reset(request);
    const fixture = await seed(request, "phase191-matrix");
    const repoRoot = path.resolve(__dirname, "..");
    const sourceHashes = Object.fromEntries(
      SOURCE_FILES.map((relativePath) => [
        relativePath,
        crypto.createHash("sha256").update(fs.readFileSync(path.join(repoRoot, relativePath))).digest("hex"),
      ])
    );
    const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], {
      cwd: repoRoot,
      encoding: "utf8",
    }).trim();

    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
    await page.setViewportSize({ width: 1280, height: 900 });
    await login(page, "/billing/dev/clock");
    await page.waitForFunction(() => Boolean(window.liveSocket?.main?.isConnected?.()), null, {
      timeout: 15_000,
    });
    await expect(page.locator("[data-phx-main].phx-connected")).toHaveCount(1);
    const fakeEpochMs = Date.parse("2026-01-01T00:00:00Z");
    const fakeClockAdvanceSeconds = Math.max(0, Math.floor((Date.now() - fakeEpochMs) / 1_000));
    const clockForm = page.locator("form").first();
    await clockForm.locator('input[name="seconds"]').evaluate((input, seconds) => {
      input.value = String(seconds);
    }, fakeClockAdvanceSeconds);
    await clockForm.evaluate((form) => form.requestSubmit());
    await expect(
      page.getByText(`Advanced fake time by ${fakeClockAdvanceSeconds} seconds.`)
    ).toBeVisible();

    await login(page, ROUTE);
    await page.waitForFunction(() => Boolean(window.liveSocket?.main?.isConnected?.()), null, {
      timeout: 15_000,
    });
    await expect(page.locator("[data-phx-main].phx-connected")).toHaveCount(1);
    await page.evaluate(async () => {
      await document.fonts.ready;
      await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
    });
    await hideCaptureOnlyChrome(page);

    const shell = page.locator("#accrue-admin-shell");
    await expect(shell).toHaveAttribute("data-admin-profile", "accrue");
    await expect(page.locator("html.accrue-admin")).toHaveAttribute("data-admin-profile", "accrue");
    await expect(page.locator("html")).toHaveAttribute("data-theme", "system");
    await expect(page.locator(".ax-page-header h1")).toHaveCSS("font-family", /Besley/);
    const settledBrand = await page.evaluate(() => {
      const root = document.documentElement;
      const title = document.querySelector(".ax-page-header h1");
      const lightMark = document.querySelector('img[data-admin-profile-mark="light"]');
      const darkMark = document.querySelector('img[data-admin-profile-mark="dark"]');
      const style = getComputedStyle(root);
      return {
        profile: root.dataset.adminProfile,
        themeMode: root.dataset.theme,
        mediaTheme: matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark",
        titleFont: getComputedStyle(title).fontFamily,
        fontsReady: document.fonts.check('600 24px "Besley"') && document.fonts.check('400 14px "Public Sans"'),
        palette: {
          base: style.getPropertyValue("--ax-base").trim(),
          primary: style.getPropertyValue("--ax-primary").trim(),
          accent: style.getPropertyValue("--ax-accent").trim(),
        },
        marks: {
          light: lightMark && {
            src: new URL(lightMark.src).pathname,
            visible: getComputedStyle(lightMark).display !== "none",
            loaded: lightMark.complete && lightMark.naturalWidth > 0,
            renderedWidth: getComputedStyle(lightMark).width,
          },
          dark: darkMark && {
            src: new URL(darkMark.src).pathname,
            loaded: darkMark.complete && darkMark.naturalWidth > 0,
          },
        },
      };
    });
    expect(settledBrand.profile).toBe("accrue");
    expect(settledBrand.mediaTheme).toBe("light");
    expect(settledBrand.fontsReady).toBeTruthy();
    expect(settledBrand.titleFont).toContain("Besley");
    expect(settledBrand.palette.base.toLowerCase()).toBe("#f3eedf");
    expect(settledBrand.palette.primary.toLowerCase()).toBe("#17392d");
    expect(settledBrand.marks.light).toMatchObject({
      src: "/billing/assets/accrue-symbol-32-light.svg",
      visible: true,
      loaded: true,
      renderedWidth: "32px",
    });
    expect(settledBrand.marks.dark).toMatchObject({
      src: "/billing/assets/accrue-symbol-32-dark.svg",
      loaded: true,
    });

    await expect(page.locator("h1")).toHaveText("Payment recovery");
    const queue = page.locator("[data-ax-recovery-work-queue]");
    await expect(queue).toHaveCount(1);
    const subscriptionId = String(fixture.phase191_at_risk_sub_id);
    const campaignLink = page.locator(
      `[data-ax-recovery-work-queue] a[href*="/analytics/recovery/subscriptions/${subscriptionId}"]`
    ).first();
    await expect(campaignLink).toBeVisible();

    await page.getByRole("link", { name: "90 days" }).click();
    await expect.poll(() => new URL(page.url()).searchParams.get("window")).toBe("90d");
    await expect(
      page.locator(
        `[data-ax-recovery-work-queue] a[href*="/analytics/recovery/subscriptions/${subscriptionId}"]`
      ).first()
    ).toBeVisible();

    if (stage === "after") {
      const recorded = page.locator("[data-ax-recovery-recorded-outcomes]");
      await expect(recorded).toHaveCount(1);
      const order = await page.evaluate(() => {
        const currentQueue = document.querySelector("[data-ax-recovery-work-queue]");
        const outcomes = document.querySelector("[data-ax-recovery-recorded-outcomes]");
        return Boolean(currentQueue.compareDocumentPosition(outcomes) & Node.DOCUMENT_POSITION_FOLLOWING);
      });
      expect(order).toBeTruthy();
      await expect(recorded).toContainText("Recorded outcomes");
      await expect(recorded).toContainText("Selected reporting interval (inclusive, UTC)");
      const reportTimes = recorded.locator("[data-ax-recovery-report-bounds] time");
      await expect(reportTimes).toHaveCount(2);
      const exactUtcBounds = await reportTimes.evaluateAll((times) =>
        times.every((time) => {
          const value = time.getAttribute("datetime");
          return value?.endsWith("Z") && time.textContent.trim() === value;
        })
      );
      expect(exactUtcBounds).toBeTruthy();
      await expect(recorded).toContainText("Historical event data is available from January 1, 2024.");
      await expect(recorded).toContainText("No recorded campaigns in this reporting interval.");
      await expect(recorded.locator(".ax-recovery-funnel")).toHaveCount(0);
    } else {
      await expect(page.locator("[data-ax-recovery-supporting-funnel]")).toHaveCount(1);
    }

    const captures = [];
    const capture = async (name, scenario, selectors) => {
      const screenshotPath = testInfo.outputPath(`${name}-light-1280x900.png`);
      const regions = {};
      for (const [key, selector] of Object.entries(selectors)) {
        const region = page.locator(selector).first();
        regions[key] = {
          visible: await region.isVisible(),
          text: (await region.innerText()).slice(0, 1_500),
          bounds: await region.boundingBox(),
        };
      }
      await page.screenshot({ path: screenshotPath, fullPage: true, animations: "disabled" });
      const url = new URL(page.url());
      captures.push({
        path: path.relative(repoRoot, screenshotPath),
        sha256: crypto.createHash("sha256").update(fs.readFileSync(screenshotPath)).digest("hex"),
        route: `${url.pathname}${url.search}`,
        scenario,
        fixture_subscription_id: subscriptionId,
        viewport: { width: 1280, height: 900 },
        theme: "light",
        zoom: await page.evaluate(() => window.visualViewport?.scale || 1),
        brand_profile: settledBrand,
        visible_regions: regions,
      });
    };

    const overviewSelectors =
      stage === "after"
        ? {
            current_queue: "[data-ax-recovery-work-queue]",
            recorded_outcomes: "[data-ax-recovery-recorded-outcomes]",
            selected_bounds: "[data-ax-recovery-report-bounds]",
          }
        : {
            page_header: ".ax-page-header",
            current_queue: "[data-ax-recovery-work-queue]",
            recorded_funnel: "[data-ax-recovery-supporting-funnel]",
          };
    await capture("recovery-overview", "phase191 matrix / global retry queue and 90 day outcomes", overviewSelectors);

    await campaignLink.click();
    await expect(page.locator("h1")).toHaveText("Payment retry history");
    await expect(page.getByRole("link", { name: "Back to Recovery" }).first()).toBeVisible();
    await capture("campaign-review", "phase191 matrix / inspect campaign history and return", {
      campaign_heading: "h1",
      recorded_history: ".ax-campaign-timeline",
      recovery_return: 'a:has-text("Back to Recovery")',
    });

    await page.getByRole("link", { name: "Back to Recovery" }).first().click();
    await expect(page.locator("h1")).toHaveText("Payment recovery");
    await expect.poll(() => new URL(page.url()).pathname).toBe("/billing/analytics/recovery");
    await expect.poll(() => new URL(page.url()).searchParams.get("window")).toBe("90d");
    await expect(
      page.locator(
        `[data-ax-recovery-work-queue] a[href*="/analytics/recovery/subscriptions/${subscriptionId}"]`
      ).first()
    ).toBeVisible();
    await capture("recovery-return", "phase191 matrix / validated return keeps selected window", overviewSelectors);

    const outputDirectory = path.resolve(repoRoot, process.env.PLAYWRIGHT_OUTPUT_DIR || "test-results");
    const manifest = {
      schema_version: 1,
      capture_stage: stage,
      source_revision: sourceRevision,
      source_hashes: sourceHashes,
      entry_id: "screen.recovery.overview",
      job: "Review the current retry queue, inspect recorded outcomes, and return from campaign history.",
      owner_scope: "global admin; organization scope is covered by mounted tests",
      fixture: "phase191-matrix",
      fake_clock: {
        epoch: "2026-01-01T00:00:00Z",
        advanced_seconds_to_align_local_seed_with_query_clock: fakeClockAdvanceSeconds,
      },
      route: "/billing/analytics/recovery?window=90d",
      viewport: { width: 1280, height: 900 },
      theme: "light",
      zoom: 1,
      brand_profile: settledBrand,
      captures,
      limitations: [
        "Local seeded data and mounted behavior only; no provider result or operator comprehension claim.",
        "Before and after are matched to this route, fixture, viewport, theme, zoom, and brand profile; owner screenshot viewport and zoom remain unknown.",
      ],
    };
    fs.mkdirSync(outputDirectory, { recursive: true });
    fs.writeFileSync(path.join(outputDirectory, `recovery-${stage}-manifest.json`), `${JSON.stringify(manifest, null, 2)}\n`);
  });
});
