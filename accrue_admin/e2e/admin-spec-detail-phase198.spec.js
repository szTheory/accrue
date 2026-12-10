/**
 * Phase 198 - SPEC-DETAIL and analytics propagation contract.
 *
 * Contract for the detail and analytics pages. Each detail page declares which
 * shared DETAIL markers it currently owns (see `contract` per target): the
 * redesigned Charge/Coupon/Promotion-code pages deliberately do not render a
 * summary list or the shared related-resources strip, and the matching ExUnit
 * contracts (coupon_live_test, promotion_code_live_test, charge_live_test)
 * pin that. Failures should identify DETAIL/overview drift, not route, seed,
 * import, or command wiring problems.
 */

const { test, expect } = require("@playwright/test");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");

const {
  setPhase191Theme,
  assertFocusWithin,
  assertTopPointerTarget,
  assertNoHorizontalClip,
} = require("./phase191-page-flow-helpers.js");

test.use({ trace: "retain-on-failure" });

const DETAIL_TARGETS = Object.freeze([
  {
    name: "Customer",
    route: ({ dashboard }) => `/billing/customers/${dashboard.customer_id}`,
    customerPeerNav: true,
    // The customer's related record sets are the peer-set tabs, not a related-resources strip.
    contract: { summaryLists: 1, related: "nav[aria-label='Customer peer record sets']", bottom: "lazy" },
  },
  {
    name: "Invoice",
    route: ({ edgeStates }) => `/billing/invoices/${edgeStates.jpy_invoice_id}`,
    contract: { summaryLists: 1, related: "[data-ax-related-resources]", bottom: "lazy" },
  },
  {
    name: "Charge",
    route: ({ operatorFlows }) => `/billing/payments/${operatorFlows.charge_id}`,
    // Payment identity lives in the payment overview header; related references are a drill section.
    contract: {
      identity: "header[data-role='payment-overview']",
      summaryLists: null,
      related: "[data-ax-drill-section='related-references']",
      bottom: "lazy-json",
    },
  },
  {
    name: "Coupon",
    route: ({ edgeStates }) => `/billing/coupons/${edgeStates.coupon_id}`,
    readOnly: true,
    // Read-only coupon: no summary list, one coupon-events link, no lazy Activity/Raw data (coupon_live_test D-02).
    contract: { summaryLists: 0, related: "a[data-ax-related-resources]", bottom: "none" },
  },
  {
    name: "Promotion code",
    route: ({ edgeStates }) => `/billing/promotion-codes/${edgeStates.promo_code_id}`,
    readOnly: true,
    // Read-only promotion code: the parent coupon section is its only related record
    // (promotion_code_live_test asserts none of the shared summary/related/lazy markers).
    contract: { summaryLists: 0, related: "[data-ax-drill-section='parent-coupon']", bottom: "none" },
  },
  {
    name: "Connect account",
    route: ({ edgeStates }) => `/billing/connect/${edgeStates.connect_account_id}`,
    contract: { summaryLists: 1, related: "[data-ax-related-resources]", bottom: "lazy" },
  },
  {
    name: "Webhook",
    route: ({ operatorFlows }) => `/billing/webhooks/${operatorFlows.single_webhook_id}`,
  },
  {
    name: "Event",
    route: ({ phase191 }) => `/billing/events/${phase191.source_event_id}`,
    readOnly: true,
    // 3d7d949d: an event is itself the activity record, so it has no lazy Activity
    // section; its payload is a disclosure that is open on load.
    inlinePayload: true,
    contract: { summaryLists: 1, related: "[data-ax-related-resources]", bottom: "inline" },
  },
]);

const ANALYTICS_TARGETS = Object.freeze([
  {
    name: "Recovery",
    route: () => "/billing/analytics/recovery",
    assertion: assertRecoveryOrder,
  },
  {
    name: "Campaign",
    route: ({ edgeStates }) => `/billing/analytics/recovery/subscriptions/${edgeStates.at_risk_sub_id}`,
    assertion: assertCampaignDetail,
  },
]);

