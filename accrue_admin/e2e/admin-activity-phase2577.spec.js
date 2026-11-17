const crypto = require("crypto");
const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed, login, hideCaptureOnlyChrome } = require("./support/admin-visual-helpers");

test.use({ trace: "off" });

const enabled = process.env.ACCRUE_PHASE2577_REVIEW === "1";
const describePilot = enabled ? test.describe : test.describe.skip;
const DASHBOARD_ROUTE = "/billing";
const SOURCE_FILES = [
  "lib/accrue_admin/live/dashboard_live.ex",
  "lib/accrue_admin/live/event_live.ex",
  "lib/accrue_admin/scoped_path.ex",
  "lib/accrue_admin/components/timeline.ex",
  "test/accrue_admin/live/dashboard_live_test.exs",
  "test/accrue_admin/live/event_live_test.exs",
  "test/accrue_admin/components/timeline_test.exs",
  "test/accrue_admin/components/display_components_test.exs",
  "test/accrue_admin/scoped_path_test.exs",
  "test/support/e2e_fixtures.ex",
  "e2e/admin-activity-phase2577.spec.js",
  "e2e/support/admin-visual-helpers.js",
  "assets/css/app.css",
  "priv/static/accrue_admin.css",
];

function sha256(value) {
  return crypto.createHash("sha256").update(value).digest("hex");
}

function stableValue(value) {
  if (Array.isArray(value)) return value.map(stableValue);
  if (value && typeof value === "object") {
    return Object.fromEntries(
      Object.keys(value)
        .sort()
        .map((key) => [key, stableValue(value[key])])
    );
  }
  return value;
}

function themeName(value) {
  return value[0].toUpperCase() + value.slice(1);
}

async function waitForMountedSurface(page) {
  await page.waitForFunction(() => Boolean(window.liveSocket?.main?.isConnected?.()), null, {
    timeout: 15_000,
  });
  await expect(page.locator("[data-phx-main].phx-connected")).toHaveCount(1);
  await page.evaluate(async () => {
    await document.fonts.ready;
    await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
  });
  await hideCaptureOnlyChrome(page);
}

async function selectTheme(page, theme) {
  const radio = page.getByRole("radio", { name: themeName(theme), exact: true });
  await radio.click();
  await expect(radio).toHaveAttribute("aria-checked", "true");
  await expect
    .poll(() => page.evaluate(() => localStorage.getItem("accrue_theme")))
    .toBe(theme);
  await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
}

async function settledBrand(page) {
  return page.evaluate(() => {
    const root = document.documentElement;
    const shell = document.querySelector("#accrue-admin-shell");
    const title = document.querySelector(
      ".ax-page-header h1, .ax-event-header h1, #main-content h1"
    );
    const item = document.querySelector(".ax-timeline-item");
    const lightMark = document.querySelector('img[data-admin-profile-mark="light"]');
    const darkMark = document.querySelector('img[data-admin-profile-mark="dark"]');
    const rootStyle = getComputedStyle(root);
    const cssColor = (node, property) => getComputedStyle(node).getPropertyValue(property).trim();
    const color = (node, property) => getComputedStyle(node)[property];
    return {
      profile: root.dataset.adminProfile,
      shellProfile: shell?.dataset.adminProfile || null,
      themeMode: root.dataset.theme,
      themePreference: localStorage.getItem("accrue_theme"),
      mediaTheme: matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark",
      titleFont: title ? getComputedStyle(title).fontFamily : null,
      fontsReady:
        document.fonts.check('600 24px "Besley"') &&
        document.fonts.check('400 14px "Public Sans"'),
      palette: {
        base: cssColor(root, "--ax-base"),
        primary: cssColor(root, "--ax-primary"),
        accent: cssColor(root, "--ax-accent"),
        text: cssColor(root, "--ax-text"),
        muted: cssColor(root, "--ax-muted"),
      },
      componentStyles: item
        ? {
            pageTitleColor: color(title, "color"),
            pageTitleBackground: color(title.parentElement, "backgroundColor"),
            navigationText: color(document.querySelector(".ax-sidebar-link"), "color"),
            navigationBackground: color(document.querySelector(".ax-sidebar"), "backgroundColor"),
            activityText: color(item.querySelector(".ax-timeline-title-link"), "color"),
            activitySurface: color(item.querySelector(".ax-timeline-card"), "backgroundColor"),
            bodyText: color(document.querySelector(".ax-body"), "color"),
          }
        : null,
      marks: {
        light: lightMark && {
          src: new URL(lightMark.src).pathname,
          visible: getComputedStyle(lightMark).display !== "none",
          loaded: lightMark.complete && lightMark.naturalWidth > 0,
        },
        dark: darkMark && {
          src: new URL(darkMark.src).pathname,
          loaded: darkMark.complete && darkMark.naturalWidth > 0,
        },
      },
    };
  });
}

function readSourceHashes(repoRoot) {
  return Object.fromEntries(
    SOURCE_FILES.map((relativePath) => [
      relativePath,
      sha256(fs.readFileSync(path.join(repoRoot, relativePath))),
    ])
  );
}

