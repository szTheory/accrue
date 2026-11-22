const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed, login } = require("./support/admin-visual-helpers");
const { setSettledThemeForScan } = require("./phase200-storybook-helpers.js");

const repoRoot = path.resolve(__dirname, "../..");
const phaseEvidenceDir = path.resolve(
  repoRoot,
  ".planning/phases/257.9-connected-account-readiness-and-attention/evidence"
);
const captureStage = process.env.ACCRUE_PHASE2579_CAPTURE_STAGE;
const reviewEnabled = process.env.ACCRUE_PHASE2579_REVIEW === "1";
const connectedAccountId = "54c6ba10-1a7a-47fd-8f4f-c1ae9ce1b1c4";
const stripeAccountId = "acct_1Qr7Lm4Nv8Kp2Tx6";
const accountEmail = "payouts@harbor-market.example";
const filteredRoute = `/billing/connect?q=${encodeURIComponent(stripeAccountId)}&view=all`;
const scenario = "admin-catalog-storybook Harbor Market connected account / global Admin scope / light";
const sourcePaths = [
  "accrue_admin/e2e/admin-connect-readiness-phase2579.spec.js",
  "accrue_admin/e2e/support/admin-visual-helpers.js",
  "accrue_admin/e2e/phase200-storybook-helpers.js",
  "accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex",
  "accrue_admin/lib/accrue_admin/live/connect_account_live.ex",
  "accrue_admin/lib/accrue_admin/copy/connect.ex",
  "accrue_admin/lib/accrue_admin/queries/connect_accounts.ex",
  "accrue_admin/lib/accrue_admin/scoped_path.ex",
  "accrue_admin/lib/accrue_admin/owner_scope.ex",
  "accrue_admin/lib/accrue_admin/auth_hook.ex",
  "accrue_admin/lib/accrue_admin/router.ex",
  "accrue_admin/lib/accrue_admin/components/app_shell.ex",
  "accrue_admin/lib/accrue_admin/components/breadcrumbs.ex",
  "accrue_admin/lib/accrue_admin/components/data_table.ex",
  "accrue_admin/lib/accrue_admin/components/detail.ex",
  "accrue_admin/lib/accrue_admin/components/filter_chip_bar.ex",
  "accrue_admin/lib/accrue_admin/components/id_badge.ex",
  "accrue_admin/lib/accrue_admin/components/page_header.ex",
  "accrue_admin/lib/accrue_admin/components/sidebar.ex",
  "accrue_admin/lib/accrue_admin/components/stat_strip.ex",
  "accrue_admin/lib/accrue_admin/components/theme_picker.ex",
  "accrue_admin/lib/accrue_admin/components/topbar.ex",
  "accrue_admin/assets/css/app.css",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/assets/js/hooks/accrue_theme.js",
  "accrue_admin/priv/static/accrue_admin.css",
  "accrue_admin/priv/static/storybook.css",
  "accrue_admin/test/support/admin_catalog_test_fixtures.ex",
  "accrue_admin/storybook/_support/admin_catalog_connected_accounts_scenarios.ex"
];

test.skip(!reviewEnabled, "Opt in with ACCRUE_PHASE2579_REVIEW=1");
test.use({ trace: "off" });

function sha256File(filePath) {
  return crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");
}

function currentSourceHashes() {
  return Object.fromEntries(sourcePaths.map((relativePath) => [
    relativePath,
    sha256File(path.resolve(repoRoot, relativePath))
  ]));
}

function commitRevision() {
  return execFileSync("git", ["rev-parse", "HEAD"], {
    cwd: repoRoot,
    encoding: "utf8"
  }).trim();
}

function newRunSuffix() {
  return `${new Date().toISOString().replace(/[:.]/g, "-")}-${crypto.randomBytes(5).toString("hex")}`;
}

async function settledPilotContext(page, route) {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light" });
  await login(page, route);
  await expect(page.locator("#accrue-admin-shell").first()).toBeVisible();
  await expect(page.locator("#accrue-admin-shell").first()).toHaveAttribute("data-admin-profile", "accrue");
  await setSettledThemeForScan(page, "light");
  await page.locator('#accrue-admin-shell [data-theme-target="light"]').click();
  await expect(page.locator('#accrue-admin-shell [data-theme-target="light"]')).toHaveAttribute("aria-checked", "true");
  await expect(page.locator("html")).toHaveAttribute("data-theme", "light");
  await page.evaluate(async () => { await document.fonts.ready; });
}

async function resetScrollForCapture(page) {
  await page.evaluate(() => {
    if (document.activeElement instanceof HTMLElement) document.activeElement.blur();
    window.scrollTo(0, 0);
    for (const element of document.querySelectorAll("*")) element.scrollTop = 0;
  });
  await page.locator("h1").first().scrollIntoViewIfNeeded();
}

