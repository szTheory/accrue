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
  "lib/accrue_admin/live/events_live.ex",
  "lib/accrue_admin/nav.ex",
  "lib/accrue_admin/copy.ex",
  "lib/accrue_admin/copy/billing_event.ex",
  "lib/accrue_admin/scoped_path.ex",
  "lib/accrue_admin/components/timeline.ex",
  "lib/accrue_admin/dev/admin_catalog/activity_development.ex",
  "storybook/_support/admin_catalog_activity_development_scenarios.ex",
  "../storybook/pages/activity_development.story.exs",
  "../storybook/flows/activity_development.story.exs",
  "test/accrue_admin/live/dashboard_live_test.exs",
  "test/accrue_admin/live/event_live_test.exs",
  "test/accrue_admin/copy/billing_event_test.exs",
  "test/accrue_admin/components/timeline_test.exs",
  "test/accrue_admin/components/display_components_test.exs",
  "test/accrue_admin/scoped_path_test.exs",
  "test/accrue_admin/dev/storybook_coverage_test.exs",
  "test/support/e2e_fixtures.ex",
  "e2e/admin-activity-phase2577.spec.js",
  "e2e/support/admin-visual-helpers.js",
  "assets/css/app.css",
  "priv/static/accrue_admin.css",
  "priv/static/storybook.css",
  "priv/static/storybook.js",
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
  const repositoryRoot = path.resolve(repoRoot, "..");
  return Object.fromEntries(
    SOURCE_FILES.map((relativePath) => [
      path.relative(repositoryRoot, path.resolve(repoRoot, relativePath)).split(path.sep).join("/"),
      sha256(fs.readFileSync(path.join(repoRoot, relativePath))),
    ])
  );
}

