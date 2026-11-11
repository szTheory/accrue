const fs = require("fs");
const path = require("path");
const { test, expect } = require("@playwright/test");
const AxeBuilder = require("@axe-core/playwright").default;

const {
  assertStorybookAssetsLoaded,
  axeFailureDetails,
  discoverStorybookStoryUrls,
  setSettledThemeForScan,
  openStorybookPreviewRoute,
  storybookPreviewRoutes,
  writePhase200Evidence,
} = require("./phase200-storybook-helpers.js");

// This spec includes a high-volume catalog matrix. Keep diagnostics in the
// source-bound receipt and attach a screenshot/context on failure instead of
// retaining a multi-gigabyte trace for every scanned route.
test.use({ trace: "off" });

test.afterEach(async ({ page }, testInfo) => {
  if (testInfo.status === testInfo.expectedStatus) return;

  await testInfo.attach("failure-context.json", {
    body: JSON.stringify({
      title: testInfo.title,
      status: testInfo.status,
      expected_status: testInfo.expectedStatus,
      url: page.url(),
    }, null, 2),
    contentType: "application/json",
  });
  try {
    await testInfo.attach("failure-page.png", {
      body: await page.screenshot({ fullPage: true, animations: "disabled" }),
      contentType: "image/png",
    });
  } catch (error) {
    await testInfo.attach("failure-screenshot-error.txt", {
      body: error.message,
      contentType: "text/plain",
    });
  }
});

