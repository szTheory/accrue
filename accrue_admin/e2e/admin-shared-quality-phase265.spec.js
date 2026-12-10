const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");

const { test, expect } = require("@playwright/test");
const { reset, seed } = require("./support/admin-visual-helpers.js");
const { setSettledThemeForScan } = require("./phase200-storybook-helpers.js");

const REPO_ROOT = path.resolve(__dirname, "../..");
const PHASE_DIR = ".planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint";
const EVIDENCE_ROOT = path.join(REPO_ROOT, PHASE_DIR, "evidence");
const STORY_ROUTE = "/billing/dev/storybook/flows/billing_records?tab=invoice_journey";
const INVOICE_SEARCH_ROUTE = "/billing/dev/storybook/pages/billing_records?tab=invoice_collection_search";
const PAYMENT_STORY_ROUTE = "/billing/dev/storybook/flows/billing_records?tab=payment_journey";
const EVENT_FLOW_ROUTE = "/billing/dev/storybook/flows/audit_delivery?tab=event_investigation";
const ACTIVITY_FLOW_ROUTE = "/billing/dev/storybook/flows/activity_development?tab=activity_development_review";
const EVENT_STRESS_ROUTE = "/billing/dev/storybook/pages/audit_delivery?tab=event_detail_long_content";
const INVOICE_ID = "1974e493-7d34-4c90-b8f7-96bb4eeac1fe";
const INVOICE_NUMBER = "INV-2026-0042";
const INVOICE_PROCESSOR_ID = "in_Q8mL3pV7kR2nT6";
const NONCE = process.env.PHASE252_E2E_NONCE;
const STAGE = process.env.PHASE265_CAPTURE_STAGE || "after";
const VIEWPORTS = [
  { width: 1280, height: 900 },
  { width: 390, height: 844 },
];

test.use({ trace: "off" });

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

function sourceManifest() {
  const paths = [
    "accrue_admin/lib/accrue_admin/live/invoices_live.ex",
    "accrue_admin/lib/accrue_admin/scoped_path.ex",
    "accrue_admin/test/support/admin_catalog_test_fixtures.ex",
    "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
    "storybook/flows/billing_records.story.exs",
    "storybook/flows/audit_delivery.story.exs",
    "storybook/flows/activity_development.story.exs",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/assets/css/theme.css",
    path.relative(REPO_ROOT, __filename),
  ];

  return Object.fromEntries(
    paths.map((relativePath) => [
      relativePath,
      sha256(fs.readFileSync(path.join(REPO_ROOT, relativePath))),
    ]),
  );
}

function invoiceRowSelector(width) {
  return width <= 390
    ? `.ax-data-table-card[data-row-id="${INVOICE_ID}"]`
    : `tr[data-row-id="${INVOICE_ID}"]`;
}

async function captureEntry(page, directory, viewport) {
  await page.locator(invoiceRowSelector(viewport.width)).scrollIntoViewIfNeeded();
  const filename = `invoice-entry-${viewport.width}x${viewport.height}.png`;
  const file = path.join(directory, filename);
  if (fs.existsSync(file)) throw new Error(`Refusing to replace immutable Phase 265 capture: ${file}`);
  const bytes = await page.screenshot({ path: file, animations: "disabled" });
  const metadata = {
    path: path.relative(REPO_ROOT, file),
    sha256: sha256(bytes),
    bytes: bytes.length,
    route: STORY_ROUTE,
    scenario: "flow.invoice-investigation::journey / invoice-entry",
    region: invoiceRowSelector(viewport.width),
    viewport,
    theme: "light",
    zoom: await page.evaluate(() => Math.round(window.devicePixelRatio * 100)),
    stage: STAGE,
    sources: sourceManifest(),
  };
  console.log("Phase 265 immutable invoice capture: " + JSON.stringify(metadata));
  return metadata;
}

async function captureInvoiceAction(page, directory, viewport, invoiceAction) {
  await invoiceAction.evaluate((element) =>
    element.scrollIntoView({ block: "center", inline: "nearest", behavior: "instant" }),
  );
  await expect(invoiceAction).toBeVisible();
  const bounds = await invoiceAction.boundingBox();
  expect(bounds).not.toBeNull();
  expect(bounds.y).toBeGreaterThan(110);
  expect(bounds.y + bounds.height).toBeLessThan(viewport.height);

  const filename = `invoice-action-${viewport.width}x${viewport.height}.png`;
  const file = path.join(directory, filename);
  if (fs.existsSync(file)) throw new Error(`Refusing to replace immutable Phase 265 capture: ${file}`);
  const bytes = await page.screenshot({ path: file, animations: "disabled" });
  const metadata = {
    path: path.relative(REPO_ROOT, file),
    sha256: sha256(bytes),
    bytes: bytes.length,
    route: STORY_ROUTE,
    scenario: "flow.invoice-investigation::journey / invoice-entry",
    region: 'a[aria-label="View invoice INV-2026-0042"]',
    scroll_target: 'a[aria-label="View invoice INV-2026-0042"]',
    scroll_alignment: "center",
    target_bounds: bounds,
    viewport,
    theme: "light",
    zoom: await page.evaluate(() => Math.round(window.devicePixelRatio * 100)),
    stage: STAGE,
    sources: sourceManifest(),
  };
  console.log("Phase 265 retained invoice action capture: " + JSON.stringify(metadata));
  return metadata;
}

async function visibleInvoiceDetailLinks(entry, invoiceId) {
  return entry.locator("a[data-source-href]").evaluateAll((links, id) => {
    const target = `/billing/invoices/${id}`;
    return links
      .filter((link) => {
        const rect = link.getBoundingClientRect();
        const style = window.getComputedStyle(link);
        if (rect.width === 0 || rect.height === 0 || style.display === "none" || style.visibility === "hidden") {
          return false;
        }
        return new URL(link.getAttribute("data-source-href"), window.location.href).pathname === target;
      })
      .map((link) => ({
        name: link.getAttribute("aria-label") || link.innerText.trim(),
        href: link.getAttribute("href"),
        sourceHref: link.getAttribute("data-source-href"),
      }));
  }, invoiceId);
}

async function captureSharedRegion(page, directory, { route, scenario, name, locator, viewport }) {
  await locator.scrollIntoViewIfNeeded();
  const file = path.join(directory, `${name}-${viewport.width}x${viewport.height}-light.png`);
  if (fs.existsSync(file)) throw new Error(`Refusing to replace immutable Phase 265 capture: ${file}`);
  const bytes = await page.screenshot({ path: file, animations: "disabled" });
  const metadata = {
    path: path.relative(REPO_ROOT, file),
    sha256: sha256(bytes),
    bytes: bytes.length,
    route,
    scenario,
    region: await locator.evaluate((element) => {
      const classes = [...element.classList].join(".");
      return `${element.tagName.toLowerCase()}${classes ? `.${classes}` : ""}`;
    }),
    scroll_target: await locator.evaluate((element) => element.id || element.className),
    viewport,
    theme: "light",
    zoom: await page.evaluate(() => Math.round(window.devicePixelRatio * 100)),
    stage: STAGE,
    sources: sourceManifest(),
  };
  console.log("Phase 265 immutable shared-role capture: " + JSON.stringify(metadata));
  return metadata;
}

