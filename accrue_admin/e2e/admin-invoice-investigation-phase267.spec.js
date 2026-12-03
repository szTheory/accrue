const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");
const { test, expect } = require("@playwright/test");
const { reset, seed } = require("./support/admin-visual-helpers.js");
const { setSettledThemeForScan } = require("./phase200-storybook-helpers.js");

const flowRoute = "/billing/dev/storybook/flows/billing_records?tab=invoice_journey";
const detailStep = "#invoice-review";
const collectionStep = "#invoice-entry";
const brand = "accrue";
const scope = "storybook-customer-billing";
const invoiceId = "1974e493-7d34-4c90-b8f7-96bb4eeac1fe";
const viewport = { width: 1280, height: 900 };
const sourcePaths = [
  "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
  "accrue_admin/lib/accrue_admin/copy/invoice.ex",
  "accrue_admin/lib/accrue_admin/components/dropdown_menu.ex",
  "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
  "accrue_admin/test/support/admin_catalog_test_fixtures.ex",
  "storybook/flows/billing_records.story.exs",
  "accrue_admin/priv/static/storybook.css",
];

test.use({ viewport, deviceScaleFactor: 1 });

function assertOpenQueue(url) {
  expect(url.pathname).toBe("/billing/invoices");
  expect(Object.fromEntries(url.searchParams)).toEqual({ org: scope, status: "open" });
}

