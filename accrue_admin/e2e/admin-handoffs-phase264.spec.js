const crypto = require("node:crypto");
const { execFileSync } = require("node:child_process");
const fs = require("node:fs");
const path = require("node:path");

const { test, expect } = require("@playwright/test");
const { reset, seed } = require("./support/admin-visual-helpers.js");
const { setSettledThemeForScan } = require("./phase200-storybook-helpers.js");

const REPO_ROOT = path.resolve(__dirname, "../..");
const PHASE_DIR = ".planning/phases/264-invoice-and-recent-activity-handoffs";
const EVIDENCE_ROOT = path.join(REPO_ROOT, PHASE_DIR, "evidence");
const STORY_ROOT = "/billing/dev/storybook";
const ACTIVITY_ROUTE = `${STORY_ROOT}/flows/activity_development?tab=activity_development_review`;
const INVOICE_ROUTE = `${STORY_ROOT}/flows/billing_records?tab=invoice_journey`;
const EXPECTED_INVOICE_ID = "45dee226-7bd3-4d84-8c5c-7883eb488a9f";
const NONCE = process.env.PHASE252_E2E_NONCE;
const STAGE = process.env.PHASE264_CAPTURE_STAGE || "before";

test.use({ trace: "off" });

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

function sourceManifest() {
  const paths = [
    "accrue_admin/lib/accrue_admin/dev/admin_catalog/activity_development.ex",
    "accrue_admin/lib/accrue_admin/dev/admin_catalog/billing_records.ex",
    "accrue_admin/lib/accrue_admin/live/event_live.ex",
    "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
    "accrue_admin/lib/accrue_admin/scoped_path.ex",
    "accrue_admin/storybook/_support/admin_catalog_activity_development_scenarios.ex",
    "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
    "storybook/flows/activity_development.story.exs",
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

async function waitForStorybook(page) {
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#psb-story-live")).toBeVisible();
  await page.evaluate(() => document.fonts.ready);
}

async function openStory(page, route) {
  await page.goto(route);
  await waitForStorybook(page);
  await setSettledThemeForScan(page, "light");
  const shells = await page.locator("#accrue-admin-shell").evaluateAll((elements) =>
    elements.map((element) => ({
      profile: element.getAttribute("data-admin-profile"),
      theme: element.getAttribute("data-theme"),
    })),
  );
  expect(shells.length).toBeGreaterThan(0);
  expect(shells.every((shell) => shell.profile === "accrue")).toBe(true);
  const sandboxModes = await page.locator("#psb-story-live .psb-sandbox.accrue-admin").evaluateAll((elements) =>
    elements.map((element) => element.classList.contains("ax-theme-dark-shim") ? "dark" : "light"),
  );
  expect(sandboxModes.length).toBeGreaterThan(0);
  expect(sandboxModes.every((mode) => mode === "light")).toBe(true);
}

async function captureViewportRegion(page, directory, filename, selector, route, scenario, scrollTarget = selector) {
  const target = page.locator(scrollTarget).first();
  await expect(target).toBeVisible();
  await target.evaluate((element) => {
    const previousScrollMarginTop = element.style.scrollMarginTop;
    element.style.scrollMarginTop = "80px";
    element.scrollIntoView({ block: "start", inline: "nearest", behavior: "instant" });
    element.style.scrollMarginTop = previousScrollMarginTop;
  });
  const file = path.join(directory, filename);
  if (fs.existsSync(file)) throw new Error(`Refusing to replace immutable evidence image: ${file}`);
  const bytes = await page.screenshot({ path: file, animations: "disabled" });
  const metadata = {
    path: path.relative(REPO_ROOT, file),
    sha256: sha256(bytes),
    bytes: bytes.length,
    route,
    scenario,
    region: selector,
    scroll_target: scrollTarget,
    viewport: page.viewportSize(),
    theme: "light",
    zoom: await page.evaluate(() => Math.round(window.devicePixelRatio * 100)),
    stage: STAGE,
  };
  console.log("Phase 264 immutable region: " + JSON.stringify(metadata));
  return metadata;
}

test("@phase264-handoff records Activity handoff evidence", async ({ page, request }) => {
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
  const health = await healthResponse.json();
  expect(health.nonce).toBe(NONCE);

  await reset(request);
  await seed(request, "admin-catalog-storybook");
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
  const zoom = await page.evaluate(() => Math.round(window.devicePixelRatio * 100));
  expect(zoom).toBe(100);

  const evidenceDirectory = path.join(EVIDENCE_ROOT, `activity-invoice-${STAGE}-${NONCE}`);
  if (fs.existsSync(evidenceDirectory)) {
    throw new Error(`Refusing to replace immutable Phase 264 evidence directory ${evidenceDirectory}`);
  }
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(evidenceDirectory, { recursive: false });

  await openStory(page, ACTIVITY_ROUTE);
  const activityFlow = page.locator('#psb-story-live [data-flow-entry="flow.activity-development-review"]');
  await expect(activityFlow).toBeVisible();
  await expect(activityFlow.locator("#activity-overview")).toContainText("Recent activity");
  await expect(
    activityFlow.locator("#event-detail article[data-catalog-state='default'] .ax-event-page"),
  ).toBeVisible();
  await expect(activityFlow.locator("#event-detail")).toContainText("INV-2026-1048");
  await expect(activityFlow.locator("#activity-return")).toContainText("Recent activity");

  if (STAGE === "after") {
    const steps = await activityFlow.locator("li[data-flow-step]").evaluateAll((elements) =>
      elements.map((element) => element.id),
    );
    expect(steps).toEqual(["activity-overview", "event-detail", "activity-invoice", "activity-return"]);

    const dashboardOrigin = "/billing?org=storybook-customer-billing";
    const eventEntry = activityFlow.locator("#activity-overview a[data-static-action='activity-event-handoff']");
    await expect(eventEntry).toHaveAttribute("href", "#event-detail");
    const eventSource = new URL(await eventEntry.getAttribute("data-source-href"), "http://localhost");
    expect(eventSource.pathname).toMatch(/^\/billing\/events\/[0-9]+$/);
    expect(eventSource.searchParams.get("org")).toBe("storybook-customer-billing");
    expect(eventSource.searchParams.get("return")).toBe(dashboardOrigin);

    const invoiceStep = activityFlow.locator("#activity-invoice");
    await expect(invoiceStep.locator(".ax-invoice-detail-page")).toContainText("INV-2026-1048");
    await expect(invoiceStep.locator(".ax-invoice-detail-page")).toContainText("Riverside Dental");
    await expect(invoiceStep.locator(".ax-invoice-detail-page")).toContainText("$126.40");
    await expect(invoiceStep.locator(".ax-invoice-detail-page")).toContainText("Paid");
    await expect(invoiceStep.locator(".ax-invoice-detail-page")).not.toContainText("INV-2026-0042");

    const invoiceLink = activityFlow.locator("#event-detail a[data-static-action='activity-invoice-handoff']");
    await expect(invoiceLink).toHaveAttribute("href", "#activity-invoice");
    const invoiceSource = new URL(await invoiceLink.getAttribute("data-source-href"), "http://localhost");
    expect(invoiceSource.pathname).toBe(`/billing/invoices/${EXPECTED_INVOICE_ID}`);
    expect(invoiceSource.searchParams.get("org")).toBe("storybook-customer-billing");
    expect(invoiceSource.searchParams.get("return_to")).toBe(dashboardOrigin);

    const returns = activityFlow.locator(
      "#event-detail article[data-catalog-state='default'] a[data-static-action='activity-return'], #activity-invoice a[data-static-action='activity-return']",
    );
    await expect(returns).toHaveCount(2);
    const returnHrefs = await returns.evaluateAll((elements) =>
      elements.map((element) => ({ href: element.getAttribute("href"), sourceHref: element.getAttribute("data-source-href") })),
    );
    expect(returnHrefs).toEqual([
      { href: "#activity-return", sourceHref: dashboardOrigin },
      { href: "#activity-return", sourceHref: dashboardOrigin },
    ]);

    const handoffs = activityFlow.locator(
      "a[data-static-action='activity-event-handoff'], a[data-static-action='activity-invoice-handoff'], a[data-static-action='activity-return']",
    );
    const bindings = await handoffs.evaluateAll((elements) =>
      elements.flatMap((element) => ["phx-click", "phx-submit", "phx-change"].filter((name) => element.hasAttribute(name))),
    );
    expect(bindings).toEqual([]);

    const activityCapture = await captureViewportRegion(
      page,
      evidenceDirectory,
      "activity-event-detail.png",
      "#psb-story-live [data-flow-entry='flow.activity-development-review'] #event-detail",
      ACTIVITY_ROUTE,
      "activity_development_review",
      "#psb-story-live [data-flow-entry='flow.activity-development-review'] #event-detail .ax-event-page",
    );
    const invoiceCapture = await captureViewportRegion(
      page,
      evidenceDirectory,
      "activity-invoice.png",
      "#psb-story-live [data-flow-entry='flow.activity-development-review'] #activity-invoice",
      ACTIVITY_ROUTE,
      "activity_development_review_invoice_step",
      "#psb-story-live [data-flow-entry='flow.activity-development-review'] #activity-invoice .ax-invoice-detail-page",
    );

    const unavailableNavigation = activityFlow.locator(
      "nav[aria-label='Activity investigation steps'] a[href='#activity-event-unavailable']",
    );
    await expect(unavailableNavigation).toBeVisible();
    await unavailableNavigation.click();

    const unavailableBranch = activityFlow.locator("#activity-event-unavailable");
    await expect(unavailableBranch).toBeVisible();
    const unavailableMessage = unavailableBranch.locator("[data-role='event-unavailable']");
    await expect(unavailableMessage).toContainText("Event record unavailable");
    await expect(unavailableMessage).toContainText(
      "Its identity and related evidence are unknown until the read succeeds.",
    );
    const unavailableMessageText = await unavailableMessage.innerText();
    expect(unavailableMessageText).not.toContain(eventSource.pathname.split("/").at(-1));
    expect(unavailableMessageText).not.toContain(EXPECTED_INVOICE_ID);
    expect(unavailableMessageText).not.toContain("INV-2026-1048");
    expect(unavailableMessageText).not.toContain("invoice.paid");
    expect(unavailableMessageText).not.toContain("Paid");
    expect(unavailableMessageText).not.toContain("unavailable-storybook-event");
    await expect(
      unavailableBranch.locator(".ax-event-header, .ax-event-facts, [data-ax-related-resources]"),
    ).toHaveCount(0);

    const retry = unavailableBranch.locator("button[data-role='retry-event-read']");
    await expect(retry).toBeDisabled();
    await expect(retry).toContainText("Retry read");
    await expect(retry).toHaveAttribute("data-static-action", "activity-retry-read");
    expect(await retry.getAttribute("phx-click")).toBeNull();
    await expect(unavailableBranch).toContainText("Static example; retry is not connected.");

    const unavailableReturn = unavailableBranch.locator("a[data-static-action='activity-return']");
    await expect(unavailableReturn).toBeVisible();
    await expect(unavailableReturn).toHaveAttribute("href", "#activity-return");
    await expect(unavailableReturn).toHaveAttribute("data-source-href", dashboardOrigin);

    const unavailableCapture = await captureViewportRegion(
      page,
      evidenceDirectory,
      "activity-event-unavailable.png",
      "#psb-story-live [data-flow-entry='flow.activity-development-review'] #activity-event-unavailable",
      ACTIVITY_ROUTE,
      "activity_development_review_event_unavailable",
      "#psb-story-live [data-flow-entry='flow.activity-development-review'] #activity-event-unavailable [data-role='event-unavailable']",
    );

    const manifest = {
      phase: "264",
      stage: "after",
      nonce: NONCE,
      captured_at: new Date().toISOString(),
      source_revision: execFileSync("git", ["rev-parse", "HEAD"], { cwd: REPO_ROOT, encoding: "utf8" }).trim(),
      viewport: { width: 1280, height: 900 },
      theme: "light",
      zoom,
      source_hashes: sourceManifest(),
      regions: [activityCapture, invoiceCapture, unavailableCapture],
      historical_absence: [
        {
          step_id: "activity-invoice",
          scenario: "activity_development_review",
          status: "no prior specimen",
          reason: "The prior Activity flow had no invoice step; only the after state is shown for this specimen.",
        },
      ],
    };
    const manifestPath = path.join(evidenceDirectory, "manifest.json");
    fs.writeFileSync(manifestPath, JSON.stringify(manifest, null, 2) + "\n", { flag: "wx" });
    console.log("Phase 264 immutable after manifest: " + path.relative(REPO_ROOT, manifestPath));
    return;
  }

  const activityCapture = await captureViewportRegion(
    page,
    evidenceDirectory,
    "activity-event-detail.png",
    "#psb-story-live [data-flow-entry='flow.activity-development-review'] #event-detail",
    ACTIVITY_ROUTE,
    "activity_development_review",
  );

  await openStory(page, INVOICE_ROUTE);
  const invoiceFlow = page.locator('#psb-story-live [data-flow-entry="flow.invoice-investigation"]');
  await expect(invoiceFlow).toBeVisible();
  await expect(invoiceFlow.locator("#invoice-review")).toContainText("INV-2026-0042");
  await expect(invoiceFlow.locator("#invoice-review .ax-invoice-detail-page")).toBeVisible();

  const invoiceCapture = await captureViewportRegion(
    page,
    evidenceDirectory,
    "invoice-review.png",
    "#psb-story-live [data-flow-entry='flow.invoice-investigation'] #invoice-review",
    INVOICE_ROUTE,
    "invoice_journey",
    "#psb-story-live [data-flow-entry='flow.invoice-investigation'] #invoice-review .ax-detail-back-link",
  );

  const manifest = {
    phase: "264",
    stage: "before",
    nonce: NONCE,
    captured_at: new Date().toISOString(),
    source_revision: execFileSync("git", ["rev-parse", "HEAD"], { cwd: REPO_ROOT, encoding: "utf8" }).trim(),
    viewport: { width: 1280, height: 900 },
    theme: "light",
    zoom,
    source_hashes: sourceManifest(),
    regions: [activityCapture, invoiceCapture],
    historical_absence: [
      {
        step_id: "activity-invoice",
        scenario: "activity_development_review",
        status: "no prior specimen",
        reason: "The existing Activity flow has no invoice step; no before image can truthfully represent that missing specimen.",
      },
    ],
  };
  const manifestPath = path.join(evidenceDirectory, "manifest.json");
  fs.writeFileSync(manifestPath, JSON.stringify(manifest, null, 2) + "\n", { flag: "wx" });
  console.log("Phase 264 immutable baseline manifest: " + path.relative(REPO_ROOT, manifestPath));
});