async function recordCapture(page, name, outputSuffix, captures) {
  await page.evaluate(async () => { await document.fonts.ready; });
  const imagePath = path.join(phaseEvidenceDir, `pilot-${captureStage}-${name}-${outputSuffix}.png`);
  fs.mkdirSync(phaseEvidenceDir, { recursive: true });
  await page.screenshot({ path: imagePath, fullPage: true, animations: "disabled" });
  const state = await page.evaluate(() => ({
    route: `${location.pathname}${location.search}`,
    viewport_css_px: { width: innerWidth, height: innerHeight },
    device_scale_factor: devicePixelRatio,
    visual_viewport_scale: window.visualViewport?.scale ?? null,
    theme: document.documentElement.dataset.theme || null,
    brand_profile: document.querySelector("#accrue-admin-shell")?.dataset.adminProfile || null,
    title_font: getComputedStyle(document.querySelector("h1") || document.body).fontFamily,
    shell_background: getComputedStyle(document.querySelector("#accrue-admin-shell") || document.body).backgroundColor
  }));
  expect(state.viewport_css_px).toEqual({ width: 1280, height: 900 });
  expect(state.device_scale_factor).toBe(1);
  expect(state.visual_viewport_scale).toBe(1);
  expect(state.theme).toBe("light");
  expect(state.brand_profile).toBe("accrue");
  captures.push({
    name,
    image: path.relative(repoRoot, imagePath),
    image_sha256: sha256File(imagePath),
    route: state.route,
    scenario,
    account: {
      local_record_id: connectedAccountId,
      stripe_account_id: stripeAccountId,
      email: accountEmail
    },
    host_scope: "Authorized global Admin session established by the existing __e2e__/login fixture; no organization URL parameter",
    viewport_css_px: state.viewport_css_px,
    device_scale_factor: state.device_scale_factor,
    theme: state.theme,
    zoom: state.visual_viewport_scale,
    brand_profile: state.brand_profile,
    settled_title_font: state.title_font,
    settled_shell_background: state.shell_background,
    source_revision: commitRevision(),
    source_sha256: currentSourceHashes()
  });
}

function appendReceipt(receipt) {
  fs.mkdirSync(phaseEvidenceDir, { recursive: true });
  const receiptPath = path.join(phaseEvidenceDir, `pilot-${captureStage}-${receipt.run_suffix}.json`);
  fs.writeFileSync(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, { flag: "wx" });
  return path.relative(repoRoot, receiptPath);
}

function expectSameFilteredCollection(urlValue) {
  const url = new URL(urlValue);
  expect(url.pathname).toBe("/billing/connect");
  expect(url.searchParams.get("q")).toBe(stripeAccountId);
  expect(url.searchParams.get("view")).toBe("all");
  expect(url.searchParams.has("org")).toBe(false);
}

async function waitForSettledAdminPage(page, expectedTheme) {
  await expect(page.locator("#accrue-admin-shell")).toBeVisible();
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
  await expect(page.locator("html")).toHaveAttribute("data-admin-profile", "accrue");
  if (expectedTheme) {
    await expect(page.locator("html")).toHaveAttribute("data-theme", expectedTheme);
    await expect.poll(() => page.evaluate(() => localStorage.getItem("accrue_theme"))).toBe(expectedTheme);
    await expect(page.locator(`[data-theme-target="${expectedTheme}"]`)).toHaveAttribute("aria-checked", "true");
  }
  await page.evaluate(async () => { await document.fonts.ready; });
  await expect.poll(
    () => page.evaluate(() => document.getAnimations({ subtree: true }).filter((animation) => animation.playState === "running").length),
    { timeout: 5_000, intervals: [50, 100, 200] }
  ).toBe(0);
}