test.describe("Phase 200 rendered Storybook accessibility", () => {
  test("Storybook hook bootstrap provides a portal host before LiveView connects", async ({ page }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "Storybook bootstrap connection probe runs once");
    test.setTimeout(60_000);

    await seedAdminCatalogStorybook(page);
    await page.goto("/billing/dev/storybook/flows/connected_accounts");
    await page.waitForFunction(() => {
      const overlayRoot = document.querySelector("#ax-overlay-root");
      return overlayRoot !== null && document.querySelector(".phx-connected") !== null;
    }, undefined, { timeout: 15_000 });

    await expect(page.locator("#ax-overlay-root"), "Storybook exposes exactly one portal target").toHaveCount(1);
    await expect(page.locator("#ax-overlay-root")).toHaveAttribute("data-storybook-overlay-root", "");
    await expect(page.locator(".phx-connected")).toHaveCount(1);
    await expect(page.locator("#psb-story-live .psb-sandbox").first()).toBeVisible();
  });

  test("discovers mounted Storybook URLs from the DOM and scans settled light/dark modes", async ({
    page,
  }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "Phase 200 Storybook scan runs once");
    test.setTimeout(120_000);

    await page.emulateMedia({ reducedMotion: "reduce" });
    await seedAdminCatalogStorybook(page);

    const storyUrls = await discoverStorybookStoryUrls(page, {
      rootPath: "/billing/dev/storybook",
      loginPath: "/__e2e__/login",
    });

    expect(storyUrls.length, "Storybook scan should discover mounted story URLs").toBeGreaterThan(0);

    const evidenceRows = [];
    const failures = [];

    for (const storyUrl of storyUrls) {
      await page.goto(storyUrl);
      await assertStorybookAssetsLoaded(page, storyUrl);

      for (const theme of ["light", "dark"]) {
        await setSettledThemeForScan(page, theme);
        // Component and page stories carry their sandboxes in this document; group
        // stories carry them in preview routes that are opened one by one.
        const previewRoutes = await storybookPreviewRoutes(page);
        const targets = [];
        if ((await page.locator(".psb-sandbox").count()) > 0) {
          await expect(
            page.locator(".psb-sandbox").first(),
            `${storyUrl} should render Storybook content before axe scan`
          ).toBeVisible();
          targets.push({ surface: storyUrl, scanPage: page, owned: false });
        } else {
          expect(previewRoutes.length, `${storyUrl} should expose a sandbox or preview routes to scan`).toBeGreaterThan(0);
          for (const route of previewRoutes) {
            targets.push({
              surface: route,
              scanPage: await openStorybookPreviewRoute(page.context(), route, theme),
              owned: true,
            });
          }
        }

        const blocking = [];
        for (const target of targets) {
          const results = await new AxeBuilder({ page: target.scanPage })
            .include(".psb-sandbox")
            .withTags(["wcag2a", "wcag2aa"])
            .analyze();
          for (const violation of results.violations) {
            if (["critical", "serious"].includes(violation.impact)) {
              blocking.push({ violation, surface: target.surface });
            }
          }
          if (target.owned) await target.scanPage.close();
        }
        evidenceRows.push({
          story_url: storyUrl,
          theme,
          status: blocking.length === 0 ? "passed" : "failed",
          evidence_refs: [
            `playwright:admin-storybook-a11y-phase200:${testInfo.project.name}`,
            `storybook:${storyUrl}:${theme}`,
          ],
          violations: blocking.map(({ violation, surface }) =>
            axeFailureDetails(violation, { storyUrl: surface, theme })
          ),
        });

        for (const { violation, surface } of blocking) {
          failures.push(axeFailureDetails(violation, { storyUrl: surface, theme }));
        }
      }
    }

    writePhase200Evidence("storybook-a11y.json", evidenceRows);

    expect(
      evidenceRows,
      "evidence rows should include story URL, theme, status, and refs"
    ).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          story_url: expect.any(String),
          theme: expect.stringMatching(/^(light|dark)$/),
          status: expect.stringMatching(/^(passed|failed)$/),
          evidence_refs: expect.any(Array),
        }),
      ])
    );

    expect(failures, `axe violations:\n${failures.join("\n")}`).toEqual([]);
  });

  test("scans every customer and payment page tab at narrow, wide, and embedded widths", async ({
    page,
  }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "responsive page-story matrix runs once");
    test.setTimeout(240_000);
    await page.emulateMedia({ reducedMotion: "reduce" });
    await seedAdminCatalogStorybook(page);

    const discovered = await discoverStorybookStoryUrls(page, {
      rootPath: "/billing/dev/storybook",
      loginPath: "/__e2e__/login",
    });
    const pageStories = discovered.filter((storyUrl) => {
      const pathname = new URL(storyUrl, page.url()).pathname.replace(/\/$/, "");
      return pathname.endsWith("/pages/customer") || pathname.endsWith("/pages/payment");
    });
    expect(pageStories.map((storyUrl) => new URL(storyUrl, page.url()).pathname.split("/").pop()).sort()).toEqual([
      "customer",
      "payment",
    ]);

    const evidence = [];
    const failures = [];

    for (const storyUrl of pageStories) {
      await page.setViewportSize({ width: 320, height: 900 });
      await page.goto(storyUrl);
      const navigation = page.locator("#psb-story-live .psb-story-nav-form select");
      await expect(navigation, `${storyUrl}: page tabs are discoverable at mobile width`).toBeVisible();
      const tabs = await navigation.locator("option").evaluateAll((options) =>
        options
          .map((option) => ({ value: option.value, label: option.textContent.trim() }))
          .filter((option) => option.value.length > 0)
      );
      expect(tabs.length, `${storyUrl}: all navigation tabs are enumerated`).toBeGreaterThan(1);

      for (const tab of tabs) {
        for (const theme of ["light", "dark"]) {
          const directRoute = new URL(storyUrl, page.url());
          directRoute.searchParams.set("tab", tab.value);
          await page.setViewportSize({ width: 320, height: 900 });
          await page.goto(`${directRoute.pathname}${directRoute.search}`);
          await setSettledThemeForScan(page, theme);
          await expect(navigation, `${storyUrl} ${tab.value}: selected tab`).toHaveValue(tab.value);

          for (const widthCase of ["phone-320", "desktop-1280", "embedded-320"]) {
            if (widthCase === "desktop-1280") {
              await page.setViewportSize({ width: 1280, height: 900 });
            } else if (widthCase === "embedded-320") {
              await page.setViewportSize({ width: 1280, height: 900 });
              await page.locator(".psb-sandbox .ax-page").first().evaluate((content) => {
                content.style.inlineSize = "320px";
                content.style.maxInlineSize = "320px";
                content.style.marginInlineStart = "0";
              });
            }

            const geometry = await assertPageStoryContentFits(page, widthCase, storyUrl, tab.value);
            const results = await new AxeBuilder({ page })
              .include(".psb-sandbox")
              .withTags(["wcag2a", "wcag2aa"])
              .analyze();
            const blocking = results.violations.filter((violation) =>
              ["critical", "serious"].includes(violation.impact)
            );
            evidence.push({
              story_url: storyUrl,
              tab: tab.value,
              tab_label: tab.label,
              theme,
              width: widthCase,
              geometry,
              status: blocking.length === 0 ? "passed" : "failed",
              violations: blocking.map((violation) => axeFailureDetails(violation, { storyUrl, theme })),
            });
            failures.push(...blocking.map((violation) => axeFailureDetails(violation, { storyUrl, theme })));
          }
        }
      }
    }

    await testInfo.attach("customer-payment-page-story-responsive-a11y.json", {
      body: JSON.stringify(evidence, null, 2),
      contentType: "application/json",
    });
    expect(failures, `axe violations:\n${failures.join("\n")}`).toEqual([]);
  });

  test("source contract keeps Storybook discovery dynamic", () => {
    const helperPath = path.join(__dirname, "phase200-storybook-helpers.js");
    const helperSource = fs.readFileSync(helperPath, "utf8");

    expect(helperSource).toContain("a[href]");
    expect(helperSource).toContain("/dev/storybook");
    expect(helperSource).not.toMatch(/\b(?:30|42|8)\b/);
  });

  test.describe("high-volume catalog matrix", () => {
    test("renders every catalog entry state across themes and responsive boundaries with a source-bound receipt", async ({
      page,
    }, testInfo) => {
      test.skip(testInfo.project.name !== "chromium-desktop", "catalog matrix runs once in the desktop project");
      // The full 1,860-group scan reached 1,671 groups at 15 minutes locally.
      // Allow its measured ~17-minute runtime plus margin without dropping rows.
      test.setTimeout(1_200_000);

      const crypto = require("crypto");
      const repoRoot = path.resolve(__dirname, "..", "..");
      const phaseDir = path.join(
        repoRoot,
        ".planning",
        "phases",
        "256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook"
      );
      const catalogPath = path.join(phaseDir, "256.1-CATALOG.json");
      const catalogBytes = fs.readFileSync(catalogPath);
      const catalog = JSON.parse(catalogBytes.toString("utf8"));
      const outputDir = path.resolve(__dirname, "..", process.env.PLAYWRIGHT_OUTPUT_DIR || "test-results");
      const receiptPath = path.join(outputDir, "admin-catalog-browser-receipt.json");
      const measurementsName = "admin-catalog-rendered-cases.json";
      const measurementsPath = path.join(outputDir, measurementsName);
      const startedAt = process.env.ADMIN_CATALOG_LANE_STARTED_AT || new Date().toISOString();
      const producingCommand =
        process.env.ADMIN_CATALOG_PRODUCING_COMMAND || "npm run phase200:storybook";
      const runId = crypto.randomUUID();
      const themes = ["light", "dark"];
      const widths = [
        { name: "viewport-320", viewport: 320 },
        { name: "viewport-321", viewport: 321 },
        { name: "viewport-1280", viewport: 1280 },
        { name: "embedded-320", viewport: 1280, container: 320 },
        { name: "embedded-321", viewport: 1280, container: 321 },
      ];
      const tierFolders = [
        ["Primitive", "Primitive", "components"],
        ["Pattern", "Pattern", "groups"],
        ["Area", "Area", "areas"],
        ["Screen", "Screen", "pages"],
        ["Flow", "Flow", "flows"],
      ];

      function sha256(bytes) {
        return crypto.createHash("sha256").update(bytes).digest("hex");
      }

      function sourceDigestSet() {
        const paths = new Set([
          ...Object.keys(catalog.source_file_digests || {}),
          "accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js",
          "accrue_admin/e2e/phase200-storybook-helpers.js",
          "accrue_admin/assets/js/storybook_hooks.js",
          "accrue_admin/deps/phoenix_storybook/lib/phoenix_storybook/templates/layout/root.html.heex",
          "accrue_admin/mix.lock",
          "accrue_admin/package-lock.json",
          "accrue_admin/priv/static/storybook.css",
          "accrue_admin/priv/static/storybook.js",
          "accrue_admin/test/support/admin_catalog_test_fixtures.ex",
          "accrue_admin/test/support/admin_catalog_router_fixtures.ex",
          "accrue_admin/test/support/e2e_fixtures.ex",
          "accrue_admin/test/support/e2e_plug.ex",
          "storybook/_support/admin_catalog_story.ex",
          "storybook/_support/subscription_page_scenarios.ex",
        ]);
        for (const entry of catalog.entries || []) {
          for (const reference of [...(entry.source_refs || []), ...(entry.evidence || []).flatMap((item) => item.source_refs || [])]) {
            if (reference.path) paths.add(reference.path);
          }
          for (const story of [...(entry.story_refs || []), ...(entry.discovered_story_refs || [])]) {
            paths.add(story);
          }
          for (const state of entry.state_matrix || []) {
            if (state.source) paths.add(state.source);
            if (state.story) paths.add(state.story);
          }
        }
        const supportDir = path.join(repoRoot, "accrue_admin", "storybook", "_support");
        for (const name of fs.readdirSync(supportDir)) {
          if (/^admin_catalog_.*scenarios\.ex$/.test(name)) {
            paths.add(path.posix.join("storybook", "_support", name));
          }
        }
        return [...paths].sort();
      }

      function sourceDigests() {
        const values = {};
        for (const relative of sourceDigestSet()) {
          const absolute = path.resolve(repoRoot, relative);
          const insideRepo = absolute !== repoRoot && absolute.startsWith(repoRoot + path.sep);
          const appRelative = path.resolve(repoRoot, "accrue_admin", relative);
          const resolved = insideRepo && fs.existsSync(absolute) ? absolute : appRelative;
          const resolvedInsideRepo = resolved !== repoRoot && resolved.startsWith(repoRoot + path.sep);
          values[relative] = resolvedInsideRepo && fs.existsSync(resolved) ? sha256(fs.readFileSync(resolved)) : "missing";
        }
        return values;
      }

      function storyRoute(storyRef) {
        const withoutPrefix = storyRef.replace(/^storybook\//, "").replace(/\.story\.exs$/, "");
        return "/billing/dev/storybook/" + withoutPrefix;
      }

      function mountedStoryRoute(href, base) {
        const pathname = new URL(href, base).pathname.replace(/\/$/, "");
        if (pathname === "/dev/storybook" || pathname.startsWith("/dev/storybook/")) {
          return "/billing/dev/storybook" + pathname.slice("/dev/storybook".length);
        }
        return pathname;
      }

      function expectedPairs() {
        const pairs = [];
        const nonApplicable = [];
        for (const entry of catalog.entries) {
          const applicable = new Map();
          for (const state of entry.state_matrix || []) {
            if (state.applicable) {
              if (!applicable.has(state.name)) applicable.set(state.name, state);
            } else {
              nonApplicable.push({
                entry_id: entry.id,
                state: state.name,
                reason: state.reason,
                source: state.source,
                story: state.story,
              });
            }
          }
          for (const [state, stateRow] of applicable) {
            pairs.push({
              entry_id: entry.id,
              tier: entry.tier,
              state,
              story_ref: stateRow.story || (entry.story_refs && entry.story_refs[0]) || "",
              source_refs: entry.source_refs || [],
            });
          }
        }
        pairs.sort((a, b) =>
          (a.entry_id + "/" + a.state).localeCompare(b.entry_id + "/" + b.state)
        );
        nonApplicable.sort((a, b) =>
          (a.entry_id + "/" + a.state + "/" + a.source + "/" + a.story + "/" + a.reason).localeCompare(
            b.entry_id + "/" + b.state + "/" + b.source + "/" + b.story + "/" + b.reason
          )
        );
        return { pairs, nonApplicable };
      }

      function pairKey(entryId, state) {
        return entryId + "\u0000" + state;
      }

      async function visibleCatalogPairs(targetPage) {
        return targetPage.evaluate(() => {
          const visible = (element) => {
            const rect = element.getBoundingClientRect();
            const style = window.getComputedStyle(element);
            return rect.width > 0 && rect.height > 0 && style.display !== "none" && style.visibility !== "hidden";
          };
          const pairs = [
            ...[...document.querySelectorAll("[data-catalog-entry][data-catalog-state]")]
              .filter(visible)
              .map((element) => ({
                entry_id: element.getAttribute("data-catalog-entry"),
                state: element.getAttribute("data-catalog-state"),
              })),
            ...[...document.querySelectorAll("[data-flow-entry][data-flow-state]")]
              .filter(visible)
              .map((element) => ({
                entry_id: element.getAttribute("data-flow-entry"),
                state: element.getAttribute("data-flow-state"),
              })),
          ];
          for (const family of document.querySelectorAll("[data-storybook-family]")) {
            if (!visible(family)) continue;
            const entryId = "primitive." + family.getAttribute("data-storybook-family");
            for (const state of family.querySelectorAll("[data-storybook-state]")) {
              if (visible(state)) pairs.push({ entry_id: entryId, state: state.getAttribute("data-storybook-state") });
            }
          }
          for (const group of document.querySelectorAll("[data-component-group]")) {
            if (!visible(group)) continue;
            const entryId = "pattern.group." + group.getAttribute("data-component-group");
            for (const state of group.querySelectorAll("[data-group-state]")) {
              if (visible(state)) pairs.push({ entry_id: entryId, state: state.getAttribute("data-group-state") });
            }
          }
          return pairs;
        });
      }

      async function visibleStoryLinks(targetPage, scope = null) {
        const links = scope ? scope.locator("a[href]") : targetPage.locator("a[href]");
        return links.evaluateAll((links) =>
          links
            .filter((link) => {
              const rect = link.getBoundingClientRect();
              const style = window.getComputedStyle(link);
              return rect.width > 0 && rect.height > 0 && style.display !== "none" && style.visibility !== "hidden";
            })
            .map((link) => link.getAttribute("href"))
            .filter(Boolean)
        );
      }

      const { pairs, nonApplicable } = expectedPairs();
      const digestValues = sourceDigests();
      const catalogDigest = sha256(catalogBytes);
      const digestMismatches = Object.entries(catalog.source_file_digests || {})
        .filter(([sourcePath, expected]) => digestValues[sourcePath] !== expected)
        .map(([sourcePath, expected]) => ({
          path: sourcePath,
          catalog_digest: expected,
          current_digest: digestValues[sourcePath] || "missing",
        }));
      const rows = [];
      const failures = [];
      const openFindings = [];
      const pairsByStory = new Map();
      const routeForPair = new Map();
      const nativeStoryTabs = {};
      const browserDiagnostics = {
        console_errors: [],
        page_errors: [],
        failed_requests: [],
        failed_responses: [],
        script_responses: [],
        websockets: [],
      };
      let axeScanCount = 0;
      let axeTargetCount = 0;
      page.on("console", (message) => {
        if (message.type() === "error") browserDiagnostics.console_errors.push(message.text().slice(0, 500));
      });
      page.on("pageerror", (error) => browserDiagnostics.page_errors.push(error.message.slice(0, 500)));
      page.on("requestfailed", (request) => {
        browserDiagnostics.failed_requests.push({
          method: request.method(),
          url: new URL(request.url()).pathname,
          error: (request.failure()?.errorText || "unknown failure").slice(0, 250),
        });
      });
      page.on("response", (response) => {
        if (response.request().resourceType() === "script") {
          browserDiagnostics.script_responses.push({
            status: response.status(),
            url: new URL(response.url()).pathname,
            content_type: response.headers()["content-type"] || "",
          });
        }
        if (response.status() >= 400) {
          browserDiagnostics.failed_responses.push({
            status: response.status(),
            url: new URL(response.url()).pathname,
          });
        }
      });
      page.on("websocket", (socket) => {
        const diagnostic = {
          path: new URL(socket.url()).pathname,
          socket_errors: [],
          sent_frames: 0,
          received_frames: 0,
          closed: false,
        };
        browserDiagnostics.websockets.push(diagnostic);
        socket.on("socketerror", (error) => diagnostic.socket_errors.push(error.slice(0, 250)));
        socket.on("framesent", () => diagnostic.sent_frames++);
        socket.on("framereceived", () => diagnostic.received_frames++);
        socket.on("close", () => {
          diagnostic.closed = true;
        });
      });

      for (const pair of pairs) {
        if (!pair.story_ref) {
          failures.push("Catalog entry " + pair.entry_id + "/" + pair.state + " has no story reference");
          continue;
        }
        const list = pairsByStory.get(pair.story_ref) || [];
        list.push(pair);
        pairsByStory.set(pair.story_ref, list);
      }

      fs.mkdirSync(outputDir, { recursive: true });
      await page.emulateMedia({ reducedMotion: "reduce" });
      await seedAdminCatalogStorybook(page);

      const discoveredStoryUrls = await discoverStorybookStoryUrls(page, {
        rootPath: "/billing/dev/storybook",
        loginPath: "/__e2e__/login",
      });
      if (discoveredStoryUrls.length === 0) failures.push("Native Storybook root discovery returned no story URLs");
      const rootRoute = "/billing/dev/storybook";
      const firstTierLabel = page.locator("#psb-sidebar").getByText(tierFolders[0][1], { exact: true }).first();
      await expect(firstTierLabel, "Storybook root navigation is rendered before folder inspection").toBeVisible();
      await expect(
        firstTierLabel.locator("xpath=ancestor::li[1]").locator("a[href]").first(),
        "the first Storybook tier has a navigable link"
      ).toBeVisible();
      const nativeFolderRoutes = {};
      const nativeStoryUrls = new Set(discoveredStoryUrls.map((url) => mountedStoryRoute(url, page.url())));
      for (const [tier, tierLabel, sourceFolder] of tierFolders) {
        const folderLabel = page.locator("#psb-sidebar").getByText(tierLabel, { exact: true }).first();
        const rootHasFolder = (await folderLabel.count()) > 0 && await folderLabel.isVisible();
        const folderItem = folderLabel.locator("xpath=ancestor::li[1]");
        nativeFolderRoutes[tier] = {
          folder: sourceFolder,
          label: tierLabel,
          navigation_root: rootRoute,
          linked_from_root: rootHasFolder,
          story_routes: [],
          required_story_routes: [],
        };
        if (!rootHasFolder) {
          failures.push("Native Storybook tier label is missing from the root navigation: " + tierLabel);
          continue;
        }
        const refs = catalog.entries
          .filter((entry) => entry.tier === tier)
          .flatMap((entry) => [...(entry.story_refs || []), ...(entry.discovered_story_refs || [])])
          .filter((storyRef) => storyRef.startsWith("storybook/" + sourceFolder + "/"));
        const expectedRoutes = [...new Set(refs.map(storyRoute))];
        nativeFolderRoutes[tier].required_story_routes = expectedRoutes;
        const tierLinks = await visibleStoryLinks(page, folderItem);
        const tierStoryUrls = new Set(tierLinks.map((href) => mountedStoryRoute(href, page.url())));
        nativeFolderRoutes[tier].story_routes = [...tierStoryUrls].sort();
        for (const href of tierStoryUrls) nativeStoryUrls.add(href);
        for (const expectedRoute of expectedRoutes) {
          if (!nativeStoryUrls.has(expectedRoute.replace(/\/$/, ""))) {
            failures.push("Native " + tier + " folder does not expose required story route " + expectedRoute);
          }
          if (!tierStoryUrls.has(expectedRoute.replace(/\/$/, ""))) {
            failures.push("Native " + tier + " folder does not expose required story route " + expectedRoute);
          }
          const rootDiscovered = discoveredStoryUrls.some(
            (url) => mountedStoryRoute(url, page.url()) === expectedRoute.replace(/\/$/, "")
          );
          if (!rootDiscovered) failures.push("DOM discovery did not return native Storybook route " + expectedRoute);
        }
      }

      for (const [storyRef, expectedOnStory] of pairsByStory) {
        const route = storyRoute(storyRef);
        try {
          if (!nativeStoryUrls.has(route.replace(/\/$/, ""))) {
            failures.push("Native Storybook discovery did not expose " + route + " for " + storyRef);
          }
          await page.goto(route);
          await page.locator("body").waitFor({ state: "attached" });
          await waitForStoryLiveView(page, route, browserDiagnostics);
          const rootPairs = await visibleCatalogPairs(page);
          for (const pair of rootPairs) {
            const matches = expectedOnStory.some(
              (expected) => pairKey(expected.entry_id, expected.state) === pairKey(pair.entry_id, pair.state)
            );
            if (matches) {
              const count = rootPairs.filter(
                (candidate) => pairKey(candidate.entry_id, candidate.state) === pairKey(pair.entry_id, pair.state)
              ).length;
              if (count > 1) {
                failures.push("Duplicate native Storybook marker " + pair.entry_id + "/" + pair.state + " on " + storyRef);
              }
              routeForPair.set(pairKey(pair.entry_id, pair.state), route);
            }
          }

          const selectorValues = await page
            .locator("#psb-story-live .psb-story-nav-form select option")
            .evaluateAll((options) => options.map((option) => option.value).filter((value) => value.length > 0));
          const linkValues = await page
            .locator('#psb-story-live nav a[phx-click="psb-set-tab"][phx-value-tab]')
            .evaluateAll((links) =>
              links
                .filter((link) => {
                  const rect = link.getBoundingClientRect();
                  const style = window.getComputedStyle(link);
                  return rect.width > 0 && rect.height > 0 && style.display !== "none" && style.visibility !== "hidden";
                })
                .map((link) => link.getAttribute("phx-value-tab"))
                .filter(Boolean)
            );
          const values = [...new Set([...selectorValues, ...linkValues])];
          nativeStoryTabs[storyRef] = values;
          for (const value of values) {
            const tabUrl = new URL(route, page.url());
            tabUrl.searchParams.set("tab", value);
            await page.goto(tabUrl.pathname + tabUrl.search);
            await waitForStoryLiveView(page, tabUrl.pathname + tabUrl.search, browserDiagnostics);
            const tabPairs = await visibleCatalogPairs(page);
            for (const pair of tabPairs) {
              const matches = expectedOnStory.some(
                (expected) => pairKey(expected.entry_id, expected.state) === pairKey(pair.entry_id, pair.state)
              );
              if (matches) {
                const count = tabPairs.filter(
                  (candidate) => pairKey(candidate.entry_id, candidate.state) === pairKey(pair.entry_id, pair.state)
                ).length;
                if (count > 1) {
                  failures.push(
                    "Duplicate native Storybook marker " + pair.entry_id + "/" + pair.state + " on " + storyRef + " tab " + value
                  );
                }
                routeForPair.set(pairKey(pair.entry_id, pair.state), tabUrl.pathname + tabUrl.search);
              }
            }
          }

          await page.goto(route);
          const previews = await storybookPreviewRoutes(page);
          for (const previewRoute of previews) {
            const previewPage = await openStorybookPreviewRoute(page.context(), previewRoute, "light");
            const previewPairs = await visibleCatalogPairs(previewPage);
            for (const pair of previewPairs) {
              if (expectedOnStory.some((expected) => pairKey(expected.entry_id, expected.state) === pairKey(pair.entry_id, pair.state))) {
                routeForPair.set(pairKey(pair.entry_id, pair.state), previewRoute);
              }
            }
            await previewPage.close();
          }
        } catch (error) {
          failures.push("Story route " + route + " for " + storyRef + " could not be enumerated: " + error.message);
        }
      }

      const pairsByRoute = new Map();
      for (const pair of pairs) {
        const route = routeForPair.get(pairKey(pair.entry_id, pair.state));
        if (!route) {
          for (const theme of themes) {
            for (const width of widths) {
              rows.push({
                entry_id: pair.entry_id,
                tier: pair.tier,
                state: pair.state,
                theme,
                width: width.name,
                source_refs: pair.source_refs,
                measured_property: {},
                result: "failed",
                error: "No visible Storybook marker found for " + pair.entry_id + "/" + pair.state + " from " + pair.story_ref,
              });
            }
          }
          continue;
        }
        const routePairs = pairsByRoute.get(route) || [];
        routePairs.push(pair);
        pairsByRoute.set(route, routePairs);
      }

      for (const [route, routePairs] of pairsByRoute) {
        for (const theme of themes) {
          let previewPage = null;
          let scanPage = page;
          let setupError = "";
          try {
            previewPage = route.includes("/iframe/")
              ? await openStorybookPreviewRoute(page.context(), route, theme)
              : null;
            scanPage = previewPage || page;
            if (!previewPage) await page.goto(route);
            await waitForStoryLiveView(scanPage, route, browserDiagnostics);
            await setSettledThemeForScan(scanPage, theme);
          } catch (error) {
            setupError = error.message;
          }
          for (const width of widths) {
            let widthSetupError = setupError;
            let axeByPair = new Map();
            if (!setupError) {
              try {
                await scanPage.setViewportSize({ width: width.viewport, height: 900 });
                await configureCatalogPairWidths(scanPage, routePairs, width);
                axeByPair = await scanCatalogAxeBatch(scanPage, routePairs, AxeBuilder);
                axeScanCount++;
                axeTargetCount += routePairs.length;
              } catch (error) {
                widthSetupError = error.message;
              }
            }
            for (const pair of routePairs) {
              const row = {
                entry_id: pair.entry_id,
                tier: pair.tier,
                state: pair.state,
                theme,
                width: width.name,
                source_refs: pair.source_refs,
                measured_property: {},
                result: "failed",
                error: "",
              };
              if (digestMismatches.length > 0) {
                row.error = "Catalog source digest mismatch: " + digestMismatches.map((item) => item.path).join(", ");
              } else if (widthSetupError) {
                row.error = widthSetupError;
              } else {
                try {
                  await scanCatalogTarget(
                    scanPage,
                    pair,
                    width,
                    selectorForPair(pair),
                    row,
                    theme,
                    axeByPair.get(pair.entry_id + "\u0000" + pair.state) || [],
                    expect,
                    true
                  );
                  if (!row.error) row.result = "passed";
                } catch (error) {
                  row.error = error.message;
                }
              }
              if (row.result !== "passed") {
                const rowKey = pair.entry_id + "/" + pair.state + "/" + theme + "/" + width.name;
                if (hasCompleteCatalogMeasurement(row)) {
                  openFindings.push({ row_key: rowKey, error: row.error });
                } else {
                  failures.push(rowKey + ": " + row.error);
                }
              }
              rows.push(row);
            }
          }
          if (previewPage) await previewPage.close();
        }
      }

      rows.sort((a, b) =>
        (a.entry_id + "/" + a.state + "/" + a.theme + "/" + a.width).localeCompare(
          b.entry_id + "/" + b.state + "/" + b.theme + "/" + b.width
        )
      );
      const rowsWithLocators = rows.map((row, index) => ({
        ...row,
        output_locator: { path: measurementsName, pointer: "/rows/" + index },
      }));
      openFindings.splice(
        0,
        openFindings.length,
        ...rowsWithLocators
          .filter((row) => row.result === "failed" && hasCompleteCatalogMeasurement(row))
          .map((row) => ({
            row_key: row.entry_id + "/" + row.state + "/" + row.theme + "/" + row.width,
            error: row.error,
            output_locator: row.output_locator,
          }))
      );
      const expectedCaseCount = pairs.length * themes.length * widths.length;
      const expectedAxeScanCount = pairsByRoute.size * themes.length * widths.length;
      const expectedAxeTargetCount = pairs.length * themes.length * widths.length;
      if (axeScanCount !== expectedAxeScanCount) {
        failures.push("Expected " + expectedAxeScanCount + " grouped axe scans, observed " + axeScanCount);
      }
      if (axeTargetCount !== expectedAxeTargetCount) {
        failures.push("Expected " + expectedAxeTargetCount + " axe-scoped catalog rows, observed " + axeTargetCount);
      }
      if (rowsWithLocators.length !== expectedCaseCount) {
        failures.push("Expected " + expectedCaseCount + " browser rows, observed " + rowsWithLocators.length);
      }
      if (rowsWithLocators.some((row) => !hasCompleteCatalogMeasurement(row))) {
        failures.push("One or more catalog rows did not reach the rendered marker, keyboard and axe measurement gates");
      }
      const measurementDocument = { schema_version: 1, run_id: runId, rows: rowsWithLocators };
      fs.writeFileSync(measurementsPath, JSON.stringify(measurementDocument, null, 2) + "\n");
      const finishedAt = new Date().toISOString();
      const receipt = {
        schema_version: 1,
        run_id: runId,
        producing_command: producingCommand,
        started_at: startedAt,
        finished_at: finishedAt,
        run_status:
          failures.length > 0 || rowsWithLocators.length !== expectedCaseCount
            ? "incomplete"
            : openFindings.length > 0
              ? "complete_with_findings"
              : "passed",
        source_file_digests: digestValues,
        catalog_snapshot_digest: catalogDigest,
        catalog_revision: catalog.revision,
        fixture_identity: {
          type: "deterministic synthetic Storybook scenarios",
          source_paths: Object.keys(digestValues).filter(
            (sourcePath) => /scenario/i.test(sourcePath) || sourcePath.endsWith("admin_catalog_test_fixtures.ex")
          ),
        },
        renderer_identity: {
          module: "AccrueAdmin.Storybook.AdminCatalogStory",
          entrypoint: "render/1",
          path: "storybook/_support/admin_catalog_story.ex",
          sha256: digestValues["storybook/_support/admin_catalog_story.ex"],
        },
        native_folder_routes: nativeFolderRoutes,
        native_story_tabs: nativeStoryTabs,
        browser_diagnostics: browserDiagnostics,
        expected_case_count: expectedCaseCount,
        axe_scan_count: axeScanCount,
        expected_axe_scan_count: expectedAxeScanCount,
        axe_scoped_catalog_row_count: axeTargetCount,
        expected_axe_scoped_catalog_row_count: expectedAxeTargetCount,
        non_applicable_state_rows: nonApplicable,
        rows: rowsWithLocators,
        open_findings: openFindings,
        output_files: [measurementsName],
        failures,
      };
      fs.writeFileSync(receiptPath, JSON.stringify(receipt, null, 2) + "\n");

      expect(
        ["passed", "complete_with_findings"],
        "Catalog browser receipt is incomplete:\n" + failures.slice(0, 60).join("\n")
      ).toContain(receipt.run_status);
    });
  });
});