describePilot("Phase 257.7 activity pilot", () => {
  test.describe.configure({ timeout: 180_000 });

  test("257.7 activity pilot follows the emitted event link and records a matched capture", async (
    { page, request },
    testInfo
  ) => {
    const stage = process.env.ACCRUE_PHASE2577_CAPTURE_STAGE || "after";
    expect(["before", "after"]).toContain(stage);
    expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
    page.setDefaultTimeout(10_000);
    page.setDefaultNavigationTimeout(10_000);

    const repoRoot = path.resolve(__dirname, "..");
    const outputRoot = path.resolve(
      repoRoot,
      process.env.PLAYWRIGHT_OUTPUT_DIR || "test-results"
    );
    const manifestPath = path.join(outputRoot, `${stage}-activity-manifest.json`);
    expect(fs.existsSync(manifestPath), "capture manifest path must be unused").toBe(false);

    const assetCaptures = [];
    page.on("response", (response) => {
      const requestType = response.request().resourceType();
      const url = new URL(response.url());
      if (
        !["script", "stylesheet"].includes(requestType) ||
        !url.pathname.startsWith("/billing/assets/")
      ) {
        return;
      }
      assetCaptures.push(
        response
          .body()
          .then((body) => ({
            type: requestType,
            path: url.pathname,
            status: response.status(),
            bytes: body.length,
            sha256: sha256(body),
          }))
          .catch((error) => ({
            type: requestType,
            path: url.pathname,
            status: response.status(),
            error: error.message,
          }))
      );
    });

    await reset(request);
    const fixture = await seed(request, "dashboard");
    const fixtureHash = sha256(JSON.stringify(stableValue(fixture)));
    const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], {
      cwd: repoRoot,
      encoding: "utf8",
    }).trim();

    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
    await page.setViewportSize({ width: 1280, height: 900 });
    await login(page, DASHBOARD_ROUTE);
    await waitForMountedSurface(page);
    await expect(page.locator("#accrue-admin-shell")).toHaveAttribute(
      "data-admin-profile",
      "accrue"
    );
    await expect(page.locator("html")).toHaveAttribute("data-admin-profile", "accrue");

    await selectTheme(page, "light");
    await page.reload();
    await waitForMountedSurface(page);
    await expect(page.locator("html")).toHaveAttribute("data-theme", "light");
    await expect(page.locator(".ax-page-header h1")).toHaveCSS("font-family", /Besley/);
    await expect(page.locator(".ax-timeline-item")).toHaveCount(1);

    const eventItem = page.locator(".ax-timeline-item").first();
    const eventLink = eventItem.locator(".ax-timeline-title-link");
    const eventHref = await eventLink.getAttribute("href");
    const eventId = String(fixture.event_id);
    const customerId = String(fixture.customer_id);
    const eventUrl = new URL(eventHref, page.url());
    expect(eventUrl.pathname).toBe(`/billing/events/${eventId}`);
    expect(await eventItem.innerText()).toContain("Customer updated");
    expect(await eventItem.innerText()).toContain(customerId);
    await expect(eventItem.locator("time").first()).toHaveAttribute("datetime", /.+/);

    if (stage === "after") {
      expect(eventUrl.searchParams.get("return")).toBe(DASHBOARD_ROUTE);
    }

    const captures = [];
    const capture = async (name, scenario, selectors) => {
      const screenshotPath = testInfo.outputPath(`${stage}-${name}-light-1280x900.png`);
      expect(fs.existsSync(screenshotPath), "capture image path must be unused").toBe(false);
      const regions = {};
      for (const [key, selector] of Object.entries(selectors)) {
        const region = page.locator(selector).first();
        regions[key] = {
          visible: await region.isVisible(),
          text: (await region.innerText()).slice(0, 2_000),
          bounds: await region.boundingBox(),
        };
      }
      await page.screenshot({ path: screenshotPath, fullPage: true, animations: "disabled" });
      const url = new URL(page.url());
      captures.push({
        path: path.relative(repoRoot, screenshotPath),
        sha256: sha256(fs.readFileSync(screenshotPath)),
        route: `${url.pathname}${url.search}`,
        scenario,
        event_id: eventId,
        customer_id: customerId,
        viewport: page.viewportSize(),
        screenshot: "full page; capture viewport is 1280x900 CSS px",
        theme_preference: await page.evaluate(() => localStorage.getItem("accrue_theme")),
        theme_rendered: await page.locator("html").getAttribute("data-theme"),
        zoom: await page.evaluate(() => window.visualViewport?.scale || 1),
        brand: await settledBrand(page),
        event_time: await page
          .locator(name === "activity" ? ".ax-timeline-item time" : "#main-content time")
          .first()
          .getAttribute("datetime"),
        visible_regions: regions,
      });
    };

    await capture("activity", "dashboard fixture / current Recent activity job", {
      heading: ".ax-page-header",
      activity_item: ".ax-timeline-item",
      history_action: ".ax-home-section .ax-section-head a",
    });

    if (stage === "after") {
      await eventLink.focus();
      await expect(eventLink).toBeFocused();
      await eventLink.press("Enter");
    } else {
      await eventLink.click();
    }
    await waitForMountedSurface(page);
    await expect(page).toHaveURL(new RegExp(`/billing/events/${eventId}(?:\\?|$)`));
    await expect(page.locator("h1")).toHaveCount(1);
    const detailText = await page.locator("#main-content").innerText();
    expect(detailText).toContain("customer.updated");
    expect(detailText).toContain(customerId);
    expect(detailText).toContain("admin");
    expect(detailText).toContain("e2e_admin");
    await expect(page.locator("#main-content time").first()).toHaveAttribute("datetime", /.+/);
    const detailBrand = await settledBrand(page);
    expect(detailBrand.titleFont).toContain("Besley");
    expect(detailBrand.fontsReady).toBeTruthy();
    expect(detailBrand.marks.light.loaded).toBeTruthy();
    expect(detailBrand.marks.dark.loaded).toBeTruthy();

    const returnLink = page.locator("nav[aria-label='Breadcrumb'] a").first();
    if (stage === "after") {
      await expect(returnLink).toHaveText("Back to Recent activity");
      await expect(returnLink).toHaveAttribute("href", DASHBOARD_ROUTE);
    }
    await capture("event-detail", "dashboard activity / open stored event evidence", {
      page_title: "h1",
      event_facts: "#main-content",
      return_link: "nav[aria-label='Breadcrumb'] a",
    });

    if (stage === "after") {
      await returnLink.click();
      await waitForMountedSurface(page);
      await expect(page).toHaveURL(/\/billing\/?$/);
      await expect(page.locator(".ax-timeline-item")).toHaveCount(1);

      for (const theme of ["dark", "system", "light"]) {
        await selectTheme(page, theme);
        await page.reload();
        await waitForMountedSurface(page);
        await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
        const radio = page.getByRole("radio", { name: themeName(theme), exact: true });
        await expect(radio).toHaveAttribute("aria-checked", "true");
        const brand = await settledBrand(page);
        expect(brand.profile).toBe("accrue");
        expect(brand.shellProfile).toBe("accrue");
        expect(brand.fontsReady).toBeTruthy();
        expect(brand.titleFont).toContain("Besley");
        expect(brand.marks.light.loaded).toBeTruthy();
        expect(brand.marks.dark.loaded).toBeTruthy();
        expect(brand.componentStyles.activityText).toBeTruthy();
        expect(brand.componentStyles.navigationText).toBeTruthy();

        if (theme !== "light") {
          const themeEventLink = page.locator(".ax-timeline-title-link").first();
          const themeEventHref = await themeEventLink.getAttribute("href");
          if (theme === "dark") {
            expect(new URL(themeEventHref, page.url()).searchParams.get("return")).toBe(
              DASHBOARD_ROUTE
            );
          }
          await themeEventLink.click();
          await waitForMountedSurface(page);
          const themeDetailBrand = await settledBrand(page);
          expect(themeDetailBrand.themeMode).toBe(theme);
          expect(themeDetailBrand.titleFont).toContain("Besley");
          expect(themeDetailBrand.marks.light.loaded).toBeTruthy();
          expect(themeDetailBrand.marks.dark.loaded).toBeTruthy();
          await expect(page.getByRole("link", { name: "Back to Recent activity" })).toBeVisible();
          await page.getByRole("link", { name: "Back to Recent activity" }).click();
          await waitForMountedSurface(page);
          await expect(page).toHaveURL(/\/billing\/?$/);
        }
      }
    }

    const resolvedAssets = await Promise.all(assetCaptures);
    const assets = [...new Map(resolvedAssets.map((asset) => [`${asset.type}:${asset.path}`, asset])).values()];
    expect(assets.some((asset) => asset.type === "stylesheet" && asset.bytes > 0)).toBeTruthy();
    expect(assets.some((asset) => asset.type === "script" && asset.bytes > 0)).toBeTruthy();
    expect(assets.every((asset) => asset.status < 400 && !asset.error)).toBeTruthy();

    const manifest = {
      schema_version: 1,
      capture_stage: stage,
      source_revision: sourceRevision,
      source_hashes: readSourceHashes(repoRoot),
      fixture: {
        name: "dashboard",
        sha256: fixtureHash,
        event_id: eventId,
        customer_id: customerId,
        actor_type: "admin",
        actor_id: "e2e_admin",
      },
      brand_profile: "accrue",
      route: DASHBOARD_ROUTE,
      event_link_activation: stage === "after" ? "keyboard Enter" : "pointer click",
      viewport: { width: 1280, height: 900 },
      theme_at_capture: "light",
      browser_zoom: 1,
      assets,
      captures,
      theme_review:
        stage === "after"
          ? ["light", "dark", "system"].map((theme) => ({ theme, exercised: true }))
          : [],
    };
    fs.mkdirSync(outputRoot, { recursive: true, mode: 0o700 });
    fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, {
      encoding: "utf8",
      flag: "wx",
      mode: 0o600,
    });
    expect(captures).toHaveLength(2);
  });
});
