const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed } = require("./support/admin-visual-helpers");

test.use({ trace: "off" });

const REPO_ROOT = path.resolve(__dirname, "../..");
const CAPTURE_ROOT = path.join(
  REPO_ROOT,
  ".planning/phases/257.4-record-identity-and-copy-affordances/identity-captures"
);

function sha256(filePath) {
  return crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");
}

async function waitForMainLiveView(page) {
  await page.waitForFunction(
    () => Boolean(window.liveSocket?.main?.isConnected?.()),
    null,
    { timeout: 15_000 }
  );
}

async function loginScenario(page, target, scenario) {
  await page.goto(
    `/__e2e__/login?to=${encodeURIComponent(target)}&scenario=${encodeURIComponent(scenario)}`
  );
}

async function captureMatchedCustomerScreens(page, testInfo, fixture, route) {
  const captureLabel = process.env.PHASE2574_CAPTURE_LABEL;
  if (!captureLabel) return;

  const outputDirectory = path.join(CAPTURE_ROOT, captureLabel);
  fs.mkdirSync(outputDirectory, { recursive: true });

  const sourcePaths = [
    "accrue_admin/lib/accrue_admin/live/customers_live.ex",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/assets/css/theme.css",
    "accrue_admin/test/support/e2e_fixtures.ex"
  ];
  const sourceHashes = Object.fromEntries(
    sourcePaths.map((relativePath) => [
      relativePath,
      sha256(path.join(REPO_ROOT, relativePath))
    ])
  );
  const captures = [];

  async function save(width, theme) {
    await page.setViewportSize({ width, height: 900 });
    const root = page.locator("html");
    await expect(root).toHaveAttribute("data-theme", theme);
    const profile = await page
      .locator('.ax-shell[data-admin-profile="accrue"]')
      .getAttribute("data-admin-profile");
    expect(profile).toBe("accrue");

    const filename = `F02-customer-${width}x900-${theme}.png`;
    const filePath = path.join(outputDirectory, filename);
    if (fs.existsSync(filePath)) throw new Error(`Refusing to overwrite immutable capture ${filePath}`);
    await page.screenshot({ path: filePath, animations: "disabled" });

    captures.push({
      finding: "F02",
      side: captureLabel.endsWith("before") ? "before" : "after",
      path: path.relative(REPO_ROOT, filePath),
      sha256: sha256(filePath),
      route: new URL(page.url()).pathname + new URL(page.url()).search,
      scenario: "customer-investigation / one Northstar Research customer under its authorized organization",
      fixture_customer_id: String(fixture.customer_id),
      viewport: { width, height: 900 },
      device_pixel_ratio: await page.evaluate(() => window.devicePixelRatio),
      theme,
      zoom: 1,
      brand_profile: profile,
      captured_from_test_output: path.relative(REPO_ROOT, testInfo.outputDir)
    });
  }

  await page.getByRole("radio", { name: "Light" }).click();
  await expect(page.locator("html")).toHaveAttribute("data-theme", "light");
  await save(1280, "light");
  await save(320, "light");

  await page.setViewportSize({ width: 1280, height: 900 });
  await page.getByRole("radio", { name: "Dark" }).click();
  await expect(page.locator("html")).toHaveAttribute("data-theme", "dark");
  await save(320, "dark");

  await page.setViewportSize({ width: 1280, height: 900 });
  await page.getByRole("radio", { name: "Light" }).click();
  await expect(page.locator("html")).toHaveAttribute("data-theme", "light");

  const manifestPath = path.join(outputDirectory, "manifest.json");
  if (fs.existsSync(manifestPath)) throw new Error(`Refusing to overwrite immutable manifest ${manifestPath}`);
  fs.writeFileSync(
    manifestPath,
    `${JSON.stringify(
      {
        phase: "257.4-02",
        owner_source: ".planning/todos/evidence/2026-11-11-admin-collection-feedback/customer-identity-crop.png",
        owner_source_sha256: "7b6dae9dcae5eacdaa20f35e5c89b7cea5377228225c265429f396bac0aefe3d",
        owner_route: "/billing/customers",
        source_revision: execFileSync("git", ["rev-parse", "HEAD"], {
          cwd: REPO_ROOT,
          encoding: "utf8"
        }).trim(),
        source_sha256: sourceHashes,
        captures
      },
      null,
      2
    )}\n`
  );
}