function hasCompleteCatalogMeasurement(row) {
  const measured = row.measured_property;
  const geometry = measured && measured.geometry;
  return Boolean(
    measured &&
      measured.rendered === true &&
      geometry &&
      geometry.marker &&
      geometry.marker.entry_id === row.entry_id &&
      geometry.marker.state === row.state &&
      geometry.marker.tier === row.tier &&
      geometry.rendered_text_chars > 0 &&
      geometry.hostile_markup_nodes === 0 &&
      Array.isArray(measured.axe_critical_serious) &&
      measured.axe_critical_serious.length === 0 &&
      measured.keyboard &&
      typeof measured.keyboard.applicable === "boolean" &&
      typeof measured.keyboard.target_active === "boolean" &&
      typeof measured.keyboard.focus_visible === "boolean" &&
      typeof measured.keyboard.accessible_name === "string"
  );
}

function accessibleNameFromAriaSnapshot(snapshot) {
  const match = snapshot.trim().match(/^[-*]\s+[^\s]+\s+"((?:\\.|[^"\\])*)"/);
  if (!match) return "";
  try {
    return JSON.parse(`"${match[1]}"`).trim().replace(/\s+/g, " ");
  } catch (_error) {
    return match[1].trim().replace(/\s+/g, " ");
  }
}

