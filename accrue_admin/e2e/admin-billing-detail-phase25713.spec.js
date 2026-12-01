const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");

const { test, expect } = require("@playwright/test");
const { login, reset, seed } = require("./support/admin-visual-helpers.js");
const { discoverStorybookStoryUrls, setSettledThemeForScan } = require("./phase200-storybook-helpers.js");

const REPO_ROOT = path.resolve(__dirname, "../..");
const PHASE_DIR = ".planning/phases/257.13-residual-billing-detail-evidence-and-legibility";
const EVIDENCE_ROOT = path.join(REPO_ROOT, PHASE_DIR, "evidence");
const PHASE263_DIR = ".planning/phases/263-payment-refund-action-visibility-and-flow-parity";
const PHASE263_EVIDENCE_ROOT = path.join(REPO_ROOT, PHASE263_DIR, "evidence");
const STORY_ROOT = "/billing/dev/storybook";
const INVOICE_STORY_PATH = `${STORY_ROOT}/pages/billing_records`;
const INVOICE_STORY_TAB = "invoice_detail_default";
const INVOICE_ENTRY = "screen.invoice.detail";
const STAGE = process.env.PHASE25713_LAYOUT_STAGE || "before";
const NONCE = process.env.PHASE252_E2E_NONCE;

test.use({ trace: "off" });

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

async function waitForMounted(page) {
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#main-content")).toBeVisible();
  await page.evaluate(() => document.fonts.ready);
}

async function waitForStorybook(page) {
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#psb-story-live")).toBeVisible();
  await page.evaluate(() => document.fonts.ready);
}

async function openCatalogPair(page, route, entryId, state) {
  const base = new URL(route, page.url());
  const markerSelector = `[data-catalog-entry="${entryId}"][data-catalog-state="${state}"]`;
  await page.goto(`${base.pathname}${base.search}`);
  await waitForStorybook(page);

  let marker = page.locator(`#psb-story-live ${markerSelector}`).first();
  if (await marker.isVisible().catch(() => false)) return `${base.pathname}${base.search}`;

  const tabs = await page.locator("#psb-story-live .psb-story-nav-form select option").evaluateAll((options) =>
    options.map((option) => option.value).filter(Boolean)
  );
  const links = await page.locator('#psb-story-live nav a[phx-click="psb-set-tab"][phx-value-tab]').evaluateAll((anchors) =>
    anchors.map((anchor) => anchor.getAttribute("phx-value-tab")).filter(Boolean)
  );

  const tabCandidates = [INVOICE_STORY_TAB, ...tabs, ...links];
  for (const tab of new Set(tabCandidates)) {
    const url = new URL(base);
    url.searchParams.set("tab", tab);
    await page.goto(`${url.pathname}${url.search}`);
    await waitForStorybook(page);
    marker = page.locator(`#psb-story-live ${markerSelector}`).first();
    if (await marker.isVisible().catch(() => false)) return `${url.pathname}${url.search}`;
  }

  throw new Error(`Storybook did not render ${entryId}/${state} on ${base.pathname}`);
}

async function measureShell(page, selector = ".ax-shell-host") {
  return page.locator(selector).first().evaluate((host) => {
    const rect = (element) => {
      const bounds = element.getBoundingClientRect();
      return {
        x: Math.round(bounds.x * 100) / 100,
        y: Math.round(bounds.y * 100) / 100,
        width: Math.round(bounds.width * 100) / 100,
        height: Math.round(bounds.height * 100) / 100,
        right: Math.round(bounds.right * 100) / 100,
        bottom: Math.round(bounds.bottom * 100) / 100,
      };
    };
    const shell = host.querySelector(".ax-shell");
    const page = host.querySelector(".ax-page");
    const main = host.querySelector("#main-content");
    const title = host.querySelector(".ax-page-header h1, .ax-page h1");
    const logo = host.querySelector('[data-admin-profile-mark="light"], .ax-sidebar-logo-mark');
    const style = title ? getComputedStyle(title) : null;
    return {
      viewport: { width: innerWidth, height: innerHeight },
      document_scroll_width: document.documentElement.scrollWidth,
      host: rect(host),
      host_client_width: host.clientWidth,
      host_scroll_width: host.scrollWidth,
      shell: shell ? rect(shell) : null,
      shell_client_width: shell?.clientWidth ?? null,
      shell_scroll_width: shell?.scrollWidth ?? null,
      main: main ? rect(main) : null,
      page: page ? rect(page) : null,
      page_client_width: page?.clientWidth ?? null,
      page_scroll_width: page?.scrollWidth ?? null,
      title: title ? { text: title.innerText, font_family: style.fontFamily } : null,
      brand: {
        profile: shell?.getAttribute("data-admin-profile") ?? null,
        theme: shell?.getAttribute("data-theme") ?? null,
        palette: shell ? getComputedStyle(shell).getPropertyValue("--ax-base").trim() : null,
        mark_present: Boolean(logo),
        fonts_ready: document.fonts.status === "loaded",
      },
    };
  });
}

async function capture(page, directory, filename, options = {}) {
  const file = path.join(directory, filename);
  if (fs.existsSync(file)) throw new Error(`Refusing to replace immutable evidence image: ${file}`);
  const bytes = await page.screenshot({ path: file, animations: "disabled", ...options });
  return { path: path.relative(REPO_ROOT, file), sha256: sha256(bytes), bytes: bytes.length };
}