async function inspectSettledBrandStyles(page, preference, colorScheme, checkpoint) {
  await waitForSettledAdminPage(page, preference);
  const effectiveTheme = preference === "system" ? colorScheme : preference;
  const result = await page.evaluate(() => {
    const shell = document.querySelector("#accrue-admin-shell");
    const heading = document.querySelector("main h1");
    const bodyText = document.querySelector(".ax-page-copy") || document.querySelector(".ax-body") || heading;
    const panel = document.querySelector(".ax-page .ax-card.ax-data-table-shell") ||
      document.querySelector(".ax-page .ax-summary-card") ||
      document.querySelector(".ax-page .ax-card");
    const navigation = document.querySelector("#admin-navigation");
    const activeNavigation = navigation?.querySelector(".ax-sidebar-link-active");
    const selectedControl = document.querySelector('[data-theme-target][aria-checked="true"]');
    const lightMark = document.querySelector(".ax-sidebar-logo-profile-light");
    const darkMark = document.querySelector(".ax-sidebar-logo-profile-dark");
    const parseColor = (value) => {
      if (typeof value !== "string") return null;
      const hex = value.trim().match(/^#([\da-f]{3}|[\da-f]{6})$/i);
      if (hex) {
        const digits = hex[1].length === 3 ? hex[1].split("").map((digit) => digit + digit).join("") : hex[1];
        return [0, 2, 4].map((offset) => parseInt(digits.slice(offset, offset + 2), 16) / 255);
      }
      const match = value.match(/rgba?\(([^)]+)\)/i);
      if (!match) return null;
      const channels = match[1].split(",").map((part) => Number.parseFloat(part.trim()));
      if (channels.length < 3 || channels.slice(0, 3).some((channel) => !Number.isFinite(channel))) return null;
      if (channels.length === 4 && channels[3] < 0.99) return null;
      return channels.slice(0, 3).map((channel) => channel / 255);
    };
    const luminance = (channels) => channels
      .map((channel) => channel <= 0.04045 ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4)
      .reduce((sum, channel, index) => sum + channel * [0.2126, 0.7152, 0.0722][index], 0);
    const contrastRatio = (foreground, background) => {
      const front = parseColor(foreground);
      const back = parseColor(background);
      if (!front || !back) return null;
      const values = [luminance(front), luminance(back)].sort((a, b) => b - a);
      return (values[0] + 0.05) / (values[1] + 0.05);
    };
    const visible = (element) => {
      if (!element) return false;
      const style = getComputedStyle(element);
      const bounds = element.getBoundingClientRect();
      return style.display !== "none" && style.visibility !== "hidden" && Number(style.opacity) > 0 && bounds.width > 0 && bounds.height > 0;
    };
    const textStyle = bodyText ? getComputedStyle(bodyText) : null;
    const titleStyle = heading ? getComputedStyle(heading) : null;
    const panelStyle = panel ? getComputedStyle(panel) : null;
    const navigationStyle = navigation ? getComputedStyle(navigation) : null;
    const selectedStyle = selectedControl ? getComputedStyle(selectedControl) : null;
    let effectiveTextBackground = null;
    for (let ancestor = bodyText; ancestor; ancestor = ancestor.parentElement) {
      const background = getComputedStyle(ancestor).backgroundColor;
      if (parseColor(background)) {
        effectiveTextBackground = background;
        break;
      }
    }
    const shellStyle = shell ? getComputedStyle(shell) : null;
    return {
      profile: shell?.dataset.adminProfile || null,
      preference: document.documentElement.dataset.theme || null,
      viewport: { width: innerWidth, height: innerHeight, devicePixelRatio },
      page_title_font: titleStyle?.fontFamily || null,
      page_title_color: titleStyle?.color || null,
      besley_loaded: document.fonts.check('600 28px "Besley"'),
      body_text_contrast: contrastRatio(textStyle?.color, effectiveTextBackground),
      body_text_background: effectiveTextBackground,
      panel: panelStyle ? { color: panelStyle.color, background: panelStyle.backgroundColor } : null,
      navigation: navigationStyle ? { color: navigationStyle.color, background: navigationStyle.backgroundColor } : null,
      active_navigation_label: activeNavigation?.innerText?.trim() || null,
      selected_control: selectedControl ? {
        preference: selectedControl.dataset.themeTarget,
        color: selectedStyle?.color || null,
        background: selectedStyle?.backgroundColor || null
      } : null,
      palette: shellStyle ? {
        base: shellStyle.getPropertyValue("--ax-base").trim(),
        elevated: shellStyle.getPropertyValue("--ax-elevated").trim(),
        primary: shellStyle.getPropertyValue("--ax-primary").trim(),
        muted: shellStyle.getPropertyValue("--ax-muted").trim()
      } : {},
      brand_marks: {
        light: visible(lightMark) && lightMark.complete && lightMark.naturalWidth > 0,
        dark: visible(darkMark) && darkMark.complete && darkMark.naturalWidth > 0
      },
      product_page_width_css_px: Math.round(document.querySelector(".ax-page")?.getBoundingClientRect().width || 0)
    };
  });
  const expectedPalette = effectiveTheme === "dark"
    ? { base: "#17392D", elevated: "#1F4538", primary: "#F3EEDF" }
    : { base: "#F3EEDF", elevated: "#FBF8F0", primary: "#17392D" };
  expect(result.profile, "the mounted Admin shell keeps the Accrue profile").toBe("accrue");
  expect(result.preference).toBe(preference);
  expect(result.viewport).toEqual({ width: 1280, height: 900, devicePixelRatio: 1 });
  expect(result.product_page_width_css_px).toBeGreaterThan(0);
  expect(result.page_title_font).toContain("Besley");
  expect(result.besley_loaded).toBeTruthy();
  expect(result.body_text_contrast).not.toBeNull();
  expect(result.body_text_contrast).toBeGreaterThanOrEqual(4.5);
  expect(result.panel?.background).toBeTruthy();
  expect(result.navigation?.background).toBeTruthy();
  expect(result.active_navigation_label).toBe("Connect");
  expect(result.selected_control).toMatchObject({ preference, color: expect.any(String), background: expect.any(String) });
  for (const [token, expected] of Object.entries(expectedPalette)) {
    expect(result.palette[token].toLowerCase(), `${token} palette token for ${effectiveTheme} theme`).toBe(expected.toLowerCase());
  }
  expect(result.brand_marks).toEqual(effectiveTheme === "dark" ? { light: false, dark: true } : { light: true, dark: false });
  return { checkpoint, preference, effective_theme: effectiveTheme, color_scheme: colorScheme, ...result };
}

async function measurePrimaryFilterControls(page) {
  return page.evaluate(() => {
    const form = document.querySelector("[data-role='filter-form']");
    const clear = form?.querySelector("[data-role='clear-filters']") || form?.querySelector(".ax-data-table-filter-clear-placeholder");
    const selectors = {
      search: document.querySelector("#connect-accounts-filter-q"),
      account_type: document.querySelector("#connect-accounts-filter-type"),
      reset: clear
    };
    return Object.fromEntries(Object.entries(selectors).map(([name, element]) => {
      if (!element) return [name, null];
      const rect = element.getBoundingClientRect();
      return [name, { x: rect.x, y: rect.y, width: rect.width, height: rect.height }];
    }));
  });
}

function expectStablePrimaryControls(before, after) {
  for (const [name, first] of Object.entries(before)) {
    const second = after[name];
    expect(second, `${name} stays present when secondary filters change`).toBeTruthy();
    for (const key of ["x", "y", "width", "height"]) {
      expect(Math.abs(first[key] - second[key]), `${name} ${key} remains stable`).toBeLessThanOrEqual(1);
    }
  }
}