function selectorForPair(pair) {
  if (pair.tier === "Flow") {
    return "[data-flow-entry=\"" + pair.entry_id + "\"][data-flow-state=\"" + pair.state + "\"]";
  }
  if (pair.tier === "Pattern") {
    const group = pair.entry_id.replace(/^pattern\.group\./, "");
    return "[data-component-group=\"" + group + "\"] [data-group-state=\"" + pair.state + "\"]";
  }
  if (pair.tier === "Primitive") {
    const family = pair.entry_id.replace(/^primitive\./, "");
    return "[data-storybook-family=\"" + family + "\"] [data-storybook-state=\"" + pair.state + "\"]";
  }
  return "[data-catalog-entry=\"" + pair.entry_id + "\"][data-catalog-state=\"" + pair.state + "\"]";
}

async function seedAdminCatalogStorybook(page) {
  await page.goto("/__e2e__/health");
  const result = await page.evaluate(async () => {
    const response = await fetch("/__e2e__/seed/admin-catalog-storybook", { method: "POST" });
    return { status: response.status, body: await response.json() };
  });
  expect(result.status, "the isolated E2E catalog seed route must succeed").toBe(200);
  expect(result.body).toEqual({
    ok: true,
    counts: {
      accounts: 9,
      charges: 3,
      coupons: 6,
      customers: 3,
      events: 4,
      invoices: 3,
      promotion_codes: 7,
      subscriptions: 3,
      webhooks: 5,
    },
  });
}

