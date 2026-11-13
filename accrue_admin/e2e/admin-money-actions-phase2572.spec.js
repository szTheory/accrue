const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { test, expect } = require("@playwright/test");
const AxeBuilder = require("@axe-core/playwright").default;
const { assertStorybookAssetsLoaded, setSettledThemeForScan } = require("./phase200-storybook-helpers.js");

const repoRoot = path.resolve(__dirname, "..", "..");
const phaseDir = path.join(repoRoot, ".planning", "phases", "257.2-admin-shared-pattern-remediation");
const phase2571Dir = path.join(repoRoot, ".planning", "phases", "257.1-admin-scenario-design-review-and-coverage");
const casesPath = path.join(phaseDir, "257.2-CASES.json");
const evidencePath = path.join(phaseDir, "257.2-EVIDENCE.json");
const mode = process.env.ADMIN_REMEDIATION_2572_MODE;
const slice = process.env.ADMIN_REMEDIATION_2572_SLICE || "all";
const diagnosticCaseIds = (process.env.ADMIN_REMEDIATION_2572_CASE_IDS || process.env.ADMIN_REMEDIATION_2572_CASE_ID || "")
  .split(",").map((id) => id.trim()).filter(Boolean);
const selectionFilter = diagnosticCaseIds.length ? diagnosticCaseIds.join(",") : null;
const screenshotRegion = "source-bound-full-viewport-after-state-scroll";
const productionContainerSelector = ".ax-page within selected catalog entry (fallback to the entry itself)";

const widths = [
  { name: "embedded-320", viewport: 1280, container: 320 },
  { name: "embedded-321", viewport: 1280, container: 321 },
  { name: "viewport-1280", viewport: 1280, container: null },
  { name: "viewport-320", viewport: 320, container: null },
  { name: "viewport-321", viewport: 321, container: null },
];

const statesByEntry = {
  "screen.payment.detail": [
    "review_refund", "awaiting_step_up", "dispatching", "result_confirmed",
    "result_pending", "result_failed", "result_unconfirmed",
  ],
  "screen.subscription.detail": [
    "review_cancel_now", "awaiting_step_up", "dispatching", "result_confirmed",
    "result_pending", "result_failed", "result_unconfirmed",
  ],
  "screen.invoice.detail": ["action_review", "step_up"],
};

const sourcePathsByEntry = {
  "screen.payment.detail": [
    "accrue_admin/lib/accrue_admin/router.ex",
    "accrue_admin/lib/accrue_admin/live/charge_live.ex",
    "accrue_admin/lib/accrue_admin/copy.ex",
    "accrue_admin/lib/accrue_admin/components/overlay.ex",
    "accrue_admin/lib/accrue_admin/components/step_up_auth_modal.ex",
    "accrue_admin/storybook/_support/payment_page_scenarios.ex",
    "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
    "accrue_admin/storybook/_support/admin_catalog_story.ex",
    "storybook/pages/payment.story.exs",
    "storybook/pages/billing_records.story.exs",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/assets/css/theme.css",
  ],
  "screen.subscription.detail": [
    "accrue_admin/lib/accrue_admin/router.ex",
    "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
    "accrue_admin/lib/accrue_admin/copy.ex",
    "accrue_admin/lib/accrue_admin/copy/subscription.ex",
    "accrue_admin/lib/accrue_admin/components/overlay.ex",
    "accrue_admin/lib/accrue_admin/components/step_up_auth_modal.ex",
    "accrue_admin/storybook/_support/subscription_page_scenarios.ex",
    "accrue_admin/storybook/_support/admin_catalog_story.ex",
    "storybook/pages/subscription.story.exs",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/assets/css/theme.css",
  ],
  "screen.invoice.detail": [
    "accrue_admin/lib/accrue_admin/router.ex",
    "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
    "accrue_admin/lib/accrue_admin/copy.ex",
    "accrue_admin/lib/accrue_admin/copy/invoice.ex",
    "accrue_admin/lib/accrue_admin/components/overlay.ex",
    "accrue_admin/lib/accrue_admin/components/step_up_auth_modal.ex",
    "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
    "accrue_admin/storybook/_support/admin_catalog_story.ex",
    "storybook/pages/billing_records.story.exs",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/assets/css/theme.css",
  ],
};

const wrapperByEntry = {
  "screen.payment.detail": "storybook/pages/billing_records.story.exs",
  "screen.subscription.detail": "storybook/pages/subscription.story.exs",
  "screen.invoice.detail": "storybook/pages/billing_records.story.exs",
};

const routeByEntry = {
  "screen.payment.detail": "/billing/dev/storybook/pages/billing_records",
  "screen.subscription.detail": "/billing/dev/storybook/pages/subscription",
  "screen.invoice.detail": "/billing/dev/storybook/pages/billing_records",
};

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

function readJson(file) {
  return JSON.parse(fs.readFileSync(file, "utf8"));
}

function jsonPointerIndex(rows, key, value) {
  const index = rows.findIndex((row) => row?.[key] === value);
  if (index < 0) throw new Error(`Source row not found: ${key}=${value}`);
  return index;
}

function stateParts(bareCaseId) {
  const [entryId, state, theme, width, ...extra] = bareCaseId.split("::");
  if (extra.length || !entryId || !state || !theme || !width) {
    throw new Error(`Malformed exact source case ID: ${bareCaseId}`);
  }
  return { entryId, state, theme, width };
}

function caseRoute(entryId, state) {
  const tab = entryId === "screen.payment.detail"
    ? `payment_detail_${state}`
    : entryId === "screen.invoice.detail"
      ? `invoice_detail_${state}`
      : state;
  return `${routeByEntry[entryId]}?tab=${encodeURIComponent(tab)}`;
}

function sourceLedgerPath(name) {
  const absolute = path.resolve(phase2571Dir, name);
  if (!absolute.startsWith(`${phase2571Dir}${path.sep}`)) throw new Error(`Source path escapes Phase 257.1: ${name}`);
  return absolute;
}

function currentSourceDigests(relativePaths) {
  return relativePaths.map((relative) => {
    const absolute = path.resolve(repoRoot, relative);
    if (!absolute.startsWith(`${repoRoot}${path.sep}`) || !fs.existsSync(absolute)) {
      throw new Error(`Required source is missing or outside the repository: ${relative}`);
    }
    return { path: relative, sha256: sha256(fs.readFileSync(absolute)) };
  });
}

