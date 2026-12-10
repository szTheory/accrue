// @ts-check
const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");
const { test, expect } = require("./support/test.js");
const { readFixture, login, waitForLiveView } = require("./support/fixture.js");
const AxeBuilder = require("@axe-core/playwright").default;

const orgQuery = (fixture) => `org=${encodeURIComponent(fixture.admin_org_alpha_slug)}`;
const repoRoot = path.resolve(__dirname, "../../..");

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

function assertAssetHashMatches(actualHash, expectedHash, label) {
  if (actualHash !== expectedHash) {
    throw new Error(`${label} differs from the package build`);
  }
}

async function assertCurrentAdminAssets(page, testInfo) {
  const cssHref = await page.locator('link[rel="stylesheet"][href*="/admin/assets/css-"]').getAttribute("href");
  const jsHref = await page.locator('script[src*="/admin/assets/js-"]').getAttribute("src");
  expect(cssHref).toMatch(/\/admin\/assets\/css-[a-f0-9]{32}$/);
  expect(jsHref).toMatch(/\/admin\/assets\/js-[a-f0-9]{32}$/);

  const responseWaiters = new Map();
  for (const href of [cssHref, jsHref]) {
    const pathname = new URL(href, page.url()).pathname;
    responseWaiters.set(pathname, page.waitForResponse((response) => new URL(response.url()).pathname === pathname));
  }
  await page.reload({ waitUntil: "domcontentloaded" });
  await waitForLiveView(page);
  const browserResponses = new Map();
  for (const [pathname, responsePromise] of responseWaiters) {
    const response = await responsePromise;
    expect(response.status(), `browser response status for ${pathname}`).toBe(200);
    browserResponses.set(pathname, await response.body());
  }

  const rows = [];
  for (const [href, packagePath] of [
    [cssHref, "accrue_admin/priv/static/accrue_admin.css"],
    [jsHref, "accrue_admin/priv/static/accrue_admin.js"],
  ]) {
    const packageBytes = fs.readFileSync(path.join(repoRoot, packagePath));
    const compiledPath = path.join(
      process.env.MIX_BUILD_PATH || path.join(repoRoot, "examples/accrue_host/_build/test"),
      "lib/accrue_admin/priv",
      packagePath.replace("accrue_admin/priv/", "")
    );
    const compiledBytes = fs.readFileSync(compiledPath);
    const response = await page.request.get(href);
    expect(response.status(), `served asset status for ${href}`).toBe(200);
    const servedBytes = await response.body();
    const servedPath = new URL(href, page.url()).pathname;
    const browserBytes = browserResponses.get(servedPath);
    expect(browserBytes, `browser requested current asset ${servedPath}`).toBeTruthy();
    expect(sha256(packageBytes), `compiled host matches package build: ${packagePath}`).toBe(sha256(compiledBytes));
    expect(sha256(servedBytes), `HTTP response matches package build: ${packagePath}`).toBe(sha256(packageBytes));
    assertAssetHashMatches(sha256(browserBytes), sha256(packageBytes), `browser response for ${servedPath}`);
    rows.push({
      url: new URL(href, page.url()).href,
      path: servedPath,
      package: { sha256: sha256(packageBytes), bytes: packageBytes.length },
      hostCompiled: { sha256: sha256(compiledBytes), bytes: compiledBytes.length },
      httpServed: { sha256: sha256(servedBytes), bytes: servedBytes.length },
      browserRequested: { sha256: sha256(browserBytes), bytes: browserBytes.length },
    });
  }

  const packageCssHash = rows[0].package.sha256;
  await page.route("**/admin/assets/css-*", async (route) => {
    const response = await route.fetch();
    const altered = Buffer.from(await response.body());
    altered[0] ^= 0xff;
    await route.fulfill({ response, body: altered });
  });
  const staleResponseHash = await page.evaluate(async (href) => {
    const response = await fetch(`${href}?phase243-stale-control=1`, { cache: "no-store" });
    const bytes = await response.arrayBuffer();
    const digest = await crypto.subtle.digest("SHA-256", bytes);
    return Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
  }, cssHref);
  expect(staleResponseHash).not.toBe(packageCssHash);
  expect(() => assertAssetHashMatches(staleResponseHash, packageCssHash, "stale CSS response"))
    .toThrow("stale CSS response differs from the package build");
  await page.unroute("**/admin/assets/css-*");
  const restoredResponseHash = await page.evaluate(async (href) => {
    const response = await fetch(href, { cache: "no-store" });
    const bytes = await response.arrayBuffer();
    const digest = await crypto.subtle.digest("SHA-256", bytes);
    return Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
  }, cssHref);
  assertAssetHashMatches(restoredResponseHash, packageCssHash, "restored CSS response");

  const evidence = {
    checkoutHead: require("node:child_process").execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim(),
    ownerSpecSha256: sha256(fs.readFileSync(__filename)),
    fixture: "disposable HOST-BROWSER-VERIFY01 fixture",
    assets: rows,
    staleResponseControl: {
      sha256: staleResponseHash,
      rejectedByPackageIdentityAssertion: true,
      restoredHttpSha256: restoredResponseHash,
    },
  };
  console.log(`[phase243-asset-evidence] ${JSON.stringify(evidence)}`);
  await testInfo.attach("phase243-served-asset-provenance.json", {
    body: Buffer.from(JSON.stringify(evidence, null, 2)),
    contentType: "application/json",
  });
}

