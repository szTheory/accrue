const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed, login } = require("./support/admin-visual-helpers");
const { setSettledThemeForScan } = require("./phase200-storybook-helpers.js");

const repoRoot = path.resolve(__dirname, "../..");
const phaseEvidenceDir = path.resolve(
  repoRoot,
  ".planning/phases/257.9-connected-account-readiness-and-attention/evidence"
);
const captureStage = process.env.ACCRUE_PHASE2579_CAPTURE_STAGE;
const reviewEnabled = process.env.ACCRUE_PHASE2579_REVIEW === "1";
const connectedAccountId = "00000000-0000-0000-0000-000000002586";
const stripeAccountId = "acct_1Qr7Lm4Nv8Kp2Tx6";
const accountEmail = "payouts@harbor-market.example";
const filteredRoute = `/billing/connect?q=${encodeURIComponent(stripeAccountId)}&view=all`;
const scenario = "admin-catalog-storybook Harbor Market connected account / global Admin scope / light";
const sourcePaths = [
  "accrue_admin/e2e/admin-connect-readiness-phase2579.spec.js",
  "accrue_admin/e2e/support/admin-visual-helpers.js",
  "accrue_admin/e2e/phase200-storybook-helpers.js",
  "accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex",
  "accrue_admin/lib/accrue_admin/live/connect_account_live.ex",
  "accrue_admin/lib/accrue_admin/copy/connect.ex",
  "accrue_admin/lib/accrue_admin/queries/connect_accounts.ex",
  "accrue_admin/lib/accrue_admin/scoped_path.ex",
  "accrue_admin/lib/accrue_admin/owner_scope.ex",
  "accrue_admin/lib/accrue_admin/components/app_shell.ex",
  "accrue_admin/lib/accrue_admin/components/data_table.ex",
  "accrue_admin/lib/accrue_admin/components/page_header.ex",
  "accrue_admin/assets/css/app.css",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/priv/static/accrue_admin.css",
  "accrue_admin/priv/static/storybook.css",
  "accrue_admin/test/support/admin_catalog_test_fixtures.ex",
  "accrue_admin/storybook/_support/admin_catalog_connected_accounts_scenarios.ex"
];

test.skip(!reviewEnabled, "Opt in with ACCRUE_PHASE2579_REVIEW=1");
test.use({ trace: "off" });

function sha256File(filePath) {
  return crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");
}

function currentSourceHashes() {
  return Object.fromEntries(sourcePaths.map((relativePath) => [
    relativePath,
    sha256File(path.resolve(repoRoot, relativePath))
  ]));
}

function commitRevision() {
  return execFileSync("git", ["rev-parse", "HEAD"], {
    cwd: repoRoot,
    encoding: "utf8"
  }).trim();
}

function newRunSuffix() {
  return `${new Date().toISOString().replace(/[:.]/g, "-")}-${crypto.randomBytes(5).toString("hex")}`;
}

async function settledPilotContext(page, route) {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light" });
  await login(page, route);
  await expect(page.locator("#accrue-admin-shell").first()).toBeVisible();
  await expect(page.locator("#accrue-admin-shell").first()).toHaveAttribute("data-admin-profile", "accrue");
  await setSettledThemeForScan(page, "light");
  await page.locator('#accrue-admin-shell [data-theme-target="light"]').click();
  await expect(page.locator('#accrue-admin-shell [data-theme-target="light"]')).toHaveAttribute("aria-checked", "true");
  await expect(page.locator("html")).toHaveAttribute("data-theme", "light");
  await page.evaluate(async () => { await document.fonts.ready; });
}

async function resetScrollForCapture(page) {
  await page.evaluate(() => {
    if (document.activeElement instanceof HTMLElement) document.activeElement.blur();
    window.scrollTo(0, 0);
    for (const element of document.querySelectorAll("*")) element.scrollTop = 0;
  });
  await page.locator("h1").first().scrollIntoViewIfNeeded();
}