function parseSelectedCases() {
  const remediationPath = path.join(phase2571Dir, "257.1-REMEDIATION.json");
  const batchesPath = path.join(phase2571Dir, "257.1-BATCHES.json");
  const reviewPath = path.join(phase2571Dir, "257.1-REVIEW-LEDGER.json");
  const billingPath = path.join(phase2571Dir, "257.1-BILLING-RECORDS-LEDGER.json");
  const subscriptionsPath = path.join(phase2571Dir, "257.1-CUSTOMER-SUBSCRIPTION-LEDGER.json");
  const remediation = readJson(remediationPath);
  const batches = readJson(batchesPath);
  const review = readJson(reviewPath);
  const billing = readJson(billingPath);
  const subscriptions = readJson(subscriptionsPath);
  const aggregatePath = sourceLedgerPath(remediation.source_aggregate_path);
  const aggregateHash = sha256(fs.readFileSync(aggregatePath));
  if (aggregateHash !== remediation.source_aggregate_sha256) {
    throw new Error("Phase 257.1 aggregate review-ledger hash no longer matches its immutable manifest.");
  }

  const selectedIds = remediation.primary_257_2_batch?.source_case_ids;
  if (!Array.isArray(selectedIds) || selectedIds.length !== 140 || new Set(selectedIds).size !== 140) {
    throw new Error("Phase 257.1 selected batch must contain 140 unique verbatim source case IDs.");
  }
  const expectedSelection = new Map([
    ["billing-records", { entry: "screen.payment.detail", states: statesByEntry["screen.payment.detail"] }],
    ["customer-subscription", { entry: "screen.subscription.detail", states: statesByEntry["screen.subscription.detail"] }],
  ]);
  const paymentIds = selectedIds.filter((id) => id.startsWith("billing-records::"));
  const subscriptionIds = selectedIds.filter((id) => id.startsWith("customer-subscription::"));
  if (paymentIds.length !== 70 || subscriptionIds.length !== 70 || paymentIds.length + subscriptionIds.length !== selectedIds.length) {
    throw new Error("The selected Phase 257.1 batch must contain exactly 70 payment and 70 subscription case IDs.");
  }

  const ledgerByPath = {
    "257.1-BILLING-RECORDS-LEDGER.json": billing,
    "257.1-CUSTOMER-SUBSCRIPTION-LEDGER.json": subscriptions,
  };
  const ledgerPathByBatch = {
    "billing-records": "257.1-BILLING-RECORDS-LEDGER.json",
    "customer-subscription": "257.1-CUSTOMER-SUBSCRIPTION-LEDGER.json",
  };
  const cases = [];
  for (const sourceCaseId of selectedIds) {
    const delimiter = sourceCaseId.indexOf("::");
    const batchId = sourceCaseId.slice(0, delimiter);
    const spec = expectedSelection.get(batchId);
    if (!spec || delimiter < 0) throw new Error(`Unexpected source batch or delimiter: ${sourceCaseId}`);
    const bareCaseId = sourceCaseId.slice(delimiter + 2);
    const parts = stateParts(bareCaseId);
    if (parts.entryId !== spec.entry || !spec.states.includes(parts.state) || !["light", "dark"].includes(parts.theme) || !widths.some((item) => item.name === parts.width)) {
      throw new Error(`Selected row is outside the exact approved state/theme/width set: ${sourceCaseId}`);
    }
    const reviewIndex = jsonPointerIndex(review.cases, "canonical_case_id", sourceCaseId);
    const reviewRow = review.cases[reviewIndex];
    const sourceArtifact = ledgerPathByBatch[batchId];
    const sourceLedger = ledgerByPath[sourceArtifact];
    const sourceLedgerAbsolute = sourceLedgerPath(sourceArtifact);
    const sourceLedgerHash = sha256(fs.readFileSync(sourceLedgerAbsolute));
    if (reviewRow.source_ledger_path !== sourceArtifact || reviewRow.source_ledger_sha256 !== sourceLedgerHash) {
      throw new Error(`Source ledger identity changed for ${sourceCaseId}`);
    }
    const sourceIndex = jsonPointerIndex(sourceLedger.cases, "case_id", reviewRow.source_record_pointer?.value);
    if (reviewRow.source_record_pointer?.array !== "cases" || reviewRow.source_record_pointer?.key !== "case_id") {
      throw new Error(`Malformed source pointer for ${sourceCaseId}`);
    }
    const sourceRow = sourceLedger.cases[sourceIndex];
    const priorCapture = reviewRow.capture;
    if (!priorCapture?.path || !priorCapture?.sha256 || !priorCapture?.source_paths) {
      throw new Error(`Prior source-bound capture is incomplete for ${sourceCaseId}`);
    }
    const priorImage = path.resolve(phase2571Dir, priorCapture.path);
    if (!priorImage.startsWith(`${phase2571Dir}${path.sep}`) || !fs.existsSync(priorImage)) {
      throw new Error(`Prior capture is absent or escapes Phase 257.1 for ${sourceCaseId}`);
    }
    if (sha256(fs.readFileSync(priorImage)) !== priorCapture.sha256) {
      throw new Error(`Prior capture hash mismatch for ${sourceCaseId}`);
    }
    const identity = stateParts(sourceRow.case_id);
    if (identity.entryId !== parts.entryId || identity.state !== parts.state || identity.theme !== parts.theme || identity.width !== parts.width) {
      throw new Error(`Source pointer does not resolve to the exact state identity for ${sourceCaseId}`);
    }
    const sourceJsonPointer = `/cases/${sourceIndex}`;
    cases.push(makeCase({
      sourceCaseId,
      batchId,
      bareCaseId,
      canonicalCaseId: sourceCaseId,
      sourceArtifact,
      sourceArtifactHash: sourceLedgerHash,
      sourceIndex,
      sourceJsonPointer,
      sourceRecordPointer: reviewRow.source_record_pointer,
      sourceRow,
      reviewRow,
      priorCapture,
      parts,
    }));
  }

  const invoiceRows = billing.cases.filter((row) =>
    row.entry_id === "screen.invoice.detail" && ["action_review", "step_up"].includes(row.state)
  );
  if (invoiceRows.length !== 20 || new Set(invoiceRows.map((row) => row.case_id)).size !== 20) {
    throw new Error("Invoice source matrix must contain exactly 20 unique action_review/step_up rows.");
  }
  const invoiceCounts = Object.fromEntries(["action_review", "step_up"].map((state) => [state, invoiceRows.filter((row) => row.state === state).length]));
  if (invoiceCounts.action_review !== 10 || invoiceCounts.step_up !== 10) {
    throw new Error(`Invoice state cardinality mismatch: ${JSON.stringify(invoiceCounts)}`);
  }
  for (const sourceRow of invoiceRows) {
    const bareCaseId = sourceRow.case_id;
    const parts = stateParts(bareCaseId);
    const canonicalCaseId = `billing-records::${bareCaseId}`;
    const reviewIndex = jsonPointerIndex(review.cases, "canonical_case_id", canonicalCaseId);
    const reviewRow = review.cases[reviewIndex];
    const sourceIndex = jsonPointerIndex(billing.cases, "case_id", bareCaseId);
    const sourceArtifactHash = sha256(fs.readFileSync(billingPath));
    if (reviewRow.source_ledger_path !== "257.1-BILLING-RECORDS-LEDGER.json" || reviewRow.source_ledger_sha256 !== sourceArtifactHash) {
      throw new Error(`Invoice source ledger identity changed for ${bareCaseId}`);
    }
    const priorCapture = reviewRow.capture;
    if (!priorCapture?.path || !priorCapture?.sha256 || !priorCapture?.source_paths) {
      throw new Error(`Prior invoice capture is incomplete for ${bareCaseId}`);
    }
    const priorImage = path.resolve(phase2571Dir, priorCapture.path);
    if (!priorImage.startsWith(`${phase2571Dir}${path.sep}`) || !fs.existsSync(priorImage) || sha256(fs.readFileSync(priorImage)) !== priorCapture.sha256) {
      throw new Error(`Prior invoice capture is missing or has a hash mismatch for ${bareCaseId}`);
    }
    cases.push(makeCase({
      sourceCaseId: bareCaseId,
      batchId: "billing-records",
      bareCaseId,
      canonicalCaseId,
      sourceArtifact: "257.1-BILLING-RECORDS-LEDGER.json",
      sourceArtifactHash,
      sourceIndex,
      sourceJsonPointer: `/cases/${sourceIndex}`,
      sourceRecordPointer: { array: "cases", key: "case_id", value: bareCaseId },
      sourceRow,
      reviewRow,
      priorCapture,
      parts,
    }));
  }

  const canonicalIds = cases.map((row) => row.canonical_case_id);
  if (cases.length !== 160 || new Set(canonicalIds).size !== 160) {
    throw new Error(`Expected a bijective 160-row case crosswalk, got ${cases.length} rows / ${new Set(canonicalIds).size} unique canonical IDs.`);
  }
  const counts = Object.fromEntries(["screen.payment.detail", "screen.subscription.detail", "screen.invoice.detail"].map((entryId) =>
    [entryId, cases.filter((row) => row.entry_id === entryId).length]
  ));
  if (counts["screen.payment.detail"] !== 70 || counts["screen.subscription.detail"] !== 70 || counts["screen.invoice.detail"] !== 20) {
    throw new Error(`Crosswalk cardinality mismatch: ${JSON.stringify(counts)}`);
  }
  cases.sort((left, right) => left.canonical_case_id.localeCompare(right.canonical_case_id));
  return {
    schema_version: 1,
    artifact_kind: "phase-257.2-exact-case-crosswalk",
    selected_from: "257.1-REMEDIATION.json#/primary_257_2_batch/source_case_ids",
    aggregate_source: {
      path: path.relative(phaseDir, aggregatePath).replaceAll(path.sep, "/"),
      sha256: aggregateHash,
    },
    immutable_source_ledgers: {
      billing_records: { path: "257.1-BILLING-RECORDS-LEDGER.json", sha256: sha256(fs.readFileSync(billingPath)) },
      customer_subscriptions: { path: "257.1-CUSTOMER-SUBSCRIPTION-LEDGER.json", sha256: sha256(fs.readFileSync(subscriptionsPath)) },
    },
    counts,
    cases,
  };
}

