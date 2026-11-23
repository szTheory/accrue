const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");

const { test, expect } = require("@playwright/test");
const { reset, seed } = require("./support/admin-visual-helpers.js");
const { setSettledThemeForScan } = require("./phase200-storybook-helpers.js");

const REPO_ROOT = path.resolve(__dirname, "../..");
const PHASE_DIR = ".planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint";
const EVIDENCE_ROOT = path.join(REPO_ROOT, PHASE_DIR, "evidence");
const STORY_ROUTE = "/billing/dev/storybook/flows/billing_records?tab=invoice_journey";
const INVOICE_ID = "1974e493-7d34-4c90-b8f7-96bb4eeac1fe";
const INVOICE_NUMBER = "INV-2026-0042";
const NONCE = process.env.PHASE252_E2E_NONCE;
const STAGE = process.env.PHASE265_CAPTURE_STAGE || "after";
const VIEWPORTS = [
  { width: 1280, height: 900 },
  { width: 390, height: 844 },
];

test.use({ trace: "off" });

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

function sourceManifest() {
  const paths = [
    "accrue_admin/lib/accrue_admin/live/invoices_live.ex",
    "accrue_admin/lib/accrue_admin/scoped_path.ex",
    "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
    "storybook/flows/billing_records.story.exs",
    path.relative(REPO_ROOT, __filename),
  ];

  return Object.fromEntries(
    paths.map((relativePath) => [
      relativePath,
      sha256(fs.readFileSync(path.join(REPO_ROOT, relativePath))),
    ]),
  );
}

function invoiceRowSelector(width) {
  return width <= 390
    ? `.ax-data-table-card[data-row-id="${INVOICE_ID}"]`
    : `tr[data-row-id="${INVOICE_ID}"]`;
}

async function captureEntry(page, directory, viewport) {
  await page.locator(invoiceRowSelector(viewport.width)).scrollIntoViewIfNeeded();
  const filename = `invoice-entry-${viewport.width}x${viewport.height}.png`;
  const file = path.join(directory, filename);
  if (fs.existsSync(file)) throw new Error(`Refusing to replace immutable Phase 265 capture: ${file}`);
  const bytes = await page.screenshot({ path: file, animations: "disabled" });
  const metadata = {
    path: path.relative(REPO_ROOT, file),
    sha256: sha256(bytes),
    bytes: bytes.length,
    route: STORY_ROUTE,
    scenario: "flow.invoice-investigation::journey / invoice-entry",
    region: invoiceRowSelector(viewport.width),
    viewport,
    theme: "light",
    zoom: await page.evaluate(() => Math.round(window.devicePixelRatio * 100)),
    stage: STAGE,
    sources: sourceManifest(),
  };
  console.log("Phase 265 immutable invoice capture: " + JSON.stringify(metadata));
  return metadata;
}

async function captureInvoiceAction(page, directory, viewport, invoiceAction) {
  await invoiceAction.evaluate((element) =>
    element.scrollIntoView({ block: "center", inline: "nearest", behavior: "instant" }),
  );
  await expect(invoiceAction).toBeVisible();
  const bounds = await invoiceAction.boundingBox();
  expect(bounds).not.toBeNull();
  expect(bounds.y).toBeGreaterThan(110);
  expect(bounds.y + bounds.height).toBeLessThan(viewport.height);

  const filename = `invoice-action-${viewport.width}x${viewport.height}.png`;
  const file = path.join(directory, filename);
  if (fs.existsSync(file)) throw new Error(`Refusing to replace immutable Phase 265 capture: ${file}`);
  const bytes = await page.screenshot({ path: file, animations: "disabled" });
  const metadata = {
    path: path.relative(REPO_ROOT, file),
    sha256: sha256(bytes),
    bytes: bytes.length,
    route: STORY_ROUTE,
    scenario: "flow.invoice-investigation::journey / invoice-entry",
    region: 'a[aria-label="View invoice INV-2026-0042"]',
    scroll_target: 'a[aria-label="View invoice INV-2026-0042"]',
    scroll_alignment: "center",
    target_bounds: bounds,
    viewport,
    theme: "light",
    zoom: await page.evaluate(() => Math.round(window.devicePixelRatio * 100)),
    stage: STAGE,
    sources: sourceManifest(),
  };
  console.log("Phase 265 retained invoice action capture: " + JSON.stringify(metadata));
  return metadata;
}

async function visibleInvoiceDetailLinks(entry, invoiceId) {
  return entry.locator("a[data-source-href]").evaluateAll((links, id) => {
    const target = `/billing/invoices/${id}`;
    return links
      .filter((link) => {
        const rect = link.getBoundingClientRect();
        const style = window.getComputedStyle(link);
        if (rect.width === 0 || rect.height === 0 || style.display === "none" || style.visibility === "hidden") {
          return false;
        }
        return new URL(link.getAttribute("data-source-href"), window.location.href).pathname === target;
      })
      .map((link) => ({
        name: link.getAttribute("aria-label") || link.innerText.trim(),
        href: link.getAttribute("href"),
        sourceHref: link.getAttribute("data-source-href"),
      }));
  }, invoiceId);
}

