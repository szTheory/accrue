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
      // At >=1024px the picture swaps the 32px symbol for the 8.5rem lockup.
      renderedWidth: "136px",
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
      // The shell is `min-height: 100vh`, so it fills the 1280x900 viewport and
      // may extend past the fold by a couple of pixels (the sidebar navigation sets it, more so under the mobile device profile).
      expect(box).toMatchObject({ x: 0, y: 0, width: 1280 });
      expect(box.height).toBeGreaterThanOrEqual(900);
      expect(box.height).toBeLessThanOrEqual(1000);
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

test.describe("Phase 257.5 collection states", () => {
  test.describe.configure({ timeout: 300_000 });

  test("257.5 collection states capture only useful current-source regions", async (
    { page, request },
    testInfo
  ) => {
    page.setDefaultTimeout(10_000);
    page.setDefaultNavigationTimeout(15_000);
    expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
    await reset(request);
    await seed(request, "admin-catalog-storybook");

    const repoRoot = path.resolve(__dirname, "../..");
    const sourceFiles = [
      "accrue_admin/lib/accrue_admin/components/data_table.ex",
      "accrue_admin/lib/accrue_admin/components/filter_chip_bar.ex",
      "accrue_admin/lib/accrue_admin/live/invoices_live.ex",
      "accrue_admin/lib/accrue_admin/live/charges_live.ex",
      "accrue_admin/lib/accrue_admin/live/events_live.ex",
      "accrue_admin/lib/accrue_admin/live/webhooks_live.ex",
      "accrue_admin/lib/accrue_admin/live/coupons_live.ex",
      "accrue_admin/lib/accrue_admin/live/promotion_codes_live.ex",
      "accrue_admin/lib/accrue_admin/live/promotion_code_live.ex",
      "accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex",
      "accrue_admin/storybook/_support/admin_catalog_story.ex",
      "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
      "accrue_admin/storybook/_support/admin_catalog_commercial_scenarios.ex",
      "accrue_admin/storybook/_support/admin_catalog_connected_accounts_scenarios.ex",
      "storybook/pages/billing_records.story.exs",
      "storybook/pages/commercial.story.exs",
      "storybook/pages/connected_accounts.story.exs",
      "storybook/pages/customer_billing.story.exs",
      "storybook/pages/audit_delivery.story.exs",
      "accrue_admin/assets/css/app.css",
      "accrue_admin/assets/css/theme.css",
      "accrue_admin/priv/static/accrue_admin.css",
      "accrue_admin/e2e/admin-collection-states-phase2575.spec.js",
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

    const cases = [
      {
        id: "customer-loading-sf02-dark",
        route: "/billing/dev/storybook/pages/customer_billing?tab=customers_loading",
        entry: "screen.customer.collection",
        state: "loading",
        scenario: "SF02 current-source customer loading story",
        theme: "dark",
        width: 1280,
        height: 900,
        region: ".ax-data-table",
        kind: "loading",
      },
      {
        id: "invoice-duplicate-rows-light",
        route: "/billing/dev/storybook/pages/billing_records?tab=invoice_collection_duplicate_labels",
        entry: "screen.invoice.collection",
        state: "duplicate_labels",
        scenario: "billing-records TestRepo duplicate invoice labels",
        theme: "light",
        width: 1280,
        height: 900,
        region: ".ax-data-table",
        kind: "duplicate-invoices",
      },
      ...["light", "dark"].map((theme) => ({
        id: `invoice-loading-${theme}`,
        route: "/billing/dev/storybook/pages/billing_records?tab=invoice_collection_loading",
        entry: "screen.invoice.collection",
        state: "loading",
        scenario: "billing-records TestRepo invoice loading fixture",
        theme,
        width: 1280,
        height: 900,
        region: ".ax-data-table",
        kind: "loading",
      })),
      ...["light", "dark"].map((theme) => ({
        id: `payment-loading-${theme}`,
        route: "/billing/dev/storybook/pages/billing_records?tab=payment_collection_loading",
        entry: "screen.payment.collection",
        state: "loading",
        scenario: "billing-records TestRepo payment loading fixture",
        theme,
        width: 1280,
        height: 900,
        region: ".ax-data-table",
        kind: "loading",
      })),
      {
        id: "payment-results-desktop-light",
        route: "/billing/dev/storybook/pages/billing_records?tab=payment_collection_default",
        entry: "screen.payment.collection",
        state: "default",
        scenario: "billing-records TestRepo ordinary payment results",
        theme: "light",
        width: 1280,
        height: 900,
        region: ".ax-data-table",
        kind: "payment-results",
      },
      {
        id: "payment-results-mobile-dark",
        route: "/billing/dev/storybook/pages/billing_records?tab=payment_collection_default",
        entry: "screen.payment.collection",
        state: "default",
        scenario: "billing-records TestRepo ordinary payment results",
        theme: "dark",
        width: 390,
        height: 844,
        region: ".ax-data-table",
        kind: "payment-results",
      },
      ...["light", "dark"].map((theme) => ({
        id: `promotion-loading-${theme}`,
        route: "/billing/dev/storybook/pages/commercial?tab=promotion_collection_loading",
        entry: "screen.promotion-code.collection",
        state: "loading",
        scenario: "commercial TestRepo Promotion Code loading fixture",
        theme,
        width: 1280,
        height: 900,
        region: ".ax-data-table",
        kind: "loading",
      })),
      {
        id: "coupon-results-light",
        route: "/billing/dev/storybook/pages/commercial?tab=coupon_collection_default",
        entry: "screen.coupon.collection",
        state: "default",
        scenario: "commercial TestRepo coupon catalog and resolved rows",
        theme: "light",
        width: 1280,
        height: 900,
        region: ".ax-page",
        kind: "resolved-summary",
      },
      {
        id: "promotion-no-coupon-light",
        route: "/billing/dev/storybook/pages/commercial?tab=promotion_detail_no_coupon",
        entry: "screen.promotion-code.detail",
        state: "no_coupon",
        scenario: "commercial TestRepo promotion code without a coupon projection",
        theme: "light",
        width: 1280,
        height: 900,
        region: ".ax-page",
        kind: "promotion-detail",
      },
      {
        id: "promotion-redemption-boundary-light",
        route: "/billing/dev/storybook/pages/commercial?tab=promotion_detail_boundary",
        entry: "screen.promotion-code.detail",
        state: "boundary",
        scenario: "commercial TestRepo labeled redemption boundary",
        theme: "light",
        width: 1280,
        height: 900,
        region: ".ax-page",
        kind: "promotion-detail",
      },
      {
        id: "connect-ordinary-row-light",
        route: "/billing/dev/storybook/pages/connected_accounts?tab=collection_default",
        entry: "screen.connected-account.collection",
        state: "default",
        scenario: "connected-accounts TestRepo ordinary account rows",
        theme: "light",
        width: 1280,
        height: 900,
        region: ".ax-data-table",
        kind: "connect-results",
      },
      {
        id: "event-one-page-light",
        route: "/billing/dev/storybook/pages/audit_delivery?tab=event_collection_default",
        entry: "screen.event.collection",
        state: "default",
        scenario: "audit-delivery TestRepo ordinary event results",
        theme: "light",
        width: 1280,
        height: 900,
        region: ".ax-data-table",
        kind: "resolved-summary",
      },
      {
        id: "webhook-one-page-light",
        route: "/billing/dev/storybook/pages/audit_delivery?tab=webhook_collection_default",
        entry: "screen.webhook.collection",
        state: "default",
        scenario: "audit-delivery TestRepo failed delivery queue",
        theme: "light",
        width: 1280,
        height: 900,
        region: ".ax-data-table",
        kind: "resolved-summary",
      },
    ];

    const captures = [];
    for (const item of cases) {
      await page.emulateMedia({ colorScheme: item.theme, reducedMotion: "reduce" });
      await page.setViewportSize({ width: item.width, height: item.height });
      await login(page, item.route);
      await expect
        .poll(() => `${new URL(page.url()).pathname}${new URL(page.url()).search}`)
        .toBe(item.route);

      const entry = page.locator(
        `[data-catalog-entry="${item.entry}"][data-catalog-state="${item.state}"]`
      );
      await expect(entry, `${item.id}: current production story`).toBeVisible();
      const productTitle = entry.locator(
        "[data-catalog-production-renderer] [data-ax-page-title], [data-catalog-production-renderer] .ax-summary-title"
      );
      await expect(productTitle, `${item.id}: production page title`).toHaveCount(1);
      await expect(productTitle, `${item.id}: production page title is visible`).toBeVisible();
      await page.evaluate(async () => {
        await document.fonts.ready;
        await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
      });

      const brand = await page.evaluate(() => {
        const profileRoot = document.querySelector('[data-admin-profile="accrue"]');
        const lightMark = document.querySelector('img[data-admin-profile-mark="light"]');
        const darkMark = document.querySelector('img[data-admin-profile-mark="dark"]');
        const style = getComputedStyle(profileRoot || document.documentElement);
        return {
          profile: profileRoot?.getAttribute("data-admin-profile") || null,
          themeMode: document.documentElement.dataset.theme || null,
          mediaTheme: matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light",
          fontsReady:
            document.fonts.check('600 24px "Besley"') &&
            document.fonts.check('400 14px "Public Sans"'),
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
      brand.titleFont = await productTitle.evaluate((title) => getComputedStyle(title).fontFamily);
      expect(brand.profile, `${item.id}: Accrue profile`).toBe("accrue");
      expect(brand.mediaTheme, `${item.id}: settled theme`).toBe(item.theme);
      expect(brand.titleFont, `${item.id}: page title font`).toContain("Besley");
      expect(brand.fontsReady, `${item.id}: brand fonts loaded`).toBeTruthy();
      expect(brand.palette.base, `${item.id}: base palette`).not.toBe("");
      expect(brand.palette.primary, `${item.id}: primary palette`).not.toBe("");
      expect(brand.marks.light.loaded, `${item.id}: light mark loaded`).toBeTruthy();
      expect(brand.marks.dark.loaded, `${item.id}: dark mark loaded`).toBeTruthy();

      const table = entry.locator(item.region);
      await expect(table, `${item.id}: selected visible region`).toBeVisible();
      const rowCount = await table.locator("[data-row-id]:visible").count();
      const resultCount = table.locator("[data-ax-result-count]");
      const skeleton = table.locator('[data-role="loading-skeleton"]');
      let visibleText = (await table.innerText()).trim();

      if (item.kind === "loading") {
        await expect(skeleton, `${item.id}: actual loading skeleton`).toBeVisible();
        await expect(table.getByRole("status"), `${item.id}: loading status context`).toContainText(
          /loading/i
        );
        await expect(resultCount, `${item.id}: no false zero summary`).toHaveCount(0);
      } else if (item.kind === "duplicate-invoices") {
        expect(rowCount, `${item.id}: both duplicate invoice rows are visible`).toBeGreaterThanOrEqual(2);
        const rowIds = await table
          .locator("[data-row-id]:visible")
          .evaluateAll((rows) => rows.map((row) => row.getAttribute("data-row-id")));
        expect(new Set(rowIds).size, `${item.id}: distinct invoice records`).toBeGreaterThanOrEqual(2);
        expect(visibleText.match(/Riverside Dental/g)?.length || 0).toBeGreaterThanOrEqual(2);
        await expect(resultCount, `${item.id}: one resolved result summary`).toHaveCount(1);
      } else if (item.kind === "payment-results") {
        expect(rowCount, `${item.id}: ordinary payment result row`).toBeGreaterThan(0);
        expect(visibleText).toMatch(/Riverside Dental|Harbor Market/);
        await expect(resultCount, `${item.id}: resolved payment summary`).toHaveCount(1);
      } else if (item.kind === "connect-results") {
        expect(rowCount, `${item.id}: ordinary connected-account result row`).toBeGreaterThan(0);
        expect(visibleText).toContain("acct_1Qr7Lm4Nv8Kp2Tx6");
        await expect(resultCount, `${item.id}: resolved account summary`).toHaveCount(1);
      } else if (item.kind === "resolved-summary") {
        await expect(resultCount, `${item.id}: one resolved summary`).toHaveCount(1);
        await expect(resultCount, `${item.id}: visible result summary`).toBeVisible();
        await expect(table.locator('[data-role="pagination-status"]')).toHaveCount(0);
      } else if (item.kind === "promotion-detail") {
        expect(visibleText).toMatch(/Promotion code|Coupon/);
      }

      if (item.id === "promotion-no-coupon-light") {
        expect(visibleText).toMatch(/no coupon|coupon.*not available/i);
        expect(visibleText).toMatch(/redemption/i);
      }
      if (item.id === "promotion-redemption-boundary-light") {
        // The redemption terms are an always-visible block of the summary card
        // (no longer a collapsed <details>), so there is no disclosure to open.
        const redemptionSection = table.locator('[data-ax-drill-section="redemption-boundaries"]');
        await expect(redemptionSection).toBeVisible();
        await expect(table.locator(".ax-summary-facts")).toContainText("1 of 1");
        await expect(redemptionSection.locator(".ax-coupon-offer-meta li").first()).toHaveText("1 of 1 redemptions");
        visibleText = (await table.innerText()).trim();
      }

      const screenshotPath = testInfo.outputPath(`${item.id}.png`);
      const captureRegion =
        item.id === "promotion-redemption-boundary-light"
          ? table.locator('[data-ax-drill-section="redemption-boundaries"]')
          : table;
      await captureRegion.screenshot({ path: screenshotPath, animations: "disabled" });
      const url = new URL(page.url());
      captures.push({
        id: item.id,
        entry: item.entry,
        state: item.state,
        route: `${url.pathname}${url.search}`,
        scenario: item.scenario,
        viewport: { width: item.width, height: item.height },
        viewport_profile: `viewport-${item.width}`,
        theme: item.theme,
        zoom: await page.evaluate(() => window.visualViewport?.scale || 1),
        region:
          item.id === "promotion-redemption-boundary-light"
            ? '[data-ax-drill-section="redemption-boundaries"]'
            : item.region,
        visible_row_count: rowCount,
        visible_text: visibleText.slice(0, 5000),
        brand,
        image_path: path.relative(repoRoot, screenshotPath),
        image_sha256: sha256(screenshotPath),
        source_hashes: sourceHashes,
        source_revision: sourceRevision,
        capture_limit:
          item.width === 390
            ? "Real browser viewport at 390 CSS pixels; no embedded-host crop or broader responsive claim."
            : "Selected source-backed region only; unobserved visual variants remain unassessed.",
      });
    }

    fs.writeFileSync(
      testInfo.outputPath("collection-states-manifest.json"),
      JSON.stringify(
        {
          phase: "257.5-07",
          fixture: "admin-catalog-storybook",
          source_revision: sourceRevision,
          source_hashes: sourceHashes,
          captures,
          limits: [
            "Storybook routes render production LiveView compositions with deterministic TestRepo fixtures; they do not demonstrate mounted authorization or live provider results.",
            "Only explicitly captured route/state/theme/viewport regions are reviewed. Other assigned case variants remain visually unassessed.",
            "The SF02 owner screenshot has unknown CSS viewport and zoom; the current dark capture has a separate 1280x900 identity and is not a pixel-matched comparison.",
            "DOM status and visible copy do not establish assistive-technology speech or operator comprehension.",
          ],
        },
        null,
        2
      ) + "\n"
    );
  });
});
