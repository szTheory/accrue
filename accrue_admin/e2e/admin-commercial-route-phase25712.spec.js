const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");
const { execFileSync } = require("node:child_process");

const { test, expect } = require("@playwright/test");
const { discoverStorybookStoryUrls } = require("./phase200-storybook-helpers.js");
const { login, reset, seed } = require("./support/admin-visual-helpers.js");

const REPO_ROOT = path.resolve(__dirname, "../..");
const PHASE_DIR = ".planning/phases/257.12-phoenix-storybook-specimens-and-contract-documentation";
const EVIDENCE_ROOT = path.join(REPO_ROOT, PHASE_DIR, "evidence");
const LANE_NONCE = process.env.PHASE252_E2E_NONCE;
const STORY_ROOT = "/billing/dev/storybook";
const AREA_ROUTE = `${STORY_ROOT}/areas/commercial`;
const PAGE_ROUTE = `${STORY_ROOT}/pages/commercial`;
const FLOW_ROUTE = `${STORY_ROOT}/flows/commercial`;
const COLLECTION_TAB = "coupon_collection_default";
const COUPON_ID = "00000000-0000-0000-0000-000000002573";
const CODE_ID = "00000000-0000-0000-0000-000000002579";
const CONNECT_ACCOUNT_ID = "00000000-0000-0000-0000-000000002586";
const CONNECT_COLLECTION_ROUTE = `${STORY_ROOT}/pages/connected_accounts?tab=collection_default`;
const CONNECT_MOUNTED_ROUTE = "/billing/connect?q=acct_1Qr7Lm4Nv8Kp2Tx6&view=all";
const SOURCE_PATHS = [
  "scripts/dev/phase25712-storybook-preflight.mjs",
  "accrue_admin/e2e/admin-commercial-route-phase25712.spec.js",
  "accrue_admin/e2e/phase200-storybook-helpers.js",
  "accrue_admin/e2e/support/admin-visual-helpers.js",
  "accrue_admin/lib/accrue_admin/dev/storybook.ex",
  "accrue_admin/lib/accrue_admin/dev/admin_catalog/commercial.ex",
  "accrue_admin/storybook/_support/preview_brand.ex",
  "accrue_admin/lib/accrue_admin/live/coupons_live.ex",
  "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
  "accrue_admin/lib/accrue_admin/components/app_shell.ex",
  "accrue_admin/lib/accrue_admin/components/sidebar.ex",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/assets/css/storybook_shell_nav.css",
  "accrue_admin/assets/js/storybook_hooks.js",
  "accrue_admin/assets/js/hooks/accrue_shell_nav.js",
  "accrue_admin/priv/static/storybook.css",
  "accrue_admin/priv/static/storybook.js",
  "storybook/areas/commercial.story.exs",
  "storybook/pages/commercial.story.exs",
  "storybook/flows/commercial.story.exs",
  "accrue_admin/storybook/_support/admin_catalog_story.ex",
  "accrue_admin/storybook/_support/admin_catalog_commercial_scenarios.ex",
];
const SOURCE_IDENTITY_PATHS = [
  "accrue_admin/lib/accrue_admin/dev/storybook.ex",
  "storybook/areas/commercial.story.exs",
  "storybook/pages/commercial.story.exs",
  "storybook/flows/commercial.story.exs",
];
const PAYMENT_SOURCE_PATHS = [
  "accrue_admin/e2e/admin-commercial-route-phase25712.spec.js",
  "accrue_admin/storybook/_support/payment_page_scenarios.ex",
  "storybook/pages/payment.story.exs",
  "accrue_admin/lib/accrue_admin/live/charge_live.ex",
];
const CONNECT_SOURCE_PATHS = [
  "accrue_admin/e2e/admin-commercial-route-phase25712.spec.js",
  "accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex",
  "accrue_admin/lib/accrue_admin/live/connect_account_live.ex",
  "accrue_admin/storybook/_support/admin_catalog_connected_accounts_scenarios.ex",
  "accrue_admin/storybook/_support/admin_catalog_story.ex",
  "storybook/pages/connected_accounts.story.exs",
  "accrue_admin/assets/js/storybook_hooks.js",
  "accrue_admin/assets/css/storybook_shell_nav.css",
  "accrue_admin/priv/static/storybook.css",
  "accrue_admin/priv/static/storybook.js",
];

test.use({ trace: "off" });

if (!LANE_NONCE || path.basename(LANE_NONCE) !== LANE_NONCE) {
  throw new Error("The isolated admin-test lane must supply a safe PHASE252_E2E_NONCE");
}

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

function fileDigests(relativePaths) {
  return Object.fromEntries(relativePaths.map((relativePath) => {
    const absolutePath = path.resolve(REPO_ROOT, relativePath);
    return [relativePath, sha256(fs.readFileSync(absolutePath))];
  }));
}

function sourceRevision() {
  return execFileSync("git", ["rev-parse", "HEAD"], {
    cwd: REPO_ROOT,
    encoding: "utf8",
  }).trim();
}

function isLoopback(address) {
  return address === "localhost" || address === "::1" || /^127(?:\.\d{1,3}){3}$/.test(address || "");
}

async function assertOwnedLaneIdentity(request, testInfo) {
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const baseURL = testInfo.project.use.baseURL;
  expect(baseURL, "Playwright must use the lane-owned loopback URL").toBeTruthy();
  const base = new URL(baseURL);
  expect(base.protocol).toBe("http:");
  expect(isLoopback(base.hostname)).toBe(true);

  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBe(true);
  expect(port, "refusing the owner's persistent Admin port").not.toBe(42179);
  expect(Number(base.port)).toBe(port);

  const partition = process.env.PHASE252_E2E_PARTITION;
  const database = process.env.PHASE252_E2E_DATABASE;
  const role = process.env.PHASE252_E2E_ROLE;
  const address = process.env.PHASE252_E2E_ADDRESS;
  const launcherPid = Number(process.env.PHASE252_E2E_PARENT_PID);
  expect(partition).toMatch(/^\d{8,16}$/);
  expect(database).toBe(`accrue_admin_test${partition}`);
  expect(role).toBe("postgres");
  expect(isLoopback(address)).toBe(true);
  expect(isLoopback(process.env.PHASE252_E2E_PGHOST)).toBe(true);
  expect(Number.isInteger(launcherPid) && launcherPid > 0).toBe(true);

  const response = await request.get("/__e2e__/health");
  expect(response.ok()).toBe(true);
  const health = await response.json();
  expect(health).toMatchObject({
    ok: true,
    ready: true,
    nonce: LANE_NONCE,
    database,
    role,
    address,
    port,
    partition,
  });
  const serverPid = Number(health.pid);
  expect(Number.isInteger(serverPid) && serverPid > 0).toBe(true);
  expect(serverPid).not.toBe(launcherPid);
  expect(() => process.kill(serverPid, 0)).not.toThrow();
  expect(() => process.kill(launcherPid, 0)).not.toThrow();
  const secondHealth = await (await request.get("/__e2e__/health")).json();
  expect(Number(secondHealth.pid)).toBe(serverPid);
  expect(secondHealth.nonce).toBe(health.nonce);
  return health;
}

async function waitForStorybook(page) {
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#psb-story-live")).toBeVisible();
  await page.evaluate(async () => {
    await document.fonts.ready;
  });
}

async function setInitialSavedPreference(context, savedPreference) {
  await context.addInitScript((preference) => {
    if (window.name !== "phase25712-storybook-preference-initialized") {
      localStorage.setItem("psb_selected_color_mode", preference);
      window.name = "phase25712-storybook-preference-initialized";
    }
  }, savedPreference);
}

async function clickNativeMode(page, mode) {
  const dropdown = page.locator("#psb-colormode-dropdown");
  const trigger = page.locator("button:has(#psb-colormode-dropdown)");
  if (!(await dropdown.isVisible())) await trigger.click();
  await expect(dropdown).toBeVisible();
  const label = mode[0].toUpperCase() + mode.slice(1);
  // The native option includes an icon and template whitespace around its unique
  // text label, so use contained text and retain the native menu link interaction.
  const item = dropdown.locator("a").filter({ hasText: label });
  await expect(item).toHaveCount(1);
  await item.click();
  await expect(dropdown).toHaveAttribute("data-psb-selected-mode", mode);
  await expect.poll(() => page.evaluate(() => localStorage.getItem("psb_selected_color_mode"))).toBe(mode);
}

async function assertNativeEffectiveMode(page, selectedMode, osPreference) {
  const effective = selectedMode === "system" ? osPreference : selectedMode;
  await expect.poll(() => page.evaluate(() => document.documentElement.classList.contains("psb:dark")))
    .toBe(effective === "dark");
  await expect(page.locator("#psb-colormode-dropdown")).toHaveAttribute("data-psb-selected-mode", selectedMode);
  return effective;
}