async function assertNarrowControlsFit(page, viewportWidth) {
  const layout = await page.evaluate(() => {
    const product = document.querySelector(".ax-page");
    const form = document.querySelector("[data-role='filter-form']");
    const productRect = product?.getBoundingClientRect();
    const formRect = form?.getBoundingClientRect();
    const visibleBounds = Array.from(document.querySelectorAll(".ax-page [data-role='filter-form'] label, .ax-page [data-role='filter-form'] input, .ax-page [data-role='filter-form'] select, .ax-page [data-role='filter-form'] summary, .ax-page [data-role='filter-form'] [data-role='clear-filters']"))
      .filter((element) => {
        const style = getComputedStyle(element);
        return style.display !== "none" && style.visibility !== "hidden" && Number(style.opacity) > 0;
      })
      .map((element) => {
        const rect = element.getBoundingClientRect();
        return { selector: element.id || element.getAttribute("data-role") || element.tagName.toLowerCase(), left: rect.left, right: rect.right };
      });
    return {
      viewport_width: innerWidth,
      document_width: document.documentElement.scrollWidth,
      product_width: productRect ? productRect.width : 0,
      product_left: productRect?.left ?? 0,
      product_right: productRect?.right ?? 0,
      filter_width: formRect ? formRect.width : 0,
      filter_left: formRect?.left ?? 0,
      filter_right: formRect?.right ?? 0,
      clipped_controls: visibleBounds.filter((item) => item.left < -1 || item.right > innerWidth + 1)
    };
  });
  expect(layout.viewport_width).toBe(viewportWidth);
  expect(layout.document_width).toBeLessThanOrEqual(viewportWidth);
  expect(layout.product_width).toBeGreaterThan(0);
  expect(layout.product_left).toBeGreaterThanOrEqual(-1);
  expect(layout.product_right).toBeLessThanOrEqual(viewportWidth + 1);
  expect(layout.filter_width).toBeGreaterThan(0);
  expect(layout.filter_left).toBeGreaterThanOrEqual(-1);
  expect(layout.filter_right).toBeLessThanOrEqual(viewportWidth + 1);
  expect(layout.clipped_controls).toEqual([]);
  return layout;
}

async function prepareSearchedCollection(page, view) {
  const baseRoute = view === "all" ? "/billing/connect?view=all" : "/billing/connect?needs_attention=true";
  await page.goto(baseRoute);
  await waitForSettledAdminPage(page);
  const search = page.locator("#connect-accounts-filter-q");
  await expect(search).toBeVisible();
  await search.fill(stripeAccountId);
  await search.press("Enter");
  await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe(stripeAccountId);
  const route = new URL(page.url());
  expect(route.pathname).toBe("/billing/connect");
  if (view === "all") {
    expectSameFilteredCollection(page.url());
    await expect(page.locator("nav[data-ax-view-nav] a[aria-current='page']")).toHaveText("All accounts");
    await expect(page.locator(".ax-page-header .ax-page-copy")).toHaveText("Review all connected accounts and their stored readiness.");
  } else {
    expect(route.searchParams.get("needs_attention")).toBe("true");
    expect(route.searchParams.has("org")).toBe(false);
    await expect(page.locator("nav[data-ax-view-nav] a[aria-current='page']")).toHaveText("Needs attention");
    await expect(page.locator(".ax-page-header .ax-page-copy")).toHaveText("Find connected accounts that need onboarding or capability work.");
  }
  expect(route.pathname).toBe("/billing/connect");
  const expectedParameters = view === "all"
    ? [["q", stripeAccountId], ["view", "all"]]
    : [["needs_attention", "true"], ["q", stripeAccountId]];
  expect([...route.searchParams.entries()].sort(([left], [right]) => left.localeCompare(right))).toEqual(
    expectedParameters.sort(([left], [right]) => left.localeCompare(right))
  );
  const matchingRow = page.locator(`[data-row-id="${connectedAccountId}"]:visible`).first();
  await expect(matchingRow).toBeVisible();
  await expect(matchingRow).toContainText(stripeAccountId);
  await expect(matchingRow).toContainText(accountEmail);
  await expect(page.getByText("Showing 1 connected account", { exact: true })).toHaveCount(1);
  const settledRoute = new URL(page.url());
  return { route: `${settledRoute.pathname}${settledRoute.search}`, row: matchingRow };
}

async function recordBoundaryCapture(page, id, view, theme, suffix, pendingImages) {
  const imagePath = path.join(phaseEvidenceDir, `boundary-after-${suffix}-${id}.png`);
  if (fs.existsSync(imagePath)) throw new Error(`Refusing to overwrite immutable boundary capture: ${imagePath}`);
  await resetScrollForCapture(page);
  const imageBytes = await page.screenshot({ fullPage: true, animations: "disabled" });
  pendingImages.set(imagePath, imageBytes);
  const imageSha256 = crypto.createHash("sha256").update(imageBytes).digest("hex");
  const measure = await page.evaluate(() => ({
    viewport_css_px: { width: innerWidth, height: innerHeight },
    device_scale_factor: devicePixelRatio,
    visual_viewport_scale: window.visualViewport?.scale ?? null,
    product_page_width_css_px: Math.round(document.querySelector(".ax-page")?.getBoundingClientRect().width || 0),
    route: `${location.pathname}${location.search}`,
    theme: document.documentElement.dataset.theme || null,
    brand_profile: document.querySelector("#accrue-admin-shell")?.dataset.adminProfile || null
  }));
  expect(measure.viewport_css_px).toEqual({ width: 1280, height: 900 });
  expect(measure.device_scale_factor).toBe(1);
  expect(measure.visual_viewport_scale).toBe(1);
  expect(measure.theme).toBe(theme);
  expect(measure.brand_profile).toBe("accrue");
  return {
    id,
    image: path.relative(repoRoot, imagePath),
    image_sha256: imageSha256,
    route: measure.route,
    lens: view,
    scenario: view === "All accounts" && theme === "light"
      ? "admin-catalog-storybook Harbor Market connected account / global Admin scope / light"
      : `admin-catalog-storybook Harbor Market connected account / ${view} / global Admin scope / ${theme}`,
    viewport_css_px: measure.viewport_css_px,
    product_page_width_css_px: measure.product_page_width_css_px,
    theme: measure.theme,
    zoom: measure.visual_viewport_scale,
    device_scale_factor: measure.device_scale_factor,
    brand_profile: measure.brand_profile,
    visible_regions: [
      "Full-page production .ax-page showing the selected Connect lens and its matching subtitle, one Harbor Market account row, account and owner identity, contact, stored readiness, local fee override, and local authorization.",
      "At the 1280×900 CSS viewport, the top viewport shows the actual page title, subtitle, count, filters, lens control, results summary, and the complete row; no Storybook wrapper is present."
    ],
    source_revision: commitRevision(),
    source_sha256: currentSourceHashes()
  };
}

