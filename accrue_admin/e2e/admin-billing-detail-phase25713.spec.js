const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");

const { test, expect } = require("@playwright/test");
const { login, reset, seed } = require("./support/admin-visual-helpers.js");
const { discoverStorybookStoryUrls, setSettledThemeForScan } = require("./phase200-storybook-helpers.js");

const REPO_ROOT = path.resolve(__dirname, "../..");
const PHASE_DIR = ".planning/phases/257.13-residual-billing-detail-evidence-and-legibility";
const EVIDENCE_ROOT = path.join(REPO_ROOT, PHASE_DIR, "evidence");
const STORY_ROOT = "/billing/dev/storybook";
const INVOICE_STORY_PATH = `${STORY_ROOT}/pages/billing_records`;
const INVOICE_STORY_TAB = "invoice_detail_default";
const INVOICE_ENTRY = "screen.invoice.detail";
const STAGE = process.env.PHASE25713_LAYOUT_STAGE || "before";
const NONCE = process.env.PHASE252_E2E_NONCE;

test.use({ trace: "off" });

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

async function waitForMounted(page) {
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#main-content")).toBeVisible();
  await page.evaluate(() => document.fonts.ready);
}

async function waitForStorybook(page) {
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#psb-story-live")).toBeVisible();
  await page.evaluate(() => document.fonts.ready);
}

async function openCatalogPair(page, route, entryId, state) {
  const base = new URL(route, page.url());
  const markerSelector = `[data-catalog-entry="${entryId}"][data-catalog-state="${state}"]`;
  await page.goto(`${base.pathname}${base.search}`);
  await waitForStorybook(page);

  let marker = page.locator(`#psb-story-live ${markerSelector}`).first();
  if (await marker.isVisible().catch(() => false)) return `${base.pathname}${base.search}`;

  const tabs = await page.locator("#psb-story-live .psb-story-nav-form select option").evaluateAll((options) =>
    options.map((option) => option.value).filter(Boolean)
  );
  const links = await page.locator('#psb-story-live nav a[phx-click="psb-set-tab"][phx-value-tab]').evaluateAll((anchors) =>
    anchors.map((anchor) => anchor.getAttribute("phx-value-tab")).filter(Boolean)
  );

  const tabCandidates = [INVOICE_STORY_TAB, ...tabs, ...links];
  for (const tab of new Set(tabCandidates)) {
    const url = new URL(base);
    url.searchParams.set("tab", tab);
    await page.goto(`${url.pathname}${url.search}`);
    await waitForStorybook(page);
    marker = page.locator(`#psb-story-live ${markerSelector}`).first();
    if (await marker.isVisible().catch(() => false)) return `${url.pathname}${url.search}`;
  }

  throw new Error(`Storybook did not render ${entryId}/${state} on ${base.pathname}`);
}

async function measureShell(page, selector = ".ax-shell-host") {
  return page.locator(selector).evaluate((host) => {
    const rect = (element) => {
      const bounds = element.getBoundingClientRect();
      return {
        x: Math.round(bounds.x * 100) / 100,
        y: Math.round(bounds.y * 100) / 100,
        width: Math.round(bounds.width * 100) / 100,
        height: Math.round(bounds.height * 100) / 100,
        right: Math.round(bounds.right * 100) / 100,
        bottom: Math.round(bounds.bottom * 100) / 100,
      };
    };
    const shell = host.querySelector(".ax-shell");
    const page = host.querySelector(".ax-page");
    const main = host.querySelector("#main-content");
    const title = host.querySelector(".ax-page-header h1, .ax-page h1");
    const logo = host.querySelector('[data-admin-profile-mark="light"], .ax-sidebar-logo-mark');
    const style = title ? getComputedStyle(title) : null;
    return {
      viewport: { width: innerWidth, height: innerHeight },
      document_scroll_width: document.documentElement.scrollWidth,
      host: rect(host),
      host_client_width: host.clientWidth,
      host_scroll_width: host.scrollWidth,
      shell: shell ? rect(shell) : null,
      shell_client_width: shell?.clientWidth ?? null,
      shell_scroll_width: shell?.scrollWidth ?? null,
      main: main ? rect(main) : null,
      page: page ? rect(page) : null,
      page_client_width: page?.clientWidth ?? null,
      page_scroll_width: page?.scrollWidth ?? null,
      title: title ? { text: title.innerText, font_family: style.fontFamily } : null,
      brand: {
        profile: shell?.getAttribute("data-admin-profile") ?? null,
        theme: shell?.getAttribute("data-theme") ?? null,
        palette: shell ? getComputedStyle(shell).getPropertyValue("--ax-base").trim() : null,
        mark_present: Boolean(logo),
        fonts_ready: document.fonts.status === "loaded",
      },
    };
  });
}