async function assertCorrectedInvoiceActionSpacing(page, fixture) {
  await page.goto(`/admin/invoices/${fixture.invoice_id}?${orgQuery(fixture)}`, { waitUntil: "domcontentloaded" });
  await waitForLiveView(page);
  const actionBand = page.locator(".ax-summary-actions");
  await expect(actionBand).toBeVisible();
  const spacing = await actionBand.evaluate((element) => ({
    gap: getComputedStyle(element).gap,
    token: getComputedStyle(document.documentElement).getPropertyValue("--ax-space-xs").trim()
  }));
  expect(spacing).toEqual({ gap: "4px", token: "0.25rem" });
}

async function openAdmin(page, fixture, sandboxId, path) {
  await login(page, fixture, fixture.admin_email, sandboxId);
  await page.goto(`/app/billing`);
  await waitForLiveView(page);
  await page.locator(`button[data-organization-slug="${fixture.admin_org_alpha_slug}"]`).click();
  await waitForLiveView(page);
  await page.goto(path, { waitUntil: "domcontentloaded" });
  await waitForLiveView(page);
}

async function expectNoDocumentOverflow(page) {
  const { width, scrollWidth } = await page.evaluate(() => ({
    width: document.documentElement.clientWidth,
    scrollWidth: document.documentElement.scrollWidth
  }));
  expect(scrollWidth, `document overflows at ${width}px`).toBeLessThanOrEqual(width);
}

async function expectNoAxeViolations(page) {
  const results = await new AxeBuilder({ page }).analyze();
  expect(results.violations, JSON.stringify(results.violations, null, 2)).toEqual([]);
}