function appendBoundaryReceipt(receipt, pendingImages) {
  const receiptPath = path.join(phaseEvidenceDir, `boundary-after-${receipt.run_suffix}.json`);
  fs.mkdirSync(phaseEvidenceDir, { recursive: true });
  for (const [imagePath, imageBytes] of pendingImages) {
    if (fs.existsSync(imagePath)) throw new Error(`Refusing to overwrite immutable boundary capture: ${imagePath}`);
    fs.writeFileSync(imagePath, imageBytes, { flag: "wx" });
  }
  fs.writeFileSync(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, { flag: "wx" });
  return path.relative(repoRoot, receiptPath);
}

async function exerciseFilterControlsAtWidth(page, viewportWidth) {
  await page.setViewportSize({ width: viewportWidth, height: 900 });
  await page.emulateMedia({ colorScheme: "light" });
  await page.goto("/billing/connect?view=all");
  await waitForSettledAdminPage(page, "light");

  const search = page.locator("#connect-accounts-filter-q");
  await search.fill(stripeAccountId);
  await search.press("Enter");
  await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe(stripeAccountId);
  expectSameFilteredCollection(page.url());
  await expect(page.getByText("Showing 1 connected account", { exact: true })).toHaveCount(1);
  await expect(page.locator(`[data-row-id="${connectedAccountId}"]:visible`).first()).toContainText(stripeAccountId);

  const before = await measurePrimaryFilterControls(page);
  const disclosure = page.locator("#connect-accounts-filter-secondary");
  await disclosure.locator("summary").click();
  await expect(disclosure).toHaveJSProperty("open", true);
  const afterOpen = await measurePrimaryFilterControls(page);
  expectStablePrimaryControls(before, afterOpen);

  await page.locator("#connect-accounts-filter-charges_enabled").selectOption("false");
  await expect.poll(() => new URL(page.url()).searchParams.get("charges_enabled")).toBe("false");
  await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe(stripeAccountId);
  await expect(disclosure).toHaveJSProperty("open", true);
  const afterSecondarySelection = await measurePrimaryFilterControls(page);
  expectStablePrimaryControls(before, afterSecondarySelection);
  await expect(page.locator(`[data-row-id="${connectedAccountId}"]:visible`).first()).toContainText(stripeAccountId);
  const layout = await assertNarrowControlsFit(page, viewportWidth);

  await page.locator("[data-role='clear-filters']").click();
  await expect.poll(() => new URL(page.url()).searchParams.get("view")).toBe("all");
  await expect.poll(() => new URL(page.url()).searchParams.has("q")).toBe(false);
  await expect.poll(() => new URL(page.url()).searchParams.has("charges_enabled")).toBe(false);
  return { viewport_width: viewportWidth, primary_controls_before: before, primary_controls_after: afterSecondarySelection, layout };
}

async function verifyUnknownAndDeauthorizedRows(page) {
  await page.setViewportSize({ width: 1280, height: 900 });
  const unknownRoute = `/billing/connect?view=all&q=${encodeURIComponent("acct_storybook_unknown")}`;
  await page.goto(unknownRoute);
  await waitForSettledAdminPage(page, "light");
  const unknownRow = page.locator(".ax-data-table-shell tr[data-row-id]:visible");
  await expect(unknownRow).toHaveCount(1);
  await expect(unknownRow.locator("td").nth(3)).toContainText("Last stored Stripe snapshot: unknown");
  await expect(unknownRow.locator("td").nth(5)).toContainText("No local deauthorization recorded");
  expect(new URL(page.url()).searchParams.has("org")).toBe(false);

  const deauthorizedRoute = `/billing/connect?view=all&q=${encodeURIComponent("acct_storybook_boundary")}`;
  await page.goto(deauthorizedRoute);
  await waitForSettledAdminPage(page, "light");
  const deauthorizedRow = page.locator(".ax-data-table-shell tr[data-row-id]:visible");
  await expect(deauthorizedRow).toHaveCount(1);
  await expect(deauthorizedRow).toContainText("acct_storybook_boundary");
  await expect(deauthorizedRow.locator("td").nth(5)).toContainText("Local deauthorization recorded");
  expect(new URL(page.url()).searchParams.has("org")).toBe(false);
  return {
    unknown: { route: unknownRoute, claim: "missing snapshot fields render as unknown; no local deauthorization is recorded" },
    deauthorized: { route: deauthorizedRoute, claim: "the local deauthorization observation remains a separate row fact" }
  };
}