function cssRgbContrast({ foreground, background }) {
  const parse = (value) => {
    const srgb = value.match(/color\(srgb\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)/);
    const channels = srgb
      ? srgb.slice(1, 4).map((channel) => Number(channel) * 255)
      : value.match(/[\d.]+/g)?.slice(0, 3).map(Number);
    if (!channels || channels.length !== 3) return null;
    const linear = channels.map((channel) => {
      const normalized = channel / 255;
      return normalized <= 0.04045 ? normalized / 12.92 : ((normalized + 0.055) / 1.055) ** 2.4;
    });
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2];
  };
  const foregroundLuminance = parse(foreground);
  const backgroundLuminance = parse(background);
  if (foregroundLuminance === null || backgroundLuminance === null) return null;
  const lighter = Math.max(foregroundLuminance, backgroundLuminance);
  const darker = Math.min(foregroundLuminance, backgroundLuminance);
  return (lighter + 0.05) / (darker + 0.05);
}

test("@phase265-visual verifies shared roles across selected billing jobs and preserves useful captures", async ({
  page,
  request,
}) => {
  test.setTimeout(120_000);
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
  expect(health.lane).toBe("admin-test");
  await reset(request);
  await seed(request, "admin-catalog-storybook");

  const evidenceDirectory = path.join(EVIDENCE_ROOT, `shared-roles-${STAGE}-${NONCE}`);
  if (fs.existsSync(evidenceDirectory)) {
    throw new Error(`Refusing to replace immutable Phase 265 evidence directory ${evidenceDirectory}`);
  }
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(evidenceDirectory, { recursive: false });

  const selectedRoutes = [
    { name: "events", href: EVENT_FLOW_ROUTE, scenario: "flow.event-investigation::journey" },
    { name: "activity", href: ACTIVITY_FLOW_ROUTE, scenario: "flow.activity-development-review::journey" },
    { name: "invoice", href: STORY_ROUTE, scenario: "flow.invoice-investigation::journey" },
    { name: "payment", href: PAYMENT_STORY_ROUTE, scenario: "flow.payment-investigation::journey" },
  ];
  const observations = [];

  for (const route of selectedRoutes) {
    await page.goto(route.href);
    await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
      timeout: 15_000,
    });
    await expect(page.locator("#psb-story-live")).toBeVisible();
    await page.evaluate(() => document.fonts.ready);
    const profiles = await page.locator('[id^="accrue-admin-shell"]').evaluateAll((shells) =>
      shells.map((shell) => shell.getAttribute("data-admin-profile")),
    );
    expect(profiles.length, `${route.name} renders the product shell`).toBeGreaterThan(0);
    expect(profiles.every((profile) => profile === "accrue"), `${route.name} uses the Accrue profile`).toBe(true);

    for (const viewport of VIEWPORTS) {
      await page.setViewportSize(viewport);
      for (const theme of ["light", "dark"]) {
        await page.emulateMedia({ colorScheme: theme, reducedMotion: "reduce" });
        await setSettledThemeForScan(page, theme);
        await page.evaluate(() => document.fonts.ready);
        const activityDetails = page.locator("#activity-overview .ax-activity-record-details").first();
        if (route.name === "activity" && await activityDetails.count() && await activityDetails.getAttribute("open") === null) {
          await activityDetails.locator("summary").click();
        }
        const titleSelector = route.name === "events"
          ? "[data-flow-step='event-review'] .ax-display"
          : ".ax-display";
        const roleSample = await page.locator("#psb-story-live").evaluate((root, selectedTitleSelector) => {
          const styleOf = (selector) => {
            const element = [...root.querySelectorAll(selector)].find((candidate) => {
              const rect = candidate.getBoundingClientRect();
              const style = getComputedStyle(candidate);
              return rect.width > 0 && rect.height > 0 && style.display !== "none" && style.visibility !== "hidden";
            });
            if (!element) return null;
            const style = getComputedStyle(element);
            return {
              size: style.fontSize,
              weight: style.fontWeight,
              family: style.fontFamily,
              text: element.innerText.trim().slice(0, 140),
            };
          };
          const related = root.querySelector(".ax-related");
          const relatedStyle = related ? getComputedStyle(related) : null;
          const active = root.querySelector(".ax-sidebar-link-active");
          const activeStyle = active ? getComputedStyle(active) : null;
          return {
            title: styleOf(selectedTitleSelector),
            label: styleOf(".ax-label:not(.ax-dashboard-activity .ax-timeline-header .ax-label):not(.ax-timeline-record .ax-timeline-header .ax-label)"),
            eventTitle: styleOf(".ax-activity-event, .ax-dashboard-activity .ax-timeline-header .ax-label, .ax-timeline-record .ax-timeline-header .ax-label"),
            timelineMetadataLabel: styleOf(".ax-timeline-fact-label"),
            body: styleOf(".ax-body"),
            amount: styleOf(".ax-money"),
            related: relatedStyle
              ? {
                  gap: relatedStyle.rowGap,
                  title: styleOf(".ax-related-title"),
                }
              : null,
            selectedNavigation: activeStyle
              ? {
                  foreground: activeStyle.color,
                  background: activeStyle.backgroundColor,
                }
              : null,
            pageWidth: document.documentElement.scrollWidth,
            viewportWidth: window.innerWidth,
          };
        }, titleSelector);
        observations.push({ route: route.name, viewport, theme, roleSample });

        if (route.name === "events" && theme === "light") {
          const title = page.locator("#psb-story-live [data-flow-step='event-review'] .ax-display:visible").first();
          await expect(title, "Event detail includes its shared page-title role").toBeVisible();
          await captureSharedRegion(page, evidenceDirectory, {
            route: route.href,
            scenario: "flow.event-investigation::journey / Event detail",
            name: `event-title-${STAGE}`,
            locator: title,
            viewport,
          });
        }

        if (route.name === "activity" && theme === "light") {
          const timelineTitle = page.locator("#psb-story-live .ax-timeline-header :is(.ax-activity-event, .ax-label):visible").first();
          await expect(timelineTitle, "Recent activity shows the invoice event title").toBeVisible();
          await captureSharedRegion(page, evidenceDirectory, {
            route: route.href,
            scenario: "flow.activity-development-review::journey / Recent activity event title",
            name: `activity-timeline-title-${STAGE}`,
            locator: timelineTitle,
            viewport,
          });

          const metadataLabel = page.locator("#psb-story-live .ax-timeline-fact-label:visible").first();
          await expect(metadataLabel, "Recent activity shows its event metadata label").toBeVisible();
          await captureSharedRegion(page, evidenceDirectory, {
            route: route.href,
            scenario: "flow.activity-development-review::journey / Recent activity event metadata",
            name: `activity-metadata-label-${STAGE}`,
            locator: metadataLabel,
            viewport,
          });

          const related = page.locator("#psb-story-live .ax-related:visible").first();
          await expect(related, "Recent activity's invoice handoff renders RelatedResources").toBeVisible();
          await captureSharedRegion(page, evidenceDirectory, {
            route: route.href,
            scenario: "flow.activity-development-review::journey / invoice handoff",
            name: `activity-related-${STAGE}`,
            locator: related,
            viewport,
          });
        }
      }
    }
  }

  await page.goto(EVENT_STRESS_ROUTE);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.emulateMedia({ colorScheme: "dark", reducedMotion: "reduce" });
  await setSettledThemeForScan(page, "dark");
  await page.evaluate(() => document.fonts.ready);
  const stressText = await page.locator("#psb-story-live").innerText();
  expect(stressText).toContain("顧客🧾");
  expect(stressText).toContain("契約🧾");
  const unicodeCodePoints = ["顧客🧾", "契約🧾"].map((text) => ({
    text,
    codepoints: [...text].map((character) => `U+${character.codePointAt(0).toString(16).toUpperCase()}`),
  }));
  const cdp = await page.context().newCDPSession(page);
  await cdp.send("DOM.enable");
  await cdp.send("CSS.enable");
  await cdp.send("DOM.getDocument", { depth: -1, pierce: true });
  const stressNode = await cdp.send("Runtime.evaluate", {
    expression: `([...document.querySelectorAll("#psb-story-live *")].find((element) => element.children.length === 0 && element.textContent.includes("顧客🧾")))`,
  });
  expect(stressNode.result.objectId, "the named Japanese and emoji text is a rendered node").toBeTruthy();
  const { nodeId } = await cdp.send("DOM.requestNode", { objectId: stressNode.result.objectId });
  const platformFontResult = await cdp.send("CSS.getPlatformFontsForNode", { nodeId });
  const platformFonts = platformFontResult.fonts.map(({ familyName, postScriptName, glyphCount }) => ({
    familyName,
    postScriptName,
    glyphCount,
  }));
  console.log("Phase 265 Unicode glyph/font evidence: " + JSON.stringify({ unicodeCodePoints, platformFonts }));
  await cdp.detach();
  const stressTarget = page.getByText(/顧客🧾/).first();
  await expect(stressTarget, "the named Japanese/symbol fixture is visible in the stress specimen").toBeVisible();
  await stressTarget.scrollIntoViewIfNeeded();
  const stressCapture = path.join(evidenceDirectory, `event-unicode-${STAGE}-390x844-dark.png`);
  if (fs.existsSync(stressCapture)) throw new Error(`Refusing to replace immutable Phase 265 capture: ${stressCapture}`);
  const stressBytes = await page.screenshot({ path: stressCapture, animations: "disabled" });
  console.log("Phase 265 Unicode stress capture: " + JSON.stringify({
    path: path.relative(REPO_ROOT, stressCapture),
    sha256: sha256(stressBytes),
    route: EVENT_STRESS_ROUTE,
    scenario: "screen.event.detail::long_content",
    viewport: { width: 390, height: 844 },
    theme: "dark",
    zoom: await page.evaluate(() => Math.round(window.devicePixelRatio * 100)),
    stage: STAGE,
    sources: sourceManifest(),
  }));

  await page.goto(ACTIVITY_FLOW_ROUTE);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
  await setSettledThemeForScan(page, "light");
  await page.evaluate(() => document.fonts.ready);
  const invoiceHandoff = page.locator(
    '#psb-story-live a.ax-related-item[data-static-action="activity-invoice-handoff"]',
  );
  await expect(invoiceHandoff, "the Activity invoice handoff remains a reachable native link").toBeVisible();
  await expect(invoiceHandoff).toHaveAttribute("href", "#activity-invoice");
  await invoiceHandoff.scrollIntoViewIfNeeded();
  await page.keyboard.press("Tab");
  await invoiceHandoff.focus();
  await expect(invoiceHandoff).toBeFocused();
  const focusMetrics = await invoiceHandoff.evaluate((element) => {
    const style = getComputedStyle(element);
    const bounds = element.getBoundingClientRect();
    return {
      focusVisible: element.matches(":focus-visible"),
      outlineWidth: style.outlineWidth,
      outlineStyle: style.outlineStyle,
      outlineColor: style.outlineColor,
      boxShadow: style.boxShadow,
      width: bounds.width,
      height: bounds.height,
    };
  });
  expect(focusMetrics.focusVisible, "keyboard focus uses the visible focus treatment").toBe(true);
  expect(parseFloat(focusMetrics.outlineWidth)).toBeGreaterThan(0);
  expect(focusMetrics.outlineStyle).toBe("solid");
  expect(focusMetrics.width).toBeGreaterThanOrEqual(44);
  expect(focusMetrics.height).toBeGreaterThanOrEqual(44);
  console.log("Phase 265 keyboard focus evidence: " + JSON.stringify(focusMetrics));
  console.log("Phase 265 selected shared-role observations: " + JSON.stringify(observations));

  expect(observations, "each selected route has 390/844 and 1280/900 Light/Dark observations").toHaveLength(
    selectedRoutes.length * VIEWPORTS.length * 2,
  );
  for (const observation of observations) {
    const { route, viewport, theme, roleSample } = observation;
    expect(roleSample.pageWidth, `${route} ${viewport.width}px ${theme}: no horizontal page overflow`).toBeLessThanOrEqual(
      roleSample.viewportWidth,
    );
    if (roleSample.title) {
      expect(roleSample.title.size, `${route} ${viewport.width}px ${theme}: 28px page title`).toBe("28px");
      expect(roleSample.title.weight).toBe("600");
      expect(roleSample.title.family).toContain("Besley");
    }
    if (roleSample.label) {
      expect(roleSample.label.size, `${route} ${viewport.width}px ${theme}: 11px labels`).toBe("11px");
      expect(roleSample.label.weight).toBe("600");
      expect(roleSample.label.family).toContain("Public Sans");
    }
    if (roleSample.eventTitle) {
      expect(roleSample.eventTitle.size, `${route} ${viewport.width}px ${theme}: 15px timeline event title`).toBe("15px");
      expect(roleSample.eventTitle.weight).toBe("600");
      expect(roleSample.eventTitle.family).toContain("Public Sans");
    }
    if (roleSample.timelineMetadataLabel) {
      expect(roleSample.timelineMetadataLabel.size, `${route} ${viewport.width}px ${theme}: 11px timeline metadata label`).toBe("11px");
      expect(roleSample.timelineMetadataLabel.weight).toBe("600");
      expect(roleSample.timelineMetadataLabel.family).toContain("Public Sans");
    }
    if (route === "activity" && viewport.width === 1280 && theme === "light") {
      expect(roleSample.timelineMetadataLabel, "Activity 1280px Light sample includes its real metadata label").not.toBeNull();
      expect(roleSample.timelineMetadataLabel.size).toBe("11px");
      expect(roleSample.timelineMetadataLabel.weight).toBe("600");
    }
    if (roleSample.body) {
      expect(roleSample.body.size).toBe("14px");
      expect(roleSample.body.weight).toBe("400");
      expect(roleSample.body.family).toContain("Public Sans");
    }
    if (roleSample.amount) {
      expect(roleSample.amount.size).toBe("14px");
      expect(roleSample.amount.weight).toBe("400");
      expect(roleSample.amount.family).toContain("IBM Plex Mono");
    }
    if (roleSample.related) {
      expect(roleSample.related.gap, `${route} ${viewport.width}px ${theme}: RelatedResources uses 4px`).toBe("4px");
      expect(roleSample.related.title.size).toBe("15px");
      expect(roleSample.related.title.weight).toBe("600");
    }
    if (roleSample.selectedNavigation) {
      const contrast = cssRgbContrast(roleSample.selectedNavigation);
      if (contrast !== null) {
        expect(contrast, `${route} ${theme}: selected navigation text stays readable`).toBeGreaterThanOrEqual(4.5);
      }
    }
  }
});