test("Phase 238 seeded evidence and billing projections stay scoped and inspection-only", async ({ page, sandboxId }, testInfo) => {
  const fixture = readFixture();
  const owner = orgQuery(fixture);

  await openAdmin(page, fixture, sandboxId, `/admin/webhooks?status=dead&livemode=false&${owner}`);
  await assertCurrentAdminAssets(page, testInfo);
  await assertCorrectedInvoiceActionSpacing(page, fixture);
  await page.goto(`/admin/webhooks?status=dead&livemode=false&${owner}`);
  await waitForLiveView(page);
  const firstRow = page.locator(`input[data-role="toggle-row"][data-row-id="${fixture.webhook_id}"]:visible`).first();
  const secondRow = page.locator(`input[data-role="toggle-row"][data-row-id="${fixture.second_webhook_id}"]:visible`).first();
  await expect(firstRow).toBeVisible();
  await expect(secondRow).toBeVisible();
  await expect(page.locator(`a[href^="/admin/webhooks/${fixture.webhook_id}"]:visible`).first()).toBeVisible();

  await page.goto(`/admin/webhooks?status=dead&livemode=false&type=does-not-match&${owner}`);
  await waitForLiveView(page);
  await expect(page.getByText(/No webhook deliveries match these filters/)).toBeVisible();
  await expect(page.getByRole("link", { name: /reset filters/i }).first()).toBeVisible();

  await page.goto(`/admin/webhooks/${fixture.webhook_id}?${owner}`);
  await waitForLiveView(page);
  await expect(page.locator('[data-role="webhook-page-header"] h1').getByText("Invoice payment failed", { exact: true })).toBeVisible();
  // The payload is an always-rendered JSON viewer with Tree/Raw tabs (no longer a lazy disclosure).
  const payload = page.locator("#webhook-payload");
  await expect(payload).toBeVisible();
  const rawTab = payload.getByRole("tab", { name: "Raw" });
  await rawTab.focus();
  await expect(rawTab).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(rawTab).toHaveAttribute("aria-selected", "true");
  await expect(payload).toContainText("evt_host_browser_replay");
  await expectNoAxeViolations(page);
  // Delivery activity is an always-rendered section whose audit event rows disclose their details.
  await expect(page.getByRole("heading", { name: "Webhook activity", level: 2 })).toBeVisible();
  const auditSummary = page.locator("details > summary", { hasText: /^Audit event details$/ }).first();
  await expect(auditSummary).toBeVisible();
  await auditSummary.click();
  await expect(auditSummary.locator("xpath=..")).toHaveJSProperty("open", true);

  await page.goto(`/admin/webhooks?status=dead&livemode=false&${owner}`);
  await waitForLiveView(page);
  const toolbar = page.locator("[data-role='bulk-action']");
  await expect(toolbar).toHaveCount(0);
  await firstRow.check();
  await expect(toolbar).toBeEnabled();
  await toolbar.focus();
  await expect(toolbar).toBeFocused();
  await page.keyboard.press("Enter");
  const singular = page.locator("[data-role='bulk-replay-confirm']");
  await expect(singular).toContainText("Replay 1 selected delivery?");
  await expect(singular).toContainText("Only deliveries still eligible when confirmed will be queued");
  await expect(singular).toContainText("Queue acceptance does not mean processing is complete");
  await expect(singular.locator("[data-role='bulk-replay-reviewed-deliveries']")).toContainText(fixture.webhook_id);
  const confirmSelected = singular.locator("[data-role='confirm-retry-selected']");
  await expect(confirmSelected).toBeFocused();
  const keepDeliveries = singular.getByRole("button", { name: "Keep deliveries" });
  await page.keyboard.press("Tab");
  await expect(keepDeliveries).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(singular).toBeHidden();
  await expect(toolbar).toBeFocused();

  await firstRow.check();
  await secondRow.check();
  await toolbar.focus();
  await page.keyboard.press("Enter");
  const confirmation = page.locator("[data-role='bulk-replay-confirm']");
  await expect(confirmation).toContainText("Replay 2 selected deliveries?");
  const reviewedDeliveries = confirmation.locator("[data-role='bulk-replay-reviewed-deliveries']");
  await expect(reviewedDeliveries).toContainText(fixture.webhook_id);
  await expect(reviewedDeliveries).toContainText(fixture.second_webhook_id);
  const queueEligible = confirmation.getByRole("button", { name: "Queue eligible deliveries" });
  await queueEligible.focus();
  await page.keyboard.press("Enter");
  const stepUp = page.getByRole("dialog", { name: "Step-up required" });
  await expect(stepUp).toBeVisible();
  const stepUpCode = stepUp.getByRole("textbox", { name: "Verification code" });
  const stepUpCancel = stepUp.getByRole("button", { name: "Cancel" });
  const stepUpSubmit = stepUp.getByRole("button", { name: "Verify identity" });
  await expect(stepUpCode).toBeFocused();
  await page.keyboard.press("Tab");
  await expect(stepUpCancel).toBeFocused();
  await page.keyboard.press("Tab");
  await expect(stepUpSubmit).toBeFocused();
  await page.keyboard.press("Tab");
  await expect(stepUpCode).toBeFocused();
  await expectNoAxeViolations(page);
  await expect(stepUpCode).toBeEnabled();
  await stepUpCode.fill("000000");
  await page.keyboard.press("Enter");
  await expect(stepUp).toBeVisible();
  await expect(stepUp).toContainText(/incorrect|invalid|try again/i);
  await expect(stepUpCode).toBeFocused();
  await expectNoAxeViolations(page);
  await expect(page.locator("[role='status']").filter({ hasText: /queued/i })).toHaveCount(0);
  await page.keyboard.press("Escape");
  await expect(stepUp).toBeHidden();
  await expect(page.locator("#main-content")).toBeFocused();

  await toolbar.focus();
  await page.keyboard.press("Enter");
  await expect(confirmation).toBeVisible();
  await queueEligible.focus();
  await page.keyboard.press("Enter");
  await expect(stepUp).toBeVisible();
  await expect(stepUpCode).toBeFocused();
  await stepUpCode.fill("123456");
  await page.keyboard.press("Enter");
  await expect(stepUp).toBeHidden();
  await expect(page.locator("#main-content")).toBeFocused();
  await expect(page.locator("[role='status'], [role='alert']").filter({ hasText: /Queued 2 deliveries/i })).toBeVisible();
  await expect(page.locator("body")).not.toContainText(/processed successfully/i);
  await testInfo.attach("phase238-replay-queued.png", { body: await page.screenshot({ fullPage: true }), contentType: "image/png" });

  await page.goto(`/admin/events?${owner}&q=invoice.payment_failed`);
  await waitForLiveView(page);
  await expect(page.getByRole("heading", { name: "Audit Events", level: 1 })).toBeVisible();
  await expect(page.getByText("Invoice payment failed", { exact: false }).first()).toBeVisible();
  const eventLink = page.locator('a[href^="/admin/events/"]').first();
  await expect(eventLink).toBeVisible();
  await eventLink.click();
  await waitForLiveView(page);
  await expect(
    page.getByRole("link", { name: new RegExp(`^Source webhook ${fixture.webhook_id}`) })
  ).toBeVisible();
  await page.goto(`/admin/events?${owner}&q=does-not-match-phase238`);
  await waitForLiveView(page);
  await expect(page.getByText("No billing events found for these filters.", { exact: true })).toBeVisible();

  await page.goto(`/admin/coupons?${owner}`);
  await waitForLiveView(page);
  const couponLink = page.locator(`a[href^="/admin/coupons/${fixture.coupon_id}"]`).first();
  await expect(couponLink).toBeVisible();
  await expect(couponLink).toContainText("Phase 238 Global Coupon");
  await expect(page.getByRole("button", { name: /create|edit coupon/i })).toHaveCount(0);
  await couponLink.click();
  await waitForLiveView(page);
  await expect(page.getByRole("heading", { name: /Phase 238 Global Coupon/i })).toBeVisible();
  await expect(page.locator(`a[href^="/admin/promotion-codes/${fixture.promotion_code_id}"]`)).toBeVisible();

  await page.goto(`/admin/promotion-codes?${owner}`);
  await waitForLiveView(page);
  const codeLink = page.locator(`a[href^="/admin/promotion-codes/${fixture.promotion_code_id}"]`).first();
  await expect(codeLink).toContainText("HOST238GLOBAL");
  await codeLink.click();
  await waitForLiveView(page);
  await expect(page.getByRole("heading", { name: /HOST238GLOBAL/i })).toBeVisible();
  await expect(page.locator(`a[href^="/admin/coupons/${fixture.coupon_id}"]`).first()).toBeVisible();
  await expect(page.getByRole("button", { name: /create|edit promotion code/i })).toHaveCount(0);

  await page.goto(`/admin/connect?${owner}`);
  await waitForLiveView(page);
  const accountLink = page.locator(`a[href^="/admin/connect/${fixture.connect_no_snapshot_id}"]`).first();
  await expect(accountLink).toBeVisible();
  // The account link carries the owner's email; the Stripe account id is the row's secondary line.
  await expect(
    page
      .locator("tr, article")
      .filter({ has: page.locator(`a[href^="/admin/connect/${fixture.connect_no_snapshot_id}"]`) })
      .first()
  ).toContainText("acct_host_browser_no_snapshot");
  await accountLink.click();
  await waitForLiveView(page);
  await expect(page.getByText("Unavailable", { exact: true }).first()).toBeVisible();
  await expect(page.getByText("Local platform fee override", { exact: true }).first()).toBeVisible();

  const editOverride = page.getByRole("button", {
    name: `Change platform fee override for acct_host_browser_no_snapshot`
  });
  await editOverride.focus();
  await page.keyboard.press("Enter");
  const overrideDrawer = page.locator("#connect-platform-fee-drawer");
  await expect(overrideDrawer).toBeVisible();
  const drawerClose = overrideDrawer.getByRole("button", { name: "Close" });
  const drawerBody = overrideDrawer.locator(".ax-detail-drawer-body");
  const percent = overrideDrawer.locator('input[name="override[percent]"]');
  await expect(drawerClose).toBeFocused();
  await page.keyboard.press("Tab");
  await expect(drawerBody).toBeFocused();
  await page.keyboard.press("Tab");
  await expect(percent).toBeFocused();
  await percent.fill("2.5");
  const saveOverride = overrideDrawer.getByRole("button", { name: "Save platform fee override" });
  await saveOverride.focus();
  await page.keyboard.press("Enter");
  await expect(stepUp).toBeVisible();
  await expect(stepUpCode).toBeFocused();
  await page.keyboard.press("Escape");
  await expect(stepUp).toBeHidden();
  await expect(saveOverride).toBeFocused();
  await page.keyboard.press("Escape");
  await expect(overrideDrawer).toBeHidden();
  await expect(editOverride).toBeFocused();
});

