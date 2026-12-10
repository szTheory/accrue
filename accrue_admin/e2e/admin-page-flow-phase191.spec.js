const fs = require("fs");
const path = require("path");
const { test, expect } = require("@playwright/test");

const {
  PHASE191_VIEWPORTS,
  PHASE191_STATES,
  loadPhase191Defects,
  phase191PageFlows,
  resolvePhase191Route,
  seedScenarioForSurface,
  setPhase191Theme,
  assertNoBodyFocus,
  assertFocusWithin,
  assertTopPointerTarget,
  assertScrollReachable,
  assertNoHorizontalClip,
  phase191CoverageRows,
  normalizeTag,
  validatePhase191ResumeInterruption,
} = require("./phase191-page-flow-helpers.js");

test.use({ trace: "retain-on-failure" });

const PHASE191_HIGH_AX187_IDS = Object.freeze([
  "AX187-049", "AX187-050", "AX187-051", "AX187-052", "AX187-053", "AX187-054", "AX187-055", "AX187-056",
  "AX187-057", "AX187-058", "AX187-059", "AX187-060", "AX187-061", "AX187-062", "AX187-063", "AX187-064",
  "AX187-065", "AX187-066", "AX187-067", "AX187-068", "AX187-069", "AX187-070", "AX187-071", "AX187-072",
  "AX187-073", "AX187-074", "AX187-075", "AX187-076", "AX187-077", "AX187-078", "AX187-079", "AX187-080",
  "AX187-081", "AX187-082", "AX187-083", "AX187-084", "AX187-085", "AX187-086", "AX187-087", "AX187-088",
  "AX187-089", "AX187-090", "AX187-091", "AX187-092", "AX187-093", "AX187-094", "AX187-095", "AX187-096",
  "AX187-097", "AX187-098", "AX187-099", "AX187-100", "AX187-101", "AX187-102", "AX187-103", "AX187-104",
  "AX187-105", "AX187-106", "AX187-107", "AX187-108", "AX187-109", "AX187-110", "AX187-111", "AX187-112",
  "AX187-113", "AX187-114", "AX187-115", "AX187-116", "AX187-117", "AX187-118",
]);

const PHASE191_MEDIUM_AX187_IDS = Object.freeze([
  "AX187-340", "AX187-341", "AX187-342", "AX187-343", "AX187-344", "AX187-345", "AX187-346", "AX187-347",
  "AX187-348", "AX187-349", "AX187-350", "AX187-351", "AX187-352", "AX187-353", "AX187-354", "AX187-355",
  "AX187-356", "AX187-357", "AX187-358", "AX187-359", "AX187-360", "AX187-361", "AX187-362", "AX187-363",
  "AX187-364", "AX187-365", "AX187-366", "AX187-367", "AX187-368", "AX187-369", "AX187-370", "AX187-371",
  "AX187-372", "AX187-373", "AX187-374", "AX187-375", "AX187-376", "AX187-377", "AX187-378", "AX187-379",
  "AX187-380", "AX187-381", "AX187-382", "AX187-383", "AX187-384", "AX187-385", "AX187-386", "AX187-387",
  "AX187-388", "AX187-389", "AX187-390", "AX187-391", "AX187-392", "AX187-393", "AX187-394", "AX187-395",
  "AX187-396", "AX187-397", "AX187-398", "AX187-399", "AX187-400", "AX187-401", "AX187-402", "AX187-403",
  "AX187-404", "AX187-405", "AX187-406", "AX187-407", "AX187-408", "AX187-409", "AX187-410", "AX187-411",
  "AX187-412", "AX187-413", "AX187-414", "AX187-415", "AX187-416", "AX187-417", "AX187-418", "AX187-419",
  "AX187-420", "AX187-421", "AX187-422", "AX187-423", "AX187-424", "AX187-425", "AX187-426", "AX187-427",
  "AX187-428", "AX187-429", "AX187-430", "AX187-431", "AX187-432", "AX187-433", "AX187-434", "AX187-435",
  "AX187-436", "AX187-437", "AX187-438", "AX187-439", "AX187-440", "AX187-441", "AX187-442", "AX187-443",
  "AX187-444", "AX187-445", "AX187-446", "AX187-447",
]);

const PHASE191_HANDOFF_TAGS = Object.freeze([
  "focus-trap",
  "focus-restore",
  "escape",
  "click-outside",
  "scroll-reachability",
  "overlay-position",
  "layer-z-index",
  "live-focus",
  "liveview-patch-focus",
  "fixture-gaps",
  "microcopy",
  "copy-recovery",
  "copy-specificity",
]);

const PHASE191_HANDOFF_SOURCE_MARKERS = Object.freeze({
  "focus-trap": ["data-focus-trap", "phx-hook FocusTrap"],
  "focus-restore": ["focus-restore", "Escape restore", "outside-click restore"],
  escape: ["keyboard press Escape", "Escape restore"],
  "click-outside": ["mouse click", "outside-click restore"],
  "fixture-gaps": ["phase191-matrix", "@fixtures"],
  microcopy: ["@copy", "COPY_RECOVERY_PATTERN"],
});

const COPY_RECOVERY_PATTERN =
  /No billing records yet|No records match these filters|No customers found|Try a different search|reset the filters|Access restricted|Reconnecting|This .* could not load|Retry|Clear filters|owner scope/i;
const GENERIC_ERROR_COPY_PATTERN = /\boops\b|\bforbidden\b|\binvalid (request|state|input)\b/i;
const PHASE191_THEMES = Object.freeze(["light", "dark"]);

async function reset(request) {
  const response = await request.post("/__e2e__/reset");
  expect(response.ok()).toBeTruthy();
}

async function clickActionTrigger(page, { name, trigger, preferMenu = false }) {
  const direct = page.getByRole("button", { name: trigger }).first();
  if (!preferMenu && (await direct.count()) > 0 && (await direct.isVisible().catch(() => false))) {
    await direct.click();
    return;
  }

  const menu = page.locator("[data-ax-action-overflow-menu]").first();
  await expect(menu, `${name}: overflow action menu`).toBeVisible();
  await menu.locator("summary").click();

  const item = page.getByRole("menuitem", { name: trigger }).first();
  await expect(item, `${name}: menu item`).toBeVisible();
  await item.click();
}

// Detail drawers (invoice, subscription) present as `drawer`; the payment refund flow is a
// centered `modal` overlay since the detail redesign. Both mount inside #ax-overlay-root.
async function visibleDrawer(page, label, presentation = "drawer") {
  const drawer = page.locator(`#ax-overlay-root [data-presentation='${presentation}']`).first();
  await expect(drawer, `${label}: ${presentation}`).toBeVisible();
  return drawer;
}

async function seedScenario(request, scenario, { optional = false } = {}) {
  const response = await request.post(`/__e2e__/seed/${scenario}`);
  if (optional && response.status() === 404) return {};

  expect(response.ok(), `seed ${scenario} should return 2xx`).toBeTruthy();
  return response.json();
}

function normalizedSource(source) {
  return source
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-|-$/g, "");
}

function handoffEvidenceSource() {
  const specSource = fs
    .readFileSync(__filename, "utf8")
    .replace(/const PHASE191_HANDOFF_TAGS = Object\.freeze\(\[[\s\S]*?\]\);\n/, "");
  const helperSource = fs.readFileSync(path.join(__dirname, "phase191-page-flow-helpers.js"), "utf8");

  return normalizedSource(`${specSource}\n${helperSource}`);
}

function hasSourceMarker(source, markers) {
  return markers.some((marker) => source.includes(normalizedSource(marker)));
}

