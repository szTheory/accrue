const { test, expect } = require("@playwright/test");
const { assertStorybookAssetsLoaded } = require("./phase200-storybook-helpers.js");
const { login, reset, seed } = require("./support/admin-visual-helpers.js");

const STORY_ROUTE = "/billing/dev/storybook/pages/customer_billing";
const CUSTOMER_ID = "00000000-0000-0000-0000-000000002561";
const DUPLICATE_CUSTOMER_ID = "00000000-0000-0000-0000-000000002563";
const HOSTILE_CUSTOMER_ID = "00000000-0000-0000-0000-000000002564";
const ORDINARY_EMAIL = "billing@riverside-dental.example";
const NO_MATCH_EMAIL = "jamie@riverside-dental.example";
const LONG_TEXT_QUERY = "phase257-customer";

test.describe("Phase 257.11 customer investigation", () => {
  test.skip(
    process.env.PHASE252_E2E_LANE !== "admin-test",
    "Requires an explicit phase252_lab-owned admin-test lane"
  );

  test("257.11 Find one", async ({ page, request }, testInfo) => {
    test.setTimeout(120_000);
    const startedAt = performance.now();
    const health = await assertOwnedLaneIdentity(request, testInfo);

    // Reset and seed are mutating operations. They follow the live launcher identity check above.
    await reset(request);
    const seeded = await seed(request, "admin-catalog-storybook");
    expect(seeded.ok).toBe(true);
    expect(seeded.counts.customers).toBe(3);

    const route = `${STORY_ROUTE}?tab=customers_default`;
    const marker = await openCatalogState(page, route, "default");
    await expect(marker.locator('input[name="q"]')).toHaveValue(ORDINARY_EMAIL);

    const rows = marker.locator("table tbody tr[data-row-id]:visible");
    await expect(rows).toHaveCount(1);
    const row = rows.first();
    await expect(row).toHaveAttribute("data-row-id", CUSTOMER_ID);
    await expect(row).toContainText("Riverside Dental");
    await expect(row).toContainText(ORDINARY_EMAIL);
    await expect(marker.locator(`table tbody tr[data-row-id="${DUPLICATE_CUSTOMER_ID}"]:visible`)).toHaveCount(0);
    await expect(marker.locator(`table tbody tr[data-row-id="${HOSTILE_CUSTOMER_ID}"]:visible`)).toHaveCount(0);

    const detailLink = row.locator("td").first().locator("a.ax-link");
    const detailHref = await detailLink.getAttribute("href");
    const detailUrl = new URL(detailHref, page.url());
    expect(detailUrl.pathname).toBe(`/billing/customers/${CUSTOMER_ID}`);
    expect(detailUrl.searchParams.get("org")).toBe("storybook-customer-billing");
    const returnUrl = new URL(detailUrl.searchParams.get("return_to"), page.url());
    expect(returnUrl.pathname).toBe("/billing/customers");
    expect(returnUrl.searchParams.get("q")).toBe(ORDINARY_EMAIL);
    expect(returnUrl.searchParams.get("org")).toBe("storybook-customer-billing");

    recordLaneEvidence(testInfo, health, startedAt, "Find one");
  });

  test("257.11 Long text and no match", async ({ page, request }, testInfo) => {
    test.setTimeout(120_000);
    const startedAt = performance.now();
    const health = await assertOwnedLaneIdentity(request, testInfo);

    // A reset without the catalog seed must not satisfy the positive row checks.
    await reset(request);
    let marker = await openCatalogState(page, `${STORY_ROUTE}?tab=customers_default`, "default");
    await expect(marker.locator('input[name="q"]')).toHaveValue(ORDINARY_EMAIL);
    await expect(marker.locator("table tbody tr[data-row-id]:visible")).toHaveCount(0);

    // Only after confirming the empty reset state do we add the disposable catalog rows.
    const seeded = await seed(request, "admin-catalog-storybook");
    expect(seeded.ok).toBe(true);
    expect(seeded.counts.customers).toBe(3);

    marker = await openCatalogState(
      page,
      `${STORY_ROUTE}?tab=customers_long_content`,
      "long_content"
    );
    await expect(marker.locator('input[name="q"]')).toHaveValue(LONG_TEXT_QUERY);
    const rows = marker.locator("table tbody tr[data-row-id]:visible");
    await expect(rows).toHaveCount(1);
    const hostileRow = rows.first();
    await expect(hostileRow).toHaveAttribute("data-row-id", HOSTILE_CUSTOMER_ID);
    const identityCell = hostileRow.locator("td").first();
    await expect(identityCell).toContainText("hostile-text@example.test");
    await expect(identityCell).toContainText(LONG_TEXT_QUERY);
    await expect(identityCell).toContainText("<script>");
    await expect(identityCell).toContainText("顧客🧾");
    await expect(identityCell).toContainText("契約🧾".repeat(20));
    await expect(identityCell).toContainText("</script>");
    await expect(hostileRow.locator("script")).toHaveCount(0);

    marker = await openCatalogState(
      page,
      `${STORY_ROUTE}?tab=customers_filtered_empty`,
      "filtered_empty"
    );
    await expect(marker.locator('input[name="q"]')).toHaveValue(NO_MATCH_EMAIL);
    await expect(marker.locator("table tbody tr[data-row-id]:visible")).toHaveCount(0);

    recordLaneEvidence(testInfo, health, startedAt, "Long text and no match");
  });

});