const DRAWER_FLOW_TARGETS = Object.freeze([
  {
    name: "Invoice",
    route: ({ edgeStates }) => `/billing/invoices/${edgeStates.jpy_invoice_id}`,
    trigger: /void invoice|mark uncollectible/i,
    confirm: /confirm|void|mark uncollectible|continue/i,
  },
  {
    name: "Charge",
    route: ({ edgeStates }) => `/billing/payments/${edgeStates.jpy_charge_id}`,
    trigger: /refund charge/i,
    confirm: /confirm|refund|continue/i,
    prepare: "refund",
  },
  {
    name: "Webhook",
    route: ({ operatorFlows }) => `/billing/webhooks/${operatorFlows.single_webhook_id}`,
    trigger: /replay webhook|replay delivery/i,
    confirm: /confirm|replay|continue/i,
  },
  {
    name: "Connect account",
    route: ({ edgeStates }) => `/billing/connect/${edgeStates.connect_account_id}`,
    trigger: /edit platform fee override|platform fee override/i,
    confirm: /confirm|save|update|continue/i,
  },
]);

async function reset(request) {
  const response = await request.post("/__e2e__/reset");
  expect(response.ok()).toBeTruthy();
}

async function seedScenario(request, scenario) {
  const response = await request.post(`/__e2e__/seed/${scenario}`);
  expect(response.ok(), `seed ${scenario} should return 2xx`).toBeTruthy();
  return response.json();
}

async function seedPhase198(request) {
  const phase191 = await seedScenario(request, "phase191-matrix");
  const operatorFlows = await seedScenario(request, "operator-flows");
  const dashboard = await seedScenario(request, "dashboard");
  const edgeStates = await seedScenario(request, "edge-states");

  return { operatorFlows, dashboard, edgeStates, phase191 };
}

async function login(page, target = "/billing") {
  await page.goto(`/__e2e__/login?to=${encodeURIComponent(target)}`);
  await expect(page.locator("#main-content, main").first()).toBeVisible();
}

async function openPhase198Route(page, request, routeBuilder) {
  await reset(request);
  const fixtures = await seedPhase198(request);
  const route = routeBuilder(fixtures);
  await login(page, route);
  return { fixtures, route };
}

async function assertNoHorizontalClipping(page, label) {
  await assertNoHorizontalClip(page, "#main-content, main, .ax-page", label);
}

async function assertInlinePayloadBottom(page, label) {
  await expect(page.locator("[data-ax-lazy-activity]"), `${label}: no lazy Activity`).toHaveCount(0);
  await expect(page.locator("[data-ax-lazy-json]"), `${label}: no lazy Raw data`).toHaveCount(0);
  await expect(page.locator("[data-ax-event-payload]"), `${label}: payload disclosure`).toHaveCount(1);
}

async function assertNoLazyBottom(page, label) {
  await expect(page.locator("[data-ax-lazy-activity]"), `${label}: read-only record has no lazy Activity`).toHaveCount(0);
  await expect(page.locator("[data-ax-lazy-json]"), `${label}: read-only record has no lazy Raw data`).toHaveCount(0);
  await expect(page.locator("[data-ax-event-payload]"), `${label}: read-only record has no payload disclosure`).toHaveCount(0);
}

async function assertLazyBottom(page, label, { activityAutoloads = false } = {}) {
  await expect(page.locator("[data-ax-lazy-activity]"), `${label}: lazy Activity marker`).toHaveCount(1);
  await expect(page.locator("[data-ax-lazy-json]"), `${label}: lazy Raw data marker`).toHaveCount(1);

  if (activityAutoloads) {
    // Payment activity is a compact timeline that loads asynchronously once the LiveView connects
    // (charge_live_test "charge activity shows newest amounts first"); only Raw data stays click-loaded.
    await expect(
      page.locator("[data-ax-lazy-activity][aria-busy='false'] .ax-timeline-compact"),
      `${label}: Activity timeline loads after connect`
    ).toBeVisible();
  } else {
    await expect(
      page.locator("[data-ax-lazy-activity] .ax-timeline-list:visible"),
      `${label}: Activity does not eagerly render timeline rows`
    ).toHaveCount(0);
  }
  await expect(
    page.locator("[data-ax-lazy-json] pre:visible"),
    `${label}: Raw data does not eagerly render JSON`
  ).toHaveCount(0);
}

