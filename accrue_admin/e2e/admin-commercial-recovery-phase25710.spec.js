const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");
const { execFileSync } = require("node:child_process");

const { test, expect } = require("@playwright/test");
const { discoverStorybookStoryUrls, setSettledThemeForScan } = require("./phase200-storybook-helpers");
const { login, reset, seed } = require("./support/admin-visual-helpers");

const REPO_ROOT = path.resolve(__dirname, "../..");
const PHASE_DIR = ".planning/phases/257.10-commercial-coupon-and-promotion-code-recovery";
const EVIDENCE_ROOT = path.join(REPO_ROOT, PHASE_DIR, "evidence");
const captureStage = process.env.ACCRUE_PHASE25710_CAPTURE_STAGE;
const expectCorrection = process.env.ACCRUE_PHASE25710_TDD_RED === "1";
const expectMissingCorrection = process.env.ACCRUE_PHASE25710_TDD_MISSING_RED === "1";
const laneNonce = process.env.PHASE252_E2E_NONCE;
const COUPON_ID = "273cb01c-4f41-4286-8039-96dcad937b29";
const ANNUAL_CODE_ID = "3bbc0c5a-3acb-4c54-be1d-0a420e71b5e3";
const UNLINKED_CODE_ID = "3cbac876-bb07-4897-88e7-4583018f2b7d";
const BOUNDARY_CODE_ID = "40e4166a-308b-4399-a388-3f1410612a25";
const DUPLICATE_CODE_ID = "4d4248aa-5021-4f5a-ad2a-16ed5f505dac";
const DUPLICATE_CODE_PEER_ID = "519491d4-c2a6-4339-b600-7e2b3dd58ac9";
const LONG_CODE_FRAGMENT = "phase256-commercial-code";
const STORY_ROUTE = "/billing/dev/storybook/pages/commercial";
const STORY_ROOT = "/billing/dev/storybook";
const COLLECTION_ENTRY = "screen.coupon.collection";
const DETAIL_ENTRY = "screen.coupon.detail";
const sourcePaths = [
  "accrue_admin/e2e/admin-commercial-recovery-phase25710.spec.js",
  "accrue_admin/e2e/phase200-storybook-helpers.js",
  "accrue_admin/e2e/support/admin-visual-helpers.js",
  "accrue_admin/lib/accrue_admin/live/coupons_live.ex",
  "accrue_admin/lib/accrue_admin/live/coupon_live.ex",
  "accrue_admin/lib/accrue_admin/live/promotion_codes_live.ex",
  "accrue_admin/lib/accrue_admin/live/promotion_code_live.ex",
  "accrue_admin/lib/accrue_admin/queries/promotion_codes.ex",
  "accrue_admin/lib/accrue_admin/copy/coupon.ex",
  "accrue_admin/lib/accrue_admin/copy/promotion_code.ex",
  "accrue_admin/lib/accrue_admin/scoped_path.ex",
  "accrue_admin/lib/accrue_admin/components/app_shell.ex",
  "accrue_admin/lib/accrue_admin/components/data_table.ex",
  "accrue_admin/lib/accrue_admin/components/filter_chip_bar.ex",
  "accrue_admin/storybook/_support/admin_catalog_commercial_scenarios.ex",
  "accrue_admin/storybook/_support/admin_catalog_story.ex",
  "storybook/pages/commercial.story.exs",
  "accrue_admin/assets/css/app.css",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/priv/static/accrue_admin.css",
  "accrue_admin/priv/static/storybook.css",
];

test.use({ trace: "off" });

if (!["before", "after", "tdd-missing"].includes(captureStage)) {
  throw new Error("Set ACCRUE_PHASE25710_CAPTURE_STAGE=before|after|tdd-missing");
}

if (!laneNonce) {
  throw new Error("The isolated admin-test lane must supply PHASE252_E2E_NONCE");
}