async function visibleContrastMeasurements(page, selectedMode, osPreference, checkpoint, verifyDrawerBehavior = false) {
  const effectiveTheme = await assertNativeEffectiveMode(page, selectedMode, osPreference);
  // Phoenix Storybook's rail reduces the embedded shell below its 64rem
  // container breakpoint. Use Admin's native drawer so the active destination
  // and matching brand mark are measured while they are actually visible.
  await ensureAdminNavigationVisible(page, { verifyDrawerBehavior });
  await page.evaluate(async () => {
    await document.fonts.ready;
  });
  const result = await page.evaluate(() => {
    const shell = document.querySelector("#accrue-admin-shell");
    const sandbox = shell?.closest(".psb-sandbox.accrue-admin");
    const product = sandbox?.querySelector(".ax-page");
    const heading = product?.querySelector("h1");
    const body = product?.querySelector(".ax-body");
    const panel = product?.querySelector(".ax-card.ax-data-table-shell, .ax-data-table-shell, .ax-summary-card, .ax-card");
    const navigation = sandbox?.querySelector("#admin-navigation");
    const activeNavigation = navigation?.querySelector(".ax-sidebar-link-active");
    const activeLabel = activeNavigation?.querySelector(".ax-sidebar-link-label") || activeNavigation;
    const selectedTab = document.querySelector(`#psb-story-live .psb-story-tabs [phx-value-tab="${location.search && new URLSearchParams(location.search).get("tab")}"]`);
    const otherTab = [...document.querySelectorAll("#psb-story-live .psb-story-tabs [phx-value-tab]")]
      .find((tab) => tab !== selectedTab);
    const selectedTabInner = selectedTab?.querySelector("span");
    const otherTabInner = otherTab?.querySelector("span");
    const lightMark = sandbox?.querySelector(".ax-sidebar-logo-profile-light");
    const darkMark = sandbox?.querySelector(".ax-sidebar-logo-profile-dark");

    const color = (value) => {
      if (!value) return null;
      const hex = value.trim().match(/^#([\da-f]{3}|[\da-f]{6})$/i);
      if (hex) {
        const digits = hex[1].length === 3 ? hex[1].split("").map((digit) => digit + digit).join("") : hex[1];
        return [...[0, 2, 4].map((offset) => Number.parseInt(digits.slice(offset, offset + 2), 16)), 1];
      }
      const rgb = value.match(/rgba?\(([^)]+)\)/i);
      if (!rgb) return null;
      const channels = rgb[1].split(",").map((part) => Number.parseFloat(part.trim()));
      if (channels.length < 3 || channels.slice(0, 3).some((channel) => !Number.isFinite(channel))) return null;
      return [channels[0], channels[1], channels[2], channels[3] === undefined ? 1 : channels[3]];
    };
    const composite = (foreground, background) => {
      const front = color(foreground);
      const back = background;
      if (!front || !back) return back;
      const alpha = front[3];
      return [0, 1, 2].map((index) => Math.round(front[index] * alpha + back[index] * (1 - alpha))).concat(1);
    };
    const effectiveBackground = (element) => {
      const ancestors = [];
      for (let node = element; node; node = node.parentElement) ancestors.push(node);
      let background = [255, 255, 255, 1];
      for (const node of ancestors.reverse()) {
        background = composite(getComputedStyle(node).backgroundColor, background);
      }
      return `rgb(${background[0]}, ${background[1]}, ${background[2]})`;
    };
    const luminance = (value) => {
      const channels = color(value);
      if (!channels) return null;
      const linear = channels.slice(0, 3).map((channel) => {
        const normalized = channel / 255;
        return normalized <= 0.04045 ? normalized / 12.92 : ((normalized + 0.055) / 1.055) ** 2.4;
      });
      return linear[0] * 0.2126 + linear[1] * 0.7152 + linear[2] * 0.0722;
    };
    const contrast = (foreground, background) => {
      const front = luminance(foreground);
      const back = luminance(background);
      if (front === null || back === null) return null;
      const [light, dark] = [front, back].sort((a, b) => b - a);
      return Number(((light + 0.05) / (dark + 0.05)).toFixed(3));
    };
    const stylePair = (element, textElement = element) => {
      if (!element || !textElement) return null;
      const elementStyle = getComputedStyle(element);
      const textStyle = getComputedStyle(textElement);
      const background = effectiveBackground(element);
      return {
        color: textStyle.color,
        background,
        surface: elementStyle.backgroundColor,
        contrast: contrast(textStyle.color, background),
      };
    };
    const markReading = (mark) => {
      if (!mark) return { present: false, css_visible: false, visible: false, src: null, complete: false, natural_width: 0, natural_height: 0 };
      const style = getComputedStyle(mark);
      const bounds = mark.getBoundingClientRect();
      const loaded = mark.complete && mark.naturalWidth > 0 && mark.naturalHeight > 0;
      const cssVisible = style.display !== "none" && style.visibility !== "hidden" && Number(style.opacity) > 0 && bounds.width > 0 && bounds.height > 0;
      return {
        present: true,
        css_visible: cssVisible,
        visible: cssVisible && loaded,
        src: mark.currentSrc || mark.src,
        complete: mark.complete,
        natural_width: mark.naturalWidth,
        natural_height: mark.naturalHeight,
        display: style.display,
        visibility: style.visibility,
        opacity: Number(style.opacity),
      };
    };
    const panelStyle = panel && getComputedStyle(panel);
    const headingStyle = heading && getComputedStyle(heading);
    const bodyStyle = body && getComputedStyle(body);
    const activeStyle = activeNavigation && getComputedStyle(activeNavigation);
    const selectedTabStyle = selectedTabInner && getComputedStyle(selectedTabInner);
    const otherTabStyle = otherTabInner && getComputedStyle(otherTabInner);
    return {
      profile: shell?.dataset.adminProfile || null,
      app_shell_theme: shell?.getAttribute("data-theme") || null,
      storybook_root_class: document.documentElement.className,
      os_prefers_dark: matchMedia("(prefers-color-scheme: dark)").matches,
      preview_root_class: sandbox?.className || null,
      saved_preference: localStorage.getItem("psb_selected_color_mode"),
      selected_tab: new URLSearchParams(location.search).get("tab"),
      route: `${location.pathname}${location.search}`,
      viewport: { width: innerWidth, height: innerHeight, devicePixelRatio, zoom: visualViewport?.scale ?? null },
      admin_embed_width: sandbox?.querySelector(".ax-shell-host")?.getBoundingClientRect().width || null,
      palette: shell ? {
        base: getComputedStyle(shell).getPropertyValue("--ax-base").trim(),
        elevated: getComputedStyle(shell).getPropertyValue("--ax-elevated").trim(),
        primary: getComputedStyle(shell).getPropertyValue("--ax-primary").trim(),
        muted: getComputedStyle(shell).getPropertyValue("--ax-muted").trim(),
      } : null,
      panel: panelStyle ? { color: panelStyle.color, background: panelStyle.backgroundColor } : null,
      panel_text: stylePair(body || heading, body || heading),
      active_navigation: activeNavigation ? {
        label: activeNavigation.innerText.trim(),
        color: activeStyle.color,
        background: activeStyle.backgroundColor,
        text: stylePair(activeNavigation, activeLabel),
      } : null,
      selected_tab: selectedTab ? {
        value: selectedTab.getAttribute("phx-value-tab"),
        class: selectedTab.className,
        color: selectedTabStyle?.color || null,
        background: selectedTabStyle?.backgroundColor || null,
      } : null,
      other_tab: otherTab ? {
        value: otherTab.getAttribute("phx-value-tab"),
        class: otherTab.className,
        color: otherTabStyle?.color || null,
        background: otherTabStyle?.backgroundColor || null,
      } : null,
      title_font: headingStyle?.fontFamily || null,
      title_font_loaded: document.fonts.check('600 28px "Besley"'),
      body_font: bodyStyle?.fontFamily || null,
      body_font_loaded: document.fonts.check('400 16px "Public Sans"'),
      panel_text_contrast: stylePair(panel, body || heading)?.contrast ?? null,
      navigation_text_contrast: activeNavigation ? stylePair(activeNavigation, activeLabel)?.contrast ?? null : null,
      brand_marks: { light: markReading(lightMark), dark: markReading(darkMark) },
      brand_mark_counts: {
        light: sandbox?.querySelectorAll(".ax-sidebar-logo-profile-light").length || 0,
        dark: sandbox?.querySelectorAll(".ax-sidebar-logo-profile-dark").length || 0,
      },
      coupon_identity_visible: product?.innerText.includes("Annual discount") && product?.innerText.includes("annual-plan-15"),
      body_text: body?.innerText.trim() || null,
    };
  });

  expect(result.profile, "visible mounted preview carries the Accrue Admin profile").toBe("accrue");
  expect(result.preview_root_class).toContain("psb-sandbox");
  expect(result.preview_root_class).toContain("accrue-admin");
  expect(result.viewport).toEqual({ width: 1280, height: 900, devicePixelRatio: 1, zoom: 1 });
  expect(result.route).toContain(`tab=${COLLECTION_TAB}`);
  expect(result.saved_preference).toBe(selectedMode);
  expect(result.coupon_identity_visible).toBeTruthy();
  expect(result.panel).toBeTruthy();
  expect(result.panel_text_contrast).toBeGreaterThanOrEqual(4.5);
  expect(result.navigation_text_contrast).toBeGreaterThanOrEqual(4.5);
  expect(result.active_navigation?.label).toContain("Coupons");
  expect(result.title_font).toContain("Besley");
  expect(result.title_font_loaded).toBeTruthy();
  expect(result.body_font).toContain("Public Sans");
  expect(result.body_font_loaded).toBeTruthy();
  const matchingMark = result.brand_marks[effectiveTheme === "dark" ? "dark" : "light"];
  const otherMark = result.brand_marks[effectiveTheme === "dark" ? "light" : "dark"];
  if (!matchingMark.visible) {
    console.log(`Phase 257.12 mark diagnostic: ${JSON.stringify({
      selected_mode: selectedMode,
      os_preference: osPreference,
      effective_theme: effectiveTheme,
      app_shell_theme: result.app_shell_theme,
      storybook_root_class: result.storybook_root_class,
      os_prefers_dark: result.os_prefers_dark,
      matching_mark: matchingMark,
      other_mark: otherMark,
      mark_counts: result.brand_mark_counts,
    })}`);
  }
  expect(matchingMark.present).toBe(true);
  expect(matchingMark.visible).toBe(true);
  expect(matchingMark.complete).toBe(true);
  expect(matchingMark.natural_width).toBeGreaterThan(0);
  expect(matchingMark.natural_height).toBeGreaterThan(0);
  expect(otherMark.present).toBe(true);
  expect(otherMark.visible).toBe(false);

  const expectedPalette = effectiveTheme === "dark"
    ? { base: "#17392D", elevated: "#1F4538", primary: "#F3EEDF" }
    : { base: "#F3EEDF", elevated: "#FBF8F0", primary: "#17392D" };
  for (const [token, expected] of Object.entries(expectedPalette)) {
    expect(result.palette[token].toLowerCase(), `${token} palette for ${effectiveTheme}`).toBe(expected.toLowerCase());
  }
  expect(result.selected_tab?.value).toBe(COLLECTION_TAB);
  expect(result.selected_tab?.class).toContain("psb:bg-white");
  expect(result.other_tab?.class).not.toContain("psb:bg-white");
  expect(result.selected_tab.background).not.toBe(result.other_tab.background);

  return { checkpoint, selected_mode: selectedMode, os_preference: osPreference, effective_theme: effectiveTheme, ...result };
}