test("@phase265-invoice follows the single scoped invoice action through its open queue return", async ({
  page,
  request,
}) => {
  test.setTimeout(120_000);
  expect(["before", "after"]).toContain(STAGE);
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Storybook port").not.toBe(59584);

  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  expect((await healthResponse.json()).nonce).toBe(NONCE);
  await reset(request);
  await seed(request, "admin-catalog-storybook");

  const evidenceDirectory = path.join(EVIDENCE_ROOT, `invoice-actions-${STAGE}-${NONCE}`);
  if (fs.existsSync(evidenceDirectory)) {
    throw new Error(`Refusing to replace immutable Phase 265 evidence directory ${evidenceDirectory}`);
  }
  fs.mkdirSync(EVIDENCE_ROOT, { recursive: true });
  fs.mkdirSync(evidenceDirectory, { recursive: false });

  await page.goto(STORY_ROUTE);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#psb-story-live")).toBeVisible();
  const profiles = await page.locator("[data-admin-profile]").evaluateAll((shells) =>
    shells.map((shell) => shell.getAttribute("data-admin-profile")),
  );
  expect(profiles.length).toBeGreaterThan(0);
  expect(profiles.every((profile) => profile === "accrue")).toBe(true);
  await page.evaluate(() => document.fonts.ready);

  const flow = page.locator('#psb-story-live [data-flow-entry="flow.invoice-investigation"]');
  await expect(flow).toBeVisible();
  await expect(flow.locator(":scope > header > p")).toHaveText(
    "Review the outstanding balance on INV-2026-0042.",
  );
  const entry = flow.locator("#invoice-entry");
  const detail = flow.locator("#invoice-review");

  for (const viewport of VIEWPORTS) {
    await page.setViewportSize(viewport);
    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
    await setSettledThemeForScan(page, "light");
    await page.evaluate(() => document.fonts.ready);
    await expect(entry).toContainText(INVOICE_NUMBER);
    await expect(entry).not.toContainText("All invoices in this account");
    await expect(entry).toContainText("Showing 3 matching invoices");
    await expect(page.locator(invoiceRowSelector(viewport.width))).toBeVisible();
    const visibleRows = viewport.width <= 390
      ? entry.locator(".ax-data-table-card[data-row-id]")
      : entry.locator("tbody tr[data-row-id]");
    await expect(visibleRows).toHaveCount(3);
    if (process.env.PHASE265_CAPTURE_ACTION_ONLY !== "1") {
      await captureEntry(page, evidenceDirectory, viewport);
    }
  }

  if (STAGE === "before") {
    await page.setViewportSize({ width: 390, height: 844 });
    const duplicateDetailLinks = await visibleInvoiceDetailLinks(entry, INVOICE_ID);
    expect(duplicateDetailLinks, "the responsive invoice card has one visible detail destination").toHaveLength(1);
    return;
  }

  for (const viewport of VIEWPORTS) {
    await page.setViewportSize(viewport);
    await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
    await setSettledThemeForScan(page, "light");
    await page.evaluate(() => document.fonts.ready);

    const visibleLinks = await visibleInvoiceDetailLinks(entry, INVOICE_ID);
    expect(visibleLinks, `${viewport.width}px invoice detail destination count`).toHaveLength(1);

    const invoiceAction = entry.getByRole("link", { name: `View invoice ${INVOICE_NUMBER}`, exact: true });
    await expect(invoiceAction).toBeVisible();
    await expect(invoiceAction).toHaveAttribute("href", "#invoice-review");
    const source = new URL(await invoiceAction.getAttribute("data-source-href"), page.url());
    expect(source.pathname).toBe(`/billing/invoices/${INVOICE_ID}`);
    expect(source.searchParams.get("org")).toBe("storybook-customer-billing");
    const sourceReturn = new URL(source.searchParams.get("return_to"), page.url());
    expect(sourceReturn.pathname).toBe("/billing/invoices");
    expect(sourceReturn.searchParams.get("org")).toBe("storybook-customer-billing");
    expect(sourceReturn.searchParams.get("status")).toBe("open");
    expect(sourceReturn.searchParams.get("q")).toBeNull();
    await invoiceAction.focus();
    await expect(invoiceAction).toBeFocused();
    if (viewport.width === 390) {
      await captureInvoiceAction(page, evidenceDirectory, viewport, invoiceAction);
    }

    const invoiceRow = entry.locator(invoiceRowSelector(viewport.width));
    await expect(invoiceRow).not.toContainText(INVOICE_PROCESSOR_ID);
    const customerLinks = await invoiceRow.locator("a").evaluateAll((links) =>
      links.filter((link) => new URL(link.getAttribute("href"), window.location.href).pathname.startsWith("/billing/customers/")),
    );
    expect(customerLinks, "the static queue keeps this job focused on invoice review").toHaveLength(0);

    await invoiceAction.click();
    await expect.poll(() => new URL(page.url()).hash).toBe("#invoice-review");
    await expect(detail).toContainText(INVOICE_NUMBER);
    await expect(detail).toContainText("Processor invoice ID");
    await expect(detail).toContainText(INVOICE_PROCESSOR_ID);
    await expect(detail).toContainText("$125.00");

    const invoiceReturn = detail.locator("a[data-static-action='invoice-return']");
    await expect(invoiceReturn).toBeVisible();
    await expect(invoiceReturn).toHaveAttribute("href", "#invoice-entry");
    const returnSource = new URL(await invoiceReturn.getAttribute("data-source-href"), page.url());
    expect(returnSource.pathname).toBe(sourceReturn.pathname);
    expect(returnSource.searchParams.get("org")).toBe("storybook-customer-billing");
    expect(returnSource.searchParams.get("status")).toBe("open");
    expect(returnSource.searchParams.get("q")).toBeNull();

    await invoiceReturn.click();
    await expect.poll(() => new URL(page.url()).hash).toBe("#invoice-entry");
    await expect(entry).toContainText(INVOICE_NUMBER);
    expect(await visibleInvoiceDetailLinks(entry, INVOICE_ID)).toHaveLength(1);
  }
});

