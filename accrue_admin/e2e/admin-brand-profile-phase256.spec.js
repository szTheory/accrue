const { test, expect } = require("@playwright/test");
const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");
const { reset, seed, login } = require("./support/admin-visual-helpers");

const ASSETS = {
  "accrue-symbol-32-light.svg": "4a0849d480a187dfa577a7228b05b5f2650ea06dc9d6536ca3697e4da517611e",
  "accrue-symbol-32-dark.svg": "51ec6cda82c61c87202984f0f4eb627f1558c0d4094c33efccedb0eb6c2f7375",
  "PublicSans-normal-400-700.woff2": "c1b6da516e0062e9c2f341b3a51dd2d621d946da72f06c6cfe05fd9d2dd8622d",
  "Besley-normal-400-900.woff2": "f6acafeade510fcd949a828d210b8b917350030eb039e64b20e8c8a7580ed1b1",
  "IBMPlexMono-normal-400.woff2": "c36f509c0a8f9f85f29cb44bc8701d8a9e0b14c499e77a884f789ead7093a7ac"
};

function digest(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

test("saved dark preference keeps the complete Accrue profile coherent through theme switches", async ({ page, request, context }, testInfo) => {
  test.setTimeout(120_000);
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  await reset(request);
  const dashboard = await seed(request, "dashboard");
  const customerPath = `/billing/customers/${dashboard.customer_id}?tab=subscriptions`;
  await context.addCookies([{ name: "accrue_theme", value: "dark", url: testInfo.project.use.baseURL }]);
  await page.emulateMedia({ colorScheme: "dark", reducedMotion: "reduce" });
  await login(page, customerPath);
  await expect(page.locator(".phx-connected")).toBeVisible();
  // A saved dark cookie used to give this nested shell a second, legacy token set.
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-theme", "dark");

  for (const theme of ["dark", "light", "system"]) {
    await setTheme(page, theme);
    const dark = theme !== "light";
    const expectedPanel = dark ? "rgb(31, 69, 56)" : "rgb(251, 248, 240)";
    const expectedText = dark ? "rgb(243, 238, 223)" : "rgb(23, 57, 45)";
    await expect(page.locator(".ax-summary-card")).toHaveCSS("background-color", expectedPanel);
    await expect(page.locator(".ax-summary-title")).toHaveCSS("color", expectedText);
    await expect(page.locator(".ax-summary-title")).toHaveCSS("font-family", /Besley/);
    await expect(page.locator(".ax-summary-title")).toHaveCSS("font-size", "28px");
    await expect(page.locator(".ax-summary-title")).toHaveCSS("line-height", "34px");
    await expect(page.locator(".ax-summary-title")).toHaveCSS("border-bottom-style", "double");
    await expect(page.locator("body")).toHaveCSS("font-size", "14px");
    await expect(page.locator(".ax-summary-card")).toHaveCSS("border-radius", "6px");
    await expect(page.locator(".ax-summary-card")).toHaveCSS("box-shadow", "none");
    const tokens = await page.evaluate(() => {
      const read = (element) => Object.fromEntries(["--ax-base", "--ax-elevated", "--ax-primary", "--ax-interactive-selected"].map((name) => [name, getComputedStyle(element).getPropertyValue(name).trim()]));
      return { root: read(document.documentElement), shell: read(document.querySelector(".ax-shell")) };
    });
    expect(tokens.shell, `${theme}: nested shell inherits active profile tokens`).toEqual(tokens.root);
    await readContrast(page, ".ax-summary-title", `${theme} customer title`);
    await readContrast(page, ".ax-summary-facts", `${theme} customer facts`);
    await readContrast(page, ".ax-customer-peer-tabs a[aria-current]", `${theme} selected customer tab`);
    await page.reload();
    await expect(page.locator(".phx-connected")).toBeVisible();
    await expect(page.locator(".ax-summary-card")).toHaveCSS("background-color", expectedPanel);
    await page.screenshot({ path: testInfo.outputPath(`customer-profile-${theme}.png`) });
  }
  // The customer subscription row exposes the subscription ID as a copy badge and
  // the destination as a "View subscription" link named with that ID.
  await page.getByRole("link", { name: "View subscription sub_e2e_dashboard", exact: true }).click();
  await expect(page.locator(".ax-summary-card")).toHaveCSS("background-color", "rgb(31, 69, 56)");
  await setTheme(page, "light");
  await expect(page.locator(".ax-summary-card")).toHaveCSS("background-color", "rgb(251, 248, 240)");
  await expect(page.locator(".ax-summary-title")).toHaveCSS("font-family", /Besley/);
  await page.getByRole("link", { name: "Back to customer subscriptions", exact: true }).click();
  await expect(page).toHaveURL(new RegExp(`${customerPath.replace("?", "\\?")}$`));
  await expect(page.locator(".ax-summary-card")).toHaveCSS("background-color", "rgb(251, 248, 240)");
});

async function setTheme(page, name) {
  // Below the large breakpoint the display preferences live in the navigation
  // drawer, so open it before reaching for the theme picker.
  const drawerToggle = page.locator("#admin-navigation-toggle");
  const openedDrawer =
    (await drawerToggle.isVisible()) && (await drawerToggle.getAttribute("aria-expanded")) !== "true";
  if (openedDrawer) await drawerToggle.click();
  await page.getByRole("radio", { name: name === "system" ? "Auto" : name }).click();
  await expect(page.locator("html")).toHaveAttribute("data-theme", name);
  await expect.poll(() => page.evaluate(() => document.cookie)).toContain(`accrue_theme=${name}`);
  const expectedCanvas = await page.evaluate((theme) => {
    const dark = theme === "dark" || (theme === "system" && matchMedia("(prefers-color-scheme: dark)").matches);
    return dark ? "rgb(23, 57, 45)" : "rgb(243, 238, 223)";
  }, name);
  await expect.poll(() => page.locator("body").evaluate((body) => getComputedStyle(body).backgroundColor)).toBe(expectedCanvas);
  if (openedDrawer) {
    await page.locator("#admin-navigation .ax-sidebar-mobile-close").click();
    await expect(drawerToggle).toHaveAttribute("aria-expanded", "false");
  }
}

async function readContrastElement(locator, role) {
  const result = await locator.evaluate((element, roleName) => {
    const parse = (value) => {
      const srgb = value.match(/^color\(srgb\s+([^)]*)\)$/i);
      if (srgb) {
        const parts = srgb[1].replaceAll("/", " ").split(/[ ,]+/).filter(Boolean).map(Number);
        return { r: parts[0] * 255, g: parts[1] * 255, b: parts[2] * 255, a: parts[3] ?? 1 };
      }
      const oklab = value.match(/^oklab\(([^\s]+)\s+([^\s]+)\s+([^\s/]+)(?:\s*\/\s*([^\s)]+))?\)$/i);
      if (oklab) {
        const [lightness, axisA, axisB] = oklab.slice(1, 4).map(Number);
        const alpha = oklab[4] === undefined ? 1 : Number(oklab[4]);
        const lRoot = lightness + 0.3963377774 * axisA + 0.2158037573 * axisB;
        const mRoot = lightness - 0.1055613458 * axisA - 0.0638541728 * axisB;
        const sRoot = lightness - 0.0894841775 * axisA - 1.291485548 * axisB;
        const l = lRoot ** 3;
        const m = mRoot ** 3;
        const s = sRoot ** 3;
        const linear = [
          4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
          -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
          -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s
        ].map((channel) => channel <= 0.0031308 ? 12.92 * channel : 1.055 * channel ** (1 / 2.4) - 0.055);
        return { r: linear[0] * 255, g: linear[1] * 255, b: linear[2] * 255, a: alpha };
      }
      const match = value.match(/rgba?\(([^)]+)\)/i);
      if (!match) throw new Error(`Unsupported computed color: ${value}`);
      const parts = match[1].replaceAll("/", " ").split(/[ ,]+/).filter(Boolean).map(Number);
      return { r: parts[0], g: parts[1], b: parts[2], a: parts[3] ?? 1 };
    };
    const blend = (foreground, background) => ({
      r: foreground.r * foreground.a + background.r * (1 - foreground.a),
      g: foreground.g * foreground.a + background.g * (1 - foreground.a),
      b: foreground.b * foreground.a + background.b * (1 - foreground.a),
      a: 1
    });
    const rgb = ({ r, g, b }) => `rgb(${Math.round(r)}, ${Math.round(g)}, ${Math.round(b)})`;
    const luminance = ({ r, g, b }) => {
      const channels = [r, g, b].map((part) => {
        const s = part / 255;
        return s <= 0.04045 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
      });
      return channels[0] * 0.2126 + channels[1] * 0.7152 + channels[2] * 0.0722;
    };
    const style = getComputedStyle(element);
    const foreground = parse(style.color);
    const ancestors = [];
    for (let node = element; node && node instanceof HTMLElement; node = node.parentElement) {
      ancestors.push(node);
    }
    let background = { r: 255, g: 255, b: 255, a: 1 };
    for (const node of ancestors.reverse()) {
      const layer = parse(getComputedStyle(node).backgroundColor);
      if (layer.a > 0) background = blend(layer, background);
    }
    const first = luminance(foreground);
    const second = luminance(background);
    const ratio = (Math.max(first, second) + 0.05) / (Math.min(first, second) + 0.05);
    const fontSizePx = Number.parseFloat(style.fontSize);
    return {
      role: roleName,
      selector: element.matches("body") ? "body" : element.tagName.toLowerCase() + (element.className ? `.${String(element.className).trim().replaceAll(/\s+/g, ".")}` : ""),
      text: (element.innerText || element.getAttribute("aria-label") || "").trim().slice(0, 100),
      foreground: rgb(foreground),
      background: rgb(background),
      backgroundLayers: ancestors.map((node) => ({
        tag: node.tagName.toLowerCase(),
        className: typeof node.className === "string" ? node.className : "",
        color: getComputedStyle(node).backgroundColor,
        image: getComputedStyle(node).backgroundImage,
        opacity: getComputedStyle(node).opacity
      })),
      contrast: Number(ratio.toFixed(2)),
      threshold: fontSizePx >= 24 ? 3 : 4.5,
      rootAxBase: getComputedStyle(document.documentElement).getPropertyValue("--ax-base").trim(),
      bodyAxBase: getComputedStyle(document.body).getPropertyValue("--ax-base").trim(),
      fontFamily: style.fontFamily,
      fontSize: style.fontSize,
      fontWeight: style.fontWeight
    };
  }, role);
  expect(result.contrast, `${role}: ${JSON.stringify(result)}`).toBeGreaterThanOrEqual(result.threshold);
  return result;
}