test("Phase 238 admin evidence remains keyboard reachable, themed, and contained at narrow widths", async ({ page, sandboxId }) => {
  test.skip(Boolean(process.env.ACCRUE_HOST_ADMIN_THEME), "The host locks the Admin theme in this lane");
  const fixture = readFixture();
  await openAdmin(page, fixture, sandboxId, `/admin/webhooks?status=dead&livemode=false&${orgQuery(fixture)}`);

  const filter = page.getByRole("combobox", { name: "Status" });
  await filter.focus();
  await expect(filter).toBeFocused();
  await expect(page.locator("[data-role='bulk-action']")).toHaveCount(0);
  await expect(page.locator("article").filter({ hasText: "evt_host_browser_replay" }).first()).toContainText("Retries exhausted");

  // The theme picker labels the `system` preference "Auto".
  const themeLabels = { light: "Light", dark: "Dark", system: "Auto" };
  for (const theme of ["light", "dark", "system"]) {
    await page.getByRole("radio", { name: themeLabels[theme], exact: true }).check();
    await waitForLiveView(page);
    await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
    // The mobile selection bar is only rendered in the card layout; at this desktop width the table's
    // row-selection controls are the visible selection affordance.
    await expect(page.locator("input[data-role='toggle-row']:visible").first()).toBeVisible();
  }
  await page.emulateMedia({ colorScheme: "dark" });
  await page.getByRole("radio", { name: themeLabels.system, exact: true }).check();
  await waitForLiveView(page);
  await expect(page.locator("html")).toHaveAttribute("data-theme", "system");

  await page.setViewportSize({ width: 640, height: 800 });
  await page.locator("html").evaluate((element) => { element.style.zoom = "2"; });
  await expectNoDocumentOverflow(page);
  await expect(filter).toBeVisible();
  await page.locator("html").evaluate((element) => { element.style.zoom = ""; });
  await page.setViewportSize({ width: 320, height: 800 });
  await expectNoDocumentOverflow(page);
  await expect(filter).toBeVisible();
  const firstIdentity = page.locator(`a[href^="/admin/webhooks/${fixture.webhook_id}"]`).first();
  const original = await firstIdentity.textContent();
  try {
    await firstIdentity.evaluate((node) => { node.textContent = `evt-${"X".repeat(120)}`; });
    const sizes = await firstIdentity.evaluate((node) => ({ client: node.clientWidth, scroll: node.scrollWidth }));
    expect(sizes.scroll).toBeLessThanOrEqual(sizes.client);
    await expectNoDocumentOverflow(page);
  } finally {
    await firstIdentity.evaluate((node, value) => { node.textContent = value || ""; }, original);
  }
});

