const { test, expect } = require("@playwright/test");
const { reset, seed } = require("./support/admin-visual-helpers.js");

const routes = [
  {
    path: "/billing/dev/storybook/flows/audit_delivery?tab=event_investigation",
    steps: ["event-browse", "event-entry", "event-review", "event-billing-subject", "event-return"],
    link: '[data-flow-step="event-billing-subject"] a[data-static-action="event-return"]',
    target: "event-return",
  },
  {
    path: "/billing/dev/storybook/flows/activity_development?tab=activity_development_review",
    steps: ["activity-overview", "event-detail", "activity-event-unavailable", "activity-invoice", "activity-return"],
    link: 'nav[aria-label="Activity investigation steps"] a[href="#activity-event-unavailable"]',
    target: "activity-event-unavailable",
  },
];

test("composed Event and Recent activity controls resolve within their own specimens", async ({ page, request }) => {
  test.skip(!process.env.PHASE252_E2E_NONCE, "Run in the disposable admin-test lane");
  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  expect(new URL(healthResponse.url()).port).not.toBe("59584");
  expect(process.env.PHASE252_E2E_NONCE).toBeTruthy();
  expect((await healthResponse.json()).nonce).toBe(process.env.PHASE252_E2E_NONCE);
  await reset(request);
  await seed(request, "admin-catalog-storybook");

  for (const route of routes) {
    await page.goto(route.path);
    await page.waitForFunction(() => document.querySelector(".phx-connected") !== null);
    const actual = await page.locator("#psb-story-live [data-flow-entry]").evaluate((flow) => {
      const byId = new Map();
      for (const element of document.querySelectorAll("[id]")) {
        const matches = byId.get(element.id) || [];
        matches.push(element);
        byId.set(element.id, matches);
      }
      const duplicates = [...byId].filter(([, matches]) => matches.length > 1).map(([id]) => id);
      const unresolved = [];
      const shellSteps = [];
      let references = 0;
      const attributes = [
        "for", "aria-controls", "aria-labelledby", "aria-describedby", "aria-owns",
        "data-focus-trap-fallback", "list",
      ];
      for (const shell of flow.querySelectorAll(".ax-shell")) {
        const step = shell.closest("[data-flow-step], [data-flow-alternative]");
        shellSteps.push(step?.id);
        for (const element of shell.querySelectorAll(attributes.map((name) => "[" + name + "]").join(", "))) {
          for (const attribute of attributes) {
            for (const value of (element.getAttribute(attribute) || "").split(/\s+/).filter(Boolean)) {
              const matches = byId.get(value.replace(/^#/, "")) || [];
              references++;
              if (matches.length !== 1 || !shell.contains(matches[0])) {
                unresolved.push({ step: step?.id, attribute, value, matches: matches.length });
              }
            }
          }
        }
      }
      for (const link of flow.querySelectorAll('a[href^="#"]:not([href="#"])')) {
        const value = link.hash.slice(1);
        const matches = byId.get(value) || [];
        const shell = link.closest(".ax-shell");
        const owner = link.classList.contains("ax-skip-link") ? shell : flow;
        references++;
        if (matches.length !== 1 || !owner?.contains(matches[0])) {
          unresolved.push({ attribute: "href", value, matches: matches.length });
        }
      }
      return { duplicates, unresolved, references, shellSteps };
    });
    expect.soft(actual.duplicates, route.path).toEqual([]);
    expect.soft(actual.unresolved, route.path).toEqual([]);
    expect(actual.references).toBeGreaterThan(10);
    expect(actual.shellSteps).toEqual(route.steps);

    const link = page.locator(route.link);
    await expect(link).toHaveAttribute("href", "#" + route.target);
    await link.click();
    await expect(page).toHaveURL(new RegExp("#" + route.target + "$"));
    await expect(page.locator("#" + route.target)).toBeVisible();
  }

  await page.goto(routes[0].path);
  for (const stepId of ["event-entry", "event-return"]) {
    const step = page.locator("#" + stepId);
    const filters = step.locator('form[data-static-preview="filter-toolbar"]:not([inert])');
    await expect(filters).toHaveCount(1);
    await expect(filters.locator("[phx-change], [phx-submit]")).toHaveCount(0);
    const disclosure = filters.locator("details.ax-data-table-filter-disclosure");
    const wasOpen = await disclosure.evaluate((element) => element.open);
    await disclosure.getByText("More filters", { exact: true }).click();
    await expect(disclosure).toHaveJSProperty("open", !wasOpen);
  }

  await page.goto(routes[1].path);
  const unavailable = page.locator("#activity-event-unavailable");
  await expect(unavailable.getByRole("alert")).toContainText("Event record unavailable");
  await expect(unavailable.locator('[data-role="retry-event-read"]')).toHaveAttribute("disabled");
});