test("@phase265-invoice-search keeps account totals distinct from one matching result", async ({
  page,
  request,
}) => {
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  expect((await healthResponse.json()).nonce).toBe(NONCE);
  await reset(request);
  await seed(request, "admin-catalog-storybook");

  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto(INVOICE_SEARCH_ROUTE);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#psb-story-live")).toBeVisible();
  const profiles = await page.locator("[data-admin-profile]").evaluateAll((shells) =>
    shells.map((shell) => shell.getAttribute("data-admin-profile")),
  );
  expect(profiles.length).toBeGreaterThan(0);
  expect(profiles.every((profile) => profile === "accrue")).toBe(true);

  const story = page.locator("#psb-story-live");
  await expect(story).not.toContainText("All invoices in this account");
  await expect(story).toContainText(/Open\s+3\s+Paid\s+1\s+Uncollectible\s+0/);
  await expect(story).toContainText("Showing 1 matching invoice");
  const matchingRows = story.locator("tbody tr[data-row-id]");
  await expect(matchingRows).toHaveCount(1);
  await expect(matchingRows).toContainText(INVOICE_NUMBER);
  await expect(matchingRows).toContainText("Riverside Dental");
  await expect(matchingRows).not.toContainText(INVOICE_PROCESSOR_ID);
});