function makeCase(input) {
  const { entryId, state, theme, width } = input.parts;
  const priorCapture = input.priorCapture;
  const production = {
    "screen.payment.detail": {
      renderer: "AccrueAdmin.Live.ChargeLive.payment_page/1",
      renderer_path: "accrue_admin/lib/accrue_admin/live/charge_live.ex",
      scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios",
      scenario_provider_path: "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
      scenario: `screen.payment.detail/${state}`,
    },
    "screen.subscription.detail": {
      renderer: "AccrueAdmin.Live.SubscriptionLive.subscription_page/1",
      renderer_path: "accrue_admin/lib/accrue_admin/live/subscription_live.ex",
      scenario_provider: "AccrueAdmin.Storybook.SubscriptionPageScenarios",
      scenario_provider_path: "accrue_admin/storybook/_support/subscription_page_scenarios.ex",
      scenario: `screen.subscription.detail/${state}`,
    },
    "screen.invoice.detail": {
      renderer: "AccrueAdmin.Live.InvoiceLive.render/1",
      renderer_path: "accrue_admin/lib/accrue_admin/live/invoice_live.ex",
      scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios",
      scenario_provider_path: "accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex",
      scenario: `screen.invoice.detail/${state}`,
    },
  }[entryId];
  const priorRoute = new URL(priorCapture.route);
  const route = caseRoute(entryId, state);
  const tab = new URLSearchParams(route.split("?")[1]).get("tab");
  if (priorRoute.pathname !== route.split("?")[0] || priorRoute.searchParams.get("tab") !== tab || priorCapture.scenario !== production.scenario) {
    throw new Error(`The prior capture does not resolve through the current root Storybook wrapper for ${input.sourceCaseId}`);
  }
  const rootWidth = widths.find((item) => item.name === width);
  return {
    source_case_id: input.sourceCaseId,
    source_artifact: input.sourceArtifact,
    source_artifact_sha256: input.sourceArtifactHash,
    source_json_pointer: input.sourceJsonPointer,
    source_record_pointer: input.sourceRecordPointer,
    batch_id: input.batchId,
    bare_case_id: input.bareCaseId,
    canonical_case_id: input.canonicalCaseId,
    entry_id: entryId,
    job: entryId === "screen.payment.detail"
      ? "flow.payment-investigation"
      : entryId === "screen.subscription.detail"
        ? "flow.customer-subscription-investigation"
        : "flow.invoice-investigation",
    state,
    theme,
    width,
    resolved_root_wrapper: wrapperByEntry[entryId],
    source_story_refs: input.sourceRow.story_refs || [],
    production_renderer: production.renderer,
    production_renderer_path: production.renderer_path,
    scenario_provider: production.scenario_provider,
    scenario_provider_path: production.scenario_provider_path,
    scenario: production.scenario,
    route_path: route,
    viewport_css_px: rootWidth.viewport,
    requested_container_css_px: rootWidth.container,
    expected_container_css_px: priorCapture.container_css_px,
    zoom: priorCapture.zoom,
    brand_profile: priorCapture.presentation_scope?.profile || "accrue",
    prior_capture: {
      artifact: "257.1-REVIEW-LEDGER.json",
      path: input.priorCapture.path,
      sha256: input.priorCapture.sha256,
      route_path: `${priorRoute.pathname}${priorRoute.search}`,
      scenario: input.priorCapture.scenario,
      viewport_css_px: input.priorCapture.viewport_css_px,
      container_css_px: input.priorCapture.container_css_px,
      theme: input.priorCapture.theme,
      zoom: input.priorCapture.zoom,
      source_sha256: input.priorCapture.source_sha256,
      source_paths: input.priorCapture.source_paths,
      fixture_identity: input.priorCapture.fixture_identity,
      renderer_identity: input.priorCapture.renderer_identity,
      presentation_scope: input.priorCapture.presentation_scope,
    },
    source_paths_for_phase_257_2_capture: sourcePathsByEntry[entryId],
  };
}

function stable(value) {
  if (Array.isArray(value)) return value.map(stable);
  if (value && typeof value === "object") {
    return Object.fromEntries(Object.keys(value).sort().map((key) => [key, stable(value[key])]));
  }
  return value;
}

function ensureCaseIndex() {
  const generated = parseSelectedCases();
  const generatedText = `${JSON.stringify(generated, null, 2)}\n`;
  if (fs.existsSync(casesPath)) {
    const stored = readJson(casesPath);
    if (JSON.stringify(stable(stored)) !== JSON.stringify(stable(generated))) {
      throw new Error("Existing 257.2-CASES.json differs from the exact source-bound selection; it will not be overwritten.");
    }
    return { value: stored, sha256: sha256(fs.readFileSync(casesPath)) };
  }
  fs.mkdirSync(phaseDir, { recursive: true });
  fs.writeFileSync(casesPath, generatedText, { flag: "wx" });
  return { value: generated, sha256: sha256(Buffer.from(generatedText)) };
}

function readCaseIndex() {
  if (!fs.existsSync(casesPath)) throw new Error("Run the source-bound baseline first; 257.2-CASES.json is missing.");
  const value = readJson(casesPath);
  const actualHash = sha256(fs.readFileSync(casesPath));
  const current = parseSelectedCases();
  if (JSON.stringify(stable(value)) !== JSON.stringify(stable(current))) {
    throw new Error("257.2-CASES.json no longer matches the immutable Phase 257.1 selection.");
  }
  return { value, sha256: actualHash };
}

function validateInvocation() {
  if (!["before", "after", "mounted"].includes(mode)) throw new Error("Set ADMIN_REMEDIATION_2572_MODE=before, after, or mounted.");
  const legacy = Object.keys(process.env).filter((name) => name.startsWith("ADMIN_REVIEW_2571_"));
  if (legacy.length) throw new Error(`Legacy Phase 257.1 browser variables must be unset: ${legacy.join(", ")}`);
  if (process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE !== "accrue") {
    throw new Error("Phase 257.2 rendered review must start with ACCRUE_ADMIN_E2E_BRAND_PROFILE=accrue.");
  }
  for (const name of ["PHASE252_E2E_NONCE", "PHASE252_E2E_DATABASE", "PHASE252_E2E_ROLE", "PHASE252_E2E_PARTITION"]) {
    if (!process.env[name]) throw new Error(`Phase 252 owned runtime identity is missing ${name}.`);
  }
}

async function assertOwnedServer(page) {
  const response = await page.request.get("/__e2e__/health");
  expect(response.status(), "Phase 252 owned E2E health endpoint responds").toBe(200);
  const health = await response.json();
  expect(health.ok).toBe(true);
  expect(health.ready).toBe(true);
  expect(health.nonce).toBe(process.env.PHASE252_E2E_NONCE);
  expect(health.database).toBe(process.env.PHASE252_E2E_DATABASE);
  expect(health.role).toBe(process.env.PHASE252_E2E_ROLE);
  expect(String(health.partition)).toBe(String(process.env.PHASE252_E2E_PARTITION));
  if (process.env.PHASE252_E2E_PORT) expect(Number(health.port)).toBe(Number(process.env.PHASE252_E2E_PORT));
  return health;
}