test("257.10 coupon pilot - records matching identity, terms, recovery, and return evidence", async (
  { page, request },
  testInfo
) => {
  test.setTimeout(120_000);
  const runDir = path.join(EVIDENCE_ROOT, `coupon-${captureStage}-${laneNonce}`);
  if (fs.existsSync(runDir)) throw new Error(`Refusing to replace immutable evidence: ${runDir}`);
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(runDir, { recursive: false });

  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
  await reset(request);
  const seeded = await seed(request, "admin-catalog-storybook");

  const storyUrls = await discoverStorybookStoryUrls(page, {
    rootPath: STORY_ROOT,
    loginPath: "/__e2e__/login",
  });
  const storyRoute = storyUrls.find((route) => {
    const url = new URL(route, page.url());
    return url.pathname.replace(/\/$/, "") === STORY_ROUTE;
  });
  expect(storyRoute, "Phoenix Storybook exposes the source-backed commercial page").toBeTruthy();

  const captures = [];
  const storyEvidence = {};

  const collection = await captureStoryState({
    page,
    storyRoute,
    entryId: COLLECTION_ENTRY,
    state: "default",
    captureName: "collection-default",
    sourceCases: [
      "commercial::screen.coupon.collection::default::light::viewport-1280",
      "commercial::BR-ORDINARY-COUPON-BASE-01",
      "commercial::BR-ORDINARY-COUPON-SUPPLEMENTAL-01",
    ],
    visibleRegion: "The production coupon collection with the single Annual discount result, its local identity, stored status, and one completed-list summary.",
    captures,
  });
  storyEvidence.collection = collection;

  const detail = await captureStoryState({
    page,
    storyRoute,
    entryId: DETAIL_ENTRY,
    state: "default",
    captureName: "detail-default-summary",
    screenshotSelector: ".ax-summary-card",
    sourceCases: [
      "commercial::screen.coupon.detail::default::light::viewport-1280",
      "commercial::BR-ORDINARY-COUPON-SUPPLEMENTAL-01",
      "commercial::BR-ORDINARY-COUPON-SUPPLEMENTAL-02",
    ],
    visibleRegion: "The production Annual coupon summary, including its displayed stored validity status.",
    captures,
  });
  storyEvidence.detail = detail;
  storyEvidence.relatedCodes = await captureRelatedCodeRegion({
    page,
    entryId: DETAIL_ENTRY,
    state: "default",
    captureName: "detail-default-related-codes",
    sourceCases: [
      "commercial::screen.coupon.detail::default::light::viewport-1280",
      "commercial::BR-ORDINARY-COUPON-SUPPLEMENTAL-02",
    ],
    visibleRegion: "The complete expanded related promotion-code list, with every visible code name and its local record destination.",
    captures,
  });

  const missing = await captureStoryState({
    page,
    storyRoute,
    entryId: DETAIL_ENTRY,
    state: "missing_evidence",
    captureName: "detail-missing-evidence",
    sourceCases: [
      "commercial::screen.coupon.detail::missing_evidence::light::viewport-1280",
      "commercial::BR-EXCEPTIONAL-COUPON-SUPPLEMENTAL-03",
    ],
    visibleRegion: "The missing-evidence coupon identity and the stored-term rows for validity, expiry, redemptions, and redemption limit.",
    captures,
  });
  storyEvidence.missing = missing;

  const unavailable = await captureStoryState({
    page,
    storyRoute,
    entryId: DETAIL_ENTRY,
    state: "read_unavailable",
    captureName: "detail-read-unavailable",
    sourceCases: [
      "commercial::screen.coupon.detail::read_unavailable::light::viewport-1280",
      "E2::error",
    ],
    visibleRegion: "The distinct coupon-read unavailable alert and its supported local Retry action.",
    captures,
  });
  storyEvidence.unavailable = unavailable;

  const collectionText = collection.text;
  const detailText = detail.text;
  const relatedTexts = detail.relatedTexts;
  const relatedIds = detail.relatedIds;

  expect(collection.rowIdentity).toBe(COUPON_ID);
  expect(collectionText).toContain("Invalid");

  if (captureStage === "before" && !expectCorrection) {
    // Preserve the pre-edit defect as a passing baseline observation.
    expect(detailText).toContain("Valid");
    expect(relatedTexts.some((text) => text.includes(LONG_CODE_FRAGMENT))).toBeTruthy();
    expect(relatedTexts.some((text) => text.includes("CAFÉ"))).toBeTruthy();
  } else {
    // In TDD red mode these exact post-fix assertions must fail on the current source.
    expect.soft(detailText).toContain("Invalid");
    expect.soft(detailText).not.toContain("Valid state\nValid");
    expect.soft(relatedTexts).toHaveLength(1);
    expect.soft(relatedTexts[0]).toContain("ANNUAL15");
    expect.soft(relatedIds).toEqual([ANNUAL_CODE_ID]);
  }

  if (captureStage === "after" || captureStage === "tdd-missing" || expectMissingCorrection) {
    expect.soft(missing.terms["Valid state"]).toBe("Not recorded");
    expect.soft(missing.terms.Discount).toBe("Not recorded");
    expect.soft(missing.terms["Current redemptions"]).toBe("Redemption count not recorded");
    expect.soft(missing.terms["Redeem by"]).toBe("Not recorded");
    expect.soft(missing.cardTitle).toBe("Coupon");
    expect.soft(missing.cardFacts).toContain(`Local coupon ID: ${COUPON_ID}`);
    expect.soft(missing.cardTitle).not.toContain(COUPON_ID);
  }

  expect(missing.text).toContain("Current redemptions");
  expect(unavailable.text).toContain("Coupon record unavailable");
  expect(unavailable.text).toContain("Retry");

  const mounted = await exerciseMountedCouponJob(page, {
    captureStage,
    expectCorrection,
  });

  const manifest = {
    schema: "phase25710-coupon-pilot-v1",
    stage: captureStage,
    lane_nonce: laneNonce,
    generated_at: new Date().toISOString(),
    source_revision: commitRevision(),
    source_sha256: currentSourceHashes(),
    brand_profile: "accrue",
    theme: "light",
    viewport_css_px: { width: 1280, height: 900 },
    device_scale_factor: 1,
    zoom: 1,
    story_route: storyRoute,
    identity: {
      coupon_id: COUPON_ID,
      coupon_name: "Annual discount",
      promotion_code_id: ANNUAL_CODE_ID,
      promotion_code: "ANNUAL15",
      fixture_route: "admin-catalog-storybook",
      fixture_counts: seeded,
    },
    captures,
    story_evidence: storyEvidence,
    mounted,
    limits: [
      "Static Phoenix Storybook images prove source-backed rendering only; the separate mounted receipt proves only local fixture navigation and retry behavior.",
      "The stored valid/active flags are local records and do not prove provider freshness, customer eligibility, or redemption outcomes.",
      "Real operator comprehension and adopter fit remain unmeasured.",
      "The historical owner screenshot viewport and zoom remain unknown.",
    ],
    captured_from_test_output: path.relative(REPO_ROOT, testInfo.outputDir),
  };
  const manifestPath = path.join(runDir, "manifest.json");
  fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.10 coupon ${captureStage} manifest: ${path.relative(REPO_ROOT, manifestPath)}`);
});

test("257.10 promotion review - records exact code, parent, boundaries, and mounted return", async (
  { page, request },
  testInfo
) => {
  test.setTimeout(120_000);
  const runDir = path.join(EVIDENCE_ROOT, `promotion-${captureStage}-${laneNonce}`);
  if (fs.existsSync(runDir)) throw new Error(`Refusing to replace immutable evidence: ${runDir}`);
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(runDir, { recursive: false });

  await page.setViewportSize({ width: 390, height: 844 });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
  await reset(request);
  const seeded = await seed(request, "admin-catalog-storybook");

  const storyUrls = await discoverStorybookStoryUrls(page, {
    rootPath: STORY_ROOT,
    loginPath: "/__e2e__/login",
  });
  const storyRoute = storyUrls.find((route) => {
    const url = new URL(route, page.url());
    return url.pathname.replace(/\/$/, "") === STORY_ROUTE;
  });
  expect(storyRoute, "Phoenix Storybook exposes the source-backed commercial page").toBeTruthy();

  const captures = [];
  const collection = await capturePromotionStoryState({
    page,
    storyRoute,
    runDir,
    entryId: "screen.promotion-code.collection",
    state: "default",
    captureName: "collection-default-compact",
    screenshotSelector: `.ax-data-table-cards article[data-row-id="${ANNUAL_CODE_ID}"]`,
    viewport: { width: 390, height: 844 },
    sourceCases: [
      "commercial::screen.promotion-code.collection::default::light::viewport-390",
      "commercial::BR-ORDINARY-PROMOTION-SUPPLEMENTAL-02",
      "commercial::BR-EXCEPTIONAL-PROMOTION-SUPPLEMENTAL-06",
    ],
    visibleRegion: "The centered compact promotion-code result with exact ANNUAL15 identity, parent, stored status, expiry and labeled redemption facts.",
    scrollToCenter: true,
    captureViewport: true,
    captures,
  });

  const defaultCode = await capturePromotionStoryState({
    page,
    storyRoute,
    runDir,
    entryId: "screen.promotion-code.detail",
    state: "default",
    captureName: "detail-default-summary",
    screenshotSelector: ".ax-summary-card",
    viewport: { width: 1280, height: 900 },
    sourceCases: [
      "commercial::screen.promotion-code.detail::default::light::viewport-1280",
      "commercial::BR-ORDINARY-PROMOTION-SUPPLEMENTAL-02",
    ],
    visibleRegion: "The exact customer-facing ANNUAL15 code identity and its separately labeled stored summary facts.",
    captures,
  });

  const linkedParent = await capturePromotionStoryState({
    page,
    storyRoute,
    runDir,
    entryId: "screen.promotion-code.detail",
    state: "default",
    captureName: "detail-default-parent",
    screenshotSelector: '[data-ax-drill-section="parent-coupon"]',
    viewport: { width: 1280, height: 900 },
    sourceCases: ["commercial::screen.promotion-code.detail::default::light::viewport-1280"],
    visibleRegion: "The matching parent-coupon disclosure and scoped coupon destination for ANNUAL15.",
    captures,
  });

  const noCoupon = await capturePromotionStoryState({
    page,
    storyRoute,
    runDir,
    entryId: "screen.promotion-code.detail",
    state: "no_coupon",
    captureName: "detail-no-coupon-parent",
    screenshotSelector: '[data-ax-drill-section="parent-coupon"]',
    viewport: { width: 1280, height: 900 },
    sourceCases: [
      "commercial::screen.promotion-code.detail::no_coupon::light::viewport-1280",
      "commercial::BR-EXCEPTIONAL-PROMOTION-SUPPLEMENTAL-01",
    ],
    visibleRegion: "The explicitly unlinked code parent state without a coupon navigation link.",
    captures,
  });

  const missing = await capturePromotionStoryState({
    page,
    storyRoute,
    runDir,
    entryId: "screen.promotion-code.detail",
    state: "missing_evidence",
    captureName: "detail-missing-evidence",
    screenshotSelector: ".ax-page",
    viewport: { width: 1280, height: 900 },
    sourceCases: [
      "commercial::screen.promotion-code.detail::missing_evidence::light::viewport-1280",
      "commercial::BR-EXCEPTIONAL-PROMOTION-SUPPLEMENTAL-03",
    ],
    visibleRegion: "Unknown code, parent, activity, expiry and redemption fields with each missing field labeled as unrecorded.",
    captures,
  });

  const boundary = await capturePromotionStoryState({
    page,
    storyRoute,
    runDir,
    entryId: "screen.promotion-code.detail",
    state: "boundary",
    captureName: "detail-redemption-boundary",
    screenshotSelector: '[data-ax-drill-section="redemption-boundaries"]',
    viewport: { width: 390, height: 844 },
    sourceCases: [
      "commercial::screen.promotion-code.detail::boundary::light::viewport-390",
      "commercial::BR-EXCEPTIONAL-PROMOTION-SUPPLEMENTAL-04",
    ],
    visibleRegion: "The compact redemption-boundary disclosure showing its recorded count and reached limit as separately labeled values.",
    captures,
  });

  if (captureStage === "before") {
    expect(collection.rowIdentities).toContain(ANNUAL_CODE_ID);
    expect(defaultCode.text).toContain("ANNUAL15");
    expect(noCoupon.parentText).toContain("No coupon linked");
    expect(missing.text).toContain(ANNUAL_CODE_ID);
    expect(missing.parentText).toContain("No coupon linked");
    expect(boundary.text).toContain("1 of 1");
  } else {
    expect(collection.rowIdentities).toContain(ANNUAL_CODE_ID);
    expect(collection.text).toContain("ANNUAL15");
    expect(collection.text).toContain("Redemption count");
    expect(collection.text).toContain("Redemption limit");
    expect(defaultCode.title).toBe("ANNUAL15");
    expect(linkedParent.parentHref).toContain(`/coupons/${COUPON_ID}`);
    expect(noCoupon.parentText).toContain("No coupon linked");
    expect(noCoupon.parentHref).toBeNull();
    expect(missing.title).toBe("Promotion code");
    expect(missing.terms.Code).toBe("Not recorded");
    expect(missing.parentText).toContain("Parent coupon not recorded");
    expect(missing.text).toContain("Expiry");
    expect(missing.text).toContain("Redemption count not recorded");
    expect(boundary.text).toContain("Redemption count");
    expect(boundary.text).toContain("1");
    expect(boundary.text).toContain("Redemption limit");
    expect(boundary.text).toContain("1 max");
  }

  const mounted = await exerciseMountedPromotionJob(page, { runDir, captures });
  const manifest = {
    schema: "phase25710-promotion-review-v1",
    stage: captureStage,
    lane_nonce: laneNonce,
    generated_at: new Date().toISOString(),
    source_revision: commitRevision(),
    source_sha256: currentSourceHashes(),
    brand_profile: "accrue",
    theme: "light",
    viewport_css_px: { width: 1280, height: 900 },
    compact_viewport_css_px: { width: 390, height: 844 },
    device_scale_factor: 1,
    zoom: 1,
    story_route: storyRoute,
    identity: {
      coupon_id: COUPON_ID,
      promotion_code_id: ANNUAL_CODE_ID,
      unlinked_promotion_code_id: UNLINKED_CODE_ID,
      boundary_promotion_code_id: BOUNDARY_CODE_ID,
      duplicate_promotion_code_ids: [DUPLICATE_CODE_ID, DUPLICATE_CODE_PEER_ID],
      customer_facing_code: "ANNUAL15",
      fixture_route: "admin-catalog-storybook",
      fixture_counts: seeded,
    },
    captures,
    mounted,
    limits: [
      "Static Phoenix Storybook images prove source-backed rendering only; the separate mounted receipt proves only local fixture navigation.",
      "The stored active, expiry and redemption fields are local observations and do not prove provider freshness, eligibility or redemption outcomes.",
      "Real operator comprehension and adopter fit remain unmeasured.",
      "Only promotion-code states named in this manifest were visually reviewed.",
    ],
    captured_from_test_output: path.relative(REPO_ROOT, testInfo.outputDir),
  };
  const manifestPath = path.join(runDir, "manifest.json");
  fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.10 promotion ${captureStage} manifest: ${path.relative(REPO_ROOT, manifestPath)}`);
});