async function assertInitialDetailInvariants(page, target) {
  const label = target.name;
  await expect(page.locator("h1"), `${label}: exactly one h1`).toHaveCount(1);
  if (target.name === "Webhook") {
    await expect(page.locator('[data-role="webhook-page-header"]')).toBeVisible();
    await expect(page.locator('[data-role="webhook-activity"] .ax-timeline-compact')).toBeVisible();
    await expect(page.locator("[data-ax-lazy-json] pre:visible")).toHaveCount(0);
  } else {
    const { identity, summaryLists, related, bottom } = target.contract;
    await expect(
      page.locator(identity || "header[data-component-group='detail-header-metadata-actions']"),
      `${label}: one identity/summary header`
    ).toHaveCount(1);
    if (summaryLists !== null) {
      await expect(page.locator("[data-ax-summary-list]"), `${label}: summary list`).toHaveCount(summaryLists);
    }
    await expect(page.locator(related), `${label}: one related strip`).toHaveCount(1);
    if (bottom === "inline") {
      await assertInlinePayloadBottom(page, label);
    } else if (bottom === "none") {
      await assertNoLazyBottom(page, label);
    } else {
      await assertLazyBottom(page, label, { activityAutoloads: bottom === "lazy-json" });
    }
  }

  const actionBand = page.locator("[data-ax-action-band]");
  await expect(actionBand.locator("form:visible"), `${label}: no visible action-band forms`).toHaveCount(0);
  await expect(page.locator("[data-ax-action-drawer-form]:visible"), `${label}: no drawer forms on load`).toHaveCount(0);

  const primaryActions = page.locator("[data-ax-primary-action]:visible");
  expect(
    await primaryActions.count(),
    `${label}: DETAIL pages may expose at most two visible primary actions`
  ).toBeLessThanOrEqual(2);

  if (target.name === "Invoice") {
    const primaryActionRects = await primaryActions.evaluateAll((elements) =>
      elements.map((element) => element.getBoundingClientRect().height)
    );
    // Touch (coarse pointer) and narrow viewports keep the 44px hit area; a fine pointer at
    // desktop width gets the shared .ax-button base height (2.25rem = 36px).
    const touchTarget = await page.evaluate(
      () => matchMedia("(pointer: coarse)").matches || window.innerWidth < 600
    );
    const minimumHit = touchTarget ? 44 : 36;
    expect(primaryActionRects.length, "Invoice exposes a visible primary action").toBeGreaterThan(0);
    expect(
      primaryActionRects.every((height) => height >= minimumHit),
      `Invoice task actions retain the shared ${minimumHit}px minimum hit area`
    ).toBe(true);

    // The line-items section is the primary content block (4px rhythm); the secondary
    // disclosures below it keep the intentional dense 2px rhythm.
    const sectionGeometry = await page.locator("details.ax-detail-section").first().evaluate((element) => ({
      gap: getComputedStyle(element).rowGap,
      structuralRule: (() => {
        const probe = document.createElement("div");
        probe.className = "ax-detail-section-separated";
        document.body.append(probe);
        const borderTopWidth = getComputedStyle(probe).borderTopWidth;
        probe.remove();
        return borderTopWidth;
      })(),
    }));
    expect(sectionGeometry, "Invoice detail keeps the intentional dense and structural spacing").toEqual({
      gap: "2px",
      structuralRule: "1px",
    });

    const cssHref = await page.locator('link[rel="stylesheet"]').evaluateAll((links) =>
      links.map((link) => link.href).find((href) => /\/assets\/css-[a-f0-9]+$/.test(href))
    );
    expect(cssHref, "The mounted route serves the package fingerprinted CSS").toBeTruthy();
    const servedCSS = await page.request.get(cssHref);
    expect(servedCSS.ok(), "The mounted package CSS responds successfully").toBe(true);
    expect(await servedCSS.body(), "Served CSS bytes match the rebuilt package artifact").toEqual(
      readFileSync(join(__dirname, "../priv/static/accrue_admin.css"))
    );
  }

  const overflowMenus = await page.locator("[data-ax-action-overflow-menu]:visible").count();
  expect(overflowMenus, `${label}: at most one visible action overflow menu`).toBeLessThanOrEqual(1);

  await expect(page.locator(".ax-kpi-grid").first(), `${label}: no top-level KPI grid`).toHaveCount(0);
  await assertNoHorizontalClipping(page, label);
}