async function seedStorybook(page) {
  await page.goto("/__e2e__/health");
  const result = await page.evaluate(async () => {
    const response = await fetch("/__e2e__/seed/admin-catalog-storybook", { method: "POST" });
    return { status: response.status, body: await response.json() };
  });
  expect(result.status, "The phase-owned deterministic Storybook seed succeeds").toBe(200);
}

async function seedMountedScenario(page, scenario) {
  const response = await page.request.post(`/__e2e__/seed/${scenario}`);
  expect(response.ok(), `The owned disposable ${scenario} fixture seeds successfully`).toBeTruthy();
  return response.json();
}

async function login(page, target = "/billing") {
  await page.goto(`/__e2e__/login?to=${encodeURIComponent(target)}`);
  await expect(page.locator("#main-content, main").first()).toBeVisible();
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, { timeout: 15_000 });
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

async function visibleDrawer(page, label) {
  const drawer = page.locator("#ax-overlay-root [data-presentation='drawer']").first();
  await expect(drawer, `${label}: drawer`).toBeVisible();
  return drawer;
}

async function expectFocusWithin(page, selector) {
  await expect.poll(
    () => page.evaluate((value) => {
      const root = document.querySelector(value);
      return Boolean(root && document.activeElement && root.contains(document.activeElement));
    }, selector),
    { message: `keyboard focus remains inside ${selector}`, timeout: 5_000 },
  ).toBe(true);
}

async function expectReturnRoute(page, label, expectedPath, expectedQuery) {
  const link = page.getByRole("link", { name: label });
  await expect(link, "the source-supported return link remains visible").toBeVisible();
  const href = await link.getAttribute("href");
  const target = new URL(href, page.url());
  expect(target.pathname).toBe(expectedPath);
  for (const [key, value] of Object.entries(expectedQuery)) expect(target.searchParams.get(key)).toBe(value);
  await link.click();
  await expect.poll(() => {
    const url = new URL(page.url());
    return url.pathname === expectedPath && Object.entries(expectedQuery).every(([key, value]) => url.searchParams.get(key) === value);
  }).toBe(true);
}

function caseSelector(row) {
  return `[data-catalog-entry="${row.entry_id}"][data-catalog-state="${row.state}"]`;
}

function reviewRegionSelector(row) {
  if (row.entry_id === "screen.payment.detail") {
    if (["review_refund", "dispatching"].includes(row.state)) return "#ax-overlay-root .ax-detail-drawer";
    if (row.state === "awaiting_step_up") return "#ax-overlay-root .ax-step-up-modal";
    if (["result_confirmed", "result_pending", "result_failed", "result_unconfirmed"].includes(row.state)) {
      return mode === "after" ? '[data-role="refund-outcome"]' : '.ax-flash-group[aria-label="Notifications"]';
    }
    return '.ax-flash-group[aria-label="Notifications"]';
  }
  if (row.entry_id === "screen.subscription.detail") {
    if (row.state === "awaiting_step_up") return "#ax-overlay-root .ax-step-up-modal";
    if (["review_cancel_now", "dispatching"].includes(row.state)) return "#ax-overlay-root .ax-detail-drawer";
    return '[data-role="subscription-action-result"]';
  }
  return row.state === "step_up"
    ? "#ax-overlay-root .ax-step-up-modal"
    : "#ax-overlay-root .ax-detail-drawer";
}

async function settleCase(page, row) {
  const step = (name) => console.log(`${new Date().toISOString()} [Phase 257.2] ${row.canonical_case_id} :: ${name}`);
  step("viewport:start");
  await page.setViewportSize({ width: row.viewport_css_px, height: 900 });
  step("viewport:ready");
  await page.emulateMedia({ reducedMotion: "reduce" });
  const route = new URL(row.route_path, "http://127.0.0.1");
  const current = page.url() ? new URL(page.url()) : null;
  if (!current || current.pathname !== route.pathname || current.search !== route.search) {
    step("navigation:start");
    await page.goto(row.route_path);
    step("navigation:ready");
  }
  const selector = caseSelector(row);
  step("storybook-entry:start");
  await page.waitForFunction((value) => document.querySelector(value) !== null, selector, { timeout: 15_000 });
  await page.waitForFunction(() => document.querySelector(".phx-connected") !== null, undefined, { timeout: 15_000 });
  step("storybook-entry:ready");
  step("theme:start");
  await setSettledThemeForScan(page, row.theme);
  step("theme:ready");
  const target = page.locator(selector);
  await expect(target, `${row.canonical_case_id} has exactly one visible production-rendered catalog entry`).toHaveCount(1);
  await expect(target).toBeVisible();
  step("container:start");
  await target.evaluate((element, requestedWidth) => {
    const root = element.matches(".ax-page") ? element : element.querySelector(".ax-page") || element;
    if (requestedWidth) {
      root.style.inlineSize = `${requestedWidth}px`;
      root.style.maxInlineSize = `${requestedWidth}px`;
      root.style.marginInlineStart = "0";
      root.style.boxSizing = "border-box";
    } else {
      root.style.inlineSize = "";
      root.style.maxInlineSize = "";
      root.style.marginInlineStart = "";
      root.style.boxSizing = "";
    }
  }, row.requested_container_css_px);
  step("container:ready");
  step("fonts-and-images:start");
  await page.evaluate(async () => {
    if (document.fonts?.ready) await document.fonts.ready;
    await Promise.all([...document.images].map((image) => image.complete
      ? Promise.resolve()
      : new Promise((resolve) => {
          image.addEventListener("load", resolve, { once: true });
          image.addEventListener("error", resolve, { once: true });
        })));
    await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
  });
  step("fonts-and-images:ready");
  step("storybook-assets:start");
  await assertStorybookAssetsLoaded(page, row.route_path);
  step("storybook-assets:ready");
  const facts = await target.evaluate((element) => {
    const root = element.matches(".ax-page") ? element : element.querySelector(".ax-page") || element;
    const shell = element.querySelector(".ax-shell[data-admin-profile]") || element.querySelector("[data-admin-profile]");
    const style = shell ? getComputedStyle(shell) : getComputedStyle(element);
    const rect = root.getBoundingClientRect();
    const marks = [...element.querySelectorAll("[data-admin-profile-mark]")].map((mark) => {
      const image = mark.matches("img") ? mark : mark.querySelector("img");
      return { name: mark.getAttribute("data-admin-profile-mark"), loaded: !image || (image.complete && image.naturalWidth > 0) };
    });
    const content = element.innerText || "";
    return {
      profile: shell?.getAttribute("data-admin-profile") || "",
      theme: shell?.getAttribute("data-theme") || "",
      container_css_px: Number(rect.width.toFixed(2)),
      entry_css_height: Number(rect.height.toFixed(2)),
      entry_scroll_width: root.scrollWidth,
      entry_client_width: root.clientWidth,
      page_scroll_width: document.documentElement.scrollWidth,
      page_client_width: document.documentElement.clientWidth,
      font_status: document.fonts?.status || "unavailable",
      font_family: style.fontFamily,
      base_color: style.getPropertyValue("--ax-base").trim(),
      elevated_color: style.getPropertyValue("--ax-elevated").trim(),
      accent_color: style.getPropertyValue("--ax-accent").trim(),
      color_scheme: style.colorScheme,
      marks,
      visible_text: content.replace(/\s+/g, " ").trim(),
      screenshot_region_css_px: { width: Number(rect.width.toFixed(2)), height: Number(rect.height.toFixed(2)) },
    };
  });
  if (facts.profile !== "accrue") throw new Error(`${row.canonical_case_id}: rendered product profile is ${facts.profile || "missing"}, expected accrue.`);
  if (facts.font_status !== "loaded" || !facts.font_family) throw new Error(`${row.canonical_case_id}: brand fonts did not settle.`);
  if (!facts.marks.length || facts.marks.some((mark) => !mark.loaded)) throw new Error(`${row.canonical_case_id}: Accrue brand marks are missing or unsettled.`);
  if (!facts.base_color || !facts.elevated_color || !facts.accent_color) throw new Error(`${row.canonical_case_id}: settled brand palette is incomplete.`);
  const constrainedWidth = row.requested_container_css_px;
  if (constrainedWidth != null && Math.abs(facts.container_css_px - constrainedWidth) > 1) {
    throw new Error(`${row.canonical_case_id}: embedded production page width is ${facts.container_css_px}px, expected ${constrainedWidth}px.`);
  }
  return { target, facts };
}