test("@phase265-payment follows the inert refund preview through its own specimens", async ({
  page,
  request,
}) => {
  test.setTimeout(120_000);
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Storybook port").not.toBe(59584);

  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  expect((await healthResponse.json()).nonce).toBe(NONCE);
  await reset(request);
  await seed(request, "admin-catalog-storybook");

  await page.goto(PAYMENT_STORY_ROUTE);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await expect(page.locator("#psb-story-live")).toBeVisible();

  const flow = page.locator('#psb-story-live [data-flow-entry="flow.payment-investigation"]');
  await expect(flow).toBeVisible();
  const documentIds = await page.locator("[id]").evaluateAll((elements) => elements.map((element) => element.id));
  expect(documentIds.every((id) => id.length > 0)).toBe(true);
  expect(new Set(documentIds).size, "every ID across the composed Payment document is unique").toBe(documentIds.length);
  const initialIds = await flow.locator("[id]").evaluateAll((elements) => elements.map((element) => element.id));
  expect(initialIds.every((id) => id.length > 0)).toBe(true);
  expect(new Set(initialIds).size, "every ID in the composed Payment flow is unique").toBe(initialIds.length);
  const previewActions = flow.locator(
    "[data-role='storybook-static-refund-action'], [data-role='storybook-refund-result-example']",
  );
  const initialPreviewActions = await previewActions.evaluateAll((elements) =>
    elements.map((element) => ({
      role: element.getAttribute("data-role"),
      step: element.closest("[data-flow-step]")?.id || null,
      href: element.getAttribute("href"),
      label: element.textContent.trim(),
      dispatches: ["phx-click", "phx-submit", "phx-change"].some((attribute) => element.hasAttribute(attribute)),
    })),
  );
  expect(initialPreviewActions, "the four existing Refund links remain inert and keep their source-step targets").toEqual([
    {
      role: "storybook-static-refund-action",
      step: "payment-review",
      href: "#refund-request",
      label: "Refund charge",
      dispatches: false,
    },
    {
      role: "storybook-static-refund-action",
      step: "refund-review",
      href: "../pages/payment?tab=review_refund",
      label: "Refund charge",
      dispatches: false,
    },
    {
      role: "storybook-refund-result-example",
      step: "refund-review",
      href: "#refund-result",
      label: "Confirm refund",
      dispatches: false,
    },
    {
      role: "storybook-static-refund-action",
      step: "refund-result",
      href: "../pages/payment?tab=review_refund",
      label: "Refund charge",
      dispatches: false,
    },
  ]);
  const handoffCounts = [
    await flow.locator("#payment-review [data-role='storybook-static-refund-action']").count(),
    await flow.locator("#refund-review [data-role='storybook-refund-result-example']").count(),
  ];
  expect(handoffCounts).toEqual([1, 1]);

  for (const stepId of ["payment-entry", "payment-review", "refund-request", "refund-review", "refund-result"]) {
    await expect(flow.locator(`#accrue-admin-shell-${stepId}`)).toHaveAttribute("data-admin-profile", "accrue");
  }

  await page.reload();
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  const reloadedIds = await page.locator("[id]").evaluateAll((elements) => elements.map((element) => element.id));
  const reloadedFlowIds = await flow.locator("[id]").evaluateAll((elements) => elements.map((element) => element.id));
  expect(reloadedFlowIds).toEqual(initialIds);
  const reloadedPreviewActions = await previewActions.evaluateAll((elements) =>
    elements.map((element) => ({
      role: element.getAttribute("data-role"),
      step: element.closest("[data-flow-step]")?.id || null,
      href: element.getAttribute("href"),
      label: element.textContent.trim(),
      dispatches: ["phx-click", "phx-submit", "phx-change"].some((attribute) => element.hasAttribute(attribute)),
    })),
  );
  expect(reloadedPreviewActions).toEqual(initialPreviewActions);
  expect(new Set(reloadedIds).size, "whole page IDs remain unique after reload").toBe(reloadedIds.length);
  expect([
    await flow.locator("#payment-review [data-role='storybook-static-refund-action']").count(),
    await flow.locator("#refund-review [data-role='storybook-refund-result-example']").count(),
  ]).toEqual(handoffCounts);

  const reviewShell = page.locator("#accrue-admin-shell-payment-review");
  await expect(reviewShell.getByRole("radiogroup", { name: "Time zone display" })).toBeVisible();
  await expect(reviewShell.locator(".ax-skip-link[href='#main-content-payment-review']")).toHaveCount(1);
  await expect(reviewShell.locator("#admin-navigation-toggle-payment-review")).toHaveAttribute(
    "aria-controls",
    "admin-navigation-payment-review",
  );

  const diagnostics = reviewShell.locator("#payment-diagnostics-payment-review");
  await expect(diagnostics).toBeVisible();
  await diagnostics.locator(":scope > summary.ax-disclosure-summary").click();
  await expect(diagnostics).toHaveAttribute("open", "");

  const refundAction = flow.locator("#payment-review [data-role='storybook-static-refund-action']");
  await expect(refundAction).toBeVisible();
  await expect(refundAction).toHaveAttribute("href", "#refund-request");
  await expect(refundAction).not.toHaveAttribute("phx-click", /.+/);
  await refundAction.click();
  await expect.poll(() => new URL(page.url()).hash).toBe("#refund-request");
  await flow.locator("#refund-request [data-role='storybook-refund-request-review']").click();
  await expect.poll(() => new URL(page.url()).hash).toBe("#refund-review");
  await expect(flow.locator("#refund-review [data-role='storybook-static-refund-review']")).toBeVisible();

  const resultExample = flow.locator("#refund-review [data-role='storybook-refund-result-example']");
  await expect(resultExample).toBeVisible();
  await expect(resultExample).toHaveAttribute("href", "#refund-result");
  await expect(resultExample).not.toHaveAttribute("phx-click", /.+/);
  await resultExample.click();
  await expect.poll(() => new URL(page.url()).hash).toBe("#refund-result");
  await expect(flow.locator("#refund-result [data-role='refund-outcome']")).toContainText("$31.60");

  const returnLink = flow.locator("#refund-result .ax-breadcrumbs a");
  await expect(returnLink).toHaveAttribute("href", "#payment-entry");
  await returnLink.click();
  await expect.poll(() => new URL(page.url()).hash).toBe("#payment-entry");
  await expect(flow.locator("#payment-entry")).toContainText("Riverside Dental");
  await expect(flow.locator("#payment-entry")).toContainText("$126.40");
});