async function capturePromotionStoryState({
  page,
  storyRoute,
  runDir,
  entryId,
  state,
  captureName,
  screenshotSelector,
  viewport,
  sourceCases,
  visibleRegion,
  scrollToCenter = false,
  captureViewport = false,
  captures,
}) {
  const route = await openCatalogState(page, storyRoute, entryId, state);
  await page.setViewportSize(viewport);
  await setSettledThemeForScan(page, "light");
  const markerSelector = `[data-catalog-entry="${entryId}"][data-catalog-state="${state}"]`;
  const marker = page.locator(`#psb-story-live ${markerSelector}`).first();
  const sandbox = page
    .locator("#psb-story-live .psb-sandbox.accrue-admin")
    .filter({ has: page.locator(markerSelector) })
    .first();
  await expect(marker, `the exact ${entryId}/${state} story state is visible`).toBeVisible();
  await page.evaluate(async () => { await document.fonts.ready; });

  if (state === "boundary") {
    const disclosure = marker.locator('[data-ax-drill-section="redemption-boundaries"]');
    if (await disclosure.getAttribute("open") === null) {
      await disclosure.locator("summary").click();
    }
  }

  const target = marker.locator(screenshotSelector).first();
  await expect(target).toBeVisible();
  if (scrollToCenter) {
    await target.evaluate((element) => element.scrollIntoView({ block: "center", inline: "nearest" }));
    if (captureViewport) {
      const scrollAdjustment = await target.evaluate((element) => {
        const header = element.querySelector(".ax-data-table-card-header");
        const headerRect = header?.getBoundingClientRect();
        const shell = element.closest(".ax-shell");
        const topbar = shell?.querySelector(".ax-topbar");
        const topbarRect = topbar?.getBoundingClientRect();
        if (!headerRect || !topbarRect) return 0;

        const scrollableAncestors = [];
        for (let ancestor = element.parentElement; ancestor; ancestor = ancestor.parentElement) {
          const style = getComputedStyle(ancestor);
          const rect = ancestor.getBoundingClientRect();
          const containsToolbar = topbarRect.top >= rect.top && topbarRect.bottom <= rect.bottom;
          const containsHeader = headerRect.top >= rect.top && headerRect.bottom <= rect.bottom;
          if (
            (style.overflowY === "auto" || style.overflowY === "scroll") &&
            ancestor.scrollHeight > ancestor.clientHeight + 1 &&
            containsToolbar &&
            containsHeader
          ) {
            scrollableAncestors.push(ancestor);
          }
        }
        const scrollContainer = scrollableAncestors.at(-1);
        const overlap = Math.max(0, topbarRect.bottom + 12 - headerRect.top);
        if (scrollContainer && overlap > 0) scrollContainer.scrollTop -= overlap;
        return overlap;
      });

      const geometry = await target.evaluate((element) => {
        const header = element.querySelector(".ax-data-table-card-header");
        const topbar = element.closest(".ax-shell")?.querySelector(".ax-topbar");
        return {
          header_text: header?.innerText?.trim() || null,
          header_top: header?.getBoundingClientRect().top ?? null,
          toolbar_bottom: topbar?.getBoundingClientRect().bottom ?? null,
          header_visible: Boolean(header && topbar && header.getBoundingClientRect().top >= topbar.getBoundingClientRect().bottom),
        };
      });
      expect(scrollAdjustment).toBeGreaterThan(0);
      expect(geometry.header_text).toContain("ANNUAL15");
      expect(geometry.header_visible).toBeTruthy();
      expect(geometry.header_top).toBeGreaterThan(geometry.toolbar_bottom + 8);
      await expect(target.locator(".ax-data-table-card-header")).toBeVisible();
    }
    const bounds = await target.boundingBox();
    expect(bounds.y).toBeGreaterThan(80);
    expect(bounds.y + bounds.height).toBeLessThan(viewport.height - 8);
  } else {
    await target.scrollIntoViewIfNeeded();
  }
  const bytes = captureViewport
    ? await page.screenshot({ animations: "disabled" })
    : await target.screenshot({ animations: "disabled" });
  const imagePath = path.join(runDir, `${captureName}.png`);
  fs.writeFileSync(imagePath, bytes, { flag: "wx" });

  const observed = await sandbox.evaluate((element, { rowId }) => {
    const shell = element.querySelector("#accrue-admin-shell");
    const pageRegion = element.querySelector(".ax-page");
    const row = element.querySelector(`[data-row-id="${rowId}"]`);
    const summary = element.querySelector("[data-ax-summary-list]");
    const card = element.querySelector(".ax-summary-card");
    const parent = element.querySelector('[data-ax-drill-section="parent-coupon"]');
    const boundaries = element.querySelector('[data-ax-drill-section="redemption-boundaries"]');
    const terms = Object.fromEntries(
      Array.from(summary?.querySelectorAll(".ax-summary-list-row") || []).map((item) => [
        item.querySelector("dt")?.innerText?.trim() || "",
        item.querySelector("dd.ax-summary-list-value")?.innerText?.trim() || "",
      ])
    );
    const parentLink = parent?.querySelector("a[href]");
    return {
      brand_profile: shell?.dataset.adminProfile || null,
      theme: element.classList.contains("ax-theme-dark-shim") ? "dark" : "light",
      title_font: element.querySelector(".ax-page h1") ? getComputedStyle(element.querySelector(".ax-page h1")).fontFamily : null,
      besley_loaded: document.fonts.check('600 28px "Besley"'),
      viewport_css_px: { width: innerWidth, height: innerHeight },
      device_scale_factor: devicePixelRatio,
      zoom: window.visualViewport?.scale ?? null,
      container_css_px: pageRegion ? Math.round(pageRegion.getBoundingClientRect().width) : null,
      route: `${location.pathname}${location.search}`,
      row_identity: row?.dataset.rowId || null,
      row_identities: Array.from(element.querySelectorAll("[data-row-id]")).map((item) => item.dataset.rowId),
      row_text: row?.innerText?.trim() || "",
      title: card?.querySelector("h1")?.innerText?.trim() || null,
      card_facts: card?.querySelector(".ax-summary-facts")?.innerText?.trim() || "",
      terms,
      detail_text: element.querySelector(".ax-page")?.innerText?.trim() || "",
      parent_text: parent?.innerText?.trim() || "",
      parent_href: parentLink?.getAttribute("href") || null,
      boundary_text: boundaries?.innerText?.trim() || "",
    };
  }, { rowId: ANNUAL_CODE_ID });

  expect(observed.brand_profile).toBe("accrue");
  expect(observed.theme).toBe("light");
  if (observed.title_font) expect(observed.title_font).toContain("Besley");
  expect(observed.besley_loaded).toBeTruthy();
  expect(observed.viewport_css_px).toEqual(viewport);
  expect(observed.device_scale_factor).toBe(1);
  expect(observed.zoom).toBe(1);

  const capture = {
    path: path.relative(REPO_ROOT, imagePath),
    sha256: sha256Bytes(bytes),
    scenario_id: `commercial::${entryId}::${state}::light::viewport-${viewport.width}`,
    source_cases: sourceCases,
    identity: {
      coupon_id: COUPON_ID,
      promotion_code_id: ANNUAL_CODE_ID,
      customer_facing_code: "ANNUAL15",
    },
    route: observed.route,
    story_entry: entryId,
    story_state: state,
    brand_profile: observed.brand_profile,
    theme: observed.theme,
    viewport_css_px: observed.viewport_css_px,
    container_css_px: observed.container_css_px,
    device_scale_factor: observed.device_scale_factor,
    zoom: observed.zoom,
    visible_region: visibleRegion,
    image_capture: captureViewport ? "viewport" : "element",
    observed: {
      row_identity: observed.row_identity,
      row_identities: observed.row_identities,
      row_text: observed.row_text,
      title: observed.title,
      card_facts: observed.card_facts,
      terms: observed.terms,
      detail_text: observed.detail_text,
      parent_text: observed.parent_text,
      parent_href: observed.parent_href,
      boundary_text: observed.boundary_text,
    },
    source_sha256: currentSourceHashes(),
  };
  captures.push(capture);
  return {
    route,
    text: observed.detail_text,
    rowIdentities: observed.row_identities,
    rowText: observed.row_text,
    title: observed.title,
    terms: observed.terms,
    parentText: observed.parent_text,
    parentHref: observed.parent_href,
    boundaryText: observed.boundary_text,
  };
}