function assertPreflightText(row, text, regionText) {
  if (row.entry_id === "screen.payment.detail" && row.state === "result_pending") {
    expect(regionText).toMatch(/Refund created/i);
    expect(text).toMatch(/Pending/i);
    expect(text).toMatch(/ch_257_questioned_payment/);
  } else if (row.entry_id === "screen.payment.detail" && row.state === "result_failed") {
    expect(regionText).toMatch(/The provider declined (?:(?:this|the) )?refund\. No refund was accepted\./);
    expect(text).toMatch(/ch_257_questioned_payment/);
  } else if (row.entry_id === "screen.invoice.detail" && row.state === "step_up") {
    expect(regionText).toMatch(/Step-up required/i);
    expect(regionText).toMatch(/Verify invoice action|Verify identity/i);
    expect(text).toMatch(/INV-2026-0042/);
  }
}

async function assertAfterState(row, text, region) {
  if (row.entry_id === "screen.payment.detail") {
    const regionText = await region.innerText();

    switch (row.state) {
      case "review_refund":
        expect(text).toMatch(/Refund charge|Refund review/i);
        expect(text).toMatch(/ch_257_questioned_payment/);
        expect(text).toMatch(/Confirm refund/);
        expect(text).toMatch(/40\.00|4,000/);
        expect(text).toMatch(/Customer|Billed customer/i);
        break;
      case "awaiting_step_up":
        expect(regionText).toMatch(/Verify your identity to issue a refund/i);
        expect(regionText).toContain("ch_257_questioned_payment");
        break;
      case "dispatching":
        expect(regionText).toMatch(/Submitting refund/i);
        expect(await region.locator('button[data-role="confirm-refund"]').isDisabled()).toBe(true);
        break;
      case "result_confirmed":
        expect(regionText).toContain("Refund created");
        expect(regionText).toContain("ch_257_questioned_payment");
        expect(regionText).toContain("$40.00 (USD)");
        break;
      case "result_pending":
        expect(regionText).toContain("Refund pending");
        expect(regionText).not.toContain("Refund created");
        expect(regionText).toMatch(/will not retry automatically/i);
        expect(regionText).toContain("ch_257_questioned_payment");
        expect(regionText).toContain("$40.00 (USD)");
        break;
      case "result_failed":
        expect(regionText).toContain("The provider declined this refund. No refund was accepted.");
        expect(regionText).toContain("ch_257_questioned_payment");
        break;
      case "result_unconfirmed":
        expect(regionText).toMatch(/Outcome not confirmed/);
        expect(regionText).toMatch(/may have reached the provider/i);
        expect(regionText).toMatch(/will not retry automatically/i);
        expect(regionText).toContain("ch_257_questioned_payment");
        break;
    }
  }
}

function safeRelativePath(file) {
  const relative = path.relative(phaseDir, file);
  if (!relative || relative === ".." || relative.startsWith(`..${path.sep}`) || path.isAbsolute(relative)) {
    throw new Error(`Evidence path escapes Phase 257.2: ${file}`);
  }
  return relative.split(path.sep).join("/");
}

function writeImage(runId, caseId, bytes) {
  const capturesDir = path.join(phaseDir, "evidence", `run-${runId}`, "captures");
  fs.mkdirSync(capturesDir, { recursive: true });
  const filename = `${caseId.replace(/[^A-Za-z0-9._-]+/g, "_")}.png`;
  const output = path.join(capturesDir, filename);
  if (fs.existsSync(output)) throw new Error(`Refusing to overwrite an existing capture: ${safeRelativePath(output)}`);
  fs.writeFileSync(output, bytes, { flag: "wx" });
  return {
    path: safeRelativePath(output),
    sha256: sha256(bytes),
    image_width: bytes.readUInt32BE(16),
    image_height: bytes.readUInt32BE(20),
  };
}

function appendEvidenceRun(run) {
  fs.mkdirSync(phaseDir, { recursive: true });
  let payload;
  if (fs.existsSync(evidencePath)) {
    payload = readJson(evidencePath);
    if (payload.artifact_kind !== "phase-257.2-append-only-rendered-evidence" || !Array.isArray(payload.runs)) {
      throw new Error("Existing 257.2-EVIDENCE.json has an unsupported schema; it will not be overwritten.");
    }
  } else {
    payload = {
      schema_version: 1,
      artifact_kind: "phase-257.2-append-only-rendered-evidence",
      claim_limits: [
        "Phoenix Storybook capture proves static presentation only, not mounted authorization, persistence, or provider outcomes.",
        "No operator/adopter comprehension is measured by this evidence.",
      ],
      runs: [],
    };
  }
  if (payload.runs.some((item) => item.run_id === run.run_id)) throw new Error(`Duplicate evidence run ID: ${run.run_id}`);
  payload.runs.push(run);
  const temporary = `${evidencePath}.${crypto.randomUUID()}.tmp`;
  fs.writeFileSync(temporary, `${JSON.stringify(payload, null, 2)}\n`, { flag: "wx" });
  fs.renameSync(temporary, evidencePath);
}

function caseCaptureIdentity(row) {
  return sha256(Buffer.from(JSON.stringify({
    canonical_case_id: row.canonical_case_id,
    route_path: row.route_path,
    scenario: row.scenario,
    viewport_css_px: row.viewport_css_px,
    expected_container_css_px: row.expected_container_css_px,
    theme: row.theme,
    zoom: row.zoom,
    brand_profile: row.brand_profile,
    capture_region: screenshotRegion,
    capture_selector: reviewRegionSelector(row),
    production_container_selector: productionContainerSelector,
  })));
}

function priorPreflightCapture(row, sourceDigest, existingEvidence) {
  if (!existingEvidence || !Array.isArray(existingEvidence.runs)) return null;
  for (const run of [...existingEvidence.runs].reverse()) {
    if (run.mode !== "before" || run.capture_slice !== "preflight") continue;
    const captureRow = run.captures?.find((item) => item.canonical_case_id === row.canonical_case_id);
    if (
      captureRow?.capture_identity_sha256 === caseCaptureIdentity(row) &&
      captureRow?.source_sha256 === sourceDigest &&
      captureRow?.capture?.path
    ) return { run_id: run.run_id, record: captureRow };
  }
  return null;
}

