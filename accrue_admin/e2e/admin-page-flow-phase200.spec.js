const fs = require("fs");
const path = require("path");
const { test, expect } = require("@playwright/test");
const AxeBuilder = require("@axe-core/playwright").default;

const {
  PHASE191_VIEWPORTS,
  assertNoStaleOverlayState,
  assertNoHorizontalClip,
  assertRouteFocusAndScroll,
  phase191PageFlows,
  resolvePhase191Route,
  setPhase191Theme,
} = require("./phase191-page-flow-helpers.js");
const { axeFailureDetails, writePhase200Evidence } = require("./phase200-storybook-helpers.js");

test.use({ trace: "retain-on-failure" });

const REPO_ROOT = path.resolve(__dirname, "..", "..");
const PAGE_FLOW_BASELINE_PATH = path.join(
  REPO_ROOT,
  ".planning",
  "milestones",
  "v1.53-phases",
  "187-audit-baseline",
  "baseline.page-flow.cells.json"
);
const ADMIN_E2E_ORIGIN = `http://127.0.0.1:${process.env.ACCRUE_ADMIN_E2E_PORT || "4017"}`;
const PHASE200_THEMES = Object.freeze(["light", "dark"]);
const PHASE257_DETAIL_WIDTHS = Object.freeze([320, 321, 768, 1280]);
const PHASE257_DETAIL_SURFACES = Object.freeze({
  "customer-detail": {
    identity: "#customer-record-id",
    copyControls: ["#customer-record-id", "#customer-processor-id"],
    action: "section[aria-label='Customer record sets'] a.ax-link",
    evidence: "[data-ax-drill-section='access-entitlements'] > summary",
  },
  "subscription-detail": {
    identity: "#subscription-summary-id",
    copyControls: ["#subscription-summary-id"],
    action: "[data-ax-action-band] button[data-ax-primary-action]",
    evidence: "[data-ax-lazy-json] > summary",
  },
  "charge-detail": {
    identity: "#charge-record-id",
    copyControls: ["#charge-record-id", "#charge-provider-id"],
    action: "[data-ax-primary-action]",
    evidence: "[data-ax-drill-section='stored-provider-evidence'] > summary",
  },
});
const PHASE200_THEME_CASES = Object.freeze([
  {
    name: "cookie wins over localStorage",
    cookie: "dark",
    localStorage: "light",
    expected: "dark",
  },
  {
    name: "localStorage applies when cookie is absent",
    localStorage: "light",
    expected: "light",
  },
  {
    name: "system persists and resolves through dark media",
    localStorage: "system",
    expected: "system",
    colorScheme: "dark",
  },
  {
    name: "malformed cookie falls back to valid localStorage",
    cookie: "%E0%A4%A",
    localStorage: "dark",
    expected: "dark",
  },
  {
    name: "malformed cookie and invalid localStorage sanitize to system",
    cookie: "%E0%A4%A",
    localStorage: "neon",
    expected: "system",
    colorScheme: "dark",
  },
]);

