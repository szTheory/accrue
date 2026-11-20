const fs = require("fs");
const os = require("os");
const path = require("path");
const { test, expect } = require("@playwright/test");
const AxeBuilder = require("@axe-core/playwright").default;

const PATTERN_CONTRACT_STORY = "storybook/groups/component_groups.story.exs";
const PATTERN_CONTRACT_ROUTE = "/billing/dev/storybook/groups/component_groups";
const PATTERN_CONTRACT_STYLE_SOURCES = [
  PATTERN_CONTRACT_STORY,
  "accrue_admin/lib/accrue_admin/dev/component_registry.ex",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/assets/css/app.css",
];
const PLAN13_PHASE_RELATIVE = ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook";
const PLAN13_BUNDLE_NAME = /^(?:(?:\d{4}-\d{2}-\d{2}-plan13|2026-11-16-plan14|2026-11-16-plan15)(?:-[A-Za-z0-9][A-Za-z0-9-]*)?|2026-11-16-plan16|2026-11-16-plan17|2026-11-16-plan18|2026-11-20-plan20-(?:preflight|full)|2026-11-20-plan21-plan20-preflight)$/;

const PLAN16_SAMPLE_REGION_CASES = {
  "screen.invoice.detail::success": {
    container_selector: ".ax-invoice-detail-page",
    scroll_anchor: "[data-ax-action-band]",
    landmarks: [
      { id: "invoice-summary-card", selector: ".ax-summary-card", label: "Invoice identity and paid status", source_path: "accrue_admin/lib/accrue_admin/live/invoice_live.ex" },
      { id: "invoice-status", selector: "[data-ax-summary-list] dt", label: "Status", summary_label: "Status", source_path: "accrue_admin/lib/accrue_admin/components/detail.ex" },
      { id: "amount-remaining", selector: "[data-ax-summary-list] dt", label: "Amount remaining", summary_label: "Amount remaining", source_path: "accrue_admin/lib/accrue_admin/components/detail.ex" },
      { id: "amount-paid", selector: "[data-ax-summary-list] dt", label: "Amount paid", summary_label: "Amount paid", source_path: "accrue_admin/lib/accrue_admin/components/detail.ex" },
      { id: "available-next-step", selector: "[data-ax-action-band]", label: "Available invoice workflow and next step", source_path: "accrue_admin/lib/accrue_admin/live/invoice_live.ex" },
    ],
  },
  "screen.invoice.detail::tax_failure": {
    container_selector: ".ax-invoice-detail-page",
    scroll_anchor: '[data-role="tax-risk-panel"] p.ax-body.ax-measure:last-of-type',
    landmarks: [
      { id: "tax-documents", selector: '[data-ax-drill-section="tax-documents"] > summary', label: "Tax documents section", source_path: "accrue_admin/lib/accrue_admin/live/invoice_live.ex" },
      { id: "tax-risk-panel", selector: '[data-role="tax-risk-panel"]', label: "Tax risk panel", source_path: "accrue_admin/lib/accrue_admin/live/invoice_live.ex" },
      { id: "complete-recovery-guidance", selector: '[data-role="tax-risk-panel"] p.ax-body.ax-measure', label: "Complete invoice tax recovery guidance", last: true, source_path: "accrue_admin/lib/accrue_admin/copy/invoice.ex" },
    ],
  },
  "screen.webhook.detail::raw_payload": {
    container_selector: "#webhook-raw-payload",
    scroll_anchor: "#webhook-payload",
    disclosure_selector: "#webhook-raw-payload",
    landmarks: [
      { id: "raw-payload-summary", selector: "#webhook-raw-payload > summary.ax-disclosure-summary", label: "Raw payload disclosure summary", source_path: "accrue_admin/lib/accrue_admin/live/webhook_live.ex" },
      { id: "payload-content", selector: "#webhook-payload-content", label: "Opened webhook payload content", source_path: "accrue_admin/lib/accrue_admin/live/webhook_live.ex" },
      { id: "webhook-payload-json", selector: "#webhook-payload", label: "Rendered webhook JSON", source_path: "accrue_admin/lib/accrue_admin/live/webhook_live.ex" },
    ],
  },
};

function plan16SampleRegionFor(pair, width, theme, sampleMode) {
  if (!sampleMode || theme !== "light" || width?.name !== "viewport-1280") return null;
  return PLAN16_SAMPLE_REGION_CASES[`${pair.entry_id}::${pair.state}`] || null;
}

async function positionPlan18InvoiceSummary(cardLocator) {
  return cardLocator.evaluate(async (card) => {
    const scrollable = [];
    for (let element = card.parentElement; element; element = element.parentElement) {
      const style = getComputedStyle(element);
      if (element.scrollHeight > element.clientHeight + 1 && /^(auto|scroll|overlay|hidden)$/.test(style.overflowY)) {
        scrollable.push(element);
      }
    }
    const pageScroller = document.scrollingElement;
    const scroller = scrollable.find((element) => element.id === "psb-live-container") ||
      scrollable[0] ||
      (pageScroller && pageScroller.scrollHeight > pageScroller.clientHeight + 1 ? pageScroller : null);
    if (!scroller) throw new Error("Plan 18 invoice framing found no native scroll ancestor");

    const identity = (element) => {
      if (element === document.scrollingElement) return "window";
      if (element.id) return `#${element.id}`;
      return element.tagName.toLowerCase();
    };
    const preScrollTop = scroller === pageScroller ? window.scrollY : scroller.scrollTop;
    const cardTop = card.getBoundingClientRect().top;
    const scrollportBounds = scroller === pageScroller
      ? { top: 0, left: 0, right: innerWidth, bottom: innerHeight }
      : scroller.getBoundingClientRect();
    const scrollportTop = scrollportBounds.top + (scroller === pageScroller ? 0 : scroller.clientTop);
    const chromeBottom = [...document.querySelectorAll("body *")].reduce((bottom, element) => {
      const style = getComputedStyle(element);
      if (style.position !== "fixed" && style.position !== "sticky") return bottom;
      if (style.display === "none" || style.visibility === "hidden" || Number(style.opacity) === 0) return bottom;
      const rect = element.getBoundingClientRect();
      const overlapsHorizontally = rect.right > scrollportBounds.left && rect.left < scrollportBounds.right;
      return overlapsHorizontally && rect.top <= scrollportTop + 1 && rect.bottom > scrollportTop
        ? Math.max(bottom, rect.bottom)
        : bottom;
    }, scrollportTop);
    const usableTop = Math.max(0, chromeBottom);
    const targetTop = usableTop + 16;
    const delta = cardTop - targetTop;
    const current = scroller === pageScroller ? window.scrollY : scroller.scrollTop;
    const max = Math.max(0, scroller.scrollHeight - scroller.clientHeight);
    const next = Math.min(max, Math.max(0, current + delta));
    if (scroller === pageScroller) window.scrollTo({ top: next, behavior: "auto" });
    else scroller.scrollTop = next;
    await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
    const postScrollTop = scroller === pageScroller ? window.scrollY : scroller.scrollTop;
    return {
      moved: Math.abs(postScrollTop - preScrollTop) > 0.5,
      scroll_ancestor: identity(scroller),
      pre_scroll_top: preScrollTop,
      post_scroll_top: postScrollTop,
      target_card_top: card.getBoundingClientRect().top,
      usable_top_px: usableTop,
    };
  });
}

function plan18LandmarkLookupSelector(spec, landmark) {
  if (spec.container_selector === "#webhook-raw-payload" && landmark.id === "raw-payload-summary") {
    return ":scope > summary.ax-disclosure-summary";
  }
  return landmark.selector;
}

function resolvePlan13BundleDir(repoRoot, requested) {
  if (typeof requested !== "string" || !requested || path.isAbsolute(requested) || requested.includes("\\")) {
    throw new Error("ACCRUE_ADMIN_CATALOG_BUNDLE_DIR must be a repository-relative Phase 256.1 evidence directory");
  }
  if (requested.split("/").some((part) => !part || part === "." || part === "..")) {
    throw new Error("ACCRUE_ADMIN_CATALOG_BUNDLE_DIR cannot contain empty, dot, or traversal segments");
  }
  const root = path.resolve(repoRoot);
  if (fs.realpathSync(root) !== root) throw new Error("repository root is not canonical");
  const absolute = path.resolve(root, requested);
  const relative = path.relative(root, absolute);
  const evidenceRoot = path.join(root, PLAN13_PHASE_RELATIVE, "evidence");
  const underEvidence = path.relative(evidenceRoot, absolute);
  if (
    relative !== requested.split("/").join(path.sep) ||
    underEvidence === "" ||
    underEvidence === "." ||
    underEvidence.startsWith(`..${path.sep}`) ||
    path.isAbsolute(underEvidence) ||
    underEvidence.includes(path.sep) ||
    !PLAN13_BUNDLE_NAME.test(underEvidence)
  ) {
    throw new Error("ACCRUE_ADMIN_CATALOG_BUNDLE_DIR must be a canonical dated Phase 256.1 evidence child, including only the exact Plan 20 preflight/full or Plan 21 focused preflight bundle");
  }
  let current = root;
  for (const part of relative.split(path.sep)) {
    current = path.join(current, part);
    const stat = fs.lstatSync(current);
    if (stat.isSymbolicLink()) throw new Error(`Plan 13 bundle path contains a symlink: ${current}`);
    if (!stat.isDirectory()) throw new Error(`Plan 13 bundle path component is not a directory: ${current}`);
  }
  if (fs.realpathSync(absolute) !== absolute) throw new Error("Plan 13 bundle directory does not resolve canonically");
  return absolute;
}

function assertPlan20BundleSelectorContract() {
  const root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan15-selector-")));
  try {
    for (const name of ["2026-11-16-plan15", "2026-11-16-plan15-capture-path-contract-123", "2026-11-16-plan16", "2026-11-16-plan17", "2026-11-16-plan18", "2026-11-20-plan20-preflight", "2026-11-20-plan20-full", "2026-11-20-plan21-plan20-preflight"]) {
      const relative = `${PLAN13_PHASE_RELATIVE}/evidence/${name}`;
      fs.mkdirSync(path.join(root, relative), { recursive: true });
      expect(resolvePlan13BundleDir(root, relative)).toBe(path.resolve(root, relative));
    }
    const plan16Nonce = `${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan16-source-bound-sample-123`;
    fs.mkdirSync(path.join(root, plan16Nonce), { recursive: true });
    expect(() => resolvePlan13BundleDir(root, plan16Nonce))
      .toThrow(/canonical dated Phase 256\.1 evidence child/);
    expect(() => resolvePlan13BundleDir(root, `${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan17-capture-123`))
      .toThrow(/canonical dated Phase 256\.1 evidence child/);
  for (const invalid of [
    `${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan18-capture-123`,
    `${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan18-sibling`,
    `${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan18/child`,
    `${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan19`,
    `${PLAN13_PHASE_RELATIVE}/evidence/2026-11-20-plan20-retry`,
    `${PLAN13_PHASE_RELATIVE}/evidence/../2026-11-16-plan18`,
    `/${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan18`,
    `${PLAN13_PHASE_RELATIVE}\\evidence\\2026-11-16-plan18`,
  ]) expect(() => resolvePlan13BundleDir(root, invalid)).toThrow();
    const fixedPlan18 = path.join(root, PLAN13_PHASE_RELATIVE, "evidence", "2026-11-16-plan18");
    const outside = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan18-selector-outside-")));
    try {
      fs.rmSync(fixedPlan18, { recursive: true, force: true });
      fs.symlinkSync(outside, fixedPlan18, "dir");
      expect(() => resolvePlan13BundleDir(root, `${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan18`)).toThrow(/symlink/);
    } finally {
      fs.rmSync(outside, { recursive: true, force: true });
    }
    for (const invalid of [
      `${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan17-sibling`,
      `${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan17/child`,
      `${PLAN13_PHASE_RELATIVE}/evidence/../2026-11-16-plan17`,
      `/${PLAN13_PHASE_RELATIVE}/evidence/2026-11-16-plan17`,
      `${PLAN13_PHASE_RELATIVE}\\evidence\\2026-11-16-plan17`,
    ]) expect(() => resolvePlan13BundleDir(root, invalid)).toThrow();
  } finally {
    fs.rmSync(root, { recursive: true, force: true });
  }
}

function resolveAdminCatalogBrowserSource(repoRoot, relative) {
  if (
    typeof relative !== "string" ||
    !relative ||
    path.isAbsolute(relative) ||
    relative.includes("\\") ||
    relative.split("/").some((part) => !part || part === "." || part === "..")
  ) {
    throw new Error(`source path is not canonical and repository-relative: ${relative}`);
  }
  const root = fs.realpathSync(repoRoot);
  const candidates = [path.resolve(root, relative)];
  if (!relative.startsWith("accrue_admin/")) candidates.push(path.resolve(root, "accrue_admin", relative));
  const resolveCandidate = (candidate) => {
    const lexicalRelative = path.relative(root, candidate);
    if (!lexicalRelative || lexicalRelative.startsWith(`..${path.sep}`) || lexicalRelative === ".." || path.isAbsolute(lexicalRelative)) {
      throw new Error(`source escaped repository root: ${relative}`);
    }
    let current = root;
    const parts = lexicalRelative.split(path.sep);
    for (let index = 0; index < parts.length; index += 1) {
      current = path.join(current, parts[index]);
      let stat;
      try { stat = fs.lstatSync(current); }
      catch (error) { if (error.code === "ENOENT" || error.code === "ENOTDIR") return null; throw error; }
      if (stat.isSymbolicLink()) {
        const target = fs.realpathSync(current);
        const targetRelative = path.relative(root, target);
        if (targetRelative.startsWith(`..${path.sep}`) || targetRelative === ".." || path.isAbsolute(targetRelative)) throw new Error(`source symlink escapes repository root: ${relative}`);
        throw new Error(`source path contains a symlink component: ${relative}`);
      }
      if (index < parts.length - 1 && !stat.isDirectory()) return null;
    }
    if (!fs.statSync(candidate).isFile()) return null;
    const physical = fs.realpathSync(candidate);
    const physicalRelative = path.relative(root, physical);
    if (physicalRelative.startsWith(`..${path.sep}`) || physicalRelative === ".." || path.isAbsolute(physicalRelative)) throw new Error(`source resolved outside repository root: ${relative}`);
    return physical;
  };
  const targets = candidates.map(resolveCandidate).filter(Boolean);
  if (!targets.length) throw new Error(`browser source is missing: ${relative}`);
  const samePhysicalTarget = targets.length < 2 || (fs.statSync(targets[0]).dev === fs.statSync(targets[1]).dev && fs.statSync(targets[0]).ino === fs.statSync(targets[1]).ino);
  if (targets.length > 1 && !samePhysicalTarget) throw new Error(`browser source is ambiguous across direct/app-relative targets: ${relative}`);
  return targets[0];
}

  test("Plan20 catalog destinations accept only the fixed dated basenames", () => {
  assertPlan20BundleSelectorContract();
});

test("Plan18 sample framing and scoped-landmark contracts", async ({ page }) => {
  await page.setContent(`
    <style>
      html, body { margin: 0; }
      #psb-live-container { height: 900px; overflow-y: auto; }
      .ax-invoice-detail-page { height: 2200px; padding-top: 1000px; box-sizing: border-box; }
      .ax-summary-card { height: 380px; margin: 0 24px; padding: 16px; box-sizing: border-box; }
      [data-ax-action-band] { height: 120px; margin: 24px; }
    </style>
    <main id="psb-live-container">
      <article class="ax-invoice-detail-page">
        <section class="ax-summary-card">
          <h2>Invoice INV-2048 · Paid</h2>
          <dl data-ax-summary-list>
            <div><dt>Status</dt><dd>Paid</dd></div>
            <div><dt>Amount remaining</dt><dd>$0.00</dd></div>
            <div><dt>Amount paid</dt><dd>$42.00</dd></div>
          </dl>
        </section>
        <section data-ax-action-band>View the next step</section>
      </article>
    </main>
    <details id="webhook-raw-payload" open>
      <summary class="ax-disclosure-summary">Raw payload</summary>
      <pre>{"id":"evt_plan18"}</pre>
    </details>
  `);

  const card = page.locator(".ax-summary-card");
  const before = await page.locator("#psb-live-container").evaluate((element) => element.scrollTop);
  const scroll = await positionPlan18InvoiceSummary(card);
  const after = await page.locator("#psb-live-container").evaluate((element) => element.scrollTop);
  expect(scroll.moved).toBe(true);
  expect(after).not.toBe(before);

  for (const selector of [".ax-summary-card", '[data-ax-summary-list] dt', "[data-ax-action-band]"]) {
    const matches = page.locator(selector);
    const count = await matches.count();
    for (let index = 0; index < count; index += 1) {
      const landmark = matches.nth(index);
      const bounds = await landmark.evaluate((element) => {
        const rect = element.getBoundingClientRect();
        const points = [];
        for (const y of [0.1, 0.5, 0.9]) for (const x of [0.1, 0.5, 0.9]) {
          const px = rect.left + rect.width * x;
          const py = rect.top + rect.height * y;
          const hit = document.elementFromPoint(px, py);
          points.push(Boolean(hit && (hit === element || element.contains(hit))));
        }
        return { top: rect.top, bottom: rect.bottom, points };
      });
      expect(bounds.top).toBeGreaterThanOrEqual(0);
      expect(bounds.bottom).toBeLessThanOrEqual(900);
      expect(bounds.points).toHaveLength(9);
      expect(bounds.points.every(Boolean)).toBe(true);
    }
  }

  const spec = PLAN16_SAMPLE_REGION_CASES["screen.webhook.detail::raw_payload"];
  const summary = spec.landmarks[0];
  expect(summary.selector).toBe("#webhook-raw-payload > summary.ax-disclosure-summary");
  const lookup = plan18LandmarkLookupSelector(spec, summary);
  expect(lookup).toBe(":scope > summary.ax-disclosure-summary");
  const disclosure = page.locator("#webhook-raw-payload");
  await expect(disclosure.locator(lookup)).toHaveCount(1);
  await expect(disclosure.locator(lookup)).toHaveText("Raw payload");
  await expect(disclosure.locator(":scope > pre")).toHaveText('{"id":"evt_plan18"}');
});

test("Plan16 sample source-region selection is limited to three light viewport-1280 cases", () => {
  const pairs = [
    { entry_id: "screen.invoice.detail", state: "success" },
    { entry_id: "screen.invoice.detail", state: "tax_failure" },
    { entry_id: "screen.webhook.detail", state: "raw_payload" },
  ];
  const themes = ["light", "dark"];
  const widths = ["viewport-320", "viewport-321", "viewport-1280", "embedded-320", "embedded-321"].map((name) => ({ name }));
  const selected = [];
  for (const pair of pairs) {
    for (const theme of themes) {
      for (const width of widths) {
        if (plan16SampleRegionFor(pair, width, theme, true)) selected.push(`${pair.entry_id}::${pair.state}::${theme}::${width.name}`);
        expect(plan16SampleRegionFor(pair, width, theme, false)).toBeNull();
      }
    }
  }
  expect(selected.sort()).toEqual(Object.keys(PLAN16_SAMPLE_REGION_CASES).map((pairId) => `${pairId}::light::viewport-1280`).sort());
  expect(plan16SampleRegionFor(pairs[0], widths[2], "dark", true)).toBeNull();
  expect(plan16SampleRegionFor({ entry_id: "screen.customer.detail", state: "default" }, widths[2], "light", true)).toBeNull();
});

function matchesPatternContractDocumentation(pair, routePath, facts) {
  const slug = pair.entry_id.startsWith("pattern.group.")
    ? pair.entry_id.slice("pattern.group.".length)
    : "";
  return Boolean(
    pair.tier === "Pattern" &&
    pair.story_ref === PATTERN_CONTRACT_STORY &&
    (pair.source_refs || []).some((reference) => reference.path === "accrue_admin/lib/accrue_admin/dev/component_registry.ex") &&
    routePath === PATTERN_CONTRACT_ROUTE &&
    facts.pattern_contract?.page_marker === true &&
    facts.pattern_contract?.group_slug === slug &&
    facts.pattern_contract?.state_marker === pair.state &&
    facts.pattern_contract?.rendered_control_count === 0
  );
}