async function waitForStoryLiveView(page, route, browserDiagnostics) {
  try {
    await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
      timeout: 15_000,
    });
  } catch (error) {
    const dom = await page.evaluate(() => {
      const liveRoot = document.querySelector("#psb-story-live");
      const visibleAttributes = (element) =>
        element
          ? {
              tag: element.tagName.toLowerCase(),
              class: typeof element.className === "string" ? element.className : "",
              has_phx_session: element.hasAttribute("data-phx-session"),
              has_phx_static: element.hasAttribute("data-phx-static"),
              has_phx_main: element.hasAttribute("data-phx-main"),
              root_id_present: element.hasAttribute("data-phx-root-id"),
            }
          : null;
      return {
        url: location.pathname + location.search,
        ready_state: document.readyState,
        html_class: document.documentElement.className,
        body_class: document.body?.className || "",
        story_live: visibleAttributes(liveRoot),
        live_nodes: [...document.querySelectorAll("[class*='phx-']")]
          .slice(0, 20)
          .map((element) => visibleAttributes(element)),
        scripts: [...document.scripts]
          .map((script) => (script.src ? new URL(script.src, location.href).pathname : "inline"))
          .slice(0, 30),
        stylesheets: [...document.querySelectorAll("link[rel='stylesheet'][href]")]
          .map((link) => new URL(link.href, location.href).pathname)
          .slice(0, 30),
      };
    });
    const recent = (items) => items.slice(-20);
    const diagnostics = {
      dom,
      console_errors: recent(browserDiagnostics.console_errors),
      page_errors: recent(browserDiagnostics.page_errors),
      failed_requests: recent(browserDiagnostics.failed_requests),
      failed_responses: recent(browserDiagnostics.failed_responses),
      script_responses: recent(browserDiagnostics.script_responses),
      websockets: recent(browserDiagnostics.websockets),
    };
    throw new Error(
      "Phoenix LiveView did not connect for " +
        route +
        " within 15000ms; diagnostics=" +
        JSON.stringify(diagnostics) +
        "; wait error=" +
        error.message
    );
  }
}

