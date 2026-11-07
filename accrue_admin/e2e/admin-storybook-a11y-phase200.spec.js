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

test.use({ trace: "retain-on-failure" });

test.describe("Phase 200 rendered Storybook accessibility", () => {
  test("discovers mounted Storybook URLs from the DOM and scans settled light/dark modes", async ({
    page,
  }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "Phase 200 Storybook scan runs once");
    test.setTimeout(120_000);

    await page.emulateMedia({ reducedMotion: "reduce" });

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

  test("renders every catalog entry state across themes and responsive boundaries with a source-bound receipt", async ({
    page,
  }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "catalog matrix runs once in the desktop project");
    test.setTimeout(900_000);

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
      ["Primitive", "components"],
      ["Pattern", "groups"],
      ["Area", "areas"],
      ["Screen", "pages"],
      ["Flow", "flows"],
    ];

    function sha256(bytes) {
      return crypto.createHash("sha256").update(bytes).digest("hex");
    }

    function sourceDigestSet() {
      const paths = new Set([
        ...Object.keys(catalog.source_file_digests || {}),
        "accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js",
        "accrue_admin/e2e/phase200-storybook-helpers.js",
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
      const parts = withoutPrefix.split("/");
      const name = parts.pop().replace(/_/g, "-");
      return "/billing/dev/storybook/" + [...parts, name].join("/");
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
      return targetPage.locator("[data-catalog-entry][data-catalog-state]").evaluateAll((elements) =>
        elements
          .filter((element) => {
            const rect = element.getBoundingClientRect();
            const style = window.getComputedStyle(element);
            return rect.width > 0 && rect.height > 0 && style.display !== "none" && style.visibility !== "hidden";
          })
          .map((element) => ({
            entry_id: element.getAttribute("data-catalog-entry"),
            state: element.getAttribute("data-catalog-state"),
          }))
      );
    }

    async function visibleStoryLinks(targetPage) {
      return targetPage.locator("a[href]").evaluateAll((links) =>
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
    const pairsByStory = new Map();
    const routeForPair = new Map();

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
    await page.goto("/__e2e__/health");
    const seedResult = await page.evaluate(async () => {
      const response = await fetch("/__e2e__/seed/admin-catalog-storybook", { method: "POST" });
      return { status: response.status, body: await response.json() };
    });
    expect(seedResult.status, "the isolated E2E catalog seed route must succeed").toBe(200);
    expect(seedResult.body).toEqual({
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

    const discoveredStoryUrls = await discoverStorybookStoryUrls(page, {
      rootPath: "/billing/dev/storybook",
      loginPath: "/__e2e__/login",
    });
    const rootRoute = "/billing/dev/storybook";
    await page.goto(rootRoute);
    const rootLinks = await visibleStoryLinks(page);
    const nativeFolderRoutes = {};
    for (const [tier, folder] of tierFolders) {
      const route = rootRoute + "/" + folder;
      const rootHasFolder = rootLinks.some((href) => {
        const pathname = new URL(href, page.url()).pathname.replace(/\/$/, "");
        return pathname.endsWith("/" + folder);
      });
      nativeFolderRoutes[tier] = { folder, route, linked_from_root: rootHasFolder };
      if (!rootHasFolder) failures.push("Native " + tier + " folder link is missing from " + rootRoute + ": " + route);
      await page.goto(route);
      const tierLinks = await visibleStoryLinks(page);
      const refs = catalog.entries
        .filter((entry) => entry.tier === tier)
        .flatMap((entry) => [...(entry.story_refs || []), ...(entry.discovered_story_refs || [])]);
      const expectedRoutes = [...new Set(refs.map(storyRoute))];
      for (const expectedRoute of expectedRoutes) {
        const linked = tierLinks.some((href) => {
          const pathname = new URL(href, page.url()).pathname.replace(/\/$/, "");
          return pathname === expectedRoute.replace(/\/$/, "");
        });
        if (!linked && !discoveredStoryUrls.some((url) => url.replace(/\/$/, "") === expectedRoute.replace(/\/$/, ""))) {
          failures.push("Native " + tier + " folder does not expose required story route " + expectedRoute);
        }
      }
    }

    for (const [storyRef, expectedOnStory] of pairsByStory) {
      const route = storyRoute(storyRef);
      try {
        await page.goto(route);
        await page.locator("body").waitFor();
        const rootPairs = await visibleCatalogPairs(page);
        for (const pair of rootPairs) {
          if (expectedOnStory.some((expected) => pairKey(expected.entry_id, expected.state) === pairKey(pair.entry_id, pair.state))) {
            routeForPair.set(pairKey(pair.entry_id, pair.state), route);
          }
        }

        const nav = page.locator("#psb-story-live .psb-story-nav-form select").first();
        if ((await nav.count()) > 0) {
          const values = await nav.locator("option").evaluateAll((options) =>
            options.map((option) => option.value).filter((value) => value.length > 0)
          );
          for (const value of values) {
            const tabUrl = new URL(route, page.url());
            tabUrl.searchParams.set("tab", value);
            await page.goto(tabUrl.pathname + tabUrl.search);
            const tabPairs = await visibleCatalogPairs(page);
            for (const pair of tabPairs) {
              if (expectedOnStory.some((expected) => pairKey(expected.entry_id, expected.state) === pairKey(pair.entry_id, pair.state))) {
                routeForPair.set(pairKey(pair.entry_id, pair.state), tabUrl.pathname + tabUrl.search);
              }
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

    for (const pair of pairs) {
      const route = routeForPair.get(pairKey(pair.entry_id, pair.state));
      for (const theme of themes) {
        for (const width of widths) {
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
          } else if (!route) {
            row.error = "No visible Storybook marker found for " + pair.entry_id + "/" + pair.state + " from " + pair.story_ref;
          } else {
            try {
              await page.setViewportSize({ width: width.viewport, height: 900 });
              if (route.indexOf("/preview") >= 0) {
                const previewPage = await openStorybookPreviewRoute(page.context(), route, theme);
                await previewPage.setViewportSize({ width: width.viewport, height: 900 });
                await scanCatalogTarget(previewPage, pair, width, selectorForPair(pair), row, theme, AxeBuilder, expect);
                await previewPage.close();
              } else {
                await page.goto(route);
                await scanCatalogTarget(page, pair, width, selectorForPair(pair), row, theme, AxeBuilder, expect);
              }
              if (!row.error) row.result = "passed";
            } catch (error) {
              row.error = error.message;
            }
          }
          if (row.result !== "passed") failures.push(pair.entry_id + "/" + pair.state + "/" + theme + "/" + width.name + ": " + row.error);
          rows.push(row);
        }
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
    const expectedCaseCount = pairs.length * themes.length * widths.length;
    if (rowsWithLocators.length !== expectedCaseCount) {
      failures.push("Expected " + expectedCaseCount + " browser rows, observed " + rowsWithLocators.length);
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
      run_status: failures.length === 0 && rowsWithLocators.length === expectedCaseCount ? "passed" : "incomplete",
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
      expected_case_count: expectedCaseCount,
      non_applicable_state_rows: nonApplicable,
      rows: rowsWithLocators,
      output_files: [measurementsName],
      failures,
    };
    fs.writeFileSync(receiptPath, JSON.stringify(receipt, null, 2) + "\n");

    expect(
      receipt.run_status,
      "Catalog browser receipt is incomplete:\n" + failures.slice(0, 60).join("\n")
    ).toBe("passed");
  });
});

function selectorForPair(pair) {
  return "[data-catalog-entry=\"" + pair.entry_id + "\"][data-catalog-state=\"" + pair.state + "\"]";
}

async function scanCatalogTarget(page, pair, width, selector, row, theme, AxeBuilder) {
  await setSettledThemeForScan(page, theme);
  const target = page.locator(selector).first();
  if (!(await target.isVisible())) throw new Error("Expected visible catalog marker " + pair.entry_id + "/" + pair.state + " at " + page.url());
  if (width.container) {
    await target.evaluate((element, containerWidth) => {
      const pageRoot = element.closest(".ax-page") || element;
      pageRoot.style.inlineSize = containerWidth + "px";
      pageRoot.style.maxInlineSize = containerWidth + "px";
      pageRoot.style.marginInlineStart = "0";
    }, width.container);
  }
  const measured = await target.evaluate((element) => {
    const rect = element.getBoundingClientRect();
    const root = element.closest(".ax-page") || element;
    const rootRect = root.getBoundingClientRect();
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
    return {
      marker: {
        entry_id: element.getAttribute("data-catalog-entry"),
        state: element.getAttribute("data-catalog-state"),
        tier: element.getAttribute("data-catalog-tier"),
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
      hostile_markup_nodes: element.querySelectorAll("script, iframe, object, embed").length,
    };
  });
  const missingControlNames = measured.controls.filter((control) => !control.name && !control.disabled);
  const focusable = target.locator("a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex='-1'])").first();
  let keyboard = { applicable: false, focus_visible: true, accessible_name: "" };
  if ((await focusable.count()) > 0) {
    await focusable.focus();
    await page.keyboard.press("Tab");
    keyboard = await page.evaluate(() => {
      const element = document.activeElement;
      if (!element || element === document.body) return { applicable: true, focus_visible: false, accessible_name: "" };
      const rect = element.getBoundingClientRect();
      const name = element.getAttribute("aria-label") || element.innerText || element.value || element.getAttribute("title") || "";
      return {
        applicable: true,
        focus_visible: rect.width > 0 && rect.height > 0,
        accessible_name: name.trim().replace(/\s+/g, " ").slice(0, 160),
      };
    });
  }
  const axe = await new AxeBuilder({ page })
    .include(selector)
    .withTags(["wcag2a", "wcag2aa"])
    .analyze();
  const blocking = axe.violations.filter((violation) => ["critical", "serious"].includes(violation.impact));
  row.measured_property = {
    rendered: measured.rendered_text_chars > 0,
    geometry: measured,
    keyboard,
    axe_critical_serious: blocking.map((violation) => ({ id: violation.id, impact: violation.impact, help: violation.help })),
    claim_limits: [
      "Static rendering and keyboard/accessibility checks do not establish mounted authorization or server-owned scope.",
      "Synthetic fixtures do not establish provider outcomes, persisted mutations, or actor identity.",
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
    (keyboard.applicable && (!keyboard.focus_visible || !keyboard.accessible_name)) ||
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