function hash(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

async function captureDetail(page, heading) {
  const stage = process.env.PHASE267_CAPTURE_STAGE;
  if (!stage) return;
  expect(["before", "after", "reviewed"]).toContain(stage);
  const repo = path.resolve(__dirname, "../..");
  const root = path.resolve(repo, ".planning/phases/267-invoice-detail-explanation-and-filtered-return/evidence");
  const capture = "invoice-detail-" + stage + "-1280x900-light.png";
  const metadata = capture.replace(".png", ".json");
  await heading.evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
  await page.evaluate(() => window.scrollBy(0, 220));
  await expect(heading).toBeInViewport();
  await expect(page.locator(detailStep + " [data-ax-summary-list]").getByText("Amount remaining", { exact: true })).toBeInViewport();
  const screenshot = await page.screenshot({ animations: "disabled" });
  const observation = {
    capture, stage, route: flowRoute, scenario: "flow.invoice-investigation::journey / invoice-review",
    viewport, theme: "light", zoom: await page.evaluate(() => window.devicePixelRatio * 100),
    sha256: hash(screenshot),
    sources: Object.fromEntries(sourcePaths.map((source) => [source, hash(fs.readFileSync(path.join(repo, source)))])),
  };
  fs.writeFileSync(path.join(root, capture), screenshot, { flag: "wx" });
  fs.writeFileSync(path.join(root, metadata), JSON.stringify(observation, null, 2) + "\n", { flag: "wx" });
}

test("investigates the open invoice balance, evidence and scoped queue return", async ({ page, request }) => {
  const nonce = process.env.PHASE252_E2E_NONCE;
  test.skip(!nonce, "Run in the disposable admin-test lane");
  const health = await request.get("/__e2e__/health");
  expect(new URL(health.url()).port).not.toBe("59584");
  expect((await health.json()).nonce).toBe(nonce);
  await reset(request);
  await seed(request, "admin-catalog-storybook");

  await page.goto(flowRoute);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null);
  await setSettledThemeForScan(page, "light");
  const entry = page.locator(collectionStep);
  await expect(entry.locator(".ax-page").getByText("Preview only", { exact: true })).toHaveCount(0);
  const openInvoice = entry.getByRole("link", { name: "View invoice INV-2026-0042" });
  const source = new URL(await openInvoice.getAttribute("data-source-href"), page.url());
  expect(source.pathname).toBe("/billing/invoices/" + invoiceId);
  expect(source.searchParams.get("org")).toBe(scope);
  assertOpenQueue(new URL(source.searchParams.get("return_to"), page.url()));
  await openInvoice.click();
  await expect(page).toHaveURL(/#invoice-review$/);

  const detail = page.locator(detailStep);
  const heading = detail.getByRole("heading", { name: "INV-2026-0042", exact: true });
  await expect(detail.locator(".ax-shell")).toHaveAttribute("data-admin-profile", brand);
  await captureDetail(page, heading);
  const facts = detail.locator("[data-ax-summary-list]");
  await expect(facts.locator("dt").first()).toHaveText("Amount remaining");
  await expect(facts).toContainText("$125.00");
  const collection = detail.locator(".ax-invoice-collection");
  await expect(collection).toContainText("Auto-charge");
  await expect(collection).toContainText("No due date");
  const overview = detail.getByRole("region", { name: "Balance and collection" });
  await expect(overview.locator(".ax-invoice-balance-primary dd")).toBeVisible();
  expect(await overview.locator(".ax-invoice-balance-primary dd").evaluate((element) =>
    parseFloat(getComputedStyle(element).fontSize)
  )).toBeGreaterThan(await facts.getByText("$0.00", { exact: true }).evaluate((element) =>
    parseFloat(getComputedStyle(element).fontSize)
  ));
  await expect(detail).toContainText("This invoice does not show why a balance is still due.");
  const activity = detail.locator("[data-ax-lazy-activity]");
  await expect(detail.getByRole("heading", { name: "Line items" })).toBeVisible();
  await expect(detail.getByText("November 2026 scheduling seats")).toBeVisible();
  const recordDetails = detail.locator('[data-ax-drill-section="record-details"]');
  await expect(recordDetails).not.toHaveAttribute("open");
  await expect(detail.locator("#invoice-raw-json")).not.toHaveAttribute("open");
  await expect(recordDetails.getByText("Processor invoice ID", { exact: true })).toBeHidden();
  await recordDetails.locator("summary").click();
  await expect(recordDetails.getByText("Processor invoice ID", { exact: true })).toBeVisible();
  await recordDetails.locator("summary").click();
  await expect(detail.getByText("Preview only", { exact: false })).toHaveCount(0);
  const activityToggle = activity.locator("summary");
  await expect(activity).not.toHaveAttribute("open");
  await activityToggle.focus();
  await activityToggle.press("Enter");
  await expect(activity).toHaveAttribute("open");
  await expect(activity.getByText("invoice.finalized", { exact: true })).toBeVisible();
  await expect(activity.getByRole("link", { name: /Invoice events/ })).toBeVisible();
  await activityToggle.press("Enter");
  await expect(activity).not.toHaveAttribute("open");
  const pay = detail.getByRole("button", { name: "Pay invoice", exact: true });
  await expect(pay).toBeDisabled();
  await expect(pay).not.toHaveAttribute("phx-click");
  const hint = detail.locator(".ax-invoice-action-hint");
  await hint.hover();
  await expect(hint.getByRole("tooltip")).toHaveText("Payments are disabled in Storybook.");
  await expect(hint.getByRole("tooltip")).toHaveCSS("opacity", "1");
  await page.mouse.move(1, 1);
  await hint.focus();
  await expect(hint.getByRole("tooltip")).toHaveCSS("opacity", "1");

  await expect(detail.locator("[data-ax-action-overflow-menu]")).toHaveCount(0);
  for (const name of ["Void invoice", "Mark uncollectible"]) {
    const action = detail.getByRole("button", { name, exact: true });
    await expect(action).toBeDisabled();
    await expect(action).toHaveClass(/ax-button-danger/);
    await expect(action).not.toHaveAttribute("phx-click");
  }

  const back = detail.locator('a[data-static-action="invoice-return"]');
  assertOpenQueue(new URL(await back.getAttribute("data-source-href"), page.url()));
  await back.click();
  await expect(page).toHaveURL(/#invoice-entry$/);
  await expect(entry).toContainText("Showing 3 matching invoices");

  await page.getByText("Other invoice states", { exact: true }).click();
  await page.getByRole("link", { name: "Partially paid invoice" }).click();
  const story = page.locator("#psb-story-live .ax-invoice-detail-page");
  await expect(story.getByRole("heading", { name: "INV-2026-0044", exact: true })).toBeVisible();
  const partialFacts = story.locator("[data-ax-summary-list]");
  await expect(partialFacts.locator("div").filter({ has: page.getByText("Amount remaining", { exact: true }) })).toContainText("$1,940.00");
  await expect(partialFacts.locator("div").filter({ has: page.getByText("Amount paid", { exact: true }) })).toContainText("$400.00");
  await expect(partialFacts.locator("div").filter({ has: page.getByText("Original amount due", { exact: true }) })).toContainText("$2,340.00");
  await expect(story).toContainText("The invoice records how much was paid.");
  await expect(story.locator(".ax-invoice-collection time[datetime^='2026-12-05']").first()).toBeVisible();
  await expect(story.locator("[data-ax-lazy-activity]")).toContainText("No invoice-scoped events yet");

  await page.getByRole("link", { name: "Invoice (missing evidence)", exact: true }).click();
  await expect(story.locator(".ax-invoice-collection")).toContainText("Due date unavailable");
  await expect(story.locator("[data-ax-lazy-activity]")).toContainText("Invoice activity has not loaded.");
  await page.getByRole("link", { name: "Invoice tax failure", exact: true }).click();
  await expect(story.getByRole("heading", { name: "Invoice finalization needs tax-location recovery" })).toBeVisible();
  await expect(story.locator("[data-role=tax-risk-panel]")).toContainText("customer_tax_location_invalid");

  await page.getByRole("link", { name: "Invoice (long content)", exact: true }).click();
  await page.setViewportSize({ width: 390, height: 844 });
  await expect(story.getByRole("heading", { name: "RD-NORTH-COUNTY-SPECIALTY-2026-0042" })).toBeVisible();
  await expect(story.getByRole("link", { name: "Riverside Dental and Maxillofacial Surgery Associates — North County Specialty Center" }).first()).toBeVisible();
  expect(await story.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
});