async function exerciseMountedPromotionJob(page, { runDir, captures }) {
  const collectionRoute = `/billing/promotion-codes?view=all&active=true&coupon_id=${COUPON_ID}&q=ANNUAL15`;
  await page.setViewportSize({ width: 1280, height: 900 });
  await login(page, collectionRoute);
  await waitForMountedAccrue(page, "light");

  const row = page.locator(`#main-content [data-row-id="${ANNUAL_CODE_ID}"]:visible`);
  await expect(row).toHaveCount(1);
  await expect(row).toContainText("ANNUAL15");
  await expect(row).toContainText("Annual discount");
  const codeLink = row.locator(`a[href*="/promotion-codes/${ANNUAL_CODE_ID}"]`).first();
  await expect(codeLink).toHaveText("ANNUAL15");
  const codeHref = await codeLink.getAttribute("href");
  expect(new URL(codeHref, page.url()).pathname).toBe(`/billing/promotion-codes/${ANNUAL_CODE_ID}`);
  const couponLink = row.locator(`a[href*="/coupons/${COUPON_ID}"]`).first();
  await expect(couponLink).toContainText("Annual discount");
  const couponHref = await couponLink.getAttribute("href");
  expect(new URL(couponHref, page.url()).pathname).toBe(`/billing/coupons/${COUPON_ID}`);

  await codeLink.click();
  await expect(page.locator(".ax-summary-card")).toContainText("ANNUAL15");
  const detailUrl = `${new URL(page.url()).pathname}${new URL(page.url()).search}`;
  const parentHref = await page
    .locator('[data-ax-drill-section="parent-coupon"] a[href]')
    .getAttribute("href");
  expect(new URL(parentHref, page.url()).pathname).toBe(`/billing/coupons/${COUPON_ID}`);
  const detailImage = await page.locator("main .ax-page").first().screenshot({ animations: "disabled" });
  const detailImagePath = path.join(runDir, "mounted-detail-default.png");
  fs.writeFileSync(detailImagePath, detailImage, { flag: "wx" });
  captures.push({
    path: path.relative(REPO_ROOT, detailImagePath),
    sha256: sha256Bytes(detailImage),
    scenario_id: "mounted::promotion-code-review::detail::light::viewport-1280",
    source_cases: ["commercial::BR-ORDINARY-PROMOTION-SUPPLEMENTAL-02"],
    route: detailUrl,
    story_entry: null,
    story_state: "mounted-detail",
    brand_profile: "accrue",
    theme: "light",
    viewport_css_px: { width: 1280, height: 900 },
    device_scale_factor: 1,
    zoom: 1,
    visible_region: "Mounted local promotion-code detail after following the exact ANNUAL15 result.",
    observed: { code: "ANNUAL15", parent_href: parentHref },
    source_sha256: currentSourceHashes(),
  });

  const returnLink = page.getByRole("navigation", { name: "Breadcrumb" })
    .getByRole("link", { name: "Promotion codes", exact: true });
  await expect(returnLink).toHaveCount(1);
  const returnHref = await returnLink.getAttribute("href");
  const validatedReturn = new URL(returnHref, page.url());
  expect(validatedReturn.pathname).toBe("/billing/promotion-codes");
  expect(validatedReturn.searchParams.get("view")).toBe("all");
  expect(validatedReturn.searchParams.get("active")).toBe("true");
  expect(validatedReturn.searchParams.get("coupon_id")).toBe(COUPON_ID);
  expect(validatedReturn.searchParams.get("q")).toBe("ANNUAL15");
  await returnLink.click();
  await assertMatchingPromotionResults(page);
  const returnRoute = `${new URL(page.url()).pathname}${new URL(page.url()).search}`;

  await page.goBack();
  await expect(page.locator(".ax-summary-card")).toContainText("ANNUAL15");
  const backRoute = `${new URL(page.url()).pathname}${new URL(page.url()).search}`;
  await page.goForward();
  await assertMatchingPromotionResults(page);
  const forwardRoute = `${new URL(page.url()).pathname}${new URL(page.url()).search}`;

  return {
    source_cases: [
      "commercial::flow.promotion-code-review::journey",
      "commercial::BR-ORDINARY-PROMOTION-SUPPLEMENTAL-02",
    ],
    reset_and_seed: {
      fixture: "admin-catalog-storybook",
      coupon_id: COUPON_ID,
      promotion_code_id: ANNUAL_CODE_ID,
    },
    profile: "accrue",
    theme: "light",
    viewport_css_px: { width: 1280, height: 900 },
    zoom: 1,
    collection_route: collectionRoute,
    promotion_code_route: detailUrl,
    promotion_code_href: codeHref,
    coupon_href: couponHref,
    parent_href: parentHref,
    validated_return: `${validatedReturn.pathname}${validatedReturn.search}`,
    return_route: returnRoute,
    browser_back_route: backRoute,
    browser_forward_route: forwardRoute,
    matching_result_ids: [ANNUAL_CODE_ID],
    local_fixture_only: true,
    no_provider_calls: true,
  };
}

