const { test, expect } = require("@playwright/test");
const { createHash } = require("node:crypto");
const { execFileSync } = require("node:child_process");
const { mkdir, readFile, writeFile } = require("node:fs/promises");
const path = require("node:path");
const { assertStorybookAssetsLoaded } = require("./phase200-storybook-helpers.js");
const { login, reset, seed } = require("./support/admin-visual-helpers.js");

const STORY_ROUTE = "/billing/dev/storybook/pages/customer_billing";
const FLOW_ROUTE = "/billing/dev/storybook/flows/customer_billing/subscription_cancellation";
const CUSTOMER_ID = "00660654-9a85-43ce-967f-a9fb0510b410";
const SUBSCRIPTION_ID = "00eec6be-de64-472f-bdd0-0bb637cf08ac";
const CUSTOMER_ORG = "storybook-customer-billing";
const CUSTOMER_ORG_ID = "2f552ed5-7e29-4052-9900-7031f3d4ea1d";
const SUBSCRIPTION_PROCESSOR_ID = "sub_P4mV8kL2qR6nT9";
const DUPLICATE_CUSTOMER_ID = "088a50d4-030e-43d1-96b7-f1f55edf396d";
const HOSTILE_CUSTOMER_ID = "0e75830b-f41d-4985-8e62-c090317eaaaf";
const ORDINARY_EMAIL = "billing@riverside-dental.example";
const NO_MATCH_EMAIL = "jamie@riverside-dental.example";
const LONG_TEXT_QUERY = "phase257-customer";
const PROJECT_ROOT = path.resolve(__dirname, "../..");
const F10_CAPTURE_ROOT = path.join(
  PROJECT_ROOT,
  ".planning/phases/257.11-coherent-customer-to-subscription-investigation/evidence/f10"
);
const JOURNEY_SOURCE_FILES = [
  "accrue_admin/storybook/_support/admin_catalog_story.ex",
  "accrue_admin/storybook/_support/admin_catalog_customer_billing_scenarios.ex",
  "accrue_admin/storybook/_support/customer_page_scenarios.ex",
  "accrue_admin/storybook/_support/subscription_page_scenarios.ex",
  "storybook/pages/customer_billing.story.exs",
  "storybook/pages/subscription.story.exs",
  "storybook/flows/customer_billing.story.exs",
  "accrue_admin/lib/accrue_admin/dev/admin_catalog/customer_billing.ex",
];
const F10_SOURCE_FILES = [
  "accrue_admin/e2e/admin-customer-investigation-phase25711.spec.js",
  "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
  "accrue_admin/lib/accrue_admin/queries/subscriptions.ex",
  "accrue_admin/lib/accrue_admin/components/id_badge.ex",
  "accrue_admin/assets/css/app.css",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/test/support/e2e_fixtures.ex",
];
const JOURNEY_REGIONS = [
  { label: "lookup", selector: '[data-flow-step="customer-entry"]' },
  { label: "customer-review", selector: '[data-flow-step="customer-review"]' },
  { label: "subscription-queue", selector: '[data-flow-step="subscription-queue"]' },
  { label: "action-review", selector: '[data-flow-step="action-review"]' },
  { label: "step-up", selector: '[data-flow-step="step-up"]' },
  { label: "dispatching", selector: '[data-flow-step="dispatch"]' },
  { label: "confirmed-result", selector: '[data-flow-step="confirmed-result"]' },
  { label: "pending-result", selector: '[data-flow-step="pending-result"]' },
  { label: "failed-result", selector: '[data-flow-step="failed-result"]' },
  { label: "unconfirmed-result", selector: '[data-flow-step="uncertain-result"]' },
  { label: "recovery-activity", selector: '[data-flow-step="recovery-activity"]' },
  { label: "context-return", selector: "#flow-customer-subscription-return" },
];

