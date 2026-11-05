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
});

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
