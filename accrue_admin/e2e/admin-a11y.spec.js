const { test, expect } = require("@playwright/test");
const AxeBuilder = require("@axe-core/playwright").default;

async function reset(request) {
  const response = await request.post("/__e2e__/reset");
  expect(response.ok()).toBeTruthy();
}

async function seed(request, fixture) {
  const response = await request.post(`/__e2e__/seed/${fixture}`);
  expect(response.ok()).toBeTruthy();
  return response.json();
}

async function login(page, target = "/billing") {
  await page.goto(`/__e2e__/login?to=${encodeURIComponent(target)}`);
}

// Scan in a theme with full axe (incl. color-contrast) in BOTH light and dark.
// Theme surfaces animate `background`, so toggling data-theme mid-fade would make
// axe snapshot blended (false-grey) colours — we kill transitions/animations for
// the scan so it reads settled token colours.
async function scan(page, theme) {
  await page.evaluate((t) => document.documentElement.setAttribute("data-theme", t), theme);
  await page.waitForTimeout(50);
  const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa"]).analyze();
  return results.violations.filter((v) => v.impact === "critical" || v.impact === "serious");
}

test.describe("Admin accessibility (axe)", () => {
  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  // Full 21-screen inventory including seeded edge states in both light and dark.
  // Three fixtures are seeded without intermediate reset() — processor IDs use
  // System.unique_integer so accumulation is safe (same pattern as admin-visuals.spec.js).
  test("no critical/serious axe violations across primary surfaces", async ({ page, request }) => {
    test.setTimeout(120_000);

    // Reduced-motion zeroes the admin's theme transition (see theme.css), so a
    // data-theme toggle is instant and axe reads settled colours instead of a
    // mid-fade blend. CSP forbids injecting a style tag, so emulate the media query.
    await page.emulateMedia({ reducedMotion: "reduce" });

    const opFlows = await seed(request, "operator-flows");
    const dash = await seed(request, "dashboard");
    const edge = await seed(request, "edge-states");

    const surfaces = [
      ["dashboard",           "/billing"],
      ["customers",           "/billing/customers"],
      ["customer-detail",     `/billing/customers/${dash.customer_id}`],
      ["subscriptions",       "/billing/subscriptions"],
      ["subscription-detail", `/billing/subscriptions/${dash.subscription_id}`],
      ["invoices",            "/billing/invoices"],
      ["invoice-detail",      `/billing/invoices/${edge.jpy_invoice_id}`],
      ["payments",            "/billing/payments"],
      ["charge-detail",       `/billing/payments/${opFlows.charge_id}`],
      ["coupons",             "/billing/coupons"],
      ["coupon-detail",       `/billing/coupons/${edge.coupon_id}`],
      ["promotion-codes",     "/billing/promotion-codes"],
      ["promo-code-detail",   `/billing/promotion-codes/${edge.promo_code_id}`],
      ["connect",             "/billing/connect"],
      ["connect-detail",      `/billing/connect/${edge.connect_account_id}`],
      ["events",              "/billing/events"],
      ["event-detail",        `/billing/events/${opFlows.source_event_id}`],
      ["webhooks",            "/billing/webhooks"],
      ["webhook-detail",      `/billing/webhooks/${opFlows.single_webhook_id}`],
      ["recovery",            "/billing/analytics/recovery"],
      ["campaign-detail",     `/billing/analytics/recovery/subscriptions/${edge.at_risk_sub_id}`],
      ["component-kitchen",   "/billing/dev/components"]
    ];

    const failures = [];
    const detailCopyControls = {
      "customer-detail": ["#customer-record-id", "#customer-processor-id"],
      "subscription-detail": ["#subscription-summary-id"],
      "charge-detail": ["#charge-record-id", "#charge-provider-id"],
    };
    // Identifiers that live in a collapsed "Record details" disclosure: the section
    // is opened (as an operator would) before its copy controls are checked and scanned.
    const detailDisclosures = {
      "customer-detail": "[data-ax-drill-section='customer-record-details']",
      "charge-detail": "#payment-diagnostics",
    };

    for (const [name, path] of surfaces) {
      await login(page, path);
      await expect(page.locator("#main-content")).toBeVisible();

      if (detailDisclosures[name]) {
        const disclosure = page.locator(detailDisclosures[name]);
        await disclosure.locator("> summary").click();
        await expect(disclosure, `${name}: record details disclosure is open`).toHaveJSProperty("open", true);
        // Park the pointer so the click position does not leave a later surface's button
        // in :hover (axe would then scan the hover colour, not the resting colour).
        await page.mouse.move(0, 0);
      }

      for (const selector of detailCopyControls[name] || []) {
        const control = page.locator(selector);
        await expect(control, `${name}: copy control ${selector} is visible`).toBeVisible();
        await expect(control).toHaveAttribute("data-clipboard-text", /.+/);
        await expect(control).toHaveAccessibleName(/copy/i);
        const displayed = await control.locator(".ax-id-badge-text").innerText();
        const copied = await control.getAttribute("data-clipboard-text");
        expect(displayed, `${name}: the visible ID matches the copied value`).toBe(copied);
      }

      if (name === "customer-detail") {
        await expect(page.locator("[data-ax-drill-section='access-entitlements'] > summary"))
          .toHaveAccessibleName(/access|entitlement/i);
      } else if (name === "subscription-detail") {
        await expect(page.locator("[data-ax-lazy-json] > summary")).toHaveAccessibleName(/subscription payload/i);
      } else if (name === "charge-detail") {
        // Stored provider evidence no longer has its own summary: it renders (only when
        // the charge carries a stored provider event) inside the "Payment diagnostics"
        // disclosure, which is the named disclosure on this page. The seeded charge has no
        // stored event, so the evidence copy controls are covered in charge_live_test.exs.
        await expect(page.locator("#payment-diagnostics > summary")).toHaveAccessibleName(/diagnostics/i);
      }

      for (const theme of ["light", "dark"]) {
        const violations = await scan(page, theme);
        for (const v of violations) {
          const d = v.nodes[0] && (v.nodes[0].any[0] || v.nodes[0].all[0]);
          const detail = d && d.data ? ` fg=${d.data.fgColor} bg=${d.data.bgColor} r=${d.data.contrastRatio}` : "";
          failures.push(`${name} [${theme}] ${v.id}: ${v.nodes[0]?.target.join(" ")}${detail}`);
        }
      }
    }

    expect(failures, `axe violations:\n${failures.join("\n")}`).toEqual([]);
  });
});