test("@phase265-anchors reaches billing failure states and their distinct returns through Storybook navigation", async ({
  page,
  request,
}) => {
  test.setTimeout(120_000);
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  expect(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE).toBe("accrue");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Storybook port").not.toBe(59584);

  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  expect((await healthResponse.json()).nonce).toBe(NONCE);
  await reset(request);
  await seed(request, "admin-catalog-storybook");

  const assertHeadingBelowWorkbench = async (heading, label) => {
    await heading.scrollIntoViewIfNeeded();
    const geometry = await heading.evaluate((element) => {
      const headingRect = element.getBoundingClientRect();
      const bars = [...document.querySelectorAll("header")]
        .map((bar) => {
          const rect = bar.getBoundingClientRect();
          const style = getComputedStyle(bar);
          return {
            text: bar.innerText.trim().replace(/\s+/g, " ").slice(0, 70),
            position: style.position,
            top: Math.round(rect.top),
            bottom: Math.round(rect.bottom),
          };
        })
        .filter((bar) => ["fixed", "sticky"].includes(bar.position) && bar.bottom > 0 && bar.top < innerHeight);
      const workbench = bars.find((bar) => bar.position === "fixed" && bar.top <= 1);
      return {
        heading: {
          text: element.innerText.trim(),
          top: Math.round(headingRect.top),
          bottom: Math.round(headingRect.bottom),
        },
        workbench,
        obstructionBottom: workbench?.bottom ?? 0,
        overlappingBars: bars.filter((bar) => headingRect.top < bar.bottom && headingRect.bottom > bar.top),
        stickyBars: bars,
      };
    });
    expect(geometry.workbench, `${label} has the fixed Phoenix Storybook header`).toBeTruthy();
    expect(
      geometry.heading.top,
      `${label} clears the fixed Phoenix Storybook header: ${JSON.stringify(geometry)}`,
    ).toBeGreaterThanOrEqual(geometry.obstructionBottom + 8);
    expect(geometry.heading.bottom, `${label} stays within the visible viewport`).toBeLessThanOrEqual(
      await page.evaluate(() => innerHeight),
    );
    expect(geometry.overlappingBars, `${label} does not intersect another fixed/sticky toolbar`).toEqual([]);
    console.log(`Phase 265 anchor heading bounds (${label}): ${JSON.stringify(geometry)}`);
    return geometry;
  };

  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(ACTIVITY_FLOW_ROUTE);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  await page.emulateMedia({ colorScheme: "light", reducedMotion: "reduce" });
  await setSettledThemeForScan(page, "light");
  const activityFlow = page.locator('#psb-story-live [data-flow-entry="flow.activity-development-review"]');
  const unavailableStepLink = activityFlow.locator(
    'nav[aria-label="Activity investigation steps"] a[href="#activity-event-unavailable"]',
  );
  const anchorTarget = page.locator("#psb-story-live #activity-event-unavailable.ax-storybook-flow-anchor");
  await expect(anchorTarget, "only the approved unavailable-read alternative receives anchor spacing").toHaveCount(1);
  await expect(unavailableStepLink, "the Activity flow exposes the unavailable-read branch").toBeVisible();
  await unavailableStepLink.click();
  await expect.poll(() => new URL(page.url()).hash).toBe("#activity-event-unavailable");
  const activityUnavailable = activityFlow.locator("#activity-event-unavailable");
  const activityUnavailableHeading = activityUnavailable.getByRole("heading", {
    name: "If the event cannot be loaded",
    exact: true,
  });
  await expect(activityUnavailableHeading).toBeVisible();
  const mobileAnchorGeometry = await assertHeadingBelowWorkbench(activityUnavailableHeading, "Activity unavailable-read 390px");
  expect(mobileAnchorGeometry.heading.top - mobileAnchorGeometry.obstructionBottom).toBeLessThanOrEqual(56);
  const evidenceDirectory = path.join(EVIDENCE_ROOT, `anchor-sticky-bars-after-${NONCE}`);
  if (fs.existsSync(evidenceDirectory)) {
    throw new Error(`Refusing to replace immutable Phase 265 evidence directory ${evidenceDirectory}`);
  }
  fs.mkdirSync(evidenceDirectory, { recursive: false });
  const mobileCapture = path.join(evidenceDirectory, "activity-unavailable-390x844-light.png");
  const mobileCaptureBytes = await page.screenshot({ path: mobileCapture, animations: "disabled" });
  console.log("Phase 265 anchor capture: " + JSON.stringify({
    path: path.relative(REPO_ROOT, mobileCapture),
    sha256: sha256(mobileCaptureBytes),
    route: `${ACTIVITY_FLOW_ROUTE}#activity-event-unavailable`,
    scenario: "flow.activity-development-review::unavailable-read",
    region: "#activity-event-unavailable h3",
    viewport: { width: 390, height: 844 },
    theme: "light",
    zoom: await page.evaluate(() => Math.round(window.devicePixelRatio * 100)),
    stage: "after",
    heading: mobileAnchorGeometry,
  }));
  const unavailableCopy = await activityUnavailable.innerText();
  expect(unavailableCopy).toContain("unknown");
  expect(unavailableCopy).toContain("Retry read");
  const retryRead = activityUnavailable.locator('button[data-static-action="activity-retry-read"]');
  await expect(retryRead).toBeVisible();
  await expect(retryRead).toBeDisabled();
  await expect(retryRead).not.toHaveAttribute("phx-click", /.+/);
  const activityReturn = activityUnavailable.locator('a[data-static-action="activity-return"]');
  await expect(activityReturn, "the unavailable card keeps its own Recent activity return").toBeVisible();
  await expect(activityReturn).toHaveText("Back to Recent activity");
  await expect(activityReturn).toHaveAttribute("href", "#activity-return");
  const activityReturnSource = new URL(await activityReturn.getAttribute("data-source-href"), page.url());
  expect(activityReturnSource.pathname).toBe("/billing");
  expect(activityReturnSource.searchParams.get("org")).toBe("storybook-customer-billing");
  const activityReturnEvidence = {
    label: await activityReturn.innerText(),
    href: await activityReturn.getAttribute("href"),
    sourceHref: await activityReturn.getAttribute("data-source-href"),
  };
  await activityReturn.click();
  await expect.poll(() => new URL(page.url()).hash).toBe("#activity-return");
  const activityReturnStep = activityFlow.locator("#activity-return");
  await expect(activityReturnStep).toBeVisible();
  await expect(activityReturnStep).toContainText("Recent activity");
  await expect(activityReturnStep).toContainText("Riverside Dental");

  await page.setViewportSize({ width: 1280, height: 900 });
  await unavailableStepLink.click();
  await expect.poll(() => new URL(page.url()).hash).toBe("#activity-event-unavailable");
  const desktopAnchorGeometry = await assertHeadingBelowWorkbench(activityUnavailableHeading, "Activity unavailable-read 1280px");
  expect(desktopAnchorGeometry.heading.top - desktopAnchorGeometry.obstructionBottom).toBeLessThanOrEqual(56);
  const desktopCapture = path.join(evidenceDirectory, "activity-unavailable-1280x900-light.png");
  const desktopCaptureBytes = await page.screenshot({ path: desktopCapture, animations: "disabled" });
  console.log("Phase 265 anchor capture: " + JSON.stringify({
    path: path.relative(REPO_ROOT, desktopCapture),
    sha256: sha256(desktopCaptureBytes),
    route: `${ACTIVITY_FLOW_ROUTE}#activity-event-unavailable`,
    scenario: "flow.activity-development-review::unavailable-read",
    region: "#activity-event-unavailable h3",
    viewport: { width: 1280, height: 900 },
    theme: "light",
    zoom: await page.evaluate(() => Math.round(window.devicePixelRatio * 100)),
    stage: "after",
    heading: desktopAnchorGeometry,
  }));

  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/billing/dev/storybook/pages/audit_delivery?tab=event_collection_default");
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  const unavailableStoryLink = page.getByRole("link", { name: "Event unavailable", exact: true });
  await expect(unavailableStoryLink, "the Phoenix Storybook screen list exposes Event unavailable").toBeVisible();
  await unavailableStoryLink.click();
  await expect.poll(() => new URL(page.url()).searchParams.get("tab")).toBe("event_detail_unavailable");
  await page.setViewportSize({ width: 390, height: 844 });
  const eventUnavailableHeading = page.locator(
    '#psb-story-live [data-role="event-unavailable"] .ax-heading',
  );
  await expect(eventUnavailableHeading).toBeVisible();
  await expect(eventUnavailableHeading).toHaveText("Event record unavailable");
  await assertHeadingBelowWorkbench(eventUnavailableHeading, "Audit Events unavailable detail");
  const eventUnavailableCopy = await page.locator("#psb-story-live").innerText();
  expect(eventUnavailableCopy).toContain("could not be loaded");
  expect(eventUnavailableCopy).toContain("unknown");
  const eventRetryRead = page.locator("#psb-story-live button[data-role='retry-event-read']");
  await expect(eventRetryRead).toBeVisible();
  await expect(eventRetryRead).toBeDisabled();
  await expect(eventRetryRead).toHaveAttribute("data-static-action", "event-retry-read");
  await expect(eventRetryRead).not.toHaveAttribute("phx-click", /.+/);
  await expect(page.locator('#psb-story-live [data-role="event-unavailable"]')).toContainText(
    "Open the mounted Admin to retry this read",
  );

  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto(EVENT_FLOW_ROUTE);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  const eventFlow = page.locator('#psb-story-live [data-flow-entry="flow.event-investigation"]');
  await expect(eventFlow).toBeVisible();
  const eventEntry = eventFlow.locator('[data-flow-step="event-entry"]');
  const eventReview = eventFlow.locator('[data-flow-step="event-review"]');
  await expect(eventEntry).toContainText("Record type");
  await expect(eventEntry).toContainText("Invoice");
  await expect(eventEntry).toContainText("Event type");
  await expect(eventEntry).toContainText("invoice.paid");
  await expect(eventReview).toContainText("Event type");
  await expect(eventReview).toContainText("invoice.paid");
  await expect(eventReview).toContainText("Recorded by");
  await expect(eventReview).toContainText("Webhook");
  await expect(eventReview).toContainText("Invoice ID");
  await expect(eventReview).toContainText("Source webhook");
  await expect(eventReview).toContainText("No linked webhook");
  await expect(eventReview).toContainText("Event actor");
  await expect(eventReview).toContainText("distinct from the current Admin");
  await expect(eventReview).toContainText("Billed owner");
  await expect(eventReview).toContainText("unknown unless a supported billing subject is independently resolved");
  const assertFilteredEventReturn = async (link) => {
    const sourceReturn = new URL(await link.getAttribute("data-source-href"), page.url());
    expect(sourceReturn.pathname).toBe("/billing/events");
    expect({
      view: sourceReturn.searchParams.get("view") ?? "all",
      type: sourceReturn.searchParams.get("type"),
      subject_type: sourceReturn.searchParams.get("subject_type"),
    }).toEqual({ view: "all", type: "invoice.paid", subject_type: "Invoice" });
  };
  const eventBreadcrumbReturn = eventReview.getByRole("link", { name: "Return to Events", exact: true });
  await expect(eventBreadcrumbReturn).toHaveCount(1);
  await expect(eventBreadcrumbReturn).toBeVisible();
  await expect(eventBreadcrumbReturn).toHaveAttribute("href", "#event-return");
  await assertFilteredEventReturn(eventBreadcrumbReturn);
  await eventBreadcrumbReturn.click();
  await expect.poll(() => new URL(page.url()).hash).toBe("#event-return");

  const invoiceSubjectStep = eventFlow.locator('[data-flow-step="event-billing-subject"]');
  const invoiceSubjectReturn = invoiceSubjectStep.getByRole("link", {
    name: "Return to Events",
    exact: true,
  });
  await expect(invoiceSubjectReturn).toHaveCount(1);
  await expect(invoiceSubjectReturn).toBeVisible();
  await expect(invoiceSubjectReturn).toHaveAttribute("href", "#event-return");
  await assertFilteredEventReturn(invoiceSubjectReturn);
  await invoiceSubjectReturn.click();
  await expect.poll(() => new URL(page.url()).hash).toBe("#event-return");

  const flowReturnRegion = eventFlow.locator('section[aria-label="Recovery and return"]');
  const returnToEvents = flowReturnRegion.getByRole("link", { name: "Return to Events", exact: true });
  await expect(returnToEvents).toBeVisible();
  const returnRoute = new URL(await returnToEvents.getAttribute("href"), page.url());
  expect(returnRoute.pathname).toBe("/billing/dev/storybook/pages/audit_delivery");
  expect(returnRoute.searchParams.get("tab")).toBe("event_collection_default");
  await returnToEvents.click();
  await expect.poll(() => new URL(page.url()).searchParams.get("tab")).toBe("event_collection_default");
  const returnedEventCollection = page.locator("#psb-story-live");
  await expect(returnedEventCollection).toContainText("Audit Events");
  await expect(returnedEventCollection).toContainText("Record type");
  await expect(returnedEventCollection).toContainText("Invoice");
  await expect(returnedEventCollection).toContainText("Event type");
  await expect(returnedEventCollection).toContainText("invoice.paid");

  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/billing/dev/storybook/pages/billing_records?tab=invoice_detail_default");
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, {
    timeout: 15_000,
  });
  const invoiceTaxStoryLink = page.getByRole("link", { name: "Invoice tax failure", exact: true });
  await expect(invoiceTaxStoryLink, "the Phoenix Storybook screen list exposes Invoice tax failure").toBeVisible();
  await invoiceTaxStoryLink.click();
  await expect.poll(() => new URL(page.url()).searchParams.get("tab")).toBe("invoice_detail_tax_failure");
  await page.setViewportSize({ width: 390, height: 844 });
  const taxFailureHeading = page.getByRole("heading", {
    name: "Invoice finalization needs tax-location recovery",
    exact: true,
  });
  await expect(taxFailureHeading).toBeVisible();
  await assertHeadingBelowWorkbench(taxFailureHeading, "Invoice tax-failure guidance");
  const taxFailureCopy = await page.locator("#psb-story-live").innerText();
  expect(taxFailureCopy).toContain("tax");
  expect(taxFailureCopy).toContain("unknown");
  const invoicesReturn = page.getByRole("navigation", { name: "Breadcrumb" })
    .getByRole("link", { name: "Invoices", exact: true });
  await invoicesReturn.scrollIntoViewIfNeeded();
  await expect(invoicesReturn).toBeVisible();
  const invoicesReturnUrl = new URL(await invoicesReturn.getAttribute("href"), page.url());
  expect(invoicesReturnUrl.pathname).toBe("/billing/invoices");
  expect(invoicesReturnUrl.searchParams.get("org")).toBe("storybook-customer-billing");
  expect(invoicesReturnUrl.searchParams.get("status")).toBe("open");
  console.log("Phase 265 anchor returns: " + JSON.stringify({
    activity: activityReturnEvidence,
    event: { label: "Return to Events", href: "../pages/audit_delivery?tab=event_collection_default" },
    invoice: { label: await invoicesReturn.innerText(), href: await invoicesReturn.getAttribute("href") },
  }));
});