async function assertStableCouponStory(page) {
  await waitForStorybook(page);
  await expect(page).toHaveURL(new RegExp(`/pages/commercial\\?tab=${COLLECTION_TAB}`));
  const shell = page.locator("#accrue-admin-shell").first();
  await expect(shell).toHaveAttribute("data-admin-profile", "accrue");
  const collection = page.locator(`[data-catalog-entry="screen.coupon.collection"][data-catalog-state="default"]`);
  await expect(collection).toBeVisible();
  const staticSampleNote = collection.locator("[data-storybook-static-sample]");
  await expect(staticSampleNote).toHaveAttribute("role", "note");
  await expect(staticSampleNote).toContainText("Static sample");
  await expect(collection.locator("[data-ax-page-filter-toolbar]")).toHaveCount(0);
  const row = collection.locator(`tr[data-row-id="${COUPON_ID}"]`);
  await expect(row).toBeVisible();
  await expect(row).toContainText("Annual discount");
  await expect(row).toHaveAttribute("data-row-id", COUPON_ID);
}

async function assertCouponDetailIdentity(detail) {
  await expect(detail).toContainText("Annual discount");
  await expect(detail).toContainText("annual-plan-15");
  const relatedCode = detail.getByRole("link", { name: "ANNUAL15", exact: true });
  await expect(relatedCode).toHaveAttribute("href", new RegExp(`coupon_id%3D${COUPON_ID}`));
}

async function ensureAdminNavigationVisible(page, { verifyDrawerBehavior = false } = {}) {
  const navigation = page.locator("#admin-navigation");
  const menuButton = page.locator("#admin-navigation-toggle");
  if (!(await navigation.isVisible())) {
    await expect(menuButton).toBeVisible();
    await menuButton.click();
    await expect(page.locator("html")).toHaveClass(/ax-shell-nav-open/);
    await expect(menuButton).toHaveAttribute("aria-expanded", "true");
  }
  await expect(navigation).toBeVisible();
  await expect(navigation.locator(".ax-sidebar-link-active")).toBeVisible();

  if (verifyDrawerBehavior) {
    const closeButton = navigation.locator(".ax-sidebar-mobile-close");
    await expect(closeButton).toBeVisible();
    await expect(closeButton).toBeFocused();
    await closeButton.click();
    await expect(page.locator("html")).not.toHaveClass(/ax-shell-nav-open/);
    await expect(menuButton).toHaveAttribute("aria-expanded", "false");
    await expect(menuButton).toBeFocused();

    await menuButton.click();
    await expect(page.locator("html")).toHaveClass(/ax-shell-nav-open/);
    await expect(closeButton).toBeFocused();
    await page.keyboard.press("Escape");
    await expect(page.locator("html")).not.toHaveClass(/ax-shell-nav-open/);
    await expect(menuButton).toHaveAttribute("aria-expanded", "false");
    await expect(menuButton).toBeFocused();

    await menuButton.click();
    await expect(page.locator("html")).toHaveClass(/ax-shell-nav-open/);
    await expect(closeButton).toBeFocused();
    await expect(navigation).toBeVisible();
  }
}

async function captureImage(page, runDir, name, locator) {
  const filePath = path.join(runDir, `${name}.png`);
  if (fs.existsSync(filePath)) throw new Error(`Refusing to replace immutable image ${filePath}`);
  await page.evaluate(async () => {
    await document.fonts.ready;
  });
  await locator.screenshot({ path: filePath, animations: "disabled" });
  const bytes = fs.readFileSync(filePath);
  return {
    path: path.relative(REPO_ROOT, filePath),
    sha256: sha256(bytes),
    size_bytes: bytes.length,
  };
}

async function measureSelectedPreference(page, mode, osPreference, checkpoint, measurements, verifyDrawerBehavior = false) {
  const effective = mode === "system" ? osPreference : mode;
  await page.emulateMedia({ colorScheme: osPreference, reducedMotion: "reduce" });
  await clickNativeMode(page, mode);
  await assertNativeEffectiveMode(page, mode, osPreference);
  await assertStableCouponStory(page);

  const dropdown = page.locator("#psb-colormode-dropdown");
  if (!(await dropdown.isVisible())) await page.locator("button:has(#psb-colormode-dropdown)").click();
  await expect(dropdown).toBeVisible();
  const modeLabel = mode[0].toUpperCase() + mode.slice(1);
  const selectedItem = dropdown.locator("a").filter({ hasText: modeLabel });
  const unselectedLabels = ["Light", "Dark", "System"].filter((label) => label !== modeLabel);
  const unselectedItem = dropdown.locator("a").filter({ hasText: unselectedLabels[0] });
  const themeOptionStyles = await page.evaluate(() => {
    const dropdownNode = document.querySelector("#psb-colormode-dropdown");
    const mode = dropdownNode?.dataset.psbSelectedMode || null;
    const modeLabel = mode[0].toUpperCase() + mode.slice(1);
    const selected = [...(dropdownNode?.querySelectorAll("a") || [])].find((item) => item.textContent?.includes(modeLabel));
    const other = [...(dropdownNode?.querySelectorAll("a") || [])].find((item) => item !== selected);
    const selectedText = selected?.querySelector("span");
    const otherText = other?.querySelector("span");
    const style = (element) => {
      if (!element) return null;
      const computed = getComputedStyle(element);
      return { color: computed.color, background: computed.backgroundColor, class: element.className };
    };
    return { mode, selected: style(selectedText), unselected: style(otherText) };
  });
  expect(themeOptionStyles.mode).toBe(mode);
  expect(themeOptionStyles.selected?.class).toContain("psb:text-indigo-600");
  expect(themeOptionStyles.unselected?.class).toContain("psb:pl-6");
  expect(themeOptionStyles.selected.color).not.toBe(themeOptionStyles.unselected.color);
  await expect(selectedItem).toHaveCount(1);
  await expect(unselectedItem).toHaveCount(1);
  await page.locator("#psb-story-live h2").first().click();
  await expect(dropdown).toBeHidden();

  const selected = await visibleContrastMeasurements(page, mode, osPreference, checkpoint, verifyDrawerBehavior);
  measurements.push({ ...selected, storybook_theme_option: themeOptionStyles });
  return { effective, selected };
}

