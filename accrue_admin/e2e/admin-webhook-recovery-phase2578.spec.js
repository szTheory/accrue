const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const { test, expect } = require("@playwright/test");
const { reset, seed, login } = require("./support/admin-visual-helpers");
const { setSettledThemeForScan } = require("./phase200-storybook-helpers.js");

const repoRoot = path.resolve(__dirname, "../..");
const captureStage = process.env.ACCRUE_PHASE2578_CAPTURE_STAGE;
const reviewEnabled = process.env.ACCRUE_PHASE2578_REVIEW === "1";
const sourcePaths = [
  "accrue_admin/lib/accrue_admin/live/webhook_live.ex",
  "accrue_admin/lib/accrue_admin/copy/locked.ex",
  "accrue_admin/lib/accrue_admin/components/app_shell.ex",
  "accrue_admin/lib/accrue_admin/components/sidebar.ex",
  "accrue_admin/lib/accrue_admin/components/theme_picker.ex",
  "accrue_admin/lib/accrue_admin/components/topbar.ex",
  "accrue_admin/lib/accrue_admin/components/page_header.ex",
  "accrue_admin/lib/accrue_admin/components/id_badge.ex",
  "accrue_admin/priv/static/accrue_admin.css",
  "accrue_admin/priv/static/storybook.css",
  "accrue_admin/assets/js/hooks/clipboard.js",
  "accrue_admin/assets/css/app.css",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/storybook/_support/admin_catalog_audit_delivery_scenarios.ex",
  "accrue_admin/test/support/admin_catalog_test_fixtures.ex",
  "accrue_admin/lib/accrue_admin/dev/admin_catalog/audit_delivery.ex",
  "storybook/pages/audit_delivery.story.exs",
  "storybook/flows/audit_delivery.story.exs"
];

test.skip(!reviewEnabled, "Opt in with ACCRUE_PHASE2578_REVIEW=1");
test.use({ trace: "off" });

async function installClipboardStub(page) {
  await page.addInitScript(() => {
    const state = { mode: "defer", writes: [], resolve: null, reject: null };
    window.__phase2578Clipboard = state;
    if (!window.localStorage.getItem("accrue_theme")) window.localStorage.setItem("accrue_theme", "light");
    Object.defineProperty(navigator, "clipboard", {
      configurable: true,
      value: {
        writeText(text) {
          state.writes.push(text);
          return new Promise((resolve, reject) => {
            state.resolve = resolve;
            state.reject = reject;
            if (state.mode === "resolve") resolve();
            if (state.mode === "reject") reject(new Error("permission denied"));
          });
        }
      }
    });
  });
}

async function waitForMainLiveView(page) {
  await page.waitForFunction(
    () => Boolean(window.liveSocket?.main?.isConnected?.()),
    null,
    { timeout: 15_000 }
  );
}

async function waitForClipboardHook(page, button) {
  const element = await button.elementHandle();
  await page.waitForFunction(
    (target) => Boolean(window.liveSocket?.main?.getHook?.(target)?.clipboardClickHandler),
    element,
    { timeout: 15_000 }
  );
}

async function scrollLiveContainerTo(page, selector) {
  const targetLocator = page.locator(selector);
  await expect(targetLocator).toBeVisible();
  return targetLocator.evaluate(async (target) => {
    const scrollable = [];
    for (let element = target.parentElement; element; element = element.parentElement) {
      const style = getComputedStyle(element);
      if (element.scrollHeight > element.clientHeight + 1 && /^(auto|scroll|overlay|hidden)$/.test(style.overflowY)) {
        scrollable.push(element);
      }
    }
    const pageScroller = document.scrollingElement;
    const scroller = scrollable.find((element) => element.id === "psb-live-container") ||
      scrollable[0] ||
      (pageScroller && pageScroller.scrollHeight > pageScroller.clientHeight + 1 ? pageScroller : null);
    if (!scroller) throw new Error("Webhook Storybook capture found no native scroll ancestor");

    const identity = (element) => {
      if (element === pageScroller) return "window";
      if (element.id) return `#${element.id}`;
      return element.tagName.toLowerCase();
    };
    const before = scroller === pageScroller ? window.scrollY : scroller.scrollTop;
    const scrollport = scroller === pageScroller
      ? { top: 0, left: 0, right: innerWidth, bottom: innerHeight }
      : scroller.getBoundingClientRect();
    const scrollportTop = scrollport.top + (scroller === pageScroller ? 0 : scroller.clientTop);
    const visibleChrome = () => {
      const targetBounds = target.getBoundingClientRect();
      const candidates = [];
      const bottom = [...document.querySelectorAll("body *")].reduce((maxBottom, element) => {
        const style = getComputedStyle(element);
        if (style.position !== "fixed" && style.position !== "sticky") return maxBottom;
        if (element.contains(target)) return maxBottom;
        if (element.matches('[data-ax-command-palette-shell][data-open="false"]')) return maxBottom;
        if (style.display === "none" || style.visibility === "hidden" || Number(style.opacity) === 0) return maxBottom;
        const rect = element.getBoundingClientRect();
        const overlapsHorizontally = rect.right > targetBounds.left && rect.left < targetBounds.right;
        const overlapsScrollport = rect.top <= scrollportTop + 1 && rect.bottom > scrollportTop;
        if (!overlapsHorizontally || !overlapsScrollport) return maxBottom;
        candidates.push({
          node: `${element.tagName.toLowerCase()}${element.id ? `#${element.id}` : ""}`,
          class_name: typeof element.className === "string" ? element.className : "",
          top: rect.top,
          bottom: rect.bottom
        });
        return Math.max(maxBottom, rect.bottom);
      }, scrollportTop);
      return { bottom, candidates };
    };

    let requestedTop = scrollportTop + 16;
    let chromeCandidates = [];
    for (let attempt = 0; attempt < 3; attempt += 1) {
      const chrome = visibleChrome();
      chromeCandidates = chrome.candidates;
      requestedTop = Math.max(scrollportTop, chrome.bottom) + 16;
      const delta = target.getBoundingClientRect().top - requestedTop;
      if (Math.abs(delta) <= 1) break;
      const current = scroller === pageScroller ? window.scrollY : scroller.scrollTop;
      const max = Math.max(0, scroller.scrollHeight - scroller.clientHeight);
      const next = Math.min(max, Math.max(0, current + delta));
      if (scroller === pageScroller) window.scrollTo({ top: next, behavior: "auto" });
      else scroller.scrollTop = next;
      await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
    }
    const finalChrome = visibleChrome();
    chromeCandidates = finalChrome.candidates;
    requestedTop = Math.max(scrollportTop, finalChrome.bottom) + 16;
    const bounds = target.getBoundingClientRect();
    if (bounds.top < requestedTop - 2 || bounds.top >= scrollport.bottom) {
      throw new Error(`Storybook target ${target.tagName.toLowerCase()} did not settle below sticky chrome`);
    }
    return {
      scroll_container: identity(scroller),
      scroll_before: before,
      scroll_after: scroller === pageScroller ? window.scrollY : scroller.scrollTop,
      requested_top: requestedTop,
      chrome_candidates: chromeCandidates,
      target_bounds: { top: bounds.top, bottom: bounds.bottom, left: bounds.left, right: bounds.right },
      scrollport_bounds: { top: scrollport.top, bottom: scrollport.bottom }
    };
  });
}