async function assertMatchingPromotionResults(page) {
  const url = new URL(page.url());
  expect(url.pathname).toBe("/billing/promotion-codes");
  expect(url.searchParams.get("view")).toBe("all");
  expect(url.searchParams.get("active")).toBe("true");
  expect(url.searchParams.get("coupon_id")).toBe(COUPON_ID);
  expect(url.searchParams.get("q")).toBe("ANNUAL15");
  const row = page.locator(`#main-content [data-row-id="${ANNUAL_CODE_ID}"]:visible`);
  await expect(row).toHaveCount(1);
  await expect(row).toContainText("ANNUAL15");
  await expect(row).toContainText("Annual discount");
  await expect(page.locator("[data-ax-result-count]")).toContainText("Showing 1 promotion code");
}

async function captureStoryState({
  page,
  storyRoute,
  entryId,
  state,
  captureName,
  screenshotSelector = ".ax-page",
  sourceCases,
  visibleRegion,
  captures,
}) {
  const route = await openCatalogState(page, storyRoute, entryId, state);
  await setSettledThemeForScan(page, "light");
  const markerSelector = `[data-catalog-entry="${entryId}"][data-catalog-state="${state}"]`;
  const marker = page.locator(`#psb-story-live ${markerSelector}`).first();
  await expect(marker, `the exact ${entryId}/${state} story state is visible`).toBeVisible();
  const sandbox = page
    .locator("#psb-story-live .psb-sandbox.accrue-admin")
    .filter({ has: page.locator(markerSelector) })
    .first();
  const product = marker.locator(".ax-page").first();
  await expect(product).toBeVisible();
  await page.evaluate(async () => { await document.fonts.ready; });

  if (entryId === COLLECTION_ENTRY) {
    await expect(sandbox.locator(`tr[data-row-id="${COUPON_ID}"]`)).toBeVisible();
  } else if (state === "default") {
    await expect(sandbox.locator(".ax-summary-card")).toContainText("Annual discount");
    await expect(sandbox.locator('[data-ax-drill-section="promotion-codes"]')).toHaveAttribute("open", "");
  } else if (state === "missing_evidence") {
    await expect(sandbox.locator("[data-ax-summary-list]")).toContainText("Current redemptions");
    await expect(sandbox.locator("[data-ax-summary-list]")).toContainText("Redeem by");
  } else if (state === "read_unavailable") {
    await expect(sandbox.locator('[data-role="coupon-unavailable"]')).toBeVisible();
    await expect(sandbox.locator('[data-role="retry-coupon-read"]')).toBeVisible();
  }

  const imagePath = path.join(runDirFor(page), `${captureName}.png`);
  const screenshotTarget = marker.locator(screenshotSelector).first();
  await expect(screenshotTarget).toBeVisible();
  const bytes = await screenshotTarget.screenshot({ animations: "disabled" });
  fs.writeFileSync(imagePath, bytes, { flag: "wx" });

  const actual = await sandbox.evaluate((element) => {
    const shell = element.querySelector("#accrue-admin-shell");
    const pageRegion = element.querySelector(".ax-page");
    const heading = element.querySelector(".ax-page h1");
    const couponRow = element.querySelector(`tr[data-row-id="${"273cb01c-4f41-4286-8039-96dcad937b29"}"]`);
    const summary = element.querySelector("[data-ax-summary-list]");
    const summaryCard = element.querySelector(".ax-summary-card");
    const summaryTerms = Object.fromEntries(
      Array.from(summary?.querySelectorAll(".ax-summary-list-row") || []).map((row) => [
        row.querySelector("dt")?.innerText?.trim() || "",
        row.querySelector("dd.ax-summary-list-value")?.innerText?.trim() || "",
      ])
    );
    const related = element.querySelector('[data-ax-drill-section="promotion-codes"]');
    const relatedRows = Array.from(related?.querySelectorAll(".ax-list-row") || []);
    return {
      brand_profile: shell?.dataset.adminProfile || null,
      theme: element.classList.contains("ax-theme-dark-shim") ? "dark" : "light",
      title_font: heading ? getComputedStyle(heading).fontFamily : null,
      besley_loaded: document.fonts.check('600 28px "Besley"'),
      viewport_css_px: { width: innerWidth, height: innerHeight },
      device_scale_factor: devicePixelRatio,
      zoom: window.visualViewport?.scale ?? null,
      container_css_px: pageRegion ? Math.round(pageRegion.getBoundingClientRect().width) : null,
      route: `${location.pathname}${location.search}`,
      row_identity: couponRow?.dataset.rowId || null,
      collection_text: couponRow?.innerText?.trim() || null,
      detail_summary_text: summary?.innerText?.trim() || null,
      summary_terms: summaryTerms,
      summary_card_title: summaryCard?.querySelector("h1")?.innerText?.trim() || null,
      summary_card_facts: summaryCard?.querySelector(".ax-summary-facts")?.innerText?.trim() || null,
      missing_terms_text: summary?.innerText?.trim() || null,
      unavailable_text: element.querySelector('[data-role="coupon-unavailable"]')?.innerText?.trim() || null,
      related_texts: relatedRows.map((row) => row.innerText.trim()),
      related_ids: relatedRows.map((row) => {
        const href = row.querySelector("a")?.getAttribute("href") || "";
        return new URL(href, location.href).pathname.split("/").at(-1);
      }),
    };
  });

  expect(actual.brand_profile).toBe("accrue");
  expect(actual.theme).toBe("light");
  if (actual.title_font) expect(actual.title_font).toContain("Besley");
  expect(actual.besley_loaded).toBeTruthy();
  expect(actual.viewport_css_px).toEqual({ width: 1280, height: 900 });
  expect(actual.device_scale_factor).toBe(1);
  expect(actual.zoom).toBe(1);

  const capture = {
    path: path.relative(REPO_ROOT, imagePath),
    sha256: sha256Bytes(bytes),
    scenario_id: `commercial::${entryId}::${state}::light::viewport-1280`,
    source_cases: sourceCases,
    identity: {
      coupon_id: COUPON_ID,
      promotion_code_id: ANNUAL_CODE_ID,
    },
    route: actual.route,
    story_entry: entryId,
    story_state: state,
    brand_profile: actual.brand_profile,
    theme: actual.theme,
    viewport_css_px: actual.viewport_css_px,
    container_css_px: actual.container_css_px,
    device_scale_factor: actual.device_scale_factor,
    zoom: actual.zoom,
    visible_region: visibleRegion,
    observed: {
      collection_text: actual.collection_text,
      detail_summary_text: actual.detail_summary_text,
      summary_terms: actual.summary_terms,
      summary_card_title: actual.summary_card_title,
      summary_card_facts: actual.summary_card_facts,
      missing_terms_text: actual.missing_terms_text,
      unavailable_text: actual.unavailable_text,
      related_texts: actual.related_texts,
      related_ids: actual.related_ids,
    },
    source_sha256: currentSourceHashes(),
  };
  captures.push(capture);
  return {
    route,
    text: entryId === COLLECTION_ENTRY
      ? actual.collection_text
      : state === "read_unavailable" ? actual.unavailable_text : actual.detail_summary_text,
    rowIdentity: actual.row_identity,
    terms: actual.summary_terms,
    cardTitle: actual.summary_card_title,
    cardFacts: actual.summary_card_facts,
    relatedTexts: actual.related_texts,
    relatedIds: actual.related_ids,
  };
}