async function capture(page, directory, filename) {
  const file = path.join(directory, filename);
  if (fs.existsSync(file)) throw new Error(`Refusing to replace immutable evidence image: ${file}`);
  const bytes = await page.screenshot({ path: file, animations: "disabled" });
  return { path: path.relative(REPO_ROOT, file), sha256: sha256(bytes), bytes: bytes.length };
}

test("@phase25713-layout measures mounted viewport, embedded host, and skip focus", async ({ page, request }, testInfo) => {
  test.setTimeout(120_000);
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Admin port").not.toBe(42179);
  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  const health = await healthResponse.json();
  expect(health.nonce).toBe(NONCE);

  const evidenceDir = path.join(EVIDENCE_ROOT, `layout-${STAGE}-${NONCE}`);
  if (fs.existsSync(evidenceDir)) throw new Error(`Refusing to replace immutable evidence directory ${evidenceDir}`);
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(evidenceDir, { recursive: false });
  await reset(request);
  await seed(request, "admin-catalog-storybook");
  const fixture = await seed(request, "phase241-review-matrix");
  const sourcePaths = [
    "accrue_admin/e2e/admin-billing-detail-phase25713.spec.js",
    "accrue_admin/lib/accrue_admin/components/app_shell.ex",
    "accrue_admin/lib/accrue_admin/components/topbar.ex",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/storybook/_support/admin_catalog_story.ex",
    "storybook/pages/billing_records.story.exs",
  ];
  const sourceSha256 = Object.fromEntries(sourcePaths.map((file) => [
    file,
    sha256(fs.readFileSync(path.join(REPO_ROOT, file))),
  ]));
  const screenshots = {};
  const measurements = { mounted: [], embedded: [] };

  const customerReturn = `/billing/customers/${fixture.customer_id}?tab=invoices`;
  const mountedRoute = `/billing/invoices/${fixture.invoice_id}?return_to=${encodeURIComponent(customerReturn)}`;
  await page.setViewportSize({ width: 320, height: 900 });
  await login(page, mountedRoute);
  await waitForMounted(page);
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
  await expect(page).toHaveURL(new RegExp(`/billing/invoices/${fixture.invoice_id}`));
  await expect(page.locator(".ax-page")).toContainText("E2E-199-JPY-001");
  await expect(page.locator(".ax-page")).toContainText("Open");
  measurements.mounted.push({ route: mountedRoute, ...(await measureShell(page)) });
  const skip = page.locator(".ax-skip-link");
  const tabOrder = [];
  let firstTab = null;
  for (let index = 0; index < 40; index += 1) {
    await page.keyboard.press("Tab");
    const active = await page.evaluate(() => {
      const element = document.activeElement;
      return {
        tag: element?.tagName?.toLowerCase() ?? null,
        id: element?.id ?? null,
        class_name: typeof element?.className === "string" ? element.className : null,
        skip_link: Boolean(element?.matches?.(".ax-skip-link")),
      };
    });
    if (index === 0) firstTab = active;
    tabOrder.push(active);
    if (active.skip_link) break;
  }
  await expect(skip).toBeFocused();
  await expect(skip).toBeVisible();
  const focusGeometry = await page.evaluate(() => {
    const bounds = (selector) => {
      const element = document.querySelector(selector);
      const rect = element.getBoundingClientRect();
      return { x: rect.x, y: rect.y, width: rect.width, height: rect.height, right: rect.right, bottom: rect.bottom };
    };
    const skip = bounds(".ax-skip-link");
    const timezone = bounds("#admin-time-preference");
    return {
      skip,
      timezone,
      intersects_timezone: skip.x < timezone.right && skip.right > timezone.x && skip.y < timezone.bottom && skip.bottom > timezone.y,
    };
  });
  screenshots.mounted_invoice_320 = await capture(page, evidenceDir, "mounted-invoice-320x900-light.png");
  await page.keyboard.press("Enter");
  await expect(page.locator("#main-content")).toBeFocused();
  measurements.mounted[0].skip_focus = focusGeometry;
  measurements.mounted[0].enter_target = await page.evaluate(() => document.activeElement?.id ?? null);
  const mountedReceipt = {
    schema: "phase25713-mounted-layout-v1",
    stage: STAGE,
    generated_at: new Date().toISOString(),
    route: mountedRoute,
    viewport: { width: 320, height: 900, theme: "light", zoom: 1, device_scale_factor: 1 },
    fixture: { customer_id: fixture.customer_id, invoice_id: fixture.invoice_id },
    source_sha256: sourceSha256,
    measurement: measurements.mounted[0],
    first_keyboard_tab: firstTab,
    keyboard_tab_order_until_skip_link: tabOrder,
    enter_target: measurements.mounted[0].enter_target,
    screenshot: screenshots.mounted_invoice_320,
  };
  const mountedReceiptPath = path.join(evidenceDir, `mounted-receipt-${NONCE}.json`);
  fs.writeFileSync(mountedReceiptPath, `${JSON.stringify(mountedReceipt, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.13 mounted layout receipt: ${path.relative(REPO_ROOT, mountedReceiptPath)}`);
  expect(firstTab?.skip_link, "the skip link is the first keyboard affordance").toBe(true);
  expect(measurements.mounted[0].enter_target).toBe("main-content");
  expect(focusGeometry.intersects_timezone, "the focused skip link must clear the timezone control").toBe(false);

  for (const width of [320, 321]) {
    await page.setViewportSize({ width, height: 900 });
    await page.goto(mountedRoute);
    await waitForMounted(page);
    measurements.mounted.push({ route: mountedRoute, ...(await measureShell(page)) });
  }

  await page.setViewportSize({ width: 1280, height: 900 });
  const discoveredRoutes = await discoverStorybookStoryUrls(page, { rootPath: STORY_ROOT, loginPath: "/__e2e__/login" });
  const storyRoute = discoveredRoutes.find(
    (route) => new URL(route, page.url()).pathname.replace(/\/$/, "") === INVOICE_STORY_PATH
  );
  expect(storyRoute, "native Storybook exposes the Billing Records page").toBeTruthy();
  const selectedStoryRoute = await openCatalogPair(page, storyRoute, INVOICE_ENTRY, "default");
  const selectedStoryMarker = page.locator(
    `#psb-story-live [data-catalog-entry="${INVOICE_ENTRY}"][data-catalog-state="default"]`
  ).first();
  await expect(selectedStoryMarker).toBeVisible();
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
  const embeddedHost = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-shell-host").first();
  await expect(embeddedHost).toBeVisible();

  for (const theme of ["light", "dark"]) {
    await setSettledThemeForScan(page, theme);
    for (const width of [320, 321]) {
      await embeddedHost.evaluate((host, measuredWidth) => {
        host.style.width = `${measuredWidth}px`;
        host.style.maxWidth = `${measuredWidth}px`;
      }, width);
      await page.evaluate(() => document.fonts.ready);
      const measured = await measureShell(page, "#psb-story-live .psb-sandbox.accrue-admin .ax-shell-host");
      measurements.embedded.push({ route: selectedStoryRoute, outer_viewport: page.viewportSize(), requested_host_width: width, ...measured });
      if (width === 320) {
        screenshots[`embedded_invoice_320_${theme}`] = await capture(page, evidenceDir, `storybook-invoice-host-320x900-${theme}.png`);
      }
    }
  }

  const receipt = {
    schema: "phase25713-layout-baseline-v1",
    stage: STAGE,
    generated_at: new Date().toISOString(),
    route_identity: { mounted: mountedRoute, embedded: selectedStoryRoute },
    lane: { name: "admin-test", nonce: NONCE, database: health.database, address: health.address, port, base_url: testInfo.project.use.baseURL },
    browser_identity: { device_scale_factor: 1, zoom: 1, mounted_viewports: ["320x900", "321x900"], embedded_outer_viewport: "1280x900", embedded_widths: [320, 321], themes: ["light", "dark"] },
    source_sha256: sourceSha256,
    measurements,
    first_keyboard_tab: firstTab,
    keyboard_tab_order_until_skip_link: tabOrder,
    screenshots,
    limits: [
      "Embedded width is the measured .ax-shell-host width inside the Phoenix Storybook sandbox; outer browser viewport remains 1280 CSS pixels.",
      "Mounted viewport width is the browser CSS viewport; it is measured separately from shell and page widths.",
      "Local browser rendering does not establish operator comprehension, adopter fit, or live-provider outcomes.",
    ],
  };
  const receiptPath = path.join(evidenceDir, `receipt-${NONCE}.json`);
  fs.writeFileSync(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.13 layout receipt: ${path.relative(REPO_ROOT, receiptPath)}`);
});