test("@phase265-invoice follows the single scoped invoice action through its filtered return", async ({
  page,
  request,
}) => {
  test.setTimeout(120_000);
  expect(["before", "after"]).toContain(STAGE);
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Storybook port").not.toBe(59584);

  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  expect((await healthResponse.json()).nonce).toBe(NONCE);
  await reset(request);
  await seed(request, "admin-catalog-storybook");

  const evidenceDirectory = path.join(EVIDENCE_ROOT, `invoice-actions-${STAGE}-${NONCE}`);
  if (fs.existsSync(evidenceDirectory)) {
    throw new Error(`Refusing to replace immutable Phase 265 evidence directory ${evidenceDirectory}`);
  }
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(evidenceDirectory, { recursive: false });

  await page.goto(STORY_ROUTE);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#psb-story-live")).toBeVisible();
  const profiles = await page.locator("#accrue-admin-shell").evaluateAll((shells) =>
    shells.map((shell) => shell.getAttribute("data-admin-profile")),
  );
  expect(profiles.length).toBeGreaterThan(0);
  expect(profiles.every((profile) => profile === "accrue")).toBe(true);
  await page.evaluate(() => document.fonts.ready);

  const flow = page.locator('#psb-story-live [data-flow-entry="flow.invoice-investigation"]');
  await expect(flow).toBeVisible();
  await expect(flow.locator(":scope > header > p")).toHaveText(
    "Review the outstanding balance on INV-2026-0042.",
  );
  const entry = flow.locator("#invoice-entry");
  const detail = flow.locator("#invoice-review");

  for (const viewport of VIEWPORTS) {
    await page.setViewportSize(viewport);
    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
    await setSettledThemeForScan(page, "light");
    await page.evaluate(() => document.fonts.ready);
    await expect(entry).toContainText(INVOICE_NUMBER);
    await expect(page.locator(invoiceRowSelector(viewport.width))).toBeVisible();
    if (process.env.PHASE265_CAPTURE_ACTION_ONLY !== "1") {
      await captureEntry(page, evidenceDirectory, viewport);
    }
  }

  if (STAGE === "before") {
    await page.setViewportSize({ width: 390, height: 844 });
    const duplicateDetailLinks = await visibleInvoiceDetailLinks(entry, INVOICE_ID);
    expect(duplicateDetailLinks, "the responsive invoice card has one visible detail destination").toHaveLength(1);
    return;
  }

  for (const viewport of VIEWPORTS) {
    await page.setViewportSize(viewport);
    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
    await setSettledThemeForScan(page, "light");
    await page.evaluate(() => document.fonts.ready);

    const visibleLinks = await visibleInvoiceDetailLinks(entry, INVOICE_ID);
    expect(visibleLinks, `${viewport.width}px invoice detail destination count`).toHaveLength(1);

    const invoiceAction = entry.getByRole("link", { name: `View invoice ${INVOICE_NUMBER}`, exact: true });
    await expect(invoiceAction).toBeVisible();
    await expect(invoiceAction).toHaveAttribute("href", "#invoice-review");
    const source = new URL(await invoiceAction.getAttribute("data-source-href"), page.url());
    expect(source.pathname).toBe(`/billing/invoices/${INVOICE_ID}`);
    expect(source.searchParams.get("org")).toBe("storybook-customer-billing");
    const sourceReturn = new URL(source.searchParams.get("return_to"), page.url());
    expect(sourceReturn.pathname).toBe("/billing/invoices");
    expect(sourceReturn.searchParams.get("org")).toBe("storybook-customer-billing");
    expect(sourceReturn.searchParams.get("q")).toBe(INVOICE_NUMBER);
    await invoiceAction.focus();
    await expect(invoiceAction).toBeFocused();
    if (viewport.width === 390) {
      await captureInvoiceAction(page, evidenceDirectory, viewport, invoiceAction);
    }

    const invoiceRow = entry.locator(invoiceRowSelector(viewport.width));
    await expect(invoiceRow.locator("[aria-label='Copy invoice ID']")).toBeVisible();
    const customerLinks = await invoiceRow.locator("a").evaluateAll((links) =>
      links.filter((link) => new URL(link.getAttribute("href"), window.location.href).pathname.startsWith("/billing/customers/")),
    );
    expect(customerLinks, "customer navigation remains separate from invoice detail").toHaveLength(1);

    await invoiceAction.click();
    await expect.poll(() => new URL(page.url()).hash).toBe("#invoice-review");
    await expect(detail).toContainText(INVOICE_NUMBER);
    await expect(detail).toContainText("$125.00");

    const invoiceReturn = detail.locator("a[data-static-action='invoice-return']");
    await expect(invoiceReturn).toBeVisible();
    await expect(invoiceReturn).toHaveAttribute("href", "#invoice-entry");
    const returnSource = new URL(await invoiceReturn.getAttribute("data-source-href"), page.url());
    expect(returnSource.pathname).toBe(sourceReturn.pathname);
    expect(returnSource.searchParams.get("org")).toBe("storybook-customer-billing");
    expect(returnSource.searchParams.get("q")).toBe(INVOICE_NUMBER);

    await invoiceReturn.click();
    await expect.poll(() => new URL(page.url()).hash).toBe("#invoice-entry");
    await expect(entry).toContainText(INVOICE_NUMBER);
    expect(await visibleInvoiceDetailLinks(entry, INVOICE_ID)).toHaveLength(1);
  }
});