async function assertOwnedLaneIdentity(request, testInfo) {
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  const baseURL = testInfo.project.use.baseURL;
  expect(baseURL, "the Playwright project must provide its owned loopback base URL").toBeTruthy();
  const url = new URL(baseURL);
  expect(url.protocol).toBe("http:");
  expect(["127.0.0.1", "localhost", "::1"]).toContain(url.hostname);

  const expectedPort = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(expectedPort) && expectedPort > 0).toBe(true);
  expect(expectedPort, "refusing the owner's persistent Admin port").not.toBe(42179);
  expect(Number(url.port)).toBe(expectedPort);

  const expectedPartition = process.env.PHASE252_E2E_PARTITION;
  const expectedDatabase = process.env.PHASE252_E2E_DATABASE;
  const expectedAddress = process.env.PHASE252_E2E_ADDRESS;
  const expectedRole = process.env.PHASE252_E2E_ROLE;
  const launcherParentPid = Number(process.env.PHASE252_E2E_PARENT_PID);
  expect(expectedPartition).toMatch(/^\d{8,16}$/);
  expect(expectedDatabase).toBe(`accrue_admin_test${expectedPartition}`);
  expect(expectedRole).toBe("postgres");
  expect(isLoopback(expectedAddress), "the launcher database identity must be loopback").toBe(true);
  expect(isLoopback(process.env.PHASE252_E2E_PGHOST), "the launcher PostgreSQL host must be loopback").toBe(true);
  expect(Number.isInteger(launcherParentPid) && launcherParentPid > 0).toBe(true);

  // No health request, reset, or seed occurs until the route and port checks above pass.
  const response = await request.get("/__e2e__/health");
  expect(response.ok(), "the isolated E2E health route should respond successfully").toBe(true);
  const health = await response.json();
  expect(health).toMatchObject({
    ok: true,
    ready: true,
    nonce: process.env.PHASE252_E2E_NONCE,
    database: expectedDatabase,
    role: expectedRole,
    address: expectedAddress,
    port: expectedPort,
    partition: expectedPartition,
  });

  const serverPid = Number(health.pid);
  expect(Number.isInteger(serverPid) && serverPid > 0, "health must identify the running app process").toBe(true);
  expect(serverPid).not.toBe(launcherParentPid);
  expect(() => process.kill(serverPid, 0), "health PID must belong to a live local process").not.toThrow();
  expect(() => process.kill(launcherParentPid, 0), "the phase252_lab launcher must still own this run").not.toThrow();

  const confirmed = await (await request.get("/__e2e__/health")).json();
  expect(Number(confirmed.pid), "the launcher PID identity must remain stable").toBe(serverPid);
  expect(confirmed.nonce).toBe(health.nonce);
  return health;
}

async function openCatalogState(page, route, state) {
  await login(page, route);
  const storyRoot = page.locator("#psb-story-live");
  const marker = storyRoot.locator(
    `[data-catalog-entry="screen.customer.collection"][data-catalog-state="${state}"]`
  );
  await expect(marker).toBeVisible();
  await assertStorybookAssetsLoaded(page, page.url());

  const previewShell = storyRoot.locator(
    '.psb-sandbox.accrue-admin .ax-shell[data-admin-profile="accrue"]'
  );
  await expect(previewShell).toBeVisible();
  await page.evaluate(async () => {
    await document.fonts.ready;
  });
  return marker;
}

function recordLaneEvidence(testInfo, health, startedAt, scenario) {
  const elapsedMs = Math.round(performance.now() - startedAt);
  testInfo.annotations.push({
    type: "phase25711-source",
    description: `${scenario}; lane=admin-test; database=${health.database}; role=${health.role}; address=${health.address}; port=${health.port}; partition=${health.partition}; pid=${health.pid}; elapsed_ms=${elapsedMs}`,
  });
}

function isLoopback(address) {
  return address === "localhost" || address === "::1" || /^127(?:\.\d{1,3}){3}$/.test(address || "");
}