async function captureRelatedCodeRegion({
  page,
  entryId,
  state,
  captureName,
  sourceCases,
  visibleRegion,
  captures,
}) {
  const marker = page.locator(
    `#psb-story-live [data-catalog-entry="${entryId}"][data-catalog-state="${state}"]`
  ).first();
  const sandbox = page
    .locator("#psb-story-live .psb-sandbox.accrue-admin")
    .filter({ has: page.locator(`[data-catalog-entry="${entryId}"][data-catalog-state="${state}"]`) })
    .first();
  const region = marker.locator('[data-ax-drill-section="promotion-codes"]').first();
  await expect(region).toBeVisible();
  await expect(region).toHaveAttribute("open", "");
  await region.scrollIntoViewIfNeeded();
  const bytes = await region.screenshot({ animations: "disabled" });
  const imagePath = path.join(runDirFor(page), `${captureName}.png`);
  fs.writeFileSync(imagePath, bytes, { flag: "wx" });
  const observed = await sandbox.evaluate((element) => {
    const shell = element.querySelector("#accrue-admin-shell");
    const pageRegion = element.querySelector(".ax-page");
    const heading = element.querySelector(".ax-page h1");
    const related = element.querySelector('[data-ax-drill-section="promotion-codes"]');
    const rows = Array.from(related?.querySelectorAll(".ax-list-row") || []);
    return {
      brand_profile: shell?.dataset.adminProfile || null,
      theme: element.classList.contains("ax-theme-dark-shim") ? "dark" : "light",
      title_font: heading ? getComputedStyle(heading).fontFamily : null,
      besley_loaded: document.fonts.check('600 28px "Besley"'),
      viewport_css_px: { width: innerWidth, height: innerHeight },
      device_scale_factor: devicePixelRatio,
      zoom: window.visualViewport?.scale ?? null,
      container_css_px: pageRegion ? Math.round(pageRegion.getBoundingClientRect().width) : null,
      route: `${location.pathname}${location.search}`,
      related_texts: rows.map((row) => row.innerText.trim()),
      related_ids: rows.map((row) => {
        const href = row.querySelector("a")?.getAttribute("href") || "";
        return new URL(href, location.href).pathname.split("/").at(-1);
      }),
    };
  });
  expect(observed.brand_profile).toBe("accrue");
  expect(observed.theme).toBe("light");
  if (observed.title_font) expect(observed.title_font).toContain("Besley");
  expect(observed.besley_loaded).toBeTruthy();
  expect(observed.viewport_css_px).toEqual({ width: 1280, height: 900 });
  expect(observed.device_scale_factor).toBe(1);
  expect(observed.zoom).toBe(1);
  const capture = {
    path: path.relative(REPO_ROOT, imagePath),
    sha256: sha256Bytes(bytes),
    scenario_id: `commercial::${entryId}::${state}::light::viewport-1280::related-codes`,
    source_cases: sourceCases,
    identity: { coupon_id: COUPON_ID, promotion_code_id: ANNUAL_CODE_ID },
    route: observed.route,
    story_entry: entryId,
    story_state: state,
    brand_profile: observed.brand_profile,
    theme: observed.theme,
    viewport_css_px: observed.viewport_css_px,
    container_css_px: observed.container_css_px,
    device_scale_factor: observed.device_scale_factor,
    zoom: observed.zoom,
    visible_region: visibleRegion,
    observed: {
      related_texts: observed.related_texts,
      related_ids: observed.related_ids,
    },
    source_sha256: currentSourceHashes(),
  };
  captures.push(capture);
  return capture;
}