test.describe("Phase 257.9 connected account mounted pilot", () => {
  test.describe.configure({ timeout: 120_000 });

  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.9 mounted pilot finds the exact account, cancels fee review, and returns to the same results", async ({ page, request }, testInfo) => {
    if (!new Set(["before", "after"]).has(captureStage)) {
      throw new Error("ACCRUE_PHASE2579_CAPTURE_STAGE must be before or after");
    }
    const launcherNonce = process.env.PHASE252_E2E_NONCE;
    if (!launcherNonce || !process.env.PLAYWRIGHT_OUTPUT_DIR?.includes(launcherNonce)) {
      throw new Error("Playwright output must be scoped to the phase252_lab launcher nonce");
    }
    if (!process.env.PLAYWRIGHT_OUTPUT_DIR.includes("tmp/phase2579/")) {
      throw new Error("Playwright output must use the nonce-scoped phase2579 directory");
    }
    const runSuffix = newRunSuffix();
    const startedAt = new Date().toISOString();
    const captures = [];
    await seed(request, "admin-catalog-storybook");

    if (captureStage === "before") {
      await settledPilotContext(page, filteredRoute);
    } else {
      await settledPilotContext(page, "/billing/connect");
      await expect(page).toHaveURL(/\/billing\/connect\?needs_attention=true(?:&|$)/);
      await page.getByRole("link", { name: "All accounts", exact: true }).click();
      await expect(page).toHaveURL(/\/billing\/connect\?view=all(?:&|$)/);
      const search = page.locator('input[name="q"]').first();
      await expect(search).toBeVisible();
      await search.fill(stripeAccountId);
      await search.press("Enter");
      await expect.poll(() => new URL(page.url()).searchParams.get("q")).toBe(stripeAccountId);
      expectSameFilteredCollection(page.url());
    }

    const collectionRow = page.locator(`tr[data-row-id="${connectedAccountId}"]`);
    await expect(collectionRow).toBeVisible();
    await expect(collectionRow).toContainText(stripeAccountId);
    await expect(collectionRow).toContainText(accountEmail);
    await expect(page).not.toHaveURL(/(?:^|[?&])org=/);
    const collectionUrl = new URL(page.url());
    const collectionRoute = `${collectionUrl.pathname}${collectionUrl.search}`;
    await resetScrollForCapture(page);
    await recordCapture(page, "collection", runSuffix, captures);

    const accountLink = collectionRow.locator("a.ax-link").first();
    const detailHref = await accountLink.getAttribute("href");
    expect(detailHref).toContain(connectedAccountId);
    const detailUrl = new URL(detailHref, page.url());
    const returnRoute = detailUrl.searchParams.get("return_to");
    expectSameFilteredCollection(new URL(returnRoute, page.url()).toString());
    await accountLink.click();
    await expect(page).toHaveURL(new RegExp(`/billing/connect/${connectedAccountId}`));
    const identity = page.locator('[data-role="connect-account-identity"]');
    await expect(identity).toBeVisible();
    await expect(identity).toContainText(stripeAccountId);
    await expect(page.locator(".ax-summary-card")).toContainText("Organization 5e07b9e7-541b-42fd-8e8d-048c08922916");
    await expect(page).not.toHaveURL(/(?:^|[?&])org=/);

    if (captureStage === "after") {
      await expect(page.locator(".ax-summary-list")).toContainText("Local owner reference");
      await expect(page.locator(".ax-summary-list")).toContainText("Local authorization");
      await expect(page.locator(".ax-summary-list")).toContainText("Last stored Stripe snapshot readiness");
    }
    await recordCapture(page, "detail", runSuffix, captures);

    if (captureStage === "after") {
      await page.locator('[data-ax-primary-action]').click();
      const feeDrawer = page.locator("#connect-platform-fee-drawer");
      const feeForm = feeDrawer.locator('form[data-ax-action-drawer-form][phx-submit="save_override"]');
      await expect(feeForm).toBeVisible();
      await feeForm.locator('input[name="override[preview_amount_minor]"]').fill("10000");
      await feeForm.locator('input[name="override[preview_currency]"]').fill("usd");
      await expect(feeForm).toContainText("Preview");
      await feeDrawer.getByRole("button", { name: "Close", exact: true }).click();
      await expect(feeDrawer).toHaveCount(0);
      const feePolicySection = page.locator('details[data-ax-drill-section="platform-fee-policy"]');
      await feePolicySection.locator("summary").click();
      await expect(feePolicySection).toContainText("1.5% percent");
      const breadcrumbReturn = page.locator('[aria-label="Breadcrumb"] a').first();
      const breadcrumbHref = await breadcrumbReturn.getAttribute("href");
      expectSameFilteredCollection(new URL(breadcrumbHref, page.url()).toString());
      await breadcrumbReturn.click();
      await expect.poll(() => page.url()).toMatch(/\/billing\/connect\?/);
      expectSameFilteredCollection(page.url());
      await expect(page.locator(`tr[data-row-id="${connectedAccountId}"]`)).toBeVisible();
      await page.goBack();
      await expect(page).toHaveURL(new RegExp(`/billing/connect/${connectedAccountId}`));
      await page.goForward();
      await expect.poll(() => page.url()).toMatch(/\/billing\/connect\?/);
      expectSameFilteredCollection(page.url());
      await expect(page.locator(`tr[data-row-id="${connectedAccountId}"]`)).toBeVisible();
    }

    const receiptPath = appendReceipt({
      phase: "257.9-01",
      stage: captureStage,
      test: testInfo.title,
      result: "passed",
      skipped: false,
      run_suffix: runSuffix,
      started_at: startedAt,
      finished_at: new Date().toISOString(),
      elapsed_ms: Date.now() - Date.parse(startedAt),
      browser: {
        project: testInfo.project.name,
        user_agent: await page.evaluate(() => navigator.userAgent),
        device_scale_factor: 1,
        visual_viewport_scale: 1,
        theme: "light",
        brand_profile: "accrue"
      },
      account: {
        local_record_id: connectedAccountId,
        stripe_account_id: stripeAccountId,
        email: accountEmail
      },
      host_scope: "Authorized global Admin scope resolved by the existing session; organization scope is not selected by URL or account owner metadata.",
      collection_route: collectionRoute,
      return_route: collectionRoute,
      assertions: captureStage === "after" ? [
        "All accounts lens selected from the Needs attention queue.",
        "Search is applied through the mounted filter control.",
        "The exact local record and Stripe account identifier are selected.",
        "The local owner reference, snapshot readiness, and local authorization are separately labeled.",
        "Fee review is opened and cancelled without save; the stored 1.5% override remains visible.",
        "The validated return restores the same route and result; browser Back/Forward traverses detail and the same filtered list.",
        "The host-resolved global scope remains unchanged; no organization parameter is introduced."
      ] : [
        "Baseline captures the existing collection and exact account detail at the same final filtered route; revised wording is not required in before mode."
      ],
      captures,
      claim_limits: [
        "This pilot uses the local admin-catalog-storybook fixture and does not request Stripe or another provider.",
        "No live provider readiness, authorization, synchronization time, fee action, or account outcome is claimed.",
        "Real operator comprehension remains unmeasured and is not an acceptance gate.",
        "The historical owner screenshot has unknown CSS viewport and zoom; these captures do not establish its geometry."
      ]
    });
    console.log(`Phase 257.9 ${captureStage} receipt: ${receiptPath}`);
  });
});