async function alignTargetBelowProductTopbar(page, selector) {
  return page.locator(selector).evaluate(async (target) => {
    const scroller = document.querySelector("#psb-live-container");
    if (!scroller) throw new Error("Webhook Storybook capture found no #psb-live-container scrollport");
    const shell = target.closest(".ax-shell[data-admin-profile]");
    const topbar = shell?.querySelector(".ax-topbar");
    const targetBefore = target.getBoundingClientRect();
    const scrollport = scroller.getBoundingClientRect();
    const topbarStyle = topbar ? getComputedStyle(topbar) : null;
    const topbarBounds = topbar?.getBoundingClientRect();
    const visibleStickyTopbar = Boolean(
      topbar &&
      topbarBounds &&
      topbarStyle?.position === "sticky" &&
      topbarStyle.display !== "none" &&
      topbarStyle.visibility !== "hidden" &&
      Number(topbarStyle.opacity) > 0 &&
      topbarBounds.top < scrollport.bottom &&
      topbarBounds.bottom > scrollport.top
    );
    if (!visibleStickyTopbar) {
      return {
        adjusted: false,
        scroll_after: scroller.scrollTop,
        target_bounds: { top: targetBefore.top, bottom: targetBefore.bottom },
        product_topbar_bounds: topbarBounds
          ? { top: topbarBounds.top, bottom: topbarBounds.bottom }
          : null,
        reason: "no visible sticky product topbar"
      };
    }

    const targetTop = targetBefore.top;
    const desiredTop = Math.max(scrollport.top + scroller.clientTop, topbarBounds.bottom) + 16;
    const before = scroller.scrollTop;
    const max = Math.max(0, scroller.scrollHeight - scroller.clientHeight);
    scroller.scrollTop = Math.min(max, Math.max(0, before + targetTop - desiredTop));
    await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
    const targetAfter = target.getBoundingClientRect();
    return {
      adjusted: scroller.scrollTop !== before,
      scroll_before: before,
      scroll_after: scroller.scrollTop,
      desired_top: desiredTop,
      target_bounds: { top: targetAfter.top, bottom: targetAfter.bottom },
      product_topbar_bounds: { top: topbarBounds.top, bottom: topbarBounds.bottom }
    };
  });
}

function sha256(filePath) {
  return crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");
}

function sourceHashes() {
  return Object.fromEntries(sourcePaths.map((relativePath) => [
    relativePath,
    sha256(path.join(repoRoot, relativePath))
  ]));
}

function recorderAssetHashes() {
  return {
    spec: sha256(__filename),
    helper: sha256(path.join(repoRoot, "accrue_admin/e2e/support/admin-visual-helpers.js"))
  };
}

async function inspectBrand(page, expectedTheme, expectedViewportWidth, { requireBrandMark = true } = {}) {
  await page.evaluate(async () => { await document.fonts.ready; });
  await expect.poll(
    () => page.evaluate(() => document.getAnimations({ subtree: true }).filter((animation) => animation.playState === "running").length),
    { timeout: 5_000, intervals: [50, 100, 200] }
  ).toBe(0);
  const result = await page.evaluate(() => {
    const shell = document.querySelector(".ax-shell[data-admin-profile]");
    const heading = document.querySelector("main h1");
    const navigation = shell?.querySelector('[id^="admin-navigation"]');
    const panel = document.querySelector(".ax-page") || document.querySelector("main");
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
      const foregroundChannels = parseColor(foreground);
      const backgroundChannels = parseColor(background);
      if (!foregroundChannels || !backgroundChannels) return null;
      const values = [luminance(foregroundChannels), luminance(backgroundChannels)].sort((a, b) => b - a);
      return (values[0] + 0.05) / (values[1] + 0.05);
    };
    const visible = (element) => {
      if (!element) return false;
      const style = getComputedStyle(element);
      const rect = element.getBoundingClientRect();
      return style.display !== "none" && style.visibility !== "hidden" && Number(style.opacity) > 0 && rect.width > 0 && rect.height > 0;
    };
    const shellStyle = shell ? getComputedStyle(shell) : null;
    const titleStyle = heading ? getComputedStyle(heading) : null;
    const bodyText = document.querySelector(".ax-body") || heading;
    const bodyTextStyle = bodyText ? getComputedStyle(bodyText) : null;
    const navigationStyle = navigation ? getComputedStyle(navigation) : null;
    const panelStyle = panel ? getComputedStyle(panel) : null;
    const selectedStyle = selectedControl ? getComputedStyle(selectedControl) : null;
    const rootStyle = getComputedStyle(document.documentElement);
    const panelBackground = panelStyle?.backgroundColor;
    const rootBackground = rootStyle.backgroundColor;
    let effectiveTextBackground = null;
    for (let ancestor = bodyText; ancestor; ancestor = ancestor.parentElement) {
      const background = getComputedStyle(ancestor).backgroundColor;
      if (parseColor(background)) {
        effectiveTextBackground = background;
        break;
      }
    }
    return {
      profile: shell?.dataset.adminProfile || null,
      theme:
        document.querySelector("#psb-colormode-dropdown")?.dataset.psbSelectedMode ||
        document.documentElement.dataset.theme ||
        null,
      viewport: { width: innerWidth, height: innerHeight, devicePixelRatio },
      titleFont: titleStyle?.fontFamily || null,
      titleColor: titleStyle?.color || null,
      fontLoaded: document.fonts.check('600 28px "Besley"'),
      textContrast:
        contrastRatio(bodyTextStyle?.color, panelBackground) ??
        contrastRatio(bodyTextStyle?.color, effectiveTextBackground) ??
        contrastRatio(bodyTextStyle?.color, rootBackground),
      effectiveTextBackground,
      panelColor: panelStyle?.color || null,
      panelBackground: panelBackground || null,
      navigationColor: navigationStyle?.color || null,
      navigationBackground: navigationStyle?.backgroundColor || null,
      selectedControlColor: selectedStyle?.color || null,
      selectedControlBackground: selectedStyle?.backgroundColor || null,
      palette: shellStyle ? {
        base: shellStyle.getPropertyValue("--ax-base").trim(),
        elevated: shellStyle.getPropertyValue("--ax-elevated").trim(),
        primary: shellStyle.getPropertyValue("--ax-primary").trim(),
        muted: shellStyle.getPropertyValue("--ax-muted").trim()
      } : {},
      visibleBrandMark: visible(lightMark) || visible(darkMark),
      visibleLightMark: visible(lightMark),
      visibleDarkMark: visible(darkMark)
    };
  });

  expect(result.profile, "Admin shell uses the Accrue brand profile").toBe("accrue");
  expect(result.theme).toBe(expectedTheme);
  expect(result.viewport.width).toBe(expectedViewportWidth);
  expect(result.viewport.devicePixelRatio).toBe(1);
  expect(result.titleFont).toContain("Besley");
  expect(result.fontLoaded).toBeTruthy();
  expect(result.textContrast).not.toBeNull();
  expect(result.textContrast).toBeGreaterThanOrEqual(4.5);
  expect(result.titleColor).toBeTruthy();
  expect(result.panelColor).toBeTruthy();
  expect(result.navigationColor).toBeTruthy();
  expect(result.selectedControlColor).toBeTruthy();
  expect(Object.values(result.palette).every(Boolean)).toBeTruthy();
  if (requireBrandMark) {
    expect(result.visibleBrandMark).toBeTruthy();
    if (expectedTheme === "dark") expect(result.visibleDarkMark).toBeTruthy();
    if (expectedTheme === "light" || expectedTheme === "system") expect(result.visibleLightMark).toBeTruthy();
  }
  return result;
}

async function capture(page, testInfo, captures, id, scenario, visibleRegions, fixtureId = null, fullPage = true, scrollDiagnostic = null) {
  await page.evaluate(async () => { await document.fonts.ready; });
  const outputPath = testInfo.outputPath(`${captureStage}-${id}.png`);
  await page.screenshot({ path: outputPath, fullPage, animations: "disabled" });
  const pageState = await page.evaluate(() => ({
    viewport: { width: innerWidth, height: innerHeight, devicePixelRatio },
    scroll: {
      pageWidth: document.documentElement.scrollWidth,
      pageHeight: document.documentElement.scrollHeight,
      identityWidth: document.querySelector('[data-role="webhook-identity"]')?.scrollWidth ?? null,
      identityClientWidth: document.querySelector('[data-role="webhook-identity"]')?.clientWidth ?? null
    },
    theme:
      document.querySelector("#psb-colormode-dropdown")?.dataset.psbSelectedMode ||
      document.documentElement.dataset.theme ||
      null,
    brandProfile: document.querySelector(".ax-shell[data-admin-profile]")?.dataset.adminProfile || null
  }));
  captures.push({
    id: `${captureStage}-${id}`,
    path: path.relative(repoRoot, outputPath),
    sha256: sha256(outputPath),
    route: new URL(page.url()).pathname + new URL(page.url()).search,
    scenario,
    fixture_id: fixtureId,
    viewport: pageState.viewport,
    theme: pageState.theme,
    zoom: 1,
    brand_profile: pageState.brandProfile,
    visible_regions: visibleRegions,
    scroll_diagnostic: scrollDiagnostic,
    page_measure: pageState.scroll,
    source_revision: execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim(),
    source_sha256: sourceHashes(),
    recorder_asset_sha256: recorderAssetHashes(),
    claim_limits: [
      "No live provider delivery or processing is observed.",
      "No operator comprehension claim is made; the approved manual comprehension gate remains waived."
    ]
  });
}