async function exerciseMountedCouponJob(page, { captureStage: stage, expectCorrection: red }) {
  const collectionRoute = "/billing/coupons?view=all&q=Annual%20discount";
  await login(page, collectionRoute);
  await waitForMountedAccrue(page, "light");

  const row = page.locator(`#main-content table tr[data-row-id="${COUPON_ID}"]`);
  await expect(row).toHaveCount(1);
  await expect(row).toContainText("Annual discount");
  await expect(row).toContainText("Invalid");
  await expect(page.getByText("Showing 1 coupon", { exact: true })).toHaveCount(1);
  await expect(page.locator("[data-role='pagination-progress'], [data-role='end-of-list']")).toHaveCount(0);

  const couponLink = row.locator(`a[href*="/coupons/${COUPON_ID}"]`).first();
  const couponHref = await couponLink.getAttribute("href");
  expect(couponHref).toBeTruthy();
  await couponLink.click();
  await expect(page.locator(".ax-summary-card")).toContainText("Annual discount");
  await expect(page.locator("[data-ax-summary-list]")).toContainText("Invalid");

  const annualCodeLink = page.locator(
    `[data-ax-drill-section="promotion-codes"] .ax-list-row a[href*="/promotion-codes/${ANNUAL_CODE_ID}"]`
  );
  await expect(annualCodeLink).toHaveCount(1);
  await expect(annualCodeLink).toHaveText("ANNUAL15");
  const promotionCodeHref = await annualCodeLink.getAttribute("href");
  const promotionCodeUrl = new URL(promotionCodeHref, page.url());
  expect(promotionCodeUrl.pathname).toBe(`/billing/promotion-codes/${ANNUAL_CODE_ID}`);
  expect(promotionCodeUrl.pathname).not.toBe(`/billing/coupons/${COUPON_ID}`);

  await annualCodeLink.click();
  await expect(page.locator(".ax-summary-card")).toContainText("ANNUAL15");
  const promotionCodeDetailUrl = `${new URL(page.url()).pathname}${new URL(page.url()).search}`;
  expect(promotionCodeDetailUrl).toContain(`/billing/promotion-codes/${ANNUAL_CODE_ID}`);
  await page.goBack();
  await expect(page.locator(".ax-summary-card")).toContainText("Annual discount");

  const returnLink = page.getByRole("navigation", { name: "Breadcrumb" })
    .getByRole("link", { name: "Coupons", exact: true });
  await expect(returnLink).toHaveCount(1);
  const returnHref = await returnLink.getAttribute("href");
  const validatedReturn = new URL(returnHref, page.url());
  expect(validatedReturn.pathname).toBe("/billing/coupons");
  expect(validatedReturn.searchParams.get("view"), `return link must preserve the All lens: ${returnHref}`).toBe("all");
  expect(validatedReturn.searchParams.get("q")).toBe("Annual discount");
  await returnLink.click();
  await assertMatchingCouponResults(page);
  const returnedUrl = `${new URL(page.url()).pathname}${new URL(page.url()).search}`;

  await page.goBack();
  await expect(page).toHaveURL(/\/billing\/coupons\//);
  await expect(page.locator(".ax-summary-card")).toContainText("Annual discount");
  const backUrl = `${new URL(page.url()).pathname}${new URL(page.url()).search}`;
  await page.goForward();
  await assertMatchingCouponResults(page);
  const forwardUrl = `${new URL(page.url()).pathname}${new URL(page.url()).search}`;

  return {
    source_cases: [
      "commercial::flow.coupon-review::journey",
      "commercial::BR-ORDINARY-COUPON-SUPPLEMENTAL-04",
    ],
    reset_and_seed: {
      fixture: "admin-catalog-storybook",
      coupon_id: COUPON_ID,
      promotion_code_id: ANNUAL_CODE_ID,
    },
    profile: "accrue",
    theme: "light",
    viewport_css_px: { width: 1280, height: 900 },
    zoom: 1,
    collection_route: collectionRoute,
    coupon_detail_route: `${new URL(couponHref, "http://127.0.0.1").pathname}${new URL(couponHref, "http://127.0.0.1").search}`,
    promotion_code_route: promotionCodeDetailUrl,
    promotion_code_href: promotionCodeHref,
    validated_return: `${validatedReturn.pathname}${validatedReturn.search}`,
    return_route: returnedUrl,
    browser_back_route: backUrl,
    browser_forward_route: forwardUrl,
    result_summary_count: 1,
    pagination_markers: 0,
    local_fixture_only: true,
    no_provider_calls: true,
    correction_expected_by_stage: stage === "after" || red,
  };
}

async function assertMatchingCouponResults(page) {
  const url = new URL(page.url());
  expect(url.pathname).toBe("/billing/coupons");
  expect(url.searchParams.get("view")).toBe("all");
  expect(url.searchParams.get("q")).toBe("Annual discount");
  const row = page.locator(`#main-content table tr[data-row-id="${COUPON_ID}"]`);
  await expect(row).toHaveCount(1);
  await expect(row).toContainText("Annual discount");
  await expect(page.getByText("Showing 1 coupon", { exact: true })).toHaveCount(1);
  await expect(page.locator("[data-role='pagination-progress'], [data-role='end-of-list']")).toHaveCount(0);
}

async function waitForMountedAccrue(page, theme) {
  const shell = page.locator("#accrue-admin-shell");
  await expect(shell).toBeVisible();
  await expect(shell).toHaveAttribute("data-admin-profile", "accrue");
  await setSettledThemeForScan(page, theme);
  await page.locator(`#accrue-admin-shell [data-theme-target="${theme}"]`).click();
  await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
  await expect(page.locator(`#accrue-admin-shell [data-theme-target="${theme}"]`)).toHaveAttribute("aria-checked", "true");
  await page.evaluate(async () => { await document.fonts.ready; });
  const titleFont = await page.locator("main h1").first().evaluate((element) => getComputedStyle(element).fontFamily);
  expect(titleFont).toContain("Besley");
  const brandProfile = await shell.getAttribute("data-admin-profile");
  expect(brandProfile).toBe("accrue");
  expect(await page.evaluate(() => window.visualViewport?.scale ?? null)).toBe(1);
}

async function openCatalogState(page, route, entryId, state) {
  const markerSelector = `[data-catalog-entry="${entryId}"][data-catalog-state="${state}"]`;
  const base = new URL(route, page.url());
  await page.goto(`${base.pathname}${base.search}`);
  await waitForStory(page);

  let marker = page.locator(`#psb-story-live ${markerSelector}`).first();
  if (await marker.isVisible().catch(() => false)) return `${base.pathname}${base.search}`;

  const tabs = await page.locator("#psb-story-live .psb-story-nav-form select option").evaluateAll((options) =>
    options.map((option) => option.value).filter(Boolean)
  );
  const links = await page.locator('#psb-story-live nav a[phx-click="psb-set-tab"][phx-value-tab]').evaluateAll((anchors) =>
    anchors.map((anchor) => anchor.getAttribute("phx-value-tab")).filter(Boolean)
  );

  for (const tab of new Set([...tabs, ...links])) {
    const url = new URL(base);
    url.searchParams.set("tab", tab);
    await page.goto(`${url.pathname}${url.search}`);
    await waitForStory(page);
    marker = page.locator(`#psb-story-live ${markerSelector}`).first();
    if (await marker.isVisible().catch(() => false)) return `${url.pathname}${url.search}`;
  }

  throw new Error(`Storybook did not render ${entryId}/${state} on ${base.pathname}`);
}

async function waitForStory(page) {
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#psb-story-live .psb-sandbox.accrue-admin").first()).toBeVisible();
}

function runDirFor(_page) {
  return path.join(EVIDENCE_ROOT, `coupon-${captureStage}-${laneNonce}`);
}

function currentSourceHashes() {
  return Object.fromEntries(sourcePaths.map((relativePath) => [relativePath, sha256File(path.resolve(REPO_ROOT, relativePath))]));
}

function sha256File(filePath) {
  return crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");
}

function sha256Bytes(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

function commitRevision() {
  return execFileSync("git", ["rev-parse", "HEAD"], { cwd: REPO_ROOT, encoding: "utf8" }).trim();
}