test.describe("Phase 257.11 customer investigation", () => {
  test.skip(
    process.env.PHASE252_E2E_LANE !== "admin-test",
    "Requires an explicit phase252_lab-owned admin-test lane"
  );

  test("257.11 Find one", async ({ page, request }, testInfo) => {
    test.setTimeout(120_000);
    const startedAt = performance.now();
    const health = await assertOwnedLaneIdentity(request, testInfo);

    // Reset and seed are mutating operations. They follow the live launcher identity check above.
    await reset(request);
    const seeded = await seed(request, "admin-catalog-storybook");
    expect(seeded.ok).toBe(true);
    expect(seeded.counts.customers).toBe(29);

    const route = `${STORY_ROUTE}?tab=customers_default`;
    const marker = await openCatalogState(page, route, "default");
    await expect(marker.locator('input[name="q"]')).toHaveValue(ORDINARY_EMAIL);

    const rows = marker.locator("table tbody tr[data-row-id]:visible");
    await expect(rows).toHaveCount(1);
    const row = rows.first();
    await expect(row).toHaveAttribute("data-row-id", CUSTOMER_ID);
    await expect(row).toContainText("Riverside Dental");
    await expect(row).toContainText(ORDINARY_EMAIL);
    await expect(marker.locator(`table tbody tr[data-row-id="${DUPLICATE_CUSTOMER_ID}"]:visible`)).toHaveCount(0);
    await expect(marker.locator(`table tbody tr[data-row-id="${HOSTILE_CUSTOMER_ID}"]:visible`)).toHaveCount(0);

    const detailLink = row.locator("td").first().locator("a.ax-link");
    const detailHref = await detailLink.getAttribute("href");
    const detailUrl = new URL(detailHref, page.url());
    expect(detailUrl.pathname).toBe(`/billing/customers/${CUSTOMER_ID}`);
    expect(detailUrl.searchParams.get("org")).toBe("storybook-customer-billing");
    const returnUrl = new URL(detailUrl.searchParams.get("return_to"), page.url());
    expect(returnUrl.pathname).toBe("/billing/customers");
    expect(returnUrl.searchParams.get("q")).toBe(ORDINARY_EMAIL);
    expect(returnUrl.searchParams.get("org")).toBe("storybook-customer-billing");

    recordLaneEvidence(testInfo, health, startedAt, "Find one");
  });

  test("257.11 Long text and no match", async ({ page, request }, testInfo) => {
    test.setTimeout(120_000);
    const startedAt = performance.now();
    const health = await assertOwnedLaneIdentity(request, testInfo);

    // A reset without the catalog seed must not satisfy the positive row checks.
    await reset(request);
    let marker = await openCatalogState(page, `${STORY_ROUTE}?tab=customers_default`, "default");
    await expect(marker.locator('input[name="q"]')).toHaveValue(ORDINARY_EMAIL);
    await expect(marker.locator("table tbody tr[data-row-id]:visible")).toHaveCount(0);

    // Only after confirming the empty reset state do we add the disposable catalog rows.
    const seeded = await seed(request, "admin-catalog-storybook");
    expect(seeded.ok).toBe(true);
    expect(seeded.counts.customers).toBe(29);

    marker = await openCatalogState(
      page,
      `${STORY_ROUTE}?tab=customers_long_content`,
      "long_content"
    );
    await expect(marker.locator('input[name="q"]')).toHaveValue(LONG_TEXT_QUERY);
    const rows = marker.locator("table tbody tr[data-row-id]:visible");
    await expect(rows).toHaveCount(1);
    const hostileRow = rows.first();
    await expect(hostileRow).toHaveAttribute("data-row-id", HOSTILE_CUSTOMER_ID);
    const identityCell = hostileRow.locator("td").first();
    await expect(identityCell).toContainText("hostile-text@example.test");
    await expect(identityCell).toContainText(LONG_TEXT_QUERY);
    await expect(identityCell).toContainText("<script>");
    await expect(identityCell).toContainText("顧客🧾");
    await expect(identityCell).toContainText("契約🧾".repeat(20));
    await expect(identityCell).toContainText("</script>");
    await expect(hostileRow.locator("script")).toHaveCount(0);

    marker = await openCatalogState(
      page,
      `${STORY_ROUTE}?tab=customers_filtered_empty`,
      "filtered_empty"
    );
    await expect(marker.locator('input[name="q"]')).toHaveValue(NO_MATCH_EMAIL);
    await expect(marker.locator("table tbody tr[data-row-id]:visible")).toHaveCount(0);

    recordLaneEvidence(testInfo, health, startedAt, "Long text and no match");
  });

  test("257.11 Storybook journey", async ({ page, request }, testInfo) => {
    test.setTimeout(120_000);
    const startedAt = performance.now();
    const health = await assertOwnedLaneIdentity(request, testInfo);
    const captureMode = process.env.PHASE25711_CAPTURE_MODE || "";
    const captureDirectory = captureMode
      ? path.join(
          PROJECT_ROOT,
          ".planning/phases/257.11-coherent-customer-to-subscription-investigation/evidence",
          captureMode
        )
      : null;

    if (captureDirectory) await mkdir(captureDirectory, { recursive: true });

    await reset(request);
    const seeded = await seed(request, "admin-catalog-storybook");
    expect(seeded.ok).toBe(true);
    expect(seeded.counts.customers).toBe(29);

    await page.setViewportSize({ width: 1440, height: 1000 });
    await page.emulateMedia({ colorScheme: "light" });
    await login(page, FLOW_ROUTE);
    const flow = page.locator(
      '[data-flow-entry="flow.customer-subscription-investigation"][data-flow-state="journey"]'
    );
    await expect(flow).toBeVisible();
    await assertStorybookAssetsLoaded(page, page.url());
    await page.evaluate(() => document.fonts.ready);

    const regions = {};
    for (const { label, selector } of JOURNEY_REGIONS) {
      const region = flow.locator(selector);
      await expect(region, `the ${label} region should be served`).toBeVisible();
      regions[label] = {
        selector,
        text: (await region.innerText()).replace(/\s+/g, " ").trim(),
      };

      if (captureMode) {
        await region.scrollIntoViewIfNeeded();
        await region.screenshot({
          path: path.join(captureDirectory, `${label}.png`),
          animations: "disabled",
        });
      }
    }

    const customerRecord = flow.locator('[data-flow-step="customer-review"] #customer-record-id-customer-review');
    const subscriptionIdentity = flow.locator(
      '[data-flow-step="action-review"] #subscription-summary-id-action-review'
    );
    const confirmedActivity = flow.locator(
      '[data-flow-step="confirmed-result"] [data-role="subscription-action-result"] a'
    );
    const observed = {
      customerRecordId: await customerRecord.getAttribute("data-clipboard-text").catch(() => null),
      subscriptionProcessorId: await subscriptionIdentity
        .getAttribute("data-clipboard-text")
        .catch(() => null),
      confirmedActivityHref: await confirmedActivity.getAttribute("href").catch(() => null),
    };

    if (captureMode !== "baseline") {
      const expectedStepOrder = [
        "customer-entry",
        "customer-review",
        "subscription-queue",
        "action-review",
        "step-up",
        "dispatch",
        "confirmed-result",
        "pending-result",
        "failed-result",
        "uncertain-result",
        "recovery-activity",
        "context-return",
      ];
      const servedStepOrder = await flow
        .locator("[data-flow-step]")
        .evaluateAll((nodes) => nodes.map((node) => node.getAttribute("data-flow-step")));
      expect(servedStepOrder).toEqual(expectedStepOrder);

      const customerReview = flow.locator('[data-flow-step="customer-review"]');
      await expect(customerReview).toContainText("Riverside Dental");
      await expect(customerReview).toContainText(ORDINARY_EMAIL);
      await expect(customerRecord).toHaveAttribute("data-clipboard-text", CUSTOMER_ID);

      const linkedSubscription = customerReview.locator('a[href*="/subscriptions/"]');
      const linkedSubscriptionUrl = new URL(await linkedSubscription.getAttribute("href"), page.url());
      expect(linkedSubscriptionUrl.pathname).toBe(`/billing/subscriptions/${SUBSCRIPTION_ID}`);
      expect(linkedSubscriptionUrl.searchParams.get("org")).toBe(CUSTOMER_ORG);

      const subscriptionQueue = flow.locator('[data-flow-step="subscription-queue"]');
      await expect(subscriptionQueue).toContainText("Showing 1 subscription");
      await expect(
        subscriptionQueue.locator('[data-ax-view-nav] a[aria-current="page"]')
      ).toHaveText(/^All subscriptions \(\d+\)$/);
      await expect(subscriptionQueue.locator('input[name="q"]')).toHaveValue(ORDINARY_EMAIL);
      await expect(subscriptionQueue.locator('input[name="customer_id"]')).toHaveValue(CUSTOMER_ID);
      const subscriptionRows = subscriptionQueue.locator("table tbody tr[data-row-id]:visible");
      await expect(subscriptionRows).toHaveCount(1);
      const subscriptionRow = subscriptionRows.first();
      await expect(subscriptionRow).toHaveAttribute("data-row-id", SUBSCRIPTION_ID);
      await expect(subscriptionRow).toContainText("Riverside Dental");
      await expect(subscriptionRow).toContainText(SUBSCRIPTION_PROCESSOR_ID);
      await expect(subscriptionRows.filter({ hasText: "hostile-text@example.test" })).toHaveCount(0);
      await expect(subscriptionRows.filter({ hasText: "accounts@riverside-labs.example" })).toHaveCount(0);

      const queueSubscriptionLink = subscriptionRow.locator('a[href*="/subscriptions/"]').first();
      const queueSubscriptionUrl = new URL(await queueSubscriptionLink.getAttribute("href"), page.url());
      expect(queueSubscriptionUrl.pathname).toBe(`/billing/subscriptions/${SUBSCRIPTION_ID}`);
      expect(queueSubscriptionUrl.searchParams.get("org")).toBe(CUSTOMER_ORG);
      const queueReturnUrl = new URL(queueSubscriptionUrl.searchParams.get("return_to"), page.url());
      expect(queueReturnUrl.pathname).toBe("/billing/subscriptions");
      expect(queueReturnUrl.searchParams.get("view")).toBe("all");
      expect(queueReturnUrl.searchParams.get("q")).toBe(ORDINARY_EMAIL);
      expect(queueReturnUrl.searchParams.get("customer_id")).toBe(CUSTOMER_ID);
      expect(queueReturnUrl.searchParams.get("org")).toBe(CUSTOMER_ORG);

      const actionReview = flow.locator('[data-flow-step="action-review"]');
      await expect(actionReview).toContainText("Riverside Dental");
      await expect(actionReview).toContainText(ORDINARY_EMAIL);
      await expect(actionReview).toContainText("Active authorization scope organization storybook-customer-billing");
      await expect(subscriptionIdentity).toHaveAttribute(
        "data-clipboard-text",
        SUBSCRIPTION_PROCESSOR_ID
      );
      const actionPreview = actionReview.locator('[data-static-overlay-preview="action-review"]');
      await expect(actionPreview).toBeVisible();
      await expect(actionPreview).toHaveAttribute("data-target-subscription-id", SUBSCRIPTION_ID);
      await expect(actionPreview).toHaveAttribute("data-target-organization-id", CUSTOMER_ORG_ID);
      await expect(actionReview.locator("[data-ax-overlay-shell]")).toHaveCount(0);

      const stepUp = flow.locator('[data-flow-step="step-up"]');
      const stepUpPreview = stepUp.locator('[data-static-overlay-preview="step-up"]');
      await expect(stepUpPreview).toBeVisible();
      await expect(stepUpPreview).toHaveAttribute("data-target-subscription-id", SUBSCRIPTION_ID);
      await expect(stepUpPreview).toHaveAttribute("data-target-organization-id", CUSTOMER_ORG_ID);
      await expect(stepUpPreview.getByRole("heading", { name: "Verify your identity" })).toBeVisible();
      await expect(stepUp.locator("[data-ax-overlay-shell]")).toHaveCount(0);

      const dispatching = flow.locator('[data-flow-step="dispatch"]');
      const dispatchPreview = dispatching.locator('[data-static-overlay-preview="dispatching"]');
      await expect(dispatchPreview).toBeVisible();
      await expect(dispatchPreview).toHaveAttribute("data-target-subscription-id", SUBSCRIPTION_ID);
      await expect(dispatchPreview).toHaveAttribute("data-target-organization-id", CUSTOMER_ORG_ID);
      await expect(dispatching.getByRole("heading", {name: "Wait for the cancellation result"})).toBeVisible();
      await expect(dispatchPreview.locator("form[phx-submit]")).toHaveCount(0);

      const confirmedResult = flow.locator('[data-flow-step="confirmed-result"]');
      await expect(confirmedResult).toContainText("Riverside Dental");
      await expect(confirmedResult.locator('[data-role="subscription-action-result-heading"]'))
        .toHaveText("Subscription change confirmed");
      const activityUrl = new URL(await confirmedActivity.getAttribute("href"), page.url());
      expect(activityUrl.pathname).toBe("/billing/events");
      expect(activityUrl.searchParams.get("subject_type")).toBe("Subscription");
      expect(activityUrl.searchParams.get("subject_id")).toBe(SUBSCRIPTION_ID);
      expect(activityUrl.searchParams.get("org")).toBe(CUSTOMER_ORG);

      const pendingResult = flow.locator('[data-flow-step="pending-result"]');
      await expect(pendingResult.locator('[data-role="subscription-action-result-heading"]'))
        .toHaveText("Subscription change pending");
      await expect(pendingResult).toContainText("remains pending");

      const failedResult = flow.locator('[data-flow-step="failed-result"]');
      await expect(failedResult.locator('[data-role="subscription-action-result-heading"]'))
        .toHaveText("Subscription change rejected");
      await expect(failedResult).toContainText("No change was accepted");

      const uncertainResult = flow.locator('[data-flow-step="uncertain-result"]');
      await expect(uncertainResult.locator('[data-role="subscription-action-result-heading"]'))
        .toHaveText("Outcome not confirmed");
      await expect(uncertainResult).toContainText("Accrue will not retry automatically");

      const recoveryActivity = flow.locator('[data-flow-step="recovery-activity"]');
      await expect(recoveryActivity).toContainText("Open scoped subscription activity");
      await expect(recoveryActivity).toContainText("reload this subscription before starting another action");
      await expect(recoveryActivity.locator('[data-role="confirm-action"]')).toHaveCount(0);

      for (const { label, selector } of [
        {
          label: "action-review-preview",
          selector: '[data-flow-step="action-review"] [data-static-overlay-preview="action-review"]',
        },
        {
          label: "step-up-preview",
          selector: '[data-flow-step="step-up"] [data-static-overlay-preview="step-up"]',
        },
        {
          label: "dispatching-preview",
          selector: '[data-flow-step="dispatch"] [data-static-overlay-preview="dispatching"]',
        },
      ]) {
        const preview = flow.locator(selector);
        await expect(preview).toBeVisible();
        regions[label] = {
          selector,
          text: (await preview.innerText()).replace(/\s+/g, " ").trim(),
        };

        if (captureDirectory) {
          await preview.scrollIntoViewIfNeeded();
          await preview.screenshot({
            path: path.join(captureDirectory, `${label}.png`),
            animations: "disabled",
          });
        }
      }

      const returnLink = flow.locator('#flow-customer-subscription-return [data-catalog-return]');
      const returnHref = await returnLink.getAttribute("href");
      const storyReturnUrl = new URL(returnHref, page.url());
      expect(storyReturnUrl.pathname).toBe("/billing/dev/storybook/pages/customer_billing");
      expect(storyReturnUrl.searchParams.get("tab")).toBe("subscriptions_customer_return");
      await expect(returnLink).toHaveText("Return to Riverside Dental subscriptions");

      await returnLink.click();
      await expect(page).toHaveURL((url) =>
        url.pathname === "/billing/dev/storybook/pages/customer_billing" &&
          url.searchParams.get("tab") === "subscriptions_customer_return"
      );
      const returnedQueue = page.locator(
        '#psb-story-live [data-catalog-entry="screen.subscription.collection"][data-catalog-state="all"]'
      );
      await expect(returnedQueue).toBeVisible();
      await expect(
        returnedQueue.locator('[data-ax-view-nav] a[aria-current="page"]')
      ).toHaveText(/^All subscriptions \(\d+\)$/);
      await expect(returnedQueue.locator('input[name="q"]')).toHaveValue(ORDINARY_EMAIL);
      await expect(returnedQueue.locator('input[name="customer_id"]')).toHaveValue(CUSTOMER_ID);
      const returnedRows = returnedQueue.locator("table tbody tr[data-row-id]:visible");
      await expect(returnedRows).toHaveCount(1);
      await expect(returnedRows.first()).toHaveAttribute("data-row-id", SUBSCRIPTION_ID);
      await expect(returnedRows.first()).toContainText("Riverside Dental");

      regions["returned-queue"] = {
        selector: '#psb-story-live [data-catalog-entry="screen.subscription.collection"][data-catalog-state="all"]',
        text: (await returnedQueue.innerText()).replace(/\s+/g, " ").trim(),
      };
      if (captureDirectory) {
        await returnedQueue.scrollIntoViewIfNeeded();
        await returnedQueue.screenshot({
          path: path.join(captureDirectory, "returned-queue.png"),
          animations: "disabled",
        });
      }
    }

    if (captureDirectory) {
      const sourceDigests = {};
      for (const file of JOURNEY_SOURCE_FILES) {
        const content = await readFile(path.join(PROJECT_ROOT, file));
        sourceDigests[file] = createHash("sha256").update(content).digest("hex");
      }
      const manifest = {
        label: captureMode === "baseline" ? "Before: Riverside customer-to-subscription journey" : `After: ${captureMode}`,
        route: FLOW_ROUTE,
        scenario: "Customer to subscription investigation / journey",
        fixture: "admin-catalog-storybook; Riverside Dental ordinary customer and linked past-due Stripe subscription",
        identity: {
          customerId: CUSTOMER_ID,
          customerEmail: ORDINARY_EMAIL,
          subscriptionId: SUBSCRIPTION_ID,
          subscriptionProcessorId: SUBSCRIPTION_PROCESSOR_ID,
          organization: CUSTOMER_ORG,
        },
        viewport: { width: 1440, height: 1000, deviceScaleFactor: 1 },
        theme: "light",
        browserZoom: "100%",
        sourceRevision: process.env.GIT_COMMIT || "working tree",
        sourceDigests,
        observed,
        regions,
      };
      await writeFile(path.join(captureDirectory, "manifest.json"), `${JSON.stringify(manifest, null, 2)}\n`);
    }

    recordLaneEvidence(testInfo, health, startedAt, "Storybook journey");
  });

  test("257.11 F10 queue", async ({ page, request }, testInfo) => {
    test.setTimeout(120_000);
    const startedAt = performance.now();
    const health = await assertOwnedLaneIdentity(request, testInfo);
    const captureMode = process.env.PHASE25711_F10_CAPTURE_MODE || "";

    expect(["", "baseline", "final"]).toContain(captureMode);
    await reset(request);
    const fixture = await seed(request, "customer-investigation");
    const org = fixture.organization.slug;
    const route = `/billing/subscriptions?org=${encodeURIComponent(org)}&view=all&status=active&q=Northstar%20Research`;

    await page.setViewportSize({ width: 1280, height: 900 });
    await page.addInitScript(() => {
      window.__phase25711PriceClipboardWrites = [];
      Object.defineProperty(navigator, "clipboard", {
        configurable: true,
        value: {
          writeText(value) {
            window.__phase25711PriceClipboardWrites.push(value);
            return Promise.resolve();
          },
        },
      });
    });
    await page.goto(
      `/__e2e__/login?to=${encodeURIComponent(route)}&scenario=customer-investigation`
    );
    await page.waitForFunction(() => Boolean(window.liveSocket?.main?.isConnected?.()));
    await expect(page.locator('.ax-shell[data-admin-profile="accrue"]')).toHaveCount(1);
    await expect(page.locator(".ax-active-org-name")).toHaveText("Northstar Research");
    await page.getByRole("radio", { name: "Light" }).click();
    await expect(page.locator("html")).toHaveAttribute("data-theme", "light");

    const row = page.locator(
      `[data-ax-list="subscriptions"] [data-row-id="${fixture.subscription_id}"]:visible`
    );
    await expect(row).toHaveCount(1);
    await expect(row).toContainText("Northstar Research");

    if (captureMode) {
      await captureF10Queue(page, testInfo, fixture, route, captureMode, row);
      await page.setViewportSize({ width: 1280, height: 900 });
      await expect(row).toBeVisible();
    }

    const planCell = row.locator("td").nth(2);
    await expect(planCell).toContainText("Amount unavailable");
    await expect(planCell).toContainText("Plan name unavailable");
    const priceId = planCell.getByRole("button", { name: "Copy Price ID" });
    await expect(priceId).toHaveAttribute("data-clipboard-label", "Price ID");
    await expect(priceId).toHaveAttribute("data-clipboard-text", "price_cadence_basic");
    await expect(planCell).toContainText("Price ID");

    const subscriptionLink = row.getByRole("link", {
      name: "Subscription details for Northstar Research",
    });
    const subscriptionUrl = new URL(await subscriptionLink.getAttribute("href"), page.url());
    expect(subscriptionUrl.pathname).toBe(`/billing/subscriptions/${fixture.subscription_id}`);
    expect(subscriptionUrl.searchParams.get("org")).toBe(org);
    const customerLink = row.getByRole("link", { name: "Customer details for Northstar Research" });
    const customerUrl = new URL(await customerLink.getAttribute("href"), page.url());
    expect(customerUrl.pathname).toBe(`/billing/customers/${fixture.customer_id}`);
    expect(customerUrl.searchParams.get("org")).toBe(org);
    expect(customerUrl.pathname).not.toBe(subscriptionUrl.pathname);

    const routeBeforeCopy = page.url();
    await priceId.focus();
    await page.keyboard.press("Enter");
    await expect.poll(() => page.evaluate(() => window.__phase25711PriceClipboardWrites)).toEqual([
      "price_cadence_basic",
    ]);
    await expect(page.locator('[data-ax-toast][role="status"]')).toContainText(
      "Copied Price ID to clipboard"
    );
    await expect(priceId).toBeFocused();
    expect(page.url()).toBe(routeBeforeCopy);

    recordLaneEvidence(testInfo, health, startedAt, "F10 Northstar plan reference");
  });

});

