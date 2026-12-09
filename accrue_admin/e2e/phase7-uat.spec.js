const { test, expect } = require("@playwright/test");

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

test.describe("Phase 7 browser UAT", () => {
  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("dashboard is responsive and preserves light/dark theme preference", async ({
    page,
    request,
    isMobile
  }) => {
    await seed(request, "dashboard");
    await login(page);

    // The dashboard h1 is the "Recent activity" home intro headline (3d7d949d);
    // "Dashboard" is only a breadcrumb crumb, not a heading (redesign IA).
    await expect(page.getByRole("heading", { name: "Recent activity", level: 1 })).toBeVisible();
    // The home route is the breadcrumb root, so it renders no breadcrumb trail; the
    // document title still follows the same copy as the h1 (Copy.dashboard_breadcrumb_home).
    await expect(page.getByRole("navigation", { name: "Breadcrumb" })).toHaveCount(0);
    await expect(page).toHaveTitle(/Recent activity/);
    await expect(page.locator('.ax-home-section[aria-label="Recent billing activity"]')).toBeVisible();

    if (isMobile) {
      await page.evaluate(() => {
        window.localStorage.setItem("accrue_theme", "dark");
        document.cookie = "accrue_theme=dark; path=/; max-age=31536000; samesite=lax";
      });
    } else {
      // The theme picker is a radiogroup; "Dark" is a role="radio" segment.
      await page.getByRole("radio", { name: "Dark" }).click();
      await expect
        .poll(() => page.evaluate(() => window.localStorage.getItem("accrue_theme")))
        .toBe("dark");
      await expect(page.locator("html")).toHaveAttribute("data-theme", "dark");
    }

    await page.reload();
    await expect(page.locator("html")).toHaveAttribute("data-theme", "dark");

    if (isMobile) {
      await expect(page.getByRole("button", { name: "Menu" })).toBeVisible();
    } else {
      await expect(page.getByRole("complementary", { name: "Admin navigation" })).toBeVisible();
      // The sidebar brand renders as a logo with the app name as its accessible name.
      // Under the served `accrue` brand profile (CI sets it) that is "Accrue Admin";
      // with no profile the e2e fixture brand "Accrue Ops" is shown.
      const brandName = process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE === "accrue" ? "Accrue Admin" : "Accrue Ops";
      await expect(page.getByRole("img", { name: brandName, exact: true })).toBeVisible();
    }
  });

  test("operator can replay one webhook and bulk requeue a DLQ slice", async ({ page, request }) => {
    const data = await seed(request, "operator-flows");

    await login(page, `/billing/webhooks/${data.single_webhook_id}`);
    await expect(page.getByRole("heading", { name: "Invoice payment failed", level: 1 })).toBeVisible();
    await expect(page.locator("[aria-label='Breadcrumb'] [aria-current='page']")).toHaveText("Webhook evt_e2e_single");
    await page.getByRole("button", { name: "Replay webhook" }).click();
    const replayDialog = page.getByRole("dialog", { name: "Confirm webhook replay" });
    await expect(replayDialog).toBeVisible({ timeout: 15_000 });
    await replayDialog.locator("[data-role='confirm-replay']").click();
    const replayStepUp = page.locator("#accrue-admin-step-up-dialog");
    await expect(replayStepUp).toBeVisible();
    await replayStepUp.locator("input[name='code']").fill("123456");
    await replayStepUp.locator("form[phx-submit='step_up_submit']").evaluate((form) => form.requestSubmit());
    // Replay confirmation is a "Replay queued" notice (Copy.webhook_replay_queued_notice).
    const replayNotice = page.getByRole("region", { name: "Notifications" });
    await expect(replayNotice).toContainText("Replay queued", { timeout: 15_000 });
    await expect(replayNotice).toContainText("Check Webhook activity for the next delivery attempt.");

    await reset(request);
    await seed(request, "operator-flows");
    // Webhooks default to Live mode and the seeded deliveries are Test-mode, so the
    // replay queue is entered with livemode=false.
    await login(page, "/billing/webhooks?type=customer.subscription.updated&status=failed&livemode=false");

    // The filtered replay queue keeps the stable "Webhooks" h1 (the page no longer
    // swaps in a task-oriented headline); the filters carry the queue context.
    await expect(page.getByRole("heading", { name: "Webhooks", level: 1 })).toBeVisible();
    await expect(page.locator("#webhooks-filter-status")).toHaveValue("failed");

    // Bulk replay is selection-driven (h72): select the visible failed rows, then
    // the bulk-action button appears and opens the confirm panel. The old
    // prepare-bulk-replay / confirm-bulk-replay roles were removed.
    await page.locator("[data-role='toggle-all']:visible, [data-role='toggle-all-mobile']:visible").click();
    await page.locator("[data-role='bulk-action']").click();
    await expect(page.locator("[data-role='bulk-replay-confirm']")).toBeVisible();
    const review = page.locator("[data-role='bulk-replay-confirm']");
    await expect(review).toContainText(/Only deliveries still eligible when confirmed will be queued/);
    await expect(review).toContainText(/Queue acceptance does not mean processing is complete/);
    await page.locator("[data-role='confirm-retry-selected']").click();
    const retryStepUp = page.locator("#accrue-admin-step-up-dialog");
    await expect(retryStepUp).toBeVisible();
    await retryStepUp.locator('input[name="code"]').fill("123456");
    await retryStepUp.locator('form[phx-submit="step_up_submit"]').evaluate((form) => form.requestSubmit());
    await expect(page.getByText(/Queued \d+ delivery\. 0 skipped; 0 denied; 0 failed; 0 unknown\./)).toBeVisible({ timeout: 15_000 });

    const countsResponse = await request.get("/__e2e__/counts");
    const counts = await countsResponse.json();
    expect(counts.admin_events).toBeGreaterThanOrEqual(1);
  });

  test("operator refund flow requires step-up and records fee-aware outcome", async ({
    page,
    request
  }) => {
    const data = await seed(request, "operator-flows");

    await login(page, `/billing/payments/${data.charge_id}`);
    await expect(page.getByRole("heading", { name: "Payment", exact: true })).toBeVisible();
    await expect(page.locator("#charge-provider-id")).toHaveText("ch_e2e_refund");

    await page.getByRole("button", { name: /refund charge/i }).click();
    const refundDrawer = page.locator("#charge-refund-drawer [role='dialog']");
    await expect(refundDrawer).toBeVisible();
    await expect(refundDrawer).toContainText("available to refund");
    await expect(refundDrawer.locator("input[name='amount']")).not.toHaveValue("");

    await refundDrawer.locator("[data-role='refund-form'] input[name='amount']").fill("40.00");
    await refundDrawer.locator("[data-role='refund-form'] select[name='reason']").selectOption("requested_by_customer");
    await refundDrawer.getByRole("button", { name: "Confirm refund", exact: true }).click();
    const stepUp = page.locator("#accrue-admin-step-up-dialog");
    await expect(stepUp).toBeVisible();
    await expect(stepUp.getByRole("heading", { name: "Verify your identity" })).toBeVisible();
    await expect(stepUp).toContainText("authenticator app");

    await stepUp.locator("input[name='code']").fill("123456");
    await stepUp.locator("form[phx-submit='step_up_submit']").evaluate((form) => form.requestSubmit());

    const outcome = page.locator("[data-role='refund-outcome']");
    await expect(outcome).toHaveAttribute("data-new-refund", "");
    await expect(outcome.locator(".ax-status-badge")).toHaveText("Succeeded");
    await expect(outcome).toContainText("Just submitted");

    const countsResponse = await request.get("/__e2e__/counts");
    const counts = await countsResponse.json();
    expect(counts.admin_events).toBeGreaterThanOrEqual(2);
  });
});