async function recordCapture(page, name, outputSuffix, captures) {
  await page.evaluate(async () => { await document.fonts.ready; });
  const imagePath = path.join(phaseEvidenceDir, `pilot-${captureStage}-${name}-${outputSuffix}.png`);
  fs.mkdirSync(phaseEvidenceDir, { recursive: true });
  await page.screenshot({ path: imagePath, fullPage: true, animations: "disabled" });
  const state = await page.evaluate(() => ({
    route: `${location.pathname}${location.search}`,
    viewport_css_px: { width: innerWidth, height: innerHeight },
    device_scale_factor: devicePixelRatio,
    visual_viewport_scale: window.visualViewport?.scale ?? null,
    theme: document.documentElement.dataset.theme || null,
    brand_profile: document.querySelector("#accrue-admin-shell")?.dataset.adminProfile || null,
    title_font: getComputedStyle(document.querySelector("h1") || document.body).fontFamily,
    shell_background: getComputedStyle(document.querySelector("#accrue-admin-shell") || document.body).backgroundColor
  }));
  expect(state.viewport_css_px).toEqual({ width: 1280, height: 900 });
  expect(state.device_scale_factor).toBe(1);
  expect(state.visual_viewport_scale).toBe(1);
  expect(state.theme).toBe("light");
  expect(state.brand_profile).toBe("accrue");
  captures.push({
    name,
    image: path.relative(repoRoot, imagePath),
    image_sha256: sha256File(imagePath),
    route: state.route,
    scenario,
    account: {
      local_record_id: connectedAccountId,
      stripe_account_id: stripeAccountId,
      email: accountEmail
    },
    host_scope: "Authorized global Admin session established by the existing __e2e__/login fixture; no organization URL parameter",
    viewport_css_px: state.viewport_css_px,
    device_scale_factor: state.device_scale_factor,
    theme: state.theme,
    zoom: state.visual_viewport_scale,
    brand_profile: state.brand_profile,
    settled_title_font: state.title_font,
    settled_shell_background: state.shell_background,
    source_revision: commitRevision(),
    source_sha256: currentSourceHashes()
  });
}

function appendReceipt(receipt) {
  fs.mkdirSync(phaseEvidenceDir, { recursive: true });
  const receiptPath = path.join(phaseEvidenceDir, `pilot-${captureStage}-${receipt.run_suffix}.json`);
  fs.writeFileSync(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, { flag: "wx" });
  return path.relative(repoRoot, receiptPath);
}

function expectSameFilteredCollection(urlValue) {
  const url = new URL(urlValue);
  expect(url.pathname).toBe("/billing/connect");
  expect(url.searchParams.get("q")).toBe(stripeAccountId);
  expect(url.searchParams.get("view")).toBe("all");
  expect(url.searchParams.has("org")).toBe(false);
}