async function configureCatalogPairWidths(page, pairs, width) {
  const configurations = pairs.map((pair) => ({
    selector: selectorForPair(pair),
    entry_id: pair.entry_id,
    state: pair.state,
  }));
  const errors = await page.evaluate(({ configurations, containerWidth }) => {
    const errors = [];
    for (const configuration of configurations) {
      const matches = document.querySelectorAll(configuration.selector);
      if (matches.length !== 1) {
        errors.push(
          configuration.entry_id + "/" + configuration.state + " matched " + matches.length + " catalog targets"
        );
        continue;
      }
      const element = matches[0];
      const root =
        element.closest(".ax-page") ||
        element.closest("[data-catalog-entry]") ||
        element.closest("[data-flow-entry]") ||
        element.closest("[data-component-group]") ||
        element.closest("[data-storybook-family]") ||
        element;
      root.style.inlineSize = containerWidth ? containerWidth + "px" : "";
      root.style.maxInlineSize = containerWidth ? containerWidth + "px" : "";
      root.style.marginInlineStart = containerWidth ? "0" : "";
      root.style.boxSizing = containerWidth ? "border-box" : "";
      if (containerWidth && Math.abs(root.getBoundingClientRect().width - containerWidth) > 1) {
        errors.push(configuration.entry_id + "/" + configuration.state + " did not reach the requested outer width " + containerWidth);
      }
    }
    return errors;
  }, { configurations, containerWidth: width.container || 0 });
  if (errors.length) throw new Error("Could not prepare catalog width: " + errors.join("; "));
}

