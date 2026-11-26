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
const ACCRUE_SHELL_SELECTOR = '#psb-story-live .ax-shell[data-admin-profile="accrue"]';
const INVOICE_ENTRY_SHELL_SELECTOR =
  '#psb-story-live [data-flow-entry="flow.invoice-investigation"] #invoice-entry .ax-shell[data-admin-profile="accrue"]';
const EXPECTED_ACTIVITY_INVOICE_ID = "45dee226-7bd3-4d84-8c5c-7883eb488a9f";
const EXPECTED_ORDINARY_INVOICE_ID = "1974e493-7d34-4c90-b8f7-96bb4eeac1fe";
const NONCE = process.env.PHASE252_E2E_NONCE;
const STAGE = process.env.PHASE264_CAPTURE_STAGE || "before";
const VISUAL_MATRIX = [
  { width: 1280, height: 900, theme: "light" },
  { width: 1280, height: 900, theme: "dark" },
  { width: 390, height: 844, theme: "light" },
  { width: 390, height: 844, theme: "dark" },
];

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

async function assertNoHorizontalOverflow(page, label) {
  const widths = await page.evaluate(() => {
    const elements = [
      ["document", document.documentElement],
      ["body", document.body],
      ["storybook", document.querySelector("#psb-story-live")],
      ["admin-canvas", document.querySelector("#psb-story-live .psb-sandbox.accrue-admin")],
    ];
    return elements.flatMap(([name, element]) =>
      element
        ? [{ name, clientWidth: element.clientWidth, scrollWidth: element.scrollWidth }]
        : [],
    );
  });
  expect(
    widths.filter(({ clientWidth, scrollWidth }) => scrollWidth > clientWidth + 1),
    `${label} has no horizontal page overflow: ${JSON.stringify(widths)}`,
  ).toEqual([]);
}

