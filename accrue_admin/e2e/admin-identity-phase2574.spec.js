const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed, login } = require("./support/admin-visual-helpers");

test.use({ trace: "off" });

async function installClipboardStub(page) {
  await page.addInitScript(() => {
    const state = { mode: "reject", writes: [], resolve: null, reject: null };
    window.__phase2574Clipboard = state;
    Object.defineProperty(navigator, "clipboard", {
      configurable: true,
      value: {
        writeText(text) {
          state.writes.push(text);
          return new Promise((resolve, reject) => {
            state.resolve = resolve;
            state.reject = reject;
            if (state.mode === "resolve") resolve();
            if (state.mode === "reject") reject(new Error("permission denied"));
          });
        }
      }
    });
  });
}

async function waitForMainLiveView(page) {
  await page.waitForFunction(
    () => Boolean(window.liveSocket?.main?.isConnected?.()),
    null,
    { timeout: 15_000 }
  );
}

async function waitForClipboardHook(page, button) {
  const element = await button.elementHandle();
  await page.waitForFunction(
    (target) => Boolean(window.liveSocket?.main?.getHook?.(target)?.clipboardClickHandler),
    element,
    { timeout: 15_000 }
  );
}

function sha256(filePath) {
  return crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");
}

async function capturePilot(page, testInfo, kind, fixtureId, startedAt) {
  const captureLabel = process.env.PHASE2574_CAPTURE_LABEL;
  if (!captureLabel) return;

  const outputPath = testInfo.outputPath(`${captureLabel}-${kind}.png`);
  await page.screenshot({ path: outputPath, animations: "disabled" });
  const repoRoot = path.resolve(__dirname, "../..");
  const sourcePaths = [
    "accrue_admin/assets/js/hooks/clipboard.js",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/lib/accrue_admin/live/webhooks_live.ex"
  ];
  const sourceHashes = Object.fromEntries(sourcePaths.map((relativePath) => [
    relativePath,
    sha256(path.join(repoRoot, relativePath))
  ]));
  const pageState = await page.evaluate(() => {
    const shell = document.querySelector(".ax-page");
    const box = shell?.getBoundingClientRect();
    return {
      viewport: { width: innerWidth, height: innerHeight, devicePixelRatio },
      page_container: box ? { x: box.x, y: box.y, width: box.width, height: box.height } : null,
      admin_profile: document.documentElement.dataset.adminProfile || document.body.dataset.adminProfile || null,
      active_element_id: document.activeElement?.id || null
    };
  });
  const capture = {
    kind,
    output_path: path.relative(repoRoot, outputPath),
    sha256: sha256(outputPath),
    route: new URL(page.url()).pathname + new URL(page.url()).search,
    scenario: "phase191-matrix / one dead Webhook delivery in the filtered Webhooks collection",
    fixture_webhook_id: String(fixtureId),
    viewport: pageState.viewport,
    theme: "light",
    zoom: 1,
    brand_profile: pageState.admin_profile,
    page_container: pageState.page_container,
    active_element_id: pageState.active_element_id
  };
  const manifestPath = testInfo.outputPath(`${captureLabel}-manifest.json`);
  let manifest = { phase: "257.4-01", capture_label: captureLabel, source_revision: "", source_sha256: {}, captures: [] };
  if (fs.existsSync(manifestPath)) manifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
  manifest.source_revision = execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim();
  manifest.source_sha256 = sourceHashes;
  manifest.started_at = startedAt;
  manifest.elapsed_ms = Date.now() - Date.parse(startedAt);
  manifest.captures.push(capture);
  fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`);
}

test.describe("Phase 257.4 Webhook identity and copy", () => {
  test.describe.configure({ timeout: 120_000 });

  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.4 identity Webhook exposes exact event copy and recovery", async ({ page, request }, testInfo) => {
    const startedAt = new Date().toISOString();
    const fixture = await seed(request, "phase191-matrix");
    await installClipboardStub(page);
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.emulateMedia({ colorScheme: "light" });
    const listPath = "/billing/webhooks?status=dead&type=invoice.payment_failed&livemode=false";
    await login(page, listPath);
    await waitForMainLiveView(page);

    const row = page.locator(`[data-ax-list="webhooks"] tr[data-row-id="${fixture.phase191_webhook_id}"]:visible, [data-ax-list="webhooks"] article[data-row-id="${fixture.phase191_webhook_id}"]:visible`);
    await expect(row).toHaveCount(1);
    const copyButton = row.locator('[data-clipboard-text="evt_e2e_phase191_dead"]');
    await expect(copyButton).toHaveCount(1);
    await waitForClipboardHook(page, copyButton);
    await page.evaluate(() => document.fonts.ready);
    await capturePilot(page, testInfo, "ordinary", fixture.phase191_webhook_id, startedAt);

    await copyButton.click();
    await expect(page.locator("[data-ax-toast]")).toBeVisible();
    await expect.poll(() => page.evaluate(() => window.__phase2574Clipboard.writes)).toEqual(["evt_e2e_phase191_dead"]);
    await capturePilot(page, testInfo, "failure", fixture.phase191_webhook_id, startedAt);

    const recovery = row.locator("[data-clipboard-recovery-for]");
    await expect(recovery).toBeVisible();
    await expect(recovery).toHaveValue("evt_e2e_phase191_dead");
    await expect(recovery).toHaveAttribute("readonly", "");
    await expect(recovery).toHaveAccessibleName("Full Stripe event ID");
    await expect(copyButton).toHaveAttribute("data-clipboard-label", "Stripe event ID");
    await expect(copyButton).toHaveAttribute("aria-label", "Copy Stripe event ID");
    await expect(copyButton).toHaveAttribute("type", "button");
    await expect(copyButton.locator("svg")).toHaveCount(0);
    // The row shows the event ID itself as the copy control's visible text; the
    // "Stripe event ID" kind is carried by the control's accessible name, which
    // the aria-label and recovery-field assertions above pin.
    await expect(row.getByRole("button", { name: "Copy Stripe event ID", exact: true })).toHaveText("evt_e2e_phase191_dead");
    await expect(row.getByRole("link", { name: "View webhook delivery: invoice.payment_failed" })).toBeVisible();
    await expect(page.locator("[data-clipboard-feedback]")).toHaveCount(0);
    await expect(page.locator("[data-ax-toast][role=status]")).toHaveCount(1);
    await expect(copyButton).toBeFocused();

    await page.keyboard.press("Tab");
    await expect(recovery).toBeFocused();
    await expect(page).toHaveURL(new RegExp("status=dead.*type=invoice.payment_failed.*livemode=false"));
  });

  test("257.4 identity Webhook waits for a successful copy and keeps focus", async ({ page, request }) => {
    const fixture = await seed(request, "phase191-matrix");
    await installClipboardStub(page);
    await page.setViewportSize({ width: 1280, height: 900 });
    await login(page, "/billing/webhooks?status=dead&type=invoice.payment_failed&livemode=false");
    await waitForMainLiveView(page);

    const row = page.locator(`[data-ax-list="webhooks"] tr[data-row-id="${fixture.phase191_webhook_id}"]:visible`);
    const copyButton = row.locator('[data-clipboard-text="evt_e2e_phase191_dead"]');
    await waitForClipboardHook(page, copyButton);
    await page.evaluate(() => { window.__phase2574Clipboard.mode = "defer"; });
    await copyButton.focus();
    await page.keyboard.press("Enter");
    await expect.poll(() => page.evaluate(() => window.__phase2574Clipboard.writes.length)).toBe(1);
    await expect(page.locator("[data-ax-toast]")).toHaveCount(0);
    await expect(copyButton).toBeFocused();
    await page.evaluate(() => window.__phase2574Clipboard.resolve());
    await expect(page.locator("[data-ax-toast]")).toHaveText("Copied Stripe event ID to clipboard");
    await expect(page.locator("[data-ax-toast][role=status]")).toHaveCount(1);
    await expect(copyButton).toBeFocused();
    await expect(page).toHaveURL(/\/billing\/webhooks\?/);

    await page.evaluate(() => { window.__phase2574Clipboard.mode = "reject"; });
    await page.keyboard.press("Space");
    await expect.poll(() => page.evaluate(() => window.__phase2574Clipboard.writes.length)).toBe(2);
    await expect(page.locator("[data-ax-toast]")).toHaveText("Could not copy. Select the text to copy it manually.");
    const recovery = row.locator("[data-clipboard-recovery-for]");
    await expect(recovery).toHaveCount(1);
    await expect(recovery).toHaveValue("evt_e2e_phase191_dead");
    await expect(recovery).toHaveAccessibleName("Full Stripe event ID");
    await expect(copyButton).toBeFocused();

    await page.keyboard.press("Enter");
    await expect.poll(() => page.evaluate(() => window.__phase2574Clipboard.writes.length)).toBe(3);
    await expect(recovery).toHaveCount(1);
    await expect(recovery).toHaveValue("evt_e2e_phase191_dead");
    await expect(page.locator("[data-ax-toast][role=status]")).toHaveCount(1);
    await expect(copyButton).toBeFocused();
    await expect(page).toHaveURL(/\/billing\/webhooks\?/);
  });

  test("257.4 identity Webhook detail returns to its scoped filtered list", async ({ page, request }) => {
    const fixture = await seed(request, "phase191-matrix");
    await page.setViewportSize({ width: 1280, height: 900 });
    const listPath = "/billing/webhooks?status=dead&type=invoice.payment_failed&livemode=false";
    await login(page, listPath);
    await waitForMainLiveView(page);

    const row = page.locator(`[data-ax-list="webhooks"] tr[data-row-id="${fixture.phase191_webhook_id}"]:visible`);
    const detail = row.getByRole("link", { name: "View webhook delivery: invoice.payment_failed" });
    const detailHref = await detail.getAttribute("href");
    expect(detailHref).toContain("return_to=");
    await detail.click();
    await expect(page).toHaveURL(new RegExp(`/billing/webhooks/${fixture.phase191_webhook_id}\\?`));
    const returnLink = page.getByRole("navigation", { name: "Breadcrumb" }).getByRole("link", { name: "Webhooks" });
    await expect.poll(async () => {
      const href = await returnLink.getAttribute("href");
      if (!href) return null;
      const url = new URL(href, page.url());
      return [url.searchParams.get("status"), url.searchParams.get("type"), url.searchParams.get("livemode")];
    }).toEqual(["dead", "invoice.payment_failed", "false"]);
    const returnUrl = new URL(await returnLink.getAttribute("href"), page.url());
    expect(returnUrl.pathname).toBe("/billing/webhooks");
    expect(returnUrl.searchParams.get("status")).toBe("dead");
    expect(returnUrl.searchParams.get("type")).toBe("invoice.payment_failed");
    expect(returnUrl.searchParams.get("livemode")).toBe("false");
    await returnLink.click();
    await expect.poll(() => {
      const url = new URL(page.url());
      return [url.pathname, url.searchParams.get("status"), url.searchParams.get("type"), url.searchParams.get("livemode")];
    }).toEqual(["/billing/webhooks", "dead", "invoice.payment_failed", "false"]);

    await page.goto(`/billing/webhooks/${fixture.phase191_webhook_id}?return_to=${encodeURIComponent("https://example.invalid/admin")}`);
    await expect(page.getByRole("navigation", { name: "Breadcrumb" }).getByRole("link", { name: "Webhooks" })).toHaveAttribute("href", "/billing/webhooks");
  });
});