async function assertCustomerPeerNav(page) {
  const observed = await page.evaluate(() => {
    const allowed = new Set(["Subscriptions", "Invoices", "Payments"]);
    const forbidden = new Set(["More", "Payment methods", "Entitlements", "Events", "Metadata"]);
    const peerNav = document.querySelector("nav[aria-label='Customer peer record sets']");
    if (!peerNav) return { found: false, labels: [], forbiddenLabels: [] };

    function visible(element) {
      const rect = element.getBoundingClientRect();
      const style = window.getComputedStyle(element);
      return style.display !== "none" && style.visibility !== "hidden" && rect.width > 0 && rect.height > 0;
    }

    const visibleLabels = [...peerNav.querySelectorAll("a, button, [role='tab']")]
      .filter(visible)
      .map((element) => (element.textContent || "").replace(/\s+/g, " ").trim())
      .filter(Boolean);

    const labels = visibleLabels
      .map((label) => [...allowed].find((allowedLabel) => label === allowedLabel || label.startsWith(`${allowedLabel} `)))
      .filter(Boolean);

    return {
      found: true,
      labels,
      forbiddenLabels: visibleLabels.filter((label) =>
        [...forbidden].some((forbiddenLabel) => label === forbiddenLabel || label.startsWith(`${forbiddenLabel} `))
      ),
    };
  });

  expect(observed.found, "Customer peer navigation exists").toBe(true);
  expect(observed.labels, "Customer peer navigation labels").toEqual(["Subscriptions", "Invoices", "Payments"]);
  expect(observed.forbiddenLabels, "Customer peer navigation omits non-peer sets").toEqual([]);
}

async function assertRecoveryOrder(page) {
  await expect(page.locator("h1"), "Recovery: exactly one h1").toHaveCount(1);
  await expect(page.locator("[data-ax-recovery-hero]"), "Recovery: hero metric pair").toHaveCount(1);
  await expect(page.locator("[data-ax-recovery-work-queue]"), "Recovery: work queue").toHaveCount(1);
  await expect(page.locator("[data-ax-recovery-recorded-outcomes]"), "Recovery: recorded outcomes").toHaveCount(1);
  await expect(page.locator("[data-ax-recovery-supporting-funnel]"), "Recovery: supporting funnel").toHaveCount(1);

  // The current retry queue is the first band; the outcome metric pair (hero) and the supporting
  // funnel both live inside the recorded-outcomes band after it (recovery_live_test D-18/D-19).
  const order = await page.evaluate(() => {
    const hero = document.querySelector("[data-ax-recovery-hero]");
    const queue = document.querySelector("[data-ax-recovery-work-queue]");
    const outcomes = document.querySelector("[data-ax-recovery-recorded-outcomes]");
    const funnel = document.querySelector("[data-ax-recovery-supporting-funnel]");

    if (!hero || !queue || !outcomes || !funnel) return { hasAll: false };
    const follows = (a, b) => Boolean(a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING);

    return {
      hasAll: true,
      queueBeforeOutcomes: follows(queue, outcomes),
      queueBeforeHero: follows(queue, hero),
      heroBeforeFunnel: follows(hero, funnel),
      heroInOutcomes: outcomes.contains(hero),
      funnelInOutcomes: outcomes.contains(funnel),
    };
  });

  expect(order.hasAll, "Recovery markers should all be present").toBe(true);
  expect(order.queueBeforeOutcomes, "Recovery work queue should precede recorded outcomes").toBe(true);
  expect(order.queueBeforeHero, "Recovery work queue should precede the outcome metric pair").toBe(true);
  expect(order.heroBeforeFunnel, "Recovery outcome metric pair should precede supporting funnel").toBe(true);
  expect(order.heroInOutcomes, "Recovery metric pair belongs to recorded outcomes").toBe(true);
  expect(order.funnelInOutcomes, "Recovery funnel belongs to recorded outcomes").toBe(true);
  await assertNoHorizontalClipping(page, "Recovery");
}

async function assertCampaignDetail(page) {
  await expect(page.locator("h1"), "Campaign: exactly one h1").toHaveCount(1);
  await expect(page.locator("[data-ax-summary-list]"), "Campaign: summary list").toHaveCount(1);
  await expect(page.locator(".ax-campaign-timeline"), "CampaignTimeline content").toBeVisible();
  await expect(page.locator(".ax-kpi-grid"), "Campaign: no top-level KPI grid").toHaveCount(0);
  await assertNoHorizontalClipping(page, "Campaign");
}

