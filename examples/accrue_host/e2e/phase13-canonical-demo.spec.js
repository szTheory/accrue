// @ts-check
const fs = require("node:fs");
const path = require("node:path");
const { test, expect } = require("./support/test.js");
const { readFixture, reseedFixture, login, workspaceBillingLink, waitForLiveView } = require("./support/fixture.js");
const { expectNoHorizontalOverflow, expectVisibleInViewport } = require("./support/overflow.js");
// The admin Home h1 is "Recent activity" (it was "Billing operations" before the 2026-10-12
// owner-feedback series, 3d7d949d..b4a7eeac); it is the always-present Home heading, unlike the
// old "What needs attention now", which only shows for an empty attention rail.
const HOME_INTRO_HEADLINE = "Recent activity";

const copyStrings = JSON.parse(
  fs.readFileSync(path.join(__dirname, "generated", "copy_strings.json"), "utf8")
);

async function captureState(page, testInfo, name) {
  const screenshotDir = path.join(process.cwd(), "test-results", "phase15-trust", testInfo.project.name);
  const screenshotPath = path.join(screenshotDir, `${name}.png`);

  fs.mkdirSync(screenshotDir, { recursive: true });
  await page.screenshot({ path: screenshotPath, fullPage: true });
  await testInfo.attach(`${testInfo.project.name}-${name}`, { path: screenshotPath, contentType: "image/png" });
}

async function assertResponsiveState(page, label, checks) {
  await expectNoHorizontalOverflow(page, label);

  for (const check of checks) {
    await expectVisibleInViewport(check.locator, check.label);
  }
}

async function measureVisibleTransition(page, label, action, visibleLocator) {
  const budget_ms = 1500;
  const startedAt = Date.now();

  await action();
  await expect(visibleLocator).toBeVisible();

  const elapsed_ms = Date.now() - startedAt;

  expect(
    elapsed_ms,
    `release-blocking ${label} transition exceeded ${budget_ms}ms`
  ).toBeLessThanOrEqual(budget_ms);

  return elapsed_ms;
}

async function postSignedWebhook(page, fixture) {
  const webhook = fixture.first_run_webhook;
  const response = await page.evaluate(async ({ payload, signature }) => {
    const result = await fetch("/webhooks/stripe", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "stripe-signature": signature
      },
      body: payload
    });

    return {
      ok: result.ok,
      status: result.status,
      statusText: result.statusText,
      body: await result.text()
    };
  }, webhook);

  expect(response.ok, `signed webhook POST failed: ${response.status} ${response.statusText}\n${response.body}`).toBe(
    true
  );
  expect(JSON.parse(response.body)).toEqual({ ok: true });
}

/**
 * Desktop events table uses `<td>` cells; mobile card rows surface the event as body copy. The
 * events index shows the presentation label for `admin.webhook.replay.completed`
 * (AccrueAdmin.EventPresentation), not the raw type.
 */
function replayAuditEventLocator(page, testInfo) {
  if (testInfo.project.name === "chromium-mobile") {
    return page.locator("article").filter({ hasText: "Webhook replay result recorded" });
  }

  // Anchored so we don't also match the row-select cell, whose accessible name starts with
  // "Select" (bulk-select column added in v1.53).
  return page.getByRole("cell", { name: /^Webhook replay result recorded/ });
}

