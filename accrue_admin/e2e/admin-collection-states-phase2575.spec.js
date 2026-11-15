const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed, login } = require("./support/admin-visual-helpers");

test.use({ trace: "off" });

const QUEUE_ROUTE = "/billing/subscriptions?status=past_due%2Ccanceling";
const BEFORE_MANIFEST = path.join(
  __dirname,
  "..",
  "tmp/phase2575/before-20261115-01/subscription-history-phase-c3d67-coped-detail-return-aligned-chromium-desktop/subscription-presets-after-manifest.json"
);

test.describe("Phase 257.5 subscription collection pilot", () => {
  test.describe.configure({ timeout: 180_000 });

  test("257.5 collection pilot keeps one truthful subscription job across result, empty and loading states", async (
    { page, request },
    testInfo
  ) => {
    page.setDefaultTimeout(10_000);
    page.setDefaultNavigationTimeout(10_000);
    expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
    await reset(request);
    const fixture = await seed(request, "phase191-matrix");
    const repoRoot = path.resolve(__dirname, "..");
    const sourceFiles = [
      "lib/accrue_admin/live/subscriptions_live.ex",
      "lib/accrue_admin/components/data_table.ex",
      "lib/accrue_admin/components/filter_chip_bar.ex",
      "assets/css/app.css",
      "assets/css/theme.css",
      "priv/static/accrue_admin.css",
      "e2e/admin-collection-states-phase2575.spec.js",
    ];
    const sha256 = (filePath) =>
      crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");
    const sourceHashes = Object.fromEntries(
      sourceFiles.map((relativePath) => [relativePath, sha256(path.join(repoRoot, relativePath))])
    );
    const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], {
      cwd: repoRoot,
      encoding: "utf8",
    }).trim();
    const before = JSON.parse(fs.readFileSync(BEFORE_MANIFEST, "utf8"));
    const beforeQueue = before.captures[0];
    const captures = [];

    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
    await page.setViewportSize({ width: 1280, height: 900 });
    await login(page, QUEUE_ROUTE);
    await page.waitForFunction(() => Boolean(window.liveSocket?.main?.isConnected?.()), null, {
      timeout: 15_000,
    });
    await expect(page.locator('[data-phx-main].phx-connected')).toHaveCount(1);
    await page.evaluate(async () => {
      await document.fonts.ready;
      await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
    });

    await expect.poll(() => new URL(page.url()).pathname).toBe("/billing/subscriptions");
    await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBe("past_due,canceling");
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

    const captureShell = async (name, scenario, visibleSelectors) => {
      const screenshotPath = testInfo.outputPath(`${name}-light-1280x900.png`);
      await page.evaluate(
        () => new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)))
      );
      const summaryCount = await resultCount.count();
      const summaryPath = summaryCount
        ? testInfo.outputPath(`${name}-result-summary.png`)
        : null;
      if (summaryPath) {
        await expect(resultCount).toBeVisible();
        await resultCount.screenshot({ path: summaryPath, animations: "disabled" });
      }
      const box = await shell.boundingBox();
      expect(box).toEqual({ x: 0, y: 0, width: 1280, height: 900 });
      await shell.screenshot({ path: screenshotPath, animations: "disabled" });
      const url = new URL(page.url());
      const record = {
        path: path.relative(repoRoot, screenshotPath),
        sha256: sha256(screenshotPath),
        route: `${url.pathname}${url.search}`,
        scenario,
        fixture_subscription_id: String(fixture.at_risk_sub_id),
        fixture_customer_id: String(fixture.customer_id),
        viewport: { width: 1280, height: 900 },
        theme: "light",
        zoom: await page.evaluate(() => window.visualViewport?.scale || 1),
        brand_profile: settledBrand,
        visible_regions: visibleSelectors,
        result_summary: await resultCount.evaluate((element) => {
          const bounds = element.getBoundingClientRect();
          const style = getComputedStyle(element);
          const range = document.createRange();
          range.selectNodeContents(element);
          const textBounds = [...range.getClientRects()].map((rect) => ({
            x: rect.x,
            y: rect.y,
            width: rect.width,
            height: rect.height,
          }));
          const ancestors = [];
          for (let node = element; node && node instanceof HTMLElement; node = node.parentElement) {
            const ancestorStyle = getComputedStyle(node);
            ancestors.push({
              className: typeof node.className === "string" ? node.className : node.tagName.toLowerCase(),
              display: ancestorStyle.display,
              visibility: ancestorStyle.visibility,
              opacity: ancestorStyle.opacity,
              overflow: ancestorStyle.overflow,
              color: ancestorStyle.color,
            });
          }
          return {
            text: element.innerText,
            visible: bounds.width > 0 && bounds.height > 0 && style.visibility !== "hidden",
            bounds: { x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height },
            color: style.color,
            opacity: style.opacity,
            textBounds,
            ancestors,
          };
        }).catch(() => null),
        result_summary_capture: summaryPath && {
          path: path.relative(repoRoot, summaryPath),
          sha256: sha256(summaryPath),
        },
        capture_mode: "element screenshot of #accrue-admin-shell",
      };
      captures.push(record);
      return record;
    };

    const resultCount = page.locator("[data-ax-result-count]");
    await expect(page.locator(".ax-page-header h1")).toBeVisible();
    await expect(page.locator("#subscriptions-filter-q")).toBeVisible();
    await expect(page.locator("#subscriptions-filter-status-picker")).toBeVisible();
    await expect(page.getByRole("navigation", { name: "Subscription presets" })).toBeVisible();
    await expect(page.locator('[data-ax-list="subscriptions"] [data-row-id]:visible')).toHaveCount(1);
    await expect(resultCount).toHaveCount(1);
    await expect(resultCount).toHaveText("Showing 1 subscription");
    await expect(resultCount).toHaveAttribute("role", "status");
    await expect(resultCount).toHaveAttribute("aria-live", "polite");
    await expect(resultCount).toHaveAttribute("aria-atomic", "true");
    await expect(resultCount).toBeVisible();
    await expect(page.locator('[data-role="pagination-progress"]')).toHaveCount(0);
    await expect(page.locator('[data-role="end-of-list"]')).toHaveCount(0);

    const queueCapture = await captureShell("queue-result", beforeQueue.scenario, [
      "Subscription presets",
      "one visible at-risk subscription row",
      "one result summary",
    ]);
    expect(new URL(queueCapture.route, "http://localhost").pathname).toBe(
      new URL(beforeQueue.route, "http://localhost").pathname
    );
    expect(new URL(queueCapture.route, "http://localhost").searchParams.get("status")).toBe(
      new URL(beforeQueue.route, "http://localhost").searchParams.get("status")
    );
    expect(queueCapture.viewport).toEqual(beforeQueue.viewport);
    expect(queueCapture.theme).toBe(beforeQueue.theme);
    expect(queueCapture.zoom).toBe(beforeQueue.zoom);

    const statusPicker = page.locator("#subscriptions-filter-status-picker");
    await statusPicker.locator(":scope > summary").click();
    await expect(statusPicker).toHaveAttribute("open", "");
    await expect(statusPicker.getByRole("checkbox").first()).toBeVisible();
    await captureShell("status-disclosure-open", "phase191-matrix / open secondary status filters", [
      "open secondary status filter disclosure",
      "status choices visible",
      "at-risk subscription remains visible",
    ]);
    await statusPicker.locator(":scope > summary").click();
    await expect(statusPicker).not.toHaveAttribute("open", "");

    const query = page.locator("#subscriptions-filter-q");
    await query.fill("phase2575 no matching subscription");
    await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe(
      "phase2575 no matching subscription"
    );
    await expect(page.locator('[data-ax-list="subscriptions"]')).toHaveAttribute(
      "data-ax-state",
      "filtered-empty"
    );
    await expect(page.locator('[data-role="empty-state"]')).toBeVisible();
    await expect(page.locator('[data-role="empty-state"]')).toContainText(
      "No subscriptions match these filters."
    );
    await expect(page.locator('[data-role="empty-state"]')).not.toContainText(
      "Nothing at risk."
    );
    await expect(resultCount).toHaveCount(0);
    const emptyTitle = (await page.locator('[data-role="empty-state"] .ax-empty-title').innerText()).trim();
    const emptyCapture = await captureShell("filtered-empty", "phase191-matrix / no rows match the active search", [
      "filtered-empty heading",
      "filtered-empty explanation",
      "Reset filters control",
      "filter controls and subscription presets",
    ]);
    expect(emptyTitle.length).toBeGreaterThan(0);

    await page.locator('form[data-role="filter-form"]').getByRole("link", { name: "Reset filters" }).click();
    await expect.poll(() => new URL(page.url()).pathname).toBe("/billing/subscriptions");
    await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBe("past_due,canceling");
    await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBeNull();
    await expect(page.locator('[data-ax-list="subscriptions"] [data-row-id]:visible')).toHaveCount(1);
    await expect(resultCount).toHaveText("Showing 1 subscription");

    const loadingRoute = `${QUEUE_ROUTE}&phase196_state=loading-skeleton`;
    await page.goto(loadingRoute);
    await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBe("past_due,canceling");
    await expect.poll(() => new URL(page.url()).searchParams.get("phase196_state")).toBe("loading-skeleton");
    await expect(page.locator('[data-ax-list="subscriptions"]')).toHaveAttribute(
      "data-ax-state",
      "loading-skeleton"
    );
    await expect(page.locator('[data-role="loading-skeleton"]')).toBeVisible();
    await expect(resultCount).toHaveCount(0);
    const loadingCapture = await captureShell("loading-skeleton", "phase196 production loading fixture / subscription queue", [
      "loading skeleton and loading label",
      "subscription preset controls",
      "no numerical result summary",
    ]);

    fs.writeFileSync(
      testInfo.outputPath("collection-pilot-manifest.json"),
      JSON.stringify(
        {
          phase: "257.5-01",
          source_revision: sourceRevision,
          source_sha256: sourceHashes,
          before_capture: beforeQueue,
          after_captures: captures,
          filtered_empty_title: emptyTitle,
          limits: [
            "The before/after matched pair covers the populated queue. Historical before screenshots are unavailable for loading and filtered-empty states; their after captures and DOM assertions verify those states without claiming a visual diff.",
            "The loading state uses the existing test-only phase196 fixture. It does not simulate latency or establish real-provider loading duration.",
            "Initial and partial read failures and scoped retry are verified by the same SubscriptionsLive composition in LiveViewTest with a test-local query failure adapter; the browser route has no synthetic error switch.",
            "The screenshots use a mounted Admin route with the explicit Accrue profile. Storybook specimen rendering is separate evidence.",
            "DOM semantics establish one polite atomic status node, not spoken assistive-technology output or operator comprehension.",
          ],
        },
        null,
        2
      ) + "\n"
    );

    expect(new URL(emptyCapture.route, "http://localhost").searchParams.get("q")).toBe(
      "phase2575 no matching subscription"
    );
    expect(new URL(loadingCapture.route, "http://localhost").searchParams.get("phase196_state")).toBe(
      "loading-skeleton"
    );
  });
});