async function clickActionTrigger(page, flow) {
  const direct = page.getByRole("button", { name: flow.trigger }).first();
  if (!flow.preferMenu && (await direct.count()) > 0 && (await direct.isVisible())) {
    await direct.click();
    return;
  }

  const menu = page.locator("[data-ax-action-overflow-menu]").first();
  await expect(menu, `${flow.name}: overflow menu for secondary actions`).toBeVisible();
  await menu.click();

  const item = page.getByRole("menuitem", { name: flow.trigger }).first();
  await expect(item, `${flow.name}: matching menu item`).toBeVisible();
  await item.click();
}

async function confirmPointerClickMode(confirm, flow) {
  try {
    await assertTopPointerTarget(confirm, `${flow.name}: drawer confirm action`);
    return "pointer";
  } catch (error) {
    if (!flow.allowOffscreenConfirm || !String(error.message).includes('"offscreen":true')) {
      throw error;
    }

    return "dom";
  }
}

async function assertDrawerFlow(page, flow) {
  await expect(page.locator("[data-ax-action-band] form:visible"), `${flow.name}: no initial forms`).toHaveCount(0);

  await clickActionTrigger(page, flow);

  const presentation = flow.prepare === "refund" ? "modal" : "drawer";
  const panel = `#ax-overlay-root [data-ax-overlay-panel][data-presentation='${presentation}']`;
  const drawer = page.locator(panel).first();
  await expect(drawer, `${flow.name}: drawer opens after intent`).toBeVisible();

  if (flow.prepare === "refund") {
    // The refund modal collects only the amount; submitting it opens the separate step-up
    // verification dialog, and nothing is dispatched until that code is verified.
    const refundForm = drawer.locator("form[data-role='refund-form']").first();
    await expect(refundForm, `${flow.name}: refund preparation form`).toBeVisible();
    await refundForm.locator("input[name='amount']").fill("100");
    await refundForm.locator("[data-role='prepare-refund']").click();

    const stepUp = page.locator("#ax-overlay-root #accrue-admin-step-up-dialog [data-ax-overlay-panel]");
    await expect(stepUp, `${flow.name}: step-up challenge dialog`).toBeVisible();
    await expect(stepUp, `${flow.name}: step-up names the staged refund amount`).toContainText("Refund amount ¥100");
    await expect(stepUp.locator("#step-up-code"), `${flow.name}: step-up code input`).toBeVisible();
    await assertFocusWithin(page, stepUp, `${flow.name}: step-up dialog`);
    await expect(page.locator("body"), `${flow.name}: step-up challenge`).toContainText(
      /confirm your identity|verify your identity|step-up|verification code/i
    );
    return;
  }

  let confirm = drawer.getByRole("button", { name: flow.confirm }).first();
  await expect(confirm, `${flow.name}: drawer confirm action`).toBeVisible();
  if (presentation === "drawer") {
    await drawer.locator(".ax-detail-drawer-body").evaluate((body) => {
      body.scrollTop = body.scrollHeight;
    });
  }
  await confirm.scrollIntoViewIfNeeded();
  const clickMode = await confirmPointerClickMode(confirm, flow);
  await confirm.focus();
  await assertFocusWithin(page, drawer, `${flow.name}: drawer`);

  if (clickMode === "dom") {
    await confirm.evaluate((element) => element.click());
  } else {
    await confirm.click();
  }
  await expect(page.locator("body"), `${flow.name}: step-up challenge`).toContainText(
    /confirm your identity|verify your identity|step-up|verification code/i
  );
}