test("@phase265-composed-shell-ids namespaces invoice queue and shell references by flow step", async ({ page, request }) => {
  expect(NONCE, "the isolated admin-test lane supplies an evidence-safe nonce").toMatch(/^[a-zA-Z0-9_-]+$/);
  expect(process.env.PHASE252_E2E_LANE).toBe("admin-test");
  const port = Number(process.env.PHASE252_E2E_PORT);
  expect(Number.isInteger(port) && port > 0).toBeTruthy();
  expect(port, "refusing the owner's persistent Storybook port").not.toBe(59584);
  const healthResponse = await request.get("/__e2e__/health");
  expect(healthResponse.ok()).toBeTruthy();
  expect((await healthResponse.json()).nonce).toBe(NONCE);
  await reset(request);
  await seed(request, "admin-catalog-storybook");
  await page.goto(STORY_ROUTE);
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null);
  const integrity = await page.locator("#psb-story-live").evaluate((root) => {
    const counts = new Map();
    for (const element of root.querySelectorAll("[id]")) {
      counts.set(element.id, (counts.get(element.id) || 0) + 1);
    }
    const shells = [...root.querySelectorAll(".ax-shell[data-admin-profile]")].map((shell) => {
      const stepId = shell.closest("[data-flow-step]")?.getAttribute("data-flow-step");
      const globalSearchId = `storybook-flow-${stepId}-search`;
      const controller = shell.querySelector(`[id="${globalSearchId}-controller"]`);
      const fallback = controller?.getAttribute("data-focus-trap-fallback") || "";
      const fallbackTarget = fallback.startsWith("#")
        ? document.querySelectorAll(fallback).length === 1 && shell.contains(document.querySelector(fallback))
        : false;
      const ariaControls = [...shell.querySelectorAll("[aria-controls]")].map((element) => {
        const target = document.getElementById(element.getAttribute("aria-controls"));
        return { targetId: element.getAttribute("aria-controls"), resolvesInsideShell: Boolean(target && shell.contains(target)) };
      });
      return {
        stepId,
        shellId: shell.id,
        globalSearchId: shell.querySelector(`[id="${globalSearchId}"]`)?.id || null,
        controllerId: controller?.id || null,
        focusFallback: fallback,
        focusFallbackResolvesOnceInsideShell: fallbackTarget,
        ariaControls,
      };
    });
    return {
      duplicateIds: [...counts].filter(([, count]) => count > 1).map(([id, count]) => ({ id, count })),
      shells,
    };
  });
  console.log("Phase 265 composed invoice shell ID integrity: " + JSON.stringify(integrity));
  expect(integrity.duplicateIds).toEqual([]);
  expect(integrity.shells.map(({ stepId }) => stepId).sort()).toEqual(["invoice-entry", "invoice-review"]);
  for (const shell of integrity.shells) {
    expect(shell.shellId).toBe(`accrue-admin-shell-${shell.stepId}`);
    expect(shell.globalSearchId).toBe(`storybook-flow-${shell.stepId}-search`);
    expect(shell.controllerId).toBe(`storybook-flow-${shell.stepId}-search-controller`);
    expect(shell.focusFallback).toBe(`#search-trigger-${shell.stepId}`);
    expect(shell.focusFallbackResolvesOnceInsideShell).toBe(true);
    expect(shell.ariaControls.length).toBeGreaterThan(0);
    expect(shell.ariaControls.every(({ resolvesInsideShell }) => resolvesInsideShell)).toBe(true);
  }

  const invoiceCollection = page.locator('[data-flow-step="invoice-entry"] .ax-page');
  const invoiceFilters = invoiceCollection.locator('form[data-static-preview="filter-toolbar"]');
  await expect(invoiceFilters).toHaveCount(1);
  await expect(invoiceFilters.locator("#invoices-preview-filter-q")).toHaveValue("");
  await expect(invoiceCollection.locator("[data-ax-result-count]")).toContainText("Showing 3 matching invoices");
  await expect(invoiceCollection).toContainText("INV-2026-0042");
  await expect(invoiceCollection).toContainText("INV-2026-0043");
  await expect(invoiceCollection).toContainText("INV-2026-0044");
  await expect(invoiceCollection).toContainText("Paid $400.00 of $2,340.00 total");
  await expect(
    invoiceFilters.locator("[phx-click], [phx-submit], [phx-change], [phx-hook]"),
  ).toHaveCount(0);

  const collectionLinks = invoiceCollection.locator('a[data-static-action="invoice-entry"]');
  await expect(collectionLinks).not.toHaveCount(0);
  for (const link of await collectionLinks.all()) {
    await expect(link).toHaveAttribute("data-static-action", "invoice-entry");
    await expect(link).toHaveAttribute("href", "#invoice-review");
  }

  await collectionLinks.first().click();
  await expect(page).toHaveURL(/#invoice-review$/);
  await expect(page.locator('[data-flow-step="invoice-review"]')).toBeVisible();
});