test.describe("Phase 257.8 webhook recovery identity and replay review", () => {
  test.describe.configure({ timeout: 120_000 });

  test.beforeEach(async ({ request }) => {
    await reset(request);
  });

  test("257.8 static flow records the current recovery composition", async ({ page, request }, testInfo) => {
    if (!reviewEnabled) test.skip();
    if (!new Set(["before", "after"]).has(captureStage)) {
      throw new Error("ACCRUE_PHASE2578_CAPTURE_STAGE must be before or after");
    }
    const launcherNonce = process.env.PHASE252_E2E_NONCE;
    if (!launcherNonce || !process.env.PLAYWRIGHT_OUTPUT_DIR?.includes(launcherNonce)) {
      throw new Error("Playwright output must be scoped to the phase252_lab launcher nonce");
    }

    const startedAt = new Date().toISOString();
    const captures = [];
    await seed(request, "admin-catalog-storybook");
    const route = "/billing/dev/storybook/flows/audit_delivery?tab=webhook_recovery";
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.emulateMedia({ colorScheme: "light" });
    await login(page, route);
    await waitForMainLiveView(page);
    await expect(page).toHaveURL(/flows\/audit_delivery\?tab=webhook_recovery/);
    await expect(page.locator('[data-flow-entry="flow.webhook-recovery"]')).toBeVisible();
    await setSettledThemeForScan(page, "light");
    await expect(page.locator("#psb-colormode-dropdown")).toHaveAttribute("data-psb-selected-mode", "light");
    await expect(page.locator(".ax-shell[data-admin-profile]").first()).toHaveAttribute("data-admin-profile", "accrue");
    const brandCheck = await inspectBrand(page, "light", 1280, { requireBrandMark: false });

    const steps = await page.locator('[data-flow-entry="flow.webhook-recovery"] [data-flow-step]')
      .evaluateAll((elements) => elements.map((element) => ({ id: element.id, text: element.innerText })));
    const profiles = await page.locator(".ax-shell[data-admin-profile]")
      .evaluateAll((elements) => elements.map((element) => element.dataset.adminProfile));
    expect(profiles).toEqual(Array(steps.length).fill("accrue"));
    expect(steps.map((step) => step.id)).toEqual([
      "webhook-open",
      "webhook-browse",
      "webhook-entry",
      "webhook-review",
      "webhook-confirmation",
      "webhook-verification",
      "webhook-outcome",
      "webhook-return"
    ]);
    const flowScenario = "flow.webhook-recovery / journey / admin-catalog-storybook / light";
    const opened = page.locator('[data-flow-step="webhook-open"]');
    const entry = page.locator('[data-flow-step="webhook-entry"]');
    const inspection = page.locator('[data-flow-step="webhook-review"]');
    const confirmation = page.locator('[data-flow-step="webhook-confirmation"]');
    const outcome = page.locator('[data-flow-step="webhook-outcome"]');
    const returned = page.locator('[data-flow-step="webhook-return"]');
    const returnLink = page.locator(
      '[data-flow-entry="flow.webhook-recovery"] [aria-label="Recovery and return"] [data-catalog-return="screen.webhook.collection"]'
    );
    await expect(confirmation.locator(".ax-shell .ax-sidebar")).toHaveCount(1);
    const eventId = "evt_1Qv8Mn2Kp6Lr4Tx9";
    const deliveryId = "9dfd4730-3b71-4c8f-8454-3a2214c1e2e4";
    await expect(opened.locator("tbody tr[data-row-id]")).toHaveCount(25);
    await expect(opened.locator("tbody tr[data-row-id]").filter({hasText: "Succeeded"})).toHaveCount(23);
    await expect(opened.locator("tbody")).not.toContainText("invoice.payment_action_required");
    const visibleEntryIds = await entry.locator("[data-row-id]:visible")
      .evaluateAll((elements) => [...new Set(elements.map((element) => element.dataset.rowId))].sort());
    expect(visibleEntryIds).toEqual([deliveryId]);
    await expect(entry).toContainText(eventId);
    await expect(inspection).toContainText(eventId);
    await expect(confirmation).toContainText(eventId);
    await expect(confirmation).toContainText(deliveryId);
    const confirmAction = confirmation.locator("[data-static-action='confirm-replay']");
    await expect(confirmAction).toHaveAttribute("href", "#webhook-verification");
    await expect(confirmAction).not.toHaveAttribute("phx-click", /.+/);
    await expect(confirmation.locator("dialog")).toContainText("Stripe account");
    await expect(confirmation.locator("dialog .ax-webhook-endpoint")).not.toContainText("Live mode");
    await expect(outcome.locator(".ax-flash")).toContainText("Replay queued");
    await expect(outcome.locator(".ax-timeline-item").first()).toContainText("Waiting to run");
    await expect(returned).toContainText("Failed or retries exhausted");
    await expect(inspection.locator('.ax-webhook-payload [data-json-panel="raw"]')).toContainText(eventId);
    await expect(returnLink)
      .toHaveAttribute("href", "../pages/audit_delivery?tab=webhook_collection_default");
    await expect(inspection).toContainText("Last error");

    const captureStep = async (id, locator, region) => {
      const scrollDiagnostic = await scrollLiveContainerTo(page, locator);
      await capture(
        page,
        testInfo,
        captures,
        id,
        flowScenario,
        [region],
        null,
        false,
        scrollDiagnostic
      );
    };
    await captureStep(
      "static-flow-entry-1280",
      '[data-flow-step="webhook-entry"] > h2',
      "1280x900 visible viewport centered on the Needs replay entry step; adjacent flow content is only claimed where visible in these pixels"
    );
    await captureStep(
      "static-flow-inspection-1280",
      '[data-flow-step="webhook-review"] [data-role="webhook-processor-event-id"]',
      "1280x900 visible viewport showing the processor event ID, local delivery ID, replay action, and current queue-acceptance limit; the flow step heading is outside this saved region"
    );
    await captureStep(
      "static-flow-confirmation-1280",
      '[data-flow-step="webhook-confirmation"] dialog h2',
      "1280x900 visible viewport aligned to the confirmation drawer over the Webhook screen; exact IDs and the local verification link are asserted"
    );
    await captureStep(
      "static-flow-outcome-1280",
      '[data-flow-step="webhook-outcome"] [data-role="webhook-activity"]',
      "1280x900 visible viewport showing the queued delivery in Webhook activity"
    );
    await captureStep(
      "static-flow-return-1280",
      '[data-flow-entry="flow.webhook-recovery"] [aria-label="Recovery and return"] [data-catalog-return="screen.webhook.collection"]',
      "1280x900 visible viewport aligned to the return link for the filtered deliveries"
    );

    await inspection.locator("[data-static-action='review-replay']").click();
    await expect(page).toHaveURL(/#webhook-confirmation$/);
    await expect(confirmation.locator('dialog[open]')).toBeVisible();
    await confirmAction.click();
    await expect(page).toHaveURL(/#webhook-verification$/);
    const verification = page.locator('#webhook-verification dialog[open]');
    await expect(verification).toBeVisible();
    await expect(verification.locator('form')).not.toHaveAttribute('phx-submit', /.+/);
    await verification.getByRole('button', { name: 'Cancel' }).click();
    await expect(confirmation.locator('dialog[open]')).toBeVisible();
    await confirmAction.click();
    await verification.getByRole('textbox', { name: 'Verification code' }).fill('123456');
    await verification.getByRole('button', { name: 'Verify identity' }).click();
    await expect(page).toHaveURL(/#webhook-outcome$/);
    await expect(verification).toHaveCount(0);
    await expect(outcome.getByText('Replay queued', { exact: true })).toBeInViewport();

    const receipt = {
      phase: "257.8-02",
      stage: captureStage,
      test: "257.8 static flow records the current recovery composition",
      result: "passed",
      skipped: false,
      started_at: startedAt,
      finished_at: new Date().toISOString(),
      elapsed_ms: Date.now() - Date.parse(startedAt),
      brand_check: brandCheck,
      flow_steps: steps.map(({ id }) => id),
      brand_profile_context: "Every walkthrough step renders an Accrue Admin screen.",
      rendered_claims: {
        event_id: eventId,
        delivery_id: deliveryId,
        ordinary_queue_contains_single_delivery: true,
        ordinary_queue_visible_delivery_ids: visibleEntryIds,
        named_long_and_duplicate_fixtures_excluded_from_default_queue: true,
        confirmation_links_to_verification: true,
        confirmation_has_no_liveview_handler: true,
        sample_verification_reaches_queued_outcome: true,
        local_unknown_result_and_unavailable_reread: true,
        same_needs_replay_return: true
      },
      command: "CI=1 ACCRUE_PHASE2578_REVIEW=1 ACCRUE_PHASE2578_CAPTURE_STAGE=<stage> ACCRUE_ADMIN_E2E_BRAND_PROFILE=accrue node scripts/dev/phase252_lab.mjs exec --lane admin-test -- sh -c 'export PLAYWRIGHT_OUTPUT_DIR=tmp/phase2578/$PHASE252_E2E_NONCE; cd accrue_admin && ./node_modules/.bin/playwright test e2e/admin-webhook-recovery-phase2578.spec.js --project=chromium-desktop --workers=1 --grep \"257.8 static flow\" --reporter=list'",
      captures,
      claim_limits: [
        "This static Storybook flow does not submit replay or step-up and does not establish mounted authorization.",
        "Queue acceptance or local completion does not establish provider processing.",
        "Real operator comprehension is not measured and remains waived as an acceptance gate."
      ]
    };
    const outputDir = path.resolve(repoRoot, "accrue_admin", process.env.PLAYWRIGHT_OUTPUT_DIR);
    fs.mkdirSync(outputDir, { recursive: true });
    fs.writeFileSync(path.join(outputDir, `${captureStage}-static-flow-receipt.json`), `${JSON.stringify(receipt, null, 2)}\n`);
  });

  test("257.8 assigned boundaries records current narrow webhook states", async ({ page, request }, testInfo) => {
    if (!reviewEnabled) test.skip();
    if (captureStage !== "after") {
      throw new Error("The assigned-boundary recorder writes current after evidence only");
    }
    const launcherNonce = process.env.PHASE252_E2E_NONCE;
    if (!launcherNonce || !process.env.PLAYWRIGHT_OUTPUT_DIR?.includes(launcherNonce)) {
      throw new Error("Playwright output must be scoped to the phase252_lab launcher nonce");
    }

    const startedAt = new Date().toISOString();
    const captures = [];
    const brandChecks = [];
    const defaultDeliveryId = "9dfd4730-3b71-4c8f-8454-3a2214c1e2e4";
    const longDeliveryId = "a82e1c73-6330-41a9-b274-cd3a93f4541c";
    const longProcessorId = "evt_1Qv6TZk7Rx4Mn2KpJ9Nc5BaX";
    const ordinaryProcessorId = "evt_1Qv8Mn2Kp6Lr4Tx9";
    const queueRoute = "/billing/dev/storybook/pages/audit_delivery?tab=webhook_collection_default";
    const longRoute = "/billing/dev/storybook/pages/audit_delivery?tab=webhook_detail_long_content";
    const confirmationRoute = "/billing/dev/storybook/pages/audit_delivery?tab=webhook_detail_replay_confirmation";
    const queueScenario = "screen.webhook.collection/default";
    const longScenario = "screen.webhook.detail/long_content";
    const confirmationScenario = "screen.webhook.detail/replay_confirmation";

    const captureCase = async (id, caseId, scenario, region, fixtureId = null, scrollDiagnostic = null) => {
      await capture(page, testInfo, captures, id, scenario, [region], fixtureId, false, scrollDiagnostic);
      captures[captures.length - 1].case_id = caseId;
      captures[captures.length - 1].evidence_lane = "static_storybook_render_only";
    };
    const setStoryTheme = async (theme) => {
      await setSettledThemeForScan(page, theme);
      await expect(page.locator("#psb-colormode-dropdown")).toHaveAttribute("data-psb-selected-mode", theme);
      await expect(page.locator("#accrue-admin-shell").first()).toHaveAttribute("data-admin-profile", "accrue");
    };

    await seed(request, "admin-catalog-storybook");
    await page.setViewportSize({ width: 320, height: 900 });
    await page.emulateMedia({ colorScheme: "light" });
    await login(page, queueRoute);
    await waitForMainLiveView(page);
    await expect(page).toHaveURL(/tab=webhook_collection_default/);

    const queue = page.locator('[data-catalog-entry="screen.webhook.collection"][data-catalog-state="default"]');
    const assertOrdinaryQueue = async (theme) => {
      await setStoryTheme(theme);
      await expect(queue).toBeVisible();
      brandChecks.push({ state: `ordinary-queue-${theme}-320`, result: await inspectBrand(page, theme, 320, { requireBrandMark: false }) });
      await expect(queue).toContainText("Failed or retries exhausted");
      await expect(queue).toContainText("invoice.payment_failed");
      const eventTitle = queue.locator(
        `.ax-data-table-cards .ax-data-table-identity-primary > a[href*="${defaultDeliveryId}"]`
      );
      await expect(eventTitle).toHaveText("invoice.payment_failed");
      const eventTitleLayout = await eventTitle.evaluate((element) => {
        const style = getComputedStyle(element);
        return {
          whiteSpace: style.whiteSpace,
          textOverflow: style.textOverflow,
          clientWidth: element.clientWidth,
          scrollWidth: element.scrollWidth,
          overflow: style.overflow
        };
      });
      expect(eventTitleLayout.whiteSpace).toBe("normal");
      expect(eventTitleLayout.textOverflow).toBe("clip");
      expect(eventTitleLayout.overflow).toBe("visible");
      expect(eventTitleLayout.scrollWidth).toBeLessThanOrEqual(eventTitleLayout.clientWidth);
      const visibleIds = await queue.locator("[data-row-id]:visible")
        .evaluateAll((elements) => [...new Set(elements.map((element) => element.dataset.rowId))].sort());
      expect(visibleIds).toEqual([defaultDeliveryId]);
      await expect(queue).toContainText(ordinaryProcessorId);
      await expect(queue).not.toContainText(longProcessorId);
      await expect(queue).not.toContainText("evt_1Qw2XpK7Rm3Bn9Lc");
      const overflow = await page.evaluate(() => ({ page: document.documentElement.scrollWidth, viewport: innerWidth }));
      expect(overflow.page).toBeLessThanOrEqual(overflow.viewport);
      const scroll = await scrollLiveContainerTo(
        page,
        `[data-catalog-entry="screen.webhook.collection"][data-catalog-state="default"] article[data-row-id="${defaultDeliveryId}"]:visible`
      );
      const topbarAlignment = await alignTargetBelowProductTopbar(
        page,
        `[data-catalog-entry="screen.webhook.collection"][data-catalog-state="default"] article[data-row-id="${defaultDeliveryId}"]:visible`
      );
      await captureCase(
        `ordinary-queue-320-${theme}`,
        `screen.webhook.collection::default::${theme}::viewport-320`,
        queueScenario,
        `320x900 visible Storybook viewport aligned to the single ordinary invoice.payment_failed Needs replay row; the complete event type wraps in the card title; long and duplicate-label fixtures are absent from the default result scope`,
        defaultDeliveryId,
        { ...scroll, product_topbar_alignment: topbarAlignment }
      );
      return visibleIds;
    };

    const lightQueueIds = await assertOrdinaryQueue("light");
    const darkQueueIds = await assertOrdinaryQueue("dark");
    expect(lightQueueIds).toEqual(darkQueueIds);

    await page.setViewportSize({ width: 320, height: 900 });
    await page.goto(new URL(longRoute, page.url()).toString());
    await waitForMainLiveView(page);
    await setStoryTheme("light");
    const longStory = page.locator('[data-catalog-entry="screen.webhook.detail"][data-catalog-state="long_content"]');
    await expect(longStory).toBeVisible();
    const longIdControl = page.locator('[data-role="webhook-processor-event-id"]');
    await expect(page.locator('[data-role="webhook-page-header"] h1')).toHaveText("Invoice finalization failed");
    await expect(page.locator('[data-role="webhook-processor-event-label"]')).toHaveText("Event ID");
    await expect(longIdControl).toHaveAttribute("data-clipboard-text", longProcessorId);
    await expect(longIdControl).toHaveAccessibleName("Copy Stripe event ID");
    await expect(longIdControl.locator(".ax-id-badge-text")).toHaveText(longProcessorId);
    await expect(longIdControl.locator("script")).toHaveCount(0);
    await expect(page.locator('[data-role="webhook-observed-status"]')).toHaveText("Failed");
    await expect(page.locator('[data-role="replay-single"]')).toBeVisible();
    await expect(page.locator('[data-role="replay-single"]')).toContainText("Replay webhook");
    const longOverflow = await page.evaluate(() => {
      const identity = document.querySelector('[data-role="webhook-identity"]');
      return {
        page: document.documentElement.scrollWidth,
        viewport: innerWidth,
        identity: identity?.scrollWidth ?? null,
        identityClient: identity?.clientWidth ?? null
      };
    });
    expect(longOverflow.page).toBeLessThanOrEqual(longOverflow.viewport);
    expect(longOverflow.identity).not.toBeNull();
    expect(longOverflow.identity).toBeLessThanOrEqual(longOverflow.identityClient);

    const identitySelector = '[data-role="webhook-identity"]';
    const identityScroll = await scrollLiveContainerTo(page, identitySelector);
    const identityTopbarAlignment = await alignTargetBelowProductTopbar(page, identitySelector);
    const identityBounds = await page.locator('[data-role="webhook-identity"]').evaluate((element) => {
      const bounds = element.getBoundingClientRect();
      const container = document.querySelector("#psb-live-container");
      const scrollport = container?.getBoundingClientRect();
      return {
        top: bounds.top,
        bottom: bounds.bottom,
        scrollportTop: scrollport?.top ?? 0,
        scrollportBottom: scrollport?.bottom ?? innerHeight
      };
    });
    expect(identityBounds.top).toBeGreaterThanOrEqual(identityBounds.scrollportTop + 1);
    expect(identityBounds.bottom).toBeLessThanOrEqual(identityBounds.scrollportBottom);
    await longIdControl.evaluate((element) => element.focus({ focusVisible: true }));
    const focus = await longIdControl.evaluate((element) => ({
      active: document.activeElement === element,
      visible: element.matches(":focus-visible"),
      outlineStyle: getComputedStyle(element).outlineStyle,
      outlineWidth: getComputedStyle(element).outlineWidth
    }));
    expect(focus.active).toBeTruthy();
    expect(focus.visible).toBeTruthy();
    expect(focus.outlineStyle).not.toBe("none");
    expect(focus.outlineWidth).not.toBe("0px");
    brandChecks.push({ state: "long-detail-light-320", result: await inspectBrand(page, "light", 320, { requireBrandMark: false }) });
    await captureCase(
      "long-identity-320",
      "screen.webhook.detail::long_content::light::viewport-320",
      longScenario,
      "320x900 light viewport aligned to the Processor event ID identity block; the evt_ prefix, full copied value and visible keyboard focus ring are in the saved pixels",
      longDeliveryId,
      { ...identityScroll, product_topbar_alignment: identityTopbarAlignment }
    );

    const recoverySelector = '[data-role="webhook-observed-status"]';
    const recoveryScroll = await scrollLiveContainerTo(page, recoverySelector);
    const recoveryTopbarAlignment = await alignTargetBelowProductTopbar(page, recoverySelector);
    await expect(page.locator('[data-role="webhook-observed-status"]')).toHaveText("Failed");
    await expect(page.locator('[data-role="replay-single"]')).toBeVisible();
    await expect(page.locator('[data-role="webhook-page-header"]')).toContainText("Last error");
    await captureCase(
      "long-recovery-320",
      "screen.webhook.detail::long_content::light::viewport-320",
      longScenario,
      "320x900 light viewport centered on the current Failed status, reachable replay action, and error field; the long identity block is captured separately above",
      longDeliveryId,
      { ...recoveryScroll, product_topbar_alignment: recoveryTopbarAlignment }
    );

    await page.setViewportSize({ width: 320, height: 900 });
    await page.goto(new URL(confirmationRoute, page.url()).toString());
    await waitForMainLiveView(page);
    await setStoryTheme("light");
    const confirmationStory = page.locator('[data-catalog-entry="screen.webhook.detail"][data-catalog-state="replay_confirmation"]');
    const confirmation = page.locator('[data-ax-action-drawer-form][data-role="replay-confirm"]:visible');
    await expect(confirmationStory).toBeVisible();
    await expect(confirmation).toBeVisible();
    await expect(confirmation).toContainText(ordinaryProcessorId);
    await expect(confirmation.locator('[data-role="webhook-replay-processor-event-label"]')).toHaveText("Processor event ID");
    await expect(confirmation.locator('[data-role="webhook-replay-processor-event-id"]')).toHaveText(ordinaryProcessorId);
    await expect(confirmation.locator('[data-role="webhook-replay-delivery-label"]')).toHaveText("Webhook delivery ID");
    await expect(confirmation.locator('[data-role="webhook-replay-delivery-id"]')).toHaveText(defaultDeliveryId);
    await expect(confirmation.locator('[data-role="webhook-replay-scope"]')).toHaveText("Global admin");
    await expect(confirmation).toContainText("requeue the webhook delivery");
    await expect(confirmation).toContainText("admin audit event");
    const confirmButton = confirmation.getByRole("button", { name: "Confirm replay" });
    const cancelButton = confirmation.getByRole("button", { name: "Cancel replay" });
    await expect(confirmButton).toBeVisible();
    await expect(cancelButton).toBeVisible();
    const confirmBounds = await confirmation.boundingBox();
    expect(confirmBounds).not.toBeNull();
    expect(confirmBounds.x).toBeGreaterThanOrEqual(0);
    expect(confirmBounds.x + confirmBounds.width).toBeLessThanOrEqual(320);
    expect(confirmBounds.y).toBeGreaterThanOrEqual(0);
    expect(confirmBounds.y + confirmBounds.height).toBeLessThanOrEqual(900);
    const narrowOverflow = await page.evaluate(() => ({ page: document.documentElement.scrollWidth, viewport: innerWidth }));
    expect(narrowOverflow.page).toBeLessThanOrEqual(narrowOverflow.viewport);
    await cancelButton.evaluate((element) => element.focus({ focusVisible: true }));
    const cancelFocus = await cancelButton.evaluate((element) => ({
      active: document.activeElement === element,
      visible: element.matches(":focus-visible"),
      outlineStyle: getComputedStyle(element).outlineStyle,
      outlineWidth: getComputedStyle(element).outlineWidth
    }));
    expect(cancelFocus.active).toBeTruthy();
    expect(cancelFocus.visible).toBeTruthy();
    expect(cancelFocus.outlineStyle).not.toBe("none");
    expect(cancelFocus.outlineWidth).not.toBe("0px");
    await captureCase(
      "confirmation-light-320",
      "screen.webhook.detail::replay_confirmation::light::viewport-320",
      confirmationScenario,
      "320x900 light Storybook viewport showing separate processor event and local delivery IDs, explicit owner scope, enabled Confirm and Cancel controls, and keyboard focus on Cancel; no confirmation action is activated",
      defaultDeliveryId
    );

    await page.setViewportSize({ width: 1280, height: 900 });
    await page.goto(new URL(confirmationRoute, page.url()).toString());
    await waitForMainLiveView(page);
    await setStoryTheme("dark");
    const darkConfirmation = page.locator('[data-ax-action-drawer-form][data-role="replay-confirm"]:visible');
    await expect(darkConfirmation).toBeVisible();
    await expect(darkConfirmation).toContainText(ordinaryProcessorId);
    await expect(darkConfirmation).toContainText(defaultDeliveryId);
    await expect(darkConfirmation.locator('[data-role="webhook-replay-scope"]')).toHaveText("Global admin");
    await expect(darkConfirmation.getByRole("button", { name: "Confirm replay" })).toBeVisible();
    await expect(darkConfirmation.getByRole("button", { name: "Cancel replay" })).toBeVisible();
    const darkBrandCheck = await inspectBrand(page, "dark", 1280, { requireBrandMark: false });
    brandChecks.push({ state: "confirmation-dark-1280", result: darkBrandCheck });
    const cancelReplayButton = darkConfirmation.getByRole("button", { name: "Cancel replay" });
    await expect.poll(
      () => cancelReplayButton.evaluate((button) => getComputedStyle(button).color),
      { timeout: 5000 }
    ).toBe("rgb(243, 238, 223)");
    const darkCancelTextBounds = await cancelReplayButton.evaluate((button) => {
      const range = document.createRange();
      range.selectNodeContents(button);
      const bounds = range.getBoundingClientRect();
      return { x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height };
    });
    const darkScreenshot = await page.screenshot({ animations: "disabled" });
    const darkCancelTextPixels = await page.evaluate(async ({ pngBase64, bounds }) => {
      const image = new Image();
      image.src = `data:image/png;base64,${pngBase64}`;
      await image.decode();
      const canvas = document.createElement("canvas");
      canvas.width = image.width;
      canvas.height = image.height;
      const context = canvas.getContext("2d", { willReadFrequently: true });
      context.drawImage(image, 0, 0);
      const ratio = window.devicePixelRatio || 1;
      const left = Math.max(0, Math.floor(bounds.x * ratio));
      const top = Math.max(0, Math.floor(bounds.y * ratio));
      const width = Math.max(1, Math.ceil(bounds.width * ratio));
      const height = Math.max(1, Math.ceil(bounds.height * ratio));
      const pixels = context.getImageData(left, top, width, height).data;
      const histogram = new Map();
      for (let i = 0; i < pixels.length; i += 4) {
        if (pixels[i + 3] < 128) continue;
        const key = [pixels[i], pixels[i + 1], pixels[i + 2]].map((value) => Math.round(value / 8) * 8).join(",");
        histogram.set(key, (histogram.get(key) || 0) + 1);
      }
      return [...histogram].sort((left, right) => right[1] - left[1]).slice(0, 8).map(([rgb, count]) => ({ rgb, count }));
    }, { pngBase64: darkScreenshot.toString("base64"), bounds: darkCancelTextBounds });
    const darkConfirmationThemeContext = await cancelReplayButton.evaluate((button) => {
      const style = getComputedStyle(button);
      const panel = button.closest(".ax-overlay-panel.ax-detail-drawer");
      const panelStyle = panel ? getComputedStyle(panel) : null;
      const channels = (value) => value.match(/[\d.]+/g)?.slice(0, 3).map(Number) || null;
      const luminance = (value) => {
        const values = channels(value);
        if (!values) return null;
        const linear = values.map((channel) => {
          const normalized = channel / 255;
          return normalized <= 0.04045 ? normalized / 12.92 : ((normalized + 0.055) / 1.055) ** 2.4;
        });
        return linear[0] * 0.2126 + linear[1] * 0.7152 + linear[2] * 0.0722;
      };
      const foreground = style.webkitTextFillColor || style.color;
      const background = panelStyle?.backgroundColor || "transparent";
      const foregroundLuminance = luminance(foreground);
      const backgroundLuminance = luminance(background);
      const contrastRatio = foregroundLuminance == null || backgroundLuminance == null
        ? null
        : (Math.max(foregroundLuminance, backgroundLuminance) + 0.05) /
          (Math.min(foregroundLuminance, backgroundLuminance) + 0.05);
      return {
        button: {
          className: button.className,
          color: style.color,
          webkitTextFillColor: style.webkitTextFillColor,
          opacity: style.opacity,
          textShadow: style.textShadow,
          mixBlendMode: style.mixBlendMode,
          pseudoElements: ["::before", "::after"].map((pseudo) => {
            const pseudoStyle = getComputedStyle(button, pseudo);
            return {
              pseudo,
              content: pseudoStyle.content,
              color: pseudoStyle.color,
              webkitTextFillColor: pseudoStyle.webkitTextFillColor,
              opacity: pseudoStyle.opacity,
              background: pseudoStyle.backgroundColor,
              textShadow: pseudoStyle.textShadow
            };
          }),
          background: style.backgroundColor,
          primary: style.getPropertyValue("--ax-primary").trim(),
          inlineStyle: button.getAttribute("style")
        },
        panel: panel ? { className: panel.className, background: background, colorToken: panelStyle.getPropertyValue("--ax-primary").trim() } : null,
        contrast_ratio: contrastRatio,
        storybook_theme: document.querySelector("#psb-colormode-dropdown")?.dataset.psbSelectedMode || null
      };
    });
    expect(darkConfirmationThemeContext.button.color).toBe("rgb(243, 238, 223)");
    expect(darkConfirmationThemeContext.button.webkitTextFillColor).toBe("rgb(243, 238, 223)");
    expect(darkConfirmationThemeContext.button.opacity).toBe("1");
    expect(darkConfirmationThemeContext.button.pseudoElements.every(({ content }) => content === "none")).toBe(true);
    expect(darkConfirmationThemeContext.contrast_ratio).toBeGreaterThanOrEqual(4.5);
    expect(darkCancelTextPixels.some(({ rgb, count }) => rgb === "240,240,224" && count > 0)).toBe(true);
    await captureCase(
      "confirmation-dark-1280",
      "screen.webhook.detail::replay_confirmation::dark::viewport-1280",
      confirmationScenario,
      "1280x900 dark Storybook viewport showing separate processor event and local delivery IDs, explicit owner scope/consequence, and confirm/cancel boundary; no action is activated",
      defaultDeliveryId
    );

    const receipt = {
      phase: "257.8-02",
      stage: "after",
      test: "257.8 assigned boundaries records current narrow webhook states",
      result: "passed",
      skipped: false,
      started_at: startedAt,
      finished_at: new Date().toISOString(),
      elapsed_ms: Date.now() - Date.parse(startedAt),
      command: "CI=1 ACCRUE_PHASE2578_REVIEW=1 ACCRUE_PHASE2578_CAPTURE_STAGE=after ACCRUE_ADMIN_E2E_BRAND_PROFILE=accrue node scripts/dev/phase252_lab.mjs exec --lane admin-test -- sh -c 'export PLAYWRIGHT_OUTPUT_DIR=tmp/phase2578/$PHASE252_E2E_NONCE; cd accrue_admin && exec ./node_modules/.bin/playwright test e2e/admin-webhook-recovery-phase2578.spec.js --project=chromium-desktop --workers=1 --grep \"257.8 assigned boundaries\" --reporter=list'",
      brand_checks: brandChecks,
      rendered_claims: {
        default_queue_contains_only_ordinary_delivery: defaultDeliveryId,
        default_queue_light_and_dark_rows_match: true,
        exact_long_processor_id_and_local_delivery_id: true,
        long_identity_keyboard_focus_visible: focus,
        long_status_and_replay_action_reachable: true,
        confirmation_identity_and_cancel_focus_visible: cancelFocus,
        confirmation_not_submitted: true,
        dark_confirmation_theme_context: darkConfirmationThemeContext,
        dark_cancel_text_pixels: darkCancelTextPixels
      },
      captures,
      claim_limits: [
        "Storybook renders production-shared templates with deterministic local data; it does not submit replay, step-up, or provider requests.",
        "The screenshots do not establish mounted authorization, provider processing, or operator comprehension.",
        "Twenty adjacent developer cases remain outside this Webhook implementation boundary and visually unassessed."
      ]
    };
    const outputDir = path.resolve(repoRoot, "accrue_admin", process.env.PLAYWRIGHT_OUTPUT_DIR);
    fs.mkdirSync(outputDir, { recursive: true });
    fs.writeFileSync(path.join(outputDir, "after-assigned-boundaries-receipt.json"), `${JSON.stringify(receipt, null, 2)}\n`);
  });

  test("257.8 mounted pilot covers collection, identity, cancellation, return, and narrow long ID", async ({ page, request }, testInfo) => {
    if (!reviewEnabled) test.skip();
    if (!new Set(["before", "after"]).has(captureStage)) {
      throw new Error("ACCRUE_PHASE2578_CAPTURE_STAGE must be before or after");
    }
    const launcherNonce = process.env.PHASE252_E2E_NONCE;
    if (!launcherNonce || !process.env.PLAYWRIGHT_OUTPUT_DIR?.includes(launcherNonce)) {
      throw new Error("Playwright output must be scoped to the phase252_lab launcher nonce");
    }

    const captures = [];
    const brandChecks = [];
    const startedAt = new Date().toISOString();
    const fixture = await seed(request, "phase191-matrix");
    const eventId = "evt_e2e_phase191_dead";
    const listPath = "/billing/webhooks?status=dead&type=invoice.payment_failed&livemode=false";
    const scenario = "phase191-matrix / one dead Webhook delivery in the filtered Webhooks collection";
    const longScenario = "screen.webhook.detail / long_content / source-backed escaped processor event ID";
    await installClipboardStub(page);
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.emulateMedia({ colorScheme: "light" });
    await login(page, listPath);
    await waitForMainLiveView(page);
    await expect(page).toHaveURL(/status=dead.*type=invoice.payment_failed.*livemode=false/);
    await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
    brandChecks.push({ theme: "light", result: await inspectBrand(page, "light", 1280) });

    const row = page.locator(`[data-ax-list="webhooks"] tr[data-row-id="${fixture.phase191_webhook_id}"]:visible, [data-ax-list="webhooks"] article[data-row-id="${fixture.phase191_webhook_id}"]:visible`);
    await expect(row).toHaveCount(1);
    const detailLink = row.getByRole("link", { name: "View webhook delivery: invoice.payment_failed" });
    const detailPath = await detailLink.getAttribute("href");
    expect(detailPath).toContain("return_to=");
    await capture(
      page,
      testInfo,
      captures,
      "collection",
      scenario,
      ["Needs replay filter, one dead delivery, and the separate delivery-detail link"],
      fixture.phase191_webhook_id
    );
    await detailLink.click();
    await expect(page).toHaveURL(new RegExp(`/billing/webhooks/${fixture.phase191_webhook_id}\\?`));
    await waitForMainLiveView(page);

    // Check the saved Light/Dark/System preference across reloads and navigation.
    for (const theme of ["light", "dark", "system"]) {
      const themeButton = page.locator(`[data-theme-target="${theme}"]`);
      await themeButton.click();
      await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
      await expect(themeButton).toHaveAttribute("aria-checked", "true");
      await expect.poll(() => page.evaluate(() => window.localStorage.getItem("accrue_theme"))).toBe(theme);
      brandChecks.push({ theme, result: await inspectBrand(page, theme, 1280) });
      await page.reload();
      await waitForMainLiveView(page);
      await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
      await expect(page.locator(`[data-theme-target="${theme}"]`)).toHaveAttribute("aria-checked", "true");
      await page.goto(listPath);
      await waitForMainLiveView(page);
      await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
      await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
      await page.goto(detailPath);
      await waitForMainLiveView(page);
      await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
      await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
    }

    await page.locator('[data-theme-target="light"]').click();
    await expect(page.locator("html")).toHaveAttribute("data-theme", "light");
    brandChecks.push({ theme: "light-restored", result: await inspectBrand(page, "light", 1280) });
    await page.reload();
    await waitForMainLiveView(page);
    await expect(page.locator("html")).toHaveAttribute("data-theme", "light");

    const heading = page.locator('[data-role="webhook-page-header"] h1');
    await expect(page.locator('[data-role="webhook-observed-status"]')).toHaveText("Retries exhausted");
    await expect(page.locator("[data-ax-primary-action]")).toBeVisible();
    await expect(page.locator("[data-ax-primary-action]")).toContainText("Replay webhook");
    await expect(page.locator('[data-role="webhook-page-header"]')).toContainText("Last error");

    if (captureStage === "before") {
      await expect(heading).toHaveText(eventId);
    } else {
      await expect(heading).toHaveText("Invoice payment failed");
      await expect(page.locator('[data-role="webhook-processor-event-label"]')).toHaveText("Event ID");
      await expect(page.locator('[data-role="webhook-processor-event-id"]')).toHaveAttribute("data-clipboard-text", eventId);
      await expect(page.locator('[data-role="webhook-processor-event-id"]')).toHaveAttribute("data-clipboard-label", "Stripe event ID");
      await expect(page.locator('[data-role="webhook-processor-event-id"]')).toHaveAttribute("aria-label", "Copy Stripe event ID");
      await expect(page.locator('[data-role="webhook-processor-event-id"] svg')).toHaveCount(0);

      const copyButton = page.locator('[data-role="webhook-processor-event-id"]');
      await waitForClipboardHook(page, copyButton);
      const detailUrlBeforeCopy = page.url();
      await copyButton.focus();
      await page.keyboard.press("Enter");
      await expect.poll(() => page.evaluate(() => window.__phase2578Clipboard.writes)).toEqual([eventId]);
      await expect(page.locator("[data-ax-toast]")).toHaveCount(0);
      await expect(copyButton).toBeFocused();
      await page.evaluate(() => window.__phase2578Clipboard.resolve());
      await expect(page.locator("[data-ax-toast]")).toHaveText("Copied Stripe event ID to clipboard");
      await expect(copyButton).toBeFocused();
      await expect(page).toHaveURL(detailUrlBeforeCopy);

      await page.evaluate(() => { window.__phase2578Clipboard.mode = "reject"; });
      await page.keyboard.press("Space");
      await expect.poll(() => page.evaluate(() => window.__phase2578Clipboard.writes.length)).toBe(2);
      await expect(page.locator("[data-ax-toast]")).toHaveText("Could not copy. Select the text to copy it manually.");
      const recovery = page.locator('[data-clipboard-recovery-for]');
      await expect(recovery).toHaveValue(eventId);
      await expect(recovery).toHaveAttribute("readonly", "");
      await expect(recovery).toHaveAccessibleName("Full Stripe event ID");
      await expect(copyButton).toBeFocused();
      await expect(page).toHaveURL(detailUrlBeforeCopy);
    }

    await page.evaluate(() => window.scrollTo(0, 0));
    brandChecks.push({ theme: "light-final", result: await inspectBrand(page, "light", 1280) });
    await capture(
      page,
      testInfo,
      captures,
      "detail",
      scenario,
      ["Webhook title, event type, Retries exhausted status, exact identity area, primary replay action, and queue-processing limit"],
      fixture.phase191_webhook_id
    );

    const replayButton = page.locator('[data-role="replay-single"]');
    await replayButton.click();
    const review = page.locator('[data-ax-action-drawer-form][data-role="replay-confirm"]:visible');
    await expect(review).toBeVisible();
    await expect(review).toContainText(eventId);
    await expect(review.locator('[data-role="webhook-replay-processor-event-id"]')).toHaveText(eventId);
    await expect(review.locator('[data-role="webhook-replay-delivery-label"]')).toHaveText("Webhook delivery ID");
    await expect(review.locator('[data-role="webhook-replay-delivery-id"]')).toHaveText(fixture.phase191_webhook_id);
    await expect(review.locator('[data-role="webhook-replay-scope"]')).not.toBeEmpty();
    await expect(review).toContainText("requeue the webhook delivery");
    await expect(review).toContainText("admin audit event");
    await expect(page.locator('[data-role="webhook-observed-status"]')).toHaveText("Retries exhausted");
    await expect(review).toContainText("requeue the webhook delivery");
    await capture(
      page,
      testInfo,
      captures,
      "review",
      scenario,
      ["Exact processor and local delivery targets, explicit owner scope, Retries exhausted status, scoped requeue and audit consequence, Cancel replay, and queue-acceptance limit"],
      fixture.phase191_webhook_id
    );

    await page.getByRole("button", { name: "Cancel replay" }).last().click();
    await expect(page.locator('[data-role="replay-confirm"]')).toHaveCount(0);
    await expect(page.locator('[data-role="webhook-observed-status"]')).toHaveText("Retries exhausted");
    await expect(page.locator('[data-role="replay-single"]')).toBeVisible();
    const returnLink = page.getByRole("navigation", { name: "Breadcrumb" }).getByRole("link", { name: "Webhooks" });
    await expect.poll(async () => {
      const href = await returnLink.getAttribute("href");
      if (!href) return null;
      const url = new URL(href, page.url());
      return [url.pathname, url.searchParams.get("status"), url.searchParams.get("type"), url.searchParams.get("livemode")];
    }).toEqual(["/billing/webhooks", "dead", "invoice.payment_failed", "false"]);
    await returnLink.click();
    await waitForMainLiveView(page);
    await expect.poll(() => {
      const url = new URL(page.url());
      return [url.pathname, url.searchParams.get("status"), url.searchParams.get("type"), url.searchParams.get("livemode")];
    }).toEqual(["/billing/webhooks", "dead", "invoice.payment_failed", "false"]);
    await expect(page.locator(`[data-ax-list="webhooks"] tr[data-row-id="${fixture.phase191_webhook_id}"]:visible, [data-ax-list="webhooks"] article[data-row-id="${fixture.phase191_webhook_id}"]:visible`)).toHaveCount(1);

    await page.goto(detailPath);
    await waitForMainLiveView(page);
    await page.setViewportSize({ width: 320, height: 900 });
    await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
    await expect(page.locator("html")).toHaveAttribute("data-theme", "light");
    const detailOverflow = await page.evaluate(() => {
      const identity = document.querySelector('[data-role="webhook-identity"]');
      const status = document.querySelector('[data-role="webhook-observed-status"]');
      const action = document.querySelector('[data-role="replay-single"]');
      return {
        pageWidth: document.documentElement.scrollWidth,
        viewportWidth: innerWidth,
        identityWidth: identity?.scrollWidth ?? null,
        identityClientWidth: identity?.clientWidth ?? null,
        statusReachable: Boolean(status && status.getBoundingClientRect().width > 0),
        actionReachable: Boolean(action && action.getBoundingClientRect().width > 0)
      };
    });
    expect(detailOverflow.pageWidth).toBeLessThanOrEqual(detailOverflow.viewportWidth);
    if (captureStage === "after") {
      expect(detailOverflow.identityWidth).not.toBeNull();
      expect(detailOverflow.identityWidth).toBeLessThanOrEqual(detailOverflow.identityClientWidth);
    }
    expect(detailOverflow.statusReachable).toBeTruthy();
    expect(detailOverflow.actionReachable).toBeTruthy();

    // The mounted pilot uses phase191-matrix. Storybook detail rows live in a
    // separate deterministic catalog fixture set, so seed it after the mounted
    // checks (the seed endpoint resets TestRepo) before opening the static story.
    await seed(request, "admin-catalog-storybook");
    const storybookLongDetail = "/billing/dev/storybook/pages/audit_delivery?tab=webhook_detail_long_content";
    await login(page, storybookLongDetail);
    await expect(page).toHaveURL(/tab=webhook_detail_long_content/);
    await expect(page.locator('[data-catalog-entry="screen.webhook.detail"][data-catalog-state="long_content"]')).toBeVisible();
    await setSettledThemeForScan(page, "light");
    await expect(page.locator("#psb-colormode-dropdown")).toHaveAttribute("data-psb-selected-mode", "light");
    await page.setViewportSize({ width: 320, height: 900 });
    await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
    const longProcessorId = "evt_1Qv6TZk7Rx4Mn2KpJ9Nc5BaX";
    if (captureStage === "before") {
      await expect(page.locator('[data-role="webhook-page-header"] h1')).toHaveText(longProcessorId);
    } else {
      await expect(page.locator('[data-role="webhook-page-header"] h1')).toHaveText("Invoice finalization failed");
      await expect(page.locator('[data-role="webhook-processor-event-id"]')).toHaveAttribute("data-clipboard-text", longProcessorId);
      await expect(page.locator('[data-role="webhook-processor-event-id"]')).toContainText(longProcessorId);
    }
    await expect(page.locator('[data-role="webhook-observed-status"]')).toBeVisible();
    await expect(page.locator('[data-ax-primary-action]')).toBeVisible();
    const longOverflow = await page.evaluate(() => {
      const identity = document.querySelector('[data-role="webhook-identity"]');
      return {
        pageWidth: document.documentElement.scrollWidth,
        viewportWidth: innerWidth,
        identityWidth: identity?.scrollWidth ?? null,
        identityClientWidth: identity?.clientWidth ?? null
      };
    });
    expect(longOverflow.pageWidth).toBeLessThanOrEqual(longOverflow.viewportWidth);
    if (captureStage === "after") {
      expect(longOverflow.identityWidth).not.toBeNull();
      expect(longOverflow.identityWidth).toBeLessThanOrEqual(longOverflow.identityClientWidth);
    }
    await page.evaluate(async () => { await document.fonts.ready; });
    await expect(page.locator('[data-role="webhook-page-header"] h1')).toHaveCSS("font-family", /Besley/);
    const identityScroll = await scrollLiveContainerTo(
      page,
      captureStage === "after"
        ? '[data-role="webhook-identity"]'
        : '[data-role="webhook-page-header"] h1'
    );
    await capture(
      page,
      testInfo,
      captures,
      "long-identity-320",
      longScenario,
      captureStage === "after"
        ? ["320px identity region showing the exact long processor event ID copy control and separately labeled local delivery ID; the descriptive Webhook heading is above this scrolled viewport and is asserted by the mounted test and shown in the matched desktop detail capture"]
        : ["320px top viewport showing the leading visible portion of the pre-change raw processor ID heading; the full value continues below and no separately labeled processor identity is present"],
      "a82e1c73-6330-41a9-b274-cd3a93f4541c",
      false
    );
    captures[captures.length - 1].scroll_target = identityScroll;

    const recoveryScroll = await scrollLiveContainerTo(page, '[data-role="webhook-observed-status"]');
    await expect(page.locator('[data-role="webhook-observed-status"]')).toBeVisible();
    await expect(page.locator('[data-ax-primary-action]')).toBeVisible();
    await capture(
      page,
      testInfo,
      captures,
      "long-recovery-320",
      longScenario,
      ["320px viewport anchored at the current delivery status; replay content below is claimed only if visible in the saved pixels; this static Storybook state does not execute replay"],
      "a82e1c73-6330-41a9-b274-cd3a93f4541c",
      false
    );
    captures[captures.length - 1].scroll_target = recoveryScroll;

    const receipt = {
      phase: "257.8-01",
      stage: captureStage,
      test: "257.8 mounted pilot covers collection, identity, cancellation, return, and narrow long ID",
      result: "passed",
      skipped: false,
      started_at: startedAt,
      finished_at: new Date().toISOString(),
      elapsed_ms: Date.now() - Date.parse(startedAt),
      brand_checks: brandChecks,
      command: "CI=1 ACCRUE_PHASE2578_REVIEW=1 ACCRUE_PHASE2578_CAPTURE_STAGE=<stage> ACCRUE_ADMIN_E2E_BRAND_PROFILE=accrue node scripts/dev/phase252_lab.mjs exec --lane admin-test -- sh -c 'export PLAYWRIGHT_OUTPUT_DIR=tmp/phase2578/$PHASE252_E2E_NONCE; cd accrue_admin && ./node_modules/.bin/playwright test e2e/admin-webhook-recovery-phase2578.spec.js --project=chromium-desktop --workers=1 --grep \"257.8 mounted pilot\" --reporter=list'",
      covered_inputs: [
        "phase191-matrix dead delivery from the validated status/type/livemode collection",
        "separate delivery navigation and validated scoped return",
        "deferred-success and rejected clipboard write through keyboard activation",
        "single replay review and inert cancellation",
        "saved Light, Dark, and System preferences across reload and navigation",
        "source-backed long escaped processor ID at 320px with identity and recovery regions captured separately"
      ],
      captures,
      claim_limits: [
        "Queue acceptance or local completion does not establish provider processing.",
        "Clipboard behavior is a local controlled browser stub, not an operating-system permission outcome.",
        "The Storybook long-ID route is static production-shared rendering and does not establish mounted authorization.",
        "Real operator comprehension is not measured and remains waived as an acceptance gate.",
        "Historical owner screenshot viewport and zoom remain unknown."
      ]
    };
    const outputDir = path.resolve(repoRoot, "accrue_admin", process.env.PLAYWRIGHT_OUTPUT_DIR);
    fs.mkdirSync(outputDir, { recursive: true });
    fs.writeFileSync(path.join(outputDir, `${captureStage}-run-receipt.json`), `${JSON.stringify(receipt, null, 2)}\n`);
  });

});