test("257.12 Commercial story route, job evidence, and native color-mode preferences are source-bound", async (
  { browser, request, page },
  testInfo
) => {
  test.setTimeout(180_000);
  const startedAt = performance.now();
  const health = await assertOwnedLaneIdentity(request, testInfo);
  await reset(request);
  const seeded = await seed(request, "admin-catalog-storybook");

  const runDir = path.join(EVIDENCE_ROOT, `commercial-${LANE_NONCE}`);
  if (fs.existsSync(runDir)) throw new Error(`Refusing to replace immutable evidence directory ${runDir}`);
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(runDir, { recursive: false });

  const sourceDigests = fileDigests(SOURCE_PATHS);
  const sourceIdentity = fileDigests(SOURCE_IDENTITY_PATHS);
  const sourceRevisionSha = sourceRevision();
  const images = {};
  const runs = [];
  const measurements = [];
  const assetRuns = [];

  // The first saved preference is Light while the OS starts Dark, proving that the
  // Storybook preference is read from storage before its LiveView joins.
  const savedContexts = [
    { savedPreference: "light", initialOsPreference: "dark" },
    { savedPreference: "dark", initialOsPreference: "light" },
  ];

  for (const { savedPreference, initialOsPreference } of savedContexts) {
    images[savedPreference] = {};
    const contextMeasurements = [];
    const context = await browser.newContext({
      viewport: { width: 1280, height: 900 },
      deviceScaleFactor: 1,
      colorScheme: initialOsPreference,
      reducedMotion: "reduce",
    });
    await setInitialSavedPreference(context, savedPreference);
    const storyPage = await context.newPage();
    await storyPage.emulateMedia({ colorScheme: initialOsPreference, reducedMotion: "reduce" });
    await login(storyPage, AREA_ROUTE);
    await waitForStorybook(storyPage);
    await expect.poll(() => storyPage.evaluate(() => localStorage.getItem("psb_selected_color_mode"))).toBe(savedPreference);
    await assertNativeEffectiveMode(storyPage, savedPreference, initialOsPreference);
    await expect(storyPage).toHaveURL(new RegExp(`/areas/commercial$`));

    const area = storyPage.locator('[data-catalog-entry="area.commercial"]');
    await expect(area).toBeVisible();
    for (const section of ["Screens", "Flows", "Sections and source anchors"]) {
      await expect(area.getByRole("heading", { name: section, exact: true })).toBeVisible();
    }
    await expect(area.locator('[data-catalog-child="screen.coupon.collection"]')).toBeVisible();
    await expect(area.locator('[data-catalog-child="flow.coupon-review"]')).toBeVisible();
    await expect(area).toContainText("Coupon record has no owner identity fields");

    const discovered = await discoverStorybookStoryUrls(storyPage, {
      rootPath: STORY_ROOT,
      loginPath: "/__e2e__/login",
    });
    expect(discovered.some((url) => new URL(url, storyPage.url()).pathname.replace(/\/$/, "") === AREA_ROUTE)).toBeTruthy();
    // This shared discovery helper navigates to the Storybook root to inspect its
    // links, so restore the direct Area route before following its native child link.
    await storyPage.goto(AREA_ROUTE);
    await waitForStorybook(storyPage);
    await expect(storyPage).toHaveURL(new RegExp(`/areas/commercial$`));
    await expect(storyPage.locator('[data-catalog-entry="area.commercial"]')).toBeVisible();

    await storyPage.locator('[data-catalog-child="flow.coupon-review"]').click();
    await expect(storyPage).toHaveURL(new RegExp(`/flows/commercial\\?tab=coupon_review`));
    const flow = storyPage.locator('[data-flow-entry="flow.coupon-review"]');
    await expect(flow).toBeVisible();
    const listStep = flow.locator('[data-flow-step="coupon-entry"] [data-catalog-entry="screen.coupon.collection"]');
    const detailStep = flow.locator('[data-flow-step="coupon-review"] [data-catalog-entry="screen.coupon.detail"]');
    await expect(listStep).toBeVisible();
    const couponRow = listStep.locator(`tr[data-row-id="${COUPON_ID}"]`);
    await expect(couponRow).toBeVisible();
    await expect(couponRow).toContainText("Annual discount");
    await expect(detailStep).toBeVisible();
    await assertCouponDetailIdentity(detailStep);
    await expect(flow.locator('[data-catalog-return="screen.coupon.collection"]')).toBeVisible();
    await expect(flow).toContainText("Return to coupon results in the same story scope");
    images[savedPreference].complete_job = await captureImage(storyPage, runDir, `commercial-${savedPreference}-complete-job`, flow);
    // The Phoenix Storybook preview clips this composite flow beneath its host
    // viewport. Preserve the context image above, then capture the actual result
    // row and detail card as source-identified regions for expert review.
    images[savedPreference].coupon_result_row = await captureImage(
      storyPage,
      runDir,
      `commercial-${savedPreference}-complete-job-coupon-row`,
      couponRow
    );
    images[savedPreference].coupon_detail = await captureImage(
      storyPage,
      runDir,
      `commercial-${savedPreference}-complete-job-coupon-detail`,
      detailStep
    );

    // The Flow's native return link must restore the exact selected results story.
    await flow.locator('[data-catalog-return="screen.coupon.collection"]').click();
    await expect(storyPage).toHaveURL(new RegExp(`/pages/commercial\\?tab=${COLLECTION_TAB}`));
    await assertStableCouponStory(storyPage);

    // Sample all native color preferences through the actual Phoenix Storybook menu.
    for (const mode of ["light", "dark", "system"]) {
      const osPreference = mode === "light" ? "dark" : mode === "dark" ? "light" : "light";
      await measureSelectedPreference(
        storyPage,
        mode,
        osPreference,
        "selected",
        contextMeasurements,
        savedPreference === "light" && mode === "light"
      );
      await storyPage.reload();
      await assertStableCouponStory(storyPage);
      contextMeasurements.push(await visibleContrastMeasurements(storyPage, mode, osPreference, "reload", contextMeasurements));

      await storyPage.goto(`${FLOW_ROUTE}?tab=coupon_review`);
      await expect(storyPage).toHaveURL(new RegExp(`/flows/commercial\\?tab=coupon_review`));
      const flowReturn = storyPage.locator('[data-catalog-return="screen.coupon.collection"]');
      await expect(flowReturn).toBeVisible();
      await flowReturn.click();
      await expect(storyPage).toHaveURL(new RegExp(`/pages/commercial\\?tab=${COLLECTION_TAB}`));
      await assertStableCouponStory(storyPage);
      contextMeasurements.push(await visibleContrastMeasurements(storyPage, mode, osPreference, "return", contextMeasurements));

      if (mode === "system") {
        for (const systemOs of ["dark", "light"]) {
          await storyPage.emulateMedia({ colorScheme: systemOs, reducedMotion: "reduce" });
          await expect.poll(() => storyPage.evaluate(() => document.documentElement.classList.contains("psb:dark")))
            .toBe(systemOs === "dark");
          await assertStableCouponStory(storyPage);
          contextMeasurements.push(await visibleContrastMeasurements(storyPage, "system", systemOs, "system-os-change", contextMeasurements));
        }
      }
      runs.push({ saved_preference: savedPreference, selected_mode: mode, measurement_count: contextMeasurements.length });
    }

    // Error and disclosure captures are named by saved preference, so restore that
    // explicit preference before capturing; the preceding loop ends on System.
    await measureSelectedPreference(storyPage, savedPreference, initialOsPreference, "capture", contextMeasurements);
    images[savedPreference].brand_navigation = await captureImage(
      storyPage,
      runDir,
      `commercial-${savedPreference}-brand-navigation`,
      storyPage.locator("#admin-navigation")
    );

    // The static Storybook sample keeps the meaningful unavailable error and explicitly
    // omits Retry because this projection has no LiveView event handler. Mounted Retry
    // behavior remains source-backed and is covered separately.
    await storyPage.goto(`${PAGE_ROUTE}?tab=coupon_detail_read_unavailable`);
    await waitForStorybook(storyPage);
    const unavailable = storyPage.locator('[data-catalog-entry="screen.coupon.detail"][data-catalog-state="read_unavailable"]');
    await expect(unavailable).toBeVisible();
    const alert = unavailable.getByRole("alert");
    await expect(alert).toBeVisible();
    await expect(alert).toContainText("Coupon record unavailable");
    await expect(alert).toContainText("Their details are unknown until the read succeeds");
    await expect(unavailable.locator("[data-storybook-static-sample]")).toContainText("Static sample");
    await expect(alert.getByRole("button", { name: "Retry", exact: true })).toHaveCount(0);
    await expect(alert.locator('[phx-click="retry_read"]')).toHaveCount(0);
    images[savedPreference].unavailable = await captureImage(storyPage, runDir, `commercial-${savedPreference}-unavailable`, unavailable);

    await storyPage.goto(`${PAGE_ROUTE}?tab=coupon_detail_default`);
    await waitForStorybook(storyPage);
    const detail = storyPage.locator('[data-catalog-entry="screen.coupon.detail"][data-catalog-state="default"]');
    await expect(detail).toBeVisible();
    await expect(detail.locator("[data-storybook-static-sample]")).toContainText("Static sample");
    await assertCouponDetailIdentity(detail);
    const disclosure = detail.locator('details[data-ax-drill-section="promotion-codes"]');
    await expect(disclosure).toHaveAttribute("open", "");
    await expect(disclosure.locator("summary")).toBeVisible();
    await expect(disclosure).toContainText("ANNUAL15");
    images[savedPreference].disclosure = await captureImage(storyPage, runDir, `commercial-${savedPreference}-open-related-codes`, disclosure);

    assetRuns.push(await assetIdentity(storyPage));
    measurements.push(...contextMeasurements);
    runs.push({ saved_preference: savedPreference, initial_os_preference: initialOsPreference, measurement_count: contextMeasurements.length });
    await context.close();
  }

  const receipt = {
    schema: "phase25712-commercial-route-and-theme-v1",
    generated_at: new Date().toISOString(),
    lane: {
      name: "admin-test",
      nonce: LANE_NONCE,
      database: health.database,
      role: health.role,
      address: health.address,
      port: health.port,
      partition: health.partition,
      pid: health.pid,
      base_url: testInfo.project.use.baseURL,
    },
    seed: { fixture: "admin-catalog-storybook", counts: seeded },
    source_revision: sourceRevisionSha,
    source_sha256: sourceDigests,
    source_identity_sha256: sourceIdentity,
    scenario: "Commercial coupon review; same stored Annual discount and ANNUAL15 identities; Phoenix Storybook preview only",
    route_evidence: {
      direct_area: AREA_ROUTE,
      workbench_area_returned: true,
      flow_route: `${FLOW_ROUTE}?tab=coupon_review`,
      selected_return_route: `${PAGE_ROUTE}?tab=${COLLECTION_TAB}`,
      ordinary_record: { coupon_id: COUPON_ID, promotion_code_id: CODE_ID, label: "Annual discount", code: "ANNUAL15" },
      static_sample: {
        note: "Static sample · collection filters and unavailable-state Retry are omitted in this preview.",
        collection_filter_toolbar_rendered: false,
        unavailable_retry_rendered: false,
      },
      retry_rendered: false,
      retry_rendered_label: null,
      retry_interaction_limit: "The unavailable-state Retry control is omitted in the static Storybook specimen; mounted Admin behavior is separate.",
      browser_identity: { viewport_css_px: { width: 1280, height: 900 }, device_scale_factor: 1, zoom: 1 },
    },
    images,
    color_mode_runs: runs,
    brand_measurements: measurements,
    assets: assetRuns,
    limits: [
      "Preview images and computed styles establish current local Storybook rendering only; they do not establish operator comprehension, adopter fit, host authorization, provider freshness, or live-provider outcomes.",
      "The unavailable-story Retry control is omitted from the static Storybook specimen; mounted Admin retry behavior is separate.",
      "Storybook observations are separate from the mounted Admin shell and its real route behavior.",
    ],
    elapsed_ms: Math.round(performance.now() - startedAt),
    test_output: path.relative(REPO_ROOT, testInfo.outputDir),
  };
  const receiptPath = path.join(runDir, `receipt-${LANE_NONCE}.json`);
  fs.writeFileSync(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.12 Commercial receipt: ${path.relative(REPO_ROOT, receiptPath)}`);
});

test("257.12 payment Storybook previews keep native navigation and static evidence", async (
  { page, request },
  testInfo,
) => {
  const startedAt = performance.now();
  const health = await assertOwnedLaneIdentity(request, testInfo);
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });

  const sourceRevisionSha = sourceRevision();
  const sourceDigests = fileDigests(PAYMENT_SOURCE_PATHS);
  const evidenceDir = path.join(EVIDENCE_ROOT, `payment-after-task2-${LANE_NONCE}`);
  fs.mkdirSync(evidenceDir, { recursive: true });

  const assetResponses = [];
  const scriptResponses = [];
  page.on("response", (response) => {
    if (/storybook.*\.(js|css)/.test(response.url())) {
      assetResponses.push({ url: response.url(), status: response.status() });
    }

    if (response.request().resourceType() === "script") {
      scriptResponses.push({ url: response.url(), status: response.status() });
    }
  });

  async function capturePaymentScenario(scenario) {
    const route = `${STORY_ROOT}/pages/payment?tab=${scenario}`;
    await page.goto(route);
    await waitForStorybook(page);
    await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
    await expect(page.locator("html")).not.toHaveClass(/psb:dark/);

    const imageName = `${scenario}.png`;
    const imagePath = path.join(evidenceDir, imageName);
    const image = await page.screenshot({ path: imagePath });
    const observableState = await page.evaluate(() => ({
      documentTitle: document.title,
      storybookRootClass: document.documentElement.className,
      profile: document.querySelector("#accrue-admin-shell")?.getAttribute("data-admin-profile") ?? null,
      previewTheme: document.querySelector("#accrue-admin-shell")?.getAttribute("data-theme") ?? null,
      activityDispatch: document.querySelector("#charge-activity")?.getAttribute("phx-click") ?? null,
      rawJsonDispatch: document.querySelector("[data-ax-lazy-json]")?.getAttribute("phx-click") ?? null,
      visibleDialogs: [...document.querySelectorAll('[role="dialog"]')]
        .filter((element) => element.getAttribute("aria-hidden") !== "true")
        .map((element) => element.id),
      scriptUrls: [...document.querySelectorAll("script[src]")].map((element) => element.src),
      returnHref: document.querySelector(".ax-detail-back-link a")?.getAttribute("href") ?? null,
      visibleText: document.body.innerText.slice(0, 5000),
    }));

    const manifest = {
      schema: "phase25712-payment-preview-v1",
      generated_at: new Date().toISOString(),
      source_revision: sourceRevisionSha,
      source_sha256: sourceDigests,
      lane: {
        name: "admin-test",
        nonce: LANE_NONCE,
        database: health.database,
        role: health.role,
        address: health.address,
        port: health.port,
        partition: health.partition,
        pid: health.pid,
        base_url: testInfo.project.use.baseURL,
      },
      route,
      scenario,
      browser_identity: {
        viewport_css_px: page.viewportSize(),
        device_scale_factor: 1,
        theme: "effective Light",
        zoom: 1,
      },
      assets: assetResponses,
      script_responses: scriptResponses,
      observable_state: observableState,
      image: { path: imageName, sha256: sha256(image) },
    };
    fs.writeFileSync(
      path.join(evidenceDir, `manifest-${scenario}.json`),
      `${JSON.stringify(manifest, null, 2)}\n`,
      { flag: "wx" },
    );
    return { route, imageName, imageSha256: manifest.image.sha256, observableState };
  }

  const missingEvidence = await capturePaymentScenario("missing_evidence");
  const activity = page.locator("#charge-activity");
  const rawJson = page.locator("[data-ax-lazy-json]");
  await expect(activity.locator("summary")).toBeVisible();
  await expect(rawJson.locator("summary")).toBeVisible();
  expect(await activity.getAttribute("phx-click")).toBeNull();
  expect(await rawJson.getAttribute("phx-click")).toBeNull();
  expect(await page.locator(".ax-page").getAttribute("phx-window-keydown")).toBeNull();

  await activity.locator("summary").click();
  await expect(activity).toHaveAttribute("open", "");
  await expect(activity).toContainText("No provider event was stored for this payment in this static sample.");
  await rawJson.locator("summary").click();
  await expect(rawJson).toHaveAttribute("open", "");
  await expect(rawJson).toContainText("No provider payload was stored for this payment in this static sample.");

  const zeroRefundable = await capturePaymentScenario("zero_refundable");
  await expect(page.locator(".psb-story-tabs")).toBeVisible();
  await expect(page.locator(".ax-page")).toContainText("$0.00 (USD)");
  await expect(page.locator("[data-role='refund-unavailable']")).toContainText("No refundable balance");
  await expect(page.locator("#charge-refund-drawer")).toHaveCount(0);
  await expect(page.locator("[data-role='charge-refund-drawer-test-mirror']")).toHaveCount(0);
  await expect(page.locator("#accrue-admin-step-up-dialog")).toHaveCount(0);
  const zeroReturnHref = await page.locator(".ax-detail-back-link a").getAttribute("href");
  expect(zeroReturnHref).toBe("/billing/payments?org=storybook-customer-billing");

  const awaitingStepUp = await capturePaymentScenario("awaiting_step_up");
  const refundReview = page.locator("[data-role='storybook-static-refund-review']");
  const stepUpReview = page.locator("[data-role='storybook-static-step-up']");
  await expect(refundReview).toBeVisible();
  await expect(stepUpReview).toContainText("Step-up required");
  await expect(stepUpReview).toContainText("verification is only available on a mounted payment");
  await expect(stepUpReview).toContainText("ch_T5nR8kM2pV6qL9");
  await expect(page.locator("#accrue-admin-step-up-dialog")).toHaveCount(0);
  await expect(page.locator("[data-role='confirm-refund']")).toHaveCount(0);
  await expect(page.locator(".psb-story-tabs")).toBeVisible();
  const paymentReturn = page.locator('#psb-story-live .psb-story-tabs [phx-value-tab="questioned_payment"]');
  await expect(paymentReturn).toBeVisible();
  await paymentReturn.click();
  await expect(page).toHaveURL(/\/pages\/payment\?tab=questioned_payment/);
  await expect(page.locator("#charge-provider-id")).toHaveText("ch_T5nR8kM2pV6qL9");

  expect(assetResponses.some(({ url, status }) => url.includes("storybook") && url.endsWith(".css") && status === 200)).toBe(true);
  const scriptUrls = await page.locator("script[src]").evaluateAll((elements) => elements.map((element) => element.src));
  expect(scriptUrls.length).toBeGreaterThan(0);
  expect(scriptResponses.some(({ url, status }) => scriptUrls.includes(url) && status === 200)).toBe(true);

  const receipt = {
    schema: "phase25712-payment-preview-run-v1",
    generated_at: new Date().toISOString(),
    source_revision: sourceRevisionSha,
    source_sha256: sourceDigests,
    lane: {
      name: "admin-test",
      nonce: LANE_NONCE,
      database: health.database,
      role: health.role,
      address: health.address,
      port: health.port,
      partition: health.partition,
      pid: health.pid,
      base_url: testInfo.project.use.baseURL,
    },
    scenarios: { missing_evidence: missingEvidence, zero_refundable: zeroRefundable, awaiting_step_up: awaitingStepUp },
    script_responses: scriptResponses,
    return: {
      scoped_payment_collection: zeroReturnHref,
      workbench_tab: "questioned_payment",
      route_after_return: page.url(),
    },
    limits: [
      "This receipt records local Storybook rendering and static assertions; it does not establish mounted Admin authorization or live-provider outcomes.",
      "Operator comprehension and adopter fit remain unmeasured.",
    ],
    elapsed_ms: Math.round(performance.now() - startedAt),
    test_output: path.relative(REPO_ROOT, testInfo.outputDir),
  };
  const receiptPath = path.join(evidenceDir, `receipt-${LANE_NONCE}.json`);
  fs.writeFileSync(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.12 payment receipt: ${path.relative(REPO_ROOT, receiptPath)}`);
});