test("@phase263-refund follows the static entry to its named review and result", async ({ page, request }) => {
  test.setTimeout(120_000);
  const captureStage = process.env.PHASE263_CAPTURE_STAGE || "after";
  expect(["before", "verify", "after", "regions", "dispatching-after"]).toContain(captureStage);
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Storybook port").not.toBe(59584);

  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  const health = await healthResponse.json();
  expect(health.nonce).toBe(NONCE);

  await reset(request);
  await seed(request, "admin-catalog-storybook");
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });

  const flowRoute = STORY_ROOT + "/flows/billing_records?tab=payment_journey";
  const paymentRoute = STORY_ROOT + "/pages/payment?tab=questioned_payment";

  if (captureStage === "before") {
    const evidenceDir = path.join(PHASE263_EVIDENCE_ROOT, "payment-journey-before-" + NONCE);
    if (fs.existsSync(evidenceDir)) throw new Error("Refusing to replace immutable Phase 263 baseline directory " + evidenceDir);
    fs.mkdirSync(evidenceDir, { recursive: false });
    await page.goto(flowRoute);
    await waitForStorybook(page);
    await setSettledThemeForScan(page, "light");

    const flow = page.locator('#psb-story-live [data-flow-entry="flow.payment-investigation"]');
    await expect(flow).toBeVisible();
    await expect(flow.locator("#payment-review")).toContainText("Riverside Dental");
    await expect(flow.locator("#payment-review")).toContainText("$126.40");
    await expect(flow.locator("#refund-result")).toContainText("$31.60");
    await expect(flow.locator("#payment-return")).toContainText("Return to the customer’s payments");
    const brand = await page.locator("#accrue-admin-shell").evaluateAll((shells) =>
      shells.map((shell) => ({
        profile: shell.getAttribute("data-admin-profile"),
        theme: shell.getAttribute("data-theme"),
      }))
    );
    expect(brand.length).toBeGreaterThan(0);
    expect(brand.every((item) => item.profile === "accrue")).toBe(true);
    const zoom = await page.evaluate(() => Math.round(window.devicePixelRatio * 100));
    expect(zoom).toBe(100);

    const baselineRegions = [
      { selector: "#payment-review", filename: "payment-journey-before-payment-review.png" },
      { selector: "#refund-review", filename: "payment-journey-before-refund-review.png" },
      { selector: "#refund-result", filename: "payment-journey-before-refund-result.png" },
      { selector: "#payment-return", filename: "payment-journey-before-payment-return.png" },
    ];
    for (const region of baselineRegions) {
      const section = flow.locator(region.selector);
      await expect(section).toBeVisible();
      await section.scrollIntoViewIfNeeded();
      const screenshot = await capture(page, evidenceDir, region.filename);
      console.log("Phase 263 immutable baseline: " + JSON.stringify({
        ...screenshot,
        route: flowRoute,
        scenario: "payment_journey",
        viewport: page.viewportSize(),
        theme: "light",
        zoom,
        region: "viewport positioned on " + region.selector + " with surrounding flow content",
      }));
    }
    return;
  }

  await page.goto(flowRoute);
  await waitForStorybook(page);
  await setSettledThemeForScan(page, "light");

  const ordinaryFlow = page.locator('#psb-story-live [data-flow-entry="flow.payment-investigation"]');
  const ordinaryPayment = ordinaryFlow.locator("#payment-review .ax-payment-page").first();
  const paymentTypography = await ordinaryPayment.evaluate((element) => {
    const heading = getComputedStyle(element.querySelector(".ax-payment-heading"));
    const section = getComputedStyle(element.querySelector(".ax-detail-section-title"));
    const body = getComputedStyle(element.querySelector(".ax-payment-refunds p.ax-body"));
    const label = getComputedStyle(element.querySelector(".ax-payment-overview dt"));
    const paymentAmount = getComputedStyle(element.querySelector(".ax-payment-overview-amount"));
    const refundAmount = getComputedStyle(element.querySelector(".ax-payment-refund-amount .ax-money"));
    return {
      headingSize: heading.fontSize,
      headingWeight: heading.fontWeight,
      headingFamily: heading.fontFamily,
      sectionSize: section.fontSize,
      bodySize: body.fontSize,
      labelSize: label.fontSize,
      labelWeight: label.fontWeight,
      paymentAmountSize: paymentAmount.fontSize,
      paymentAmountWeight: paymentAmount.fontWeight,
      paymentAmountFamily: paymentAmount.fontFamily,
      refundAmountSize: refundAmount.fontSize,
      refundAmountWeight: refundAmount.fontWeight,
      refundAmountFamily: refundAmount.fontFamily,
    };
  });
  expect(paymentTypography.headingSize).toBe("28px");
  expect(paymentTypography.headingWeight).toBe("600");
  expect(paymentTypography.headingFamily).toContain("Besley");
  expect(paymentTypography.sectionSize).toBe("15px");
  expect(paymentTypography.bodySize).toBe("14px");
  expect(paymentTypography.labelSize).toBe("11px");
  expect(paymentTypography.labelWeight).toBe("600");
  expect(paymentTypography.paymentAmountSize).toBe("14px");
  expect(paymentTypography.paymentAmountWeight).toBe("400");
  expect(paymentTypography.paymentAmountFamily).toContain("IBM Plex Mono");
  expect(paymentTypography.refundAmountSize).toBe("14px");
  expect(paymentTypography.refundAmountWeight).toBe("400");
  expect(paymentTypography.refundAmountFamily).toContain("IBM Plex Mono");

  const composedEntry = ordinaryFlow.locator('#payment-review a[data-role="storybook-static-refund-action"]');
  await expect(composedEntry).toHaveAttribute("href", "#refund-review");
  expect(await composedEntry.getAttribute("phx-click")).toBeNull();
  await composedEntry.click();
  await expect(page).toHaveURL(/#refund-review$/);
  const composedReview = ordinaryFlow.locator("#refund-review [data-role='storybook-static-refund-review']");
  await expect(composedReview).toBeVisible();
  await expect(composedReview).toContainText("$31.60");
  await expect(composedReview).toContainText("Payment record ID");
  const reviewAmount = composedReview.locator(".ax-refund-confirm-panel__amount .ax-field-value").first();
  await expect(reviewAmount).toHaveCSS("font-size", "14px");
  await expect(reviewAmount).toHaveCSS("font-weight", "400");
  await expect(reviewAmount).toHaveCSS("font-family", /IBM Plex Mono/);
  expect(await composedReview.evaluate((element) => getComputedStyle(element).backgroundColor)).toBe(
    "rgb(251, 248, 240)"
  );
  await expect(ordinaryFlow.locator("#payment-review .ax-payment-page")).toContainText("Riverside Dental");
  await expect(ordinaryFlow.locator("#payment-review .ax-payment-page")).toContainText("INV-2026-1048");

  const composedResultLink = ordinaryFlow.locator("#refund-review a[data-role='storybook-refund-result-example']");
  await expect(composedResultLink).toHaveAttribute("href", "#refund-result");
  expect(await composedResultLink.getAttribute("phx-click")).toBeNull();
  await composedResultLink.click();
  await expect(page).toHaveURL(/#refund-result$/);
  const composedOutcome = ordinaryFlow.locator("#refund-result [data-role='refund-outcome']");
  await expect(composedOutcome).toContainText("$31.60");
  const outcomeAmount = composedOutcome.locator(".ax-refund-confirm-panel__amount .ax-field-value").first();
  await expect(outcomeAmount).toHaveCSS("font-size", "14px");
  await expect(outcomeAmount).toHaveCSS("font-weight", "400");
  await expect(outcomeAmount).toHaveCSS("font-family", /IBM Plex Mono/);
  expect(await composedOutcome.evaluate((element) => getComputedStyle(element).backgroundColor)).toBe(
    "rgb(251, 248, 240)"
  );
  await setSettledThemeForScan(page, "dark");
  expect(await composedOutcome.evaluate((element) => getComputedStyle(element).backgroundColor)).toBe(
    "rgb(31, 69, 56)"
  );
  await setSettledThemeForScan(page, "light");
  await expect(ordinaryFlow.locator("#refund-return, #payment-return")).toHaveCount(1);

  const composedReturn = ordinaryFlow.locator('[aria-label="Recovery and return"] a[data-catalog-return]');
  const composedReturnUrl = new URL(await composedReturn.getAttribute("href"), page.url());
  expect(composedReturnUrl.pathname).toBe(`${STORY_ROOT}/pages/billing_records`);
  expect(composedReturnUrl.searchParams.has("tab")).toBe(true);
  await composedReturn.click();
  await expect(page).toHaveURL(/\/pages\/billing_records\?tab=payment_collection_default(?:#.*)?$/);
  await waitForStorybook(page);

  await page.goto(flowRoute);
  await waitForStorybook(page);
  await setSettledThemeForScan(page, "light");

  const alternativeStates = [
    {
      state: "result_pending",
      label: "Refund pending",
      message: "The payment processor is still processing this refund. This refund is not settled yet.",
    },
    {
      state: "result_failed",
      label: "Refund declined",
      message: "The payment processor declined this refund. No refund was accepted.",
    },
    {
      state: "result_unconfirmed",
      label: "Not confirmed",
      message: "The request may have reached the payment processor.",
    },
    {
      state: "unsupported_processor",
      label: "Unsupported processor",
      message: "Refunds are not available for this payment processor.",
    },
    {
      state: "missing_evidence",
      label: "Missing payment evidence",
      message: "Not recorded",
    },
    {
      state: "zero_refundable",
      label: "No refundable balance",
      message: "No refundable balance because the recorded payment amount is zero.",
    },
    {
      state: "dispatching",
      label: "One-cent refund",
      message: "Wait here for the outcome of this request.",
    },
  ];

  for (let index = 0; index < alternativeStates.length; index += 1) {
    const alternative = alternativeStates[index];
    const flow = page.locator('#psb-story-live [data-flow-entry="flow.payment-investigation"]');
    const statesDisclosure = flow.locator("details").filter({ hasText: "Other payment and refund states" });
    await statesDisclosure.locator("summary").click();
    const link = statesDisclosure.locator(`a[href="../pages/payment?tab=${alternative.state}"]`);
    await expect(link).toHaveText(alternative.label);
    expect(await link.getAttribute("phx-click")).toBeNull();
    await link.click();
    await expect(page).toHaveURL(new RegExp(`/pages/payment\\?tab=${alternative.state}(?:#.*)?$`));
    await waitForStorybook(page);

    const product = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page").first();
    await expect(product).toContainText(alternative.message);
    expect(
      await product.locator("[phx-click], [phx-change], [phx-submit], [phx-window-keydown]").count()
    ).toBe(0);

    if (alternative.state === "result_pending") {
      await expect(product.locator("[data-role='refund-outcome-message']")).toContainText(
        "Accrue will not retry automatically."
      );
    } else if (alternative.state === "result_failed") {
      await expect(product.locator("[data-role='refund-outcome-message']")).toContainText(
        "Review the refund amount and reason. If the decline persists, contact the processor before trying again."
      );
    } else if (alternative.state === "result_unconfirmed") {
      await expect(product.locator("[data-role='refund-outcome-message']")).toContainText(
        "reload payment details before preparing another refund. Accrue will not retry automatically."
      );
    } else if (alternative.state === "missing_evidence") {
      await expect(product.locator(".ax-payment-overview-id-missing")).toHaveText("Not recorded");
      await expect(product.locator("[data-role='storybook-static-refund-action']")).toBeVisible();
    } else if (alternative.state === "zero_refundable") {
      await expect(product.locator("[data-role='refund-unavailable']")).toContainText(
        "No refundable balance because the recorded payment amount is zero."
      );
      await expect(product.locator(".ax-payment-refunds")).toContainText(
        "No refunds recorded for this payment."
      );
      await expect(product.locator("[data-role='storybook-static-refund-action']")).toHaveCount(0);
    } else if (alternative.state === "dispatching") {
      await expect(product.locator("[data-role='refund-request-status']")).toContainText("Submitting");
      await expect(product.locator("[data-role='refund-dispatch-status']")).toContainText(
        "Wait here for the outcome of this request."
      );
      await expect(product.locator("[data-role='confirm-refund']")).toHaveCount(0);
      await expect(product.locator("[data-role='storybook-static-refund-action']")).toHaveCount(0);
    } else {
      await expect(product.locator("[data-role='refund-unavailable']")).toHaveText(
        "Refunds are not available for this payment processor."
      );
      await expect(product.locator("[data-role='storybook-static-refund-action']")).toHaveCount(0);
    }

    if (index < alternativeStates.length - 1) {
      await page.goto(flowRoute);
      await waitForStorybook(page);
      await setSettledThemeForScan(page, "light");
    }
  }

  for (const [tab, requiredText] of [
    ["payment_detail_missing_evidence", "Not recorded"],
    ["payment_detail_braintree_capability", "Pre-settlement voids are separate."],
  ]) {
    const route = `${STORY_ROOT}/pages/billing_records?tab=${tab}`;
    await page.goto(route);
    await waitForStorybook(page);
    await setSettledThemeForScan(page, "light");
    const specimen = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page").first();
    await expect(specimen).toContainText(requiredText);
    await expect(specimen.locator("[data-role='storybook-static-refund-action']")).toBeVisible();
    expect(await specimen.locator("[phx-click], [phx-change], [phx-submit], [phx-window-keydown]").count()).toBe(0);
  }

  await page.goto(`${STORY_ROOT}/pages/payment?tab=long_content`);
  await waitForStorybook(page);
  await setSettledThemeForScan(page, "light");
  const longHost = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-shell-host").first();
  await longHost.evaluate((element) => {
    element.style.width = "320px";
    element.style.maxWidth = "320px";
  });
  await page.evaluate(() => document.fonts.ready);
  const longPage = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page").first();
  await expect(longPage).toContainText("Sainte-Claire Regional Dental and Maxillofacial Surgery Associates");
  await expect(longPage).toContainText("ch_T5nR8kM2pV6qL9");
  await expect(longPage).toContainText("INV-2026-1048");
  await expect(longPage.locator("[data-clipboard-text='ch_T5nR8kM2pV6qL9']")).toBeVisible();
  await expect(longPage.locator('a[data-role="storybook-static-refund-action"]')).toBeVisible();
  const longLayout = await longHost.evaluate((element) => ({
    clientWidth: element.clientWidth,
    scrollWidth: element.scrollWidth,
    customer: (() => {
      const node = element.querySelector(".ax-payment-overview-customer-facts dd");
      const style = getComputedStyle(node);
      return { clientWidth: node.clientWidth, scrollWidth: node.scrollWidth, whiteSpace: style.whiteSpace };
    })(),
    brandProfile: element.querySelector(".ax-shell")?.getAttribute("data-admin-profile"),
    displayFontVariable: getComputedStyle(element.querySelector(".ax-shell")).getPropertyValue("--ax-font-display").trim(),
    monoFontVariable: getComputedStyle(element.querySelector(".ax-shell")).getPropertyValue("--ax-font-mono").trim(),
    palette: getComputedStyle(element.querySelector(".ax-shell")).getPropertyValue("--ax-base").trim(),
    brandMark: Boolean(element.querySelector('[data-admin-profile-mark="light"], .ax-sidebar-logo-mark')),
    headingFont: getComputedStyle(element.querySelector(".ax-payment-heading")).fontFamily,
    bodyFont: getComputedStyle(element.querySelector(".ax-body")).fontFamily,
    brandFontsLoaded: document.fonts.check('400 14px "Public Sans"'),
  }));
  expect(longLayout.scrollWidth).toBeLessThanOrEqual(longLayout.clientWidth);
  expect(longLayout.customer.scrollWidth).toBeLessThanOrEqual(longLayout.customer.clientWidth);
  expect(longLayout.customer.whiteSpace).not.toBe("nowrap");
  expect(longLayout.brandProfile).toBe("accrue");
  expect(longLayout.displayFontVariable).toMatch(/Besley/);
  expect(longLayout.monoFontVariable).toMatch(/IBM Plex Mono/);
  expect(longLayout.palette).not.toBe("");
  expect(longLayout.brandMark).toBe(true);
  expect(longLayout.brandFontsLoaded).toBe(true);
  expect(longLayout.headingFont).toMatch(/Besley/);
  expect(longLayout.bodyFont).toMatch(/Public Sans/);
  await setSettledThemeForScan(page, "dark");
  await expect(page.locator("#psb-story-live .psb-sandbox.accrue-admin")).toHaveClass(/ax-theme-dark-shim/);
  const longEntry = longPage.locator('a[data-role="storybook-static-refund-action"]');
  await longEntry.focus();
  const darkFocus = await longEntry.evaluate((element) => {
    const style = getComputedStyle(element);
    const bounds = element.getBoundingClientRect();
    return {
      visible: bounds.width > 0 && bounds.height > 0,
      target: { width: bounds.width, height: bounds.height },
      focus: (style.outlineStyle !== "none" && style.outlineWidth !== "0px") || style.boxShadow !== "none",
    };
  });
  expect(darkFocus.visible).toBe(true);
  expect(darkFocus.target.width).toBeGreaterThanOrEqual(44);
  expect(darkFocus.target.height).toBeGreaterThanOrEqual(44);
  expect(darkFocus.focus).toBe(true);
  console.log(`Phase 263 narrow/dark long-content measurement: ${JSON.stringify({ light: longLayout, dark_focus: darkFocus })}`);

  await page.goto(paymentRoute);
  await waitForStorybook(page);
  await setSettledThemeForScan(page, "light");
  const host = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-shell-host").first();
  await expect(host).toBeVisible();
  await host.evaluate((element) => {
    element.style.width = "320px";
    element.style.maxWidth = "320px";
  });
  await page.evaluate(() => document.fonts.ready);

  const payment = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page").first();
  const entry = payment.locator('a[data-role="storybook-static-refund-action"]');
  await expect(entry).toBeVisible();
  await expect(entry).toHaveText("Refund charge");
  const href = await entry.getAttribute("href");
  const reviewUrl = new URL(href, page.url());
  expect(reviewUrl.pathname).toBe(STORY_ROOT + "/pages/payment");
  expect(reviewUrl.searchParams.get("tab")).toBe("review_refund");
  expect(href).not.toBe("#");
  const describedBy = await entry.getAttribute("aria-describedby");
  expect(describedBy).toBeTruthy();
  const previewNote = payment.locator('[id="' + describedBy + '"]');
  await expect(previewNote).toHaveText("Preview only — opens the static refund review. No refund will be submitted.");

  const entryBox = await entry.boundingBox();
  expect(entryBox).not.toBeNull();
  expect(entryBox.width).toBeGreaterThanOrEqual(44);
  expect(entryBox.height).toBeGreaterThanOrEqual(44);
  await page.evaluate(() => {
    if (document.activeElement && typeof document.activeElement.blur === "function") document.activeElement.blur();
  });
  let reachedByKeyboard = false;
  for (let index = 0; index < 50; index += 1) {
    await page.keyboard.press("Tab");
    if (await entry.evaluate((element) => element === document.activeElement)) {
      reachedByKeyboard = true;
      break;
    }
  }
  expect(reachedByKeyboard).toBe(true);
  const focusStyle = await entry.evaluate((element) => {
    const style = window.getComputedStyle(element);
    return (style.outlineStyle !== "none" && style.outlineWidth !== "0px") || style.boxShadow !== "none";
  });
  expect(focusStyle).toBe(true);
  expect(await entry.getAttribute("phx-click")).toBeNull();
  expect(await payment.locator("[phx-click]").count()).toBe(0);
  expect(await payment.locator("[phx-change], [phx-submit], [phx-window-keydown]").count()).toBe(0);
  await expect(payment.locator("#charge-refund-drawer")).toHaveCount(0);
  await expect(payment.locator("[data-role='confirm-refund']")).toHaveCount(0);
  await page.keyboard.press("Enter");
  await expect(page).toHaveURL(/\/pages\/payment\?tab=review_refund(?:#.*)?$/);
  await waitForStorybook(page);

  const review = page.locator('#psb-story-live .psb-sandbox.accrue-admin [data-role="storybook-static-refund-review"]');
  await expect(review).toBeVisible();
  await expect(review).toContainText("$31.60");
  await expect(page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page")).toContainText("Riverside Dental");
  await expect(page.locator("#psb-story-live .psb-sandbox.accrue-admin #charge-refund-drawer")).toHaveCount(0);
  await expect(page.locator("#psb-story-live .psb-sandbox.accrue-admin button[data-role='confirm-refund']")).toHaveCount(0);
  const resultLink = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-refund-review-preview-footer a");
  await expect(resultLink).toHaveText("View refund result example");
  expect(await resultLink.getAttribute("phx-click")).toBeNull();
  const resultUrl = new URL(await resultLink.getAttribute("href"), page.url());
  expect(resultUrl.pathname).toBe(STORY_ROOT + "/pages/payment");
  expect(resultUrl.searchParams.get("tab")).toBe("result_confirmed");
  await resultLink.click();
  await expect(page).toHaveURL(/\/pages\/payment\?tab=result_confirmed(?:#.*)?$/);
  await waitForStorybook(page);

  const outcome = page.locator('#psb-story-live .psb-sandbox.accrue-admin [data-role="refund-outcome"]');
  await expect(outcome).toBeVisible();
  await expect(outcome).toHaveAttribute("data-status", "succeeded");
  await expect(outcome).toContainText("$31.60");
  const resultPayment = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page");
  await expect(resultPayment).toContainText("Riverside Dental");
  await expect(resultPayment).toContainText("ch_T5nR8kM2pV6qL9");

  if (captureStage === "after") {
    const evidenceDir = path.join(PHASE263_EVIDENCE_ROOT, `review-fixes-${NONCE}`);
    fs.mkdirSync(evidenceDir, { recursive: false });
    const zoom = await page.evaluate(() => Math.round(window.devicePixelRatio * 100));
    expect(zoom).toBe(100);

    await page.goto(flowRoute);
    await waitForStorybook(page);
    await setSettledThemeForScan(page, "light");
    const afterFlow = page.locator('#psb-story-live [data-flow-entry="flow.payment-investigation"]');
    await expect(afterFlow.locator("#refund-result")).toContainText("$31.60");
    await expect(afterFlow.locator("#payment-return")).toContainText("Riverside Dental");

    await afterFlow.locator("#payment-review").scrollIntoViewIfNeeded();
    const reviewImage = await capture(page, evidenceDir, "payment-review-after.png");
    console.log(`Phase 263 matched review viewport after image: ${JSON.stringify({
      ...reviewImage,
      route: flowRoute,
      scenario: "payment_journey",
      viewport: page.viewportSize(),
      theme: "light",
      zoom,
      region: "viewport positioned on #payment-review with surrounding Payment flow content",
    })}`);

    const unsupportedRoute = `${STORY_ROOT}/pages/payment?tab=unsupported_processor`;
    await page.goto(unsupportedRoute);
    await waitForStorybook(page);
    await setSettledThemeForScan(page, "light");
    const unsupportedPage = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page").first();
    const unavailableReason = unsupportedPage.locator("[data-role='refund-unavailable']");
    await expect(unavailableReason).toHaveText("Refunds are not available for this payment processor.");
    await expect(unsupportedPage.locator("[data-role='storybook-static-refund-action']")).toHaveCount(0);
    await unavailableReason.scrollIntoViewIfNeeded();
    const unsupportedImage = await capture(page, evidenceDir, "unsupported-processor-after.png");
    console.log(`Phase 263 unsupported-processor after image: ${JSON.stringify({
      ...unsupportedImage,
      route: unsupportedRoute,
      scenario: "unsupported_processor",
      viewport: page.viewportSize(),
      theme: "light",
      zoom,
      region: "viewport positioned on the cause-specific unavailable refund reason with payment identity nearby",
    })}`);

    const pendingRoute = `${STORY_ROOT}/pages/payment?tab=result_pending`;
    await page.goto(pendingRoute);
    await waitForStorybook(page);
    await setSettledThemeForScan(page, "light");
    const pendingPage = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page").first();
    await expect(pendingPage.locator("[data-role='refund-outcome-message']")).toContainText(
      "This refund is not settled yet."
    );
    await pendingPage.locator("[data-role='refund-outcome']").scrollIntoViewIfNeeded();
    const pendingImage = await capture(page, evidenceDir, "refund-pending-after.png");
    console.log(`Phase 263 pending-outcome after image: ${JSON.stringify({
      ...pendingImage,
      route: pendingRoute,
      scenario: "result_pending",
      viewport: page.viewportSize(),
      theme: "light",
      zoom,
      region: "viewport positioned on the pending outcome with its not-settled and no-retry guidance",
    })}`);

    await setSettledThemeForScan(page, "dark");
    expect(
      await pendingPage.locator("[data-role='refund-outcome']").evaluate((element) =>
        getComputedStyle(element).backgroundColor
      )
    ).toBe("rgb(31, 69, 56)");
    await pendingPage.locator("[data-role='refund-outcome']").scrollIntoViewIfNeeded();
    const pendingDarkImage = await capture(page, evidenceDir, "refund-pending-dark-after.png");
    console.log(`Phase 263 pending-outcome dark after image: ${JSON.stringify({
      ...pendingDarkImage,
      route: pendingRoute,
      scenario: "result_pending",
      viewport: page.viewportSize(),
      theme: "dark",
      zoom,
      region: "viewport positioned on the raised pending outcome panel and settlement guidance",
    })}`);

    const zeroRoute = `${STORY_ROOT}/pages/payment?tab=zero_refundable`;
    await page.goto(zeroRoute);
    await waitForStorybook(page);
    await setSettledThemeForScan(page, "light");
    const zeroPage = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page").first();
    await expect(zeroPage.locator("[data-role='refund-unavailable']")).toContainText(
      "No refundable balance because the recorded payment amount is zero."
    );
    await expect(zeroPage.locator(".ax-payment-refunds")).toContainText(
      "No refunds recorded for this payment."
    );
    await zeroPage.locator(".ax-payment-refunds").scrollIntoViewIfNeeded();
    const zeroImage = await capture(page, evidenceDir, "zero-refund-history-after.png");
    console.log(`Phase 263 zero-refund-history after image: ${JSON.stringify({
      ...zeroImage,
      route: zeroRoute,
      scenario: "zero_refundable",
      viewport: page.viewportSize(),
      theme: "light",
      zoom,
      region: "viewport positioned on the zero-balance reason and independent empty refund history",
    })}`);

    await page.setViewportSize({ width: 375, height: 812 });
    await page.goto(paymentRoute);
    await waitForStorybook(page);
    await setSettledThemeForScan(page, "light");
    const mobilePayment = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page").first();
    const mobileEntry = mobilePayment.locator('[data-role="storybook-static-refund-action"]');
    await expect(mobileEntry).toBeVisible();
    await expect(mobilePayment.locator('[data-role="storybook-refund-preview-note"]')).toBeVisible();
    await mobileEntry.scrollIntoViewIfNeeded();
    const mobileMetrics = await page.evaluate(() => ({
      viewport: { width: window.innerWidth, height: window.innerHeight },
      documentWidth: document.documentElement.scrollWidth,
      bodyWidth: document.body.scrollWidth,
    }));
    expect(mobileMetrics.documentWidth).toBeLessThanOrEqual(mobileMetrics.viewport.width);
    expect(mobileMetrics.bodyWidth).toBeLessThanOrEqual(mobileMetrics.viewport.width);
    const mobileImage = await capture(page, evidenceDir, "payment-mobile-after.png");
    console.log(`Phase 263 mobile payment after image: ${JSON.stringify({
      ...mobileImage,
      route: paymentRoute,
      scenario: "payment_detail_ordinary",
      viewport: page.viewportSize(),
      theme: "light",
      zoom,
      region: "ordinary Payment view at 375x812 with Refund charge and its preview explanation in view",
    })}`);
    await page.setViewportSize({ width: 1280, height: 900 });

  }

  if (captureStage === "regions") {
    fs.mkdirSync(PHASE263_EVIDENCE_ROOT, { recursive: true });
    const zoom = await page.evaluate(() => Math.round(window.devicePixelRatio * 100));
    expect(zoom).toBe(100);
    await page.goto(flowRoute);
    await waitForStorybook(page);
    await setSettledThemeForScan(page, "light");
    const regionFlow = page.locator('#psb-story-live [data-flow-entry="flow.payment-investigation"]');
    const regions = [
      ["refund-review", "payment-journey-after-refund-review.png"],
      ["refund-result", "payment-journey-after-refund-result.png"],
      ["payment-return", "payment-journey-after-payment-return.png"],
    ];
    for (const [selector, filename] of regions) {
      const section = regionFlow.locator(`#${selector}`);
      await expect(section).toBeVisible();
      await section.scrollIntoViewIfNeeded();
      const screenshot = await capture(page, PHASE263_EVIDENCE_ROOT, filename);
      console.log(`Phase 263 matched ${selector} viewport after image: ${JSON.stringify({
        ...screenshot,
        route: flowRoute,
        scenario: "payment_journey",
        viewport: page.viewportSize(),
        theme: "light",
        zoom,
        region: `viewport positioned on #${selector} with surrounding Payment flow content`,
      })}`);
    }
  }

  if (captureStage === "dispatching-after") {
    const evidenceDir = path.join(PHASE263_EVIDENCE_ROOT, `dispatching-after-${NONCE}`);
    fs.mkdirSync(evidenceDir, { recursive: false });
    const dispatchingRoute = `${STORY_ROOT}/pages/payment?tab=dispatching`;
    await page.goto(dispatchingRoute);
    await waitForStorybook(page);
    await setSettledThemeForScan(page, "light");
    const dispatchingPage = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page").first();
    await expect(dispatchingPage.locator("[data-role='payment-overview'] h1")).toHaveText("Payment");
    await expect(dispatchingPage.locator("[data-role='refund-request-status']")).toContainText("Submitting");
    await expect(dispatchingPage.locator("[data-role='storybook-static-refund-action']")).toHaveCount(0);
    await page.evaluate(() => {
      window.scrollTo(0, 0);
      for (const element of document.querySelectorAll("#psb-story-live, #psb-story-live *")) {
        if (element.scrollHeight > element.clientHeight) element.scrollTop = 0;
      }
    });
    await page.evaluate(() => document.fonts.ready);
    const zoom = await page.evaluate(() => Math.round(window.devicePixelRatio * 100));
    expect(zoom).toBe(100);
    const dispatchingImage = await capture(page, evidenceDir, "dispatching-viewport-after.png");
    console.log(`Phase 263 dispatching after image: ${JSON.stringify({
      ...dispatchingImage,
      route: dispatchingRoute,
      scenario: "dispatching",
      viewport: page.viewportSize(),
      theme: "light",
      zoom,
      region: "viewport reset to the story top: payment identity, action slot and in-flight one-cent request",
    })}`);
  }

});

test("@phase25713-layout-mounted captures first-Tab focus at the mounted invoice viewport", async ({ page, request }, testInfo) => {
  test.setTimeout(60_000);
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Admin port").not.toBe(42179);
  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  const health = await healthResponse.json();
  expect(health.nonce).toBe(NONCE);

  const evidenceDir = path.join(EVIDENCE_ROOT, `layout-mounted-${STAGE}-${NONCE}`);
  if (fs.existsSync(evidenceDir)) throw new Error(`Refusing to replace immutable evidence directory ${evidenceDir}`);
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(evidenceDir, { recursive: false });
  await reset(request);
  const fixture = await seed(request, "phase241-review-matrix");
  const sourcePaths = [
    "accrue_admin/e2e/admin-billing-detail-phase25713.spec.js",
    "accrue_admin/lib/accrue_admin/components/app_shell.ex",
    "accrue_admin/lib/accrue_admin/components/topbar.ex",
    "accrue_admin/assets/js/hooks/connection_state.js",
    "accrue_admin/assets/css/app.css",
  ];
  const sourceSha256 = Object.fromEntries(sourcePaths.map((file) => [
    file,
    sha256(fs.readFileSync(path.join(REPO_ROOT, file))),
  ]));

  const customerReturn = `/billing/customers/${fixture.customer_id}?tab=invoices`;
  const mountedRoute = `/billing/invoices/${fixture.invoice_id}?return_to=${encodeURIComponent(customerReturn)}`;
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
  await page.setViewportSize({ width: 320, height: 900 });
  await login(page, mountedRoute);
  await waitForMounted(page);
  await expect(page.locator("html")).toHaveAttribute("data-admin-profile", "accrue");
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
  await expect(page).toHaveURL(new RegExp(`/billing/invoices/${fixture.invoice_id}`));
  await expect(page.locator(".ax-page")).toContainText("E2E-199-JPY-001");
  await expect(page.locator(".ax-page")).toContainText("Open");
  await expect(page.locator(".ax-summary-title")).toHaveCSS("font-family", /Besley/);
  const measurement = await measureShell(page);
  await expect.poll(() => page.evaluate(() => document.fonts.check('600 24px "Besley"') && document.fonts.check('400 14px "Public Sans"'))).toBe(true);

  const describeActiveElement = () => page.evaluate(() => {
    const element = document.activeElement;
    return {
      tag: element?.tagName?.toLowerCase() ?? null,
      id: element?.id ?? null,
      class_name: typeof element?.className === "string" ? element.className : null,
      href: element?.getAttribute?.("href") ?? null,
      skip_link: Boolean(element?.matches?.(".ax-skip-link")),
    };
  });
  const postMountFocus = await describeActiveElement();
  await expect(page.locator("#main-content")).toBeFocused();
  await page.keyboard.press("Tab");
  const focusEvidence = await page.evaluate(() => {
    const element = document.activeElement;
    const candidateSelector = 'a[href],area[href],button,input,select,textarea,summary,iframe,object,embed,[contenteditable="true"],[tabindex]:not([tabindex="-1"])';
    const focusable = [...document.querySelectorAll(candidateSelector)]
      .filter((candidate) => {
        const style = getComputedStyle(candidate);
        return candidate.tabIndex >= 0 && !candidate.disabled && style.display !== "none" && style.visibility !== "hidden" && candidate.getClientRects().length > 0;
      })
      .slice(0, 5)
      .map((candidate) => ({
        tag: candidate.tagName.toLowerCase(),
        id: candidate.id || null,
        class_name: typeof candidate.className === "string" ? candidate.className : null,
        href: candidate.getAttribute("href"),
        role: candidate.getAttribute("role"),
        tabindex: candidate.tabIndex,
      }));
    const skip = document.querySelector(".ax-skip-link");
    const skipStyle = getComputedStyle(skip);
    const skipRect = skip.getBoundingClientRect();
    return {
      active_element: {
        tag: element?.tagName?.toLowerCase() ?? null,
        id: element?.id ?? null,
        class_name: typeof element?.className === "string" ? element.className : null,
        href: element?.getAttribute?.("href") ?? null,
        skip_link: Boolean(element?.matches?.(".ax-skip-link")),
      },
      first_five_focusable: focusable,
      skip_link: {
        href: skip.getAttribute("href"),
        explicit_tabindex: skip.getAttribute("tabindex"),
        effective_tabindex: skip.tabIndex,
        display: skipStyle.display,
        visibility: skipStyle.visibility,
        position: skipStyle.position,
        left: skipStyle.left,
        rect: { x: skipRect.x, y: skipRect.y, width: skipRect.width, height: skipRect.height },
        shell_child_index: [...document.querySelector("#accrue-admin-shell").children].indexOf(skip),
      },
    };
  });
  const firstTab = focusEvidence.active_element;
  expect(firstTab.href, "initial main focus makes the first Tab enter invoice content").toBe("/billing/invoices");
  console.log(`Phase 257.13 mounted focus path: ${JSON.stringify({ post_mount: postMountFocus, first_tab: firstTab, dom_order: focusEvidence.first_five_focusable, skip_link: focusEvidence.skip_link })}`);
  const skip = page.locator(".ax-skip-link");
  const shiftTabPath = [];
  for (let index = 0; index < 10 && !(await skip.evaluate((element) => element === document.activeElement)); index += 1) {
    await page.keyboard.press("Shift+Tab");
    shiftTabPath.push(await describeActiveElement());
  }
  await expect(skip, `Shift+Tab path: ${JSON.stringify(shiftTabPath)}`).toBeFocused();
  await expect(skip).toBeVisible();
  const focusGeometry = await page.evaluate(() => {
    const bounds = (selector) => {
      const rect = document.querySelector(selector).getBoundingClientRect();
      return { x: rect.x, y: rect.y, width: rect.width, height: rect.height, right: rect.right, bottom: rect.bottom };
    };
    const skip = bounds(".ax-skip-link");
    const timezone = bounds("#admin-time-preference");
    return {
      skip,
      timezone,
      intersects_timezone: skip.x < timezone.right && skip.right > timezone.x && skip.y < timezone.bottom && skip.bottom > timezone.y,
    };
  });
  const screenshot = await capture(page, evidenceDir, "mounted-invoice-320x900-light.png");
  await page.keyboard.press("Enter");
  await expect(page.locator("#main-content")).toBeFocused();
  const enterTarget = await page.evaluate(() => document.activeElement?.id ?? null);
  const mountedReceipt = {
    schema: "phase25713-mounted-layout-v1",
    stage: STAGE,
    generated_at: new Date().toISOString(),
    route: mountedRoute,
    lane: { name: "admin-test", nonce: NONCE, database: health.database, address: health.address, port, base_url: testInfo.project.use.baseURL },
    viewport: { width: 320, height: 900, theme: "light", zoom: 1, device_scale_factor: 1 },
    fixture: { customer_id: fixture.customer_id, invoice_id: fixture.invoice_id },
    source_sha256: sourceSha256,
    measurement,
    post_mount_focus: postMountFocus,
    first_keyboard_tab: firstTab,
    first_five_focusable: focusEvidence.first_five_focusable,
    skip_link_dom: focusEvidence.skip_link,
    shift_tab_path: shiftTabPath,
    focus_geometry: focusGeometry,
    enter_target: enterTarget,
    screenshot,
    limits: ["This receipt measures a mounted 320×900 browser viewport; embedded Storybook geometry is a separate unassessed criterion."],
  };
  const receiptPath = path.join(evidenceDir, `mounted-receipt-${NONCE}.json`);
  fs.writeFileSync(receiptPath, `${JSON.stringify(mountedReceipt, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.13 mounted layout receipt: ${path.relative(REPO_ROOT, receiptPath)}`);
  expect(firstTab.skip_link, "the first Tab follows the app's initial main-content focus").toBe(false);
  expect(shiftTabPath.some((element) => element.skip_link), "the skip link remains keyboard reachable through reverse traversal").toBe(true);
  expect(enterTarget).toBe("main-content");
  expect(focusGeometry.intersects_timezone, "the focused skip link must clear the timezone control").toBe(false);
});

test("@phase25713-layout-embedded measures the actual invoice workbench at a 1280px viewport", async ({ page, request }, testInfo) => {
  test.setTimeout(120_000);
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Admin port").not.toBe(42179);
  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  const health = await healthResponse.json();
  expect(health.nonce).toBe(NONCE);

  const evidenceDir = path.join(EVIDENCE_ROOT, `layout-embedded-${STAGE}-${NONCE}`);
  if (fs.existsSync(evidenceDir)) throw new Error(`Refusing to replace immutable evidence directory ${evidenceDir}`);
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(evidenceDir, { recursive: false });
  await reset(request);
  await seed(request, "admin-catalog-storybook");
  const sourcePaths = [
    "accrue_admin/e2e/admin-billing-detail-phase25713.spec.js",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/priv/static/accrue_admin.css",
    "accrue_admin/priv/static/storybook.css",
    "accrue_admin/storybook/_support/admin_catalog_story.ex",
    "storybook/pages/billing_records.story.exs",
  ];
  const sourceSha256 = Object.fromEntries(sourcePaths.map((file) => [
    file,
    sha256(fs.readFileSync(path.join(REPO_ROOT, file))),
  ]));
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
  const discoveredRoutes = await discoverStorybookStoryUrls(page, { rootPath: STORY_ROOT, loginPath: "/__e2e__/login" });
  const storyRoute = discoveredRoutes.find(
    (route) => new URL(route, page.url()).pathname.replace(/\/$/, "") === INVOICE_STORY_PATH
  );
  expect(storyRoute, "native Storybook exposes the Billing Records page").toBeTruthy();
  const selectedStoryRoute = await openCatalogPair(page, storyRoute, INVOICE_ENTRY, "default");
  const selectedStoryMarker = page.locator(
    `#psb-story-live [data-catalog-entry="${INVOICE_ENTRY}"][data-catalog-state="default"]`
  ).first();
  await expect(selectedStoryMarker).toBeVisible();
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
  const embeddedHost = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-shell-host").first();
  await expect(embeddedHost).toBeVisible();
  const measurements = [];
  const screenshots = [];

  for (const theme of ["light", "dark"]) {
    await setSettledThemeForScan(page, theme);
    for (const width of [320, 321]) {
      await embeddedHost.evaluate((host, measuredWidth) => {
        host.style.width = `${measuredWidth}px`;
        host.style.maxWidth = `${measuredWidth}px`;
      }, width);
      await page.evaluate(() => document.fonts.ready);
      measurements.push({ route: selectedStoryRoute, outer_viewport: page.viewportSize(), requested_host_width: width, ...(await measureShell(page, "#psb-story-live .psb-sandbox.accrue-admin .ax-shell-host")) });
      if (width === 320) {
        screenshots.push(await capture(page, evidenceDir, `storybook-invoice-host-320x900-${theme}.png`));
      }
    }
  }

  const receipt = {
    schema: "phase25713-embedded-layout-v1",
    stage: STAGE,
    generated_at: new Date().toISOString(),
    route: selectedStoryRoute,
    lane: { name: "admin-test", nonce: NONCE, database: health.database, address: health.address, port, base_url: testInfo.project.use.baseURL },
    browser_identity: { outer_viewport: { width: 1280, height: 900 }, device_scale_factor: 1, zoom: 1, host_widths: [320, 321], themes: ["light", "dark"] },
    source_sha256: sourceSha256,
    measurements,
    screenshots,
    status: "unassessed_until_fresh_route_verification",
    limits: ["Embedded content width is measured independently from the 1280px outer viewport.", "Local browser evidence does not establish operator comprehension, adopter fit, or live-provider outcomes."],
  };
  const receiptPath = path.join(evidenceDir, `embedded-receipt-${NONCE}.json`);
  fs.writeFileSync(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.13 embedded layout receipt: ${path.relative(REPO_ROOT, receiptPath)}`);
});

test("@phase25713-fresh rechecks current payment and invoice Storybook claims", async ({ page, request }, testInfo) => {
  test.setTimeout(120_000);
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Admin port").not.toBe(42179);

  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  const health = await healthResponse.json();
  expect(health.nonce).toBe(NONCE);

  const evidenceDir = path.join(EVIDENCE_ROOT, `fresh-${NONCE}`);
  if (fs.existsSync(evidenceDir)) throw new Error(`Refusing to replace immutable evidence directory ${evidenceDir}`);
  fs.mkdirSync(evidenceDir, { recursive: false });
  await reset(request);
  await seed(request, "admin-catalog-storybook");
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });

  const sourcePaths = [
    "accrue_admin/e2e/admin-billing-detail-phase25713.spec.js",
    "accrue_admin/e2e/phase200-storybook-helpers.js",
    "accrue_admin/lib/accrue_admin/live/charge_live.ex",
    "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
    "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
    "accrue_admin/storybook/_support/payment_page_scenarios.ex",
    "accrue_admin/storybook/_support/admin_catalog_story.ex",
    "storybook/pages/payment.story.exs",
    "storybook/pages/billing_records.story.exs",
    "storybook/flows/billing_records.story.exs",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/assets/css/storybook_shell_nav.css",
    "accrue_admin/assets/css/theme.css",
    "accrue_admin/priv/static/accrue_admin.css",
    "accrue_admin/priv/static/storybook.css",
    "accrue_admin/priv/static/storybook.js",
  ];
  const sourceSha256 = Object.fromEntries(sourcePaths.map((file) => [
    file,
    sha256(fs.readFileSync(path.join(REPO_ROOT, file))),
  ]));
  const observations = [];
  const screenshots = [];
  const servedAssets = [];
  const hostSelector = "#psb-story-live .psb-sandbox.accrue-admin .ax-shell-host";
  const appPageSelector = `${hostSelector} .ax-page`;
  const paymentRoute = (state) => `${STORY_ROOT}/pages/payment?tab=${state}`;

  async function visitStory(route, { embeddedWidth = 320, expectConnected = true } = {}) {
    await page.goto(route);
    if (expectConnected) await waitForStorybook(page);
    const shellProfiles = await page.locator("#accrue-admin-shell").evaluateAll((shells) => shells.map((shell) => shell.getAttribute("data-admin-profile")));
    expect(shellProfiles.length, `${route}: at least one rendered Accrue shell`).toBeGreaterThan(0);
    expect(shellProfiles.every((profile) => profile === "accrue"), `${route}: every embedded shell uses the Accrue profile`).toBe(true);
    if (expectConnected) {
      await setSettledThemeForScan(page, "light");
      const host = page.locator(hostSelector).first();
      await expect(host).toBeVisible();
      if (embeddedWidth) {
        await host.evaluate((element, width) => {
          element.style.width = `${width}px`;
          element.style.maxWidth = `${width}px`;
        }, embeddedWidth);
      }
      await page.evaluate(() => document.fonts.ready);
      const geometry = await measureShell(page, hostSelector);
      observations.push({
        route,
        status: "connected",
        surface: "storybook-embedded-preview",
        outer_viewport: page.viewportSize(),
        requested_host_width: embeddedWidth,
        geometry,
        profile: shellProfiles[0],
        theme: await page.locator("#accrue-admin-shell").first().getAttribute("data-theme"),
        effective_theme: "light",
        zoom: await page.evaluate(() => devicePixelRatio),
      });
      await expect(page.locator(appPageSelector).first()).toBeVisible();
    }
  }

  async function captureRegion(name, selector, route, { offset = 0 } = {}) {
    const target = page.locator(selector).first();
    await expect(target, `${route}: visible evidence region ${selector}`).toBeVisible();
    await target.scrollIntoViewIfNeeded();
    await target.evaluate((element, requestedOffset) => {
      const originalMargin = element.style.scrollMarginTop;
      element.style.scrollMarginTop = "9rem";
      element.scrollIntoView({ block: "start", behavior: "instant" });
      element.style.scrollMarginTop = originalMargin;
      if (requestedOffset > 0) {
        for (let ancestor = element.parentElement; ancestor; ancestor = ancestor.parentElement) {
          const style = getComputedStyle(ancestor);
          if (ancestor.scrollHeight > ancestor.clientHeight + 1 && /auto|scroll/.test(style.overflowY)) {
            ancestor.scrollTop += requestedOffset;
            break;
          }
        }
      }
    }, offset);
    await page.evaluate(() => new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve))));
    const geometry = await target.evaluate((element) => {
      const bounds = element.getBoundingClientRect();
      const host = element.closest(".ax-shell-host");
      const sticky = document.querySelector("#psb-story-live .ax-topbar");
      const stickyBottom = sticky ? sticky.getBoundingClientRect().bottom : 0;
      const viewport = { width: innerWidth, height: innerHeight };
      const clip = {
        x: Math.max(0, bounds.left),
        y: Math.max(0, stickyBottom + 8, bounds.top),
        right: Math.min(viewport.width, bounds.right),
        bottom: Math.min(viewport.height, bounds.bottom),
      };
      clip.width = Math.max(0, clip.right - clip.x);
      clip.height = Math.max(0, clip.bottom - clip.y);
      const scrollContainers = [];
      for (let ancestor = element.parentElement; ancestor && ancestor !== document.body; ancestor = ancestor.parentElement) {
        const style = getComputedStyle(ancestor);
        const scrollable = ancestor.scrollHeight > ancestor.clientHeight + 1 && /auto|scroll/.test(style.overflowY);
        if (scrollable) {
          scrollContainers.push({
            selector: ancestor.id ? `#${ancestor.id}` : ancestor.className?.toString().split(" ").filter(Boolean).map((name) => `.${name}`).join("") || ancestor.tagName.toLowerCase(),
            scroll_top: Math.round(ancestor.scrollTop * 100) / 100,
            client_height: ancestor.clientHeight,
            scroll_height: ancestor.scrollHeight,
          });
        }
      }
      return {
        selector: element.tagName.toLowerCase() + (element.id ? `#${element.id}` : ""),
        rect: {
          x: Math.round(bounds.x * 100) / 100,
          y: Math.round(bounds.y * 100) / 100,
          width: Math.round(bounds.width * 100) / 100,
          height: Math.round(bounds.height * 100) / 100,
        },
        viewport,
        visible_rect: {
          x: Math.round(Math.max(0, bounds.left) * 100) / 100,
          y: Math.round(Math.max(0, bounds.top) * 100) / 100,
          width: Math.round((Math.min(viewport.width, bounds.right) - Math.max(0, bounds.left)) * 100) / 100,
          height: Math.round((Math.min(viewport.height, bounds.bottom) - Math.max(0, bounds.top)) * 100) / 100,
        },
        capture_rect: Object.fromEntries(Object.entries(clip).filter(([key]) => key !== "right" && key !== "bottom").map(([key, value]) => [key, Math.round(value * 100) / 100])),
        scroll: { x: scrollX, y: scrollY },
        scroll_containers: scrollContainers,
        sticky_topbar_bottom: Math.round(stickyBottom * 100) / 100,
        target_clearance: Math.round((clip.y - stickyBottom) * 100) / 100,
        container_width: host?.clientWidth ?? null,
      };
    });
    expect(
      geometry.target_clearance,
      `${route}: ${name} visible capture starts below the sticky bar: ${JSON.stringify(geometry)}`
    ).toBeGreaterThanOrEqual(8);
    expect(geometry.capture_rect.width, `${route}: ${name} has visible horizontal capture area`).toBeGreaterThan(0);
    expect(geometry.capture_rect.height, `${route}: ${name} has visible vertical capture area`).toBeGreaterThan(0);
    const imagePath = path.join(evidenceDir, `${name}.png`);
    const bytes = await page.screenshot({ path: imagePath, clip: geometry.capture_rect, animations: "disabled" });
    const image = { path: path.relative(REPO_ROOT, imagePath), sha256: sha256(bytes), bytes: bytes.length };
    screenshots.push({ name, route, geometry, image });
    return image;
  }

  const firstPaymentRoute = paymentRoute("result_confirmed");
  await login(page, firstPaymentRoute);
  await waitForStorybook(page);
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
  await setSettledThemeForScan(page, "light");
  const assetRefs = await page.evaluate(() => {
    const stylesheets = [...document.querySelectorAll('link[rel="stylesheet"][href]')].map((link) => link.href);
    const scripts = [...document.querySelectorAll("script[src]")].map((script) => script.src);
    const resources = performance.getEntriesByType("resource").map((entry) => entry.name);
    return {
      css: stylesheets.find((url) => url.includes("/dev/storybook/assets/storybook-css-")) ||
        resources.find((url) => url.includes("/dev/storybook/assets/storybook-css-")),
      js: scripts.find((url) => url.includes("/dev/storybook/assets/storybook-js-")) ||
        resources.find((url) => url.includes("/dev/storybook/assets/storybook-js-")),
    };
  });
  for (const [kind, url] of Object.entries(assetRefs)) {
    expect(url, `${firstPaymentRoute}: Storybook ${kind} asset is referenced`).toBeTruthy();
    const response = await request.get(url);
    expect(response.ok(), `${kind}: Storybook asset returns successfully`).toBeTruthy();
    const bytes = await response.body();
    expect(bytes.length, `${kind}: Storybook asset body is nonempty`).toBeGreaterThan(0);
    expect(response.headers()["content-type"], `${kind}: Storybook asset content type`).toContain(kind === "css" ? "text/css" : "javascript");
    servedAssets.push({
      kind,
      url,
      status: response.status(),
      content_type: response.headers()["content-type"],
      sha256: sha256(bytes),
      bytes: bytes.length,
    });
  }
  const paymentHost = page.locator(hostSelector).first();
  await expect(paymentHost).toBeVisible();
  await paymentHost.evaluate((element) => {
    element.style.width = "320px";
    element.style.maxWidth = "320px";
  });
  await expect(page.locator('[data-role="refund-outcome"]')).toBeVisible();
  await expect(page.locator('[data-role="refund-outcome"]')).toHaveAttribute("data-status", "succeeded");
  await expect(page.locator('[data-role="refund-outcome"]').getByRole("heading")).toHaveText("Refund result");
  await expect(page.locator(".ax-page")).toContainText("re_3Q5vN2pK8xM4rL7aY9tB6cD");
  await captureRegion("payment-result-confirmed", '[data-role="refund-outcome"]', firstPaymentRoute);
  await page.locator('[data-role="refund-outcome"] summary').click();
  await captureRegion("payment-result-confirmed-details", '[data-role="refund-outcome"] details', firstPaymentRoute);
  await page.locator('[data-role="refund-outcome"] a[href="#charge-activity-content"]').click();
  const activityAnchor = await page.evaluate(() => {
    const target = document.querySelector("#charge-activity-content").getBoundingClientRect();
    const sticky = document.querySelector("#psb-story-live .ax-topbar")?.getBoundingClientRect();
    return {
      target_top: Math.round(target.top * 100) / 100,
      sticky_bottom: sticky ? Math.round(sticky.bottom * 100) / 100 : 0,
    };
  });
  expect(
    activityAnchor.target_top,
    `payment Activity heading should clear sticky top bar: ${JSON.stringify(activityAnchor)}`
  ).toBeGreaterThanOrEqual(activityAnchor.sticky_bottom + 8);
  observations.push({ route: firstPaymentRoute, claim: "payment Activity anchor clears sticky top bar", ...activityAnchor });
  await captureRegion("payment-result-activity-anchor", "#charge-activity", firstPaymentRoute);
  observations.push({
    route: firstPaymentRoute,
    status: "connected",
    claim: "confirmed refund is separate from charge state",
    state: "result_confirmed",
    profile: "accrue",
    theme: await page.locator("#accrue-admin-shell").getAttribute("data-theme"),
    effective_theme: "light",
    outer_viewport: page.viewportSize(),
    geometry: await measureShell(page, hostSelector),
  });

  const missingRoute = paymentRoute("missing_evidence");
  await visitStory(missingRoute);
  const activity = page.locator("#charge-activity");
  const rawJson = page.locator("[data-ax-lazy-json]");
  await expect(activity.getByRole("heading", { name: "Payment activity" })).toBeVisible();
  await page.locator('[data-role="payment-diagnostics"] > summary').click();
  await expect(rawJson.getByRole("heading", { name: "Payment data (JSON)" })).toBeVisible();
  expect(await activity.getAttribute("phx-click")).toBeNull();
  expect(await rawJson.getAttribute("phx-click")).toBeNull();
  await expect(activity).toContainText("No activity has been recorded for this payment.");
  await captureRegion("payment-missing-evidence-activity", "#charge-activity", missingRoute);
  await expect(rawJson).toContainText("No provider payload is on file for this payment.");
  await captureRegion("payment-missing-evidence-raw-json", "[data-ax-lazy-json]", missingRoute);

  const zeroRoute = paymentRoute("zero_refundable");
  await visitStory(zeroRoute);
  await expect(page.locator("[data-role='refund-unavailable']")).toContainText("No refundable balance");
  await expect(page.locator("#charge-refund-drawer")).toHaveCount(0);
  await expect(page.locator("[data-role='storybook-static-refund-action']")).toHaveCount(0);
  await captureRegion("payment-zero-refundable", "[data-role='refund-unavailable']", zeroRoute);

  const fullRoute = paymentRoute("fully_refunded");
  await visitStory(fullRoute);
  await expect(page.locator("[data-role='refund-unavailable']")).toBeVisible();
  await expect(page.locator(".ax-page")).toContainText("re_3Q2mV8nP4xK6rL9aY5tB7cD");
  await expect(page.locator("#charge-refund-drawer")).toHaveCount(0);

  const reviewRoute = paymentRoute("review_refund");
  await visitStory(reviewRoute);
  await expect(page.locator("[data-role='storybook-static-refund-review']")).toBeVisible();
  await expect(page.locator("#charge-refund-drawer")).toHaveCount(0);

  const stepUpRoute = paymentRoute("awaiting_step_up");
  await visitStory(stepUpRoute);
  await expect(page.locator("[data-role='storybook-static-step-up']")).toContainText("Verify your identity");
  await expect(page.locator("[data-role='confirm-refund']")).toHaveCount(0);
  await captureRegion("payment-awaiting-step-up", "[data-role='storybook-static-step-up']", stepUpRoute);

  const dispatchRoute = paymentRoute("dispatching");
  await visitStory(dispatchRoute);
  await expect(page.locator("[data-role='storybook-static-refund-review']")).toBeVisible();
  await expect(page.locator("[data-role='storybook-static-refund-review']")).toContainText("$0.01");

  const questionedRoute = paymentRoute("questioned_payment");
  await visitStory(questionedRoute);
  await expect(page.locator("#charge-provider-id")).toHaveText("ch_T5nR8kM2pV6qL9");
  await expect(page.locator(".ax-page")).toContainText("Riverside Dental");

  const longPaymentRoute = paymentRoute("long_content");
  await visitStory(longPaymentRoute, { embeddedWidth: 321 });
  await expect(page.locator(".ax-page")).toContainText("Sainte-Claire Regional Dental and Maxillofacial Surgery Associates");
  await expect(page.locator("#charge-provider-id")).toHaveText("ch_T5nR8kM2pV6qL9");

  const flowRoute = `${STORY_ROOT}/flows/billing_records?tab=payment_journey`;
  await visitStory(flowRoute, { embeddedWidth: null });
  await expect(page.locator('[data-flow-entry="flow.payment-investigation"]')).toBeVisible();
  await expect(page.locator('[data-flow-entry="flow.payment-investigation"]')).toContainText("Back to Riverside Dental’s payments");
  const returnLink = page.locator('[data-flow-entry="flow.payment-investigation"] [data-catalog-return="screen.payment.collection"]');
  const paymentReturn = await returnLink.getAttribute("href");
  const paymentReturnUrl = new URL(paymentReturn, page.url());
  expect(paymentReturnUrl.pathname).toBe(`${STORY_ROOT}/pages/billing_records`);
  expect(paymentReturnUrl.searchParams.get("tab")).toBe("payment_collection_default");
  await returnLink.click();
  await waitForStorybook(page);
  await expect(page).toHaveURL(/\/pages\/billing_records\?tab=payment_collection_default/);
  await expect(page.locator('#psb-story-live [data-catalog-entry="screen.payment.collection"][data-catalog-state="default"]')).toBeVisible();
  observations.push({ route: flowRoute, status: "connected", claim: "same-scope workbench return", return_href: paymentReturn, returned_url: page.url() });

  // One fresh invoice route attempt; if the workbench does not connect, preserve the exact failure and do not retry the route.
  const invoiceRoute = `${INVOICE_STORY_PATH}?tab=invoice_detail_default`;
  await page.goto(invoiceRoute);
  let invoiceStatus = "connected";
  let invoiceConnectionError = null;
  try {
    await waitForStorybook(page);
  } catch (error) {
    invoiceStatus = "unassessed_not_connected";
    invoiceConnectionError = error.message;
  }

  if (invoiceStatus === "connected") {
    await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
    await setSettledThemeForScan(page, "light");
    const invoiceHost = page.locator(hostSelector).first();
    await expect(invoiceHost).toBeVisible();
    await invoiceHost.evaluate((element) => {
      element.style.width = "320px";
      element.style.maxWidth = "320px";
    });
    const invoiceMeasurements = [];
    const catalogStates = [
      { entry: INVOICE_ENTRY, state: "default", tab: "invoice_detail_default" },
      { entry: "screen.payment.detail", state: "questioned_payment", tab: "payment_detail_questioned_payment" },
      { entry: "screen.payment.detail", state: "braintree_capability", tab: "payment_detail_braintree_capability" },
      { entry: "screen.payment.detail", state: "long_content", tab: "payment_detail_long_content" },
      ...["action_review", "boundary", "success", "missing_evidence", "long_content", "step_up", "tax_failure"].map((state) => ({
        entry: INVOICE_ENTRY,
        state,
        tab: `invoice_detail_${state}`,
      })),
    ];
    for (const { entry, state, tab } of catalogStates) {
      const route = `${INVOICE_STORY_PATH}?tab=${tab}`;
      if (tab !== "invoice_detail_default") {
        await page.goto(route);
        await waitForStorybook(page);
        await setSettledThemeForScan(page, "light");
        const host = page.locator(hostSelector).first();
        await host.evaluate((element) => {
          element.style.width = "320px";
          element.style.maxWidth = "320px";
        });
      }
      const marker = page.locator(`#psb-story-live [data-catalog-entry="${entry}"][data-catalog-state="${state}"]`).first();
      await expect(marker).toBeVisible();
      const invoicePage = page.locator(appPageSelector).first();
      if (entry === "screen.payment.detail" && state === "questioned_payment") {
        await expect(invoicePage.locator("#charge-provider-id")).toHaveText("ch_T5nR8kM2pV6qL9");
      } else if (entry === "screen.payment.detail" && state === "braintree_capability") {
        await expect(invoicePage).toContainText("Braintree");
        await expect(invoicePage.locator("[data-role='stored-provider-evidence']")).toHaveCount(0);
      } else if (entry === "screen.payment.detail" && state === "long_content") {
        await expect(invoicePage).toContainText("顧客🧾");
      } else if (state === "action_review") {
        const review = invoicePage.locator("[data-role='storybook-static-action-review']");
        await expect(review).toBeVisible();
        await expect(review).toContainText("cannot confirm or cancel");
        await expect(review.locator("button, [phx-click], [phx-submit], [phx-change]")).toHaveCount(0);
        await expect(invoicePage.locator("#invoice-action-drawer")).toHaveCount(0);
        await captureRegion("invoice-static-action-review", "[data-role='storybook-static-action-review']", route);
        await captureRegion("invoice-static-action-review-lower", "[data-role='storybook-static-action-review']", route, { offset: 440 });
      } else if (state === "success") {
        await expect(invoicePage).toContainText("INV-2026-0042");
        await expect(invoicePage).toContainText("Amount paid");
        await expect(invoicePage).toContainText("Nov 24, 2026");
        await expect(invoicePage.locator(".ax-summary-list")).toContainText("$125.00");
        await expect(invoicePage.locator(".ax-summary-list")).toContainText("$0.00");
        await captureRegion("invoice-success-summary", `${appPageSelector} .ax-summary-card`, route);
        await captureRegion("invoice-success-reconciliation", `${appPageSelector} .ax-summary-list`, route);
        await captureRegion("invoice-success-reconciliation-lower", `${appPageSelector} .ax-summary-list`, route, { offset: 440 });
        const lineItems = invoicePage.locator('[data-ax-drill-section="line-items"]');
        await expect(lineItems).toContainText("Practice scheduling subscription");
        await captureRegion("invoice-success-line-items", '[data-ax-drill-section="line-items"]', route);
      } else if (state === "boundary") {
        await expect(invoicePage).toContainText("Original amount due");
        await expect(invoicePage.locator(".ax-summary-list")).toContainText("$0.01");
        await captureRegion("invoice-one-minor-boundary", `${appPageSelector} .ax-summary-list`, route);
        await captureRegion("invoice-one-minor-boundary-lower", `${appPageSelector} .ax-summary-list`, route, { offset: 440 });
      } else if (state === "missing_evidence") {
        await expect(invoicePage).toContainText("Due date unavailable");
      } else if (state === "long_content") {
        await expect(invoicePage).toContainText("Riverside Dental and Maxillofacial Surgery Associates");
      } else if (state === "tax_failure") {
        const taxPanel = page.locator("[data-role='tax-risk-panel']");
        await expect(taxPanel).toBeVisible();
        await captureRegion("invoice-tax-failure", "[data-role='tax-risk-panel']", route);
        const taxDocuments = invoicePage.locator("details[data-ax-drill-section='tax-documents']");
        await taxDocuments.locator("summary").click();
        const documentLinks = taxDocuments.locator("[data-role='invoice-document-links']");
        await expect(documentLinks.locator("[data-role='storybook-static-document-limit']")).toContainText("does not generate invoice PDFs");
        await expect(documentLinks.locator("button, [phx-click], [phx-submit]")).toHaveCount(0);
        await captureRegion("invoice-static-tax-document-boundary", "[data-role='invoice-document-links']", route);
      } else if (state === "step_up") {
        const stepUp = invoicePage.locator("[data-role='storybook-static-step-up']");
        await expect(stepUp).toBeVisible();
        await expect(stepUp).toContainText("only available on a mounted invoice");
        await expect(stepUp.locator("button, form, [phx-click], [phx-submit], [phx-change]")).toHaveCount(0);
        await expect(invoicePage.locator("#accrue-admin-step-up-dialog")).toHaveCount(0);
        await captureRegion("invoice-static-step-up", "[data-role='storybook-static-step-up']", route);
      }
      if (state === "success") {
        const activityDetails = page.locator("#invoice-activity");
        const rawInvoice = page.locator("#invoice-raw-json");
        expect(await activityDetails.getAttribute("phx-click")).toBeNull();
        expect(await rawInvoice.getAttribute("phx-click")).toBeNull();
        await activityDetails.locator("summary").click();
        await rawInvoice.locator("summary").click();
        await expect(activityDetails).toContainText("Invoice activity has not loaded.");
        await expect(rawInvoice).toContainText("Invoice data recorded in Accrue.");
        await captureRegion("invoice-success-activity", "#invoice-activity", route);
        await page.evaluate(() => {
          window.location.hash = "#invoice-raw-json";
        });
        const invoiceRawAnchor = await page.evaluate(() => {
          const target = document.querySelector("#invoice-raw-json").getBoundingClientRect();
          const sticky = document.querySelector("#psb-story-live .ax-topbar")?.getBoundingClientRect();
          return {
            target_top: Math.round(target.top * 100) / 100,
            sticky_bottom: sticky ? Math.round(sticky.bottom * 100) / 100 : 0,
          };
        });
        expect(
          invoiceRawAnchor.target_top,
          `invoice Raw JSON heading should clear sticky top bar: ${JSON.stringify(invoiceRawAnchor)}`
        ).toBeGreaterThanOrEqual(invoiceRawAnchor.sticky_bottom + 8);
        observations.push({ route, claim: "invoice Raw JSON anchor clears sticky top bar", ...invoiceRawAnchor });
        await captureRegion("invoice-success-raw-json", "#invoice-raw-json", route);
        await captureRegion("invoice-success-raw-json-lower", "#invoice-raw-json", route, { offset: 440 });
      }
      invoiceMeasurements.push({ route, state, entry, marker: `${entry}/${state}`, viewport: page.viewportSize(), host: await measureShell(page, hostSelector) });
    }
    observations.push({ route: invoiceRoute, status: "connected", states: invoiceMeasurements });
  } else {
    observations.push({
      route: invoiceRoute,
      status: invoiceStatus,
      connected_root: await page.locator("[data-phx-main].phx-connected").count().catch(() => 0),
      title: await page.title().catch(() => null),
      visible_text: await page.locator("body").innerText().catch(() => ""),
      error: invoiceConnectionError,
      limit: "One exact fresh invoice-route attempt did not connect; invoice embedded geometry remains unassessed and was not retried.",
    });
    const failureImagePath = path.join(evidenceDir, "invoice-route-unconnected.png");
    const failureBytes = await page.screenshot({ path: failureImagePath, animations: "disabled" });
    screenshots.push({
      name: "invoice-route-unconnected",
      route: invoiceRoute,
      geometry: { viewport: page.viewportSize(), scroll: await page.evaluate(() => ({ x: scrollX, y: scrollY })) },
      image: { path: path.relative(REPO_ROOT, failureImagePath), sha256: sha256(failureBytes), bytes: failureBytes.length },
    });
  }

  const receipt = {
    schema: "phase25713-fresh-billing-v1",
    generated_at: new Date().toISOString(),
    source_revision: require("node:child_process").execFileSync("git", ["rev-parse", "HEAD"], { cwd: REPO_ROOT, encoding: "utf8" }).trim(),
    source_sha256: sourceSha256,
    lane: {
      name: "admin-test",
      nonce: NONCE,
      database: health.database,
      address: health.address,
      port,
      base_url: testInfo.project.use.baseURL,
    },
    browser_identity: {
      brand_profile: "accrue",
      outer_viewport_css_px: { width: 1280, height: 900 },
      embedded_payment_widths_css_px: [320, 321],
      device_scale_factor: 1,
      zoom: 1,
      theme: "effective Light",
    },
    observations,
    served_assets: servedAssets,
    screenshots,
    limits: [
      "Static Storybook evidence does not establish mounted authorization, persistence, or live-provider outcomes.",
      "Operator comprehension and adopter fit remain unmeasured.",
      ...(invoiceStatus === "connected" ? [] : ["Invoice embedded layout remains unassessed after one exact fresh-route attempt."]),
    ],
  };
  const receiptPath = path.join(evidenceDir, `fresh-receipt-${NONCE}.json`);
  fs.writeFileSync(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.13 fresh billing receipt: ${path.relative(REPO_ROOT, receiptPath)}`);
});

test("@phase25713-step-up-current refreshes the changed static invoice challenge", async ({ page, request }, testInfo) => {
  test.setTimeout(60_000);
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Admin port").not.toBe(42179);

  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  const health = await healthResponse.json();
  expect(health.nonce).toBe(NONCE);

  const evidenceDir = path.join(EVIDENCE_ROOT, `fresh-step-up-${NONCE}`);
  if (fs.existsSync(evidenceDir)) throw new Error(`Refusing to replace immutable evidence directory ${evidenceDir}`);
  await reset(request);
  await seed(request, "admin-catalog-storybook");
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });

  const route = `${INVOICE_STORY_PATH}?tab=invoice_detail_step_up`;
  await login(page, route);
  await waitForStorybook(page);
  await expect(page.locator("#accrue-admin-shell")).toHaveAttribute("data-admin-profile", "accrue");
  await setSettledThemeForScan(page, "light");
  const host = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-shell-host").first();
  await expect(host).toBeVisible();
  await host.evaluate((element) => {
    element.style.width = "320px";
    element.style.maxWidth = "320px";
  });
  await page.evaluate(() => document.fonts.ready);

  const marker = page.locator('#psb-story-live [data-catalog-entry="screen.invoice.detail"][data-catalog-state="step_up"]');
  await expect(marker).toBeVisible();
  const staticStepUp = page.locator("#psb-story-live .psb-sandbox.accrue-admin .ax-page [data-role='storybook-static-step-up']").first();
  await expect(staticStepUp).toBeVisible();
  await expect(staticStepUp.locator("[data-role='step-up-challenge-message']")).toHaveText("Verify void invoice 1974e493-7d34-4c90-b8f7-96bb4eeac1fe");
  await expect(staticStepUp).toContainText("only available on a mounted invoice");
  await expect(staticStepUp.locator("button, form, [phx-click], [phx-submit], [phx-change]")).toHaveCount(0);

  await staticStepUp.scrollIntoViewIfNeeded();
  const geometry = await staticStepUp.evaluate((element) => {
    const round = (value) => Math.round(value * 100) / 100;
    const bounds = element.getBoundingClientRect();
    const sticky = document.querySelector("#psb-story-live .ax-topbar");
    const stickyBottom = sticky ? sticky.getBoundingClientRect().bottom : 0;
    const viewport = { width: innerWidth, height: innerHeight };
    const clip = {
      x: Math.max(0, bounds.left),
      y: Math.max(0, stickyBottom + 8, bounds.top),
      right: Math.min(viewport.width, bounds.right),
      bottom: Math.min(viewport.height, bounds.bottom),
    };
    clip.width = Math.max(0, clip.right - clip.x);
    clip.height = Math.max(0, clip.bottom - clip.y);
    const scrollContainers = [];
    for (let ancestor = element.parentElement; ancestor && ancestor !== document.body; ancestor = ancestor.parentElement) {
      const style = getComputedStyle(ancestor);
      if (ancestor.scrollHeight > ancestor.clientHeight + 1 && /auto|scroll/.test(style.overflowY)) {
        scrollContainers.push({
          selector: ancestor.id ? `#${ancestor.id}` : ancestor.tagName.toLowerCase(),
          scroll_top: round(ancestor.scrollTop),
          client_height: ancestor.clientHeight,
          scroll_height: ancestor.scrollHeight,
        });
      }
    }
    return {
      selector: element.tagName.toLowerCase() + (element.id ? `#${element.id}` : ""),
      rect: { x: round(bounds.x), y: round(bounds.y), width: round(bounds.width), height: round(bounds.height) },
      viewport,
      visible_rect: {
        x: round(Math.max(0, bounds.left)),
        y: round(Math.max(0, bounds.top)),
        width: round(Math.max(0, Math.min(viewport.width, bounds.right) - Math.max(0, bounds.left))),
        height: round(Math.max(0, Math.min(viewport.height, bounds.bottom) - Math.max(0, bounds.top))),
      },
      capture_rect: { x: round(clip.x), y: round(clip.y), width: round(clip.width), height: round(clip.height) },
      scroll: { x: scrollX, y: scrollY },
      scroll_containers: scrollContainers,
      sticky_topbar_bottom: round(stickyBottom),
      target_clearance: round(clip.y - stickyBottom),
      container_width: element.closest(".ax-shell-host")?.clientWidth ?? null,
    };
  });
  expect(geometry.target_clearance).toBeGreaterThanOrEqual(8);
  expect(geometry.capture_rect.width).toBeGreaterThan(0);
  expect(geometry.capture_rect.height).toBeGreaterThan(0);

  const sourcePaths = [
    "accrue_admin/e2e/admin-billing-detail-phase25713.spec.js",
    "accrue_admin/e2e/phase200-storybook-helpers.js",
    "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
    "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
    "accrue_admin/storybook/_support/admin_catalog_story.ex",
    "storybook/pages/billing_records.story.exs",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/assets/css/theme.css",
    "accrue_admin/assets/css/storybook_shell_nav.css",
    "accrue_admin/priv/static/accrue_admin.css",
    "accrue_admin/priv/static/storybook.css",
    "accrue_admin/priv/static/storybook.js",
  ];
  const sourceSha256 = Object.fromEntries(sourcePaths.map((file) => [
    file,
    sha256(fs.readFileSync(path.join(REPO_ROOT, file))),
  ]));
  const assetRefs = await page.evaluate(() => {
    const stylesheets = [...document.querySelectorAll('link[rel="stylesheet"][href]')].map((link) => link.href);
    const scripts = [...document.querySelectorAll("script[src]")].map((script) => script.src);
    const resources = performance.getEntriesByType("resource").map((entry) => entry.name);
    return {
      css: stylesheets.find((url) => url.includes("/dev/storybook/assets/storybook-css-")) ||
        resources.find((url) => url.includes("/dev/storybook/assets/storybook-css-")),
      js: scripts.find((url) => url.includes("/dev/storybook/assets/storybook-js-")) ||
        resources.find((url) => url.includes("/dev/storybook/assets/storybook-js-")),
    };
  });
  const servedAssets = [];
  for (const [kind, url] of Object.entries(assetRefs)) {
    expect(url, `Storybook ${kind} asset is referenced`).toBeTruthy();
    const response = await request.get(url);
    expect(response.ok(), `${kind}: Storybook asset returns successfully`).toBeTruthy();
    const bytes = await response.body();
    servedAssets.push({
      kind,
      url,
      status: response.status(),
      content_type: response.headers()["content-type"],
      sha256: sha256(bytes),
      bytes: bytes.length,
    });
  }
  const assetByKind = new Map(servedAssets.map((asset) => [asset.kind, asset]));
  for (const [kind, sourcePath] of [["css", "accrue_admin/priv/static/storybook.css"], ["js", "accrue_admin/priv/static/storybook.js"]]) {
    expect(assetByKind.get(kind).sha256, `${kind}: served asset matches the current checked-in bundle`).toBe(sourceSha256[sourcePath]);
  }

  const screenshotName = "invoice-static-step-up-current";
  fs.mkdirSync(evidenceDir, { recursive: false });
  const imagePath = path.join(evidenceDir, `${screenshotName}.png`);
  const imageBytes = await page.screenshot({ path: imagePath, clip: geometry.capture_rect, animations: "disabled" });
  const screenshot = {
    name: screenshotName,
    route,
    geometry,
    image: { path: path.relative(REPO_ROOT, imagePath), sha256: sha256(imageBytes), bytes: imageBytes.length },
  };
  const viewport = page.viewportSize();
  const shellGeometry = await measureShell(page, "#psb-story-live .psb-sandbox.accrue-admin .ax-shell-host");
  const observation = {
    route,
    status: "connected",
    surface: "storybook-embedded-preview",
    outer_viewport: viewport,
    requested_host_width: 320,
    geometry: shellGeometry,
    profile: "accrue",
    theme: await page.locator("#accrue-admin-shell").first().getAttribute("data-theme"),
    effective_theme: "light",
    zoom: await page.evaluate(() => devicePixelRatio),
    states: [{
      entry: "screen.invoice.detail",
      state: "step_up",
      route,
      viewport,
      host: { host_client_width: shellGeometry.host_client_width },
      marker: "screen.invoice.detail/step_up",
    }],
  };
  const receipt = {
    schema: "phase25713-fresh-state-delta-v1",
    generated_at: new Date().toISOString(),
    source_revision: require("node:child_process").execFileSync("git", ["rev-parse", "HEAD"], { cwd: REPO_ROOT, encoding: "utf8" }).trim(),
    source_sha256: sourceSha256,
    lane: {
      name: "admin-test",
      nonce: NONCE,
      database: health.database,
      address: health.address,
      port,
      base_url: testInfo.project.use.baseURL,
    },
    browser_identity: {
      brand_profile: "accrue",
      outer_viewport_css_px: viewport,
      embedded_host_width_css_px: 320,
      device_scale_factor: 1,
      zoom: 1,
      theme: "effective Light",
    },
    observations: [observation],
    served_assets: servedAssets,
    screenshots: [screenshot],
    limits: [
      "This targeted state refresh supersedes only the earlier static invoice step-up capture.",
      "Static Storybook evidence does not establish mounted authorization, persistence, or live-provider outcomes.",
      "Operator comprehension and adopter fit remain unmeasured.",
    ],
  };
  const receiptPath = path.join(evidenceDir, `fresh-receipt-${NONCE}.json`);
  fs.writeFileSync(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, { flag: "wx" });
  console.log(`Phase 257.13 current invoice step-up receipt: ${path.relative(REPO_ROOT, receiptPath)}`);
});