if (process.env.ACCRUE_HOST_ADMIN_THEME) {
  test("Phase 238 host-forced Admin theme overrides preferences and keeps states usable", async ({ page, sandboxId }) => {
    const fixture = readFixture();
    const origin = `http://127.0.0.1:${process.env.ACCRUE_HOST_BROWSER_PORT || "4101"}`;
    await page.context().addCookies([{ name: "accrue_theme", value: "light", url: origin }]);
    await page.addInitScript(() => window.localStorage.setItem("accrue_theme", "light"));
    await openAdmin(page, fixture, sandboxId, `/admin/webhooks?status=dead&livemode=false&${orgQuery(fixture)}`);

    await expect(page.locator("html")).toHaveAttribute("data-theme", process.env.ACCRUE_HOST_ADMIN_THEME);
    await expect.poll(() => page.evaluate(() => window.localStorage.getItem("accrue_theme"))).toBe("light");
    await expect.poll(() => page.evaluate(() => getComputedStyle(document.documentElement).colorScheme))
      .toBe(process.env.ACCRUE_HOST_ADMIN_THEME);
    await expect(page.locator("[data-role='admin-theme-forced']")).toHaveText(
      `${process.env.ACCRUE_HOST_ADMIN_THEME[0].toUpperCase()}${process.env.ACCRUE_HOST_ADMIN_THEME.slice(1)} theme set by host`
    );
    await expect(page.getByRole("radiogroup", { name: "Color theme" })).toHaveCount(0);
    await expect(page.locator("article").filter({ hasText: "evt_host_browser_replay" }).first()).toContainText("Retries exhausted");
    await expect(page.getByRole("combobox", { name: "Status" })).toBeEnabled();
    await expectNoAxeViolations(page);
  });
}
