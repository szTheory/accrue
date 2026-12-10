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
  "lib/accrue_admin/components/funnel_chart.ex",
  "lib/accrue_admin/components/kpi_card.ex",
  "lib/accrue_admin/components/window_selector.ex",
  "lib/accrue_admin/components/at_risk_table.ex",
  "lib/accrue_admin/dev/admin_catalog/recovery.ex",
  "lib/accrue_admin/copy.ex",
  "storybook/_support/admin_catalog_story.ex",
  "storybook/_support/admin_catalog_recovery_scenarios.ex",
  "../storybook/pages/recovery.story.exs",
  "e2e/admin-recovery-phase2576.spec.js",
  "e2e/support/admin-visual-helpers.js",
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

  test("257.6 recovery states preserve the current queue through recorded outcomes and campaign review", async (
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
      await expect(recorded.locator(".ax-funnel-chart")).toHaveCount(0);
    } else {
      await expect(page.locator("[data-ax-recovery-supporting-funnel] .ax-funnel-chart")).toHaveCount(1);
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

  test("257.6 recovery states distinguish current source-backed Storybook situations", async ({ page }, testInfo) => {
    page.setDefaultTimeout(10_000);
    page.setDefaultNavigationTimeout(10_000);

    const stage = process.env.ACCRUE_PHASE2576_CAPTURE_STAGE || "after";
    expect(["before", "after"]).toContain(stage);
    const states =
      stage === "before"
        ? ["unknown_evidence", "boundary"]
        : ["default", "empty", "quiet_queue", "unknown_evidence", "boundary", "loading", "failure", "long_content"];
    const repoRoot = path.resolve(__dirname, "..");
    const sourceHashes = Object.fromEntries(
      SOURCE_FILES.map((relativePath) => [
        relativePath,
        crypto.createHash("sha256").update(fs.readFileSync(path.join(repoRoot, relativePath))).digest("hex"),
      ])
    );
    const captureHead = execFileSync("git", ["rev-parse", "HEAD"], {
      cwd: repoRoot,
      encoding: "utf8",
    }).trim();
    const sourceRevision = process.env.ACCRUE_PHASE2576_SOURCE_REVISION || captureHead;

    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
    const captures = [];

    for (const state of states) {
      const viewport = { width: state === "long_content" ? 320 : 1280, height: 900 };
      await page.setViewportSize(viewport);
      const route = `/billing/dev/storybook/pages/recovery?tab=overview_${state}`;
      await login(page, route);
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
      await expect(shell).toHaveAttribute("data-theme", "system");
      await expect(page.locator(".ax-page-header h1")).toHaveText("Payment recovery");
      await expect(page.locator(".ax-page-header h1")).toHaveCSS("font-family", /Besley/);
      await expect(page.locator("[data-catalog-entry='screen.recovery.overview'][data-catalog-state='" + state + "']")).toHaveCount(1);

      const queue = page.locator("[data-ax-recovery-work-queue]");
      const outcomes = page.locator("[data-ax-recovery-recorded-outcomes]");
      await expect(queue).toBeVisible();
      await expect(outcomes).toBeVisible();
      await expect(outcomes.locator("[data-ax-recovery-report-bounds] time")).toHaveCount(2);
      await expect(outcomes).toContainText("Selected reporting interval (inclusive, UTC)");

      const funnel = outcomes.locator(".ax-funnel-chart");
      if (state === "default") {
        await expect(queue).toContainText("Juniper Labs");
        await expect(outcomes).toContainText("Recorded campaign outcomes for this selected interval.");
        await expect(funnel).toContainText("3 recorded campaigns still in progress");
      } else if (state === "empty") {
        await expect(queue).toContainText("No subscriptions currently need payment retry");
        await expect(outcomes).toContainText("No recorded campaigns in this reporting interval.");
        await expect(funnel).toHaveCount(0);
      } else if (state === "quiet_queue") {
        await expect(queue).toContainText("No subscriptions currently need payment retry");
        await expect(outcomes).toContainText("$123.45");
        await expect(outcomes).toContainText("$45.67");
        await expect(outcomes).toContainText("5 campaigns entered, 3 recovered, 2 exhausted.");
        await expect(funnel).toContainText("0 recorded campaigns still in progress");
      } else if (state === "unknown_evidence") {
        await expect(queue).toContainText("No subscriptions currently need payment retry");
        await expect(outcomes).toContainText("Amount unavailable");
        await expect(funnel).toContainText(stage === "before" ? "1 campaigns entered" : "2 campaigns entered");
        if (stage === "before") {
          await expect(outcomes).not.toContainText("$123.45");
        } else {
          await expect(outcomes).toContainText("$123.45");
          await expect(funnel).toContainText("1 recovered, 0 exhausted.");
        }
      } else if (state === "boundary") {
        await expect(queue).toContainText("No subscriptions currently need payment retry");
        await expect(outcomes).toContainText("$0.00");
        if (stage === "before") {
          await expect(outcomes).toContainText("No recorded campaigns in this reporting interval.");
          await expect(funnel).toHaveCount(0);
        } else {
          await expect(funnel).toContainText("2 campaigns entered, 1 recovered, 1 exhausted.");
        }
      } else if (state === "loading") {
        await expect(outcomes.getByRole("status")).toContainText("Loading recovery observations");
        await expect(outcomes).not.toContainText("No recorded campaigns in this reporting interval.");
        await expect(outcomes.locator("[data-ax-recovery-outcome-metrics]")).toHaveCount(0);
      } else if (state === "failure") {
        await expect(outcomes).toContainText("Reload recovery data");
        await expect(queue).toContainText("This data display could not load.");
        await expect(outcomes.locator("[data-ax-recovery-outcome-metrics]")).toHaveCount(0);
      } else if (state === "long_content") {
        await expect(queue).toContainText("Long recovery label");
        await expect(queue).toContainText("顧客🧾");
      }

      const regions = {
        current_queue: "[data-ax-recovery-work-queue]",
        ...(state === "long_content"
          ? {}
          : {
              recorded_outcomes: "[data-ax-recovery-recorded-outcomes]",
              selected_bounds: "[data-ax-recovery-report-bounds]",
            }),
        state_content:
          state === "empty"
            ? "[data-ax-recovery-supporting-funnel] .ax-empty-state"
            : state === "boundary" && (await funnel.count()) === 0
              ? "[data-ax-recovery-supporting-funnel] .ax-empty-state"
            : state === "loading"
              ? "[data-ax-recovery-recorded-outcomes] [role='status']"
              : state === "failure"
                ? "[data-ax-recovery-recorded-outcomes] .ax-recovery-retry"
                : state === "long_content"
                  ? "[data-ax-recovery-work-queue] .ax-at-risk-card"
                  : state === "default"
                    ? "[data-ax-recovery-supporting-funnel] .ax-funnel-chart"
                  : state === "boundary"
                    ? "[data-ax-recovery-supporting-funnel] .ax-funnel-chart"
                    : "[data-ax-recovery-outcome-metrics]",
      };
      await page.locator(regions.state_content).first().scrollIntoViewIfNeeded();
      if (state === "long_content") {
        await page.locator(regions.state_content).evaluate((element) => {
          const delta = Math.max(0, 280 - element.getBoundingClientRect().top);
          let ancestor = element.parentElement;
          while (ancestor && ancestor !== document.documentElement) {
            const style = getComputedStyle(ancestor);
            const scrollable =
              ancestor.scrollHeight > ancestor.clientHeight + 1 &&
              /(auto|scroll)/.test(`${style.overflowY} ${style.overflow}`);
            if (scrollable) {
              ancestor.scrollTop = Math.max(0, ancestor.scrollTop - delta);
              return;
            }
            ancestor = ancestor.parentElement;
          }
          const scrollRoot = document.scrollingElement;
          if (scrollRoot) scrollRoot.scrollTop = Math.max(0, scrollRoot.scrollTop - delta);
        });
      }
      const visibleRegions = {};
      for (const [name, selector] of Object.entries(regions)) {
        const region = page.locator(selector).first();
        const bounds = await region.boundingBox();
        const withinViewport =
          bounds !== null &&
          bounds.x >= 0 &&
          bounds.y >= 0 &&
          bounds.x + bounds.width <= viewport.width &&
          bounds.y + bounds.height <= viewport.height;
        visibleRegions[name] = {
          visible: await region.isVisible(),
          within_viewport: withinViewport,
          text: (await region.innerText()).slice(0, 1_500),
          bounds,
        };
        if (name === "state_content") {
          expect(withinViewport, `${state} ${name} must fit inside the saved viewport`).toBeTruthy();
          if (state === "long_content") {
            expect(bounds.y, "long-content card must clear the fixed Storybook chrome").toBeGreaterThanOrEqual(270);
          }
        }
      }

      const settledBrand = await page.evaluate(() => {
        const root = document.documentElement;
        const shell = document.querySelector("#accrue-admin-shell");
        const title = document.querySelector(".ax-page-header h1");
        const lightMark = document.querySelector('img[data-admin-profile-mark="light"]');
        const darkMark = document.querySelector('img[data-admin-profile-mark="dark"]');
        const style = getComputedStyle(shell);
        return {
          profile: shell.dataset.adminProfile,
          themeMode: shell.dataset.theme,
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
              loaded: lightMark.complete && lightMark.naturalWidth > 0,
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
        loaded: true,
      });
      expect(settledBrand.marks.dark).toMatchObject({
        src: "/billing/assets/accrue-symbol-32-dark.svg",
        loaded: true,
      });

      const screenshotPath = testInfo.outputPath(`recovery-story-${state}-light-${viewport.width}x${viewport.height}.png`);
      const captureKind =
        state === "long_content"
          ? "targeted production-rendered retry card region"
          : "Storybook viewport focused on state content";
      if (state === "long_content") {
        await page.locator(regions.state_content).screenshot({ path: screenshotPath, animations: "disabled" });
      } else {
        await page.screenshot({ path: screenshotPath, animations: "disabled" });
      }
      const screenshotBytes = fs.readFileSync(screenshotPath);
      const screenshotDimensions = {
        width: screenshotBytes.readUInt32BE(16),
        height: screenshotBytes.readUInt32BE(20),
      };
      const caseId =
        state === "quiet_queue"
          ? null
          : `recovery::screen.recovery.overview::${state}::light::viewport-${viewport.width}`;
      captures.push({
        id: `recovery-story-${state}-light-${viewport.width}`,
        path: path.relative(repoRoot, screenshotPath),
        sha256: crypto.createHash("sha256").update(fs.readFileSync(screenshotPath)).digest("hex"),
        route,
        entry_id: "screen.recovery.overview",
        state,
        scenario: `Phoenix Storybook static ${state} recovery overview assigns`,
        case_id: caseId,
        source_revision: sourceRevision,
        source_hashes: sourceHashes,
        viewport,
        image_dimensions: screenshotDimensions,
        capture_kind: captureKind,
        theme: "light",
        theme_mode: settledBrand.themeMode,
        zoom: await page.evaluate(() => window.visualViewport?.scale || 1),
        brand_profile: settledBrand,
        render_lane: "static Storybook / production RecoveryLive renderer",
        visible_regions: visibleRegions,
        capture_limit:
          state === "long_content"
            ? "A targeted retry-card image reveals the long label and recovery facts obscured by fixed Storybook chrome in a whole viewport; it is not whole-page responsive or task-comprehension evidence."
            : "Viewport capture is scrolled to show the recorded state content; automated state/layout evidence only. Visual judgment and operator comprehension remain unmeasured.",
      });

      if (state === "quiet_queue") {
        await queue.scrollIntoViewIfNeeded();
        await queue.evaluate((element) => {
          const delta = Math.max(0, 280 - element.getBoundingClientRect().top);
          let ancestor = element.parentElement;
          while (ancestor && ancestor !== document.documentElement) {
            const style = getComputedStyle(ancestor);
            const scrollable =
              ancestor.scrollHeight > ancestor.clientHeight + 1 &&
              /(auto|scroll)/.test(`${style.overflowY} ${style.overflow}`);
            if (scrollable) {
              ancestor.scrollTop = Math.max(0, ancestor.scrollTop - delta);
              return;
            }
            ancestor = ancestor.parentElement;
          }
          const scrollRoot = document.scrollingElement;
          if (scrollRoot) scrollRoot.scrollTop = Math.max(0, scrollRoot.scrollTop - delta);
        });
        const visibleQueueBounds = await queue.boundingBox();
        expect(visibleQueueBounds, "quiet queue section must have visible bounds").not.toBeNull();
        expect(visibleQueueBounds.y, "quiet queue section must clear the fixed Storybook chrome").toBeGreaterThanOrEqual(270);
        expect(visibleQueueBounds.y + visibleQueueBounds.height).toBeLessThanOrEqual(viewport.height);
        const queueScreenshotPath = testInfo.outputPath("recovery-story-quiet_queue-current-queue-light-1280x900.png");
        await page.screenshot({ path: queueScreenshotPath, animations: "disabled" });
        const queueScreenshotBytes = fs.readFileSync(queueScreenshotPath);
        const queueScreenshotDimensions = {
          width: queueScreenshotBytes.readUInt32BE(16),
          height: queueScreenshotBytes.readUInt32BE(20),
        };
        captures.push({
          id: "recovery-story-quiet_queue-current-queue-light-1280",
          path: path.relative(repoRoot, queueScreenshotPath),
          sha256: crypto.createHash("sha256").update(queueScreenshotBytes).digest("hex"),
          route,
          entry_id: "screen.recovery.overview",
          state,
          scenario: "Phoenix Storybook static quiet_queue recovery overview current queue region",
          case_id: null,
          source_revision: sourceRevision,
          source_hashes: sourceHashes,
          viewport,
          image_dimensions: queueScreenshotDimensions,
          capture_kind: "Storybook viewport focused on current retry queue",
          theme: "light",
          theme_mode: settledBrand.themeMode,
          zoom: await page.evaluate(() => window.visualViewport?.scale || 1),
          brand_profile: settledBrand,
          render_lane: "static Storybook / production RecoveryLive renderer",
          visible_regions: {
            current_queue: {
              visible: await queue.isVisible(),
              within_viewport: true,
              text: (await queue.innerText()).slice(0, 1_500),
              bounds: visibleQueueBounds,
            },
          },
          capture_limit: "Focused current-queue evidence; the matching recorded-outcomes region is a separately identified capture for the same static scenario. Visual judgment and operator comprehension remain unmeasured.",
        });
      }
    }

    const outputDirectory = path.resolve(repoRoot, process.env.PLAYWRIGHT_OUTPUT_DIR || "test-results");
    fs.mkdirSync(outputDirectory, { recursive: true });
    fs.writeFileSync(
      path.join(outputDirectory, `recovery-storybook-${stage}-manifest.json`),
      `${JSON.stringify(
        {
          schema_version: 1,
          capture_stage: stage,
          source_revision: sourceRevision,
          capture_recorder_head: captureHead,
          source_hashes: sourceHashes,
          entry_id: "screen.recovery.overview",
          job: "Review the current retry queue, then select a UTC interval for recorded recovery outcomes.",
          route_base: "/billing/dev/storybook/pages/recovery",
          viewport_profiles: [...new Set(captures.map((capture) => `viewport-${capture.viewport.width}`))],
          theme: "light",
          zoom: 1,
          brand_profile: "accrue",
          captures,
          limitations: [
            "Phoenix Storybook fixtures render production RecoveryLive markup with synthetic local assigns and make no provider or mounted-authorization claim.",
            "Screenshots record state visibility and exact source bindings; no independent visual or operator-comprehension review is claimed.",
            "The owner-provided recovery screenshots are light only and retain unknown CSS viewport and zoom.",
          ],
        },
        null,
        2
      )}\n`
    );
  });
});