test.describe("Phase 257.4 identity Customer", () => {
  test.describe.configure({ timeout: 120_000 });

  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.4 identity Customer labels its exact record and returns to the scoped filtered list", async ({ page, request }) => {
    const fixture = await seed(request, "customer-investigation");
    const org = fixture.organization.slug;
    const reproductionRoute = `/billing/customers?org=${encodeURIComponent(org)}`;
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.addInitScript(() => {
      window.__phase2574CustomerClipboardWrites = [];
      Object.defineProperty(navigator, "clipboard", {
        configurable: true,
        value: {
          writeText(value) {
            window.__phase2574CustomerClipboardWrites.push(value);
            return Promise.resolve();
          }
        }
      });
    });
    await loginScenario(page, reproductionRoute, "customer-investigation");
    await waitForMainLiveView(page);
    await expect(page.locator('.ax-shell[data-admin-profile="accrue"]')).toHaveCount(1);
    await expect(page.locator(".ax-active-org-name")).toHaveText("Northstar Research");
    await expect(page.locator(`[data-row-id="${fixture.customer_id}"]:visible`)).toHaveCount(1);

    await captureMatchedCustomerScreens(page, test.info(), fixture, reproductionRoute);

    const filteredRoute = `${reproductionRoute}&q=Northstar%20Research`;
    await page.goto(filteredRoute);
    await waitForMainLiveView(page);
    const row = page.locator(`[data-ax-list="customers"] [data-row-id="${fixture.customer_id}"]:visible`);
    await expect(row).toHaveCount(1);
    const identity = row.locator('[data-role="identity-cell"]');
    await expect(identity).toContainText("Northstar Research");
    await expect(identity).toContainText(/@/);

    const copyButton = identity.getByRole("button", { name: "Copy Processor customer ID" });
    await expect(copyButton).toHaveAttribute("data-clipboard-label", "Processor customer ID");
    await expect(copyButton).toHaveAttribute("data-clipboard-text", "cus_N8rQ4tY6mK2pL9");
    await expect(identity).toContainText("Processor customer ID");
    const routeBeforeCopy = page.url();
    await copyButton.focus();
    await page.keyboard.press("Enter");
    await expect.poll(() => page.evaluate(() => window.__phase2574CustomerClipboardWrites)).toEqual([
      "cus_N8rQ4tY6mK2pL9"
    ]);
    await expect(page.locator('[data-ax-toast][role="status"]')).toContainText(
      "Copied Processor customer ID to clipboard"
    );
    await expect(copyButton).toBeFocused();
    expect(page.url()).toBe(routeBeforeCopy);

    const customerLink = identity.getByRole("link", { name: "Northstar Research" });
    const detailUrl = new URL(await customerLink.getAttribute("href"), page.url());
    expect(detailUrl.pathname).toBe(`/billing/customers/${fixture.customer_id}`);
    expect(detailUrl.searchParams.get("org")).toBe(org);
    const returnUrl = new URL(detailUrl.searchParams.get("return_to"), page.url());
    expect(returnUrl.pathname).toBe("/billing/customers");
    expect(returnUrl.searchParams.get("org")).toBe(org);
    expect(returnUrl.searchParams.get("q")).toBe("Northstar Research");

    await customerLink.click();
    await expect(page).toHaveURL(new RegExp(`/billing/customers/${fixture.customer_id}\\?`));
    const returnLink = page.getByRole("link", { name: "Back to customers" });
    await expect(returnLink).toHaveAttribute("href", new RegExp(`^/billing/customers\\?org=${org}`));
    await expect(returnLink).toHaveAttribute("href", /q=Northstar\+Research/);
    await returnLink.click();
    await expect(page).toHaveURL(/\/billing\/customers\?/);
    await expect(page.locator(".ax-active-org-name")).toHaveText("Northstar Research");
    await expect(page.locator("#customers-filter-q")).toHaveValue("Northstar Research");
    await expect(page.locator(`[data-row-id="${fixture.customer_id}"]:visible`)).toHaveCount(1);
  });
});