test("257.12 Connect Storybook account link stays visible across layouts and preserves return", async (
  { page, request },
  testInfo,
) => {
  test.setTimeout(90_000);
  const startedAt = performance.now();
  const health = await assertOwnedLaneIdentity(request, testInfo);
  await reset(request);
  await seed(request, "admin-catalog-storybook");
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
  await setInitialSavedPreference(page.context(), "light");

  const runDir = path.join(EVIDENCE_ROOT, `connect-preview-${LANE_NONCE}`);
  if (fs.existsSync(runDir)) throw new Error(`Refusing to replace immutable evidence directory ${runDir}`);
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(runDir, { recursive: false });
  const sourceDigests = fileDigests(CONNECT_SOURCE_PATHS);
  const sourceRevisionSha = sourceRevision();

  await login(page, CONNECT_COLLECTION_ROUTE);
  await waitForStorybook(page);
  await expect(page).toHaveURL(new RegExp(`/pages/connected_accounts\\?tab=collection_default$`));
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-theme", "system");
  await assertNativeEffectiveMode(page, "light", "light");
  const assets = await assetIdentity(page);

  const row = page.locator(`.ax-data-table-grid tr[data-row-id="${CONNECT_ACCOUNT_ID}"]:visible`);
  const accountLink = row.locator("a.ax-connect-account-link");
  await expect(row).toBeVisible();
  await expect(row).toContainText("Harbor Market");
  await expect(row).toContainText("payouts@harbor-market.example");
  await expect(accountLink).toBeVisible();
  await expect(accountLink).toHaveClass(/ax-link.*ax-connect-account-link/);
  const previewDetailHref = await accountLink.getAttribute("href");
  expect(previewDetailHref).toContain(`/connect/${CONNECT_ACCOUNT_ID}`);
  const previewDetailUrl = new URL(previewDetailHref, page.url());
  const previewReturnTo = previewDetailUrl.searchParams.get("return_to");
  expect(previewDetailUrl.searchParams.get("org")).toBe("storybook-connected-accounts");
  expect(new URL(previewReturnTo, page.url()).searchParams.get("view")).toBe("all");

  const readLinkStyle = async (link) => link.evaluate((element) => {
    const colorChannels = (value) => {
      const match = value.match(/rgba?\(([^)]+)\)/i);
      if (!match) return null;
      const parts = match[1].split(",").map((part) => Number.parseFloat(part.trim()));
      return [parts[0], parts[1], parts[2], parts[3] === undefined ? 1 : parts[3]];
    };
    let background = [255, 255, 255, 1];
    const ancestors = [];
    for (let node = element; node; node = node.parentElement) ancestors.push(node);
    for (const node of ancestors.reverse()) {
      const foreground = colorChannels(getComputedStyle(node).backgroundColor);
      if (!foreground) continue;
      const alpha = foreground[3];
      background = [0, 1, 2].map((index) => Math.round(foreground[index] * alpha + background[index] * (1 - alpha))).concat(1);
    }
    const style = getComputedStyle(element);
    const luminance = (value) => {
      const channels = colorChannels(value);
      if (!channels) return null;
      const linear = channels.slice(0, 3).map((channel) => {
        const normalized = channel / 255;
        return normalized <= 0.04045 ? normalized / 12.92 : ((normalized + 0.055) / 1.055) ** 2.4;
      });
      return linear[0] * 0.2126 + linear[1] * 0.7152 + linear[2] * 0.0722;
    };
    const foregroundLuminance = luminance(style.color);
    const backgroundColor = `rgb(${background[0]}, ${background[1]}, ${background[2]})`;
    const backgroundLuminance = luminance(backgroundColor);
    const [lighter, darker] = [foregroundLuminance, backgroundLuminance].sort((left, right) => right - left);
    const bounds = element.getBoundingClientRect();
    return {
      color: style.color,
      background: backgroundColor,
      contrast: Number(((lighter + 0.05) / (darker + 0.05)).toFixed(3)),
      text_decoration_line: style.textDecorationLine,
      text_decoration_color: style.textDecorationColor,
      text_underline_offset: style.textUnderlineOffset,
      hovered: element.matches(":hover"),
      focus_visible: element.matches(":focus-visible"),
      visible_rect: { width: Math.round(bounds.width), height: Math.round(bounds.height) },
    };
  });
  const assertVisibleLink = (reading, state) => {
    expect(reading.text_decoration_line, `${state} link underline`).toContain("underline");
    expect(reading.text_decoration_color, `${state} underline follows text color`).toBe(reading.color);
    expect(reading.contrast, `${state} link text contrast`).toBeGreaterThanOrEqual(4.5);
    expect(reading.visible_rect.width, `${state} link has visible width`).toBeGreaterThan(0);
  };
  const captureRect = async (link, state) => {
    const box = await link.boundingBox();
    expect(box, `${state} link has a screenshot bounding box`).toBeTruthy();
    expect(box.x, `${state} link is inside the viewport horizontally`).toBeGreaterThanOrEqual(0);
    expect(box.y, `${state} link is inside the viewport vertically`).toBeGreaterThanOrEqual(0);
    expect(box.x + box.width, `${state} link fits the viewport horizontally`).toBeLessThanOrEqual(1280);
    expect(box.y + box.height, `${state} link fits the viewport vertically`).toBeLessThanOrEqual(900);
    return Object.fromEntries(["x", "y", "width", "height"].map((key) => [key, Math.round(box[key])]));
  };

  const disabledPreviewRule = await page.evaluate(() => {
    const style = document.querySelector("style#ax-storybook-shell-nav");
    if (!style?.sheet) throw new Error("injected Storybook preview stylesheet is unavailable");
    const sheet = style.sheet;
    const targets = [...sheet.cssRules]
      .map((rule, index) => ({ index, cssText: rule.cssText }))
      .filter(({ cssText }) => cssText.includes("ax-connect-account-link"));
    if (targets.length !== 1) throw new Error(`expected one Connect preview rule, found ${targets.length}`);
    sheet.deleteRule(targets[0].index);
    return targets[0];
  });
  expect((await readLinkStyle(accountLink)).text_decoration_line).toBe("none");
  await accountLink.scrollIntoViewIfNeeded();
  const previewCaptureRect = await captureRect(accountLink, "Storybook preview");
  const beforeImage = await page.screenshot({ path: path.join(runDir, "connect-link-preview-rule-disabled-light-1280x900.png") });
  await page.evaluate(({ cssText, index }) => {
    const sheet = document.querySelector("style#ax-storybook-shell-nav")?.sheet;
    if (!sheet) throw new Error("injected Storybook preview stylesheet disappeared");
    sheet.insertRule(cssText, index);
  }, disabledPreviewRule);

  const tableRest = await readLinkStyle(accountLink);
  assertVisibleLink(tableRest, "table resting");
  expect(await captureRect(accountLink, "Storybook preview after rule restore")).toEqual(previewCaptureRect);
  const previewAfterImage = await page.screenshot({ path: path.join(runDir, "connect-link-preview-enabled-light-1280x900.png") });
  expect(sha256(beforeImage), "Storybook before/after screenshots include the visible rule change").not.toBe(sha256(previewAfterImage));
  await accountLink.hover();
  const tableHover = await readLinkStyle(accountLink);
  expect(tableHover.hovered).toBe(true);
  assertVisibleLink(tableHover, "table hover");
  await page.keyboard.press("Tab");
  await accountLink.focus();
  const tableFocus = await readLinkStyle(accountLink);
  expect(tableFocus.focus_visible).toBe(true);
  assertVisibleLink(tableFocus, "table keyboard focus");

  await clickNativeMode(page, "dark");
  const tableDark = await readLinkStyle(accountLink);
  assertVisibleLink(tableDark, "table dark-theme resting");

  await page.setViewportSize({ width: 320, height: 900 });
  const card = page.locator(`.ax-data-table-card[data-row-id="${CONNECT_ACCOUNT_ID}"]:visible`);
  const cardLink = card.locator("a.ax-connect-account-link");
  await expect(card).toBeVisible();
  await expect(card).toContainText("Harbor Market");
  await expect(cardLink).toBeVisible();
  const cardRest = await readLinkStyle(cardLink);
  assertVisibleLink(cardRest, "320px card resting");
  await cardLink.hover();
  const cardHover = await readLinkStyle(cardLink);
  expect(cardHover.hovered).toBe(true);
  assertVisibleLink(cardHover, "320px card hover");
  await page.keyboard.press("Tab");
  await cardLink.focus();
  const cardFocus = await readLinkStyle(cardLink);
  expect(cardFocus.focus_visible).toBe(true);
  assertVisibleLink(cardFocus, "320px card keyboard focus");

  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
  let mountedDocumentResponse = null;
  page.on("response", (response) => {
    if (response.request().resourceType() !== "document") return;
    try {
      if (new URL(response.url()).pathname === "/billing/connect") mountedDocumentResponse = response;
    } catch {
      // Non-URL browser responses are outside this local owned route receipt.
    }
  });
  await login(page, CONNECT_MOUNTED_ROUTE);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, { timeout: 15_000 });
  await expect(page).toHaveURL(new RegExp(`/billing/connect\\?q=acct_1Qr7Lm4Nv8Kp2Tx6(?:&|$)`));
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
  const mountedLightControl = page.locator('#accrue-admin-shell [data-theme-target="light"]');
  if (await mountedLightControl.getAttribute("aria-checked") !== "true") await mountedLightControl.click();
  await expect(mountedLightControl).toHaveAttribute("aria-checked", "true");
  await expect(page.locator("html")).toHaveAttribute("data-theme", "light");

  const mountedRow = page.locator(`.ax-data-table-grid tr[data-row-id="${CONNECT_ACCOUNT_ID}"]:visible`);
  const mountedLink = mountedRow.locator("a.ax-connect-account-link");
  await expect(mountedRow).toBeVisible();
  await expect(mountedRow).toContainText("acct_1Qr7Lm4Nv8Kp2Tx6");
  await expect(mountedRow).toContainText("Organization storybook-connected-accounts");
  await expect(page).not.toHaveURL(/(?:^|[?&])org=/);
  await expect(mountedLink).toBeVisible();

  const mountedStyle = page.locator("style#ax-connect-account-link-styles");
  await expect(mountedStyle).toHaveCount(1);
  const mountedStyleNonce = await mountedStyle.getAttribute("nonce");
  expect(mountedStyleNonce).toBeTruthy();
  expect(mountedDocumentResponse, "mounted document response is recorded").toBeTruthy();
  const mountedCsp = mountedDocumentResponse.headers()["content-security-policy"];
  expect(mountedCsp).toContain(`'nonce-${mountedStyleNonce}'`);
  const mountedStyleIdentity = await mountedStyle.evaluate((element) => ({
    cssom_usable: Boolean(element.sheet && element.sheet.cssRules.length > 0),
    rules: element.sheet ? [...element.sheet.cssRules].map((rule) => rule.cssText) : [],
  }));
  expect(mountedStyleIdentity.cssom_usable).toBe(true);
  expect(mountedStyleIdentity.rules.join("\n")).toContain("ax-connect-account-link");

  const disabledMountedRule = await page.evaluate(() => {
    const style = document.querySelector("style#ax-connect-account-link-styles");
    if (!style?.sheet) throw new Error("mounted Connect nonce stylesheet is unavailable");
    const sheet = style.sheet;
    const targets = [...sheet.cssRules]
      .map((rule, index) => ({ index, cssText: rule.cssText }))
      .filter(({ cssText }) => cssText.includes("ax-connect-account-link"));
    if (targets.length !== 1) throw new Error(`expected one mounted Connect rule, found ${targets.length}`);
    sheet.deleteRule(targets[0].index);
    return targets[0];
  });
  expect((await readLinkStyle(mountedLink)).text_decoration_line).toBe("none");
  const mountedCaptureRect = await captureRect(mountedLink, "mounted Connect");
  const mountedBeforeImage = await page.screenshot({ path: path.join(runDir, "connect-link-mounted-rule-disabled-light-1280x900.png") });
  await page.evaluate(({ cssText, index }) => {
    const sheet = document.querySelector("style#ax-connect-account-link-styles")?.sheet;
    if (!sheet) throw new Error("mounted Connect nonce stylesheet disappeared");
    sheet.insertRule(cssText, index);
  }, disabledMountedRule);
  const mountedTableRest = await readLinkStyle(mountedLink);
  assertVisibleLink(mountedTableRest, "mounted table resting");
  expect(await captureRect(mountedLink, "mounted Connect after rule restore")).toEqual(mountedCaptureRect);
  const mountedAfterImage = await page.screenshot({ path: path.join(runDir, "connect-link-mounted-enabled-light-1280x900.png") });
  expect(sha256(mountedBeforeImage), "mounted before/after screenshots include the visible rule change").not.toBe(sha256(mountedAfterImage));
  await mountedLink.hover();
  const mountedTableHover = await readLinkStyle(mountedLink);
  expect(mountedTableHover.hovered).toBe(true);
  assertVisibleLink(mountedTableHover, "mounted table hover");
  await page.keyboard.press("Tab");
  await mountedLink.focus();
  const mountedTableFocus = await readLinkStyle(mountedLink);
  expect(mountedTableFocus.focus_visible).toBe(true);
  assertVisibleLink(mountedTableFocus, "mounted table keyboard focus");

  await page.locator('#accrue-admin-shell [data-theme-target="dark"]').click();
  await expect(page.locator("html")).toHaveAttribute("data-theme", "dark");
  const mountedDark = await readLinkStyle(mountedLink);
  assertVisibleLink(mountedDark, "mounted table dark-theme resting");
  await page.locator('#accrue-admin-shell [data-theme-target="light"]').click();
  await expect(page.locator("html")).toHaveAttribute("data-theme", "light");

  await page.setViewportSize({ width: 320, height: 900 });
  const mountedCard = page.locator(`.ax-data-table-card[data-row-id="${CONNECT_ACCOUNT_ID}"]:visible`);
  const mountedCardLink = mountedCard.locator("a.ax-connect-account-link");
  await expect(mountedCard).toBeVisible();
  await expect(mountedCardLink).toBeVisible();
  const mountedCardRest = await readLinkStyle(mountedCardLink);
  assertVisibleLink(mountedCardRest, "mounted 320px card resting");
  await mountedCardLink.hover();
  const mountedCardHover = await readLinkStyle(mountedCardLink);
  expect(mountedCardHover.hovered).toBe(true);
  assertVisibleLink(mountedCardHover, "mounted 320px card hover");
  await page.keyboard.press("Tab");
  await mountedCardLink.focus();
  const mountedCardFocus = await readLinkStyle(mountedCardLink);
  expect(mountedCardFocus.focus_visible).toBe(true);
  assertVisibleLink(mountedCardFocus, "mounted 320px card keyboard focus");

  await page.setViewportSize({ width: 1280, height: 900 });
  const productWidth = await page.locator(".ax-page").evaluate((element) => Math.round(element.getBoundingClientRect().width));
  expect(productWidth).toBe(976);
  const detailHref = await mountedLink.getAttribute("href");
  expect(detailHref).toContain(`/connect/${CONNECT_ACCOUNT_ID}`);
  const detailUrl = new URL(detailHref, page.url());
  const returnTo = detailUrl.searchParams.get("return_to");
  expect(returnTo).toBeTruthy();
  const expectedReturn = new URL(returnTo, page.url());
  expect(expectedReturn.pathname).toBe("/billing/connect");
  expect(expectedReturn.searchParams.get("q")).toBe("acct_1Qr7Lm4Nv8Kp2Tx6");
  expect(expectedReturn.searchParams.get("view")).toBe("all");
  expect(expectedReturn.searchParams.has("org")).toBe(false);
  await mountedLink.click();
  await expect(page).toHaveURL(new RegExp(`/billing/connect/${CONNECT_ACCOUNT_ID}(?:\\?|$)`));
  await expect(page.locator('[data-role="connect-account-identity"]')).toContainText("acct_1Qr7Lm4Nv8Kp2Tx6");
  const breadcrumb = page.locator("main .ax-page > nav.ax-breadcrumbs[aria-label=\"Breadcrumb\"]");
  await expect(breadcrumb).toHaveCount(1);
  const returnLink = breadcrumb.locator("a.ax-breadcrumbs-link");
  await expect(returnLink).toHaveCount(1);
  // The LiveView patches the validated return destination in handle_params after mount.
  // Wait for that patch before reading the breadcrumb so the initial fallback href cannot race this check.
  await expect.poll(async () => {
    const href = await returnLink.getAttribute("href");
    if (!href) return null;
    const destination = new URL(href, page.url());
    return {
      pathname: destination.pathname,
      q: destination.searchParams.get("q"),
      view: destination.searchParams.get("view"),
      org: destination.searchParams.get("org"),
    };
  }).toEqual({
    pathname: expectedReturn.pathname,
    q: "acct_1Qr7Lm4Nv8Kp2Tx6",
    view: "all",
    org: null,
  });
  const breadcrumbUrl = new URL(await returnLink.getAttribute("href"), page.url());
  expect(breadcrumbUrl.pathname).toBe(expectedReturn.pathname);
  expect(breadcrumbUrl.searchParams.get("q")).toBe("acct_1Qr7Lm4Nv8Kp2Tx6");
  expect(breadcrumbUrl.searchParams.get("view")).toBe("all");
  expect(breadcrumbUrl.searchParams.has("org")).toBe(false);
  await returnLink.click();
  await expect(page).toHaveURL(new RegExp(`/billing/connect\\?q=acct_1Qr7Lm4Nv8Kp2Tx6(?:&|$)`));
  expect(new URL(page.url()).searchParams.get("view")).toBe("all");
  expect(new URL(page.url()).searchParams.has("org")).toBe(false);
  await expect(page.locator(`tr[data-row-id="${CONNECT_ACCOUNT_ID}"]`)).toBeVisible();

  const mountedProductWidth = productWidth;

  const receipt = {
    schema: "phase25712-connect-preview-affordance-v1",
    generated_at: new Date().toISOString(),
    source_revision: sourceRevisionSha,
    source_sha256: sourceDigests,
    lane: {
      name: "admin-test",
      nonce: LANE_NONCE,
      database: health.database,
      role: health.role,
      address: health.address,
      port: health.port,
      partition: health.partition,
      pid: health.pid,
      base_url: testInfo.project.use.baseURL,
    },
    routes: { storybook_collection: CONNECT_COLLECTION_ROUTE, mounted_collection: CONNECT_MOUNTED_ROUTE },
    browser_identity: {
      viewport_css_px: { width: 1280, height: 900 },
      mounted_product_width_css_px: mountedProductWidth,
      device_scale_factor: 1,
      zoom: 1,
      profile: "accrue",
    },
    assets,
    identity: {
      local_record_id: CONNECT_ACCOUNT_ID,
      stripe_account_id: "acct_1Qr7Lm4Nv8Kp2Tx6",
      storybook_owner_label: "Harbor Market",
      mounted_global_owner_reference: "Organization storybook-connected-accounts",
    },
    mounted_nonce_style: {
      id: "ax-connect-account-link-styles",
      nonce_matches_document_csp: true,
      cssom_usable: mountedStyleIdentity.cssom_usable,
      rules: mountedStyleIdentity.rules,
    },
    measurements: {
      screenshot_targets: {
        storybook_preview_1280x900: previewCaptureRect,
        mounted_connect_1280x900: mountedCaptureRect,
      },
      preview_table_rest: tableRest,
      preview_table_hover: tableHover,
      preview_table_keyboard_focus: tableFocus,
      preview_table_dark: tableDark,
      preview_card_320_rest: cardRest,
      preview_card_320_hover: cardHover,
      preview_card_320_keyboard_focus: cardFocus,
      mounted_table_rest: mountedTableRest,
      mounted_table_hover: mountedTableHover,
      mounted_table_keyboard_focus: mountedTableFocus,
      mounted_table_dark: mountedDark,
      mounted_card_320_rest: mountedCardRest,
      mounted_card_320_hover: mountedCardHover,
      mounted_card_320_keyboard_focus: mountedCardFocus,
    },
    images: {
      preview_rule_disabled: { path: "connect-link-preview-rule-disabled-light-1280x900.png", sha256: sha256(beforeImage), meaning: "Matched Storybook route and state with only the new preview opt-in rule temporarily disabled." },
      preview_rule_enabled: { path: "connect-link-preview-enabled-light-1280x900.png", sha256: sha256(previewAfterImage) },
      mounted_rule_disabled: { path: "connect-link-mounted-rule-disabled-light-1280x900.png", sha256: sha256(mountedBeforeImage), meaning: "Matched mounted route and state with only the nonce-authorized Connect rule temporarily disabled." },
      mounted_rule_enabled: { path: "connect-link-mounted-enabled-light-1280x900.png", sha256: sha256(mountedAfterImage) },
    },
    return: {
      storybook_preview_detail_href: previewDetailHref,
      synthetic_storybook_scope_clicked: false,
      mounted_detail_href: detailHref,
      mounted_return_to: returnTo,
      route_after_return: `${new URL(page.url()).pathname}${new URL(page.url()).search}`,
    },
    unassessed_visual_states_preserved: [
      { id: "initial-error-storybook-visual", status: "unassessed", source: "accrue_admin/lib/accrue_admin/dev/admin_catalog/connected_accounts.ex → Queries.ConnectAccounts/Repo.all; story path: accrue_admin/storybook/pages/connected_accounts.story.exs", reason: "The production story has no safe scenario input to make the initial query fail.", reopening_evidence: "When a safe production-renderer failed-read seam exists, capture the unavailable state with its exact route/scenario/CSS viewport/theme/zoom and current source hashes. Plan 02 real LiveView failure/retry tests remain behavior evidence only." },
      { id: "unknown-snapshot-visual", status: "not_captured_behavior_checked_only", source: "accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex", reason: "The Unknown-snapshot row has no accepted image.", reopening_evidence: "A useful source-bound image of the Unknown row if a visual review question arises; current DOM assertion is not a visual review." },
      { id: "local-deauthorization-visual", status: "not_captured_behavior_checked_only", source: "accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex", reason: "The Local-deauthorization row has no accepted image.", reopening_evidence: "A useful source-bound image if a visual review question arises; current DOM assertion keeps authorization distinct from snapshot readiness." },
      { id: "summary-read-failure-visual", status: "not_captured_behavior_checked_only", source: "accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex and accrue_admin/lib/accrue_admin/copy/connect.ex", reason: "The new parent-level summary read recovery state is covered by a mounted LiveView test but has no accepted browser image.", reopening_evidence: "Capture the mounted Connected accounts unavailable state and successful Retry at an exact route, scenario, CSS viewport, theme, zoom, brand profile, and source revision when a safe browser failure input is available." },
    ],
    limits: [
      "The mounted nonce rule applies only to the Connect component under the Accrue root; the preview rule applies only to the Storybook sandbox. Shared table styles remain unchanged.",
      "The synthetic Storybook organization link is recorded but never opened as a mounted organization route; AuthHook scope rejection remains intact.",
      "The matched images isolate each new rule on its own route and state; they do not claim historical Storybook evidence.",
      "Local fixtures establish no live-provider outcomes, and these checks do not measure operator comprehension.",
    ],
    elapsed_ms: Math.round(performance.now() - startedAt),
    test_output: path.relative(REPO_ROOT, testInfo.outputDir),
  };
  const receiptPath = path.join(runDir, `receipt-${LANE_NONCE}.json`);
  fs.writeFileSync(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.12 Connect preview receipt: ${path.relative(REPO_ROOT, receiptPath)}`);
});

async function assetIdentity(page) {
  const assetUrls = await page.evaluate(() => {
    const stylesheets = [...document.querySelectorAll('link[rel="stylesheet"][href]')].map((link) => link.href);
    const scriptElements = [...document.querySelectorAll("script[src]")];
    const scripts = scriptElements.map((script) => script.src);
    const resources = performance.getEntriesByType("resource").map((entry) => entry.name);
    const css = stylesheets.concat(resources).find((href) => href.includes("storybook-css-"));
    const js = scripts.concat(resources).find((href) => href.includes("storybook-js-"));
    const storybookScript = scriptElements.find((script) => script.src.includes("storybook-js-"));
    const shellStyles = [...document.querySelectorAll("style#ax-storybook-shell-nav")];
    const shellStyle = shellStyles[0];
    const rules = shellStyle?.sheet ? [...shellStyle.sheet.cssRules] : [];
    const ruleText = rules.map((rule) => rule.cssText).join("\n");
    const effectiveLightPrefix = 'html.psb:not([class~="psb:dark"]) .psb-sandbox.accrue-admin .ax-shell[data-admin-profile="accrue"][data-theme="system"]';
    return {
      css,
      js,
      shell_style_count: shellStyles.length,
      shell_style_sheet_usable: rules.length > 0,
      preview_drawer_rule_present: rules.some((rule) => rule.cssText.includes("psb-sandbox.accrue-admin") && rule.cssText.includes("ax-shell-nav-open")),
      preview_effective_light_rule_present: ruleText.includes(effectiveLightPrefix) && ruleText.includes("--ax-base: inherit") && ruleText.includes("color-scheme: light"),
      preview_effective_light_mark_rules_present: ruleText.includes(`${effectiveLightPrefix} .ax-sidebar-logo-profile-light`) && ruleText.includes(`${effectiveLightPrefix} .ax-sidebar-logo-profile-dark`),
      shell_style_nonce_matches_script: Boolean(storybookScript?.nonce && shellStyle?.nonce && storybookScript.nonce === shellStyle.nonce),
    };
  });
  expect(assetUrls.css).toBeTruthy();
  expect(assetUrls.js).toBeTruthy();
  expect(assetUrls.shell_style_count, "one preview-only drawer style is installed").toBe(1);
  expect(assetUrls.shell_style_sheet_usable, "the injected preview stylesheet is accepted by CSP and parsed").toBe(true);
  expect(assetUrls.preview_drawer_rule_present).toBe(true);
  expect(assetUrls.preview_effective_light_rule_present, "the injected preview stylesheet carries the effective-Light palette reset").toBe(true);
  expect(assetUrls.preview_effective_light_mark_rules_present, "the injected preview stylesheet carries both effective-Light mark overrides").toBe(true);
  expect(assetUrls.shell_style_nonce_matches_script, "only the nonce match is recorded").toBe(true);
  const [cssResponse, jsResponse] = await Promise.all([
    page.request.get(assetUrls.css),
    page.request.get(assetUrls.js),
  ]);
  expect(cssResponse.ok()).toBe(true);
  expect(jsResponse.ok()).toBe(true);
  const cssBytes = await cssResponse.body();
  const jsBytes = await jsResponse.body();
  const cssStatic = fs.readFileSync(path.resolve(REPO_ROOT, "accrue_admin/priv/static/storybook.css"));
  const jsStatic = fs.readFileSync(path.resolve(REPO_ROOT, "accrue_admin/priv/static/storybook.js"));
  expect(sha256(cssBytes), "fresh served Storybook CSS equals checked-in static CSS").toBe(sha256(cssStatic));
  expect(sha256(jsBytes), "fresh served Storybook JS equals checked-in static JS").toBe(sha256(jsStatic));
  return {
    css: { url: assetUrls.css, content_type: cssResponse.headers()["content-type"], response_sha256: sha256(cssBytes), static_sha256: sha256(cssStatic) },
    js: { url: assetUrls.js, content_type: jsResponse.headers()["content-type"], response_sha256: sha256(jsBytes), static_sha256: sha256(jsStatic) },
    preview_shell: {
      style_count: assetUrls.shell_style_count,
      stylesheet_usable: assetUrls.shell_style_sheet_usable,
      drawer_rule_present: assetUrls.preview_drawer_rule_present,
      effective_light_rule_present: assetUrls.preview_effective_light_rule_present,
      effective_light_mark_rules_present: assetUrls.preview_effective_light_mark_rules_present,
      nonce_matches_storybook_script: assetUrls.shell_style_nonce_matches_script,
    },
  };
}