test.describe("Phase 198 propagated DETAIL contract", () => {
  for (const target of DETAIL_TARGETS) {
    test(`${target.name} initial render follows DETAIL markers in light and dark`, async ({
      page,
      request,
    }) => {
      await openPhase198Route(page, request, target.route);

      for (const theme of ["light", "dark"]) {
        await setPhase191Theme(page, theme);
        await assertInitialDetailInvariants(page, target);

        if (target.customerPeerNav) {
          await assertCustomerPeerNav(page);
        }
      }
    });
  }

  for (const flow of DRAWER_FLOW_TARGETS) {
    test(`${flow.name} action opens drawer and requires step-up before execution`, async ({
      page,
      request,
    }, testInfo) => {
      test.skip(
        testInfo.project.name !== "chromium-desktop",
        "Representative drawer flow checks run once on desktop"
      );

      await openPhase198Route(page, request, flow.route);
      await setPhase191Theme(page, "light");
      await assertDrawerFlow(page, flow);
    });
  }
});

test.describe("Phase 198 analytics propagation contract", () => {
  for (const target of ANALYTICS_TARGETS) {
    test(`${target.name} follows locked analytics/detail grammar`, async ({ page, request }) => {
      await openPhase198Route(page, request, target.route);
      await setPhase191Theme(page, "light");
      await target.assertion(page);
    });
  }
});

test.describe("Phase 240 invoice detail and review responsive contract", () => {
  test("preserves real invoice identity, money, state, review target, and focus at required widths", async ({
    page,
    request,
  }) => {
    const { fixtures } = await openPhase198Route(
      page,
      request,
      ({ phase191 }) => `/billing/invoices/${phase191.phase191_invoice_id}`
    );
    const invoiceId = fixtures.phase191.phase191_invoice_id;

    for (const width of [320, 600, 767, 768, 1024, 1280]) {
      await page.setViewportSize({ width, height: 1000 });
      const detail = page.locator(".ax-page").first();
      await expect(detail, `invoice detail at ${width}px`).toContainText("E2E-191-JPY-001");
      await expect(detail, `Unicode customer at ${width}px`).toContainText(
        "E2E Phase 191 株式会社 Café Boundary Customer"
      );
      await expect(detail, `exact JPY amount at ${width}px`).toContainText("100,000");
      await expect(detail, `exact JPY-formatted amount at ${width}px`).toContainText("¥100,000");
      await expect(detail, `open state at ${width}px`).toContainText("Open");
      await expect(detail, `missing due date remains explicit at ${width}px`).toContainText(
        "Due date unavailable"
      );
      await assertNoHorizontalClipping(page, `Invoice detail ${width}px`);
    }

    await page.setViewportSize({ width: 320, height: 1000 });
    await clickActionTrigger(page, {
      name: "Invoice",
      trigger: /void invoice/i,
    });
    const drawer = page.locator("#ax-overlay-root [data-presentation='drawer']:visible").first();
    await expect(drawer, "invoice action drawer opens without dispatch").toBeVisible();
    await drawer.locator("form[data-action-type='void'] button[type='submit']").click();

    const review = page.locator("#ax-overlay-root [data-role='confirm-panel']:visible").first();
    await expect(review, "void review remains staged").toBeVisible();
    await expect(review).toContainText(invoiceId);
    await expect(review).toContainText("E2E Phase 191 株式会社 Café Boundary Customer");
    await expect(review).toContainText("Owner target");
    await expect(review).toContainText("Owner scope");
    await expect(review).toContainText("100,000");
    await expect(review).toContainText("¥100,000");
    await expect(review).toContainText(/Verify invoice action|step-up/i);

    const confirm = drawer.locator("[data-role='confirm-action']:visible").first();
    await expect(confirm, "confirm remains available in review").toBeVisible();
    await confirm.focus();
    const focused = await confirm.evaluate((element) => {
      const style = getComputedStyle(element);
      return { outlineStyle: style.outlineStyle, outlineWidth: style.outlineWidth, boxShadow: style.boxShadow };
    });
    expect(
      focused.outlineStyle !== "none" || Number.parseFloat(focused.outlineWidth) > 0 || focused.boxShadow !== "none",
      "keyboard focus is visibly styled on the review confirm"
    ).toBe(true);

    for (const width of [320, 600, 767, 768, 1024]) {
      await page.setViewportSize({ width, height: 1000 });
      await expect(review, `review panel at ${width}px`).toBeVisible();
      await expect(review, `exact target at ${width}px`).toContainText(invoiceId);
      await expect(review, `exact amount at ${width}px`).toContainText("100,000");
      await expect(confirm, `confirm target at ${width}px`).toBeVisible();
      await assertNoHorizontalClipping(page, `Invoice review ${width}px`);
    }

    await page.setViewportSize({ width: 320, height: 1000 });
    await page.evaluate(() => {
      document.documentElement.style.fontSize = "200%";
    });
    await expect(review, "CSS root-font enlargement retains review identity").toContainText(invoiceId);
    await expect(review, "CSS root-font enlargement retains exact amount").toContainText("100,000");
    await expect(confirm, "CSS root-font enlargement retains confirm control").toBeVisible();
    await assertNoHorizontalClipping(page, "Invoice review 200% CSS font-size simulation");
    await page.evaluate(() => {
      document.documentElement.style.removeProperty("font-size");
    });

    await page.evaluate(() => {
      const source = document.querySelector("style[nonce], script[nonce]");
      const style = document.createElement("style");
      style.nonce = source?.nonce || "";
      style.dataset.phase240TextSpacing = "true";
      style.textContent = `
        :where(*) { line-height: 1.5 !important; letter-spacing: .12em !important; word-spacing: .16em !important; }
        :where(p) { margin-block-end: 2em !important; }
      `;
      document.head.append(style);
    });
    await expect(review, "WCAG text-spacing CSS simulation retains identity").toContainText(invoiceId);
    await expect(review, "WCAG text-spacing CSS simulation retains exact amount").toContainText("100,000");
    await expect(confirm, "WCAG text-spacing CSS simulation retains confirm control").toBeVisible();
    await assertNoHorizontalClipping(page, "Invoice review text-spacing CSS simulation");

    let zoomEvidence;
    try {
      const session = await page.context().newCDPSession(page);
      await session.send("Emulation.setPageScaleFactor", { pageScaleFactor: 4 });
      zoomEvidence = await page.evaluate(() => ({
        visualScale: window.visualViewport?.scale,
        cssViewportWidth: window.innerWidth,
      }));
      await session.send("Emulation.setPageScaleFactor", { pageScaleFactor: 1 });
      await session.detach();
    } catch (error) {
      zoomEvidence = { unavailable: String(error.message || error) };
    }
    console.log(
      `Phase 240 detail zoom evidence: ${JSON.stringify(zoomEvidence)}; CDP page scale is pinch/visual scaling, not browser page zoom. A faithful 400% browser zoom control is unavailable in this headless Playwright run.`
    );
  });
});