test.describe("Phase 257.9 connected account mounted pilot", () => {
  test.describe.configure({ timeout: 120_000 });

  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.9 mounted pilot finds the exact account, cancels fee review, and returns to the same results", async ({ page, request }, testInfo) => {
    if (!new Set(["before", "after"]).has(captureStage)) {
      throw new Error("ACCRUE_PHASE2579_CAPTURE_STAGE must be before or after");
    }
    const launcherNonce = process.env.PHASE252_E2E_NONCE;
    if (!launcherNonce || !process.env.PLAYWRIGHT_OUTPUT_DIR?.includes(launcherNonce)) {
      throw new Error("Playwright output must be scoped to the phase252_lab launcher nonce");
    }
    if (!process.env.PLAYWRIGHT_OUTPUT_DIR.includes("tmp/phase2579/")) {
      throw new Error("Playwright output must use the nonce-scoped phase2579 directory");
    }
    const runSuffix = newRunSuffix();
    const startedAt = new Date().toISOString();
    const captures = [];
    await seed(request, "admin-catalog-storybook");

    if (captureStage === "before") {
      await settledPilotContext(page, filteredRoute);
    } else {
      await settledPilotContext(page, "/billing/connect");
      await expect(page).toHaveURL(/\/billing\/connect\?needs_attention=true(?:&|$)/);
      await page.getByRole("link", { name: "All accounts", exact: true }).click();
      await expect(page).toHaveURL(/\/billing\/connect\?view=all(?:&|$)/);
      const search = page.locator('input[name="q"]').first();
      await expect(search).toBeVisible();
      await search.fill(stripeAccountId);
      await search.press("Enter");
      await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe(stripeAccountId);
      expectSameFilteredCollection(page.url());
    }

    const collectionRow = page.locator(`tr[data-row-id="${connectedAccountId}"]`);
    await expect(collectionRow).toBeVisible();
    await expect(collectionRow).toContainText(stripeAccountId);
    await expect(collectionRow).toContainText(accountEmail);
    await expect(page).not.toHaveURL(/(?:^|[?&])org=/);
    const collectionUrl = new URL(page.url());
    const collectionRoute = `${collectionUrl.pathname}${collectionUrl.search}`;
    await resetScrollForCapture(page);
    await recordCapture(page, "collection", runSuffix, captures);

    const accountLink = collectionRow.locator("a.ax-link").first();
    const detailHref = await accountLink.getAttribute("href");
    expect(detailHref).toContain(connectedAccountId);
    const detailUrl = new URL(detailHref, page.url());
    const returnRoute = detailUrl.searchParams.get("return_to");
    expectSameFilteredCollection(new URL(returnRoute, page.url()).toString());
    await accountLink.click();
    await expect(page).toHaveURL(new RegExp(`/billing/connect/${connectedAccountId}`));
    const identity = page.locator('[data-role="connect-account-identity"]');
    await expect(identity).toBeVisible();
    await expect(identity).toContainText(stripeAccountId);
    await expect(page.locator(".ax-summary-card")).toContainText("Organization storybook-connected-accounts");
    await expect(page).not.toHaveURL(/(?:^|[?&])org=/);

    if (captureStage === "after") {
      await expect(page.locator(".ax-summary-list")).toContainText("Local owner reference");
      await expect(page.locator(".ax-summary-list")).toContainText("Local authorization");
      await expect(page.locator(".ax-summary-list")).toContainText("Last stored Stripe snapshot readiness");
    }
    await recordCapture(page, "detail", runSuffix, captures);

    if (captureStage === "after") {
      await page.locator('[data-ax-primary-action]').click();
      const feeDrawer = page.locator("#connect-platform-fee-drawer");
      const feeForm = feeDrawer.locator('form[data-ax-action-drawer-form][phx-submit="save_override"]');
      await expect(feeForm).toBeVisible();
      await feeForm.locator('input[name="override[preview_amount_minor]"]').fill("10000");
      await feeForm.locator('input[name="override[preview_currency]"]').fill("usd");
      await expect(feeForm).toContainText("Preview");
      await feeDrawer.getByRole("button", { name: "Close", exact: true }).click();
      await expect(feeDrawer).toHaveCount(0);
      const feePolicySection = page.locator('details[data-ax-drill-section="platform-fee-policy"]');
      await feePolicySection.locator("summary").click();
      await expect(feePolicySection).toContainText("1.5% percent");
      const breadcrumbReturn = page.locator('[aria-label="Breadcrumb"] a').first();
      const breadcrumbHref = await breadcrumbReturn.getAttribute("href");
      expectSameFilteredCollection(new URL(breadcrumbHref, page.url()).toString());
      await breadcrumbReturn.click();
      await expect.poll(() => page.url()).toMatch(/\/billing\/connect\?/);
      expectSameFilteredCollection(page.url());
      await expect(page.locator(`tr[data-row-id="${connectedAccountId}"]`)).toBeVisible();
      await page.goBack();
      await expect(page).toHaveURL(new RegExp(`/billing/connect/${connectedAccountId}`));
      await page.goForward();
      await expect.poll(() => page.url()).toMatch(/\/billing\/connect\?/);
      expectSameFilteredCollection(page.url());
      await expect(page.locator(`tr[data-row-id="${connectedAccountId}"]`)).toBeVisible();
    }

    const receiptPath = appendReceipt({
      phase: "257.9-01",
      stage: captureStage,
      test: testInfo.title,
      result: "passed",
      skipped: false,
      run_suffix: runSuffix,
      started_at: startedAt,
      finished_at: new Date().toISOString(),
      elapsed_ms: Date.now() - Date.parse(startedAt),
      browser: {
        project: testInfo.project.name,
        user_agent: await page.evaluate(() => navigator.userAgent),
        device_scale_factor: 1,
        visual_viewport_scale: 1,
        theme: "light",
        brand_profile: "accrue"
      },
      account: {
        local_record_id: connectedAccountId,
        stripe_account_id: stripeAccountId,
        email: accountEmail
      },
      host_scope: "Authorized global Admin scope resolved by the existing session; organization scope is not selected by URL or account owner metadata.",
      collection_route: collectionRoute,
      return_route: collectionRoute,
      assertions: captureStage === "after" ? [
        "All accounts lens selected from the Needs attention queue.",
        "Search is applied through the mounted filter control.",
        "The exact local record and Stripe account identifier are selected.",
        "The local owner reference, snapshot readiness, and local authorization are separately labeled.",
        "Fee review is opened and cancelled without save; the stored 1.5% override remains visible.",
        "The validated return restores the same route and result; browser Back/Forward traverses detail and the same filtered list.",
        "The host-resolved global scope remains unchanged; no organization parameter is introduced."
      ] : [
        "Baseline captures the existing collection and exact account detail at the same final filtered route; revised wording is not required in before mode."
      ],
      captures,
      claim_limits: [
        "This pilot uses the local admin-catalog-storybook fixture and does not request Stripe or another provider.",
        "No live provider readiness, authorization, synchronization time, fee action, or account outcome is claimed.",
        "Real operator comprehension remains unmeasured and is not an acceptance gate.",
        "The historical owner screenshot has unknown CSS viewport and zoom; these captures do not establish its geometry."
      ]
    });
    console.log(`Phase 257.9 ${captureStage} receipt: ${receiptPath}`);
  });
});