async function seedPhase191Matrix(request) {
  const phase191 = await seedScenario(request, "phase191-matrix");
  const dashboard = await seedScenario(request, "dashboard");
  const operatorFlows = await seedScenario(request, "operator-flows");
  const edgeStates = await seedScenario(request, "edge-states");

  return {
    ...phase191,
    dashboard,
    "operator-flows": operatorFlows,
    "edge-states": edgeStates,
    phase191,
  };
}

async function seedPhase241ReviewMatrix(request) {
  const response = await request.post("/__e2e__/seed/phase241-review-matrix");
  expect(
    response.ok(),
    `Phase 241 disposable review matrix seeds (HTTP ${response.status()}): ${await response.text()}`
  ).toBeTruthy();
  return response.json();
}

async function login(page, target = "/billing") {
  await page.goto(`/__e2e__/login?to=${encodeURIComponent(target)}`);
  await expect(page.locator("#main-content, main").first()).toBeVisible();
}

function allAx187Ids() {
  return [...PHASE191_HIGH_AX187_IDS, ...PHASE191_MEDIUM_AX187_IDS];
}

test.describe("Phase 257.1 selected material transitions", () => {
  const reviewEnabled = process.env.ADMIN_REVIEW_2571_BATCH === "pilot";
  const repoRoot = path.resolve(__dirname, "..", "..");
  const phase2571Dir = path.join(
    repoRoot,
    ".planning",
    "phases",
    "257.1-admin-scenario-design-review-and-coverage"
  );
  const transitionsPath = path.join(phase2571Dir, "257.1-TRANSITIONS.json");

  test.skip(!reviewEnabled, "Phase 257.1 transition proof runs only for the selected pilot batch");

  test("binds the mounted action-review dismissal and scoped return to retained evidence", () => {
    expect(fs.existsSync(transitionsPath), "the current transition manifest is required").toBeTruthy();
    const manifest = JSON.parse(fs.readFileSync(transitionsPath, "utf8"));
    const requiredIds = [
      "flow.customer-subscription-investigation::step::04::action-review",
      "flow.customer-subscription-investigation::step::12::context-return",
      "flow.customer-subscription-investigation::control::08::cancel_pending_action",
      "flow.customer-subscription-investigation::return",
    ];
    const rows = new Map((manifest.transitions || []).map((row) => [row.id, row]));

    expect(manifest.transitions).toHaveLength(82);
    for (const id of requiredIds) {
      const row = rows.get(id);
      expect(row, `${id} must be present in the current source inventory`).toBeTruthy();
      expect(row.proof?.status, `${id} must have retained mounted proof`).toBe("observed");
      expect(row.proof?.mode).toBe("mounted-interaction");
      expect(row.proof?.receipt_path).toMatch(/^evidence\/pilot\/transition-run-[^/]+\/257\.1-transition-receipt\.json$/);
      expect(row.proof?.receipt_sha256).toMatch(/^[a-f0-9]{64}$/);
    }
  });

  test("captures staged cancellation, dismissal, and scoped return with immutable resume evidence", async ({
    page,
    request,
  }) => {
    test.setTimeout(120_000);
    const crypto = require("crypto");
    const sha256 = (bytes) => crypto.createHash("sha256").update(bytes).digest("hex");
    const sourcePaths = [
      "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
      "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex",
      "accrue_admin/test/support/e2e_fixtures.ex",
      "accrue_admin/e2e/admin-page-flow-phase191.spec.js",
    ];

    expect(process.env.PHASE252_E2E_LANE, "selected transition evidence requires the owned admin-test lane").toBe("admin-test");
    expect(process.env.PHASE252_E2E_DATABASE, "launcher must name its fresh isolated database").toMatch(/^accrue_admin_test\d{8,16}$/);
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.goto("/__e2e__/health");
    const health = JSON.parse(await page.locator("body").innerText());
    expect(health, "launcher health must match this process and disposable partition").toMatchObject({
      ok: true,
      ready: true,
      nonce: process.env.PHASE252_E2E_NONCE,
      database: process.env.PHASE252_E2E_DATABASE,
      role: process.env.PHASE252_E2E_ROLE,
      address: process.env.PHASE252_E2E_ADDRESS,
      port: Number(process.env.PHASE252_E2E_PORT),
      partition: process.env.PHASE252_E2E_PARTITION,
    });
    expect(Number.isInteger(health.pid) && health.pid > 0, "health must identify the owned app process").toBeTruthy();
    const laneForThisInvocation = {
      identity: "launcher-owned admin-test",
      database: health.database,
      role: health.role,
      address: health.address,
      port: health.port,
      partition: String(health.partition),
      nonce_sha256: crypto.createHash("sha256").update(String(health.nonce)).digest("hex"),
      app_pid: Number(health.pid),
    };

    const fixtures = await seedPhase241ReviewMatrix(request);
    const repoRoot = path.resolve(__dirname, "..", "..");
    const catalogPath = path.join(phase2571Dir, "257.1-CATALOG.json");
    const catalogBytes = fs.readFileSync(catalogPath);
    const sourceDigests = Object.fromEntries(
      sourcePaths.map((sourcePath) => [sourcePath, sha256(fs.readFileSync(path.join(repoRoot, sourcePath)))])
    );
    const fixtureIds = {
      customer_id: fixtures.customer_id,
      subscription_id: fixtures.subscription_id,
    };
    const listRoute = `/billing/subscriptions?view=all&customer_id=${encodeURIComponent(fixtures.customer_id)}`;
    const inputIdentity = {
      catalog_sha256: sha256(catalogBytes),
      source_digests: sourceDigests,
      batch: "pilot",
      scenario: "flow.customer-subscription-investigation",
      fixture_profile: "phase241-review-matrix",
      fixture_ids: fixtureIds,
      list_route: listRoute,
      viewport: { width: 1280, height: 900 },
      theme: "light",
      zoom_percent: 100,
      transition_ids: [
        "flow.customer-subscription-investigation::step::04::action-review",
        "flow.customer-subscription-investigation::step::12::context-return",
        "flow.customer-subscription-investigation::control::05::open_action_drawer",
        "flow.customer-subscription-investigation::control::06::prepare_action",
        "flow.customer-subscription-investigation::control::08::cancel_pending_action",
        "flow.customer-subscription-investigation::return",
      ],
    };
    const inputSha256 = sha256(Buffer.from(JSON.stringify(inputIdentity)));
    const reviewOutput = process.env.ADMIN_REVIEW_2571_OUTPUT || "";
    if (!reviewOutput) throw new Error("ADMIN_REVIEW_2571_OUTPUT is required for selected transition proof");
    const outputBase = path.resolve(repoRoot, reviewOutput);
    const outputRelative = path.relative(phase2571Dir, outputBase);
    if (!outputRelative.startsWith(`evidence${path.sep}pilot`) || outputRelative.startsWith(`..${path.sep}`) || path.isAbsolute(outputRelative)) {
      throw new Error("ADMIN_REVIEW_2571_OUTPUT must remain in the Phase 257.1 evidence/pilot directory");
    }
    fs.mkdirSync(outputBase, { recursive: true });
    const phaseRealPath = fs.realpathSync(phase2571Dir);
    const outputRealPath = fs.realpathSync(outputBase);
    const realOutputRelative = path.relative(phaseRealPath, outputRealPath);
    if (realOutputRelative.startsWith(`..${path.sep}`) || path.isAbsolute(realOutputRelative)) {
      throw new Error("resolved transition output escapes the Phase 257.1 directory");
    }

    const resumeRunId = process.env.ADMIN_REVIEW_2571_RESUME_RUN_ID || "";
    const runId = resumeRunId || crypto.randomUUID();
    if (!/^[a-f0-9-]{36}$/.test(runId)) throw new Error("resume run ID must be a UUID");
    const runDir = path.join(outputBase, `transition-run-${runId}`);
    const manifestPath = path.join(runDir, "run-manifest.json");
    const interruptionPath = path.join(runDir, "interruption-receipt.json");
    const capturesDir = path.join(runDir, "captures");
    const progressDir = path.join(runDir, "progress");
    const resume = Boolean(resumeRunId);
    let runManifest;
    const priorCaptures = [];

    if (!resume) {
      fs.mkdirSync(runDir);
      fs.mkdirSync(capturesDir);
      fs.mkdirSync(progressDir);
      runManifest = {
        schema_version: 1,
        run_id: runId,
        status: "in_progress",
        input_sha256: inputSha256,
        input_identity: inputIdentity,
        producer: "admin-page-flow-phase191.spec.js selected pilot transition test",
        started_at: new Date().toISOString(),
        lane: laneForThisInvocation,
        fixtures: fixtureIds,
        source_digests: sourceDigests,
      };
      fs.writeFileSync(manifestPath, `${JSON.stringify(runManifest, null, 2)}\n`, { flag: "wx" });
    } else {
      const resolvedRunDir = fs.realpathSync(runDir);
      const realRunRelative = path.relative(outputRealPath, resolvedRunDir);
      if (realRunRelative.startsWith(`..${path.sep}`) || path.isAbsolute(realRunRelative)) {
        throw new Error("resumed transition run escapes evidence/pilot");
      }
      runManifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
      expect(runManifest.status, "only an incomplete run may resume").toBe("in_progress");
      expect(runManifest.run_id).toBe(runId);
      expect(runManifest.input_sha256, "resumed source, fixture, route, viewport, and theme must match").toBe(inputSha256);
      expect(runManifest.fixtures).toEqual(fixtureIds);
      expect(fs.existsSync(interruptionPath), "resume requires the retained interruption record").toBeTruthy();
      const interruption = JSON.parse(fs.readFileSync(interruptionPath, "utf8"));
      const progressRows = fs.readdirSync(progressDir)
        .filter((name) => name.endsWith(".json"))
        .sort()
        .map((file) => JSON.parse(fs.readFileSync(path.join(progressDir, file), "utf8")));
      validatePhase191ResumeInterruption(interruption, progressRows, { runId, inputSha256 });
      for (const row of progressRows) {
        const capturePath = path.resolve(phase2571Dir, row.path);
        const relativeCapture = path.relative(runDir, capturePath);
        expect(relativeCapture.startsWith(`captures${path.sep}`), "resumed capture must stay inside its run").toBeTruthy();
        const bytes = fs.readFileSync(capturePath);
        expect(sha256(bytes), `${row.id} retained image hash`).toBe(row.sha256);
        priorCaptures.push(row);
      }
      expect(priorCaptures.length, "resume must continue an actual partial capture").toBeGreaterThan(0);
    }

    const capturesById = new Map(priorCaptures.map((row) => [row.id, row]));
    async function capture(id) {
      const prior = capturesById.get(id);
      if (prior) return prior;

      // LiveView navigation restores the saved preference; reapply the explicit
      // review theme on every settled screen before retaining a new image.
      await setPhase191Theme(page, "light");
      const absolutePath = path.join(capturesDir, `${String(capturesById.size + 1).padStart(2, "0")}-${id}.png`);
      const bytes = await page.screenshot({ fullPage: true, animations: "disabled" });
      fs.writeFileSync(absolutePath, bytes, { flag: "wx" });
      const details = await page.evaluate(() => {
        const main = document.querySelector("#main-content, main");
        return {
          url: `${window.location.pathname}${window.location.search}`,
          title: document.title,
          theme: document.documentElement.dataset.theme || document.documentElement.getAttribute("data-theme"),
          viewport: { width: window.innerWidth, height: window.innerHeight, device_pixel_ratio: window.devicePixelRatio },
          active_element: {
            tag: document.activeElement?.tagName?.toLowerCase() || null,
            text: (document.activeElement?.textContent || "").trim().replace(/\s+/g, " ").slice(0, 100),
          },
          visible_summary: (main?.innerText || "").trim().replace(/\s+/g, " ").slice(0, 700),
        };
      });
      expect(details.viewport.device_pixel_ratio, "headless browser should remain at 100 percent page scale").toBe(1);
      expect(details.theme).toBe("light");
      const row = {
        id,
        path: path.relative(phase2571Dir, absolutePath).split(path.sep).join("/"),
        sha256: sha256(bytes),
        bytes: bytes.length,
        input_sha256: inputSha256,
        captured_at: new Date().toISOString(),
        lane: laneForThisInvocation,
        ...details,
      };
      const progressPath = path.join(progressDir, `capture-${String(capturesById.size + 1).padStart(3, "0")}.json`);
      fs.writeFileSync(progressPath, `${JSON.stringify(row, null, 2)}\n`, { flag: "wx" });
      capturesById.set(id, row);
      return row;
    }

    await login(page, listRoute);
    await setPhase191Theme(page, "light");
    await page.evaluate(async () => {
      if (document.fonts?.ready) await document.fonts.ready;
      await Promise.all(Array.from(document.images, (image) => image.complete ? Promise.resolve() : new Promise((resolve) => {
        image.addEventListener("load", resolve, { once: true });
        image.addEventListener("error", resolve, { once: true });
      })));
    });
    expect(await page.evaluate(() => window.innerWidth)).toBe(1280);
    await capture("subscription-collection-before");

    if (process.env.ADMIN_REVIEW_2571_INTERRUPT_AFTER === "collection-before-detail") {
      if (resume) throw new Error("an interrupted evidence run cannot be interrupted again in the resume lane");
      const partial = {
        schema_version: 1,
        status: "interrupted",
        run_id: runId,
        input_sha256: inputSha256,
        retained_capture_ids: [...capturesById.keys()],
        retained_capture_sha256: [...capturesById.values()].map((row) => ({ id: row.id, sha256: row.sha256 })),
        interruption_point: "after filtered subscription collection capture, before detail navigation",
        interrupted_at: new Date().toISOString(),
      };
      fs.writeFileSync(interruptionPath, `${JSON.stringify(partial, null, 2)}\n`, { flag: "wx" });
      expect(fs.existsSync(path.join(runDir, "run-complete.json")), "partial evidence must remain incomplete").toBeFalsy();
      return;
    }

    const subscriptionLink = page.locator(`a[href*="/billing/subscriptions/${fixtures.subscription_id}"]`).first();
    await expect(subscriptionLink, "the filtered current subscription row").toBeVisible();
    const subscriptionHref = await subscriptionLink.getAttribute("href");
    const parsedSubscriptionHref = new URL(subscriptionHref, page.url());
    const listReturn = parsedSubscriptionHref.searchParams.get("return_to");
    expect(parsedSubscriptionHref.pathname).toBe(`/billing/subscriptions/${fixtures.subscription_id}`);
    expect(listReturn).toContain(`customer_id=${encodeURIComponent(fixtures.customer_id)}`);
    expect(listReturn).toContain("view=all");
    await subscriptionLink.click();
    await expect(page).toHaveURL(new RegExp(`/billing/subscriptions/${fixtures.subscription_id}`));
    await expect(page.locator(".ax-subscription-detail-page")).toBeVisible();
    await capture("subscription-detail-before-action");

    await clickActionTrigger(page, {
      name: "subscription cancel_now",
      trigger: /Cancel immediately/i,
      preferMenu: true,
    });
    const drawer = await visibleDrawer(page, "subscription cancel_now");
    const form = drawer.locator("[data-ax-action-drawer-form]");
    await expect(form, "cancel review form").toBeVisible();
    await form.evaluate((element) => element.requestSubmit());
    const review = drawer.locator('[data-role="subscription-action-review-facts"]');
    await expect(review, "staged cancel action facts").toBeVisible();
    await expect(review).toContainText(`Subscription ID: ${fixtures.subscription_id}`);
    await expect(review).toContainText(`Customer ID: ${fixtures.customer_id}`);
    await expect(review).toContainText("Owner and active scope");
    const reviewText = await review.innerText();
    expect(reviewText).toMatch(/Current status\s+Active/);
    const confirm = drawer.locator('[data-role="confirm-action"]');
    await expect(confirm, "the separate dispatch action remains visible but untouched").toBeVisible();
    await expect(confirm).toBeEnabled();
    await capture("cancel-action-staged-review");

    await drawer.getByRole("button", { name: "Back to subscription" }).first().click();
    await expect(page.locator("#ax-overlay-root [data-presentation='drawer']").first()).toBeHidden();
    await expect(page.locator(".ax-subscription-detail-page")).toContainText("Active");
    await page.reload();
    await expect(page.locator(".ax-subscription-detail-page")).toContainText("Active");
    await expect(page).toHaveURL(new RegExp(`/billing/subscriptions/${fixtures.subscription_id}`));
    await capture("subscription-detail-after-dismiss");

    const returnLink = page.getByRole("link", { name: /^Back to (?:customer )?subscriptions$/ });
    await expect(returnLink, "source-supported return link").toBeVisible();
    const returnTrigger = (await returnLink.innerText()).trim().replace(/\s+/g, " ");
    const returnHref = await returnLink.getAttribute("href");
    const parsedReturnHref = new URL(returnHref, page.url());
    expect(parsedReturnHref.pathname).toBe("/billing/subscriptions");
    expect(parsedReturnHref.searchParams.get("customer_id")).toBe(fixtures.customer_id);
    expect(parsedReturnHref.searchParams.get("view")).toBe("all");
    await returnLink.click();
    await expect(page).toHaveURL(new RegExp("/billing/subscriptions\\?"));
    const returnedUrl = new URL(page.url());
    expect(returnedUrl.pathname).toBe("/billing/subscriptions");
    expect(returnedUrl.searchParams.get("customer_id")).toBe(fixtures.customer_id);
    expect(returnedUrl.searchParams.get("view")).toBe("all");
    await capture("subscription-collection-after-return");

    const captures = [...capturesById.values()];
    expect(captures.map((row) => row.id)).toEqual([
      "subscription-collection-before",
      "subscription-detail-before-action",
      "cancel-action-staged-review",
      "subscription-detail-after-dismiss",
      "subscription-collection-after-return",
    ]);
    const receipt = {
      schema_version: 1,
      status: "complete",
      batch: "pilot",
      scenario: "flow.customer-subscription-investigation",
      run_id: runId,
      input_sha256: inputSha256,
      catalog_sha256: inputIdentity.catalog_sha256,
      producer: "admin-page-flow-phase191.spec.js selected pilot transition test",
      captured_at: new Date().toISOString(),
      lane: laneForThisInvocation,
      lane_sessions: [...new Map(
        [runManifest.lane, laneForThisInvocation]
          .filter(Boolean)
          .map((lane) => [`${lane.database}:${lane.nonce_sha256}`, lane])
      ).values()],
      actor: {
        role: "synthetic support session created by the local E2E login route",
        authorization_result: "not assessed",
      },
      target: {
        customer_id: fixtures.customer_id,
        subscription_id: fixtures.subscription_id,
        fixture_profile: "phase241-review-matrix",
        owner_context_from_staged_review: reviewText.match(/Owner and active scope[\s\S]*?(?=\n(?:Current status|Current plan|Current charge)|$)/)?.[0] || "See staged review screenshot; exact owner assertion was visible.",
      },
      starting_context: {
        route: listRoute,
        view: "all",
        customer_id: fixtures.customer_id,
        detail_href: subscriptionHref,
        return_to: listReturn,
      },
      actions: [
        { event: "open_action_drawer", trigger: "Cancel immediately", result: "subscription action drawer opened" },
        { event: "prepare_action", trigger: "submit cancel_now review form", result: "staged current state and target facts were shown" },
        { event: "cancel_pending_action", trigger: "Back to subscription", result: "staged review cleared and detail remained Active after reload" },
        { event: "return_context", trigger: returnTrigger, result: "returned to the same customer filter and all-subscriptions view" },
      ],
      dispatch: {
        confirm_action_clicked: false,
        provider_request_sent_by_this_test: false,
        persisted_cancellation: false,
        observed_local_effect: "none; source detail reloaded with Active status after dismissal",
      },
      limits: [
        "This proves only the local mounted action staging, dismissal, unchanged local projection, and filter-preserving return in a disposable fixture database.",
        "The mounted fixture is phase241-review-matrix; its customer is not asserted equivalent to the static Riverside Dental Storybook scenario.",
        "The synthetic login session does not establish production authentication or owner authorization.",
        "No provider call, persisted billing mutation, operator comprehension, or provider outcome was observed.",
      ],
      resume_integrity: {
        resumed_from_in_progress_run: resume,
        matching_input_sha256_required: true,
        reused_prior_capture_ids: priorCaptures.map((row) => row.id),
        prior_capture_hashes_verified: priorCaptures.map((row) => ({ id: row.id, sha256: row.sha256 })),
        accepted_case_judgment_count: 0,
        case_judgment_deduplication: "transition proof is not a visual case judgment; no duplicate case row was added",
      },
      source_digests: sourceDigests,
      captures,
      source_refs: [
        { event: "open_action_drawer", handler: "SubscriptionLive.handle_event/3", path: "accrue_admin/lib/accrue_admin/live/subscription_live.ex" },
        { event: "prepare_action", handler: "SubscriptionLive.handle_event/3", path: "accrue_admin/lib/accrue_admin/live/subscription_live.ex" },
        { event: "cancel_pending_action", handler: "SubscriptionLive.handle_event/3", path: "accrue_admin/lib/accrue_admin/live/subscription_live.ex" },
        { event: "return_context", source: "ScopedPath.return_destination/5", path: "accrue_admin/lib/accrue_admin/live/subscriptions_live.ex" },
      ],
    };
    const receiptPath = path.join(runDir, "257.1-transition-receipt.json");
    const receiptBytes = Buffer.from(`${JSON.stringify(receipt, null, 2)}\n`);
    fs.writeFileSync(receiptPath, receiptBytes, { flag: "wx" });
    const completion = {
      schema_version: 1,
      status: "complete",
      run_id: runId,
      input_sha256: inputSha256,
      receipt_path: path.relative(phase2571Dir, receiptPath).split(path.sep).join("/"),
      receipt_sha256: sha256(receiptBytes),
      capture_ids: captures.map((row) => row.id),
      capture_hashes: captures.map(({ id, sha256: digest }) => ({ id, sha256: digest })),
      completed_at: new Date().toISOString(),
      resumed_from_in_progress_run: resume,
    };
    fs.writeFileSync(path.join(runDir, "run-complete.json"), `${JSON.stringify(completion, null, 2)}\n`, { flag: "wx" });
  });
});