test.describe("Phase 257.9 assigned boundaries", () => {
  test.describe.configure({ timeout: 180_000 });

  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.9 assigned boundaries keep the mounted collection, styles, and account facts source-bound", async ({ page, request }, testInfo) => {
    if (captureStage !== "after") {
      throw new Error("ACCRUE_PHASE2579_CAPTURE_STAGE must be after for assigned boundaries");
    }
    const launcherNonce = process.env.PHASE252_E2E_NONCE;
    if (!launcherNonce || !process.env.PLAYWRIGHT_OUTPUT_DIR?.includes(launcherNonce)) {
      throw new Error("Playwright output must be scoped to the phase252_lab launcher nonce");
    }
    if (!process.env.PLAYWRIGHT_OUTPUT_DIR.includes("tmp/phase2579/")) {
      throw new Error("Playwright output must use the nonce-scoped phase2579 directory");
    }

    await seed(request, "admin-catalog-storybook");
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.emulateMedia({ colorScheme: "light" });
    await login(page, "/billing/connect?view=all");
    await waitForSettledAdminPage(page);
    await setSettledThemeForScan(page, "light");
    await page.locator('#accrue-admin-shell [data-theme-target="light"]').click();
    await waitForSettledAdminPage(page, "light");

    const runSuffix = newRunSuffix();
    const startedAt = new Date().toISOString();
    const captures = [];
    const assertions = [];
    const styleChecks = [];
    const filterChecks = [];
    const pendingImages = new Map();

    const allAccounts = await prepareSearchedCollection(page, "all");
    styleChecks.push(await inspectSettledBrandStyles(page, "light", "light", "All accounts / light / capture"));
    captures.push(await recordBoundaryCapture(page, "all-accounts-light-1280x900", "All accounts", "light", runSuffix, pendingImages));
    assertions.push("All accounts shows the neutral stored-readiness subtitle at the exact Plan 01 filtered route.");

    const needsAttention = await prepareSearchedCollection(page, "needs_attention");
    styleChecks.push(await inspectSettledBrandStyles(page, "light", "light", "Needs attention / light / capture"));
    captures.push(await recordBoundaryCapture(page, "needs-attention-light-1280x900", "Needs attention", "light", runSuffix, pendingImages));
    assertions.push("Needs attention retains the queue-specific subtitle and the same Harbor Market identity.");

    filterChecks.push(await exerciseFilterControlsAtWidth(page, 1280));
    filterChecks.push(await exerciseFilterControlsAtWidth(page, 320));
    assertions.push("Search, secondary Charges select, reset, and disclosure work at 1280px and 320px CSS viewport widths.");
    assertions.push("Search, type, and reset control rectangles stay stable while secondary filters open and change.");
    assertions.push("The production page, filter toolbar, and essential filter controls do not overflow or clip at tested widths.");

    const accountFacts = await verifyUnknownAndDeauthorizedRows(page);
    assertions.push("Missing stored snapshot values remain Unknown, separate from the local authorization observation.");
    assertions.push("The explicit local deauthorization observation remains separate from stored readiness.");

    const brandStates = [];
    for (const startingPreference of ["light", "dark"]) {
      await page.setViewportSize({ width: 1280, height: 900 });
      await page.emulateMedia({ colorScheme: "light" });
      await page.goto(allAccounts.route);
      await waitForSettledAdminPage(page);
      await page.locator(`[data-theme-target="${startingPreference}"]`).click();
      await waitForSettledAdminPage(page, startingPreference);
      brandStates.push(await inspectSettledBrandStyles(page, startingPreference, "light", `saved-${startingPreference} / selected`));

      await page.reload();
      await waitForSettledAdminPage(page, startingPreference);
      brandStates.push(await inspectSettledBrandStyles(page, startingPreference, "light", `saved-${startingPreference} / reload`));

      for (const preference of ["light", "dark", "system"]) {
        if (preference === "system") await page.emulateMedia({ colorScheme: "dark" });
        else await page.emulateMedia({ colorScheme: "light" });
        await page.locator(`[data-theme-target="${preference}"]`).click();
        await waitForSettledAdminPage(page, preference);
        brandStates.push(await inspectSettledBrandStyles(page, preference, preference === "system" ? "dark" : "light", `saved-${startingPreference} / ${preference} / selected`));

        if (preference === "system") {
          await page.emulateMedia({ colorScheme: "light" });
          brandStates.push(await inspectSettledBrandStyles(page, "system", "light", `saved-${startingPreference} / system / prefers light`));
          await page.emulateMedia({ colorScheme: "dark" });
        }

        await page.reload();
        await waitForSettledAdminPage(page, preference);
        brandStates.push(await inspectSettledBrandStyles(page, preference, preference === "system" ? "dark" : "light", `saved-${startingPreference} / ${preference} / reload`));

        await page.goto(allAccounts.route);
        await waitForSettledAdminPage(page, preference);
        expectSameFilteredCollection(page.url());
        brandStates.push(await inspectSettledBrandStyles(page, preference, preference === "system" ? "dark" : "light", `saved-${startingPreference} / ${preference} / collection navigation`));

        const row = page.locator(`.ax-data-table-shell tr[data-row-id="${connectedAccountId}"]:visible`);
        const accountLink = row.locator("a.ax-link").first();
        const detailHref = await accountLink.getAttribute("href");
        expect(detailHref).toContain(connectedAccountId);
        const detailUrl = new URL(detailHref, page.url());
        expectSameFilteredCollection(new URL(detailUrl.searchParams.get("return_to"), page.url()).toString());
        await accountLink.click();
        await expect(page).toHaveURL(new RegExp(`/billing/connect/${connectedAccountId}`));
        await waitForSettledAdminPage(page, preference);
        expect(new URL(page.url()).searchParams.has("org")).toBe(false);
        brandStates.push(await inspectSettledBrandStyles(page, preference, preference === "system" ? "dark" : "light", `saved-${startingPreference} / ${preference} / detail navigation`));

        const breadcrumb = page.locator('[aria-label="Breadcrumb"] a').first();
        await breadcrumb.click();
        await expect.poll(() => page.url()).toContain("/billing/connect?");
        expectSameFilteredCollection(page.url());
        await waitForSettledAdminPage(page, preference);
        brandStates.push(await inspectSettledBrandStyles(page, preference, preference === "system" ? "dark" : "light", `saved-${startingPreference} / ${preference} / return navigation`));
      }
    }
    assertions.push("Saved light and dark preferences each cycle through Light, Dark, and System; reload and collection → detail → return preserve the selected theme and corrected route.");
    assertions.push("System follows controlled prefers-color-scheme light and dark values; panel, navigation, selected control, text contrast, title font, palette, and matching logo mark are checked together.");

    await page.locator('[data-theme-target="light"]').click();
    await waitForSettledAdminPage(page, "light");
    const darkCaptureStart = await prepareSearchedCollection(page, "all");
    expect(darkCaptureStart.route).toBe(filteredRoute);
    await page.locator('[data-theme-target="dark"]').click();
    await waitForSettledAdminPage(page, "dark");
    styleChecks.push(await inspectSettledBrandStyles(page, "dark", "light", "All accounts / dark / capture"));
    captures.push(await recordBoundaryCapture(page, "all-accounts-dark-1280x900", "All accounts", "dark", runSuffix, pendingImages));
    assertions.push("One matched dark-theme collection image records settled panel, navigation, selected-control, text, title, palette, and mark styles.");

    const finishedAt = new Date().toISOString();
    const receiptPath = appendBoundaryReceipt({
      phase: "257.9-03",
      stage: "after",
      test: testInfo.title,
      result: "passed",
      skipped: false,
      run_suffix: runSuffix,
      started_at: startedAt,
      finished_at: finishedAt,
      elapsed_ms: Date.now() - Date.parse(startedAt),
      browser: {
        project: testInfo.project.name,
        user_agent: await page.evaluate(() => navigator.userAgent),
        device_scale_factor: 1,
        visual_viewport_scale: 1,
        brand_profile: "accrue"
      },
      account: { local_record_id: connectedAccountId, stripe_account_id: stripeAccountId, email: accountEmail },
      host_scope: "Authorized global Admin scope resolved by the existing session; no organization parameter is selected by URL or account owner metadata.",
      collection_routes: { all_accounts: allAccounts.route, needs_attention: needsAttention.route },
      s2_matched_baseline: {
        image: "evidence/pilot-after-collection-2026-11-18T10-48-05-827Z-b765349a01.png",
        image_sha256: "71bec5313e6c8e208d453fb385e44ee8bf21a083211f258e2a9b2e423061f63b",
        route: filteredRoute,
        scenario: "admin-catalog-storybook Harbor Market connected account / global Admin scope / light",
        viewport_css_px: { width: 1280, height: 900 },
        theme: "light",
        zoom: 1,
        device_scale_factor: 1,
        brand_profile: "accrue"
      },
      source_revision: commitRevision(),
      source_sha256: currentSourceHashes(),
      captures,
      assertions,
      style_checks: styleChecks,
      saved_preference_cycle: brandStates,
      filter_checks: filterChecks,
      account_fact_checks: accountFacts,
      adjacent_consumer_evidence: [
        {
          source: "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs#connected account catalog stories render the existing pages and return flow",
          claim: "The production-backed Storybook collection page and flow use the All accounts subtitle and retain sample-data/no-connected-controls framing."
        },
        {
          source: "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs#connected account catalog classifies and renders source-owned state situations",
          claim: "The static fee-preview story remains a preview with sample controls, separate from mounted persistence or provider behavior."
        }
      ],
      claim_limits: [
        "These browser checks exercise only the local admin-catalog-storybook fixture and do not request Stripe or another provider.",
        "No live provider readiness, authorization, synchronization time, fee action, or account outcome is claimed.",
        "Real operator comprehension remains unmeasured and is not an acceptance gate.",
        "The historical owner screenshot has unknown CSS viewport and zoom; these captures do not establish its geometry.",
        "The static fee-preview Storybook story does not establish save, authorization, or provider behavior."
      ]
    }, pendingImages);
    console.log(`Phase 257.9 assigned boundary receipt: ${receiptPath}`);
  });
});