function readSourceDirtyManifest(sourceHashes, repositoryRoot) {
  return Object.fromEntries(
    Object.entries(sourceHashes).map(([relativePath, sourceHash]) => [
      relativePath,
      {
        sha256: sourceHash,
        git_status: execFileSync(
          "git",
          ["status", "--porcelain=v1", "--untracked-files=all", "--", relativePath],
          { cwd: repositoryRoot, encoding: "utf8" }
        ).trim(),
      },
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
    const repositoryRoot = path.resolve(repoRoot, "..");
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
    const sourceHashes = readSourceHashes(repoRoot);
    const sourceDirtyManifest = readSourceDirtyManifest(sourceHashes, repositoryRoot);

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
    const recordDetails = eventItem.locator(".ax-activity-record-details > summary");
    if (await recordDetails.count()) await recordDetails.click();
    expect(await eventItem.innerText()).toContain("Admin");
    expect(await eventItem.innerText()).toContain(customerId);
    await expect(page.locator(".ax-home-section .ax-section-head a")).toHaveText(
      "View full history in Audit Events"
    );
    await expect(eventItem.locator("time").first()).toHaveAttribute("datetime", /.+/);

    if (stage === "after") {
      expect(eventUrl.searchParams.get("return")).toBe(DASHBOARD_ROUTE);
    }

    const captures = [];
    const capture = async (name, scenario, selectors, identity) => {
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
        capture_id: identity.capture_id,
        case_id: identity.case_id,
        supplemental: identity.supplemental === true,
        supplemental_reason: identity.supplemental_reason || null,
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
        selected_region: identity.selected_region,
        purpose: identity.purpose,
      });
    };

    await capture("activity", "dashboard fixture / current Recent activity job", {
      heading: ".ax-page-header",
      activity_item: ".ax-timeline-item",
      history_action: ".ax-home-section .ax-section-head a",
    }, {
      capture_id: "257.7-mounted-activity-after-light-1280",
      case_id: "activity-development::screen.activity-development.dashboard::success::light::viewport-1280",
      selected_region: { id: "activity-heading-and-item", selector: ".ax-page", disclosure: "none" },
      purpose: "Visible event, subject, actor, time, and full-history purpose on the current mounted /billing route.",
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
    }, {
      capture_id: "257.7-mounted-event-detail-after-light-1280",
      case_id: null,
      supplemental: true,
      supplemental_reason: "Supplemental event-detail view of the mounted activity flow; it does not add a canonical Phase 257.7 case.",
      selected_region: { id: "event-detail-and-return", selector: "#main-content", disclosure: "none" },
      purpose: "Visible stored event identity and the validated scoped Recent activity return.",
    });

    expect(captures.find((entry) => entry.capture_id === "257.7-mounted-event-detail-after-light-1280")).toMatchObject({
      case_id: null,
      supplemental: true,
      supplemental_reason: expect.any(String),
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
      source_sha256: sourceHashes,
      source_dirty_manifest: sourceDirtyManifest,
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

  test("257.7 activity states shows the source-backed unknown actor with its event and time", async (
    { page, request },
    testInfo
  ) => {
    expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
    page.setDefaultTimeout(10_000);
    page.setDefaultNavigationTimeout(15_000);
    const repoRoot = path.resolve(__dirname, "..");
    const repositoryRoot = path.resolve(repoRoot, "..");
    const route = "/billing/dev/storybook/pages/activity_development?tab=screen_activity_development_dashboard_unknown_evidence";
    await reset(request);
    await seed(request, "admin-catalog-storybook");
    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
    await page.setViewportSize({ width: 1280, height: 900 });
    await login(page, route);
    await expect(page).toHaveURL(new RegExp("/billing/dev/storybook/pages/activity_development\\?tab=screen_activity_development_dashboard_unknown_evidence"));
    await waitForMountedSurface(page);
    const entry = page.locator('[data-catalog-entry="screen.activity-development.dashboard"][data-catalog-state="unknown_evidence"]');
    await expect(entry, "current source-backed unknown-actor production story").toBeVisible();
    const renderer = entry.locator("[data-catalog-production-renderer]");
    const shell = renderer.locator(".ax-shell");
    await expect(shell, "Accrue profile on the production-rendered story").toHaveAttribute(
      "data-admin-profile",
      "accrue"
    );
    await expect(renderer.getByRole("radio", { name: "System", exact: true })).toHaveAttribute(
      "aria-checked",
      "true"
    );
    expect(await page.evaluate(() => matchMedia("(prefers-color-scheme: light)").matches)).toBeTruthy();
    const item = renderer.locator(".ax-timeline-item").first();
    const actor = item.getByText("Unknown actor", { exact: true });
    const eventTime = item.locator("time").first();
    await expect(item).toBeVisible();
    await item.locator(".ax-activity-record-details > summary").click();
    await expect(item).toContainText("Unknown actor");
    await expect(item).toContainText("Invoice payment failed");
    await expect(actor).toBeVisible();
    await expect(eventTime).toBeVisible();

    const sourceRevision = execFileSync("git", ["rev-parse", "HEAD"], {
      cwd: repositoryRoot,
      encoding: "utf8",
    }).trim();
    const sourceHashes = readSourceHashes(repoRoot);
    const sourceDirtyManifest = readSourceDirtyManifest(sourceHashes, repositoryRoot);
    const screenshotPath = testInfo.outputPath("activity-unknown-actor-light-1280x900.png");
    await renderer.locator(".ax-timeline").screenshot({ path: screenshotPath, animations: "disabled" });
    const screenshot = fs.readFileSync(screenshotPath);
    const itemBounds = await item.boundingBox();
    const actorBounds = await actor.boundingBox();
    const visibleRegions = {
      activity_item: { visible: await item.isVisible(), text: (await item.innerText()).trim(), bounds: itemBounds },
      actor: { visible: await actor.isVisible(), text: (await actor.innerText()).trim(), bounds: actorBounds },
      time: { visible: await eventTime.isVisible(), text: (await eventTime.innerText()).trim(), bounds: await eventTime.boundingBox() },
    };
    const manifest = {
      schema_version: 1,
      capture_stage: "current-source-unknown-actor",
      source_revision: sourceRevision,
      source_sha256: sourceHashes,
      source_dirty_manifest: sourceDirtyManifest,
      brand_profile: "accrue",
      surface: "Phoenix Storybook production renderer; not mounted Admin authorization evidence",
      route,
      viewport: { width: 1280, height: 900 },
      theme: "light",
      zoom: await page.evaluate(() => window.visualViewport?.scale || 1),
      captures: [{
        capture_id: "257.7-storybook-unknown-actor-light-1280",
        case_id: "activity-development::screen.activity-development.dashboard::unknown_evidence::light::viewport-1280",
        path: path.relative(repositoryRoot, screenshotPath).split(path.sep).join("/"),
        sha256: sha256(screenshot),
        route,
        scenario: "Phoenix Storybook production-rendered unknown actor state",
        viewport: { width: 1280, height: 900 },
        theme_rendered: "light",
        zoom: await page.evaluate(() => window.visualViewport?.scale || 1),
        selected_region: { id: "unknown-actor-timeline-item", selector: ".ax-timeline", disclosure: "none" },
        purpose: "Shows the event title, recorded time, and explicit unknown actor in one visible production-rendered region.",
        brand: {
          profile: await shell.getAttribute("data-admin-profile"),
          theme_preference: await shell.getAttribute("data-theme"),
          theme_rendered: await page.evaluate(() => matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark"),
          title_font: await renderer.locator(".ax-page-header h1").evaluate((node) => getComputedStyle(node).fontFamily),
          activity_text: await item.locator(".ax-timeline-title-link").evaluate((node) => getComputedStyle(node).color),
          activity_surface: await item.locator(".ax-timeline-card").evaluate((node) => getComputedStyle(node).backgroundColor),
        },
        visible_regions: visibleRegions,
      }],
    };
    const manifestPath = testInfo.outputPath("activity-unknown-actor-manifest.json");
    fs.mkdirSync(path.dirname(manifestPath), { recursive: true, mode: 0o700 });
    fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, { flag: "wx", mode: 0o600 });
  });
});