const {
  assertStorybookAssetsLoaded,
  axeFailureDetails,
  discoverStorybookStoryUrls,
  loadPhase2571BatchManifest,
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

  test.describe("Phase 256.1 plan20 focused preflight", () => {
    test("Phase 256.1 plan20 focused evidence preflight", async ({ page }, testInfo) => {
      test.skip(testInfo.project.name !== "chromium-desktop", "Plan 20 focused evidence preflight runs once in the desktop project");
      test.setTimeout(180_000);
      assertPlan20BundleSelectorContract();
      expect(process.env.PHASE252_E2E_LANE, "the focused preflight must seed only its owned admin-test database").toBe("admin-test");

      const startedAt = new Date().toISOString();
      const startedMs = Date.now();
      const repoRoot = path.resolve(__dirname, "..", "..");
      const phaseDir = path.join(repoRoot, PLAN13_PHASE_RELATIVE);
      const preflightDir = path.join(phaseDir, "evidence", "2026-11-20-plan21-plan20-preflight");
      const catalogPath = path.join(preflightDir, "256.1-CATALOG.json");
      const catalogBytes = fs.readFileSync(catalogPath);
      const catalog = JSON.parse(catalogBytes.toString("utf8"));
      const sha256 = (bytes) => require("crypto").createHash("sha256").update(bytes).digest("hex");
      const sourceFileDigests = catalog.source_file_digests || {};
      const actualSourceFileDigests = {};
      const sourceDigestMismatches = [];
      for (const [relative, expectedDigest] of Object.entries(sourceFileDigests)) {
        let absolute;
        try {
          absolute = resolveAdminCatalogBrowserSource(repoRoot, relative);
        } catch (error) {
          sourceDigestMismatches.push({ path: relative, expected: expectedDigest, actual: error.message });
          continue;
        }
        const actualDigest = sha256(fs.readFileSync(absolute));
        actualSourceFileDigests[relative] = actualDigest;
        if (actualDigest !== expectedDigest) sourceDigestMismatches.push({ path: relative, expected: expectedDigest, actual: actualDigest });
      }
      expect(sourceDigestMismatches, "preflight catalog source snapshot must match current source").toEqual([]);

      const entryFor = (entryId) => {
        const entry = (catalog.entries || []).find((candidate) => candidate.id === entryId);
        if (!entry) throw new Error(`Plan 20 preflight catalog is missing ${entryId}`);
        return entry;
      };
      const stateFor = (entry, stateName) => {
        const state = (entry.state_matrix || []).find((candidate) => candidate.name === stateName && candidate.applicable);
        if (!state) throw new Error(`Plan 20 preflight catalog is missing applicable ${entry.id}/${stateName}`);
        return state;
      };
      const storyPath = (storyRef) => "/billing/dev/storybook/" + storyRef.replace(/^storybook\//, "").replace(/\.story\.exs$/, "");
      const flowEntry = entryFor("flow.payment-investigation");
      const flowState = stateFor(flowEntry, "journey");
      const paymentEntry = entryFor("screen.payment.detail");
      const paymentState = stateFor(paymentEntry, "questioned_payment");
      const routeCases = [
        {
          route: `${storyPath(flowState.story || flowEntry.story_refs[0])}?tab=payment_journey`,
          expectedEntry: "flow.payment-investigation",
          expectedState: "journey",
          selector: '[data-flow-entry="flow.payment-investigation"][data-flow-state="journey"]',
        },
        {
          route: `${storyPath(paymentState.story || paymentEntry.story_refs[0])}?tab=payment_detail_questioned_payment`,
          expectedEntry: "screen.payment.detail",
          expectedState: "questioned_payment",
          selector: '[data-catalog-entry="screen.payment.detail"][data-catalog-state="questioned_payment"]',
        },
      ];

      const routeChecks = [];
      let activeDiagnostics = null;
      const freshDiagnostics = () => ({
        console_errors: [],
        page_errors: [],
        failed_requests: [],
        failed_responses: [],
        script_responses: [],
        websockets: [],
      });
      page.on("console", (message) => {
        if (activeDiagnostics && message.type() === "error") activeDiagnostics.console_errors.push(message.text().slice(0, 500));
      });
      page.on("pageerror", (error) => {
        if (activeDiagnostics) activeDiagnostics.page_errors.push(error.message.slice(0, 500));
      });
      page.on("requestfailed", (request) => {
        if (!activeDiagnostics) return;
        activeDiagnostics.failed_requests.push({ method: request.method(), url: new URL(request.url()).pathname, error: (request.failure()?.errorText || "unknown failure").slice(0, 250) });
      });
      page.on("response", (response) => {
        if (!activeDiagnostics) return;
        if (response.request().resourceType() === "script") {
          activeDiagnostics.script_responses.push({ status: response.status(), url: new URL(response.url()).pathname, content_type: response.headers()["content-type"] || "" });
        }
        if (response.status() >= 400) activeDiagnostics.failed_responses.push({ status: response.status(), url: new URL(response.url()).pathname });
      });
      page.on("websocket", (socket) => {
        if (!activeDiagnostics) return;
        const diagnostic = { path: new URL(socket.url()).pathname, socket_errors: [], sent_frames: 0, received_frames: 0, closed: false };
        activeDiagnostics.websockets.push(diagnostic);
        socket.on("socketerror", (error) => diagnostic.socket_errors.push(error.slice(0, 250)));
        socket.on("framesent", () => diagnostic.sent_frames++);
        socket.on("framereceived", () => diagnostic.received_frames++);
        socket.on("close", () => { diagnostic.closed = true; });
      });

      await page.emulateMedia({ reducedMotion: "reduce" });
      await seedAdminCatalogStorybook(page);
      for (const routeCase of routeCases) {
        const diagnostics = freshDiagnostics();
        activeDiagnostics = diagnostics;
        try {
          await page.goto(routeCase.route);
          await page.locator("body").waitFor({ state: "attached" });
          await waitForStoryLiveView(page, routeCase.route, diagnostics);
          const marker = page.locator(routeCase.selector);
          const markerCount = await marker.count();
          const markerVisible = markerCount === 1 && await marker.isVisible();
          routeChecks.push({ route: routeCase.route, expected_case_id: `${routeCase.expectedEntry}::${routeCase.expectedState}`, liveview_connected: true, marker_count: markerCount, marker_visible: markerVisible, diagnostics });
        } catch (error) {
          routeChecks.push({ route: routeCase.route, expected_case_id: `${routeCase.expectedEntry}::${routeCase.expectedState}`, liveview_connected: false, marker_count: 0, marker_visible: false, error: error.message, diagnostics });
        }
      }

      const connectedEntry = entryFor("screen.connected-account.collection");
      const connectedState = stateFor(connectedEntry, "filtered_empty");
      const connectedPair = { entry_id: connectedEntry.id, tier: connectedEntry.tier, state: connectedState.name, source_refs: connectedEntry.source_refs || [] };
      const connectedStory = connectedState.story || connectedEntry.story_refs[0];
      const connectedRoute = `${storyPath(connectedStory)}?tab=collection_filtered_empty`;
      const connectedDiagnostics = freshDiagnostics();
      activeDiagnostics = connectedDiagnostics;
      const measurements = [];
      const measurementFailures = [];
      const themes = ["light", "dark"];
      const widths = [
        { name: "viewport-320", viewport: 320 },
        { name: "viewport-321", viewport: 321 },
        { name: "viewport-1280", viewport: 1280 },
        { name: "embedded-320", viewport: 1280, container: 320 },
        { name: "embedded-321", viewport: 1280, container: 321 },
      ];
      try {
        await page.goto(connectedRoute);
        await page.locator("body").waitFor({ state: "attached" });
        await waitForStoryLiveView(page, connectedRoute, connectedDiagnostics);
        const marker = page.locator(selectorForPair(connectedPair));
        if ((await marker.count()) !== 1 || !(await marker.isVisible())) throw new Error("Connected-account filtered_empty catalog marker did not enumerate exactly once");
        for (const theme of themes) {
          await setSettledThemeForScan(page, theme);
          for (const width of widths) {
            const caseId = `${connectedPair.entry_id}::${connectedPair.state}::${theme}::${width.name}`;
            const row = { entry_id: connectedPair.entry_id, tier: connectedPair.tier, state: connectedPair.state, theme, width: width.name, source_refs: connectedPair.source_refs, measured_property: {}, result: "failed", error: "" };
            try {
              await page.setViewportSize({ width: width.viewport, height: 900 });
              await configureCatalogPairWidths(page, [connectedPair], width);
              const axeByPair = await scanCatalogAxeBatch(page, [connectedPair], AxeBuilder);
              await scanCatalogTarget(page, connectedPair, width, selectorForPair(connectedPair), row, theme, axeByPair.get(connectedPair.entry_id + "\u0000" + connectedPair.state) || [], expect, true);
              if (!row.error) row.result = "passed";
              if (!hasCompleteCatalogMeasurement(row)) measurementFailures.push(`${caseId}: measurement is incomplete`);
            } catch (error) {
              row.error = error.message;
              measurementFailures.push(`${caseId}: ${error.message}`);
            }
            measurements.push({ case_id: caseId, measured: hasCompleteCatalogMeasurement(row), result: row.result, error: row.error, geometry: row.measured_property.geometry || null, keyboard: row.measured_property.keyboard || null, axe_critical_serious: row.measured_property.axe_critical_serious || null });
          }
        }
      } catch (error) {
        measurementFailures.push(`screen.connected-account.collection::filtered_empty: ${error.message}`);
      }

      const finishedAt = new Date().toISOString();
      const expectedMeasurementCaseIds = themes.flatMap((theme) => widths.map((width) => `${connectedPair.entry_id}::${connectedPair.state}::${theme}::${width.name}`));
      const measuredCaseIds = measurements.map((row) => row.case_id);
      const focusedReceipt = {
          schema_version: 1,
          command: "ACCRUE_ADMIN_E2E_BRAND_PROFILE=accrue PLAYWRIGHT_JSON_OUTPUT_FILE=../.planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/evidence/2026-11-20-plan21-plan20-preflight/checks/PLAYWRIGHT-FOCUSED-ADMIN-TEST.json node scripts/dev/phase252_lab.mjs browser --lane admin-test -- e2e/admin-storybook-a11y-phase200.spec.js --project=chromium-desktop --workers=1 --grep 'Phase 256\\.1 plan20 focused evidence preflight$' --output=../.planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/evidence/2026-11-20-plan21-plan20-preflight/checks/browser-runner-admin-test-focused --reporter=json",
          lane: process.env.PHASE252_E2E_LANE,
          database: process.env.PHASE252_E2E_DATABASE,
          partition: process.env.PHASE252_E2E_PARTITION,
          owned_cleanup: "phase252_lab owns and tears down the disposable admin-test process group and database when the Playwright child exits",
          started_at: startedAt,
          finished_at: finishedAt,
          elapsed_ms: Date.now() - startedMs,
          source_snapshot: {
            catalog_path: path.relative(repoRoot, catalogPath).split(path.sep).join("/"),
            catalog_revision: catalog.revision,
            catalog_sha256: sha256(catalogBytes),
            source_file_count: Object.keys(sourceFileDigests).length,
            source_file_digests: sourceFileDigests,
            actual_source_file_digests: actualSourceFileDigests,
            source_digest_mismatches: sourceDigestMismatches,
          },
          route_checks: routeChecks,
          connected_account_filtered_empty: { route: connectedRoute, expected_case_ids: expectedMeasurementCaseIds, measured_case_ids: measuredCaseIds, observations: measurements, measurement_failures: measurementFailures },
        };
      const focusedReceiptBytes = JSON.stringify(focusedReceipt, null, 2) + "\n";
      fs.writeFileSync(path.join(preflightDir, "checks", `focused-preflight-${startedMs}.json`), focusedReceiptBytes, { flag: "wx" });
      await testInfo.attach("plan20-focused-preflight.json", {
        body: focusedReceiptBytes,
        contentType: "application/json",
      });

      expect(routeChecks.map((row) => row.liveview_connected && row.marker_visible), "both failed billing routes must connect and enumerate expected markers").toEqual([true, true]);
      expect(measuredCaseIds.sort(), "all ten focused connected-account variants must be measured").toEqual(expectedMeasurementCaseIds.sort());
      expect(measurements.every((row) => row.measured), "every focused geometry, keyboard and Axe observation must be complete").toBe(true);
      expect(measurementFailures, "measurement gaps must remain visible").toEqual([]);
    });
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
      const reviewMode = Boolean(process.env.ADMIN_REVIEW_2571_BATCH);
      const bundleSelector = process.env.ACCRUE_ADMIN_CATALOG_BUNDLE_DIR;
      const sampleSelector = process.env.ACCRUE_ADMIN_CATALOG_SAMPLE_CASES;
      const bundleMode = bundleSelector !== undefined;
      const sampleMode = bundleMode && sampleSelector !== undefined;
      const reviewSelectorNames = [
        "ADMIN_REVIEW_2571_BATCH",
        "ADMIN_REVIEW_2571_SLICE",
        "ADMIN_REVIEW_2571_CASES",
        "ADMIN_REVIEW_2571_OUTPUT",
        "ADMIN_REVIEW_2571_WIDTHS",
        "ADMIN_REVIEW_2571_SUPPLEMENTAL_REGION",
      ];
      if (sampleSelector !== undefined && !bundleMode) {
        throw new Error("ACCRUE_ADMIN_CATALOG_SAMPLE_CASES requires the Plan 13 bundle selector");
      }
      if (bundleMode && !bundleSelector) throw new Error("ACCRUE_ADMIN_CATALOG_BUNDLE_DIR cannot be empty");
      if (bundleMode && reviewSelectorNames.some((name) => process.env[name] !== undefined)) {
        throw new Error("Plan 13 bundle capture cannot be combined with Phase 257.1 review selectors");
      }
      if (bundleMode) assertPlan20BundleSelectorContract();
      const bundleDir = bundleMode ? resolvePlan13BundleDir(repoRoot, bundleSelector) : null;
      if (sampleMode && !sampleSelector.trim()) throw new Error("ACCRUE_ADMIN_CATALOG_SAMPLE_CASES cannot be empty");
      const phase2571Dir = path.join(repoRoot, ".planning", "phases", "257.1-admin-scenario-design-review-and-coverage");
      const phaseDir = reviewMode
        ? phase2571Dir
        : bundleMode
          ? bundleDir
        : path.join(repoRoot, ".planning", "phases", "256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook");
      const catalogPath = path.join(phaseDir, reviewMode ? "257.1-CATALOG.json" : "256.1-CATALOG.json");
      const catalogBytes = fs.readFileSync(catalogPath);
      const catalog = JSON.parse(catalogBytes.toString("utf8"));
      const reviewBatch = process.env.ADMIN_REVIEW_2571_BATCH || "";
      const reviewSlice = process.env.ADMIN_REVIEW_2571_SLICE || "all";
      const reviewOutput = process.env.ADMIN_REVIEW_2571_OUTPUT || "";
      const supplementalRegionMode = process.env.ADMIN_REVIEW_2571_SUPPLEMENTAL_REGION || "";
      const reviewManifestPath = path.join(phase2571Dir, "257.1-BATCHES.json");
      const reviewManifest = loadPhase2571BatchManifest(reviewMode, reviewBatch, reviewManifestPath);
      const activityDevelopmentBatch = reviewManifest
        ? (reviewManifest.batches || []).find((batch) => batch.name === "activity-development")
        : null;
      const activityDevelopmentExceptionPairs = [...new Set((activityDevelopmentBatch?.remaining_case_ids || [])
        .map((id) => id.split("::").slice(0, 2).join("::")))]
        .filter((id) => id.startsWith("screen."))
        .sort();
      if (process.env.ADMIN_REVIEW_2571_WIDTHS && !reviewMode) {
        throw new Error("Phase 257.1 width selection requires review mode");
      }
      const auditDeliverySupplementalPairs = {
        "audit-delivery-primary-content": [
          "area.audit-delivery::catalog",
          "screen.event.collection::default",
          "screen.event.collection::duplicate_labels",
          "screen.event.collection::empty",
          "screen.event.collection::loading",
          "screen.event.collection::long_content",
          "screen.event.collection::summary_unavailable",
          "screen.event.detail::default",
          "screen.event.detail::long_content",
          "screen.event.detail::unavailable",
          "screen.webhook.collection::bulk_review",
          "screen.webhook.collection::default",
          "screen.webhook.collection::duplicate_labels",
          "screen.webhook.collection::empty",
          "screen.webhook.collection::loading",
          "screen.webhook.collection::long_content",
          "screen.webhook.collection::queue_empty",
          "screen.webhook.collection::replay_result_unknown",
          "screen.webhook.detail::activity_empty",
          "screen.webhook.detail::ambiguous",
          "screen.webhook.detail::default",
          "screen.webhook.detail::long_content",
          "screen.webhook.detail::non_replayable",
          "screen.webhook.detail::raw_payload",
          "screen.webhook.detail::replay_confirmation",
          "screen.webhook.detail::unavailable",
        ],
        "audit-delivery-area-source-sections": ["area.audit-delivery::catalog"],
        "audit-delivery-event-detail-related": ["screen.event.detail::default"],
        "audit-delivery-event-detail-payload": ["screen.event.detail::long_content"],
        "audit-delivery-flow-event-entry": ["flow.event-investigation::journey"],
        "audit-delivery-flow-event-review": ["flow.event-investigation::journey"],
        "audit-delivery-flow-event-return": ["flow.event-investigation::journey"],
        "audit-delivery-flow-webhook-entry": ["flow.webhook-recovery::journey"],
        "audit-delivery-flow-webhook-review": ["flow.webhook-recovery::journey"],
        "audit-delivery-flow-webhook-uncertainty": ["flow.webhook-recovery::journey"],
        "audit-delivery-flow-webhook-return": ["flow.webhook-recovery::journey"],
        "audit-delivery-flow-outcome-return": [
          "flow.event-investigation::journey",
          "flow.webhook-recovery::journey",
        ],
      };
      const activityDevelopmentSupplementalPairs = {
        "activity-development-primary-content": [
          "area.activity-development::catalog",
          "screen.activity-development.dashboard::success",
          "screen.development.clock::success",
          "screen.development.component-kitchen::success",
          "screen.development.email-preview::success",
          "screen.development.fake-inspect::success",
          "screen.development.webhook-fixtures::success",
        ],
        "activity-development-component-content": ["screen.development.component-kitchen::success"],
        "activity-development-component-long-content": ["screen.development.component-kitchen::long_content"],
        "activity-development-exception-content": activityDevelopmentExceptionPairs,
        "activity-development-flow-overview": ["flow.activity-development-review::journey"],
        "activity-development-flow-event-detail": ["flow.activity-development-review::journey"],
        "activity-development-flow-return": ["flow.activity-development-review::journey"],
        "activity-development-flow-return-destination": ["flow.activity-development-review::journey"],
        "development-tool-flow-selection": ["flow.development-tool-inspection::journey"],
        "development-tool-flow-return": ["flow.development-tool-inspection::journey"],
        "development-tool-flow-return-destination": ["flow.development-tool-inspection::journey"],
      };
      const connectedAccountsBatch = reviewMode
        ? (JSON.parse(fs.readFileSync(path.join(phase2571Dir, "257.1-BATCHES.json"), "utf8")).batches || [])
          .find((batch) => batch.name === "connected-accounts")
        : null;
      const connectedAccountPairs = new Set(((reviewSlice === "ordinary"
        ? connectedAccountsBatch?.ordinary_case_ids
        : connectedAccountsBatch?.case_ids) || [])
        .map((id) => id.split("::").slice(0, 2).join("::")));
      const collectionStatePairs = [...connectedAccountPairs].filter((id) => id.startsWith("screen.connected-account.collection::"));
      const detailStatePairs = [...connectedAccountPairs].filter((id) => id.startsWith("screen.connected-account.detail::"));
      const connectedAccountsSupplementalPairs = {
        "connected-accounts-primary-content": [...connectedAccountPairs],
        "connected-accounts-collection-rows": collectionStatePairs.filter((id) =>
          ["default", "boundary", "duplicate_labels", "long_content", "stale_unknown"].includes(id.split("::")[1]),
        ),
        "connected-accounts-collection-outcomes": collectionStatePairs.filter((id) =>
          ["first_run_empty", "filtered_empty", "loading", "queue_empty"].includes(id.split("::")[1]),
        ),
        "connected-accounts-collection-lens": collectionStatePairs.filter((id) =>
          ["filtered_empty", "queue_empty"].includes(id.split("::")[1]),
        ),
        "connected-accounts-detail-core-content": detailStatePairs,
        "connected-accounts-detail-review-preview": ["screen.connected-account.detail::review_override"],
        "connected-accounts-flow-evidence": ["flow.connected-account-investigation::journey"],
        "connected-accounts-flow-override-review": ["flow.connected-account-investigation::journey"],
        "connected-accounts-flow-return": ["flow.connected-account-investigation::journey"],
      };
      const commercialSupplementalPairs = {
        "commercial-area-source-sections": ["area.commercial::catalog"],
        "commercial-collection-results": [
          "screen.coupon.collection::default",
          "screen.promotion-code.collection::default",
        ],
        "commercial-collection-outcomes": [
          "screen.coupon.collection::queue_empty",
          "screen.coupon.collection::filtered_empty",
          "screen.coupon.collection::loading",
          "screen.coupon.collection::boundary",
          "screen.coupon.collection::long_content",
          "screen.coupon.collection::duplicate_labels",
          "screen.promotion-code.collection::queue_empty",
          "screen.promotion-code.collection::filtered_empty",
          "screen.promotion-code.collection::loading",
          "screen.promotion-code.collection::boundary",
          "screen.promotion-code.collection::long_content",
          "screen.promotion-code.collection::duplicate_labels",
        ],
        "commercial-coupon-related-codes": ["screen.coupon.detail::default"],
        "commercial-coupon-empty-relation": ["screen.coupon.detail::no_promotion_codes"],
        "commercial-coupon-projection-terms": ["screen.coupon.detail::default"],
        "commercial-coupon-projection-outcomes": [
          "screen.coupon.detail::missing_evidence",
          "screen.coupon.detail::boundary",
          "screen.coupon.detail::long_content",
        ],
        "commercial-coupon-detail-summary-card": [
          "screen.coupon.detail::no_promotion_codes",
          "screen.coupon.detail::missing_evidence",
          "screen.coupon.detail::boundary",
          "screen.coupon.detail::long_content",
        ],
        "commercial-coupon-detail-summary-list": [
          "screen.coupon.detail::no_promotion_codes",
          "screen.coupon.detail::missing_evidence",
          "screen.coupon.detail::boundary",
          "screen.coupon.detail::long_content",
        ],
        "commercial-promotion-parent-coupon": ["screen.promotion-code.detail::default"],
        "commercial-promotion-no-parent": ["screen.promotion-code.detail::no_coupon"],
        "commercial-promotion-redemption-boundaries": ["screen.promotion-code.detail::default"],
        "commercial-promotion-boundary-outcomes": [
          "screen.promotion-code.detail::missing_evidence",
          "screen.promotion-code.detail::boundary",
          "screen.promotion-code.detail::long_content",
        ],
        "commercial-promotion-detail-summary-card": [
          "screen.promotion-code.detail::no_coupon",
          "screen.promotion-code.detail::missing_evidence",
          "screen.promotion-code.detail::boundary",
          "screen.promotion-code.detail::long_content",
        ],
        "commercial-promotion-detail-summary-list": [
          "screen.promotion-code.detail::no_coupon",
          "screen.promotion-code.detail::missing_evidence",
          "screen.promotion-code.detail::boundary",
          "screen.promotion-code.detail::long_content",
        ],
        "commercial-detail-read-unavailable": [
          "screen.coupon.detail::read_unavailable",
          "screen.promotion-code.detail::read_unavailable",
        ],
        "commercial-flow-entry": [
          "flow.coupon-review::journey",
          "flow.promotion-code-review::journey",
        ],
        "commercial-flow-review": [
          "flow.coupon-review::journey",
          "flow.promotion-code-review::journey",
        ],
        "commercial-flow-return": [
          "flow.coupon-review::journey",
          "flow.promotion-code-review::journey",
        ],
      };
      const supplementalRegionModes = new Set([
        "subscription-detail-outcome-and-billing",
        "customer-detail-outcome-and-evidence",
        "billing-records-content-and-outcomes",
        "billing-records-action-band",
        "billing-records-outcome-feedback",
        "billing-records-collection-content",
        "billing-records-invoice-detail-content",
        "billing-records-invoice-success-content",
        "recovery-primary-content",
        "recovery-campaign-timeline-detail",
        "recovery-overview-queue-detail",
        "recovery-overview-funnel-detail",
        "recovery-overview-wide-funnel-detail",
        "recovery-overview-mobile-card-first",
        "recovery-overview-mobile-card-second",
        "recovery-flow-overview",
        "recovery-flow-history",
        "recovery-flow-return",
        ...Object.keys(activityDevelopmentSupplementalPairs),
        ...Object.keys(auditDeliverySupplementalPairs),
        ...Object.keys(connectedAccountsSupplementalPairs),
        ...Object.keys(commercialSupplementalPairs),
      ]);
      if (supplementalRegionMode && !supplementalRegionModes.has(supplementalRegionMode)) {
        throw new Error("unsupported Phase 257.1 supplemental region capture mode");
      }
      if (supplementalRegionMode && !reviewMode) {
        throw new Error("Phase 257.1 supplemental region captures require review mode");
      }
      if (reviewMode && (!reviewOutput || !["pilot"].includes(reviewBatch) && !fs.existsSync(path.join(phase2571Dir, "257.1-BATCHES.json")))) {
        throw new Error("Phase 257.1 capture requires a phase-local output and an existing batch manifest (pilot is the only pre-manifest selector)");
      }
      const outputBase = reviewMode
        ? path.resolve(repoRoot, reviewOutput)
        : path.resolve(__dirname, "..", process.env.PLAYWRIGHT_OUTPUT_DIR || "test-results");
      if (bundleMode) {
        const expectedOutputName = sampleMode ? "sample" : "browser";
        const outputRelative = path.relative(bundleDir, outputBase);
        const outputStat = fs.lstatSync(outputBase);
        if (
          outputRelative !== expectedOutputName ||
          outputStat.isSymbolicLink() ||
          !outputStat.isDirectory() ||
          fs.realpathSync(outputBase) !== outputBase
        ) {
          throw new Error(`Plan 13 output root must be the real, fresh bundle ${expectedOutputName} directory`);
        }
        if (fs.readdirSync(outputBase).length > 0) {
          throw new Error(`Plan 13 output root must be empty before this run: ${outputRelative}`);
        }
      }
      const startedAt = process.env.ADMIN_CATALOG_LANE_STARTED_AT || new Date().toISOString();
      const producingCommand =
        process.env.ADMIN_CATALOG_PRODUCING_COMMAND || "npm run phase200:storybook";
      const runId = crypto.randomUUID();
      const outputDir = reviewMode || bundleMode ? path.join(outputBase, `run-${runId}`) : outputBase;
      if (reviewMode) {
        const relativeOutput = path.relative(phase2571Dir, outputBase);
        if (relativeOutput === ".." || relativeOutput.startsWith(`..${path.sep}`) || path.isAbsolute(relativeOutput)) {
          throw new Error("ADMIN_REVIEW_2571_OUTPUT must remain inside the Phase 257.1 directory");
        }
        fs.mkdirSync(outputBase, { recursive: true });
        fs.mkdirSync(outputDir);
      }
      if (bundleMode) fs.mkdirSync(outputDir);
      const receiptPath = path.join(outputDir, reviewMode ? "257.1-capture-receipt.json" : "admin-catalog-browser-receipt.json");
      const measurementsName = reviewMode ? "257.1-rendered-cases.json" : "admin-catalog-rendered-cases.json";
      const measurementsPath = path.join(outputDir, measurementsName);
      const runManifestPath = path.join(outputDir, "run-manifest.json");
      const themes = ["light", "dark"];
      const allWidths = [
        { name: "viewport-320", viewport: 320 },
        { name: "viewport-321", viewport: 321 },
        { name: "viewport-1280", viewport: 1280 },
        { name: "embedded-320", viewport: 1280, container: 320 },
        { name: "embedded-321", viewport: 1280, container: 321 },
      ];
      const requestedWidths = process.env.ADMIN_REVIEW_2571_WIDTHS
        ? process.env.ADMIN_REVIEW_2571_WIDTHS.split(",").map((item) => item.trim()).filter(Boolean)
        : allWidths.map((width) => width.name);
      const unknownWidths = requestedWidths.filter((name) => !allWidths.some((width) => width.name === name));
      if (unknownWidths.length || new Set(requestedWidths).size !== requestedWidths.length) {
        throw new Error(`invalid Phase 257.1 width selection: ${unknownWidths.join(", ") || "duplicate width"}`);
      }
      const widths = allWidths.filter((width) => requestedWidths.includes(width.name));
      if (widths.length === 0) throw new Error("Phase 257.1 width selection is empty");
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
        if (bundleMode) {
          const descriptor = JSON.parse(fs.readFileSync(resolveBrowserSource("scripts/dev/admin_catalog_browser_sources.json"), "utf8"));
          if (descriptor.schema_version !== 1) throw new Error("canonical browser source descriptor schema differs");
          const paths = new Set([...(descriptor.common_paths || []), ...(descriptor.driver_paths || [])]);
          const add = (value) => { if (typeof value === "string" && value) paths.add(value); };
          const addReferences = (references) => { for (const reference of references || []) add(reference?.path); };
          for (const entry of catalog.entries || []) {
            addReferences([...(entry.source_refs || []), ...(entry.evidence || []).flatMap((item) => item.source_refs || [])]);
            for (const story of [...(entry.story_refs || []), ...(entry.discovered_story_refs || [])]) add(story);
            for (const state of entry.state_matrix || []) { add(state.source); add(state.story); }
          }
          for (const section of catalog.rendered_sections || []) for (const source of section.source_files || []) add(source);
          for (const action of catalog.rendered_actions || []) for (const source of action.source_files || []) add(source);
          const discovery = descriptor.support_discovery;
          const supportDirectory = path.resolve(repoRoot, discovery.directory);
          const rootRelative = path.relative(repoRoot, supportDirectory);
          if (rootRelative.startsWith(`..${path.sep}`) || path.isAbsolute(rootRelative)) throw new Error("canonical support directory escaped repository root");
          for (let current = repoRoot; current !== supportDirectory;) {
            const remaining = path.relative(current, supportDirectory).split(path.sep);
            current = path.join(current, remaining[0]);
            const stat = fs.lstatSync(current);
            if (stat.isSymbolicLink() || !stat.isDirectory()) throw new Error("canonical support directory is symlinked or not a directory");
          }
          const pattern = new RegExp(discovery.filename_pattern);
          const supportNames = fs.readdirSync(supportDirectory).filter((name) => pattern.test(name)).sort();
          if (supportNames.length > discovery.maximum_matches) throw new Error("canonical support discovery exceeded its declared limit");
          for (const name of supportNames) paths.add(path.posix.join(discovery.key_prefix, name));
          return [...paths].sort();
        }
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
        const expectedPaths = sourceDigestSet();
        if (bundleMode) {
          const catalogPaths = Object.keys(catalog.source_file_digests || {}).sort();
          if (JSON.stringify(catalogPaths) !== JSON.stringify(expectedPaths)) {
            throw new Error(`exported catalog source set differs from the canonical browser inventory: expected ${expectedPaths.length}, received ${catalogPaths.length}`);
          }
        }
        for (const relative of expectedPaths) {
          if (!bundleMode) {
            const absolute = path.resolve(repoRoot, relative);
            const insideRepo = absolute !== repoRoot && absolute.startsWith(repoRoot + path.sep);
            const appRelative = path.resolve(repoRoot, "accrue_admin", relative);
            const resolved = insideRepo && fs.existsSync(absolute) ? absolute : appRelative;
            const resolvedInsideRepo = resolved !== repoRoot && resolved.startsWith(repoRoot + path.sep);
            values[relative] = resolvedInsideRepo && fs.existsSync(resolved) ? sha256(fs.readFileSync(resolved)) : "missing";
            continue;
          }
          values[relative] = sha256(fs.readFileSync(resolveBrowserSource(relative)));
          if (values[relative] !== catalog.source_file_digests[relative]) {
            throw new Error(`browser source changed after catalog export: ${relative}`);
          }
        }
        return values;
      }

      function resolveBrowserSource(relative) {
        return resolveAdminCatalogBrowserSource(repoRoot, relative);
      }

      function persistReviewRunManifest() {
        const temporaryPath = `${runManifestPath}.${crypto.randomUUID()}.tmp`;
        fs.writeFileSync(temporaryPath, JSON.stringify(runManifest, null, 2) + "\n", { flag: "wx" });
        fs.renameSync(temporaryPath, runManifestPath);
      }

      async function captureReviewEvidence(targetPage, pair, width, theme, row) {
        await targetPage.evaluate(async () => {
          if (document.fonts?.ready) await document.fonts.ready;
          await Promise.all([...document.images].map((image) => {
            if (image.complete) return Promise.resolve();
            return new Promise((resolve) => {
              image.addEventListener("load", resolve, { once: true });
              image.addEventListener("error", resolve, { once: true });
            });
          }));
          await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
        });
        const marker = targetPage.locator(selectorForPair(pair));
        await expect(marker, `${pair.entry_id}/${pair.state} is settled and visible before capture`).toBeVisible();
        const bounds = await marker.boundingBox();
        if (!bounds || bounds.width < 1 || bounds.height < 1) throw new Error("selected catalog preview has no measurable container");
        const plan16RegionSpec = plan16SampleRegionFor(pair, width, theme, sampleMode);
        let plan16RegionMeasurement = null;
        let supplementalRegion = null;
        if (supplementalRegionMode) {
          const isSubscriptionMode = supplementalRegionMode === "subscription-detail-outcome-and-billing";
          const isCustomerMode = supplementalRegionMode === "customer-detail-outcome-and-evidence";
          const isBillingRecordsMode = supplementalRegionMode === "billing-records-content-and-outcomes";
          const isBillingActionBandMode = supplementalRegionMode === "billing-records-action-band";
          const isBillingFeedbackMode = supplementalRegionMode === "billing-records-outcome-feedback";
          const isBillingCollectionContentMode = supplementalRegionMode === "billing-records-collection-content";
          const isInvoiceDetailContentMode =
            supplementalRegionMode === "billing-records-invoice-detail-content" ||
            supplementalRegionMode === "billing-records-invoice-success-content";
          const isRecoveryPrimaryContentMode = supplementalRegionMode === "recovery-primary-content";
          const isRecoveryMode = supplementalRegionMode.startsWith("recovery-");
          const isActivityDevelopmentMode = Object.hasOwn(activityDevelopmentSupplementalPairs, supplementalRegionMode);
          const isAuditDeliveryMode = Object.hasOwn(auditDeliverySupplementalPairs, supplementalRegionMode);
          const isConnectedAccountsMode = Object.hasOwn(connectedAccountsSupplementalPairs, supplementalRegionMode);
          const isCommercialMode = Object.hasOwn(commercialSupplementalPairs, supplementalRegionMode);
          const auditDeliveryPairKey = `${pair.entry_id}::${pair.state}`;
          const resultStates = new Set(["result_confirmed", "result_pending", "result_failed", "result_unconfirmed"]);
          const billingStates = new Set(["scheduled_cancellation", "incomplete_evidence"]);
          const evidenceStates = new Set(["evidence_unavailable", "incomplete_evidence"]);
          if (isAuditDeliveryMode && !auditDeliverySupplementalPairs[supplementalRegionMode].includes(auditDeliveryPairKey)) {
            throw new Error(`${supplementalRegionMode} cannot select ${auditDeliveryPairKey}`);
          }
          if (isConnectedAccountsMode && !connectedAccountsSupplementalPairs[supplementalRegionMode].includes(auditDeliveryPairKey)) {
            throw new Error(`${supplementalRegionMode} cannot select ${auditDeliveryPairKey}`);
          }
          if (isCommercialMode && !commercialSupplementalPairs[supplementalRegionMode].includes(auditDeliveryPairKey)) {
            throw new Error(`${supplementalRegionMode} cannot select ${auditDeliveryPairKey}`);
          }
          if (isActivityDevelopmentMode && !activityDevelopmentSupplementalPairs[supplementalRegionMode].includes(auditDeliveryPairKey)) {
            throw new Error(`${supplementalRegionMode} cannot select ${auditDeliveryPairKey}`);
          }
          if (
            (isBillingRecordsMode || isBillingActionBandMode || isBillingFeedbackMode || isBillingCollectionContentMode || isInvoiceDetailContentMode) &&
            ![
              "screen.invoice.collection::default",
              "screen.invoice.collection::duplicate_labels",
              "screen.invoice.collection::filtered_empty",
              "screen.invoice.collection::loading",
              "screen.invoice.collection::long_content",
              "screen.invoice.detail::default",
              "screen.invoice.detail::boundary",
              "screen.invoice.detail::success",
              "screen.invoice.detail::long_content",
              "screen.invoice.detail::missing_evidence",
              "screen.invoice.detail::tax_failure",
              "screen.payment.collection::default",
              "screen.payment.collection::duplicate_labels",
              "screen.payment.collection::filtered_empty",
              "screen.payment.collection::loading",
              "screen.payment.collection::long_content",
              "screen.payment.detail::questioned_payment",
              "screen.payment.detail::result_confirmed",
              "screen.payment.detail::result_pending",
              "screen.payment.detail::result_failed",
              "screen.payment.detail::result_unconfirmed",
            ].includes(`${pair.entry_id}::${pair.state}`)
          ) {
            throw new Error(`billing records supplemental capture cannot select ${pair.entry_id}/${pair.state}`);
          }
          if (
            isBillingActionBandMode &&
            ![
              "screen.invoice.detail::default",
              "screen.payment.detail::questioned_payment",
            ].includes(`${pair.entry_id}::${pair.state}`)
          ) {
            throw new Error(`billing action band capture cannot select ${pair.entry_id}/${pair.state}`);
          }
          if (isSubscriptionMode && pair.entry_id !== "screen.subscription.detail") {
            throw new Error("subscription detail supplemental capture cannot select another catalog entry");
          }
          if (isCustomerMode && pair.entry_id !== "screen.customer.detail") {
            throw new Error("customer detail supplemental capture cannot select another catalog entry");
          }
          const recoveryOrdinaryPrimaryPairs = [
            "area.recovery-analytics::catalog",
            "flow.recovery-campaign-investigation::journey",
            "screen.recovery.campaign::default",
            "screen.recovery.overview::default",
          ];
          const recoveryRemainingPrimaryPairs = [
            "screen.recovery.campaign::boundary",
            "screen.recovery.campaign::empty",
            "screen.recovery.campaign::long_content",
            "screen.recovery.campaign::unknown_evidence",
            "screen.recovery.overview::boundary",
            "screen.recovery.overview::duplicate_labels",
            "screen.recovery.overview::empty",
            "screen.recovery.overview::failure",
            "screen.recovery.overview::loading",
            "screen.recovery.overview::long_content",
            "screen.recovery.overview::unknown_evidence",
          ];
          const recoveryPrimaryPairs = reviewSlice === "ordinary"
            ? recoveryOrdinaryPrimaryPairs
            : recoveryRemainingPrimaryPairs;
          if (isRecoveryPrimaryContentMode && !recoveryPrimaryPairs.includes(`${pair.entry_id}::${pair.state}`)) {
            throw new Error(`recovery primary-content capture cannot select ${pair.entry_id}/${pair.state}`);
          }
          const recoveryCampaignTimelinePairs = [
            "screen.recovery.campaign::boundary",
            "screen.recovery.campaign::empty",
            "screen.recovery.campaign::long_content",
            "screen.recovery.campaign::unknown_evidence",
          ];
          if (
            supplementalRegionMode === "recovery-campaign-timeline-detail" &&
            !recoveryCampaignTimelinePairs.includes(`${pair.entry_id}::${pair.state}`)
          ) {
            throw new Error(`recovery campaign timeline capture cannot select ${pair.entry_id}/${pair.state}`);
          }
          const recoveryOverviewDetailPairs = [
            "screen.recovery.overview::boundary",
            "screen.recovery.overview::duplicate_labels",
            "screen.recovery.overview::empty",
            "screen.recovery.overview::failure",
            "screen.recovery.overview::loading",
            "screen.recovery.overview::long_content",
            "screen.recovery.overview::unknown_evidence",
          ];
          if (
            supplementalRegionMode === "recovery-overview-queue-detail" &&
            !recoveryOverviewDetailPairs.includes(`${pair.entry_id}::${pair.state}`)
          ) {
            throw new Error(`${supplementalRegionMode} cannot select ${pair.entry_id}/${pair.state}`);
          }
          const recoveryOverviewFunnelPairs = recoveryOverviewDetailPairs.filter((pairId) => !pairId.endsWith("::failure"));
          if (
            supplementalRegionMode === "recovery-overview-funnel-detail" &&
            !recoveryOverviewFunnelPairs.includes(`${pair.entry_id}::${pair.state}`)
          ) {
            throw new Error(`${supplementalRegionMode} cannot select ${pair.entry_id}/${pair.state}; the source suppresses the funnel for failed reads`);
          }
          const recoveryOverviewWideFunnelPairs = [
            "screen.recovery.overview::boundary",
            "screen.recovery.overview::unknown_evidence",
          ];
          if (
            supplementalRegionMode === "recovery-overview-wide-funnel-detail" &&
            !recoveryOverviewWideFunnelPairs.includes(`${pair.entry_id}::${pair.state}`)
          ) {
            throw new Error(`${supplementalRegionMode} cannot select ${pair.entry_id}/${pair.state}`);
          }
          const recoveryOverviewMobileCardPairs = [
            "screen.recovery.overview::duplicate_labels",
            "screen.recovery.overview::long_content",
          ];
          if (
            supplementalRegionMode === "recovery-overview-mobile-card-first" &&
            !recoveryOverviewMobileCardPairs.includes(`${pair.entry_id}::${pair.state}`)
          ) {
            throw new Error(`${supplementalRegionMode} cannot select ${pair.entry_id}/${pair.state}`);
          }
          if (
            supplementalRegionMode === "recovery-overview-mobile-card-second" &&
            `${pair.entry_id}::${pair.state}` !== "screen.recovery.overview::duplicate_labels"
          ) {
            throw new Error(`${supplementalRegionMode} only supports the second duplicate-label row`);
          }
          if (
            (supplementalRegionMode === "recovery-flow-overview" || supplementalRegionMode === "recovery-flow-history" || supplementalRegionMode === "recovery-flow-return") &&
            `${pair.entry_id}::${pair.state}` !== "flow.recovery-campaign-investigation::journey"
          ) {
            throw new Error(`${supplementalRegionMode} capture only supports the recovery investigation journey`);
          }
          const billingRecordsSelector = isBillingActionBandMode
            ? "[data-ax-action-band]"
            : isBillingFeedbackMode
              ? '.ax-flash-group[aria-label="Notifications"]'
              : isBillingCollectionContentMode && (pair.entry_id === "screen.invoice.collection" || pair.entry_id === "screen.payment.collection")
                ? ".ax-page .ax-data-table"
              : isInvoiceDetailContentMode && pair.entry_id === "screen.invoice.detail"
                ? ".ax-page"
            : isBillingRecordsMode && pair.entry_id === "screen.invoice.collection"
            ? ".ax-page .ax-data-table"
            : isBillingRecordsMode && pair.entry_id === "screen.payment.collection"
              ? ".ax-page .ax-data-table"
              : isBillingRecordsMode && pair.entry_id === "screen.invoice.detail" && pair.state === "tax_failure"
                ? '[data-role="tax-risk-panel"]'
                : isBillingRecordsMode && pair.entry_id === "screen.invoice.detail"
                  ? ".ax-page"
                  : isBillingRecordsMode && pair.entry_id === "screen.payment.detail" && pair.state === "questioned_payment"
                    ? 'details[data-ax-drill-section="stored-provider-evidence"]'
                    : isBillingRecordsMode && pair.entry_id === "screen.payment.detail"
                      ? 'details[data-ax-drill-section="refunds"]'
                      : "";
          const activityDevelopmentSelectors = {
            "activity-development-primary-content": {
              "area.activity-development::catalog": '[data-catalog-entry="area.activity-development"]',
              "screen.activity-development.dashboard::success": '[data-catalog-entry="screen.activity-development.dashboard"] [data-catalog-production-renderer] .ax-home-section[aria-label="Recent billing activity"]',
              "screen.development.clock::success": '[data-catalog-entry="screen.development.clock"] [data-catalog-production-renderer] .ax-page',
              // The open drawer is portaled to the overlay root outside the renderer wrapper.
              "screen.development.component-kitchen::success": "#grp190-drawer-form-shell",
              "screen.development.email-preview::success": '[data-catalog-entry="screen.development.email-preview"] [data-catalog-production-renderer] .ax-page',
              "screen.development.fake-inspect::success": '[data-catalog-entry="screen.development.fake-inspect"] [data-catalog-production-renderer] .ax-page',
              "screen.development.webhook-fixtures::success": '[data-catalog-entry="screen.development.webhook-fixtures"] [data-catalog-production-renderer] .ax-page',
            },
            "activity-development-component-content": {
              // ComponentKitchenLive portals this drawer outside the production renderer wrapper.
              "screen.development.component-kitchen::success": "#grp190-drawer-form-shell",
            },
            "activity-development-component-long-content": {
              "screen.development.component-kitchen::long_content": '[data-catalog-entry="screen.development.component-kitchen"] [data-catalog-production-renderer] .ax-data-table-shell[data-group-state="long-content"]',
            },
            "activity-development-flow-overview": {
              "flow.activity-development-review::journey": '[data-flow-step="activity-overview"] > h2',
            },
            "activity-development-flow-event-detail": {
              "flow.activity-development-review::journey": '[data-flow-step="event-detail"]',
            },
            "activity-development-flow-return": {
              "flow.activity-development-review::journey": '[data-flow-step="activity-return"] > h2',
            },
            "activity-development-flow-return-destination": {
              "flow.activity-development-review::journey": 'section[aria-label="Recovery and return"]',
            },
            "development-tool-flow-selection": {
              // This step embeds five full tool specimens, so capture its decision heading
              // separately from the already source-bound tool specimen regions.
              "flow.development-tool-inspection::journey": '[data-flow-step="select-one-development-tool"] > h2',
            },
            "development-tool-flow-return": {
              "flow.development-tool-inspection::journey": '[data-flow-step="return-to-admin"] > h2',
            },
            "development-tool-flow-return-destination": {
              "flow.development-tool-inspection::journey": 'section[aria-label="Recovery and return"]',
            },
            "activity-development-exception-content": Object.fromEntries(
              activityDevelopmentExceptionPairs.map((pairKey) => {
                const [entryId] = pairKey.split("::");
                const renderer = `[data-catalog-entry="${entryId}"] [data-catalog-production-renderer]`;
                const selector = entryId === "screen.activity-development.dashboard"
                  ? `${renderer} .ax-home-section[aria-label="Recent billing activity"]`
                  : `${renderer} .ax-page`;
                return [pairKey, selector];
              }),
            ),
          };
          const recoverySelectors = {
            "recovery-primary-content": {
              "area.recovery-analytics": '[data-catalog-entry="area.recovery-analytics"]',
              "flow.recovery-campaign-investigation": '[data-flow-entry="flow.recovery-campaign-investigation"]',
              "screen.recovery.campaign": '.ax-page[aria-label="Payment retry history"]',
              "screen.recovery.overview": '.ax-page[data-ax-overview="recovery"]',
            },
            "recovery-campaign-timeline-detail": {
              "screen.recovery.campaign": {
                boundary: ".ax-campaign-timeline-terminal",
                empty: '[data-role="empty-state"]',
                long_content: ".ax-campaign-timeline-anchor",
                unknown_evidence: ".ax-campaign-timeline-step",
              }[pair.state],
            },
            "recovery-overview-queue-detail": {
              "screen.recovery.overview": {
                boundary: "[data-ax-recovery-work-queue]",
                duplicate_labels: '[data-ax-recovery-work-queue] [data-role="card-list"]',
                empty: '[data-ax-recovery-work-queue] [data-role="empty-state"]',
                failure: '[data-ax-recovery-work-queue] [role="alert"]',
                loading: '[data-ax-recovery-work-queue] [role="status"]',
                long_content: '[data-ax-recovery-work-queue] [data-role="card-list"]',
                unknown_evidence: '[data-ax-recovery-work-queue] [data-role="empty-state"]',
              }[pair.state],
            },
            "recovery-overview-funnel-detail": {
              "screen.recovery.overview": pair.state === "loading"
                ? '[data-ax-recovery-supporting-funnel] [role="status"]'
                : '[data-ax-recovery-supporting-funnel]',
            },
            "recovery-overview-wide-funnel-detail": {
              "screen.recovery.overview": '[data-ax-recovery-supporting-funnel]',
            },
            "recovery-overview-mobile-card-first": {
              "screen.recovery.overview": '[data-ax-recovery-work-queue] [data-role="card-list"] .ax-at-risk-card:nth-child(1)',
            },
            "recovery-overview-mobile-card-second": {
              "screen.recovery.overview": '[data-ax-recovery-work-queue] [data-role="card-list"] .ax-at-risk-card:nth-child(2)',
            },
            "recovery-flow-overview": {
              "flow.recovery-campaign-investigation": '[data-flow-step="recovery-overview"]',
            },
            "recovery-flow-history": {
              "flow.recovery-campaign-investigation": '[data-flow-step="campaign-history"]',
            },
            "recovery-flow-return": {
              "flow.recovery-campaign-investigation": 'section[aria-label="Recovery and return"]',
            },
          };
          const auditDeliveryPrimarySelectors = {
            "area.audit-delivery::catalog": 'section[aria-label="Audit and delivery flows"]',
            ...Object.fromEntries(
              ["default", "duplicate_labels", "empty", "loading", "long_content"].map((state) => [
                `screen.event.collection::${state}`,
                'section[data-catalog-production-renderer] .ax-data-table[data-ax-list="events"]',
              ])
            ),
            "screen.event.collection::summary_unavailable": '[data-role="event-summary-unavailable"]',
            "screen.event.detail::default": "section[data-catalog-production-renderer] .ax-event-facts",
            "screen.event.detail::long_content": "section[data-catalog-production-renderer] .ax-event-facts",
            "screen.event.detail::unavailable": '[data-role="event-unavailable"]',
            ...Object.fromEntries(
              ["default", "duplicate_labels", "empty", "loading", "long_content", "queue_empty"].map((state) => [
                `screen.webhook.collection::${state}`,
                'section[data-catalog-production-renderer] .ax-data-table[data-ax-list="webhooks"]',
              ])
            ),
            "screen.webhook.collection::bulk_review": '[data-role="bulk-replay-confirm"]',
            "screen.webhook.collection::replay_result_unknown": '[data-role="bulk-replay-results"]',
            "screen.webhook.detail::default": "section[data-ax-action-band]",
            "screen.webhook.detail::replay_confirmation": '#webhook-replay-drawer [data-role="replay-confirm"]',
            "screen.webhook.detail::non_replayable": "section[data-ax-action-band]",
            "screen.webhook.detail::ambiguous": '[data-role="replay-blocked-copy"]',
            "screen.webhook.detail::unavailable": '[data-role="webhook-unavailable"]',
            "screen.webhook.detail::activity_empty": "details[data-ax-lazy-activity]",
            "screen.webhook.detail::raw_payload": "details[data-ax-lazy-json]",
            "screen.webhook.detail::long_content": '[data-role="webhook-page-header"]',
          };
          const auditDeliverySelectors = {
            "audit-delivery-primary-content": auditDeliveryPrimarySelectors,
            "audit-delivery-area-source-sections": {
              "area.audit-delivery::catalog": 'section[aria-label="Audit and delivery sections"]',
            },
            "audit-delivery-event-detail-related": {
              "screen.event.detail::default": "section[data-catalog-production-renderer] [data-ax-related-resources]",
            },
            "audit-delivery-event-detail-payload": {
              "screen.event.detail::long_content": 'section[data-catalog-production-renderer] details[data-ax-event-payload]',
            },
            "audit-delivery-flow-event-entry": {
              "flow.event-investigation::journey": '[data-flow-step="event-entry"]',
            },
            "audit-delivery-flow-event-review": {
              "flow.event-investigation::journey": '[data-flow-step="event-review"]',
            },
            "audit-delivery-flow-event-return": {
              "flow.event-investigation::journey": '[data-flow-step="event-return"]',
            },
            "audit-delivery-flow-webhook-entry": {
              "flow.webhook-recovery::journey": '[data-flow-step="webhook-entry"]',
            },
            "audit-delivery-flow-webhook-review": {
              "flow.webhook-recovery::journey": '[data-flow-step="webhook-review"]',
            },
            "audit-delivery-flow-webhook-uncertainty": {
              "flow.webhook-recovery::journey": '[data-flow-step="webhook-uncertainty"]',
            },
            "audit-delivery-flow-webhook-return": {
              "flow.webhook-recovery::journey": '[data-flow-step="webhook-return"]',
            },
            "audit-delivery-flow-outcome-return": {
              "flow.event-investigation::journey": 'section[aria-label="Recovery and return"]',
              "flow.webhook-recovery::journey": 'section[aria-label="Recovery and return"]',
            },
          };
          const connectedAccountsSelectors = {
            "connected-accounts-primary-content": {
              "area.connected-accounts": '[data-catalog-entry="area.connected-accounts"]',
              "flow.connected-account-investigation": '[data-flow-step="connected-account-entry"]',
              "screen.connected-account.collection": ".ax-page",
              "screen.connected-account.detail": ".ax-page",
            },
            "connected-accounts-collection-rows": {
              ...Object.fromEntries(connectedAccountsSupplementalPairs["connected-accounts-collection-rows"].map((id) => [id, '#connect-accounts tbody'])),
            },
            "connected-accounts-collection-outcomes": {
              "screen.connected-account.collection::first_run_empty": '#connect-accounts [data-role="empty-state"]',
              "screen.connected-account.collection::filtered_empty": '#connect-accounts [data-role="empty-state"]',
              "screen.connected-account.collection::queue_empty": '#connect-accounts [data-role="empty-state"]',
              "screen.connected-account.collection::loading": '#connect-accounts [data-role="loading-skeleton"]',
            },
            "connected-accounts-collection-lens": {
              "screen.connected-account.collection::filtered_empty": 'section[aria-label="Connect account view"]',
              "screen.connected-account.collection::queue_empty": 'section[aria-label="Connect account view"]',
            },
            "connected-accounts-detail-core-content": {
              ...Object.fromEntries(connectedAccountsSupplementalPairs["connected-accounts-detail-core-content"].map((id) => [id, 'section.ax-stack-xl[aria-label]'])),
            },
            "connected-accounts-detail-review-preview": {
              "screen.connected-account.detail::review_override": '[data-role="storybook-fee-review-preview"]',
            },
            "connected-accounts-flow-evidence": {
              "flow.connected-account-investigation::journey": '[data-flow-step="connected-account-evidence"]',
            },
            "connected-accounts-flow-override-review": {
              "flow.connected-account-investigation::journey": '[data-flow-step="connected-account-review-override"]',
            },
            "connected-accounts-flow-return": {
              "flow.connected-account-investigation::journey": 'section[aria-label="Recovery and return"]',
            },
          };
          const commercialSelectors = {
            "commercial-area-source-sections": {
              "area.commercial::catalog": '[data-catalog-entry="area.commercial"]',
            },
            "commercial-collection-results": {
              "screen.coupon.collection::default": '[data-catalog-production-renderer] #coupons',
              "screen.promotion-code.collection::default": '[data-catalog-production-renderer] #promotion-codes',
            },
            "commercial-collection-outcomes": {
              "screen.coupon.collection::queue_empty": '[data-catalog-production-renderer] #coupons',
              "screen.coupon.collection::filtered_empty": '[data-catalog-production-renderer] #coupons',
              "screen.coupon.collection::loading": '[data-catalog-production-renderer] #coupons',
              "screen.coupon.collection::boundary": '[data-catalog-production-renderer] #coupons',
              "screen.coupon.collection::long_content": '[data-catalog-production-renderer] #coupons',
              "screen.coupon.collection::duplicate_labels": '[data-catalog-production-renderer] #coupons',
              "screen.promotion-code.collection::queue_empty": '[data-catalog-production-renderer] #promotion-codes',
              "screen.promotion-code.collection::filtered_empty": '[data-catalog-production-renderer] #promotion-codes',
              "screen.promotion-code.collection::loading": '[data-catalog-production-renderer] #promotion-codes',
              "screen.promotion-code.collection::boundary": '[data-catalog-production-renderer] #promotion-codes',
              "screen.promotion-code.collection::long_content": '[data-catalog-production-renderer] #promotion-codes',
              "screen.promotion-code.collection::duplicate_labels": '[data-catalog-production-renderer] #promotion-codes',
            },
            "commercial-coupon-related-codes": {
              "screen.coupon.detail::default": '[data-catalog-production-renderer] details[data-ax-drill-section="promotion-codes"]',
            },
            "commercial-coupon-empty-relation": {
              "screen.coupon.detail::no_promotion_codes": '[data-catalog-production-renderer] details[data-ax-drill-section="promotion-codes"]',
            },
            "commercial-coupon-projection-terms": {
              "screen.coupon.detail::default": '[data-catalog-production-renderer] details[data-ax-drill-section="projection-details"]',
            },
            "commercial-coupon-projection-outcomes": {
              "screen.coupon.detail::missing_evidence": '[data-catalog-production-renderer] details[data-ax-drill-section="projection-details"]',
              "screen.coupon.detail::boundary": '[data-catalog-production-renderer] details[data-ax-drill-section="projection-details"]',
              "screen.coupon.detail::long_content": '[data-catalog-production-renderer] details[data-ax-drill-section="projection-details"]',
            },
            "commercial-coupon-detail-summary-card": {
              "screen.coupon.detail::no_promotion_codes": '[data-catalog-production-renderer] .ax-summary-card',
              "screen.coupon.detail::missing_evidence": '[data-catalog-production-renderer] .ax-summary-card',
              "screen.coupon.detail::boundary": '[data-catalog-production-renderer] .ax-summary-card',
              "screen.coupon.detail::long_content": '[data-catalog-production-renderer] .ax-summary-card',
            },
            "commercial-coupon-detail-summary-list": {
              "screen.coupon.detail::no_promotion_codes": '[data-catalog-production-renderer] [data-ax-summary-list]',
              "screen.coupon.detail::missing_evidence": '[data-catalog-production-renderer] [data-ax-summary-list]',
              "screen.coupon.detail::boundary": '[data-catalog-production-renderer] [data-ax-summary-list]',
              "screen.coupon.detail::long_content": '[data-catalog-production-renderer] [data-ax-summary-list]',
            },
            "commercial-promotion-parent-coupon": {
              "screen.promotion-code.detail::default": '[data-catalog-production-renderer] details[data-ax-drill-section="parent-coupon"]',
            },
            "commercial-promotion-no-parent": {
              "screen.promotion-code.detail::no_coupon": '[data-catalog-production-renderer] details[data-ax-drill-section="parent-coupon"]',
            },
            "commercial-promotion-redemption-boundaries": {
              "screen.promotion-code.detail::default": '[data-catalog-production-renderer] details[data-ax-drill-section="redemption-boundaries"]',
            },
            "commercial-promotion-boundary-outcomes": {
              "screen.promotion-code.detail::missing_evidence": '[data-catalog-production-renderer] details[data-ax-drill-section="redemption-boundaries"]',
              "screen.promotion-code.detail::boundary": '[data-catalog-production-renderer] details[data-ax-drill-section="redemption-boundaries"]',
              "screen.promotion-code.detail::long_content": '[data-catalog-production-renderer] details[data-ax-drill-section="redemption-boundaries"]',
            },
            "commercial-promotion-detail-summary-card": {
              "screen.promotion-code.detail::no_coupon": '[data-catalog-production-renderer] .ax-summary-card',
              "screen.promotion-code.detail::missing_evidence": '[data-catalog-production-renderer] .ax-summary-card',
              "screen.promotion-code.detail::boundary": '[data-catalog-production-renderer] .ax-summary-card',
              "screen.promotion-code.detail::long_content": '[data-catalog-production-renderer] .ax-summary-card',
            },
            "commercial-promotion-detail-summary-list": {
              "screen.promotion-code.detail::no_coupon": '[data-catalog-production-renderer] [data-ax-summary-list]',
              "screen.promotion-code.detail::missing_evidence": '[data-catalog-production-renderer] [data-ax-summary-list]',
              "screen.promotion-code.detail::boundary": '[data-catalog-production-renderer] [data-ax-summary-list]',
              "screen.promotion-code.detail::long_content": '[data-catalog-production-renderer] [data-ax-summary-list]',
            },
            "commercial-detail-read-unavailable": {
              "screen.coupon.detail::read_unavailable": '[data-catalog-production-renderer] [data-role="coupon-unavailable"]',
              "screen.promotion-code.detail::read_unavailable": '[data-catalog-production-renderer] [data-role="promotion-code-unavailable"]',
            },
            "commercial-flow-entry": {
              "flow.coupon-review::journey": '[data-flow-step="coupon-entry"]',
              "flow.promotion-code-review::journey": '[data-flow-step="promotion-code-entry"]',
            },
            "commercial-flow-review": {
              "flow.coupon-review::journey": '[data-flow-step="coupon-review"]',
              "flow.promotion-code-review::journey": '[data-flow-step="promotion-code-review"]',
            },
            "commercial-flow-return": {
              "flow.coupon-review::journey": '[data-flow-step="coupon-return"]',
              "flow.promotion-code-review::journey": '[data-flow-step="promotion-code-return"]',
            },
          };
          const selector = billingRecordsSelector || (isRecoveryMode
            ? recoverySelectors[supplementalRegionMode]?.[pair.entry_id]
            : isActivityDevelopmentMode
              ? activityDevelopmentSelectors[supplementalRegionMode]?.[auditDeliveryPairKey]
            : isAuditDeliveryMode
              ? auditDeliverySelectors[supplementalRegionMode]?.[auditDeliveryPairKey]
              : isConnectedAccountsMode
                ? connectedAccountsSelectors[supplementalRegionMode]?.[supplementalRegionMode === "connected-accounts-primary-content" ? pair.entry_id : auditDeliveryPairKey]
              : isCommercialMode
                ? commercialSelectors[supplementalRegionMode]?.[auditDeliveryPairKey]
            : isSubscriptionMode && resultStates.has(pair.state)
            ? '[data-role="subscription-action-result"]'
            : isSubscriptionMode && billingStates.has(pair.state)
              ? '[aria-label="Subscription details"] [data-ax-drill-section="billing-items"]'
              : isCustomerMode && pair.state === "action_failed"
                  ? '.ax-customer-detail-page .ax-flash-group [role="status"]'
                : isCustomerMode && pair.state === "empty_records"
                  ? '.ax-customer-detail-page [aria-label="Customer record sets"]'
                  : isCustomerMode && evidenceStates.has(pair.state)
                    ? '.ax-customer-detail-page details[data-ax-drill-section="access-entitlements"]'
                    : "");
          if (!selector) throw new Error(`no source-backed supplemental region is declared for ${pair.entry_id}/${pair.state}`);
          const region = targetPage.locator(selector).first();
          await expect(region, `${pair.entry_id}/${pair.state} exposes its source-backed review region`).toBeVisible();
          let regionInteraction = null;
          const auditDeliveryDisclosure = isAuditDeliveryMode && [
            "screen.webhook.detail::activity_empty",
            "screen.webhook.detail::raw_payload",
          ].includes(auditDeliveryPairKey);
          const connectedAccountPolicyDisclosure = isConnectedAccountsMode &&
            supplementalRegionMode === "connected-accounts-primary-content" &&
            pair.entry_id === "screen.connected-account.detail";
          const connectedAccountCoreDisclosure = isConnectedAccountsMode &&
            supplementalRegionMode === "connected-accounts-detail-core-content";
          const commercialDisclosure = isCommercialMode && [
            "commercial-coupon-projection-terms",
            "commercial-coupon-projection-outcomes",
            "commercial-promotion-redemption-boundaries",
            "commercial-promotion-boundary-outcomes",
          ].includes(supplementalRegionMode);
          if ((isCustomerMode && evidenceStates.has(pair.state)) || (isBillingRecordsMode && pair.state === "questioned_payment") || auditDeliveryDisclosure) {
            if (!(await region.evaluate((element) => element.open))) {
              const disclosureSummarySelector = auditDeliveryDisclosure
                ? ":scope > summary.ax-disclosure-summary"
                : "summary";
              await region.locator(disclosureSummarySelector).click();
              await expect(region, `${pair.entry_id}/${pair.state} disclosure opens from its native summary`).toHaveAttribute("open", "");
              regionInteraction = {
                kind: "native-details-disclosure-open",
                selector: disclosureSummarySelector,
                meaning: "Reveals the existing static evidence facts for direct review; no replay, provider, or billing action is submitted.",
              };
            }
          }
          if (commercialDisclosure && !(await region.evaluate((element) => element.open))) {
            await region.locator(":scope > summary").click();
            await expect(region, `${pair.entry_id}/${pair.state} disclosure opens from its native summary`).toHaveAttribute("open", "");
            regionInteraction = {
              kind: "native-details-disclosure-open",
              selector: ":scope > summary",
              meaning: "Reveals the existing static coupon or promotion-code fields for direct review; no mounted event or provider action is submitted.",
            };
          }
          if (connectedAccountPolicyDisclosure) {
            const policy = region.locator('details[data-ax-drill-section="platform-fee-policy"]').first();
            if (!(await policy.evaluate((element) => element.open))) {
              const disclosureSummarySelector = ":scope > summary";
              await policy.locator(disclosureSummarySelector).click();
              await expect(policy, `${pair.entry_id}/${pair.state} local fee-policy disclosure opens from its native summary`).toHaveAttribute("open", "");
              regionInteraction = {
                kind: "native-details-disclosure-open",
                selector: disclosureSummarySelector,
                meaning: "Reveals the existing local fee-policy facts for direct review; no save, step-up, provider request, or billing action is submitted.",
              };
            }
          }
          if (connectedAccountCoreDisclosure) {
            for (const sectionName of ["capabilities-requirements", "platform-fee-policy"]) {
              const disclosure = region.locator(`details[data-ax-drill-section="${sectionName}"]`).first();
              if (!(await disclosure.evaluate((element) => element.open))) {
                await disclosure.locator(":scope > summary").click();
                await expect(disclosure, `${pair.entry_id}/${pair.state} ${sectionName} disclosure opens from its native summary`).toHaveAttribute("open", "");
                regionInteraction = {
                  kind: "native-details-disclosure-open",
                  selector: ":scope > summary",
                  meaning: "Reveals existing stored account or local fee-policy facts for direct review; no save, step-up, provider request, or billing action is submitted.",
                };
              }
            }
          }
          if (isActivityDevelopmentMode && supplementalRegionMode.includes("flow-")) {
            await region.evaluate((element) => element.scrollIntoView({ block: "center", inline: "nearest", behavior: "instant" }));
          } else {
            await region.scrollIntoViewIfNeeded();
          }
          await targetPage.evaluate(() => new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve))));
          const regionFacts = await region.evaluate((element) => {
            const rect = element.getBoundingClientRect();
            const scrollableAncestors = [];
            for (let node = element.parentElement; node; node = node.parentElement) {
              const style = window.getComputedStyle(node);
              if (node.scrollHeight > node.clientHeight + 1 || node.scrollWidth > node.clientWidth + 1) {
                scrollableAncestors.push({
                  tag: node.tagName.toLowerCase(),
                  id: node.id || null,
                  class_name: typeof node.className === "string" ? node.className : null,
                  scroll_top: node.scrollTop,
                  scroll_left: node.scrollLeft,
                  client_height: node.clientHeight,
                  scroll_height: node.scrollHeight,
                  overflow_y: style.overflowY,
                });
              }
            }
            return {
              rectangle: { x: rect.x, y: rect.y, width: rect.width, height: rect.height },
              window_scroll: { x: window.scrollX, y: window.scrollY },
              scrollable_ancestors: scrollableAncestors,
            };
          });
          if (regionFacts.rectangle.width < 1 || regionFacts.rectangle.height < 1) {
            throw new Error(`${pair.entry_id}/${pair.state} supplemental region has no measurable bounds`);
          }
          supplementalRegion = {
            kind: isBillingRecordsMode || isBillingActionBandMode || isBillingFeedbackMode || isBillingCollectionContentMode || isInvoiceDetailContentMode || isRecoveryMode || isActivityDevelopmentMode || isAuditDeliveryMode || isConnectedAccountsMode || isCommercialMode
              ? "source-bound-element-after-scroll"
              : "viewport-after-source-supported-scroll",
            selector,
            scroll_method: isActivityDevelopmentMode && supplementalRegionMode.includes("flow-")
              ? "Element.scrollIntoView({ block: center, inline: nearest, behavior: instant })"
              : "Playwright locator.scrollIntoViewIfNeeded()",
            ...(regionInteraction ? { interaction: regionInteraction } : {}),
            ...regionFacts,
          };
        }
        const facts = await targetPage.evaluate(({ family, patternSlug, state }) => {
          const profileElement = document.querySelector("[data-admin-profile]");
          const heading = document.querySelector("h1, h2, [role=heading]");
          const sandbox = document.querySelector(".psb-sandbox");
          const sandboxStyle = sandbox ? getComputedStyle(sandbox) : null;
          const stateMarker = document.querySelector(`[data-storybook-family="${family}"] [data-storybook-state="${state}"]`);
          const registryRow = stateMarker?.closest("[data-storybook-family]");
          const registryRowStyle = registryRow ? getComputedStyle(registryRow) : null;
          const stateMarkerStyle = stateMarker ? getComputedStyle(stateMarker) : null;
          const renderedControls = registryRow?.querySelectorAll("button, input, select, textarea, [role=checkbox], [role=radio]") || [];
          const patternPage = document.querySelector("[data-storybook-component-groups]");
          const patternGroup = [...document.querySelectorAll("[data-component-group]")]
            .find((element) => element.getAttribute("data-component-group") === patternSlug);
          const patternState = [...(patternGroup?.querySelectorAll("[data-group-state]") || [])]
            .find((element) => element.getAttribute("data-group-state") === state);
          const patternGroupStyle = patternGroup ? getComputedStyle(patternGroup) : null;
          const patternStateStyle = patternState ? getComputedStyle(patternState) : null;
          const patternHeading = patternGroup?.querySelector("h2");
          const patternHeadingStyle = patternHeading ? getComputedStyle(patternHeading) : null;
          const patternControls = patternGroup?.querySelectorAll("button, input, select, textarea, [role=checkbox], [role=radio]") || [];
          const markElements = [...document.querySelectorAll("img, svg[aria-label], [data-brand-mark]")];
          const rootStyle = getComputedStyle(document.documentElement);
          const headingStyle = heading ? getComputedStyle(heading) : null;
          return {
            viewport_css_px: window.innerWidth,
            viewport_height_css_px: window.innerHeight,
            visual_viewport_scale: window.visualViewport?.scale ?? 1,
            profile: profileElement?.getAttribute("data-admin-profile") || "",
            storybook_sandbox: sandbox && sandboxStyle ? {
              class_tokens: [...sandbox.classList].sort(),
              document_class_tokens: [...document.documentElement.classList].sort(),
              color_scheme: sandboxStyle.colorScheme,
              tokens: {
                base: sandboxStyle.getPropertyValue("--ax-base").trim(),
                elevated: sandboxStyle.getPropertyValue("--ax-elevated").trim(),
                primary: sandboxStyle.getPropertyValue("--ax-primary").trim(),
                muted: sandboxStyle.getPropertyValue("--ax-muted").trim(),
                accent: sandboxStyle.getPropertyValue("--ax-accent").trim(),
                font_sans: sandboxStyle.getPropertyValue("--ax-font-sans").trim(),
                font_display: sandboxStyle.getPropertyValue("--ax-font-display").trim(),
                font_mono: sandboxStyle.getPropertyValue("--ax-font-mono").trim(),
              },
              registry_row: registryRow && registryRowStyle ? {
                family: registryRow.getAttribute("data-storybook-family"),
                class_name: typeof registryRow.className === "string" ? registryRow.className : "",
                text: registryRow.innerText,
                background_color: registryRowStyle.backgroundColor,
                color: registryRowStyle.color,
                border_color: registryRowStyle.borderColor,
                font_family: registryRowStyle.fontFamily,
              } : null,
              state_marker: stateMarker && stateMarkerStyle ? {
                state: stateMarker.getAttribute("data-storybook-state"),
                text: stateMarker.innerText,
                background_color: stateMarkerStyle.backgroundColor,
                color: stateMarkerStyle.color,
                border_color: stateMarkerStyle.borderColor,
                font_family: stateMarkerStyle.fontFamily,
              } : null,
              rendered_control_count: renderedControls.length,
            } : null,
            pattern_contract: patternGroup && patternGroupStyle && patternState && patternStateStyle ? {
              page_marker: patternPage !== null,
              group_slug: patternGroup.getAttribute("data-component-group"),
              group_text: patternGroup.innerText,
              state_marker: patternState.getAttribute("data-group-state"),
              state_text: patternState.innerText.trim(),
              group: {
                class_name: typeof patternGroup.className === "string" ? patternGroup.className : "",
                background_color: patternGroupStyle.backgroundColor,
                color: patternGroupStyle.color,
                border_color: patternGroupStyle.borderColor,
                font_family: patternGroupStyle.fontFamily,
              },
              heading: patternHeading && patternHeadingStyle ? {
                text: patternHeading.innerText,
                font_family: patternHeadingStyle.fontFamily,
                color: patternHeadingStyle.color,
              } : null,
              state_style: {
                background_color: patternStateStyle.backgroundColor,
                color: patternStateStyle.color,
                border_color: patternStateStyle.borderColor,
                font_family: patternStateStyle.fontFamily,
              },
              color_scheme: rootStyle.colorScheme,
              document_class_tokens: [...document.documentElement.classList].sort(),
              rendered_control_count: patternControls.length,
            } : null,
            fonts_loaded: document.fonts ? document.fonts.status === "loaded" : false,
            body_font: getComputedStyle(document.body).fontFamily,
            heading_font: headingStyle?.fontFamily || "",
            heading_color: headingStyle?.color || "",
            canvas_background: rootStyle.backgroundColor,
            palette: {
              ink: rootStyle.getPropertyValue("--ax-ink").trim(),
              surface: rootStyle.getPropertyValue("--ax-surface").trim(),
              accent: rootStyle.getPropertyValue("--ax-accent").trim(),
            },
            marks: markElements.map((element) => ({
              tag: element.tagName.toLowerCase(),
              alt: element.getAttribute("alt") || element.getAttribute("aria-label") || "",
              source: element.getAttribute("src") || element.getAttribute("data-brand-mark") || "inline-svg",
              loaded: element.tagName.toLowerCase() !== "img" || element.complete && element.naturalWidth > 0,
            })),
          };
        }, {
          family: pair.entry_id.replace(/^primitive\./, ""),
          patternSlug: pair.entry_id.replace(/^pattern\.group\./, ""),
          state: pair.state,
        });
        const areaDocumentationRoutes = {
          // Activity/development uses the native area source map, not a product-profile preview.
          "area.activity-development": "/billing/dev/storybook/areas/activity_development",
          "area.customer-billing": "/billing/dev/storybook/areas/customer_billing",
          "area.subscription-investigation": "/billing/dev/storybook/areas/investigation",
          // This source-linked area is native Phoenix Storybook documentation, not a
          // product-profile preview. Keep its claim limit explicit in the capture receipt.
          "area.billing-records": "/billing/dev/storybook/areas/billing_records",
          // Commercial's catalog area is rendered from the native
          // storybook/areas/commercial.story.exs source reference.
          "area.commercial": "/billing/dev/storybook/areas/commercial",
          // Connected-account area documentation is the native Phoenix Storybook
          // source map, not an Accrue product-profile preview.
          "area.connected-accounts": "/billing/dev/storybook/areas/connected_accounts",
          // Recovery has the same native area-documentation route shape; its source is
          // storybook/areas/recovery.story.exs, so it must not claim the Accrue profile.
          "area.recovery-analytics": "/billing/dev/storybook/areas/recovery",
          // Audit-delivery uses the same native area-documentation route shape; its
          // source is storybook/areas/audit_delivery.story.exs, not an Accrue preview.
          "area.audit-delivery": "/billing/dev/storybook/areas/audit_delivery",
        };
        const routePath = new URL(targetPage.url()).pathname;
        const nativeAreaDocumentation = pair.tier === "Area" && areaDocumentationRoutes[pair.entry_id] === routePath;
        const patternContractDocumentation = matchesPatternContractDocumentation(pair, routePath, facts);
        if (pair.tier === "Pattern" && !patternContractDocumentation) {
          throw new Error("pattern capture is not the exact source-linked component-group contract documentation route");
        }
        if (patternContractDocumentation) {
          const wrongEntryId = pair.entry_id === "pattern.group.tabs-subviews"
            ? "pattern.group.toolbar-search-filter-sort"
            : "pattern.group.tabs-subviews";
          if (wrongEntryId === pair.entry_id) {
            throw new Error("pattern documentation wrong-entry control must differ from the selected group");
          }
          const negativeCases = [
            { name: "wrong route", candidate: pair, route: "/billing/dev/storybook/groups/subscriptions_collection", facts },
            { name: "wrong entry", candidate: { ...pair, entry_id: wrongEntryId }, route: routePath, facts },
            { name: "wrong story", candidate: { ...pair, story_ref: "storybook/groups/subscriptions_collection.story.exs" }, route: routePath, facts },
            { name: "missing source", candidate: { ...pair, source_refs: [] }, route: routePath, facts },
            { name: "rendered controls", candidate: pair, route: routePath, facts: { pattern_contract: { ...facts.pattern_contract, rendered_control_count: 1 } } },
            { name: "wrong state", candidate: { ...pair, state: `${pair.state}-other` }, route: routePath, facts },
          ];
          const acceptedNegatives = negativeCases
            .filter(({ candidate, route, facts: candidateFacts }) => matchesPatternContractDocumentation(candidate, route, candidateFacts))
            .map(({ name }) => name);
          if (acceptedNegatives.length > 0) {
            throw new Error(`pattern documentation lane accepted mismatched negative control(s): ${acceptedNegatives.join(", ")}`);
          }
          if (facts.profile || facts.pattern_contract.state_marker !== pair.state) {
            throw new Error("pattern contract documentation unexpectedly claims a product profile or a different state token");
          }
          const expectedThemeStyle = theme === "dark"
            ? {
                background_color: "rgb(31, 69, 56)",
                color: "rgb(243, 238, 223)",
                border_color: "rgba(242, 237, 222, 0.16)",
              }
            : {
                background_color: "rgb(251, 248, 240)",
                color: "rgb(23, 57, 45)",
                border_color: "rgb(216, 208, 188)",
              };
          if (
            facts.pattern_contract.group.background_color !== expectedThemeStyle.background_color ||
            facts.pattern_contract.group.color !== expectedThemeStyle.color ||
            facts.pattern_contract.group.border_color !== expectedThemeStyle.border_color ||
            facts.pattern_contract.heading.color !== expectedThemeStyle.color ||
            facts.pattern_contract.state_style.color !== expectedThemeStyle.color ||
            facts.pattern_contract.state_style.border_color !== expectedThemeStyle.color ||
            facts.pattern_contract.state_style.background_color !== "rgba(0, 0, 0, 0)" ||
            facts.pattern_contract.document_class_tokens.includes("psb:dark") !== (theme === "dark")
          ) {
            throw new Error("pattern documentation settled theme classes and card/text colors do not match the exact source-defined light/dark cascade");
          }
          for (const [name, value] of Object.entries({
            group_background: facts.pattern_contract.group?.background_color,
            group_color: facts.pattern_contract.group?.color,
            group_border: facts.pattern_contract.group?.border_color,
            group_font: facts.pattern_contract.group?.font_family,
            heading_font: facts.pattern_contract.heading?.font_family,
            heading_color: facts.pattern_contract.heading?.color,
            state_background: facts.pattern_contract.state_style?.background_color,
            state_color: facts.pattern_contract.state_style?.color,
            state_border: facts.pattern_contract.state_style?.border_color,
            state_font: facts.pattern_contract.state_style?.font_family,
          })) {
            if (typeof value !== "string" || !value.trim()) throw new Error(`pattern documentation has no settled ${name} style`);
          }
          if (
            !facts.fonts_loaded ||
            !facts.pattern_contract.group.font_family.includes("Public Sans") ||
            !facts.pattern_contract.heading.font_family.includes("Public Sans")
          ) {
            throw new Error("pattern documentation has not settled the source-confirmed Public Sans font cascade");
          }
        }
        if (pair.tier === "Area" && !nativeAreaDocumentation) {
          throw new Error("area capture is not one of the source-confirmed native Storybook documentation routes");
        }
        if (nativeAreaDocumentation && facts.profile) {
          throw new Error("native Storybook area documentation unexpectedly has a product-profile marker");
        }
        const componentRegistryCompatibility =
          pair.story_ref === "storybook/components/component_registry.story.exs" &&
          !facts.profile &&
          facts.storybook_sandbox?.class_tokens.includes("psb-sandbox") &&
          facts.storybook_sandbox?.class_tokens.includes("accrue-admin");
        if (!nativeAreaDocumentation && !patternContractDocumentation && facts.profile !== "accrue" && !componentRegistryCompatibility) {
          throw new Error(`selected product preview profile is ${facts.profile || "missing"}; expected accrue`);
        }
        if (componentRegistryCompatibility) {
          const expectedBase = theme === "dark" ? "#17392D" : "#F3EEDF";
          const expectedSettledStyles = theme === "dark"
            ? {
                row_background: "rgb(31, 69, 56)",
                row_color: "rgb(243, 238, 223)",
                row_border: "rgba(242, 237, 222, 0.16)",
                state_background: "rgba(0, 0, 0, 0)",
                state_color: "rgb(243, 238, 223)",
                state_border: "rgb(243, 238, 223)",
              }
            : {
                row_background: "rgb(251, 248, 240)",
                row_color: "rgb(23, 57, 45)",
                row_border: "rgb(216, 208, 188)",
                state_background: "rgba(0, 0, 0, 0)",
                state_color: "rgb(23, 57, 45)",
                state_border: "rgb(23, 57, 45)",
              };
          if (facts.storybook_sandbox.tokens.base.toUpperCase() !== expectedBase) {
            throw new Error(`source-defined component sandbox base token is ${facts.storybook_sandbox.tokens.base || "missing"}; expected ${expectedBase}`);
          }
          if (
            !facts.storybook_sandbox.tokens.font_sans.includes("Public Sans") ||
            !facts.storybook_sandbox.tokens.font_display.includes("Besley") ||
            !facts.storybook_sandbox.tokens.font_mono.includes("IBM Plex Mono")
          ) {
            throw new Error(`source-defined component sandbox fonts do not match the Accrue Storybook brand roles: ${JSON.stringify(facts.storybook_sandbox.tokens)}`);
          }
          if (!facts.storybook_sandbox.registry_row?.font_family || !facts.storybook_sandbox.state_marker?.font_family) {
            throw new Error("source-defined component registry row has no settled font style");
          }
          if (
            !facts.storybook_sandbox.registry_row.font_family.includes("Public Sans") ||
            !facts.storybook_sandbox.state_marker.font_family.includes("Public Sans")
          ) {
            throw new Error("settled component-registry row/state typography is not the source-defined Public Sans role");
          }
          const settledStyleValues = {
            row_background: facts.storybook_sandbox.registry_row.background_color,
            row_color: facts.storybook_sandbox.registry_row.color,
            row_border: facts.storybook_sandbox.registry_row.border_color,
            state_background: facts.storybook_sandbox.state_marker.background_color,
            state_color: facts.storybook_sandbox.state_marker.color,
            state_border: facts.storybook_sandbox.state_marker.border_color,
          };
          for (const [name, expected] of Object.entries(expectedSettledStyles)) {
            if (settledStyleValues[name] !== expected) {
              throw new Error(`settled Storybook component-registry ${name} is ${settledStyleValues[name] || "missing"}; expected ${expected}`);
            }
          }
        }
        if (facts.visual_viewport_scale !== 1) throw new Error(`selected preview zoom is ${facts.visual_viewport_scale}; expected 1`);
        if (!facts.fonts_loaded || facts.marks.some((mark) => !mark.loaded)) throw new Error("selected preview fonts or brand marks did not settle");
        const rawDomainText = await marker.innerText();
        if (!rawDomainText.trim()) throw new Error("selected preview has no visible domain text");
        const caseId = `${pair.entry_id}::${pair.state}::${theme}::${width.name}`;
        const filenameSuffix = supplementalRegionMode ? `__supplemental-${supplementalRegionMode}` : "";
        const filename = `${caseId.replace(/[^A-Za-z0-9._-]+/g, "_")}${filenameSuffix}.png`;
        const capturesDir = path.join(outputDir, "captures");
        fs.mkdirSync(capturesDir, { recursive: true });
        const absolutePath = path.join(capturesDir, filename);
        let componentRegistryRegion = null;
        let captureContainerWidth = bounds.width;
        if (componentRegistryCompatibility) {
          const family = pair.entry_id.replace(/^primitive\./, "");
          const state = pair.state;
          const familySelector = `[data-storybook-family="${family}"]`;
          const markerSelector = `${familySelector} [data-storybook-state="${state}"]`;
          const familyRow = targetPage.locator(familySelector);
          await familyRow.evaluate((element) => element.scrollIntoView({ block: "center", inline: "nearest", behavior: "instant" }));
          await targetPage.evaluate(() => new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve))));
          const initiallyFits = await familyRow.evaluate((element) => {
            const row = element.getBoundingClientRect();
            return row.top >= 0 && row.bottom <= window.innerHeight;
          });
          if (!initiallyFits) {
            await familyRow.evaluate((element) => {
              const priorScrollMargin = element.style.scrollMarginBlockStart;
              element.style.scrollMarginBlockStart = "132px";
              element.scrollIntoView({ block: "start", inline: "nearest", behavior: "instant" });
              element.style.scrollMarginBlockStart = priorScrollMargin;
            });
            await targetPage.evaluate(() => new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve))));
          }
          componentRegistryRegion = await familyRow.evaluate((element, { markerSelector, familySelector }) => {
            const marker = document.querySelector(markerSelector);
            if (!marker || !element.contains(marker)) throw new Error("selected state marker is not inside its component-registry family row");
            const row = element.getBoundingClientRect();
            const state = marker.getBoundingClientRect();
            const x = state.left + state.width / 2;
            const y = state.top + state.height / 2;
            const hit = document.elementFromPoint(x, y);
            const markerVisible = row.width > 0 && row.height > 0 && state.width > 0 && state.height > 0 &&
              row.left >= 0 && row.right <= window.innerWidth && state.left >= row.left && state.right <= row.right &&
              state.top >= 0 && state.bottom <= window.innerHeight && state.top >= row.top && state.bottom <= row.bottom &&
              Boolean(hit && (hit === marker || marker.contains(hit)));
            const rect = (value) => ({ x: Number(value.x.toFixed(2)), y: Number(value.y.toFixed(2)), width: Number(value.width.toFixed(2)), height: Number(value.height.toFixed(2)) });
            const rowWithinViewport = row.top >= 0 && row.bottom <= window.innerHeight;
            const selectedMarker = rect(state);
            const common = {
              selector: element.matches(familySelector) ? familySelector : "",
              marker_selector: markerSelector,
              bounds_css_px: rect(row),
              selected_marker_bounds_css_px: selectedMarker,
              viewport_bounds_css_px: { width: window.innerWidth, height: window.innerHeight },
              row_entirely_within_viewport: rowWithinViewport,
              selected_marker_text: marker.innerText.trim(),
              selected_marker_visible_and_unobscured: markerVisible,
            };
            if (!markerVisible) throw new Error("selected state marker is clipped or obscured after source-bound index-card scroll");
            if (rowWithinViewport) {
              return {
                ...common,
                kind: "source-bound-index-card-row",
                scroll_method: "Element.scrollIntoView({ block: center, inline: nearest, behavior: instant })",
                capture_bounds_css_px: rect(row),
                capture_scope: "Complete registry index-card row; referenced component variations are not rendered in this page.",
              };
            }
            const header = element.querySelector(":scope > header");
            const stateField = element.querySelector("dl > div:nth-of-type(2)");
            if (!header || !stateField) throw new Error("component-registry family row has no source-defined heading and applicable-state field");
            const headingRect = header.getBoundingClientRect();
            const fieldRect = stateField.getBoundingClientRect();
            const headingCenter = document.elementFromPoint(headingRect.left + headingRect.width / 2, headingRect.top + headingRect.height / 2);
            const fieldCenter = document.elementFromPoint(fieldRect.left + fieldRect.width / 2, fieldRect.top + fieldRect.height / 2);
            const clip = { x: row.left, y: row.top, width: row.width, height: fieldRect.bottom - row.top + 8 };
            const bandVisible = clip.x >= 0 && clip.y >= 0 && clip.x + clip.width <= window.innerWidth && clip.y + clip.height <= window.innerHeight &&
              headingRect.top >= clip.y && headingRect.bottom <= clip.y + clip.height &&
              fieldRect.top >= clip.y && fieldRect.bottom <= clip.y + clip.height &&
              Boolean(headingCenter && header.contains(headingCenter)) && Boolean(fieldCenter && stateField.contains(fieldCenter));
            if (!bandVisible) throw new Error("source-bound heading and applicable-state band is clipped or obscured after the fixed-host offset scroll");
            return {
              ...common,
              kind: "source-bound-index-card-state-band",
              scroll_method: "Temporarily set 132px scroll-margin, scroll family row to start, restore style before capture",
              capture_bounds_css_px: rect(clip),
              capture_scope: "Family heading, variants, and applicable states field through the selected static state label; remaining index-card content is outside this viewport crop.",
              heading_visible_and_unobscured: true,
              applicable_states_field_visible_and_unobscured: true,
            };
          }, { markerSelector, familySelector });
          captureContainerWidth = componentRegistryRegion.bounds_css_px.width;
        }
        let patternContractRegion = null;
        if (patternContractDocumentation) {
          const slug = pair.entry_id.slice("pattern.group.".length);
          const selector = `[data-component-group="${slug}"]`;
          const markerSelector = `${selector} [data-group-state="${pair.state}"]`;
          const groupCard = targetPage.locator(selector);
          if (await groupCard.count() !== 1) throw new Error("pattern contract route does not render exactly one matching group card");
          await groupCard.evaluate((element) => element.scrollIntoView({ block: "center", inline: "nearest", behavior: "instant" }));
          await targetPage.evaluate(() => new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve))));
          patternContractRegion = await groupCard.evaluate((element, { selector, markerSelector, state }) => {
            const marker = [...element.querySelectorAll("[data-group-state]")]
              .find((candidate) => candidate.getAttribute("data-group-state") === state);
            const heading = element.querySelector("h2");
            if (!marker || !heading || !element.contains(marker)) throw new Error("pattern card has no exact state taxonomy marker and heading");
            const rect = (value) => {
              const bounds = value.getBoundingClientRect();
              return {
                x: Number(bounds.x.toFixed(2)), y: Number(bounds.y.toFixed(2)),
                width: Number(bounds.width.toFixed(2)), height: Number(bounds.height.toFixed(2)),
              };
            };
            const markerBounds = marker.getBoundingClientRect();
            const headingBounds = heading.getBoundingClientRect();
            const cardBounds = element.getBoundingClientRect();
            const markerStyle = getComputedStyle(marker);
            const headingStyle = getComputedStyle(heading);
            const rendered = markerBounds.width > 0 && markerBounds.height > 0 && headingBounds.width > 0 && headingBounds.height > 0 &&
              markerStyle.display !== "none" && markerStyle.visibility !== "hidden" &&
              headingStyle.display !== "none" && headingStyle.visibility !== "hidden" &&
              marker.getClientRects().length > 0 && heading.getClientRects().length > 0;
            if (!rendered) throw new Error("pattern contract heading or exact static state label is not rendered in the source-bound card");
            const inViewport = (bounds) => bounds.left >= 0 && bounds.top >= 0 &&
              bounds.right <= window.innerWidth && bounds.bottom <= window.innerHeight;
            const unobscuredInViewport = (element, bounds) => fullyUnobscured(element, bounds);
            const imageRegion = { x: 0, y: 0, width: window.innerWidth, height: window.innerHeight };
            const fullyInsideImageRegion = (bounds) =>
              bounds.left >= imageRegion.x && bounds.right <= imageRegion.width &&
              bounds.top >= imageRegion.y && bounds.bottom <= imageRegion.height;
            const fullyUnobscured = (target, bounds) => {
              if (!fullyInsideImageRegion(bounds)) return false;
              const insetX = Math.min(1, bounds.width / 4);
              const insetY = Math.min(1, bounds.height / 4);
              const points = [
                [bounds.left + insetX, bounds.top + insetY],
                [bounds.left + bounds.width / 2, bounds.top + insetY],
                [bounds.right - insetX, bounds.top + insetY],
                [bounds.left + insetX, bounds.top + bounds.height / 2],
                [bounds.left + bounds.width / 2, bounds.top + bounds.height / 2],
                [bounds.right - insetX, bounds.top + bounds.height / 2],
                [bounds.left + insetX, bounds.bottom - insetY],
                [bounds.left + bounds.width / 2, bounds.bottom - insetY],
                [bounds.right - insetX, bounds.bottom - insetY],
              ];
              return points.every(([x, y]) => {
                const hit = document.elementFromPoint(x, y);
                return Boolean(hit && (hit === target || target.contains(hit)));
              });
            };
            const scrollableAncestors = [];
            for (let node = element.parentElement; node; node = node.parentElement) {
              const style = getComputedStyle(node);
              if (node.scrollHeight > node.clientHeight + 1 || node.scrollWidth > node.clientWidth + 1) {
                scrollableAncestors.push({
                  tag: node.tagName.toLowerCase(), id: node.id || null,
                  class_name: typeof node.className === "string" ? node.className : null,
                  scroll_top: node.scrollTop, scroll_left: node.scrollLeft,
                  client_width: node.clientWidth, client_height: node.clientHeight,
                  scroll_width: node.scrollWidth, scroll_height: node.scrollHeight,
                  overflow_x: style.overflowX, overflow_y: style.overflowY,
                });
              }
            }
            const overlappingFixedOrSticky = [...document.querySelectorAll("body *")]
              .map((candidate) => ({
                element: candidate,
                style: getComputedStyle(candidate),
                bounds: candidate.getBoundingClientRect(),
              }))
              .filter(({ style, bounds }) =>
                ["fixed", "sticky"].includes(style.position) &&
                bounds.width > 0 && bounds.height > 0 &&
                bounds.left < cardBounds.right && bounds.right > cardBounds.left &&
                bounds.top < cardBounds.bottom && bounds.bottom > cardBounds.top
              )
              .map(({ element: candidate, style, bounds }) => ({
                tag: candidate.tagName.toLowerCase(), id: candidate.id || null,
                class_name: typeof candidate.className === "string" ? candidate.className : null,
                position: style.position, z_index: style.zIndex,
                bounds_css_px: rect(candidate),
              }));
            return {
              kind: "source-bound-pattern-contract-card",
              selector,
              state_taxonomy_selector: markerSelector,
              scroll_method: "Element.scrollIntoView({ block: center, inline: nearest, behavior: instant })",
              bounds_css_px: rect(element),
              image_region_bounds_css_px: {
                x: imageRegion.x, y: imageRegion.y,
                width: imageRegion.width, height: imageRegion.height,
              },
              document_scroll_css_px: { x: window.scrollX, y: window.scrollY },
              visual_viewport_page_css_px: {
                x: window.visualViewport?.pageLeft ?? window.scrollX,
                y: window.visualViewport?.pageTop ?? window.scrollY,
              },
              scrollable_ancestors: scrollableAncestors,
              overlapping_fixed_or_sticky: overlappingFixedOrSticky,
              state_taxonomy_bounds_css_px: rect(marker),
              heading_bounds_css_px: rect(heading),
              viewport_bounds_css_px: { width: window.innerWidth, height: window.innerHeight },
              viewport_visibility: {
                heading_fully_visible_and_unobscured: unobscuredInViewport(heading, headingBounds),
                state_taxonomy_fully_visible_and_unobscured: unobscuredInViewport(marker, markerBounds),
                heading_fully_in_saved_image: fullyInsideImageRegion(headingBounds),
                state_taxonomy_fully_in_saved_image: fullyInsideImageRegion(markerBounds),
                heading_nine_point_hit_test_unobscured: fullyUnobscured(heading, headingBounds),
                state_taxonomy_nine_point_hit_test_unobscured: fullyUnobscured(marker, markerBounds),
                fixed_overlay_limit: "Visibility is measured after the explicit centered scroll. The saved image is the full viewport, including any fixed or sticky chrome that overlaps the group card; off-viewport content is not captured.",
              },
              full_card_image: fullyInsideImageRegion(cardBounds) && overlappingFixedOrSticky.length === 0,
              card_bounds_fully_in_saved_image: fullyInsideImageRegion(cardBounds),
              card_fully_unobscured_in_viewport: overlappingFixedOrSticky.length === 0,
              state_taxonomy_text: marker.innerText.trim(),
              state_taxonomy_visible_in_saved_image: fullyUnobscured(marker, markerBounds),
              visibility_basis: "Unmodified full-viewport page screenshot after an explicit centered scroll. Image-region bounds are the full CSS viewport; card, heading, taxonomy and any overlapping chrome are measured separately.",
              capture_scope: "Complete viewport after an explicit centered scroll, including the static group-contract card and any visible Storybook chrome. Off-viewport content is not captured. The token is listed taxonomy, not an active control, rendered outcome, or observed behavior.",
            };
          }, { selector, markerSelector, state: pair.state });
          captureContainerWidth = Number(row.measured_property.geometry.container_width) || patternContractRegion.bounds_css_px.width;
          patternContractRegion.host_container_css_px = captureContainerWidth;
        }
        let sampleDisclosureInteraction = null;
        if (sampleMode && pair.entry_id === "screen.webhook.detail" && pair.state === "raw_payload") {
          const disclosure = plan16RegionSpec
            ? marker.locator("#webhook-raw-payload")
            : targetPage.locator("details[data-ax-lazy-json]").first();
          await expect(disclosure, "raw payload specimen exposes its source-backed native disclosure").toBeVisible();
          if (!(await disclosure.evaluate((element) => element.open))) {
            await disclosure.locator(plan16RegionSpec ? ":scope > summary.ax-disclosure-summary" : ":scope > summary").click();
          }
          await expect(disclosure, "raw payload specimen saves the opened disclosure").toHaveAttribute("open", "");
          if (plan16RegionSpec) {
            const payload = marker.locator("#webhook-payload");
            await expect(payload, "raw payload disclosure renders its stored JSON").toBeVisible();
            await expect(payload, "raw payload disclosure is non-empty").toHaveText(/\S/);
          }
          sampleDisclosureInteraction = {
            kind: "native-details-disclosure-open",
            selector: plan16RegionSpec ? "#webhook-raw-payload > summary.ax-disclosure-summary" : "details[data-ax-lazy-json] > summary.ax-disclosure-summary",
            meaning: "The synthetic raw payload facts are visible in the saved sample; no replay or provider action is submitted.",
          };
        }
        if (plan16RegionSpec) {
          const productionPage = marker.locator(plan16RegionSpec.container_selector);
          const landmarkLocators = plan16RegionSpec.landmarks.map((landmark) => {
            const lookupSelector = plan18LandmarkLookupSelector(plan16RegionSpec, landmark);
            const base = productionPage.locator(lookupSelector);
            const selected = landmark.summary_label
              ? base.filter({ hasText: new RegExp(`^${landmark.summary_label.replace(/[.*+?^${}()|[\\]\\]/g, "\\$&")}$`) }).locator("xpath=..")
              : base;
            return { landmark, locator: landmark.last ? selected.last() : selected.first() };
          });
          const caseId = `${pair.entry_id}::${pair.state}::${theme}::${width.name}`;
          const invoiceSuccess = caseId === "screen.invoice.detail::success::light::viewport-1280";
          if (invoiceSuccess) {
            for (const { landmark, locator } of landmarkLocators) {
              const count = await locator.count();
              if (count !== 1) throw new Error(`Plan 18 invoice landmark ${landmark.id} resolved ${count} times; exactly one source landmark is required`);
            }
          }
          const anchor = productionPage.locator(plan16RegionSpec.scroll_anchor).last();
          const scrollState = async () => {
            if (!(await anchor.count())) return [];
            return anchor.evaluate((target) => {
              const identity = (element) => {
                if (element.id) return `#${element.id}`;
                const parts = [];
                for (let current = element; current && current !== document.documentElement; current = current.parentElement) {
                  const tag = current.tagName.toLowerCase();
                  const siblings = current.parentElement
                    ? [...current.parentElement.children].filter((candidate) => candidate.tagName === current.tagName)
                    : [current];
                  const classes = [...current.classList].slice(0, 3).sort();
                  parts.unshift(`${tag}:nth-of-type(${siblings.indexOf(current) + 1})${classes.length ? `.${classes.join(".")}` : ""}`);
                }
                return `document>${parts.join(">")}`;
              };
              const ancestors = [];
              for (let element = target.parentElement; element; element = element.parentElement) {
                const style = getComputedStyle(element);
                if (element.scrollHeight > element.clientHeight + 1 && /^(auto|scroll|overlay|hidden)$/.test(style.overflowY)) {
                  ancestors.push({ identity: identity(element), scroll_top: element.scrollTop, scroll_left: element.scrollLeft, client_width: element.clientWidth, client_height: element.clientHeight, scroll_width: element.scrollWidth, scroll_height: element.scrollHeight });
                }
              }
              ancestors.push({ identity: "window", scroll_top: window.scrollY, scroll_left: window.scrollX, client_width: window.innerWidth, client_height: window.innerHeight, scroll_width: document.documentElement.scrollWidth, scroll_height: document.documentElement.scrollHeight });
              return ancestors;
            });
          };
          const beforeScroll = await scrollState();
          if (invoiceSuccess) {
            const card = landmarkLocators.find(({ landmark }) => landmark.id === "invoice-summary-card")?.locator;
            if (!card) throw new Error("Plan 18 invoice framing has no identity/status card landmark");
            const scroll = await positionPlan18InvoiceSummary(card);
            if (!scroll.moved) throw new Error(`Plan 18 invoice framing did not move native scroll pixels through ${scroll.scroll_ancestor || "a preview ancestor"}`);
          } else if (await anchor.count()) {
            await anchor.scrollIntoViewIfNeeded();
            await anchor.evaluate((element) => element.scrollIntoView({ block: "center", inline: "nearest", behavior: "auto" }));
            await targetPage.evaluate(() => new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve))));
          }
          const afterScroll = await scrollState();
          const preByIdentity = new Map(beforeScroll.map((item) => [item.identity, item]));
          const scrollAncestors = afterScroll.map((post) => {
            const pre = preByIdentity.get(post.identity) || post;
            return {
              identity: post.identity,
              pre_scroll_top: pre.scroll_top,
              post_scroll_top: post.scroll_top,
              pre_scroll_left: pre.scroll_left,
              post_scroll_left: post.scroll_left,
              client_width: post.client_width,
              client_height: post.client_height,
              scroll_width: post.scroll_width,
              scroll_height: post.scroll_height,
            };
          });
          const measuredLandmarks = await Promise.all(landmarkLocators.map(async ({ landmark, locator }) => {
            if (!(await locator.count())) {
              return { ...landmark, visible_text: "", bounds_css_px: null, unobscured: false, unobscured_points: Array(9).fill(false) };
            }
            return locator.evaluate((element, metadata) => {
              const rect = element.getBoundingClientRect();
              const style = getComputedStyle(element);
              const bounds = { x: rect.x, y: rect.y, width: rect.width, height: rect.height };
              const points = [];
              for (const y of [0.1, 0.5, 0.9]) {
                for (const x of [0.1, 0.5, 0.9]) {
                  const pointX = rect.left + rect.width * x;
                  const pointY = rect.top + rect.height * y;
                  const hit = pointX >= 0 && pointY >= 0 && pointX < innerWidth && pointY < innerHeight ? document.elementFromPoint(pointX, pointY) : null;
                  points.push(Boolean(hit && (hit === element || element.contains(hit))));
                }
              }
              return {
                id: metadata.id,
                selector: metadata.selector,
                label: metadata.label || metadata.summary_label || "",
                ...(metadata.summary_label ? { label: metadata.summary_label } : {}),
                source_path: metadata.source_path,
                visible_text: (element.innerText || element.textContent || "").trim(),
                bounds_css_px: bounds,
                visible: rect.width > 0 && rect.height > 0 && style.display !== "none" && style.visibility !== "hidden" && Number(style.opacity) > 0,
                unobscured_points: points,
                unobscured: points.every(Boolean),
              };
            }, landmark);
          }));
          const viewport = await targetPage.evaluate(() => ({ width: innerWidth, height: innerHeight, scale: visualViewport?.scale ?? 1 }));
          if (invoiceSuccess) {
            if (viewport.width !== 1280 || viewport.height !== 900) {
              throw new Error(`Plan 18 invoice framing requires the unmodified 1280x900 viewport; measured ${viewport.width}x${viewport.height}`);
            }
            const invalidLandmarks = measuredLandmarks.filter(({ bounds_css_px: bounds, visible_text, visible, unobscured_points }) =>
              !bounds || !visible_text || !visible || bounds.x < 0 || bounds.y < 0 ||
              bounds.x + bounds.width > viewport.width || bounds.y + bounds.height > viewport.height ||
              !Array.isArray(unobscured_points) || unobscured_points.length !== 9 || !unobscured_points.every(Boolean));
            if (invalidLandmarks.length) {
              throw new Error(`Plan 18 invoice source landmarks do not fit fully and unobscured in the viewport: ${invalidLandmarks.map(({ id }) => id).join(", ")}`);
            }
            const union = {
              x: Math.min(...measuredLandmarks.map(({ bounds_css_px: bounds }) => bounds.x)),
              y: Math.min(...measuredLandmarks.map(({ bounds_css_px: bounds }) => bounds.y)),
              right: Math.max(...measuredLandmarks.map(({ bounds_css_px: bounds }) => bounds.x + bounds.width)),
              bottom: Math.max(...measuredLandmarks.map(({ bounds_css_px: bounds }) => bounds.y + bounds.height)),
            };
            if (union.x < 0 || union.y < 0 || union.right > viewport.width || union.bottom > viewport.height) {
              throw new Error(`Plan 18 invoice required landmark union is clipped: ${JSON.stringify(union)}`);
            }
          }
          const settledTheme = await marker.evaluate((element) => {
            const sandbox = element.closest(".psb-sandbox.accrue-admin");
            if (!sandbox) return null;
            return sandbox.classList.contains("ax-theme-dark-shim") ? "dark" : "light";
          });
          if (settledTheme !== theme) {
            throw new Error(`selected catalog sample theme settled to ${settledTheme || "missing"}; expected ${theme}`);
          }
          const disclosure = plan16RegionSpec.disclosure_selector ? marker.locator(plan16RegionSpec.disclosure_selector) : null;
          const disclosureState = disclosure ? {
            selector: plan16RegionSpec.disclosure_selector,
            open: await disclosure.evaluate((element) => element.open),
            visible_json_text: (await marker.locator("#webhook-payload").innerText()).trim(),
          } : null;
          plan16RegionMeasurement = {
            kind: "plan16-sample-source-region",
            case_id: caseId,
            pair_selector: selectorForPair(pair),
            container_selector: plan16RegionSpec.container_selector,
            image_region_bounds_css_px: { x: 0, y: 0, width: viewport.width, height: viewport.height },
            viewport_css_bounds_px: { width: viewport.width, height: viewport.height },
            viewport_scale: viewport.scale,
            settled_theme: settledTheme,
            scroll_ancestors: scrollAncestors,
            landmarks: measuredLandmarks,
            ...(disclosureState ? { disclosure: disclosureState } : {}),
            capture_method: invoiceSuccess
              ? "unmodified full viewport PNG after dynamically positioning the identity/status card through its native preview scroll ancestor and checking the complete required landmark union"
              : "unmodified full viewport PNG after explicit target scroll through the preview's native scroll ancestors",
            fixed_sticky_overlap_limit: "Nine viewport hit tests are recorded per landmark; retained PNG pixels remain subject to independent saved-image review.",
          };
        }
        const imageBytes = componentRegistryCompatibility
          ? componentRegistryRegion.kind === "source-bound-index-card-state-band"
            ? await targetPage.screenshot({ clip: componentRegistryRegion.capture_bounds_css_px, animations: "disabled" })
            : await targetPage.locator(componentRegistryRegion.selector).screenshot({ animations: "disabled" })
          : patternContractDocumentation
          ? await targetPage.screenshot({ animations: "disabled" })
          : plan16RegionSpec
          ? await targetPage.screenshot({ fullPage: false, animations: "disabled" })
          : supplementalRegionMode.startsWith("billing-records-") || supplementalRegionMode.startsWith("recovery-") || supplementalRegionMode.startsWith("activity-development-") || supplementalRegionMode.startsWith("development-tool-") || supplementalRegionMode.startsWith("audit-delivery-") || supplementalRegionMode.startsWith("connected-accounts-") || supplementalRegionMode.startsWith("commercial-")
          ? await targetPage.locator(supplementalRegion.selector).first().screenshot({ animations: "disabled" })
          : await targetPage.screenshot({ fullPage: !supplementalRegionMode, animations: "disabled" });
        if (patternContractDocumentation) {
          const imageWidth = imageBytes.readUInt32BE(16);
          const imageHeight = imageBytes.readUInt32BE(20);
          const imageRegion = patternContractRegion.image_region_bounds_css_px;
          if (imageWidth !== imageRegion.width || imageHeight !== imageRegion.height) {
            throw new Error(`pattern contract viewport clip dimensions differ from measured image region: image ${imageWidth}x${imageHeight}, region ${imageRegion.width}x${imageRegion.height}`);
          }
          patternContractRegion.saved_image_bounds_px = { width: imageWidth, height: imageHeight };
        }
        fs.writeFileSync(absolutePath, imageBytes, { flag: "wx" });
        const imageDigest = sha256(imageBytes);
        const sourcePaths = [...new Set([
          ...(pair.source_refs || []).map((reference) => reference.path).filter(Boolean),
          ...(plan16RegionSpec ? plan16RegionSpec.landmarks.map((landmark) => landmark.source_path) : []),
        ])];
        const sourceSha = sha256(Buffer.from(JSON.stringify(sourcePaths.map((sourcePath) => ({
          path: sourcePath,
          sha256: digestValues[sourcePath] || sha256(fs.readFileSync(path.join(repoRoot, sourcePath))),
        })))));
        const imageWidth = imageBytes.readUInt32BE(16);
        const imageHeight = imageBytes.readUInt32BE(20);
        const plan16CaptureRegion = plan16RegionMeasurement ? {
          ...plan16RegionMeasurement,
          saved_image_bounds_px: { width: imageWidth, height: imageHeight },
          css_to_image_scale: {
            x: imageWidth / plan16RegionMeasurement.image_region_bounds_css_px.width,
            y: imageHeight / plan16RegionMeasurement.image_region_bounds_css_px.height,
          },
          source_bindings: sourcePaths.map((sourcePath) => ({
            path: sourcePath,
            sha256: digestValues[sourcePath] || sha256(fs.readFileSync(path.join(repoRoot, sourcePath))),
          })),
          landmarks: plan16RegionMeasurement.landmarks.map((landmark) => {
            const rect = landmark.bounds_css_px;
            if (!rect) return { ...landmark, bounds_image_px: null };
            const scaleX = imageWidth / plan16RegionMeasurement.image_region_bounds_css_px.width;
            const scaleY = imageHeight / plan16RegionMeasurement.image_region_bounds_css_px.height;
            const x = Math.floor(rect.x * scaleX);
            const y = Math.floor(rect.y * scaleY);
            return {
              ...landmark,
              bounds_image_px: {
                x,
                y,
                width: Math.ceil((rect.x + rect.width) * scaleX) - x,
                height: Math.ceil((rect.y + rect.height) * scaleY) - y,
              },
            };
          }),
        } : null;
        const componentRegistryProfileSources = componentRegistryCompatibility
          ? [
              "accrue_admin/lib/accrue_admin/dev/storybook.ex",
              "accrue_admin/assets/css/theme.css",
              "accrue_admin/assets/css/app.css",
            ].map((sourcePath) => ({
              path: sourcePath,
              sha256: sha256(fs.readFileSync(path.join(repoRoot, sourcePath))),
            }))
          : undefined;
        const patternContractStyleSources = patternContractDocumentation
          ? PATTERN_CONTRACT_STYLE_SOURCES.map((sourcePath) => ({
              path: sourcePath,
              sha256: sha256(fs.readFileSync(path.join(repoRoot, sourcePath))),
            }))
          : undefined;
        const capture = {
          id: supplementalRegionMode ? `${caseId}::supplemental::${supplementalRegionMode}` : caseId,
          case_id: caseId,
          run_id: runId,
          path: path.relative(bundleMode ? bundleDir : phase2571Dir, absolutePath).split(path.sep).join("/"),
          sha256: imageDigest,
          image_width: imageWidth,
          image_height: imageHeight,
          viewport_css_px: facts.viewport_css_px,
          ...(plan16RegionSpec ? { viewport_height_css_px: facts.viewport_height_css_px, settled_viewport_scale: plan16RegionMeasurement.viewport_scale } : {}),
          ...(plan16RegionSpec ? { settled_theme: plan16RegionMeasurement.settled_theme } : {}),
          container_css_px: Number(captureContainerWidth.toFixed(2)),
          theme,
          zoom: facts.visual_viewport_scale,
          visual_viewport_scale: facts.visual_viewport_scale,
          route: targetPage.url(),
          scenario: `${pair.entry_id}/${pair.state}`,
          as_of: "not applicable to this static source-backed catalog story",
          fixture_identity: {
            type: "fictional Phoenix Storybook catalog scenario",
            provider: catalog.entries.find((entry) => entry.id === pair.entry_id)?.scenario_provider || "not declared",
          },
          renderer_identity: {
            module: "AccrueAdmin.Storybook.AdminCatalogStory",
            entrypoint: "render/1",
            path: "storybook/_support/admin_catalog_story.ex",
            sha256: digestValues["storybook/_support/admin_catalog_story.ex"] || "missing",
          },
          source_sha256: sourceSha,
          source_paths: sourcePaths,
          raw_domain_text: rawDomainText,
          profile: {
            name: nativeAreaDocumentation
              ? "storybook-native-shell"
              : patternContractDocumentation
                ? "storybook-pattern-contract-documentation"
                : componentRegistryCompatibility
                ? "storybook-accrue-admin-sandbox"
                : facts.profile,
            product_profile: nativeAreaDocumentation || componentRegistryCompatibility || patternContractDocumentation ? "not-present" : "accrue",
            ...(patternContractDocumentation ? {
              host_context: {
                kind: "phoenix-storybook-pattern-contract-index",
                data_admin_profile_marker: facts.profile || null,
                route: routePath,
                story_ref: pair.story_ref,
                group_slug: facts.pattern_contract.group_slug,
                state_marker: {
                  state: facts.pattern_contract.state_marker,
                  text: facts.pattern_contract.state_text,
                  background_color: facts.pattern_contract.state_style.background_color,
                  color: facts.pattern_contract.state_style.color,
                  border_color: facts.pattern_contract.state_style.border_color,
                  font_family: facts.pattern_contract.state_style.font_family,
                },
                group_style: facts.pattern_contract.group,
                heading_style: facts.pattern_contract.heading,
                color_scheme: facts.pattern_contract.color_scheme,
                document_class_tokens: facts.pattern_contract.document_class_tokens,
                container_css_px: captureContainerWidth,
                card_css_bounds_px: patternContractRegion.bounds_css_px,
                viewport_visibility: patternContractRegion.viewport_visibility,
                rendered_control_count: facts.pattern_contract.rendered_control_count,
                specimen_scope: "Static component-group contract card; no component controls, selected state, outcome, or interaction are rendered on this page.",
                source_bindings: patternContractStyleSources,
                claim_limit: "Phoenix Storybook documentation only. Pixels show the static registry contract card and its listed state taxonomy; they do not preview the Accrue product, render the referenced components, or establish state behavior, branding, or mounted preferences.",
              },
            } : {}),
            ...(componentRegistryCompatibility ? {
              host_context: {
                kind: "phoenix-storybook-component-sandbox",
                data_admin_profile_marker: facts.profile || null,
                class_tokens: facts.storybook_sandbox.class_tokens,
                document_class_tokens: facts.storybook_sandbox.document_class_tokens,
                color_scheme: facts.storybook_sandbox.color_scheme,
                tokens: facts.storybook_sandbox.tokens,
                registry_row: facts.storybook_sandbox.registry_row,
                state_marker: facts.storybook_sandbox.state_marker,
                rendered_control_count: facts.storybook_sandbox.rendered_control_count,
                specimen_scope: "Aggregate registry row only; referenced component variations are not rendered in this page.",
                source_bindings: componentRegistryProfileSources,
                claim_limit: "Phoenix Storybook's source-defined accrue-admin sandbox applies Accrue's light/dark palette and typography to this static component specimen. It has no data-admin-profile marker, full AppShell, brand marks, or mounted saved-preference behavior, so it is not a product-page or mounted-theme claim.",
              },
            } : {}),
            body_font: facts.body_font,
            heading_font: facts.heading_font,
            heading_color: facts.heading_color,
            canvas_background: componentRegistryCompatibility
              ? facts.storybook_sandbox.tokens.base
              : facts.canvas_background,
            palette: componentRegistryCompatibility
              ? facts.storybook_sandbox.tokens
              : facts.palette,
            marks: facts.marks,
          },
          presentation_scope: nativeAreaDocumentation
            ? {
                kind: "storybook-area-documentation",
                product_ui_preview: false,
                claim_limit: "Native Storybook navigation/documentation only; no Accrue product component preview is present.",
              }
            : patternContractDocumentation
              ? {
                  kind: "storybook-pattern-contract-documentation",
                  product_ui_preview: false,
                  profile: "storybook-pattern-contract-documentation",
                  claim_limit: "Static Phoenix Storybook contract documentation only; no real component state, control, task outcome, or Accrue product preview is present.",
                }
            : componentRegistryCompatibility
              ? {
                  kind: "storybook-component-preview",
                  product_ui_preview: false,
                  profile: "storybook-accrue-admin-sandbox",
                  claim_limit: "A source-backed static production-component specimen in Phoenix Storybook's explicitly branded sandbox; no full Admin page, data-admin-profile marker, brand marks, or mounted saved-preference behavior is present.",
                }
              : { kind: "admin-product-preview", product_ui_preview: true, profile: "accrue" },
          settled: { fonts: facts.fonts_loaded, images: facts.marks.every((mark) => mark.loaded), layout: true },
          producer: producingCommand,
          measured_property: row.measured_property,
          ...(sampleDisclosureInteraction ? { region_interaction: sampleDisclosureInteraction } : {}),
          ...(supplementalRegion ? { capture_region: supplementalRegion } : {}),
          ...(componentRegistryRegion ? { capture_region: componentRegistryRegion } : {}),
          ...(patternContractRegion ? { capture_region: patternContractRegion } : {}),
          ...(plan16CaptureRegion ? { capture_region: plan16CaptureRegion } : {}),
        };
        if (supplementalRegionMode) row.supplemental_capture = capture;
        else row.review_capture = capture;
        runManifest.captures.push({ id: capture.id, case_id: caseId, path: capture.path, sha256: imageDigest });
        persistReviewRunManifest();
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

      const { pairs: unfilteredPairs, nonApplicable } = expectedPairs();
      const unfilteredExpectedCaseIds = unfilteredPairs.flatMap((pair) =>
        themes.flatMap((theme) => widths.map((width) => `${pair.entry_id}::${pair.state}::${theme}::${width.name}`))
      );
      let runManifest = null;
      let selectedPairs = unfilteredPairs;
      let selectedExpectedCaseIds = unfilteredExpectedCaseIds;
      let samplePairIds = [];
      let sampleScope = null;
      if (sampleMode) {
        const requested = sampleSelector.split(",").map((item) => item.trim());
        if (requested.some((item) => !item)) throw new Error("Plan 13 sample selector contains an empty case pair");
        if (new Set(requested).size !== requested.length) throw new Error("Plan 13 sample selector contains duplicate case pairs");
        const knownPairIds = new Set(unfilteredPairs.map((pair) => `${pair.entry_id}::${pair.state}`));
        const unknown = requested.filter((pairId) => !knownPairIds.has(pairId));
        if (unknown.length) throw new Error(`Unknown Plan 13 catalog sample case pair: ${unknown.join(", ")}`);
        selectedPairs = unfilteredPairs.filter((pair) => requested.includes(`${pair.entry_id}::${pair.state}`));
        samplePairIds = selectedPairs.map((pair) => `${pair.entry_id}::${pair.state}`);
        if (samplePairIds.length !== requested.length) {
          throw new Error("Plan 13 sample selector did not resolve to an exact catalog case set");
        }
      }
      if (reviewMode) {
        const pilotPair = "flow.customer-subscription-investigation::journey";
        let allowedPairIds;
        if (reviewBatch === "pilot") {
          allowedPairIds = [pilotPair];
        } else {
          const manifest = JSON.parse(fs.readFileSync(path.join(phase2571Dir, "257.1-BATCHES.json"), "utf8"));
          const definition = (manifest.batches || []).find((batch) => batch.name === reviewBatch);
          if (!definition) throw new Error(`Unknown Phase 257.1 batch selector: ${reviewBatch}`);
          const slice = reviewSlice;
          if (!["ordinary", "all"].includes(slice)) throw new Error("ADMIN_REVIEW_2571_SLICE must be ordinary or all");
          const caseIds = slice === "ordinary" ? definition.ordinary_case_ids : definition.case_ids;
          if (!Array.isArray(caseIds) || caseIds.length === 0) throw new Error(`${reviewBatch} ${slice} case selection is empty`);
          allowedPairIds = [...new Set(caseIds.map((id) => id.split("::").slice(0, 2).join("::")))];
        }
        const explicit = process.env.ADMIN_REVIEW_2571_CASES
          ? process.env.ADMIN_REVIEW_2571_CASES.split(",").map((item) => item.trim()).filter(Boolean)
          : allowedPairIds;
        const unknown = explicit.filter((id) => !allowedPairIds.includes(id));
        if (unknown.length) throw new Error(`Unknown or out-of-batch Phase 257.1 case selector: ${unknown.join(", ")}`);
        selectedPairs = unfilteredPairs.filter((pair) => explicit.includes(`${pair.entry_id}::${pair.state}`));
        const selectedPairIds = selectedPairs.map((pair) => `${pair.entry_id}::${pair.state}`);
        if (selectedPairIds.length !== new Set(explicit).size || selectedPairIds.length === 0) {
          throw new Error("Phase 257.1 selection did not resolve to an exact non-empty catalog case set");
        }
        if (supplementalRegionMode) {
          const isActivityDevelopmentRegion = Object.hasOwn(activityDevelopmentSupplementalPairs, supplementalRegionMode);
          const isAuditDeliveryRegion = Object.hasOwn(auditDeliverySupplementalPairs, supplementalRegionMode);
          const isCommercialRegion = Object.hasOwn(commercialSupplementalPairs, supplementalRegionMode);
          const expectedSupplementalPairIds = (isAuditDeliveryRegion
            ? auditDeliverySupplementalPairs[supplementalRegionMode]
            : isCommercialRegion
              ? commercialSupplementalPairs[supplementalRegionMode]
            : isActivityDevelopmentRegion
              ? activityDevelopmentSupplementalPairs[supplementalRegionMode]
            : supplementalRegionMode === "subscription-detail-outcome-and-billing" ? [
            "screen.subscription.detail::incomplete_evidence",
            "screen.subscription.detail::result_confirmed",
            "screen.subscription.detail::result_failed",
            "screen.subscription.detail::result_pending",
            "screen.subscription.detail::result_unconfirmed",
            "screen.subscription.detail::scheduled_cancellation",
          ] : supplementalRegionMode === "billing-records-outcome-feedback" ? [
            "screen.payment.detail::result_confirmed",
            "screen.payment.detail::result_failed",
            "screen.payment.detail::result_pending",
            "screen.payment.detail::result_unconfirmed",
          ] : supplementalRegionMode === "billing-records-collection-content" ? [
            "screen.invoice.collection::duplicate_labels",
            "screen.invoice.collection::filtered_empty",
            "screen.invoice.collection::loading",
            "screen.invoice.collection::long_content",
            "screen.payment.collection::duplicate_labels",
            "screen.payment.collection::filtered_empty",
            "screen.payment.collection::loading",
            "screen.payment.collection::long_content",
          ] : supplementalRegionMode === "billing-records-invoice-detail-content" ? [
            "screen.invoice.detail::boundary",
            "screen.invoice.detail::long_content",
            "screen.invoice.detail::missing_evidence",
            "screen.invoice.detail::success",
          ] : supplementalRegionMode === "billing-records-invoice-success-content" ? [
            "screen.invoice.detail::success",
          ] : supplementalRegionMode === "billing-records-content-and-outcomes" ? (
            reviewSlice === "ordinary" ? [
              "screen.invoice.collection::default",
              "screen.invoice.detail::default",
              "screen.payment.collection::default",
              "screen.payment.detail::questioned_payment",
            ] : [
              "screen.invoice.detail::tax_failure",
              "screen.payment.detail::result_confirmed",
              "screen.payment.detail::result_failed",
              "screen.payment.detail::result_pending",
              "screen.payment.detail::result_unconfirmed",
            ]
          ) : supplementalRegionMode === "billing-records-action-band" ? [
            "screen.invoice.detail::default",
            "screen.payment.detail::questioned_payment",
          ] : supplementalRegionMode === "recovery-primary-content" ? (reviewSlice === "ordinary" ? [
            "area.recovery-analytics::catalog",
            "flow.recovery-campaign-investigation::journey",
            "screen.recovery.campaign::default",
            "screen.recovery.overview::default",
          ] : [
            "screen.recovery.campaign::boundary",
            "screen.recovery.campaign::empty",
            "screen.recovery.campaign::long_content",
            "screen.recovery.campaign::unknown_evidence",
            "screen.recovery.overview::boundary",
            "screen.recovery.overview::duplicate_labels",
            "screen.recovery.overview::empty",
            "screen.recovery.overview::failure",
            "screen.recovery.overview::loading",
            "screen.recovery.overview::long_content",
            "screen.recovery.overview::unknown_evidence",
          ]) : supplementalRegionMode === "recovery-flow-overview" || supplementalRegionMode === "recovery-flow-history" || supplementalRegionMode === "recovery-flow-return" ? [
            "flow.recovery-campaign-investigation::journey",
          ] : supplementalRegionMode === "recovery-campaign-timeline-detail" ? [
            "screen.recovery.campaign::boundary",
            "screen.recovery.campaign::empty",
            "screen.recovery.campaign::long_content",
            "screen.recovery.campaign::unknown_evidence",
          ] : supplementalRegionMode === "recovery-overview-queue-detail" ? [
            "screen.recovery.overview::boundary",
            "screen.recovery.overview::duplicate_labels",
            "screen.recovery.overview::empty",
            "screen.recovery.overview::failure",
            "screen.recovery.overview::loading",
            "screen.recovery.overview::long_content",
            "screen.recovery.overview::unknown_evidence",
          ] : supplementalRegionMode === "recovery-overview-funnel-detail" ? [
            "screen.recovery.overview::boundary",
            "screen.recovery.overview::duplicate_labels",
            "screen.recovery.overview::empty",
            "screen.recovery.overview::loading",
            "screen.recovery.overview::long_content",
            "screen.recovery.overview::unknown_evidence",
          ] : supplementalRegionMode === "recovery-overview-wide-funnel-detail" ? [
            "screen.recovery.overview::boundary",
            "screen.recovery.overview::unknown_evidence",
          ] : supplementalRegionMode === "recovery-overview-mobile-card-first" ? [
            "screen.recovery.overview::duplicate_labels",
            "screen.recovery.overview::long_content",
          ] : supplementalRegionMode === "recovery-overview-mobile-card-second" ? [
            "screen.recovery.overview::duplicate_labels",
          ] : Object.hasOwn(connectedAccountsSupplementalPairs, supplementalRegionMode) ? [
            ...connectedAccountsSupplementalPairs[supplementalRegionMode],
          ] : [
            "screen.customer.detail::action_failed",
            "screen.customer.detail::empty_records",
            "screen.customer.detail::evidence_unavailable",
            "screen.customer.detail::incomplete_evidence",
          ]).sort();
          const selectedSupplementalPairIds = [...selectedPairIds].sort();
          const selectedWidthNames = widths.map((width) => width.name).sort();
          const auditDeliveryWidthSets = [
            ["embedded-320", "embedded-321", "viewport-1280", "viewport-320", "viewport-321"],
            ["viewport-1280"],
          ].map((items) => items.sort());
          const billingWidthSets = [
            ["viewport-1280"],
            ["embedded-320", "embedded-321", "viewport-320", "viewport-321"],
            ["embedded-320", "embedded-321", "viewport-1280", "viewport-320", "viewport-321"],
          ].map((items) => items.sort());
          const isBillingMode = supplementalRegionMode.startsWith("billing-records-");
          const isRecoveryMode = supplementalRegionMode.startsWith("recovery-");
          const recoveryWidthSets = [
            ["embedded-320", "embedded-321", "viewport-1280", "viewport-320", "viewport-321"],
            ["viewport-320", "viewport-321"],
            ["viewport-1280"],
          ].map((items) => items.sort());
          const requireExactSupplementalPairSet =
            supplementalRegionMode === "subscription-detail-outcome-and-billing" ||
            isBillingMode ||
            isRecoveryMode ||
            isActivityDevelopmentRegion ||
            isCommercialRegion ||
            isAuditDeliveryRegion && supplementalRegionMode !== "audit-delivery-primary-content";
          const validRegionWidths = isBillingMode
            ? billingWidthSets.some((items) => JSON.stringify(items) === JSON.stringify(selectedWidthNames))
            : isRecoveryMode
              ? recoveryWidthSets.some((items) => JSON.stringify(items) === JSON.stringify(selectedWidthNames))
            : isAuditDeliveryRegion
              ? auditDeliveryWidthSets.some((items) => JSON.stringify(items) === JSON.stringify(selectedWidthNames))
            : widths.length === 1 && widths[0].name === "viewport-1280";
          if (
            requireExactSupplementalPairSet
              ? JSON.stringify(selectedSupplementalPairIds) !== JSON.stringify(expectedSupplementalPairIds)
              : selectedSupplementalPairIds.length === 0 || selectedSupplementalPairIds.some((id) => !expectedSupplementalPairIds.includes(id))
          ) {
            throw new Error(`supplemental region mode ${supplementalRegionMode} requires only its source-backed state set`);
          }
          if (!validRegionWidths) {
            throw new Error("supplemental region mode requires a source-approved settled viewport width set");
          }
        }
        selectedExpectedCaseIds = selectedPairs.flatMap((pair) =>
          themes.flatMap((theme) => widths.map((width) => `${pair.entry_id}::${pair.state}::${theme}::${width.name}`))
        );
        const inputIdentity = sha256(Buffer.from(JSON.stringify({
          catalog: sha256(catalogBytes),
          source_file_digests: catalog.source_file_digests || {},
          batch: reviewBatch,
          pair_ids: selectedPairIds,
          themes,
          widths,
          supplemental_region: supplementalRegionMode || null,
        })));
        runManifest = {
          schema_version: 1,
          run_id: runId,
          batch: reviewBatch,
          status: "in_progress",
          input_sha256: inputIdentity,
          selected_case_ids: selectedExpectedCaseIds,
          captures: [],
          capture_region_mode: supplementalRegionMode || "full-page",
          started_at: startedAt,
          producer: producingCommand,
        };
        fs.writeFileSync(runManifestPath, JSON.stringify(runManifest, null, 2) + "\n", { flag: "wx" });
      }
      if (sampleMode) {
        selectedExpectedCaseIds = selectedPairs.flatMap((pair) =>
          themes.flatMap((theme) => widths.map((width) => `${pair.entry_id}::${pair.state}::${theme}::${width.name}`))
        );
        const selectedSet = new Set(selectedExpectedCaseIds);
        sampleScope = {
          kind: "bounded_sample",
          selector: sampleSelector,
          selected_pair_ids: samplePairIds,
          all_expected_pair_ids: unfilteredPairs.map((pair) => `${pair.entry_id}::${pair.state}`),
          themes,
          widths: widths.map((width) => width.name),
          all_expected_case_ids: unfilteredExpectedCaseIds,
          selected_case_ids: selectedExpectedCaseIds,
          omitted_case_ids: unfilteredExpectedCaseIds.filter((caseId) => !selectedSet.has(caseId)),
          complete_matrix: false,
        };
        const inputIdentity = sha256(Buffer.from(JSON.stringify({
          catalog: sha256(catalogBytes),
          source_file_digests: catalog.source_file_digests || {},
          bundle: bundleSelector,
          sample_pair_ids: samplePairIds,
          themes,
          widths,
        })));
        runManifest = {
          schema_version: 1,
          run_id: runId,
          batch: "plan13-sample",
          status: "in_progress",
          input_sha256: inputIdentity,
          selected_case_ids: selectedExpectedCaseIds,
          omitted_case_ids: sampleScope.omitted_case_ids,
          captures: [],
          capture_region_mode: "full-page-with-source-backed-sample-disclosure",
          started_at: startedAt,
          producer: producingCommand,
        };
        fs.writeFileSync(runManifestPath, JSON.stringify(runManifest, null, 2) + "\n", { flag: "wx" });
      }
      const pairs = selectedPairs;
      const digestValues = sourceDigests();
      const catalogDigest = sha256(catalogBytes);
      const digestMismatches = Object.entries(catalog.source_file_digests || {})
        .filter(([sourcePath, expected]) => digestValues[sourcePath] !== expected)
        .map(([sourcePath, expected]) => ({
          path: sourcePath,
          catalog_digest: expected,
          current_digest: digestValues[sourcePath] || "missing",
        }));
      if (bundleMode && digestMismatches.length) {
        throw new Error(`catalog sources changed before browser rendering: ${digestMismatches.map((item) => item.path).join(", ")}`);
      }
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
      if (reviewMode) await assertPhase2571OwnedLab(page);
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
                  if (
                    (reviewMode || sampleMode) &&
                    row.measured_property?.rendered === true &&
                    row.measured_property?.geometry?.marker?.entry_id === pair.entry_id &&
                    row.measured_property?.geometry?.marker?.state === pair.state
                  ) {
                    await captureReviewEvidence(scanPage, pair, width, theme, row);
                  }
                } catch (error) {
                  row.result = "failed";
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
      if (reviewMode || sampleMode) {
        const capturedReviewCaseIds = runManifest.captures.map((capture) => capture.case_id);
        const capturedReviewCaseSet = new Set(capturedReviewCaseIds);
        const missingReviewCaptures = selectedExpectedCaseIds.filter((caseId) => !capturedReviewCaseSet.has(caseId));
        const unexpectedReviewCaptures = capturedReviewCaseIds.filter((caseId) => !selectedExpectedCaseIds.includes(caseId));
        if (
          capturedReviewCaseIds.length !== capturedReviewCaseSet.size ||
          missingReviewCaptures.length > 0 ||
          unexpectedReviewCaptures.length > 0
        ) {
          failures.push(
            "Selected capture set differs from the selected case set: expected " +
              selectedExpectedCaseIds.length +
              ", captured " +
              capturedReviewCaseIds.length +
              ", missing " +
              missingReviewCaptures.length +
              ", unexpected " +
              unexpectedReviewCaptures.length
          );
        }
      }
      if (rowsWithLocators.some((row) => !hasCompleteCatalogMeasurement(row))) {
        failures.push("One or more catalog rows did not reach the rendered marker, keyboard and axe measurement gates");
      }
      if (reviewMode || sampleMode) {
        runManifest.status = failures.length > 0 || rowsWithLocators.length !== expectedCaseCount
          ? sampleMode ? "incomplete_sample" : "incomplete"
          : sampleMode ? "complete_sample" : "complete";
        runManifest.finished_at = new Date().toISOString();
        runManifest.row_count = rowsWithLocators.length;
        runManifest.expected_selected_row_count = expectedCaseCount;
        runManifest.failure_count = failures.length;
        persistReviewRunManifest();
      }
      const measurementDocument = { schema_version: 1, run_id: runId, rows: rowsWithLocators };
      fs.writeFileSync(
        measurementsPath,
        JSON.stringify(measurementDocument, null, 2) + "\n",
        reviewMode || bundleMode ? { flag: "wx" } : undefined
      );
      const finishedAt = new Date().toISOString();
      const receipt = {
        schema_version: 1,
        run_id: runId,
        producing_command: producingCommand,
        started_at: startedAt,
        finished_at: finishedAt,
        run_status: sampleMode
          ? failures.length > 0 || rowsWithLocators.length !== expectedCaseCount
            ? "incomplete_sample"
            : "sample"
          : failures.length > 0 || rowsWithLocators.length !== expectedCaseCount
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
        unfiltered_expected_case_count: unfilteredExpectedCaseIds.length,
        unfiltered_expected_case_ids: unfilteredExpectedCaseIds,
        selected_case_ids: selectedExpectedCaseIds,
        omitted_case_ids: sampleMode ? sampleScope.omitted_case_ids : [],
        sample_scope: sampleScope,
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
      fs.writeFileSync(receiptPath, JSON.stringify(receipt, null, 2) + "\n", reviewMode || bundleMode ? { flag: "wx" } : undefined);

      expect(
        sampleMode ? ["sample"] : ["passed", "complete_with_findings"],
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

async function assertPhase2571OwnedLab(page) {
  expect(process.env.PHASE252_E2E_LANE, "Phase 257.1 fixture work must use the admin-test lane").toBe("admin-test");
  expect(process.env.PHASE252_E2E_DATABASE, "launcher must name its fresh isolated database").toMatch(/^accrue_admin_test\d{8,16}$/);
  await page.goto("/__e2e__/health");
  const healthText = await page.locator("body").innerText();
  const health = JSON.parse(healthText);
  expect(health, "launcher health must match this owned browser process and partition").toMatchObject({
    ok: true,
    ready: true,
    nonce: process.env.PHASE252_E2E_NONCE,
    database: process.env.PHASE252_E2E_DATABASE,
    role: process.env.PHASE252_E2E_ROLE,
    address: process.env.PHASE252_E2E_ADDRESS,
    port: Number(process.env.PHASE252_E2E_PORT),
    partition: process.env.PHASE252_E2E_PARTITION,
  });
  expect(Number.isInteger(health.pid) && health.pid > 0, "health must identify the launcher-owned app process").toBeTruthy();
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