async function readContrast(page, selector, role) {
  return readContrastElement(page.locator(selector).first(), role);
}

test("served Accrue profile keeps its navigation and readable type in every theme", async ({
  page,
  request
}, testInfo) => {
  test.setTimeout(120_000);
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const assetResponses = [];
  page.on("response", (response) => {
    const url = new URL(response.url());
    const name = path.basename(url.pathname);
    if (!Object.hasOwn(ASSETS, name)) return;
    assetResponses.push({
      name,
      url: `${url.pathname}${url.search}`,
      status: response.status(),
      contentType: response.headers()["content-type"] || ""
    });
  });

  await reset(request);
  const dashboard = await seed(request, "dashboard");
  // These first assertions measure desktop navigation; the responsive section
  // below explicitly switches to its narrow viewport and exercises the drawer.
  await page.setViewportSize({ width: 1280, height: 900 });
  await login(page, "/billing");

  const root = page.locator("html.accrue-admin");
  await expect(root).toHaveAttribute("data-admin-profile", "accrue");
  await expect(page.getByRole("heading", { name: "Recent activity" })).toBeVisible();
  // The Home page no longer renders a breadcrumb trail; the active nav group
  // names the area instead.
  await expect(page.locator(".ax-breadcrumbs")).toHaveCount(0);
  await expect(page.locator("#sidebar-group-section-customer-billing .ax-sidebar-group-label")).toHaveText("Customer billing");

  const navigation = page.locator(".ax-primary-nav");
  const expectedBillingLinks = ["Customers", "Subscriptions", "Invoices", "Payments", "Recent activity"];
  const expectedLinks = [
    ...expectedBillingLinks,
    "Payment recovery",
    "Audit Events",
    "Webhooks",
    "Coupons",
    "Promotion codes",
    "Connect"
  ];
  await expect(navigation.locator(".ax-sidebar-link-label")).toHaveText(expectedLinks);
  await expect(navigation.locator(".ax-sidebar-link-label").nth(4)).toHaveText("Recent activity");
  await expect(navigation.locator(".ax-sidebar-nav-group")).toHaveCount(6);
  await expect(navigation.locator(".ax-sidebar-link-active .ax-sidebar-link-label")).toHaveText("Recent activity");
  await expect(navigation.locator(".ax-sidebar-link").first()).toHaveAttribute("href", "/billing/customers");
  await expect(navigation.locator(".ax-sidebar-link").first()).toHaveCSS("padding-left", "8px");
  const selectedLinkPaddingLeft = await navigation
    .locator(".ax-sidebar-link")
    .first()
    .evaluate((link) => getComputedStyle(link).paddingLeft);

  const billingHeadingLayout = await page
    .locator("#sidebar-group-section-customer-billing .ax-sidebar-group-label")
    .evaluate((label) => {
      const text = Array.from(label.childNodes).find(
        (node) => node.nodeType === Node.TEXT_NODE && node.textContent.trim()
      );
      const range = document.createRange();
      range.selectNodeContents(text);
      const lines = Array.from(range.getClientRects());
      const heading = label.getBoundingClientRect();
      return {
        textLineCount: lines.length,
        height: heading.height
      };
    });
  expect(billingHeadingLayout.textLineCount).toBe(1);
  const billingGroupBadges = await navigation
    .locator("#sidebar-group-section-customer-billing .ax-badge")
    .count();
  expect(billingGroupBadges).toBe(0);

  const markPaths = await page.locator("img[data-admin-profile-mark]").evaluateAll((images) =>
    Object.fromEntries(images.map((image) => [image.dataset.adminProfileMark, new URL(image.src).pathname]))
  );
  expect(markPaths).toEqual({
    light: "/billing/assets/accrue-symbol-32-light.svg",
    dark: "/billing/assets/accrue-symbol-32-dark.svg"
  });

  const measurements = [];
  const screenshots = {};
  const responsive = {};
  const outputDir = path.dirname(testInfo.outputPath("phase256-rendered-evidence.json"));
  fs.mkdirSync(outputDir, { recursive: true });

  for (const theme of ["light", "dark"]) {
    await setTheme(page, theme);
    const expectedMark = theme === "light" ? "light" : "dark";
    await expect(page.locator(`img[data-admin-profile-mark="${expectedMark}"]`)).toBeVisible();
    await expect(page.locator("body")).toHaveCSS("background-image", "none");
    await expect(page.locator(`#accrue-admin-profile-favicon-${theme}`)).toHaveAttribute("media", "all");
    await expect(page.locator(`#accrue-admin-profile-favicon-${theme === "light" ? "dark" : "light"}`)).toHaveAttribute("media", "not all");

    measurements.push(await readContrast(page, ".ax-home .ax-activity-event", `${theme} body`));
    measurements.push(await readContrast(page, ".ax-page-header h1", `${theme} heading`));
    measurements.push(await readContrast(page, ".ax-sidebar-link-active", `${theme} active navigation`));
    measurements.push(await readContrast(page, ".ax-theme-picker-option-active", `${theme} selected theme action`));
    measurements.push(await readContrast(page, ".ax-link-quiet", `${theme} action link`));

    const imagePath = testInfo.outputPath(`phase256-${theme}.png`);
    await page.screenshot({ path: imagePath, fullPage: true });
    screenshots[theme] = imagePath;
  }

  const firstLink = navigation.locator(".ax-sidebar-link").first();
  await firstLink.hover();
  measurements.push(await readContrast(page, ".ax-sidebar-link:hover", "dark navigation hover"));
  await page.locator('[data-theme-target="dark"]').focus();
  await page.keyboard.press("Tab");
  const focusIsVisible = await page.evaluate(() => document.activeElement.matches(":focus-visible"));
  expect(focusIsVisible).toBeTruthy();
  measurements.push(await page.evaluate(() => {
    const element = document.activeElement;
    const style = getComputedStyle(element);
    return {
      role: "dark theme keyboard focus",
      selector: element.getAttribute("data-theme-target"),
      outlineColor: style.outlineColor,
      outlineStyle: style.outlineStyle,
      outlineWidth: style.outlineWidth,
      boxShadow: style.boxShadow
    };
  }));

  await page.emulateMedia({ colorScheme: "dark" });
  await setTheme(page, "system");
  await expect(page.locator('img[data-admin-profile-mark="dark"]')).toBeVisible();
  await expect(page.locator("body")).toHaveCSS("background-image", "none");
  await expect(page.locator("#accrue-admin-profile-favicon-dark")).toHaveAttribute("media", "(prefers-color-scheme: dark)");
  const systemBody = await readContrast(page, ".ax-home .ax-activity-event", "system dark body");
  measurements.push(systemBody);
  expect(systemBody.background).toBe(measurements.find((pair) => pair.role === "dark body").background);
  const systemShot = testInfo.outputPath("phase256-system-dark.png");
  await page.screenshot({ path: systemShot, fullPage: true });
  screenshots.systemDark = systemShot;

  await page.setViewportSize({ width: 390, height: 844 });
  const sidebar = page.locator(".ax-sidebar");
  const menuToggle = page.locator("#admin-navigation-toggle");
  await expect(menuToggle).toBeVisible();
  await expect(menuToggle).toHaveAttribute("aria-expanded", "false");
  await expect(menuToggle).toHaveAttribute("aria-controls", "admin-navigation");
  await expect(sidebar).not.toBeVisible();
  responsive.closed = await page.evaluate(() => ({
    viewportWidth: window.innerWidth,
    documentWidth: document.documentElement.scrollWidth,
    topbarWidth: document.querySelector(".ax-topbar").getBoundingClientRect().width,
    topbarPaddingLeft: getComputedStyle(document.querySelector(".ax-topbar")).paddingLeft
  }));
  expect(responsive.closed.documentWidth).toBeLessThanOrEqual(responsive.closed.viewportWidth);
  expect(responsive.closed.topbarPaddingLeft).toBe("8px");
  screenshots.mobileClosed = testInfo.outputPath("phase256-mobile-menu-closed.png");
  await page.screenshot({ path: screenshots.mobileClosed, fullPage: true });

  await menuToggle.click();
  await expect(page.locator("html")).toHaveClass(/ax-shell-nav-open/);
  await expect(menuToggle).toHaveAttribute("aria-expanded", "true");
  await expect(sidebar).toBeVisible();
  const closeMenu = page.locator("#admin-navigation .ax-sidebar-mobile-close");
  await expect(closeMenu).toBeVisible();
  await expect(closeMenu).toBeFocused();
  const firstGroup = page.locator("#sidebar-group-section-customer-billing .ax-sidebar-group-label");
  await expect(firstGroup).toBeVisible();
  expect(
    await firstGroup.evaluate((heading) => {
      const rect = heading.getBoundingClientRect();
      return document.elementFromPoint(rect.left + rect.width / 2, rect.top + rect.height / 2)
        ?.closest("#admin-navigation") != null;
    })
  ).toBe(true);
  responsive.open = await page.evaluate(() => {
    const sidebar = document.querySelector(".ax-sidebar").getBoundingClientRect();
    return {
      viewportWidth: window.innerWidth,
      documentWidth: document.documentElement.scrollWidth,
      sidebarWidth: sidebar.width,
      sidebarRight: sidebar.right
    };
  });
  expect(responsive.open.documentWidth).toBeLessThanOrEqual(responsive.open.viewportWidth);
  expect(responsive.open.sidebarRight).toBeLessThanOrEqual(responsive.open.viewportWidth);
  screenshots.mobileMenuOpen = testInfo.outputPath("phase256-mobile-menu-open.png");
  await page.screenshot({ path: screenshots.mobileMenuOpen, fullPage: true });

  await closeMenu.click();
  await expect(page.locator("html")).not.toHaveClass(/ax-shell-nav-open/);
  await expect(menuToggle).toHaveAttribute("aria-expanded", "false");
  await expect(menuToggle).toBeFocused();

  await menuToggle.click();
  await expect(closeMenu).toBeFocused();
  await page.keyboard.press("Escape");
  await expect(page.locator("html")).not.toHaveClass(/ax-shell-nav-open/);
  await expect(menuToggle).toBeFocused();

  await menuToggle.click();
  await expect(closeMenu).toBeFocused();
  await sidebar.getByRole("link", { name: "Customers" }).click();
  await expect(page).toHaveURL(/\/billing\/customers$/);
  await expect(menuToggle).toHaveAttribute("aria-expanded", "false");
  await expect(page.locator("#main-content")).toBeFocused();
  responsive.destination = await page.evaluate(() => ({
    path: window.location.pathname,
    mainContentFocused: document.activeElement === document.getElementById("main-content")
  }));
  expect(responsive.destination).toEqual({
    path: "/billing/customers",
    mainContentFocused: true
  });

  await page.setViewportSize({ width: 1280, height: 900 });

  await login(page, "/billing/invoices");
  // The invoice list identifies each row by a number link, not a monospace ID
  // badge, so the monospace ID role is measured on the customer record below.
  await expect(page.getByRole("row", { name: /E2E-001/ })).toBeVisible();
  await page.evaluate(async () => {
    await Promise.all([
      document.fonts.load('400 16px "Public Sans"'),
      document.fonts.load('600 24px "Besley"'),
      document.fonts.load('400 16px "IBM Plex Mono"')
    ]);
    await document.fonts.ready;
  });
  const fontRoles = await page.evaluate(() => {
    const read = (selector, family) => {
      const element = document.querySelector(selector);
      if (!element) throw new Error(`Missing rendered font role: ${selector}`);
      const style = getComputedStyle(element);
      return {
        selector,
        family: style.fontFamily,
        weight: style.fontWeight,
        loaded: document.fonts.check(`${style.fontWeight} ${style.fontSize} "${family}"`)
      };
    };
    return [
      read(".ax-body", "Public Sans"),
      read(".ax-page-header h1", "Besley")
    ];
  });
  for (const role of fontRoles) {
    expect(role.loaded, `font role ${role.selector}: ${role.family} ${role.weight}`).toBeTruthy();
  }

  const invoiceStatus = page.getByRole("row", { name: /E2E-001/ }).getByRole("cell").nth(1);
  await expect(invoiceStatus).toHaveText("Open");
  const statusResult = { applicable: true, label: (await invoiceStatus.innerText()).trim() };
  measurements.push(await readContrastElement(invoiceStatus, "system dark visible invoice status"));

  await login(page, `/billing/customers/${dashboard.customer_id}`);
  await expect(page.locator(".ax-id-badge-text:visible").first()).toBeVisible();
  const idFont = await page.locator(".ax-id-badge-text:visible").first().evaluate((element) => {
    const style = getComputedStyle(element);
    return {
      selector: ".ax-id-badge-text",
      family: style.fontFamily,
      weight: style.fontWeight,
      loaded: document.fonts.check(`${style.fontWeight} ${style.fontSize} "IBM Plex Mono"`)
    };
  });
  expect(idFont.family, "record IDs render in the monospace role").toContain("IBM Plex Mono");
  expect(idFont.loaded, `${idFont.selector}: ${idFont.family} ${idFont.weight}`).toBeTruthy();
  fontRoles.push(idFont);
  measurements.push(await readContrast(page, ".ax-id-badge-text:visible", "system dark subscription ID"));
  await page.getByRole("link", { name: /Invoices 1/ }).click();
  await expect(page.locator(".ax-money").first()).toBeVisible();
  const amountFont = await page.locator(".ax-money").first().evaluate((element) => {
    const style = getComputedStyle(element);
    return {
      selector: ".ax-money",
      family: style.fontFamily,
      weight: style.fontWeight,
      loaded: document.fonts.check(`${style.fontWeight} ${style.fontSize} "IBM Plex Mono"`)
    };
  });
  expect(amountFont.loaded, `${amountFont.selector}: ${amountFont.family} ${amountFont.weight}`).toBeTruthy();
  fontRoles.push(amountFont);
  measurements.push(await readContrast(page, ".ax-money", "system dark invoice amount"));

  const uniqueAssetResponses = [...new Map(assetResponses.map((asset) => [asset.name, asset])).values()];
  for (const result of uniqueAssetResponses) {
    const name = result.name;
    expect(result.status, `${name} HTTP status`).toBe(200);
    expect(result.contentType, `${name} MIME`).toMatch(name.endsWith(".svg") ? /image\/svg\+xml/i : /font|octet-stream/i);
    const served = await request.get(result.url);
    expect(served.status(), `${name} mounted resource GET`).toBe(200);
    expect(digest(await served.body()), `${name} mounted bytes`).toBe(ASSETS[name]);
  }
  for (const name of Object.keys(ASSETS)) {
    expect(uniqueAssetResponses.some((asset) => asset.name === name), `${name} was served by the page`).toBeTruthy();
  }

  const evidence = {
    evidenceType: "actual served Playwright observations; synthetic E2E fixture data",
    basePath: "/billing",
    profile: "accrue",
    themes: ["light", "dark", "system with dark OS preference"],
    screenshots,
    navigation: {
      links: expectedLinks,
      alwaysVisibleGroupCount: 6,
      activeLink: "Recent activity",
      navigationGroup: "Customer billing",
      invoiceAttentionBadgeCount: billingGroupBadges,
      selectedLinkPaddingLeft,
      billingHeadingLayout,
      mountedHref: "/billing/customers",
      organizationScopedHref: "covered by the focused Nav/ScopedPath ExUnit contracts; browser login fixture represents platform admin"
    },
    responsive,
    fontRoles,
    status: statusResult,
    contrastMeasurements: measurements,
    assetResponses: uniqueAssetResponses
  };
  const evidencePath = testInfo.outputPath("phase256-rendered-evidence.json");
  fs.writeFileSync(evidencePath, JSON.stringify(evidence, null, 2));
  console.log(`PHASE256_RENDERED_EVIDENCE=${evidencePath}`);
});