async function captureRows(page, rows, { cases, runId, captureSlice, reusedRun = null, modeName }) {
  const run = {
    run_id: runId,
    mode: modeName,
    capture_slice: captureSlice,
    selection_filter: selectionFilter,
    started_at: new Date().toISOString(),
    source_case_index_sha256: cases.sha256,
    owned_runtime: {
      nonce: process.env.PHASE252_E2E_NONCE,
      database: process.env.PHASE252_E2E_DATABASE,
      role: process.env.PHASE252_E2E_ROLE,
      partition: process.env.PHASE252_E2E_PARTITION,
      port: process.env.PHASE252_E2E_PORT,
      brand_profile: process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE,
    },
    expected_case_count: rows.length,
    status: "running",
    captures: [],
    failures: [],
  };
  try {
    await assertOwnedServer(page);
    await seedStorybook(page);
    for (const row of rows) {
      console.log(`${new Date().toISOString()} [Phase 257.2] capture:start ${row.canonical_case_id}`);
      const sourcePaths = [
        ...row.source_paths_for_phase_257_2_capture,
        "accrue_admin/assets/js/storybook_hooks.js",
        "accrue_admin/priv/static/storybook.js",
      ];
      const sourceDigests = currentSourceDigests([...new Set(sourcePaths)]);
      const sourceDigest = sha256(Buffer.from(JSON.stringify(sourceDigests)));
      const existingCapture = modeName === "before" && captureSlice === "baseline"
        ? priorPreflightCapture(row, sourceDigest, reusedRun)
        : null;
      if (existingCapture) {
        run.captures.push({
          ...existingCapture.record,
          capture_identity_sha256: caseCaptureIdentity(row),
          source_sha256: sourceDigest,
          source_paths: sourceDigests,
          status: "reused-from-preflight",
          reused_from_run_id: existingCapture.run_id,
        });
        continue;
      }
      const { target, facts } = await settleCase(page, row);
      const selector = reviewRegionSelector(row);
      const region = page.locator(selector).first();
      console.log(`${new Date().toISOString()} [Phase 257.2] ${row.canonical_case_id} :: review-region:start`);
      await expect(region, `${row.canonical_case_id} exposes its selected action/result region`).toBeVisible();
      await region.scrollIntoViewIfNeeded();
      await page.evaluate(() => new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve))));
      const regionFacts = await region.evaluate((element) => {
        const rect = element.getBoundingClientRect();
        const style = getComputedStyle(element);
        const overlayRoot = document.querySelector("#ax-overlay-root");
        const brandShell = document.querySelector(
          '.psb-sandbox.accrue-admin .ax-shell[data-admin-profile="accrue"]'
        );
        const overlayRootStyle = overlayRoot ? getComputedStyle(overlayRoot) : null;
        const brandShellStyle = brandShell ? getComputedStyle(brandShell) : null;
        const overlayThemeValues = Object.fromEntries(
          ["--ax-base", "--ax-elevated", "--ax-primary"].map((property) => [
            property,
            {
              overlay: overlayRootStyle?.getPropertyValue(property).trim() || null,
              shell: brandShellStyle?.getPropertyValue(property).trim() || null,
            },
          ])
        );
        const layoutChain = [];
        for (let node = element; node; node = node.parentElement) {
          const nodeStyle = getComputedStyle(node);
          const nodeRect = node.getBoundingClientRect();
          layoutChain.push({
            tag: node.tagName.toLowerCase(),
            id: node.id || null,
            class_name: typeof node.className === "string" ? node.className : null,
            x_css_px: Number(nodeRect.x.toFixed(2)),
            width_css_px: Number(nodeRect.width.toFixed(2)),
            client_width_css_px: node.clientWidth,
            scroll_width_css_px: node.scrollWidth,
            display: nodeStyle.display,
            box_sizing: nodeStyle.boxSizing,
            min_width: nodeStyle.minWidth,
            max_width: nodeStyle.maxWidth,
            grid_template_columns: nodeStyle.gridTemplateColumns,
          });
          if (node.classList?.contains("ax-page")) break;
        }
        const overflowingDescendants = [...element.querySelectorAll("*")]
          .filter((node) => node.scrollWidth > node.clientWidth + 1)
          .slice(0, 8)
          .map((node) => {
            const nodeRect = node.getBoundingClientRect();
            return {
              tag: node.tagName.toLowerCase(),
              id: node.id || null,
              class_name: typeof node.className === "string" ? node.className : null,
              width_css_px: Number(nodeRect.width.toFixed(2)),
              client_width_css_px: node.clientWidth,
              scroll_width_css_px: node.scrollWidth,
              text: (node.innerText || "").replace(/\s+/g, " ").trim().slice(0, 120),
            };
          });
        const ancestors = [];
        for (let node = element.parentElement; node; node = node.parentElement) {
          const style = getComputedStyle(node);
          if (node.scrollHeight > node.clientHeight + 1 || node.scrollWidth > node.clientWidth + 1) {
            ancestors.push({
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
        const center = document.elementFromPoint(rect.left + Math.min(rect.width / 2, window.innerWidth / 2), rect.top + Math.min(rect.height / 2, window.innerHeight / 2));
        const visible = rect.width > 0 && rect.height > 0 && rect.right > 0 && rect.left < window.innerWidth && rect.bottom > 0 && rect.top < window.innerHeight;
        return {
          text: (element.innerText || "").replace(/\s+/g, " ").trim(),
          scroll_width_css_px: element.scrollWidth,
          client_width_css_px: element.clientWidth,
          overflow_x: style.overflowX,
          foreground_css_color: style.color,
          overlay_root_matches_brand_sandbox: Boolean(
            overlayRootStyle &&
              brandShellStyle &&
              overlayRootStyle.color === brandShellStyle.color &&
              ["--ax-base", "--ax-elevated", "--ax-primary"].every(
                (property) =>
                  overlayRootStyle.getPropertyValue(property).trim() ===
                  brandShellStyle.getPropertyValue(property).trim()
              )
          ),
          overlay_theme_values: overlayThemeValues,
          layout_chain: layoutChain,
          overflowing_descendants: overflowingDescendants,
          bounds_css_px: { x: Number(rect.x.toFixed(2)), y: Number(rect.y.toFixed(2)), width: Number(rect.width.toFixed(2)), height: Number(rect.height.toFixed(2)) },
          intersects_viewport: visible,
          center_hit: center ? `${center.tagName.toLowerCase()}${center.id ? `#${center.id}` : ""}` : null,
          scrollable_ancestors: ancestors,
        };
      });
      if (!regionFacts.intersects_viewport) throw new Error(`${row.canonical_case_id}: selected action/result region did not settle into the screenshot viewport.`);
      if (modeName === "after") {
        const expectedForeground = row.theme === "dark" ? "rgb(243, 238, 223)" : "rgb(23, 57, 45)";
        expect(
          regionFacts.overlay_root_matches_brand_sandbox,
          `${row.canonical_case_id} overlay carries the selected Accrue theme values: ${JSON.stringify(regionFacts.overlay_theme_values)}`
        ).toBe(true);
        expect(
          regionFacts.foreground_css_color,
          `${row.canonical_case_id} overlay text uses the selected Accrue foreground`
        ).toBe(expectedForeground);
      }
      const regionText = regionFacts.text;
      const text = `${facts.visible_text} ${regionText}`;
      if (!text) throw new Error(`${row.canonical_case_id}: selected production page has no visible business content.`);
      console.log(`${new Date().toISOString()} [Phase 257.2] ${row.canonical_case_id} :: axe:start`);
      const axeBuilder = new AxeBuilder({ page }).include(caseSelector(row));
      if (selector.startsWith("#ax-overlay-root")) axeBuilder.include(selector);
      const axe = await axeBuilder.withTags(["wcag2a", "wcag2aa"]).analyze();
      const serious = axe.violations.filter((item) => ["critical", "serious"].includes(item.impact));
      const entryContentOverflow = facts.entry_scroll_width > facts.entry_client_width + 1;
      const pageOverflow = facts.page_scroll_width > facts.page_client_width + 1;
      const actionRegionOverflow = regionFacts.scroll_width_css_px > regionFacts.client_width_css_px + 1;
      const overflow = actionRegionOverflow || pageOverflow;
      console.log(`${new Date().toISOString()} [Phase 257.2] ${row.canonical_case_id} :: screenshot:start`);
      const bytes = await page.screenshot({ animations: "disabled", timeout: 90_000 });
      console.log(`${new Date().toISOString()} [Phase 257.2] ${row.canonical_case_id} :: screenshot:ready`);
      const record = {
        canonical_case_id: row.canonical_case_id,
        source_case_id: row.source_case_id,
        entry_id: row.entry_id,
        job: row.job,
        state: row.state,
        route_path: row.route_path,
        scenario: row.scenario,
        viewport_css_px: row.viewport_css_px,
        container_css_px: facts.container_css_px,
        measured_container: {
          selector: productionContainerSelector,
          requested_css_px: row.requested_container_css_px,
          prior_capture_reported_css_px: row.expected_container_css_px,
          actual_css_px: facts.container_css_px,
        },
        theme: row.theme,
        zoom: row.zoom,
        brand_profile: row.brand_profile,
        evidence_authority: "static-phoenix-storybook",
        capture_region: screenshotRegion,
        capture_selector: selector,
        production_container_selector: productionContainerSelector,
        capture_scroll_method: "Playwright locator.scrollIntoViewIfNeeded() followed by full viewport screenshot",
        visible_region_text: regionText,
        visible_region_bounds_css_px: regionFacts.bounds_css_px,
        visible_region_foreground_css_color: regionFacts.foreground_css_color,
        overlay_root_matches_brand_sandbox: regionFacts.overlay_root_matches_brand_sandbox,
        visible_region_scrollable_ancestors: regionFacts.scrollable_ancestors,
        capture_identity_sha256: caseCaptureIdentity(row),
        source_sha256: sourceDigest,
        source_paths: sourceDigests,
        settled_brand: {
          profile: facts.profile,
          theme: facts.theme,
          font_status: facts.font_status,
          font_family: facts.font_family,
          palette: { base: facts.base_color, elevated: facts.elevated_color, accent: facts.accent_color },
          color_scheme: facts.color_scheme,
          marks: facts.marks,
        },
        measured_entry: {
          width_css_px: facts.container_css_px,
          height_css_px: facts.entry_css_height,
          screenshot_region_css_px: facts.screenshot_region_css_px,
          horizontal_overflow: overflow,
          entry_content_horizontal_overflow: entryContentOverflow,
          document_horizontal_overflow: pageOverflow,
          document_width_css_px: facts.page_client_width,
          document_scroll_width_css_px: facts.page_scroll_width,
        },
        measured_action_region: {
          width_css_px: regionFacts.bounds_css_px.width,
          height_css_px: regionFacts.bounds_css_px.height,
          scroll_width_css_px: regionFacts.scroll_width_css_px,
          client_width_css_px: regionFacts.client_width_css_px,
          overflow_x: regionFacts.overflow_x,
          horizontal_overflow: actionRegionOverflow,
          layout_chain: regionFacts.layout_chain,
          overflowing_descendants: regionFacts.overflowing_descendants,
        },
        accessibility: {
          critical_or_serious_count: serious.length,
          violations: serious.map((item) => ({ id: item.id, impact: item.impact, help: item.help })),
        },
        task_and_region_text_sha256: sha256(Buffer.from(text)),
        status: "captured",
      };
      record.capture = writeImage(runId, row.canonical_case_id, bytes);
      const rowFailures = [];
      if (modeName === "before" && captureSlice === "preflight") {
        try {
          assertPreflightText(row, facts.visible_text, regionText);
        } catch (error) {
          rowFailures.push(error.message);
        }
      }
      if (modeName === "after") {
        try {
          await assertAfterState(row, text, region);
        } catch (error) {
          rowFailures.push(error.message);
        }
        if (serious.length) rowFailures.push(`critical/serious accessibility findings: ${serious.map((item) => `${item.id} (${item.impact})`).join(", ")}`);
        if (overflow) rowFailures.push(`selected product page has horizontal overflow at ${row.width}`);
      }
      if (rowFailures.length) {
        record.status = "failed";
        record.failures = rowFailures;
        run.failures.push({ canonical_case_id: row.canonical_case_id, messages: rowFailures });
      }
      run.captures.push(record);
      console.log(`${new Date().toISOString()} [Phase 257.2] capture:complete ${row.canonical_case_id}`);
    }
    if (run.failures.length) throw new Error(`${run.failures.length} selected capture(s) failed: ${run.failures.slice(0, 12).map((item) => `${item.canonical_case_id}: ${item.messages.join("; ")}`).join("\n")}`);
    run.status = "complete";
  } catch (error) {
    run.status = "failed";
    run.error = error.message;
    throw error;
  } finally {
    run.completed_at = new Date().toISOString();
    run.captured_case_count = run.captures.filter((item) => item.capture?.path).length;
    appendEvidenceRun(run);
  }
}

function preflightCases(cases) {
  const ids = new Set([
    "billing-records::screen.payment.detail::result_pending::dark::viewport-1280",
    "billing-records::screen.payment.detail::result_failed::dark::viewport-1280",
    "billing-records::screen.invoice.detail::step_up::dark::viewport-1280",
  ]);
  const rows = cases.value.cases.filter((row) => ids.has(row.canonical_case_id));
  if (rows.length !== 3 || new Set(rows.map((row) => row.canonical_case_id)).size !== 3) {
    throw new Error("Preflight must contain one pending result, one rejected result, and one invoice step-up disclosure.");
  }
  return rows;
}

function selectExactCases(rows) {
  if (!selectionFilter) return rows;
  const wanted = new Set(diagnosticCaseIds);
  const selected = rows.filter((row) => wanted.has(row.canonical_case_id));
  if (selected.length !== wanted.size) {
    const found = new Set(selected.map((row) => row.canonical_case_id));
    const missing = [...wanted].filter((id) => !found.has(id));
    throw new Error(`Diagnostic case selection must resolve exactly within slice ${slice}; missing: ${missing.join(", ")}`);
  }
  return selected;
}

function selectedAfterCases(cases) {
  if (!["payment", "invoice", "subscription", "all"].includes(slice)) {
    throw new Error(`Unsupported Phase 257.2 capture slice: ${slice}`);
  }
  const entryId = slice === "all" ? null : {
    payment: "screen.payment.detail",
    invoice: "screen.invoice.detail",
    subscription: "screen.subscription.detail",
  }[slice];
  const rows = cases.value.cases.filter((row) => !entryId || row.entry_id === entryId);
  if (selectionFilter) return selectExactCases(rows);
  const expected = { payment: 70, invoice: 20, subscription: 70, all: 160 }[slice];
  if (rows.length !== expected) throw new Error(`Expected ${expected} exact cases for slice ${slice}; got ${rows.length}.`);
  return rows;
}

function selectedBaselineCases(cases) {
  return selectExactCases(cases.value.cases);
}

test.describe("Phase 257.2 source-bound money-action captures", () => {
  test("preflight shows real pending, rejection, and step-up content before expanding", async ({ page }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "Run the source-bound capture path once in the desktop project.");
    test.skip(mode !== "before", "Preflight is only available in before mode.");
    test.setTimeout(180_000);
    validateInvocation();
    const cases = ensureCaseIndex();
    const runId = crypto.randomUUID();
    await captureRows(page, preflightCases(cases), { cases, runId, captureSlice: "preflight", modeName: "before" });
  });

  test("captures the full exact baseline after representative evidence review", async ({ page }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "Run the source-bound capture path once in the desktop project.");
    test.skip(mode !== "before", "Baseline capture is only available in before mode.");
    test.setTimeout(900_000);
    validateInvocation();
    const cases = ensureCaseIndex();
    const evidence = fs.existsSync(evidencePath) ? readJson(evidencePath) : null;
    const hasPreflight = evidence?.runs?.some((run) => run.mode === "before" && run.capture_slice === "preflight" && run.status === "complete");
    if (!hasPreflight) throw new Error("Run and inspect the three-case preflight before capturing the remaining baseline rows.");
    const rows = selectedBaselineCases(cases);
    const runId = crypto.randomUUID();
    const captureSlice = selectionFilter ? `${slice}-baseline-debug` : "baseline";
    await captureRows(page, rows, { cases, runId, captureSlice, reusedRun: evidence, modeName: "before" });
  });

  test("captures only the selected after-state rows with source-bound presentation checks", async ({ page }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "Run the source-bound capture path once in the desktop project.");
    test.skip(mode !== "after", "After capture is only available in after mode.");
    test.setTimeout(900_000);
    validateInvocation();
    const cases = readCaseIndex();
    const runId = crypto.randomUUID();
    const captureSlice = selectionFilter ? `${slice}-debug` : slice;
    await captureRows(page, selectedAfterCases(cases), { cases, runId, captureSlice, modeName: "after" });
  });

  test("@phase2572-mounted stages the selected billing actions and proves safe dismissal and scoped return", async ({ page }, testInfo) => {
    test.skip(testInfo.project.name !== "chromium-desktop", "Run the owned mounted flow once in the desktop project.");
    test.skip(mode !== "mounted", "Mounted interaction proof uses mounted mode.");
    test.setTimeout(240_000);
    validateInvocation();
    await assertOwnedServer(page);
    await page.setViewportSize({ width: 1280, height: 900 });
    const fixtures = await seedMountedScenario(page, "phase241-review-matrix");
    const profile = page.locator(".ax-shell[data-admin-profile]");

    const paymentReturn = `/billing/customers/${fixtures.customer_id}?tab=payments`;
    const paymentRoute = `/billing/payments/${fixtures.charge_id}?return_to=${encodeURIComponent(paymentReturn)}`;
    await login(page, paymentRoute);
    await expect(profile).toHaveAttribute("data-admin-profile", "accrue");
    await expect(page.locator(".ax-page")).toContainText(fixtures.charge_id);
    await expect(page.getByRole("button", { name: "Refund charge" })).toBeVisible();
    const paymentRefunds = page.locator('[data-ax-drill-section="refunds"]');
    const existingRefunds = await paymentRefunds.innerText();
    expect(existingRefunds).toContain("re_e2e_phase199_seeded");
    await page.getByRole("button", { name: "Refund charge" }).click();
    const paymentDrawer = await visibleDrawer(page, "payment refund");
    await expectFocusWithin(page, "#ax-overlay-root .ax-detail-drawer");
    const paymentForm = paymentDrawer.locator("[data-ax-action-drawer-form][data-role='refund-form']");
    await paymentForm.locator('[name="amount_minor"]').fill("2000");
    await paymentForm.locator('[name="reason"]').fill("requested_by_customer");
    await paymentForm.getByRole("button", { name: "Review refund" }).click();
    await expect(paymentDrawer).toContainText("$20.00");
    await expect(paymentDrawer).toContainText(fixtures.customer_id);
    const paymentConfirm = paymentDrawer.getByRole("button", { name: "Confirm refund" });
    await expect(paymentConfirm).toBeEnabled();
    await paymentConfirm.click();
    const paymentChallenge = page.locator("#ax-overlay-root .ax-step-up-modal");
    await expect(paymentChallenge).toBeVisible();
    await expect(paymentChallenge).toContainText("ch_e2e_phase199_refund");
    await expect(paymentChallenge.locator("#step-up-code")).toBeFocused();
    await expectFocusWithin(page, "#ax-overlay-root .ax-step-up-modal");
    await page.keyboard.press("Escape");
    await expect(paymentChallenge).toBeHidden();
    await expect(paymentDrawer).toBeVisible();
    await expect(paymentConfirm).toBeFocused();
    await paymentDrawer.getByRole("button", { name: "Back to payment" }).click();
    await expect(paymentDrawer).toBeHidden();
    await page.reload();
    await expect(page.locator('[data-ax-drill-section="refunds"]')).toContainText("re_e2e_phase199_seeded");
    expect(await page.locator('[data-ax-drill-section="refunds"]').innerText()).toBe(existingRefunds);
    await expectReturnRoute(page, "Back to customer payments", `/billing/customers/${fixtures.customer_id}`, { tab: "payments" });

    const invoiceReturn = `/billing/customers/${fixtures.customer_id}?tab=invoices`;
    const invoiceRoute = `/billing/invoices/${fixtures.invoice_id}?return_to=${encodeURIComponent(invoiceReturn)}`;
    await login(page, invoiceRoute);
    await expect(profile).toHaveAttribute("data-admin-profile", "accrue");
    await expect(page.locator(".ax-page")).toContainText("Open");
    await clickActionTrigger(page, { name: "invoice void", trigger: /Void invoice/i, preferMenu: true });
    const invoiceDrawer = await visibleDrawer(page, "invoice void");
    await expect(invoiceDrawer).toContainText(fixtures.invoice_id);
    await expectFocusWithin(page, "#ax-overlay-root .ax-detail-drawer");
    await invoiceDrawer.locator("form[data-action-type='void']").getByRole("button", { name: "Void invoice" }).click();
    const invoiceConfirm = invoiceDrawer.locator('[data-role="confirm-action"]');
    await expect(invoiceConfirm).toBeVisible();
    await expect(invoiceConfirm).toContainText("Void invoice");
    await invoiceConfirm.click();
    const invoiceChallenge = page.locator("#ax-overlay-root .ax-step-up-modal");
    await expect(invoiceChallenge).toBeVisible();
    await expect(invoiceChallenge).toContainText(fixtures.invoice_id);
    await expect(invoiceChallenge.locator("#step-up-code")).toBeFocused();
    await invoiceChallenge.getByRole("button", { name: "Cancel" }).click();
    await expect(invoiceChallenge).toBeHidden();
    await expect(invoiceDrawer).toBeVisible();
    await expect(invoiceConfirm).toBeFocused();
    await invoiceDrawer.getByRole("button", { name: "Back to invoice" }).click();
    await expect(invoiceDrawer).toBeHidden();
    await page.reload();
    await expect(page.locator(".ax-page")).toContainText("Open");
    await expectReturnRoute(page, "Back to customer invoices", `/billing/customers/${fixtures.customer_id}`, { tab: "invoices" });

    const subscriptionReturn = `/billing/subscriptions?customer_id=${encodeURIComponent(fixtures.customer_id)}&view=all`;
    const subscriptionRoute = `/billing/subscriptions/${fixtures.subscription_id}?return_to=${encodeURIComponent(subscriptionReturn)}`;
    await login(page, subscriptionRoute);
    await expect(profile).toHaveAttribute("data-admin-profile", "accrue");
    const subscriptionPage = page.locator(".ax-subscription-detail-page");
    await expect(subscriptionPage).toContainText("Active");
    await clickActionTrigger(page, { name: "subscription cancel_now", trigger: /Cancel immediately/i, preferMenu: true });
    const subscriptionDrawer = await visibleDrawer(page, "subscription cancel_now");
    await expect(subscriptionDrawer).toContainText(fixtures.subscription_id);
    const subscriptionForm = subscriptionDrawer.locator("form[phx-submit='prepare_action']");
    await expect(subscriptionForm).toBeVisible();
    await subscriptionForm.evaluate((form) => form.requestSubmit());
    const subscriptionConfirm = subscriptionDrawer.locator('[data-role="confirm-action"]');
    await expect(subscriptionConfirm).toBeVisible();
    await expect(subscriptionDrawer).toContainText("Cancel immediately");
    await subscriptionConfirm.click();
    const subscriptionChallenge = page.locator("#ax-overlay-root .ax-step-up-modal");
    await expect(subscriptionChallenge).toBeVisible();
    await expect(subscriptionChallenge).toContainText(fixtures.subscription_id);
    await expect(subscriptionChallenge.locator("#step-up-code")).toBeFocused();
    await page.keyboard.press("Escape");
    await expect(subscriptionChallenge).toBeHidden();
    await expect(subscriptionDrawer).toBeVisible();
    await expect(subscriptionConfirm).toBeFocused();
    await page.keyboard.press("Escape");
    await expect(subscriptionDrawer).toBeHidden();
    await page.reload();
    await expect(subscriptionPage).toContainText("Active");
    await expectReturnRoute(page, /^Back to (?:customer )?subscriptions$/, "/billing/subscriptions", {
      customer_id: fixtures.customer_id,
      view: "all",
    });
  });
});