async function captureF10Queue(page, testInfo, fixture, route, captureMode, row) {
  const outputDirectory = path.join(F10_CAPTURE_ROOT, captureMode);
  await mkdir(outputDirectory, { recursive: true });
  const sourceDigests = {};
  for (const file of F10_SOURCE_FILES) {
    const content = await readFile(path.join(PROJECT_ROOT, file));
    sourceDigests[file] = createHash("sha256").update(content).digest("hex");
  }

  const captures = [];
  for (const width of [1280, 320]) {
    await page.setViewportSize({ width, height: 900 });
    await expect(page.locator("html")).toHaveAttribute("data-theme", "light");
    await expect(page.locator('.ax-shell[data-admin-profile="accrue"]')).toHaveCount(1);
    await expect(row).toBeVisible();
    await row.scrollIntoViewIfNeeded();
    await page.evaluate(() => document.fonts.ready);

    const fileName = `F10-subscription-${width}x900-light.png`;
    const filePath = path.join(outputDirectory, fileName);
    try {
      await readFile(filePath);
      throw new Error(`Refusing to overwrite immutable capture ${filePath}`);
    } catch (error) {
      if (error.code !== "ENOENT") throw error;
    }
    await page.screenshot({ path: filePath, animations: "disabled" });
    captures.push({
      finding: "F10",
      side: captureMode === "baseline" ? "before" : "after",
      path: path.relative(PROJECT_ROOT, filePath),
      sha256: createHash("sha256").update(await readFile(filePath)).digest("hex"),
      route,
      scenario: "customer-investigation / Northstar Research active subscription in its organization",
      fixture_customer_id: String(fixture.customer_id),
      fixture_subscription_id: String(fixture.subscription_id),
      visible_row_text: (await row.innerText()).replace(/\s+/g, " ").trim(),
      scroll_y: await page.evaluate(() => Math.round(window.scrollY)),
      viewport: { width, height: 900 },
      device_pixel_ratio: await page.evaluate(() => window.devicePixelRatio),
      theme: "light",
      zoom: 1,
      brand_profile: "accrue",
      captured_from_test_output: path.relative(PROJECT_ROOT, testInfo.outputDir),
    });
  }

  const manifest = {
    phase: "257.11-03",
    label: captureMode === "baseline" ? "Before: F10 subscription row" : "After: F10 subscription row",
    source_revision: execFileSync("git", ["rev-parse", "HEAD"], {
      cwd: PROJECT_ROOT,
      encoding: "utf8",
    }).trim(),
    source_sha256: sourceDigests,
    route,
    scenario: "Northstar Research customer and active subscription under its authorized organization",
    fixture: {
      customer_id: String(fixture.customer_id),
      subscription_id: String(fixture.subscription_id),
      organization: fixture.organization,
    },
    viewport_set: [1280, 320].map((width) => ({ width, height: 900 })),
    theme: "light",
    zoom: 1,
    captures,
  };
  const manifestPath = path.join(outputDirectory, "manifest.json");
  try {
    await readFile(manifestPath);
    throw new Error(`Refusing to overwrite immutable manifest ${manifestPath}`);
  } catch (error) {
    if (error.code !== "ENOENT") throw error;
  }
  await writeFile(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`);
}

async function assertOwnedLaneIdentity(request, testInfo) {
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  const baseURL = testInfo.project.use.baseURL;
  expect(baseURL, "the Playwright project must provide its owned loopback base URL").toBeTruthy();
  const url = new URL(baseURL);
  expect(url.protocol).toBe("http:");
  expect(["127.0.0.1", "localhost", "::1"]).toContain(url.hostname);

  const expectedPort = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(expectedPort) && expectedPort > 0).toBe(true);
  expect(expectedPort, "refusing the owner's persistent Admin port").not.toBe(42179);
  expect(Number(url.port)).toBe(expectedPort);

  const expectedPartition = process.env.PHASE252_E2E_PARTITION;
  const expectedDatabase = process.env.PHASE252_E2E_DATABASE;
  const expectedAddress = process.env.PHASE252_E2E_ADDRESS;
  const expectedRole = process.env.PHASE252_E2E_ROLE;
  const launcherParentPid = Number(process.env.PHASE252_E2E_PARENT_PID);
  expect(expectedPartition).toMatch(/^\d{8,16}$/);
  expect(expectedDatabase).toBe(`accrue_admin_test${expectedPartition}`);
  expect(expectedRole).toBe("postgres");
  expect(isLoopback(expectedAddress), "the launcher database identity must be loopback").toBe(true);
  expect(isLoopback(process.env.PHASE252_E2E_PGHOST), "the launcher PostgreSQL host must be loopback").toBe(true);
  expect(Number.isInteger(launcherParentPid) && launcherParentPid > 0).toBe(true);

  // No health request, reset, or seed occurs until the route and port checks above pass.
  const response = await request.get("/__e2e__/health");
  expect(response.ok(), "the isolated E2E health route should respond successfully").toBe(true);
  const health = await response.json();
  expect(health).toMatchObject({
    ok: true,
    ready: true,
    nonce: process.env.PHASE252_E2E_NONCE,
    database: expectedDatabase,
    role: expectedRole,
    address: expectedAddress,
    port: expectedPort,
    partition: expectedPartition,
  });

  const serverPid = Number(health.pid);
  expect(Number.isInteger(serverPid) && serverPid > 0, "health must identify the running app process").toBe(true);
  expect(serverPid).not.toBe(launcherParentPid);
  expect(() => process.kill(serverPid, 0), "health PID must belong to a live local process").not.toThrow();
  expect(() => process.kill(launcherParentPid, 0), "the phase252_lab launcher must still own this run").not.toThrow();

  const confirmed = await (await request.get("/__e2e__/health")).json();
  expect(Number(confirmed.pid), "the launcher PID identity must remain stable").toBe(serverPid);
  expect(confirmed.nonce).toBe(health.nonce);
  return health;
}

async function openCatalogState(page, route, state) {
  await login(page, route);
  const storyRoot = page.locator("#psb-story-live");
  const marker = storyRoot.locator(
    `[data-catalog-entry="screen.customer.collection"][data-catalog-state="${state}"]`
  );
  await expect(marker).toBeVisible();
  await assertStorybookAssetsLoaded(page, page.url());

  const previewShell = storyRoot.locator(
    '.psb-sandbox.accrue-admin .ax-shell[data-admin-profile="accrue"]'
  );
  await expect(previewShell).toBeVisible();
  await page.evaluate(async () => {
    await document.fonts.ready;
  });
  return marker;
}

function recordLaneEvidence(testInfo, health, startedAt, scenario) {
  const elapsedMs = Math.round(performance.now() - startedAt);
  testInfo.annotations.push({
    type: "phase25711-source",
    description: `${scenario}; lane=admin-test; database=${health.database}; role=${health.role}; address=${health.address}; port=${health.port}; partition=${health.partition}; pid=${health.pid}; elapsed_ms=${elapsedMs}`,
  });
}

function isLoopback(address) {
  return address === "localhost" || address === "::1" || /^127(?:\.\d{1,3}){3}$/.test(address || "");
}