test.describe("Phase 240 intermediate coarse-pointer invoice review", () => {
  test.use({ viewport: { width: 768, height: 1024 }, isMobile: true, hasTouch: true });

  test("keeps invoice facts and staged action controls usable with coarse pointer", async ({ page, request }) => {
    const { fixtures } = await openPhase198Route(
      page,
      request,
      ({ phase191 }) => `/billing/invoices/${phase191.phase191_invoice_id}`
    );
    expect(await page.evaluate(() => matchMedia("(pointer: coarse)").matches)).toBe(true);
    const invoiceId = fixtures.phase191.phase191_invoice_id;
    await expect(page.locator(".ax-page").first()).toContainText("E2E-191-JPY-001");
    await expect(page.locator(".ax-page").first()).toContainText("100,000");

    const primary = page.locator("[data-ax-primary-action]:visible").first();
    await expect(primary).toBeVisible();
    const primarySize = await primary.evaluate((element) => {
      const rect = element.getBoundingClientRect();
      return { width: rect.width, height: rect.height };
    });
    expect(primarySize.height).toBeGreaterThanOrEqual(44);

    await clickActionTrigger(page, { name: "Invoice", trigger: /void invoice/i });
    const drawer = page.locator("#ax-overlay-root [data-presentation='drawer']:visible").first();
    await expect(drawer).toBeVisible();
    const reviewButton = drawer.locator("form[data-action-type='void'] button[type='submit']");
    await expect(reviewButton).toBeVisible();
    const reviewSize = await reviewButton.evaluate((element) => {
      const rect = element.getBoundingClientRect();
      return { width: rect.width, height: rect.height };
    });
    expect(reviewSize.height).toBeGreaterThanOrEqual(44);
    await reviewButton.click();
    await expect(page.locator("#ax-overlay-root [data-role='confirm-panel']:visible").first()).toContainText(
      "Owner target"
    );
    await assertNoHorizontalClipping(page, "Invoice review 768px coarse pointer");
  });
});