async function settleViewportTheme(
  page,
  width,
  height,
  theme,
  label,
  shellSelector = ACCRUE_SHELL_SELECTOR,
) {
  await page.setViewportSize({ width, height });
  await page.emulateMedia({ colorScheme: theme, reducedMotion: "reduce" });
  await setSettledThemeForScan(page, theme);
  const visualState = await page.evaluate(() => {
    const sandbox = document.querySelector("#psb-story-live .psb-sandbox.accrue-admin");
    const shell = sandbox?.querySelector('.ax-shell[data-admin-profile="accrue"]');
    const heading = shell?.querySelector(".ax-display, .ax-heading");
    return {
      base: shell ? getComputedStyle(shell).getPropertyValue("--ax-base").trim().toLowerCase() : "",
      background: shell ? getComputedStyle(shell).backgroundColor : "",
      bodyFont: shell ? getComputedStyle(shell).fontFamily : "",
      displayFont: heading ? getComputedStyle(heading).fontFamily : "",
    };
  });
  const profiles = await page.locator(shellSelector).evaluateAll((elements) =>
    elements.map((element) => element.getAttribute("data-admin-profile")),
  );
  expect(profiles.length, `${label} has a rendered Admin shell`).toBeGreaterThan(0);
  expect(profiles.every((profile) => profile === "accrue"), `${label} uses Accrue`).toBe(true);
  expect(visualState.base, `${label} has the settled Accrue palette`).toBe(
    theme === "dark" ? "#17392d" : "#f3eedf",
  );
  expect(visualState.background, `${label} paints the settled Admin surface`).toMatch(/^rgb\(/);
  expect(visualState.bodyFont, `${label} uses the Accrue text face`).toContain("Public Sans");
  expect(visualState.displayFont, `${label} uses the Accrue heading face`).toContain("Besley");
  expect(await page.evaluate(() => document.fonts.check('16px "Public Sans"'))).toBe(true);
  expect(await page.evaluate(() => document.fonts.check('16px "Besley"'))).toBe(true);
  await assertNoHorizontalOverflow(page, label);
}

async function openStory(page, route, shellSelector = ACCRUE_SHELL_SELECTOR) {
  await page.goto(route);
  await waitForStorybook(page);
  const shells = await page.locator(shellSelector).evaluateAll((elements) =>
    elements.map((element) => element.getAttribute("data-admin-profile")),
  );
  expect(shells.length).toBeGreaterThan(0);
  expect(shells.every((profile) => profile === "accrue")).toBe(true);
}

async function captureViewportRegion(
  page,
  directory,
  filename,
  selector,
  route,
  scenario,
  scrollTarget = selector,
  theme = "light",
  alignment = "start",
) {
  const target = page.locator(scrollTarget).first();
  await expect(target).toBeVisible();
  await target.evaluate((element, alignment) => {
    const previousScrollMarginTop = element.style.scrollMarginTop;
    element.style.scrollMarginTop = "80px";
    element.scrollIntoView({ block: alignment, inline: "nearest", behavior: "instant" });
    element.style.scrollMarginTop = previousScrollMarginTop;
  }, alignment);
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
    theme,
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
  if (STAGE === "before") {
    await settleViewportTheme(page, 1280, 900, "light", "Activity before baseline");
  }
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
    const eventCaptures = [];
    const activityInvoiceCaptures = [];
    const unavailableCaptures = [];

    for (const viewport of VISUAL_MATRIX) {
      const visualLabel = `Activity ${viewport.width}x${viewport.height} ${viewport.theme}`;
      await settleViewportTheme(
        page,
        viewport.width,
        viewport.height,
        viewport.theme,
        visualLabel,
      );

      const eventEntry = activityFlow.locator(
        "#activity-overview a[data-static-action='activity-event-handoff']",
      );
      await expect(eventEntry).toBeVisible();
      await expect(eventEntry).toHaveAttribute("href", "#event-detail");
      const eventSource = new URL(await eventEntry.getAttribute("data-source-href"), page.url());
      expect(eventSource.pathname).toMatch(/^\/billing\/events\/[0-9]+$/);
      expect(eventSource.searchParams.get("org")).toBe("storybook-customer-billing");
      expect(eventSource.searchParams.get("return")).toBe(dashboardOrigin);

      await eventEntry.click();
      await expect.poll(() => new URL(page.url()).hash).toBe("#event-detail");
      const invoiceStep = activityFlow.locator("#activity-invoice");
      const invoicePage = invoiceStep.locator(".ax-invoice-detail-page");
      await expect(invoicePage).toContainText("INV-2026-1048");
      await expect(invoicePage).toContainText("Riverside Dental");
      await expect(invoicePage).toContainText("$126.40");
      await expect(invoicePage).toContainText("Paid");
      await expect(invoicePage).not.toContainText("INV-2026-0042");

      const invoiceLink = activityFlow.locator(
        "#event-detail a[data-static-action='activity-invoice-handoff']",
      );
      await expect(invoiceLink).toBeVisible();
      await expect(invoiceLink).toHaveAttribute("href", "#activity-invoice");
      const invoiceSource = new URL(await invoiceLink.getAttribute("data-source-href"), page.url());
      expect(invoiceSource.pathname).toBe(`/billing/invoices/${EXPECTED_ACTIVITY_INVOICE_ID}`);
      expect(invoiceSource.searchParams.get("org")).toBe("storybook-customer-billing");
      expect(invoiceSource.searchParams.get("return_to")).toBe(dashboardOrigin);

      if (viewport.width === 1280 && viewport.theme === "light") {
        eventCaptures.push(
          await captureViewportRegion(
            page,
            evidenceDirectory,
            "activity-event-detail-matched.png",
            "#psb-story-live [data-flow-entry='flow.activity-development-review'] #event-detail",
            ACTIVITY_ROUTE,
            "activity_development_review",
            "#psb-story-live [data-flow-entry='flow.activity-development-review'] #event-detail",
            viewport.theme,
          ),
        );
      }

      await invoiceLink.click();
      await expect.poll(() => new URL(page.url()).hash).toBe("#activity-invoice");
      await assertNoHorizontalOverflow(page, visualLabel);
      const returns = activityFlow.locator(
        "#event-detail article[data-catalog-state='default'] a[data-static-action='activity-return'], #activity-invoice a[data-static-action='activity-return']",
      );
      await expect(returns).toHaveCount(2);
      const returnHrefs = await returns.evaluateAll((elements) =>
        elements.map((element) => ({
          href: element.getAttribute("href"),
          sourceHref: element.getAttribute("data-source-href"),
        })),
      );
      expect(returnHrefs).toEqual([
        { href: "#activity-return", sourceHref: dashboardOrigin },
        { href: "#activity-return", sourceHref: dashboardOrigin },
      ]);
      const handoffs = activityFlow.locator(
        "a[data-static-action='activity-event-handoff'], a[data-static-action='activity-invoice-handoff'], a[data-static-action='activity-return']",
      );
      const bindings = await handoffs.evaluateAll((elements) =>
        elements.flatMap((element) =>
          ["phx-click", "phx-submit", "phx-change"].filter((name) => element.hasAttribute(name)),
        ),
      );
      expect(bindings).toEqual([]);

      if (viewport.width === 1280 && viewport.theme === "light") {
        activityInvoiceCaptures.push(
          await captureViewportRegion(
            page,
            evidenceDirectory,
            "activity-invoice-step.png",
            "#psb-story-live [data-flow-entry='flow.activity-development-review'] #activity-invoice",
            ACTIVITY_ROUTE,
            "activity_development_review_invoice_step",
            "#psb-story-live [data-flow-entry='flow.activity-development-review'] #activity-invoice .ax-invoice-detail-page",
            viewport.theme,
          ),
        );
      }

      const invoiceReturn = activityFlow.locator(
        "#activity-invoice a[data-static-action='activity-return']",
      );
      await invoiceReturn.click();
      await expect.poll(() => new URL(page.url()).hash).toBe("#activity-return");
      await eventEntry.click();
      await expect.poll(() => new URL(page.url()).hash).toBe("#event-detail");
      const eventReturn = activityFlow.locator(
        "#event-detail article[data-catalog-state='default'] a[data-static-action='activity-return']",
      );
      await eventReturn.click();
      await expect.poll(() => new URL(page.url()).hash).toBe("#activity-return");

      const unavailableNavigation = activityFlow.locator(
        "nav[aria-label='Activity investigation steps'] a[href='#activity-event-unavailable']",
      );
      await expect(unavailableNavigation).toBeVisible();
      await unavailableNavigation.click();
      await expect.poll(() => new URL(page.url()).hash).toBe("#activity-event-unavailable");

      const unavailableBranch = activityFlow.locator("#activity-event-unavailable");
      const unavailableMessage = unavailableBranch.locator("[data-role='event-unavailable']");
      await expect(unavailableMessage).toContainText("Event record unavailable");
      await expect(unavailableMessage).toContainText(
        "Its identity and related evidence are unknown until the read succeeds.",
      );
      const unavailableMessageText = await unavailableMessage.innerText();
      expect(unavailableMessageText).not.toContain(eventSource.pathname.split("/").at(-1));
      expect(unavailableMessageText).not.toContain(EXPECTED_ACTIVITY_INVOICE_ID);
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

      const unavailableReturn = unavailableBranch.locator(
        "a[data-static-action='activity-return']",
      );
      await expect(unavailableReturn).toBeVisible();
      await expect(unavailableReturn).toHaveAttribute("href", "#activity-return");
      await expect(unavailableReturn).toHaveAttribute("data-source-href", dashboardOrigin);
      await assertNoHorizontalOverflow(page, `${visualLabel} unavailable Event`);

      if (viewport.width === 1280 && viewport.theme === "light") {
        unavailableCaptures.push(
          await captureViewportRegion(
            page,
            evidenceDirectory,
            "activity-event-unavailable.png",
            "#psb-story-live [data-flow-entry='flow.activity-development-review'] #activity-event-unavailable",
            ACTIVITY_ROUTE,
            "activity_development_review_event_unavailable",
            "#psb-story-live [data-flow-entry='flow.activity-development-review'] #activity-event-unavailable [data-role='event-unavailable']",
            viewport.theme,
          ),
        );
      }
      if (viewport.width === 390 && viewport.theme === "dark") {
        unavailableCaptures.push(
          await captureViewportRegion(
            page,
            evidenceDirectory,
            "activity-event-unavailable-390-dark.png",
            "#psb-story-live [data-flow-entry='flow.activity-development-review'] #activity-event-unavailable",
            ACTIVITY_ROUTE,
            "activity_development_review_event_unavailable",
            "#psb-story-live [data-flow-entry='flow.activity-development-review'] #activity-event-unavailable [data-role='event-unavailable']",
            viewport.theme,
          ),
        );
      }

      await unavailableReturn.click();
      await expect.poll(() => new URL(page.url()).hash).toBe("#activity-return");
      await activityFlow
        .locator("nav[aria-label='Activity investigation steps'] a[href='#activity-overview']")
        .click();
    }

    await openStory(page, INVOICE_ROUTE, INVOICE_ENTRY_SHELL_SELECTOR);
    const invoiceFlow = page.locator('#psb-story-live [data-flow-entry="flow.invoice-investigation"]');
    await expect(invoiceFlow).toBeVisible();
    const invoiceSteps = await invoiceFlow.locator("li[data-flow-step]").evaluateAll((elements) =>
      elements.map((element) => element.id),
    );
    expect(invoiceSteps).toEqual(["invoice-entry", "invoice-review"]);
    const invoiceCaptures = [];
    const invoiceEntryCopies = [];

    for (const viewport of VISUAL_MATRIX) {
      const visualLabel = `Invoice ${viewport.width}x${viewport.height} ${viewport.theme}`;
      await settleViewportTheme(
        page,
        viewport.width,
        viewport.height,
        viewport.theme,
        visualLabel,
        INVOICE_ENTRY_SHELL_SELECTOR,
      );

      const entryStep = invoiceFlow.locator("#invoice-entry");
      const rowLinks = entryStep.locator("a[data-static-action='invoice-entry']");
      const rowLinkInfo = await rowLinks.evaluateAll((elements) =>
        elements.map((element) => ({
          href: element.getAttribute("href"),
          sourceHref: element.getAttribute("data-source-href"),
          visible:
            element.getClientRects().length > 0 &&
            getComputedStyle(element).visibility !== "hidden" &&
            getComputedStyle(element).display !== "none",
        })),
      );
      expect(rowLinkInfo.length).toBeGreaterThan(0);
      const visibleRowLinkIndex = rowLinkInfo.findIndex(({ visible }) => visible);
      expect(visibleRowLinkIndex).toBeGreaterThanOrEqual(0);
      invoiceEntryCopies.push({
        viewport: { width: viewport.width, height: viewport.height, theme: viewport.theme },
        rendered_copies: rowLinkInfo.length,
        visible_copies: rowLinkInfo.filter(({ visible }) => visible).length,
      });
      for (const { href, sourceHref } of rowLinkInfo) {
        expect(href).toBe("#invoice-review");
        const source = new URL(sourceHref, page.url());
        expect(source.pathname).toBe(`/billing/invoices/${EXPECTED_ORDINARY_INVOICE_ID}`);
        expect(source.searchParams.get("org")).toBe("storybook-customer-billing");
        const queueReturn = new URL(source.searchParams.get("return_to"), page.url());
        expect(queueReturn.pathname).toBe("/billing/invoices");
        expect(queueReturn.searchParams.get("org")).toBe("storybook-customer-billing");
        expect(queueReturn.searchParams.get("status")).toBe("open");
        expect(queueReturn.searchParams.has("q")).toBe(false);
      }
      const rowLink = rowLinks.nth(visibleRowLinkIndex);

      await rowLink.click();
      await expect.poll(() => new URL(page.url()).hash).toBe("#invoice-review");
      const detailStep = invoiceFlow.locator("#invoice-review");
      const detailPage = detailStep.locator(".ax-invoice-detail-page");
      await expect(detailPage).toContainText("INV-2026-0042");
      await expect(detailPage).toContainText("Riverside Dental");
      await expect(detailPage).toContainText("$125.00");
      await expect(detailPage).not.toContainText("INV-2026-1048");
      await expect(detailStep).toContainText("Open");

      const detailReturn = detailStep.locator("a[data-static-action='invoice-return']");
      await expect(detailReturn).toHaveAttribute("href", "#invoice-entry");
      const returnSource = new URL(await detailReturn.getAttribute("data-source-href"), page.url());
      expect(returnSource.pathname).toBe("/billing/invoices");
      expect(returnSource.searchParams.get("org")).toBe("storybook-customer-billing");
      expect(returnSource.searchParams.get("status")).toBe("open");
      expect(returnSource.searchParams.has("q")).toBe(false);

      const staticControls = await detailPage
        .locator("[phx-click], [phx-submit], [phx-change], [phx-window-keydown]")
        .count();
      expect(staticControls).toBe(0);
      await assertNoHorizontalOverflow(page, visualLabel);

      if (viewport.width === 1280 && viewport.theme === "light") {
        invoiceCaptures.push(
          await captureViewportRegion(
            page,
            evidenceDirectory,
            "invoice-review-matched.png",
            "#psb-story-live [data-flow-entry='flow.invoice-investigation'] #invoice-review",
            INVOICE_ROUTE,
            "invoice_journey",
            "#psb-story-live [data-flow-entry='flow.invoice-investigation'] #invoice-review .ax-detail-back-link",
            viewport.theme,
          ),
        );
      }
      if (viewport.width === 390 && viewport.theme === "dark") {
        invoiceCaptures.push(
          await captureViewportRegion(
            page,
            evidenceDirectory,
            "invoice-review-390-dark.png",
            "#psb-story-live [data-flow-entry='flow.invoice-investigation'] #invoice-review",
            INVOICE_ROUTE,
            "invoice_journey",
            "#psb-story-live [data-flow-entry='flow.invoice-investigation'] #invoice-review .ax-summary-card",
            viewport.theme,
            "center",
          ),
        );
      }

      await detailReturn.click();
      await expect.poll(() => new URL(page.url()).hash).toBe("#invoice-entry");
      await expect(entryStep).toContainText("INV-2026-0042");
      await assertNoHorizontalOverflow(page, `${visualLabel} returned queue`);
      if (viewport.width === 390 && viewport.theme === "dark") {
        invoiceCaptures.push(
          await captureViewportRegion(
            page,
            evidenceDirectory,
            "invoice-entry-390-dark.png",
            "#psb-story-live [data-flow-entry='flow.invoice-investigation'] #invoice-entry",
            INVOICE_ROUTE,
            "invoice_journey_entry",
            "#psb-story-live [data-flow-entry='flow.invoice-investigation'] #invoice-entry a[data-static-action='invoice-entry']:visible",
            viewport.theme,
            "center",
          ),
        );
      }
    }

    const otherStates = invoiceFlow.locator("details[aria-label='Other invoice states']");
    await otherStates.locator("summary").click();
    const taxFailureLink = otherStates.locator("a[href*='tab=invoice_detail_tax_failure']");
    const missingEvidenceLink = otherStates.locator("a[href*='tab=invoice_detail_missing_evidence']");
    const stateLinks = await otherStates.locator("a[href]").evaluateAll((elements) =>
      elements.map((element) => element.getAttribute("href")),
    );
    expect(stateLinks).toHaveLength(10);
    expect(stateLinks).toEqual(
      expect.arrayContaining([
        expect.stringContaining("invoice_detail_partial_payment"),
        expect.stringContaining("invoice_detail_tax_failure"),
        expect.stringContaining("invoice_detail_missing_evidence"),
        expect.stringContaining("invoice_collection_search"),
        expect.stringContaining("invoice_collection_send_invoice"),
        expect.stringContaining("invoice_collection_filtered_empty"),
        expect.stringContaining("invoice_collection_loading"),
        expect.stringContaining("invoice_collection_long_content"),
        expect.stringContaining("invoice_collection_duplicate_labels"),
        expect.stringContaining("invoice_detail_long_content"),
      ]),
    );
    const taxFailureRoute = new URL(await taxFailureLink.getAttribute("href"), page.url()).toString();
    const missingEvidenceRoute = new URL(
      await missingEvidenceLink.getAttribute("href"),
      page.url(),
    ).toString();

    const taxFailureCaptures = [];
    for (const viewport of VISUAL_MATRIX) {
      const visualLabel = `Invoice tax failure ${viewport.width}x${viewport.height} ${viewport.theme}`;
      await openStory(page, taxFailureRoute);
      await settleViewportTheme(page, viewport.width, viewport.height, viewport.theme, visualLabel);
      const taxFailure = page.locator("#psb-story-live");
      const taxRecoveryPanel = taxFailure.locator(
        ".ax-invoice-detail-page [data-role='tax-risk-panel']",
      );
      await expect(taxFailure).toContainText("Invoice finalization needs tax-location recovery");
      await expect(taxFailure).toContainText("customer_tax_location_invalid");
      await expect(taxFailure).toContainText(
        "Repair the customer tax location, then retry finalization from Accrue.",
      );
      await expect(taxFailure).toContainText("$125.00");
      await expect(
        taxFailure.locator('[data-role="storybook-static-invoice-actions"]'),
      ).toContainText("No invoice action has been taken.");
      await expect(
        taxFailure.locator(
          ".ax-invoice-detail-page [phx-click], " +
            ".ax-invoice-detail-page [phx-submit], " +
            ".ax-invoice-detail-page [phx-change], " +
            ".ax-invoice-detail-page [phx-window-keydown]",
        ),
      ).toHaveCount(0);
      await taxRecoveryPanel.scrollIntoViewIfNeeded();
      await expect(
        taxRecoveryPanel.getByText("customer_tax_location_invalid", { exact: false }),
      ).toBeInViewport();
      await expect(
        taxRecoveryPanel.getByText(
          "This view reflects local invoice state only. Repair the customer tax location, then retry finalization from Accrue.",
          { exact: true },
        ),
      ).toBeInViewport();
      await assertNoHorizontalOverflow(page, visualLabel);
      if (viewport.width === 1280 && viewport.theme === "light") {
        taxFailureCaptures.push(
          await captureViewportRegion(
            page,
            evidenceDirectory,
            "invoice-tax-failure.png",
            "#psb-story-live .psb-sandbox.accrue-admin .ax-invoice-detail-page [data-role='tax-risk-panel']",
            new URL(taxFailureRoute).pathname + new URL(taxFailureRoute).search,
            "invoice_detail_tax_failure",
            "#psb-story-live .psb-sandbox.accrue-admin .ax-invoice-detail-page [data-role='tax-risk-panel']",
            viewport.theme,
          ),
        );
      }
      if (viewport.width === 390 && viewport.theme === "dark") {
        taxFailureCaptures.push(
          await captureViewportRegion(
            page,
            evidenceDirectory,
            "invoice-tax-failure-390-dark.png",
            "#psb-story-live .psb-sandbox.accrue-admin .ax-invoice-detail-page [data-role='tax-risk-panel']",
            new URL(taxFailureRoute).pathname + new URL(taxFailureRoute).search,
            "invoice_detail_tax_failure",
            "#psb-story-live .psb-sandbox.accrue-admin .ax-invoice-detail-page [data-role='tax-risk-panel']",
            viewport.theme,
          ),
        );
      }
    }

    for (const viewport of VISUAL_MATRIX) {
      const visualLabel = `Invoice missing evidence ${viewport.width}x${viewport.height} ${viewport.theme}`;
      await openStory(page, missingEvidenceRoute);
      await settleViewportTheme(page, viewport.width, viewport.height, viewport.theme, visualLabel);
      const missingEvidence = page.locator("#psb-story-live");
      await expect(missingEvidence).toContainText(
        "Invoice activity was not loaded for this example.",
      );
      await expect(missingEvidence).toContainText("unknown");
      await assertNoHorizontalOverflow(page, visualLabel);
    }

    const activityLongContentRoute = `${STORY_ROOT}/pages/activity_development?tab=screen_activity_development_dashboard_long_content`;
    await openStory(page, activityLongContentRoute);
    await settleViewportTheme(page, 390, 844, "dark", "Activity long-content narrow dark");
    const activityLongContent = page.locator(
      "#psb-story-live .psb-sandbox.accrue-admin [data-catalog-state='long_content']",
    );
    await expect(activityLongContent).toBeVisible();
    await expect(activityLongContent).toContainText("Recent activity");
    const activityStressCapture = await captureViewportRegion(
      page,
      evidenceDirectory,
      "activity-long-content-390-dark.png",
      "#psb-story-live .psb-sandbox.accrue-admin [data-catalog-state='long_content']",
      activityLongContentRoute,
      "activity_dashboard_long_content",
      "#psb-story-live .psb-sandbox.accrue-admin [data-catalog-state='long_content']",
      "dark",
    );

    const invoiceLongContentRoute = `${STORY_ROOT}/pages/billing_records?tab=invoice_collection_long_content`;
    await openStory(page, invoiceLongContentRoute);
    await settleViewportTheme(page, 390, 844, "dark", "Invoice long-content narrow dark");
    const invoiceLongContent = page.locator(
      "#psb-story-live .psb-sandbox.accrue-admin [data-catalog-state='long_content']",
    );
    await expect(invoiceLongContent).toBeVisible();
    await expect(invoiceLongContent).toContainText("INV-2026-0042");
    const invoiceStressCapture = await captureViewportRegion(
      page,
      evidenceDirectory,
      "invoice-long-content-390-dark.png",
      "#psb-story-live .psb-sandbox.accrue-admin [data-catalog-state='long_content']",
      invoiceLongContentRoute,
      "invoice_collection_long_content",
      "#psb-story-live .psb-sandbox.accrue-admin [data-catalog-state='long_content']",
      "dark",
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
      viewport_theme_matrix: VISUAL_MATRIX,
      invoice_entry_copies: invoiceEntryCopies,
      source_hashes: sourceManifest(),
      regions: [
        ...eventCaptures,
        ...activityInvoiceCaptures,
        ...unavailableCaptures,
        ...invoiceCaptures,
        ...taxFailureCaptures,
        activityStressCapture,
        invoiceStressCapture,
      ],
      historical_absence: [
        {
          step_id: "activity-invoice",
          scenario: "activity_development_review",
          status: "no prior specimen",
          reason: "The prior Activity flow had no invoice step; only the after state is shown for this specimen.",
        },
        {
          step_id: "invoice-detail-journey",
          scenario: "invoice_journey",
          status: "same route and record identity; viewport framing differs",
          reason:
            "The baseline shares route, scenario, invoice, owner, target selector, viewport, theme and zoom. " +
            "It is not composition-matched: the baseline begins around line items while the after view includes the summary card because the Storybook flow adds a heading and introduction. " +
            "The baseline also predates the filtered queue handoff and ordinary-job copy.",
        },
        {
          step_id: "tax-failure",
          scenario: "invoice_detail_tax_failure",
          status: "no prior Phase 264 failure capture",
          reason: "The new image shows the reachable failure branch after the ordinary invoice flow added its state disclosure.",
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

  await openStory(page, INVOICE_ROUTE, INVOICE_ENTRY_SHELL_SELECTOR);
  await settleViewportTheme(
    page,
    1280,
    900,
    "light",
    "Invoice before baseline",
    INVOICE_ENTRY_SHELL_SELECTOR,
  );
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