test("@phase15-trust canonical first-run and admin replay walkthrough stays release-blocking", async ({
  page,
  context,
  sandboxId
}, testInfo) => {
  reseedFixture();
  const fixture = readFixture();
  const alphaSlug = fixture.org_alpha_slug;
  if (typeof alphaSlug === "string" && alphaSlug.length > 0) {
    expect(alphaSlug).toContain("host-e2e");
  }

  const adminNavigationLocator =
    testInfo.project.name === "chromium-mobile"
      ? page.getByRole("button", { name: "Menu" })
      : page.getByRole("link", { name: /Webhooks/i }).first();

  page.on("pageerror", (error) => console.error(`browser page error: ${error.message}`));
  page.on("requestfailed", (request) => {
    console.error(`browser request failed: ${request.method()} ${request.url()} ${request.failure()?.errorText}`);
  });

  await login(page, fixture, fixture.normal_email, sandboxId);
  await expect(workspaceBillingLink(page)).toBeVisible();
  await workspaceBillingLink(page).click();
  await expect(page.getByRole("heading", { name: "Workspace billing" })).toBeVisible();
  await waitForLiveView(page);
  await expect(page.getByText("No workspace subscription yet")).toBeVisible();
  const currentSubscription = page.getByTestId("current-subscription");
  await assertResponsiveState(page, "first-run billing empty state", [
    {
      locator: page.getByRole("button", { name: "Choose Launch" }),
      label: "primary action"
    },
    {
      locator: page.getByText("No workspace subscription yet"),
      label: "empty state copy"
    }
  ]);
  await captureState(page, testInfo, "first-run-billing-empty");

  await page
    .locator("[data-plan-id='price_basic']")
    .getByRole("button", { name: "Choose Launch" })
    .click();

  try {
    await expect(page.getByText("Subscription started.")).toBeVisible({ timeout: 15_000 });
  } catch (error) {
    console.error("subscription start did not reach expected browser state");
    console.error(`url: ${page.url()}`);
    console.error((await page.locator("body").innerText()).slice(0, 2000));
    throw error;
  }

  await expect(page.getByRole("heading", { name: "Current subscription" })).toBeVisible();
  await expect(currentSubscription.getByText("Launch", { exact: true })).toBeVisible();
  await postSignedWebhook(page, fixture);
  await assertResponsiveState(page, "first-run subscription started state", [
    {
      locator: page.getByRole("heading", { name: "Current subscription" }),
      label: "subscription started heading"
    },
    {
      locator: currentSubscription.getByText("Launch", { exact: true }),
      label: "subscription started details"
    }
  ]);
  await captureState(page, testInfo, "first-run-subscription-started");

  await context.clearCookies();
  await login(page, fixture, fixture.admin_email, sandboxId);

  const billingElapsedMs = await measureVisibleTransition(
    page,
    "/admin admin dashboard",
    () => page.goto("/admin"),
    page.getByRole("heading", { name: HOME_INTRO_HEADLINE })
  );

  expect(billingElapsedMs).toBeGreaterThanOrEqual(0);
  await assertResponsiveState(page, "admin dashboard", [
    {
      locator: page.getByRole("heading", { name: HOME_INTRO_HEADLINE }),
      label: "admin dashboard summary"
    },
    {
      locator: adminNavigationLocator,
      label: "admin navigation"
    }
  ]);
  await captureState(page, testInfo, "admin-dashboard");

  const webhookElapsedMs = await measureVisibleTransition(
    page,
    "/admin/webhooks/:id detail",
    () => page.goto(`/admin/webhooks/${fixture.webhook_id}`),
    page.locator('[data-role="webhook-page-header"] h1').getByText("Invoice payment failed", { exact: true })
  );

  expect(webhookElapsedMs).toBeGreaterThanOrEqual(0);
  await expect(page).toHaveURL(new RegExp(`/admin/webhooks/${fixture.webhook_id}$`));
  await assertResponsiveState(page, "webhook replay detail", [
    {
      locator: page.locator('[data-role="webhook-page-header"] h1').getByText("Invoice payment failed", { exact: true }),
      label: "webhook detail heading"
    },
    {
      locator: page.locator("[data-role='replay-single']"),
      label: "replay control"
    }
  ]);
  await captureState(page, testInfo, "admin-webhook-detail");

  await page.locator("[data-role='replay-single']").click();
  const replayConfirm = page.getByRole("dialog", { name: "Confirm webhook replay" });
  await expect(replayConfirm).toBeVisible({ timeout: 15_000 });
  // The redesigned replay drawer states the effect in its description
  // (AccrueAdmin.Copy webhook replay drawer description) and carries the webhook identity
  // and scope as labelled facts, so assert the stable description plus the exact processor id.
  await expect(replayConfirm.getByText("This queues another delivery attempt.")).toBeVisible({
    timeout: 15_000
  });
  await expect(replayConfirm.getByText("evt_host_browser_replay", { exact: true })).toBeVisible();
  await replayConfirm.locator("[data-role='confirm-replay']").click();
  const stepUpDialog = page.getByRole("dialog", { name: "Step-up required" });
  await expect(stepUpDialog).toBeVisible({ timeout: 15_000 });
  await stepUpDialog.getByRole("textbox", { name: "Verification code" }).fill("123456");
  await stepUpDialog.getByRole("button", { name: "Verify identity" }).click();
  await expect(stepUpDialog).toBeHidden({ timeout: 15_000 });
  await waitForLiveView(page);
  // The replay outcome is the "Replay queued" notice (AccrueAdmin.Copy.webhook_replay_queued_notice/0).
  await expect(page.locator(".ax-flash").getByText("Replay queued", { exact: true })).toBeVisible({
    timeout: 15_000
  });

  const auditElapsedMs = await measureVisibleTransition(
    page,
    "admin replay audit",
    () => page.goto(`/admin/events?source_webhook_event_id=${fixture.webhook_id}&actor_type=admin`),
    replayAuditEventLocator(page, testInfo)
  );

  expect(auditElapsedMs).toBeGreaterThanOrEqual(0);
  await assertResponsiveState(page, "admin replay audit event", [
    {
      locator: replayAuditEventLocator(page, testInfo),
      label: "replay audit row"
    },
    {
      locator: page.getByRole("heading", { name: copyStrings.events_list_heading }),
      label: "audit heading"
    }
  ]);
  await captureState(page, testInfo, "admin-replay-audit");

  if (process.env.ACCRUE_HOST_PLAYWRIGHT_VIDEO === "1") {
    const recording = page.video();

    if (recording) {
      const destDir = path.join(process.cwd(), "test-results", "phase15-trust-videos", testInfo.project.name);
      const dest = path.join(destDir, "admin-billing-walkthrough.webm");
      fs.mkdirSync(destDir, { recursive: true });
      // Playwright only finalizes `.webm` after the context closes; `saveAs` waits for that.
      await context.close();
      await recording.saveAs(dest);
    }
  }
});