async function scanCatalogAxeBatch(page, pairs, AxeBuilder) {
  const contexts = pairs.map((pair) => ({
    key: pair.entry_id + "\u0000" + pair.state,
    entry_id: pair.entry_id,
    state: pair.state,
    selector: selectorForPair(pair),
  }));
  const axeBuilder = new AxeBuilder({ page });
  for (const context of contexts) axeBuilder.include(context.selector);
  const results = await axeBuilder.withTags(["wcag2a", "wcag2aa"]).analyze();
  const blocking = results.violations
    .filter((violation) => ["critical", "serious"].includes(violation.impact))
    .flatMap((violation) =>
      violation.nodes.map((node) => ({
        id: violation.id,
        impact: violation.impact,
        help: violation.help,
        targets: node.target,
      }))
    );
  const assignment = await page.evaluate(({ contexts, blocking }) => {
    const roots = [];
    const errors = [];
    for (const context of contexts) {
      let matches;
      try {
        matches = document.querySelectorAll(context.selector);
      } catch (error) {
        errors.push(context.entry_id + "/" + context.state + " has invalid selector: " + error.message);
        continue;
      }
      if (matches.length !== 1) {
        errors.push(context.entry_id + "/" + context.state + " matched " + matches.length + " axe targets");
        continue;
      }
      roots.push({ key: context.key, root: matches[0] });
    }

    const findings = Object.fromEntries(contexts.map((context) => [context.key, []]));
    const unmapped = [];
    for (const issue of blocking) {
      const candidateElements = [];
      for (const selector of issue.targets || []) {
        try {
          const element = document.querySelector(selector);
          if (element) candidateElements.push(element);
        } catch (_error) {
          // Axe may emit a selector that is not valid in the current document context.
        }
      }
      const owningKeys = new Set();
      for (const element of candidateElements) {
        for (const { key, root } of roots) {
          if (root === element || root.contains(element)) owningKeys.add(key);
        }
      }
      if (owningKeys.size === 0) {
        unmapped.push({ id: issue.id, impact: issue.impact, help: issue.help, targets: issue.targets });
        continue;
      }
      for (const key of owningKeys) findings[key].push({ id: issue.id, impact: issue.impact, help: issue.help });
    }
    return { findings, errors, unmapped };
  }, { contexts, blocking });
  if (assignment.errors.length > 0) {
    throw new Error("Grouped axe target setup failed: " + assignment.errors.join("; "));
  }
  if (assignment.unmapped.length > 0) {
    throw new Error("Grouped axe found critical/serious issues outside attributable catalog rows: " + JSON.stringify(assignment.unmapped));
  }
  return new Map(contexts.map((context) => [context.key, assignment.findings[context.key] || []]));
}

async function scanCatalogTarget(page, pair, width, selector, row, theme, blocking, _expect, themeSettled = false) {
  if (!themeSettled) await setSettledThemeForScan(page, theme);
  const target = page.locator(selector).first();
  if (!(await target.isVisible())) throw new Error("Expected visible catalog marker " + pair.entry_id + "/" + pair.state + " at " + page.url());
  await target.evaluate((element) => {
    const catalogRoot =
      element.closest(".ax-page") ||
      element.closest("[data-catalog-entry]") ||
      element.closest("[data-flow-entry]") ||
      element.closest("[data-component-group]") ||
      element.closest("[data-storybook-family]") ||
      element;
    catalogRoot.style.inlineSize = "";
    catalogRoot.style.maxInlineSize = "";
    catalogRoot.style.marginInlineStart = "";
    catalogRoot.style.boxSizing = "";
  });
  if (width.container) {
    await target.evaluate((element, containerWidth) => {
      const catalogRoot =
        element.closest(".ax-page") ||
        element.closest("[data-catalog-entry]") ||
        element.closest("[data-flow-entry]") ||
        element.closest("[data-component-group]") ||
        element.closest("[data-storybook-family]") ||
        element;
      catalogRoot.style.inlineSize = containerWidth + "px";
      catalogRoot.style.maxInlineSize = containerWidth + "px";
      catalogRoot.style.marginInlineStart = "0";
      catalogRoot.style.boxSizing = "border-box";
    }, width.container);
  }
  const measured = await target.evaluate((element) => {
    const rect = element.getBoundingClientRect();
    const root =
      element.closest(".ax-page") ||
      element.closest("[data-catalog-entry]") ||
      element.closest("[data-flow-entry]") ||
      element.closest("[data-component-group]") ||
      element.closest("[data-storybook-family]") ||
      element;
    const rootRect = root.getBoundingClientRect();
      const family = element.closest("[data-storybook-family]")?.getAttribute("data-storybook-family");
      const group = element.closest("[data-component-group]")?.getAttribute("data-component-group");
      const flowEntry = element.getAttribute("data-flow-entry");
    const visible = (node) => {
      const nodeRect = node.getBoundingClientRect();
      const style = window.getComputedStyle(node);
      return nodeRect.width > 0 && nodeRect.height > 0 && style.display !== "none" && style.visibility !== "hidden";
    };
    const labelFor = (node) =>
      (node.getAttribute("aria-label") || node.getAttribute("title") || node.innerText || node.value || node.getAttribute("placeholder") || "")
        .trim()
        .replace(/\s+/g, " ")
        .slice(0, 160);
    const controls = [...element.querySelectorAll("a[href], button, input, select, textarea, [role='button'], [tabindex]:not([tabindex='-1'])")]
      .filter(visible)
      .map((node) => ({ tag: node.tagName.toLowerCase(), name: labelFor(node), disabled: node.disabled === true }));
    const statusWords = [...element.querySelectorAll("[data-status], [class*='status']")]
      .filter(visible)
      .map((node) => (node.innerText || node.getAttribute("aria-label") || "").trim())
      .filter(Boolean);
    const amounts = [...element.querySelectorAll("[data-amount], [class*='money'], [class*='amount']")]
      .filter(visible)
      .map((node) => (node.innerText || node.getAttribute("data-amount") || "").trim())
      .filter(Boolean);
    const overflowingElements = [root, ...root.querySelectorAll("*")]
      .filter(visible)
      .map((node) => {
        const nodeRect = node.getBoundingClientRect();
        const style = window.getComputedStyle(node);
        const scrollOverflow = Math.max(0, node.scrollWidth - node.clientWidth);
        const leftOverflow = Math.max(0, Math.round(rootRect.left - nodeRect.left));
        const rightOverflow = Math.max(0, Math.round(nodeRect.right - rootRect.right));
        return {
          tag: node.tagName.toLowerCase(),
          id: node.id || "",
          class: typeof node.className === "string" ? node.className : "",
          data_catalog_entry: node.getAttribute("data-catalog-entry"),
          data_component_group: node.getAttribute("data-component-group"),
          data_storybook_family: node.getAttribute("data-storybook-family"),
          width: Math.round(nodeRect.width),
          scroll_width: node.scrollWidth,
          client_width: node.clientWidth,
          scroll_overflow_px: scrollOverflow,
          left_overflow_px: leftOverflow,
          right_overflow_px: rightOverflow,
          overflow_x: style.overflowX,
          min_width: style.minWidth,
          text: (node.innerText || "").trim().replace(/\s+/g, " ").slice(0, 120),
          overflow_px: Math.max(scrollOverflow, leftOverflow, rightOverflow),
        };
      })
      .filter((node) => node.overflow_px > 1)
      .sort((left, right) => right.overflow_px - left.overflow_px)
      .slice(0, 10);
    return {
      marker: {
          entry_id:
            element.getAttribute("data-catalog-entry") ||
            flowEntry ||
            (group ? "pattern.group." + group : null) ||
            (family ? "primitive." + family : null),
          state:
            element.getAttribute("data-catalog-state") ||
            element.getAttribute("data-flow-state") ||
            element.getAttribute("data-group-state") ||
            element.getAttribute("data-storybook-state"),
          tier: element.getAttribute("data-catalog-tier") || (flowEntry ? "Flow" : group ? "Pattern" : family ? "Primitive" : null),
      },
      rendered_text_chars: (element.innerText || "").trim().length,
      viewport_width: window.innerWidth,
      container_width: Math.round(rootRect.width),
      container_overflow_px: Math.max(0, root.scrollWidth - root.clientWidth),
      viewport_overflow_px: Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth),
      marker_outside_container: rect.left < rootRect.left - 1 || rect.right > rootRect.right + 1,
      controls,
      status_words: statusWords,
      visible_amounts: amounts,
      overflowing_elements: overflowingElements,
      hostile_markup_nodes: element.querySelectorAll("script, iframe, object, embed").length,
    };
  });
  const missingControlNames = measured.controls.filter((control) => !control.name && !control.disabled);
  const focusable = target.locator("a[href]:visible, button:not([disabled]):visible, input:not([disabled]):visible, select:not([disabled]):visible, textarea:not([disabled]):visible, [tabindex]:not([tabindex='-1']):visible").first();
  let keyboard = { applicable: false, target_active: false, focus_visible: true, accessible_name: "" };
  if ((await focusable.count()) > 0) {
    await page.evaluate(() => {
      if (document.activeElement instanceof HTMLElement) document.activeElement.blur();
    });
    await focusable.evaluate((target) => {
      const candidates = Array.from(
        document.querySelectorAll(
          "a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]"
        )
      ).filter((element) => {
        const style = getComputedStyle(element);
        return (
          element.tabIndex >= 0 &&
          style.display !== "none" &&
          style.visibility !== "hidden" &&
          element.getClientRects().length > 0 &&
          !element.closest("[inert], [aria-hidden='true']")
        );
      });
      const positiveTabIndex = candidates
        .filter((element) => element.tabIndex > 0)
        .map((element, order) => ({ element, order }))
        .sort((a, b) => a.element.tabIndex - b.element.tabIndex || a.order - b.order)
        .map(({ element }) => element);
      const ordered = [...positiveTabIndex, ...candidates.filter((element) => element.tabIndex === 0)];
      const targetIndex = ordered.indexOf(target);
      const previous = ordered[targetIndex - 1];

      if (previous) {
        previous.focus();
      } else {
        document.body.setAttribute("tabindex", "-1");
        document.body.focus();
      }
    });
    await page.keyboard.press("Tab");

    const ariaSnapshot = await focusable.ariaSnapshot();
    keyboard = await focusable.evaluate((element) => {
      const active = document.activeElement === element;
      const style = getComputedStyle(element);
      const outlineVisible =
        style.outlineStyle !== "none" && Number.parseFloat(style.outlineWidth) > 0;
      const shadowVisible = style.boxShadow !== "none";

      return {
        applicable: true,
        target_active: active,
        focus_visible:
          active && element.matches(":focus-visible") && (outlineVisible || shadowVisible),
        accessible_name: "",
      };
    });
    keyboard.accessible_name = accessibleNameFromAriaSnapshot(ariaSnapshot).slice(0, 160);
    await page.evaluate(() => document.body.removeAttribute("tabindex"));
  }
  row.measured_property = {
    rendered: measured.rendered_text_chars > 0,
    geometry: measured,
    keyboard,
    axe_critical_serious: blocking,
    claim_limits: [
      "Static browser evidence does not establish mounted server authorization or scope authority.",
      "Synthetic Storybook fixtures do not establish provider outcomes, persisted mutations, or actor identity.",
      "Automated rendering does not measure operator comprehension or adopter fit.",
    ],
  };
  if (
    !row.measured_property.rendered ||
    measured.container_overflow_px > 1 ||
    measured.viewport_overflow_px > 1 ||
    measured.marker_outside_container ||
    measured.hostile_markup_nodes > 0 ||
    missingControlNames.length > 0 ||
    (keyboard.applicable && (!keyboard.target_active || !keyboard.focus_visible || !keyboard.accessible_name)) ||
    blocking.length > 0
  ) {
    row.error = JSON.stringify({
      geometry: measured,
      missingControlNames,
      keyboard,
      blockingAxeViolations: blocking.map(({ id, impact }) => ({ id, impact })),
    });
  }
}