test.describe("Phase 191 page-flow regression harness", () => {
  test("@phase241 every eligible subscription and payment-method review opens in the browser", async ({
    page,
    request,
  }) => {
    const fixtures = await seedPhase241ReviewMatrix(request);
    const actions = [
      { label: /^Change plan for subscription/i, type: "swap_plan", fields: { new_price_id: "price_phase241_review_next", proration: "none" } },
      { label: /^Cancel renewal for subscription/i, type: "cancel_at_period_end" },
      { label: /Cancel immediately/i, type: "cancel_now" },
      { label: /Comp this subscription/i, type: "comp_subscription", fields: { new_price_id: "price_phase241_comp" } },
      { label: /Pause collection/i, type: "pause", fields: { pause_behavior: "keep_as_draft" } },
      { label: /Update quantity/i, type: "update_quantity", fields: { new_quantity: "3" } },
      { label: /Add item/i, type: "add_item", fields: { new_price_id: "price_phase241_addon", new_quantity: "2", proration: "none" } },
      { label: /Update item quantity/i, type: "update_item_quantity", fields: { item_id: fixtures.subscription_item_id, new_quantity: "4", proration: "none" } },
      { label: /Remove item/i, type: "remove_item", fields: { item_id: fixtures.subscription_item_id, proration: "none" } },
    ];

    await login(page, `/billing/subscriptions/${fixtures.subscription_id}`);
    for (const action of actions) {
      await clickActionTrigger(page, {
        name: `subscription ${action.type}`,
        trigger: action.label,
        // The plan and renewal actions also have summary controls with similar
        // labels; these anchored names select the canonical action buttons.
        preferMenu: !["swap_plan", "cancel_at_period_end"].includes(action.type),
      });
      const drawer = await visibleDrawer(page, `subscription ${action.type}`);
      const form = drawer.locator("[data-ax-action-drawer-form]");
      await expect(form, `${action.type}: action-specific form`).toBeVisible();
      for (const [name, value] of Object.entries(action.fields || {})) {
        const field = form.locator(`[name="${name}"]`);
        if (name === "item_id" || name === "pause_behavior" || name === "proration") {
          await field.selectOption(value);
        } else {
          await field.fill(value);
        }
      }
      await form.evaluate((element) => element.requestSubmit());
      const review = drawer.locator('[data-role="subscription-action-review-facts"]');
      await expect(review, `${action.type}: review facts`).toBeVisible();
      await expect(review).toContainText(`Subscription ID: ${fixtures.subscription_id}`);
      await expect(review).toContainText(action.type === "swap_plan" ? "price_phase241_review_next" : /Current (?:state|status)/);
      await expect(review).toContainText(/Back to subscription|Current (?:state|status)/);
      await drawer.getByRole("button", { name: "Back to subscription" }).first().click();
      await expect(drawer.locator("[data-ax-action-drawer-form]")).toBeHidden();
    }

    await login(page, `/billing/subscriptions/${fixtures.resume_subscription_id}`);
    await clickActionTrigger(page, { name: "subscription resume", trigger: /Resume subscription/i });
    let drawer = await visibleDrawer(page, "subscription resume");
    let form = drawer.locator("[data-ax-action-drawer-form]");
    await form.evaluate((element) => element.requestSubmit());
    let review = drawer.locator('[data-role="subscription-action-review-facts"]');
    await expect(review).toBeVisible();
    await expect(drawer).toContainText("Resume subscription");
    await drawer.getByRole("button", { name: "Back to subscription" }).first().click();

    await login(page, `/billing/customers/${fixtures.customer_id}?tab=payment_methods`);
    const paymentMethods = page.locator('[data-ax-drill-section="payment-methods"]');
    await paymentMethods.locator("summary").click();
    await expect(paymentMethods).toHaveJSProperty("open", true);
    for (const [role, action, effect] of [
      ["open-set-default-payment-method", "set default", /future billing/i],
      ["open-delete-payment-method", "delete", /removes the selected payment method from the customer/i],
    ]) {
      if (!(await paymentMethods.evaluate((element) => element.open))) {
        await paymentMethods.locator("summary").click();
        await expect(paymentMethods).toHaveJSProperty("open", true);
      }
      const trigger = page.locator(`[data-role="${role}"][phx-value-payment_method_id="${fixtures.payment_method_id}"]`);
      await expect(trigger, `${action}: seeded non-default payment method control`).toBeVisible();
      await trigger.click();
      const paymentDrawer = page.locator("#customer-payment-method-action-drawer [data-ax-overlay-panel]");
      await expect(paymentDrawer, `${action}: review drawer`).toBeVisible();
      const content = paymentDrawer.locator('[data-role="payment-method-action-content"]');
      await expect(content).toContainText(fixtures.payment_method_id);
      await expect(content).toContainText("5454");
      await expect(content).toContainText(effect);
      await expect(paymentDrawer.getByRole("button", { name: "Confirm", exact: false })).toBeVisible();
      await paymentDrawer.getByRole("button", { name: "Back to customer" }).first().click();
      await expect(paymentDrawer).toBeHidden();
    }
  });

  test("AX187 source map covers owner-phase 191 rows and D-30 categories @ax187", async () => {
    const defects = loadPhase191Defects();
    const high = defects.filter((defect) => defect.severity === "high").map((defect) => defect.id).sort();
    const medium = defects.filter((defect) => defect.severity === "medium").map((defect) => defect.id).sort();
    const coverageRows = phase191CoverageRows(defects);

    expect(defects).toHaveLength(178);
    expect(high).toEqual([...PHASE191_HIGH_AX187_IDS].sort());
    expect(medium).toEqual([...PHASE191_MEDIUM_AX187_IDS].sort());
    expect(coverageRows.map((row) => row.id).sort()).toEqual(allAx187Ids().sort());

    const observedTags = new Set(
      coverageRows
        .flatMap((row) => [...(row.overlay_tags || []), ...(row.normalized_overlay_tags || [])])
        .map(normalizeTag)
        .filter(Boolean)
    );
    const evidenceSource = handoffEvidenceSource();

    for (const tag of PHASE191_HANDOFF_TAGS) {
      const normalized = normalizeTag(tag);
      const aliases = normalized === "liveview-patch-focus" ? ["live-focus"] : [];
      const observed = [normalized, ...aliases].some((candidate) => observedTags.has(candidate));
      const markers = PHASE191_HANDOFF_SOURCE_MARKERS[tag] || [tag];

      expect(observed || hasSourceMarker(evidenceSource, markers), `D-30 handoff marker ${tag}`).toBeTruthy();
    }
  });

  test("AX187-116 AX187-442 AX187-443 AX187-444 AX187-445 route every manifest page-flow through fixtures @fixtures @ax187", async ({
    request,
  }) => {
    await reset(request);
    const fixtureData = await seedPhase191Matrix(request);
    const flows = phase191PageFlows();

    expect(flows).toHaveLength(21);
    expect(PHASE191_VIEWPORTS).toHaveLength(5);
    expect(PHASE191_THEMES).toEqual(["light", "dark"]);
    expect(PHASE191_VIEWPORTS.length * PHASE191_THEMES.length * flows.length).toBe(210);
    expect(PHASE191_STATES).toEqual([
      "default-populated",
      "empty",
      "loading",
      "error",
      "permission-denied",
      "disconnected-reconnecting",
      "overflow",
      "long-content",
      "interactive-open",
    ]);

    for (const flow of flows) {
      const scenario = seedScenarioForSurface(flow);
      const route = resolvePhase191Route(flow, fixtureData);
      expect(route, `${flow.surface} route should resolve from ${scenario}`).toMatch(/^\/billing/);
      expect(route, `${flow.surface} route should not contain unresolved params`).not.toContain(":");
    }
  });

  for (const viewport of PHASE191_VIEWPORTS) {
    test(`AX187-436 AX187-437 AX187-438 AX187-439 AX187-446 AX187-447 page flows avoid clipping at required widths @responsive @scroll @copy ${viewport.name}`, async ({
      page,
      request,
    }) => {
      test.setTimeout(30_000);
      await reset(request);
      const fixtureData = await seedPhase191Matrix(request);
      await page.setViewportSize({ width: viewport.width, height: viewport.height });

      for (const theme of PHASE191_THEMES) {
        for (const flow of phase191PageFlows()) {
          await login(page, resolvePhase191Route(flow, fixtureData));
          await setPhase191Theme(page, theme);
          await assertNoHorizontalClip(page, "#main-content, main, .ax-data-table-shell, [data-role='card-list']", `${flow.surface} ${viewport.name} ${theme}`);
          await assertNoBodyFocus(page, `${flow.surface} initial focus`);

          const scrollTarget = page.locator("#main-content, main").first();
          await assertScrollReachable(scrollTarget, `${flow.surface} main content`);
          await expect(page.locator("body")).not.toContainText(GENERIC_ERROR_COPY_PATTERN);
        }
      }
    });
  }

  test("AX187-097 AX187-098 AX187-099 AX187-100 AX187-101 AX187-102 AX187-103 AX187-111 AX187-112 AX187-113 AX187-114 AX187-117 AX187-118 overlays trap focus, layer above scrims, and dismiss safely @overlay @focus @floating @ax187", async ({
    page,
    request,
  }) => {
    await reset(request);
    const fixtureData = await seedPhase191Matrix(request);

    await login(page, "/billing/dev/components?group=drawer-form");
    const drawerShell = page.locator("#grp190-drawer-form-shell");
    await expect(drawerShell).toBeVisible();
    await expect(drawerShell).toHaveAttribute("phx-hook", "Overlay");
    await expect(drawerShell).toHaveAttribute("data-focus-trap-fallback", "#grp190-drawer-form-shell-title");
    await assertFocusWithin(page, drawerShell, "drawer-form proof drawer");

    const drawerPanel = drawerShell.locator(".ax-detail-drawer");
    await assertTopPointerTarget(drawerPanel.locator(".ax-detail-drawer-header"), "drawer-form proof header");
    const drawerPrimaryAction = drawerPanel.locator("button:has-text('Save contact')");
    await drawerPrimaryAction.scrollIntoViewIfNeeded();
    await assertTopPointerTarget(drawerPrimaryAction, "drawer-form proof primary action");

    const chargeRoute = resolvePhase191Route("charge-detail", fixtureData);
    await login(page, chargeRoute);
    await clickActionTrigger(page, { name: "charge refund", trigger: /Refund charge/i });
    const chargeDrawer = await visibleDrawer(page, "charge refund", "modal");

    const refundRowsBefore = await page.locator("text=fee refunded").count();
    // Redesigned refund flow: the modal form's "Confirm refund" submit goes straight to the
    // step-up challenge (the intermediate confirm-panel review step is no longer rendered).
    const confirmRefund = chargeDrawer.locator("#charge-refund-confirm");
    await expect(confirmRefund).toBeVisible();
    await confirmRefund.focus();
    await confirmRefund.click();

    const stepUp = page.locator("#accrue-admin-step-up-dialog");
    await expect(stepUp).toBeVisible();
    await expect(stepUp).toHaveAttribute("phx-hook", "Overlay");
    await expect(stepUp).toHaveAttribute("data-focus-trap-close-event", "step_up_dismiss");
    await assertFocusWithin(page, stepUp, "charge refund step-up modal");
    await assertTopPointerTarget(stepUp.locator(".ax-step-up-modal"), "charge refund step-up panel");
    await assertTopPointerTarget(stepUp.locator('[data-role="step-up-submit"]'), "charge refund step-up submit");

    await page.keyboard.press("Escape");
    await expect(stepUp).toBeHidden();
    await assertNoBodyFocus(page, "charge refund step-up Escape restore");
    await expect(page.locator("text=fee refunded")).toHaveCount(refundRowsBefore);

    await confirmRefund.click();
    await expect(stepUp).toBeVisible();
    await page.mouse.click(2, 2);
    await expect(stepUp).toBeHidden();
    await assertNoBodyFocus(page, "charge refund step-up outside-click restore");
    await expect(page.locator("text=fee refunded")).toHaveCount(refundRowsBefore);
  });

  test("AX187-104 AX187-105 AX187-106 AX187-107 AX187-108 AX187-109 AX187-110 AX187-115 AX187-116 LiveView patch and reconnect states keep focus stable @reconnect @ax187", async ({
    page,
    request,
    context,
  }) => {
    await reset(request);
    const fixtureData = await seedPhase191Matrix(request);
    await login(page, "/billing/customers");

    // The Customers filter search field (the global-search trigger is hidden at mobile widths).
    const search = page.locator('[data-role="filter-form"] #customers-filter-q');
    await expect(search).toBeVisible();
    await search.focus();
    await page.keyboard.press("Enter");
    await assertNoBodyFocus(page, "customer filter patch focus");

    await login(page, resolvePhase191Route("charge-detail", fixtureData));
    const staleAction = page.getByRole("button", { name: "Refund charge" });
    await expect(staleAction).toBeVisible();
    await staleAction.focus();
    await page.evaluate(() => {
      window.__phase240ReplacementTemplate = document.querySelector("#accrue-admin-shell button[phx-click='open_refund_drawer']").cloneNode(true);
      const originallyDisabled = window.__phase240ReplacementTemplate.cloneNode(true);
      originallyDisabled.id = "phase240-original-disabled-control";
      originallyDisabled.disabled = true;
      originallyDisabled.setAttribute("aria-disabled", "true");
      const hiddenFixture = document.createElement("div");
      hiddenFixture.hidden = true;
      hiddenFixture.append(originallyDisabled);
      document.querySelector("#ax-overlay-root").append(hiddenFixture);
    });

    await context.setOffline(true);
    await expect(staleAction).toBeDisabled();
    await expect(page.getByText("Reconnecting… Billing actions are paused.")).toBeVisible();
    await page.evaluate(() => {
      const current = document.querySelector("#accrue-admin-shell button[phx-click='open_refund_drawer']");
      current.replaceWith(window.__phase240ReplacementTemplate);
      delete window.__phase240ReplacementTemplate;
    });
    await expect(staleAction).toBeDisabled();
    await page.evaluate(() => window.liveSocket.disconnect());

    await context.setOffline(false);
    await page.evaluate(() => window.liveSocket.connect());
    await expect(page.locator("[data-connection-status]")).toBeHidden();
    await expect(staleAction).toBeEnabled();
    await expect.poll(() => page.evaluate(() => {
      const control = document.querySelector("#phase240-original-disabled-control");
      return {
        disabled: control?.disabled,
        ariaDisabled: control?.getAttribute("aria-disabled"),
        staleDisabled: control?.getAttribute("data-stale-disabled")
      };
    })).toEqual({ disabled: true, ariaDisabled: "true", staleDisabled: null });
    await page.evaluate(() => document.querySelector("#phase240-original-disabled-control")?.parentElement.remove());
    await expect.poll(() => page.evaluate(() => document.activeElement?.tagName || "")).not.toBe("BODY");
  });

  test("browser online signal keeps staged billing action disabled until LiveView reconnects @reconnect @ax187", async ({
    page,
    request,
    context,
  }) => {
    await reset(request);
    const fixtureData = await seedPhase191Matrix(request);
    await login(page, resolvePhase191Route("charge-detail", fixtureData));

    const staleAction = page.getByRole("button", { name: "Refund charge" });
    await expect(staleAction).toBeVisible();
    await context.setOffline(true);
    await expect(page.getByText("Reconnecting… Billing actions are paused.")).toBeVisible();
    await expect(staleAction).toBeDisabled();

    await page.evaluate(() => window.dispatchEvent(new Event("online")));

    await expect(staleAction).toBeDisabled();
    await expect(page.getByText("Reconnecting… Billing actions are paused.")).toBeVisible();
  });

  test("disposable phase 240 subscription action stays busy through a single held dispatch @reconnect @ax187", async ({
    page,
    request,
    context,
  }) => {
    await reset(request);
    const fixtureData = await seedPhase191Matrix(request);
    const response = await request.post(
      `/__e2e__/phase240/hold-subscription-cancel?subscription_id=${fixtureData.subscription_id}`
    );

    expect(response.ok()).toBeTruthy();
    const hold = await response.json();
    expect(hold.operation).toBe("cancel_subscription");
    expect(hold.token).toBeTruthy();

    try {
      await login(page, resolvePhase191Route("subscription-detail", fixtureData));
      await clickActionTrigger(page, { name: "subscription cancel", trigger: /Cancel immediately/i, preferMenu: true });
      const drawer = await visibleDrawer(page, "subscription cancel");
      await drawer.locator('[data-role="cancel-now-form"]').evaluate((form) => form.requestSubmit());
      await drawer.locator('[data-role="confirm-action"]').click();

      const stepUp = page.locator("#accrue-admin-step-up-dialog");
      await expect(stepUp).toBeVisible();
      await stepUp.locator("#step-up-code").fill("123456");
      const submit = stepUp.locator('[data-role="step-up-submit"]');

      await context.setOffline(true);
      await expect(page.getByText("Reconnecting… Billing actions are paused.")).toBeVisible();
      await expect(submit).toBeDisabled();
      await page.evaluate(() => window.liveSocket.disconnect());

      // The actual transport must recover before the lifecycle owner unlocks
      // the staged operation and permits the real LiveView event.
      await context.setOffline(false);
      await page.evaluate(() => window.liveSocket.connect());
      await expect(page.locator("[data-connection-status]")).toBeHidden();
      await expect(stepUp).toBeHidden();
      const beforeDispatchResponse = await request.get(`/__e2e__/phase240/action-status?token=${hold.token}`);
      expect(beforeDispatchResponse.ok()).toBeTruthy();
      const beforeDispatch = await beforeDispatchResponse.json();
      expect(beforeDispatch.dispatch_count).toBe(0);
      expect(beforeDispatch.status).toBe("active");

      // A staged confirmation is intentionally not replayed after a real
      // LiveView rejoin; an operator must review and stage it again.
      await clickActionTrigger(page, { name: "subscription cancel", trigger: /Cancel immediately/i, preferMenu: true });
      const rejoinedDrawer = await visibleDrawer(page, "subscription cancel");
      await rejoinedDrawer.locator('[data-role="cancel-now-form"]').evaluate((form) => form.requestSubmit());
      await rejoinedDrawer.locator('[data-role="confirm-action"]').click();
      await expect(stepUp).toBeVisible();
      await stepUp.locator("#step-up-code").fill("123456");
      await expect(submit).toBeEnabled();
      await submit.click();

      await expect.poll(async () => {
        const statusResponse = await request.get(`/__e2e__/phase240/action-status?token=${hold.token}`);
        expect(statusResponse.ok()).toBeTruthy();
        return (await statusResponse.json()).dispatch_count;
      }).toBe(1);
      const statusResponse = await request.get(`/__e2e__/phase240/action-status?token=${hold.token}`);
      expect(statusResponse.ok()).toBeTruthy();
      const held = await statusResponse.json();
      expect(held.dispatch_count).toBe(1);
      expect(held.held).toBeTruthy();
      expect(held.status).toBe("active");
      expect(held.canceled_event_count).toBe(0);
      expect(held.admin_audit_count).toBe(0);
      await expect(submit).toBeDisabled();
      await expect(submit).toHaveAttribute("aria-busy", "true");
      await expect(submit.locator(":scope > .ax-button-spinner")).toBeVisible();

      // While the server is held, the real submit stays disabled and busy.
      // Releasing it completes the one authorized dispatch.
      await expect(submit).toBeDisabled();
      await expect(submit).toHaveAttribute("aria-busy", "true");
      await expect(submit.locator(":scope > .ax-button-spinner")).toBeVisible();

      const release = await request.post(`/__e2e__/phase240/release-action?token=${hold.token}`);
      expect(release.ok()).toBeTruthy();
      await expect.poll(async () => {
        const completed = await request.get(`/__e2e__/phase240/action-status?token=${hold.token}`);
        expect(completed.ok()).toBeTruthy();
        return (await completed.json()).status;
      }).toBe("canceled");
      await expect(page.getByText(/Subscription action recorded\./)).toBeVisible();
      await expect(page.getByText("Canceled", { exact: true }).first()).toBeVisible();
      await expect(stepUp).toBeHidden();
      await expect(page.locator(".ax-button-spinner")).toHaveCount(0);

      const completedResponse = await request.get(`/__e2e__/phase240/action-status?token=${hold.token}`);
      expect(completedResponse.ok()).toBeTruthy();
      const completed = await completedResponse.json();
      expect(completed.dispatch_count).toBe(1);
      expect(completed.provider_calls).toBe(1);
      expect(completed.status).toBe("canceled");
      expect(completed.canceled_event_count).toBe(1);
      expect(completed.admin_audit_count).toBe(1);
    } finally {
      await request.post(`/__e2e__/phase240/release-action?token=${hold.token}`);
    }
  });

  test("AX187-440 AX187-441 AX187-442 AX187-443 destructive confirmations name object, billing effect, scope, and audit outcome @copy @destructive @ax187", async ({
    page,
    request,
  }) => {
    await reset(request);
    const fixtureData = await seedPhase191Matrix(request);

    const invoiceRoute = resolvePhase191Route("invoice-detail", fixtureData);
    const invoiceId = invoiceRoute.split("/").pop();
    await login(page, invoiceRoute);
    await clickActionTrigger(page, { name: "invoice void", trigger: /Void invoice/i });
    const invoiceDrawer = await visibleDrawer(page, "invoice void");
    await invoiceDrawer.locator('[data-role="void-form"]').evaluate((form) => form.requestSubmit());
    let confirmPanel = invoiceDrawer.locator('[data-role="confirm-panel"]');
    await expect(confirmPanel).toBeVisible();
    await expect(confirmPanel).toContainText(new RegExp(`invoice ${invoiceId}`, "i"));
    await expect(confirmPanel).toContainText(/void|status/i);
    await expect(confirmPanel).toContainText(/admin audit row/i);

    const subscriptionRoute = resolvePhase191Route("subscription-detail", fixtureData);
    await login(page, subscriptionRoute);
    await clickActionTrigger(page, { name: "subscription cancel", trigger: /Cancel immediately/i, preferMenu: true });
    const subscriptionDrawer = await visibleDrawer(page, "subscription cancel");
    await subscriptionDrawer.locator('[data-role="cancel-now-form"]').evaluate((form) => form.requestSubmit());
    confirmPanel = subscriptionDrawer.locator('[data-role="confirm-panel"]');
    await expect(confirmPanel).toBeVisible();
    await expect(confirmPanel).toContainText(/Processor subscription ID:\s*sub_e2e_phase191_active/i);
    await expect(confirmPanel).toContainText(/current period in place/i);
    await expect(confirmPanel).toContainText(/admin audit row/i);

    const chargeRoute = resolvePhase191Route("charge-detail", fixtureData);
    await login(page, chargeRoute);
    await clickActionTrigger(page, { name: "charge refund", trigger: /Refund charge/i });
    const refundDrawer = await visibleDrawer(page, "charge refund", "modal");
    // The refund modal confirms straight into the step-up challenge; that challenge is the
    // destructive confirmation and must name the payment, the refund amount, and the effect.
    await refundDrawer.locator("#charge-refund-confirm").click();
    const refundStepUp = page.locator("#accrue-admin-step-up-dialog");
    await expect(refundStepUp).toBeVisible();
    await expect(refundStepUp).toContainText(/Payment ID\s*ch_e2e_phase191_boundary/i);
    await expect(refundStepUp).toContainText(/Refund amount\s*¥100,000/i);
    await expect(refundStepUp).toContainText(/send this refund/i);

    // Seeded deliveries are test-mode; the Webhooks list defaults to live mode, so scope to test mode.
    await login(page, "/billing/webhooks?livemode=false");
    // Bulk replay is selection-driven (h72): select rows, then the bulk-action
    // button appears, which opens the confirm panel. The old prepare-bulk-replay /
    // confirm-bulk-replay roles and the "failed or dead webhook rows" / scope /
    // audit-event copy were removed in the redesign.
    await page.locator('[data-role="toggle-all"]:visible, [data-role="toggle-all-mobile"]:visible').click();
    await page.locator('[data-role="bulk-action"]').click();
    const bulkReplayConfirm = page.locator('[data-role="bulk-replay-confirm"]');
    await expect(bulkReplayConfirm).toBeVisible();
    await expect(bulkReplayConfirm).toContainText(/Only deliveries still eligible when confirmed will be queued/i);
    await expect(bulkReplayConfirm.locator('[data-role="confirm-retry-selected"]')).toBeVisible();
  });

  test("AX187-340 AX187-341 AX187-342 AX187-343 AX187-344 AX187-345 AX187-346 AX187-347 AX187-348 AX187-349 AX187-350 AX187-351 AX187-352 AX187-353 AX187-354 AX187-355 AX187-356 AX187-357 AX187-358 AX187-359 AX187-360 AX187-361 AX187-362 AX187-363 AX187-364 AX187-365 AX187-366 AX187-367 AX187-368 AX187-369 AX187-370 AX187-371 AX187-372 AX187-373 AX187-374 AX187-375 AX187-376 AX187-377 AX187-378 AX187-379 AX187-380 AX187-381 AX187-382 AX187-383 AX187-384 AX187-385 AX187-386 AX187-387 AX187-388 AX187-389 AX187-390 AX187-391 AX187-392 AX187-393 AX187-394 AX187-395 AX187-396 AX187-397 AX187-398 AX187-399 AX187-400 AX187-401 AX187-402 AX187-403 AX187-404 AX187-405 AX187-406 AX187-407 AX187-408 AX187-409 AX187-410 AX187-411 AX187-412 AX187-413 AX187-414 AX187-415 AX187-416 AX187-417 AX187-418 AX187-419 AX187-420 AX187-421 AX187-422 AX187-423 AX187-424 AX187-425 AX187-426 AX187-427 AX187-428 AX187-429 AX187-430 AX187-431 AX187-432 AX187-433 AX187-434 AX187-435 AX187-440 AX187-441 AX187-442 AX187-443 state copy is recoverable and object-specific @copy @fixtures @ax187", async ({
    page,
    request,
  }) => {
    await reset(request);
    const fixtureData = await seedPhase191Matrix(request);

    // Customers has no status filter (io6); drive the filtered empty/recovery
    // state via a no-match q so the DataTable empty-state renders.
    await login(page, "/billing/customers?q=zzz-no-such-customer-xyz");
    await expect(page.locator("body")).toContainText(COPY_RECOVERY_PATTERN);

    await login(page, resolvePhase191Route("subscription-detail", fixtureData));
    await expect(page.locator("body")).toContainText(/subscription|billing schedule|owner scope/i);

    await login(page, "/billing/webhooks");
    await expect(page.locator("body")).not.toContainText(/\bare you sure\?\b|\boops\b|request failed|something failed/i);
    await expect(page.locator("body")).toContainText(/webhook|event|owner scope|Retry|Replay webhook/i);
  });

  test("@phase242 coupon, promotion-code, and Connect routes retain exact relationships and fee review target", async ({
    page,
    request,
  }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "catalog and Connect consumer flow runs once");

    await reset(request);
    const fixtures = await seedPhase191Matrix(request);

    await login(page, `/billing/coupons/${fixtures.phase191_coupon_id}`);
    await expect(page.locator("main")).toContainText(/coupon_e2e_phase191/i);
    // The coupon lists its own promotion codes inline; each row links to the exact code and carries
    // a return_to that points back at the coupon-scoped child-code list.
    const couponCodes = page.locator('[data-ax-drill-section="promotion-codes"]');
    const seededCode = couponCodes.locator(`a[href^="/billing/promotion-codes/${fixtures.phase191_promo_code_id}"]`).first();
    await expect(seededCode, "coupon lists the exact seeded promotion code").toBeVisible();
    const codeHref = new URL(await seededCode.getAttribute("href"), page.url());
    const childList = new URL(codeHref.searchParams.get("return_to"), page.url());
    expect(childList.pathname).toBe("/billing/promotion-codes");
    expect(childList.searchParams.get("coupon_id")).toBe(fixtures.phase191_coupon_id);
    // The coupon-scoped child-code list contains the exact seeded code.
    await page.goto(childList.pathname + childList.search);
    const code = page.locator(`a[href^="/billing/promotion-codes/${fixtures.phase191_promo_code_id}"]`).first();
    await expect(code, "the filtered child list contains the exact seeded code").toBeVisible();
    await code.click();
    await expect(page).toHaveURL(new RegExp(`/billing/promotion-codes/${fixtures.phase191_promo_code_id}`));
    await expect(page.locator(`a[href^="/billing/coupons/${fixtures.phase191_coupon_id}"]`).first()).toBeVisible();

    await login(page, `/billing/connect/${fixtures.phase191_connect_account_id}`);
    await expect(page.locator("main")).toContainText(/Last stored Stripe snapshot readiness/);
    await expect(page.locator("main")).toContainText(/Local platform fee override/);
    const editFee = page.getByRole("button", { name: "Change platform fee override for acct_e2e_phase191" });
    await editFee.focus();
    await page.keyboard.press("Enter");
    const drawer = page.locator("#connect-platform-fee-drawer");
    await expect(drawer).toBeVisible();
    await expect(drawer).toContainText("acct_e2e_phase191");
    await expect(drawer.getByRole("button", { name: "Close" })).toBeFocused();
    // 254-12: the drawer body scrolls on its own, so it is a labelled focusable region (axe
    // scrollable-region-focusable) and the next tab stop after Close; the first field follows it.
    await page.keyboard.press("Tab");
    await expect(drawer.getByRole("region")).toBeFocused();
    await page.keyboard.press("Tab");
    const percent = drawer.locator('input[name="override[percent]"]');
    await expect(percent).toBeFocused();
    await percent.fill("invalid");
    await expect(drawer).toContainText(/invalid|must be|percentage/i);
    await percent.fill("2.5");
    await expect(drawer).toContainText(/2\.5%/);
    await page.keyboard.press("Escape");
    await expect(drawer).toBeHidden();
    await expect(editFee).toBeFocused();
  });
});