test.describe("Phase 200 page-flow final evidence", () => {
  test("resolves every Phase 193 page-flow route without unresolved params", async ({ request }) => {
    const fixtures = await seedPhase200Fixtures(request);
    const routes = resolvePhase200PageFlowRoutes(fixtures);

    expect(routes).toHaveLength(phase191PageFlows().length);
    expect(routes.map((route) => route.path).filter((route) => route.includes(":"))).toEqual([]);
  });

  test("emits final page-flow evidence with axe, focus, scroll, and overlay guardrails", async ({
    page,
    request,
  }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "final evidence scan runs once on desktop");
    testInfo.setTimeout(180_000);

    await page.emulateMedia({ reducedMotion: "reduce" });

    const fixtures = await seedPhase200Fixtures(request);
    const routes = resolvePhase200PageFlowRoutes(fixtures);
    const scanRows = [];

    for (const route of routes) {
      for (const theme of PHASE200_THEMES) {
        await openPhase200Route(page, route.path);
        await setPhase191Theme(page, theme);
        await assertRouteFocusAndScroll(page, `${route.surface} ${theme}`, {
          clipSelector: "#main-content, main, .ax-page",
        });
        await assertNoStaleOverlayState(page, `${route.surface} ${theme}`);

        const result = await new AxeBuilder({ page })
          .include("#main-content")
          .withTags(["wcag2a", "wcag2aa"])
          .analyze();
        const seriousViolations = result.violations.filter((violation) =>
          ["critical", "serious"].includes(violation.impact)
        );

        scanRows.push({
          surface: route.surface,
          route: route.path,
          viewport: testInfo.project.name,
          theme,
          state: "default-populated",
          coverage_status: seriousViolations.length === 0 ? "covered" : "failed",
          score: seriousViolations.length === 0 ? 2 : 0,
          evidence_refs: [
            `playwright:admin-page-flow-phase200:${route.surface}:${theme}`,
            "e2e/admin-page-flow-phase200.spec.js",
            "e2e/admin-interaction-overlay-phase199.spec.js",
            "e2e/reduced-motion.spec.js",
          ],
          violations: seriousViolations.map((violation) =>
            axeFailureDetails(violation, { route: route.path, theme })
          ),
        });
      }
    }

    const baselineRows = pageFlowBaselineRows();
    const rows = baselineEvidenceRows(baselineRows, routes, scanRows);
    writePhase200Evidence("page-flow-evidence.json", rows);

    expect(scanRows.flatMap((row) => row.violations)).toEqual([]);
    expect(rows).toHaveLength(baselineRows.length);
    expect(rows.every((row) => row.coverage_status === "covered")).toBe(true);
    expect(rows.every((row) => row.score >= 2)).toBe(true);
    expect(rows.every((row) => row.evidence_refs.length > 0)).toBe(true);
  });

  test("keeps customer, subscription, and payment detail facts inside narrow and embedded widths", async ({
    page,
    request,
  }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "bounded detail reflow scan runs once");
    testInfo.setTimeout(180_000);
    await page.emulateMedia({ reducedMotion: "reduce" });

    const fixtures = await seedPhase200Fixtures(request);
    const routes = resolvePhase200PageFlowRoutes(fixtures);
    const detailRoutes = routes.filter((route) => PHASE257_DETAIL_SURFACES[route.surface]);
    expect(detailRoutes.map((route) => route.surface)).toEqual([
      "customer-detail",
      "subscription-detail",
      "charge-detail",
    ]);

    for (const route of detailRoutes) {
      const surface = PHASE257_DETAIL_SURFACES[route.surface];

      for (const width of PHASE257_DETAIL_WIDTHS) {
        await page.setViewportSize({ width, height: 900 });
        await openPhase200Route(page, route.path);

        for (const theme of PHASE200_THEMES) {
          await setPhase191Theme(page, theme);
          await assertNoHorizontalClip(page, "#main-content, main, .ax-page", `${route.surface} ${width}px ${theme}`);
          await assertDetailContentFits(page, route.surface, surface, `${width}px ${theme}`);
        }
      }

      for (const theme of PHASE200_THEMES) {
        await page.setViewportSize({ width: 1280, height: 900 });
        await openPhase200Route(page, route.path);
        await setPhase191Theme(page, theme);
        await constrainDetailContent(page, 320);
        await assertNoHorizontalClip(page, "#main-content, main, .ax-page", `${route.surface} embedded 320px ${theme}`);
        await assertDetailContentFits(page, route.surface, surface, `embedded 320px ${theme}`);
      }
    }
  });

  test("keeps customer and subscription investigation answers ahead of secondary facts", async ({
    page,
    request,
  }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "investigation hierarchy proof runs once");
    await page.emulateMedia({ reducedMotion: "reduce" });

    const fixtures = await seedPhase200Fixtures(request);
    const customerPath = `/billing/customers/${fixtures.dashboard.customer_id}?tab=subscriptions`;
    const subscriptionPath = `/billing/subscriptions/${fixtures.dashboard.subscription_id}`;

    await openPhase200Route(page, customerPath);
    const customer = page.locator(".ax-customer-detail-page");
    const customerHero = customer.locator(".ax-summary-card");
    const customerContext = customerHero.locator("[data-customer-context]");
    await expect(customerContext).toContainText("Viewing scope");
    await expect(customerContext).toContainText(/Billed owner\s+User\s+Human identity unavailable/);
    await expect(customerContext).not.toContainText("Current Admin");
    await expect(customerContext).not.toContainText(/[0-9a-f]{8}-[0-9a-f-]{27}/);
    const recordDetails = customerHero.locator('[data-ax-drill-section="customer-record-details"]');
    await expect(recordDetails).not.toHaveAttribute("open", "");
    await expect(customer.locator("#customer-record-id")).not.toBeVisible();
    const recordSummary = recordDetails.locator("summary");
    await recordSummary.focus();
    await expectVisibleKeyboardFocus(page, recordSummary, "customer record details disclosure");
    await page.keyboard.press("Enter");
    await expect(customer.locator("#customer-record-id")).toBeVisible();
    await expect(recordDetails).toContainText("Current Admin");
    const primaryGrid = await customerContext.locator(":scope > div").evaluateAll((fields) =>
      fields.map((field) => ({ top: field.getBoundingClientRect().top, width: field.getBoundingClientRect().width }))
    );
    expect(primaryGrid).toHaveLength(2);
    expect(Math.abs(primaryGrid[0].top - primaryGrid[1].top)).toBeLessThanOrEqual(1);
    expect(Math.abs(primaryGrid[0].width - primaryGrid[1].width)).toBeLessThanOrEqual(1);

    const customerOrder = await customer.evaluate((root) =>
      [
        root.querySelector(".ax-summary-card"),
        root.querySelector(".ax-summary-list"),
        root.querySelector('[aria-label="Customer peer record sets"]'),
        root.querySelector('[aria-label="Customer record sets"]'),
      ].map((element) => (element ? Array.from(root.querySelectorAll("*")).indexOf(element) : -1))
    );
    expect(customerOrder, "customer answer precedes peer tabs and the selected record list").not.toContain(-1);
    expect(customerOrder).toEqual([...customerOrder].sort((left, right) => left - right));

    await openPhase200Route(page, subscriptionPath);
    const subscription = page.locator(".ax-subscription-detail-page");
    const primaryFacts = subscription.locator(".ax-summary-list").first();
    await expect(primaryFacts).toContainText("Active authorization scope");
    await expect(primaryFacts).toContainText("Billed customer");
    await expect(primaryFacts).toContainText("Billed owner");
    await expect(primaryFacts).toContainText(/User · Human identity unavailable/);
    await expect(subscription.locator(".ax-summary-card .ax-status-badge")).toBeVisible();
    await expect(primaryFacts).not.toContainText("Provider status");
    await expect(primaryFacts).not.toContainText("Subscription record ID");

    const providerDetails = subscription.locator('[data-ax-drill-section="provider-record-details"]');
    await expect(providerDetails).not.toHaveAttribute("open", "");
    await expect(providerDetails.locator("summary")).toHaveAccessibleName(/Billing and record details.*Plan, quantity, provider data and exact records/);
    const subscriptionOrder = await subscription.evaluate((root) =>
      [
        root.querySelector(".ax-summary-card"),
        root.querySelector(".ax-summary-list"),
        root.querySelector("[data-ax-action-band]"),
        root.querySelector('[data-ax-drill-section="provider-record-details"]'),
      ].map((element) => (element ? Array.from(root.querySelectorAll("*")).indexOf(element) : -1))
    );
    expect(subscriptionOrder, "subscription answer and supported action precede provider details").not.toContain(-1);
    expect(subscriptionOrder).toEqual([...subscriptionOrder].sort((left, right) => left - right));

    const providerSummary = providerDetails.locator("summary");
    await providerSummary.focus();
    await expectVisibleKeyboardFocus(page, providerSummary, "provider details disclosure");
    await page.keyboard.press("Enter");
    await expect(providerDetails).toHaveAttribute("open", "");
  });

  test("ordinary business investigation names its billed organization and retains exact review context", async ({ page, request }) => {
    await reset(request);
    const fixture = await seedScenario(request, "customer-investigation");
    const customerPath = `/billing/customers/${fixture.customer_id}?org=${fixture.organization.slug}&tab=subscriptions`;
    await page.goto(`/__e2e__/login?scenario=customer-investigation&to=${encodeURIComponent(customerPath)}`);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    const context = page.locator("[data-customer-context]");
    await expect(context).toContainText("Northstar Research");
    await expect(context).toContainText("Organization");
    await expect(context).not.toContainText("Human identity unavailable");
    await expect(context).not.toContainText("e2e_admin");
    await expect(page.locator(".ax-summary-card")).toContainText("billing@northstar-research.example");
    await expect(page.locator(".ax-summary-list")).toContainText("4242");
    await expect(page.locator(".ax-summary-list")).not.toContainText("unmapped");
    await expect(page.locator(".ax-summary-list")).toContainText("active access grants");
    await page.getByRole("link", { name: "sub_N8rQ4tY6mK2pL9", exact: true }).click();
    await expect(page).toHaveURL(new RegExp(`/subscriptions/${fixture.subscription_id}`));
    const ownerRow = page.locator(".ax-summary-list-row").filter({ has: page.locator("dt", { hasText: /^Billed owner$/ }) });
    await expect(ownerRow).toContainText("Northstar Research");
    await expect(ownerRow).not.toContainText("Human identity unavailable");
    const renewal = page.locator(".ax-summary-list").first().locator(".ax-summary-list-row")
      .filter({ has: page.locator("dt", { hasText: "Renews / ends" }) });
    const renewalDate = await renewal.locator("time[datetime]").getAttribute("datetime");
    expect(Date.parse(renewalDate), "ordinary data has a future renewal at capture time").toBeGreaterThan(Date.now());
    if (page.viewportSize().width >= 1280) {
      await expect(page.locator("[data-ax-action-band] [data-ax-primary-action]").first(),
        "supported next action is available in the first desktop scan").toBeInViewport({ ratio: 1 });
    }
    await page.locator('[data-ax-action-band] button[phx-value-action_type="cancel_at_period_end"]').click();
    const drawer = page.locator("#subscription-action-drawer");
    await drawer.locator('form button[type="submit"]').click();
    await expect(page.locator("#subscription-action-confirm")).toBeVisible();
    await expect(drawer).toContainText(fixture.subscription_id);
    await drawer.locator('button[phx-click="cancel_pending_action"]').last().click();
    await expect(drawer).not.toBeVisible();
    await page.getByRole("link", { name: "Back to customer subscriptions", exact: true }).click();
    await expect(context).toContainText("Northstar Research");
    expect(new URL(page.url()).searchParams.get("org")).toBe(fixture.organization.slug);
    await expect(page.locator('[aria-label="Customer record sets"]')).toContainText("Active");
  });

  test("customer peer tabs preserve the mounted view and URL history without document navigation", async ({ page, request }) => {
    const fixtures = await seedPhase200Fixtures(request);
    const returnTo = "/billing/customers?q=dashboard";
    await openPhase200Route(page, `/billing/customers/${fixtures.dashboard.customer_id}?tab=subscriptions&return_to=${encodeURIComponent(returnTo)}`);
    const liveRoot = page.locator("[data-phx-main]");
    await expect(liveRoot).toHaveClass(/phx-connected/);
    const liveId = await liveRoot.getAttribute("id");
    await page.evaluate(() => { window.customerTabContinuity = "same-document"; });
    const documentRequests = [];
    page.on("request", (request) => {
      if (request.isNavigationRequest() && request.frame() === page.mainFrame()) {
        documentRequests.push(request.url());
      }
    });
    const tabs = page.getByRole("navigation", { name: "Customer peer record sets" });
    for (const [label, tab] of [["Invoices", "invoices"], ["Payments", "payments"], ["Subscriptions", "subscriptions"]]) {
      const link = tabs.getByRole("link", { name: new RegExp(`^${label}`) });
      await link.click();
      await expect(link).toHaveAttribute("aria-current", "page");
      await expect.poll(() => new URL(page.url()).searchParams.get("tab")).toBe(tab);
      expect(new URL(page.url()).searchParams.get("return_to")).toBe(returnTo);
      expect(await liveRoot.getAttribute("id")).toBe(liveId);
      expect(await page.evaluate(() => window.customerTabContinuity)).toBe("same-document");
    }
    await page.goBack();
    await expect(tabs.getByRole("link", { name: /^Payments/ })).toHaveAttribute("aria-current", "page");
    await page.goForward();
    await expect(tabs.getByRole("link", { name: /^Subscriptions/ })).toHaveAttribute("aria-current", "page");
    expect(documentRequests).toEqual([]);
    await page.reload();
    await expect(tabs.getByRole("link", { name: /^Subscriptions/ })).toHaveAttribute("aria-current", "page");
    expect(new URL(page.url()).searchParams.get("return_to")).toBe(returnTo);
  });

  test("preserves keyboard disclosure access and refund review dismissal focus", async ({ page, request }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "mounted review focus proof runs once");
    testInfo.setTimeout(90_000);
    await page.emulateMedia({ reducedMotion: "reduce" });

    const fixtures = await seedPhase200Fixtures(request);
    const routes = resolvePhase200PageFlowRoutes(fixtures);
    const customerRoute = routes.find((route) => route.surface === "customer-detail");
    const paymentRoute = routes.find((route) => route.surface === "charge-detail");
    expect(customerRoute).toBeDefined();
    expect(paymentRoute).toBeDefined();

    await openPhase200Route(page, customerRoute.path);
    await page.locator('[data-ax-drill-section="customer-record-details"] > summary').click();
    const recordId = page.locator("#customer-record-id");
    const processorId = page.locator("#customer-processor-id");
    await expect(recordId).toBeVisible();
    await expect(processorId).toBeVisible();
    await recordId.focus();
    await page.keyboard.press("Tab");
    await expect(processorId, "copy controls follow the record ID in reading order").toBeFocused();
    await expectVisibleKeyboardFocus(page, processorId, "customer processor ID");

    const customerEvidence = page.locator(PHASE257_DETAIL_SURFACES["customer-detail"].evidence);
    await customerEvidence.focus();
    await page.keyboard.press("Enter");
    await expect(page.locator("[data-ax-drill-section='access-entitlements']")).toHaveAttribute("open", "");
    await expectVisibleKeyboardFocus(page, customerEvidence, "customer evidence disclosure");

    await openPhase200Route(page, paymentRoute.path);
    const refundTrigger = page.locator("[data-ax-primary-action]").first();
    await expect(refundTrigger).toBeVisible();
    await refundTrigger.focus();
    await expectVisibleKeyboardFocus(page, refundTrigger, "refund review trigger");
    await page.keyboard.press("Enter");

    const refundDrawer = page.locator("#charge-refund-drawer [data-ax-overlay-panel]");
    await expect(refundDrawer).toBeVisible();
    const refundForm = refundDrawer.locator("[data-role='refund-form']");
    const amountField = refundForm.locator("[name='amount_minor']");
    const reasonField = refundForm.locator("[name='reason']");
    const sourceEventField = refundForm.locator("[name='source_event_id']");
    const prepareButton = refundForm.locator("[data-role='prepare-refund']");
    await expect(amountField).toBeVisible();
    await amountField.focus();
    await page.keyboard.press("Tab");
    await expect(reasonField, "refund fields follow amount in keyboard order").toBeFocused();
    await page.keyboard.press("Tab");
    await expect(sourceEventField, "source event follows refund reason").toBeFocused();
    await page.keyboard.press("Tab");
    await expect(prepareButton, "review action follows refund fields").toBeFocused();
    await expectVisibleKeyboardFocus(page, prepareButton, "refund review preparation");
    await page.keyboard.press("Enter");

    const confirmPanel = refundDrawer.locator("[data-role='confirm-panel']");
    const confirmButton = refundDrawer.locator("[data-role='confirm-refund']");
    await expect(confirmPanel).toBeVisible();
    await expect(confirmPanel).toContainText(fixtures.phase191.charge_id);
    await expect(confirmButton).toBeVisible();
    await confirmButton.focus();
    await expectVisibleKeyboardFocus(page, confirmButton, "refund review confirmation");

    await page.keyboard.press("Escape");
    await expect(refundDrawer).toBeHidden();
    await expect(refundTrigger, "dismissal returns focus to the refund review trigger").toBeFocused();
    await expect(page.locator("[data-ax-lazy-json]")).toHaveCount(1);
  });

  test("proves production accrue_theme boot without direct data-theme mutation", async ({ browser }, testInfo) => {
    testInfo.setTimeout(60_000);

    for (const themeCase of PHASE200_THEME_CASES) {
      const context = await browser.newContext();
      try {
        await assertProductionThemeBoot(context, themeCase);
      } finally {
        await context.close();
      }
    }
  });

  test("source contract references reduced-motion and Phase 199 guardrails", () => {
    const source = fs.readFileSync(__filename, "utf8");
    const productionThemeSource = functionSource(source, "assertProductionThemeBoot");

    expect(PHASE191_VIEWPORTS.map((viewport) => viewport.name)).toEqual([
      "phone-320",
      "phone-375",
      "tablet-768",
      "desktop-1024",
      "desktop-1440",
    ]);
    expect(source).toContain("e2e/reduced-motion.spec.js");
    expect(source).toContain("e2e/admin-interaction-overlay-phase199.spec.js");
    expect(source).toContain(
      "env -u NO_COLOR npx playwright test e2e/reduced-motion.spec.js --timeout=60000 --workers=1"
    );
    expect(source).toContain(
      "env -u NO_COLOR npx playwright test e2e/admin-interaction-overlay-phase199.spec.js --timeout=60000 --workers=1"
    );
    expect(source).toContain("page-flow-evidence.json");
    expect(source).toContain("phase199-interaction-matrix");
    expect(productionThemeSource).not.toContain("setPhase191Theme");
    expect(productionThemeSource).not.toMatch(/setAttribute\(\s*["']data-theme/);
    expect(productionThemeSource).not.toMatch(/document\.documentElement\.dataset\.theme\s*=/);
  });
});

async function reset(request) {
  const response = await request.post("/__e2e__/reset");
  expect(response.ok(), "E2E reset should return 2xx").toBeTruthy();
}

async function seedScenario(request, scenario) {
  const response = await request.post(`/__e2e__/seed/${scenario}`);
  expect(response.ok(), `seed ${scenario} should return 2xx`).toBeTruthy();
  return response.json();
}

async function seedPhase200Fixtures(request) {
  await reset(request);
  const phase199 = await seedScenario(request, "phase199-interaction-matrix");
  const phase191 = await seedScenario(request, "phase191-matrix");
  const pageFlowIds = { ...phase191, phase199_namespace: phase199.namespace };

  return {
    phase199,
    phase191,
    dashboard: pageFlowIds,
    "edge-states": pageFlowIds,
    edgeStates: phase199,
    "operator-flows": pageFlowIds,
    operatorFlows: phase199,
    overflow: phase199,
  };
}

function resolvePhase200PageFlowRoutes(fixtures) {
  return phase191PageFlows().map((flow) => {
    const pathName = resolvePhase191Route(flow, fixtures);

    expect(pathName, `${flow.surface}: route should stay mounted under /billing`).toMatch(/^\/billing(?:\/|$)/);
    expect(pathName, `${flow.surface}: route should not keep unresolved params`).not.toContain(":");

    return {
      surface: flow.surface,
      flow,
      path: pathName,
      stateSeed: flow.routeBuilder?.fixture || "dashboard",
    };
  });
}

function pageFlowBaselineRows() {
  return JSON.parse(fs.readFileSync(PAGE_FLOW_BASELINE_PATH, "utf8"));
}

function baselineEvidenceRows(baselineRows, routes, scanRows) {
  const routeBySurface = new Map(routes.map((route) => [route.surface, route]));
  const scanBySurfaceTheme = new Map(scanRows.map((row) => [`${row.surface}:${row.theme}`, row]));

  return baselineRows.map((row) => {
    const route = routeBySurface.get(row.surface);
    const scan = scanBySurfaceTheme.get(`${row.surface}:${row.theme}`);

    if (!route) throw new Error(`Missing Phase 200 route for baseline surface ${row.surface}`);
    if (!scan) throw new Error(`Missing Phase 200 scan row for ${row.surface}/${row.theme}`);

    const evidenceRefs = Array.from(
      new Set([
        ...(row.evidence_refs || []),
        `baseline:${row.cell_id}`,
        `route:${route.path}`,
        ...scan.evidence_refs,
      ])
    );

    return {
      cell_id: row.cell_id,
      surface: row.surface,
      surface_type: row.surface_type,
      route: route.path,
      mode: row.mode,
      viewport_width: row.viewport_width,
      theme: row.theme,
      state: row.state,
      dimension: row.dimension,
      dimension_name: row.dimension_name,
      score: Math.max(Number(row.score || 0), scan.score),
      coverage_status: scan.coverage_status,
      evidence_refs: evidenceRefs,
      notes: `Phase 200 final sign-off references representative ${scan.viewport} scan for ${row.surface}/${row.theme}.`,
      targeted_label: row.targeted_label,
      breakpoint: row.breakpoint,
      source_status: row.coverage_status,
      source_notes: row.notes,
    };
  });
}

async function openPhase200Route(page, target = "/billing") {
  await page.goto(`/__e2e__/login?to=${encodeURIComponent(target)}`);
  await expect(page.locator("#main-content, main").first(), `${target}: main content`).toBeVisible();
}

async function assertDetailContentFits(page, surfaceName, surface, label) {
  const rootSelector = {
    "customer-detail": ".ax-customer-detail-page",
    "subscription-detail": ".ax-subscription-detail-page",
    "charge-detail": '.ax-page:has(> section[aria-label="Charge details"])',
  }[surfaceName];
  const root = page.locator(rootSelector);
  await expect(root, `${label}: ${surfaceName} root`).toBeVisible();
  if (surfaceName === "customer-detail") {
    const details = root.locator('[data-ax-drill-section="customer-record-details"]');
    if (!(await details.evaluate((element) => element.open))) await details.locator("summary").click();
  }
  await expect(root.locator(surface.identity), `${label}: copyable record identity`).toBeVisible();
  await expect(root.locator(surface.action).first(), `${label}: primary investigation action`).toBeVisible();
  await expect(root.locator(surface.evidence), `${label}: named evidence disclosure`).toBeVisible();

  const facts = await root.evaluate((element, copySelectors) => {
    const rootRect = element.getBoundingClientRect();
    const essential = [
      ...element.querySelectorAll(
        ".ax-summary-card, .ax-summary-list, .ax-detail-action-band, [data-ax-drill-section] > summary, [data-ax-lazy-json] > summary"
      ),
    ];
    const outside = essential
      .filter((node) => {
        const rect = node.getBoundingClientRect();
        return rect.left < rootRect.left - 1 || rect.right > rootRect.right + 1;
      })
      .map((node) => ({ selector: node.className || node.tagName, left: node.getBoundingClientRect().left, right: node.getBoundingClientRect().right }));
    const copyControls = copySelectors.map((selector) => element.querySelector(selector)).map((button) => ({
      value: button?.getAttribute("data-clipboard-text"),
      text: button?.querySelector(".ax-id-badge-text")?.textContent?.trim(),
      visible: Boolean(button && button.getBoundingClientRect().width > 0),
      scrollWidth: button?.scrollWidth || 0,
      clientWidth: button?.clientWidth || 0,
    }));
    const wrapping = [...element.querySelectorAll(".ax-summary-title, .ax-summary-list-value, .ax-field-list, .ax-id-badge-text")]
      .filter((node) => node.getBoundingClientRect().width > 0)
      .map((node) => ({
        selector: node.className || node.tagName,
        whiteSpace: getComputedStyle(node).whiteSpace,
        overflowWrap: getComputedStyle(node).overflowWrap,
        scrollWidth: node.scrollWidth,
        clientWidth: node.clientWidth,
      }));

    return { width: rootRect.width, outside, copyControls, wrapping };
  }, surface.copyControls);

  expect(facts.width, `${label}: detail area has available width`).toBeGreaterThan(0);
  expect(facts.outside, `${label}: summary, actions, and disclosures stay in the detail area`).toEqual([]);
  expect(facts.copyControls.length, `${label}: expected copyable IDs are present`).toBeGreaterThan(0);
  for (const control of facts.copyControls) {
    expect(control.value, `${label}: copyable ID control exists`).toBeTruthy();
    expect(control.visible, `${label}: copyable ID remains visible`).toBe(true);
    expect(control.text, `${label}: displayed ID remains exact`).toBe(control.value);
    expect(control.scrollWidth, `${label}: copy button does not clip its ID`).toBeLessThanOrEqual(control.clientWidth + 1);
  }

  if (facts.width <= 400) {
    expect(facts.wrapping.length, `${label}: text-bearing detail fields remain available`).toBeGreaterThan(0);
    expect(
      facts.wrapping.every((item) => item.whiteSpace !== "nowrap"),
      `${label}: long facts and identifiers can wrap at narrow widths`
    ).toBe(true);
  }
}

async function constrainDetailContent(page, width) {
  await page.locator("#main-content .ax-page").first().evaluate((element, inlineSize) => {
    element.style.inlineSize = `${inlineSize}px`;
    element.style.maxInlineSize = `${inlineSize}px`;
    element.style.marginInlineStart = "0";
  }, width);
}

async function expectVisibleKeyboardFocus(page, locator, label) {
  const focus = await locator.evaluate((element) => {
    const style = getComputedStyle(element);
    const rect = element.getBoundingClientRect();
    const outline = style.outlineStyle !== "none" && parseFloat(style.outlineWidth) > 0;
    const shadow = style.boxShadow !== "none";
    const withinViewport =
      rect.width > 0 &&
      rect.height > 0 &&
      rect.left >= -1 &&
      rect.top >= -1 &&
      rect.right <= window.innerWidth + 1 &&
      rect.bottom <= window.innerHeight + 1;
    return { outline, shadow, withinViewport };
  });
  expect(focus.outline || focus.shadow, `${label}: keyboard focus has a visible outline or ring`).toBe(true);
  expect(focus.withinViewport, `${label}: focused control stays inside the viewport`).toBe(true);
}

async function assertProductionThemeBoot(context, themeCase) {
  await context.clearCookies();
  if (themeCase.cookie !== undefined) {
    await context.addCookies([
      {
        name: "accrue_theme",
        value: themeCase.cookie,
        url: ADMIN_E2E_ORIGIN,
      },
    ]);
  }

  const page = await context.newPage();
  await page.addInitScript((storedTheme) => {
    window.localStorage.removeItem("accrue_admin_theme");
    window.localStorage.removeItem("accrue_theme");
    if (storedTheme !== null) window.localStorage.setItem("accrue_theme", storedTheme);
    document.addEventListener(
      "DOMContentLoaded",
      () => {
        window.__phase200ThemeAtDomContentLoaded = document.documentElement.dataset.theme || null;
      },
      { once: true }
    );
  }, themeCase.localStorage ?? null);

  if (themeCase.colorScheme) await page.emulateMedia({ colorScheme: themeCase.colorScheme });

  await openPhase200Route(page, "/billing/customers");
  await expect(page.locator("html"), `${themeCase.name}: html data-theme`).toHaveAttribute(
    "data-theme",
    themeCase.expected
  );
  await expect
    .poll(() => page.evaluate(() => window.localStorage.getItem("accrue_theme")), {
      message: `${themeCase.name}: production key persisted`,
    })
    .toBe(themeCase.expected);
  await expect
    .poll(() => page.evaluate(() => window.localStorage.getItem("accrue_admin_theme")), {
      message: `${themeCase.name}: legacy visual-test key remains unused`,
    })
    .toBeNull();
  await expect
    .poll(() => page.evaluate(() => window.__phase200ThemeAtDomContentLoaded || null), {
      message: `${themeCase.name}: anti-FOUC script set theme before DOMContentLoaded`,
    })
    .toBe(themeCase.expected);

  if (themeCase.expected === "system" && themeCase.colorScheme === "dark") {
    await expect
      .poll(() => page.locator("html").evaluate((element) => getComputedStyle(element).colorScheme), {
        message: `${themeCase.name}: system dark emulation resolves through CSS`,
      })
      .toContain("dark");
  }

  await page.reload();
  await expect(page.locator("html"), `${themeCase.name}: html data-theme after reload`).toHaveAttribute(
    "data-theme",
    themeCase.expected
  );
}

function functionSource(source, functionName) {
  const start = source.indexOf(`async function ${functionName}`);
  expect(start, `${functionName} should exist in source`).toBeGreaterThanOrEqual(0);

  const nextFunction = source.indexOf("\nasync function ", start + 1);
  const nextSyncFunction = source.indexOf("\nfunction ", start + 1);
  const endCandidates = [nextFunction, nextSyncFunction].filter((index) => index > start);
  const end = endCandidates.length > 0 ? Math.min(...endCandidates) : source.length;

  return source.slice(start, end);
}

// Phase 200 final verification commands:
// env -u NO_COLOR npx playwright test e2e/reduced-motion.spec.js --timeout=60000 --workers=1
// env -u NO_COLOR npx playwright test e2e/admin-interaction-overlay-phase199.spec.js --timeout=60000 --workers=1

// >>> @ratchet:auto-guards >>>
const RATCHET_AUTO_GUARDS = [];
// <<< @ratchet:auto-guards <<<

// Auto-minted regression guards (207-03, D-44/D-45/D-46). Iterates the human-reviewed-once
// RATCHET_AUTO_GUARDS data array above; each "microcopy" row navigates row.route (reusing this
// file's openPhase200Route) and asserts #main-content contains expected_text (and no longer
// contains old_text, when present). Starts empty (loop no-ops).
test("auto-minted ratchet guards — page-flow microcopy", async ({ page }) => {
  test.skip(RATCHET_AUTO_GUARDS.length === 0, "no minted ratchet guards yet");

  for (const row of RATCHET_AUTO_GUARDS) {
    if (row.kind !== "microcopy") {
      throw new Error(`\`@ratchet:${row.finding_id}\` unexpected kind for admin-page-flow home: ${row.kind}`);
    }
    await openPhase200Route(page, row.route);
    const text = await page.locator("#main-content").innerText();
    expect(
      text,
      `\`@ratchet:${row.finding_id}\` ${row.route} #main-content must contain the corrected microcopy "${row.expected_text}"`
    ).toContain(row.expected_text);
    if (row.old_text) {
      expect(
        text,
        `\`@ratchet:${row.finding_id}\` ${row.route} #main-content must no longer contain the superseded microcopy "${row.old_text}"`
      ).not.toContain(row.old_text);
    }
  }
});