async function assertPageStoryContentFits(page, widthCase, storyUrl, tab) {
  const sandbox = page.locator(".psb-sandbox").first();
  const pageRoot = sandbox.locator(".ax-page").first();
  await expect(sandbox, `${storyUrl} ${tab}: story sandbox renders`).toBeVisible();
  await expect(pageRoot, `${storyUrl} ${tab}: production page renderer has content`).toBeVisible();
  const customerRecordDetails = pageRoot.locator('[data-ax-drill-section="customer-record-details"]');
  if (await customerRecordDetails.count() && !(await customerRecordDetails.evaluate((element) => element.open))) {
    await customerRecordDetails.locator("summary").click();
  }

  const geometry = await page.evaluate(({ widthCase: currentWidthCase }) => {
    const sandboxElement = document.querySelector(".psb-sandbox");
    const pageElement = sandboxElement?.querySelector(".ax-page");
    if (!sandboxElement || !pageElement) return { missing: true };

    const pageRect = pageElement.getBoundingClientRect();
    const essential = [...pageElement.querySelectorAll(
      ".ax-summary-card, .ax-summary-list, .ax-detail-action-band, [data-ax-drill-section] > summary, [data-ax-lazy-json] > summary"
    )];
    const outside = essential
      .filter((element) => {
        const rect = element.getBoundingClientRect();
        return rect.left < pageRect.left - 1 || rect.right > pageRect.right + 1;
      })
      .map((element) => element.className || element.tagName);
    const copyControls = [...pageElement.querySelectorAll(".ax-id-badge[data-clipboard-text]")].map((button) => ({
      value: button.getAttribute("data-clipboard-text"),
      text: button.querySelector(".ax-id-badge-text")?.textContent?.trim(),
      rect: button.getBoundingClientRect().width,
      scrollWidth: button.scrollWidth,
      clientWidth: button.clientWidth,
    }));
    const text = (pageElement.innerText || "").trim();

    return {
      missing: false,
      viewportWidth: window.innerWidth,
      documentOverflow: document.documentElement.scrollWidth - document.documentElement.clientWidth,
      pageWidth: pageRect.width,
      outside,
      copyControls,
      hasReadableState: text.length > 0,
      embedded: currentWidthCase === "embedded-320",
    };
  }, { widthCase });

  expect(geometry.missing, `${storyUrl} ${tab}: page geometry exists`).toBe(false);
  expect(geometry.documentOverflow, `${storyUrl} ${tab} ${widthCase}: no viewport overflow`).toBeLessThanOrEqual(1);
  expect(geometry.outside, `${storyUrl} ${tab} ${widthCase}: essential detail controls fit`).toEqual([]);
  expect(geometry.hasReadableState, `${storyUrl} ${tab}: state text is readable`).toBe(true);
  expect(geometry.copyControls.length, `${storyUrl} ${tab}: exact copyable identity remains present`).toBeGreaterThan(0);
  for (const control of geometry.copyControls) {
    expect(control.rect, `${storyUrl} ${tab}: copy control is visible`).toBeGreaterThan(0);
    expect(control.text, `${storyUrl} ${tab}: displayed identity stays exact`).toBe(control.value);
    expect(control.scrollWidth, `${storyUrl} ${tab}: identity is not clipped`).toBeLessThanOrEqual(control.clientWidth + 1);
  }
  if (geometry.embedded) expect(geometry.pageWidth).toBeLessThanOrEqual(321);
  return geometry;
}
