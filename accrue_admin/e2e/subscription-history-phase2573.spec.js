const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed, login } = require("./support/admin-visual-helpers");

// Playwright's trace finalization times out for this history-heavy journey in the shared spec.
// Its screenshot and source manifest are the required durable evidence for this case.
test.use({ trace: "off" });

test.describe("Phase 257.3 Subscription preset history", () => {
  test.describe.configure({ timeout: 180_000 });

  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.3 filter Subscription: keeps presets, filters, history and scoped detail return aligned", async ({ page, request }, testInfo) => {
    const fixture = await seed(request, "phase191-matrix");
    const repoRoot = path.resolve(__dirname, "..");
    const sourceFiles = [
      "lib/accrue_admin/live/subscriptions_live.ex",
      "lib/accrue_admin/components/data_table.ex",
      "assets/css/app.css",
      "priv/static/accrue_admin.css",
      "e2e/subscription-history-phase2573.spec.js",
    ];
    const sourceHashes = Object.fromEntries(sourceFiles.map((relativePath) => [
      relativePath,
      crypto.createHash("sha256").update(fs.readFileSync(path.join(repoRoot, relativePath))).digest("hex"),
    ]));
    const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim();

    await page.emulateMedia({ colorScheme: "light" });
    await page.setViewportSize({ width: 1280, height: 900 });
    await login(page, "/billing/subscriptions");
    await page.waitForFunction(() => Boolean(window.liveSocket && window.liveSocket.isConnected()), null, { timeout: 15_000 });

    const presetNav = page.getByRole("navigation", { name: "Subscription presets" });
    const presetLinks = presetNav.getByRole("link");
    const expectCurrentPreset = async (name) => {
      const current = presetNav.locator('a[aria-current="page"]');
      if (name) await expect(current).toHaveText(new RegExp(`^\\s*${name} \\(\\d+\\)\\s*$`));
      else await expect(current).toHaveCount(0);
    };
    const visibleRows = page.locator('[data-ax-list="subscriptions"] [data-row-id]:visible');
    await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBe("past_due,canceling");
    await expectCurrentPreset("Past due or ending");

    const shell = page.locator("#accrue-admin-shell");
    const shellBox = await shell.boundingBox();
    // The shell is `min-height: 100vh`, so it fills the 1280x900 viewport and grows with
    // content (the redesigned toolbar/list can exceed 900px); it must never be shorter.
    expect(shellBox).toMatchObject({ x: 0, y: 0, width: 1280 });
    expect(shellBox.height).toBeGreaterThanOrEqual(900);
    const screenshotPath = testInfo.outputPath("subscription-presets-after-queue-light-1280x900.png");
    await shell.screenshot({ path: screenshotPath, animations: "disabled" });
    const capture = {
      path: path.relative(repoRoot, screenshotPath),
      sha256: crypto.createHash("sha256").update(fs.readFileSync(screenshotPath)).digest("hex"),
      route: new URL(page.url()).pathname + new URL(page.url()).search,
      scenario: "phase191-matrix / at-risk Subscription queue and visible preset group",
      fixture_subscription_id: String(fixture.at_risk_sub_id),
      fixture_customer_id: String(fixture.customer_id),
      viewport: { width: 1280, height: 900 },
      theme: "light",
      zoom: 1,
      capture_mode: "element screenshot of #accrue-admin-shell",
      shell_box: shellBox,
    };

    const query = page.locator("#subscriptions-filter-q");
    await query.focus();
    await page.keyboard.type("Café");
    await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe("Café");
    await page.keyboard.type(" Boundary");
    await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe("Café Boundary");
    await expect(visibleRows).toHaveCount(1);
    await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(fixture.at_risk_sub_id));

    await presetLinks.filter({ hasText: "All subscriptions" }).click();
    await expect.poll(() => new URL(page.url()).searchParams.get("view")).toBe("all");
    await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBeNull();
    await expectCurrentPreset("All subscriptions");
    await expect(visibleRows).toHaveCount(2);
    await expect(page.locator(`[data-ax-list="subscriptions"] [data-row-id="${fixture.subscription_id}"]:visible`)).toHaveCount(1);
    await expect(page.locator("input[name='status[]']:checked")).toHaveCount(0);

    await page.goBack();
    await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBe("past_due,canceling");
    await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe("Café Boundary");
    await expectCurrentPreset("Past due or ending");
    await expect(visibleRows).toHaveCount(1);
    await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(fixture.at_risk_sub_id));
    await page.goForward();
    await expect.poll(() => new URL(page.url()).searchParams.get("view")).toBe("all");
    await expectCurrentPreset("All subscriptions");

    const statusPicker = page.locator("#subscriptions-filter-status-picker");
    if (!(await statusPicker.evaluate((element) => element.open))) {
      await statusPicker.locator(":scope > summary").click();
    }
    await page.locator("input[name='status[]'][value='active']").check();
    await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBe("active");
    await expectCurrentPreset(null);
    await expect(page.locator("input[name='status[]']:checked")).toHaveValue("active");
    await expect(visibleRows).toHaveCount(1);
    await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(fixture.subscription_id));

    const outerDisclosure = page.locator(".ax-data-table-filter-disclosure").first();
    if (!(await outerDisclosure.evaluate((element) => element.open))) {
      await outerDisclosure.locator(":scope > summary").click();
    }
    const customerInput = page.locator("#subscriptions-filter-customer_id");
    await customerInput.fill(String(fixture.customer_id));
    await customerInput.press("Enter");
    await expect.poll(() => new URL(page.url()).searchParams.get("customer_id")).toBe(String(fixture.customer_id));
    await expect(outerDisclosure).toHaveAttribute("open", "");
    await expect(customerInput).toBeFocused();
    await expect.poll(() => page.evaluate(() => document.activeElement.matches(":focus-visible"))).toBe(true);
    await expect(visibleRows).toHaveCount(1);
    await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(fixture.subscription_id));

    await visibleRows.first().locator(`a[href*="/subscriptions/${fixture.subscription_id}"]`).click();
    await expect(page).toHaveURL(new RegExp(`/billing/subscriptions/${fixture.subscription_id}\\?return_to=`));
    await page.locator(".ax-subscription-detail-page .ax-breadcrumbs a").click();
    await expect(page).toHaveURL(/\/billing\/subscriptions\?/);
    await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBe("active");
    await expect.poll(() => new URL(page.url()).searchParams.get("customer_id")).toBe(String(fixture.customer_id));
    await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe("Café Boundary");
    await expectCurrentPreset(null);
    await expect(visibleRows).toHaveCount(1);
    await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(fixture.subscription_id));

    await query.fill("no matching subscription 2573");
    await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe("no matching subscription 2573");
    await expect(visibleRows).toHaveCount(0);
    await page.locator('form[data-role="filter-form"]').getByRole("link", { name: "Reset filters" }).click();
    await expect.poll(() => new URL(page.url()).searchParams.get("status")).toBe("past_due,canceling");
    await expect.poll(() => new URL(page.url()).searchParams.get("customer_id")).toBeNull();
    await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBeNull();
    await expectCurrentPreset("Past due or ending");
    await expect(visibleRows).toHaveCount(1);
    await expect(visibleRows.first()).toHaveAttribute("data-row-id", String(fixture.at_risk_sub_id));

    fs.writeFileSync(testInfo.outputPath("subscription-presets-after-manifest.json"), JSON.stringify({
      source_revision: sourceRevision,
      source_sha256: sourceHashes,
      captures: [capture],
      claim: "matched mounted after screenshot of the visible Subscription preset group at the fixed Admin shell viewport",
    }, null, 2) + "\n");
  });
});
