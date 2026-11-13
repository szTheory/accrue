#!/usr/bin/env node

import { createHash } from "node:crypto";
import { existsSync, readFileSync, statSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const DEFAULT_ROOT = path.resolve(SCRIPT_DIR, "../..");
const PHASE_REL = ".planning/phases/257.2-admin-shared-pattern-remediation";
const SOURCE_PHASE_REL = ".planning/phases/257.1-admin-scenario-design-review-and-coverage";
const SOURCE_CAPTURE_REGION = "source-bound-full-viewport-after-state-scroll";
const SOURCE_CONTAINER_SELECTOR = ".ax-page within selected catalog entry (fallback to the entry itself)";

function fail(message) {
  throw new Error(message);
}

function sha256(bytes) {
  return createHash("sha256").update(bytes).digest("hex");
}

function parseArgs(argv) {
  const result = { root: DEFAULT_ROOT };
  for (let index = 0; index < argv.length; index += 1) {
    const token = argv[index];
    if (!token.startsWith("--")) fail(`Unexpected argument: ${token}`);
    if (["--allow-proposed-followups", "--require-assigned-followups"].includes(token)) {
      result[token.slice(2).replaceAll("-", "_")] = true;
      continue;
    }
    const key = token.slice(2).replaceAll("-", "_");
    if (![
      "root", "cases", "evidence", "regression", "expert", "security", "dispositions", "followups",
    ].includes(key)) fail(`Unknown option: ${token}`);
    const value = argv[index + 1];
    if (!value || value.startsWith("--")) fail(`Expected a value after ${token}`);
    result[key] = value;
    index += 1;
  }
  if (!result.cases || !result.evidence) fail("Usage: verify_admin_remediation_2572.mjs --cases <path> --evidence <path> [--root <path>] [--dispositions <path>] [--regression <path>] [--expert <path>] [--security <path>]");
  return result;
}

function inside(root, requested, label) {
  const absolute = path.resolve(root, requested);
  const relative = path.relative(root, absolute);
  if (!relative || relative === ".") return absolute;
  if (relative === ".." || relative.startsWith(`..${path.sep}`) || path.isAbsolute(relative)) {
    fail(`${label} escapes the supplied repository root: ${requested}`);
  }
  return absolute;
}

function readJson(file, label) {
  let value;
  try {
    value = JSON.parse(readFileSync(file, "utf8"));
  } catch (error) {
    fail(`${label} is missing or invalid JSON: ${error.message}`);
  }
  return value;
}

function compare(actual, expected, label) {
  if (actual !== expected) fail(`${label} differs: expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`);
}

function sourceCasePath(root, artifactName) {
  return inside(root, path.join(SOURCE_PHASE_REL, artifactName), "immutable source ledger");
}

function pointerValue(document, pointer, label) {
  if (typeof pointer !== "string" || !pointer.startsWith("/")) fail(`${label} is not a valid JSON pointer`);
  return pointer.slice(1).split("/").map((segment) => segment.replaceAll("~1", "/").replaceAll("~0", "~"))
    .reduce((value, segment) => value?.[segment], document);
}

function validateCases(root, casesFile, casesDocument) {
  if (casesDocument.schema_version !== 1 || casesDocument.artifact_kind !== "phase-257.2-exact-case-crosswalk") {
    fail("case crosswalk has an unsupported schema or artifact kind");
  }
  if (!Array.isArray(casesDocument.cases)) fail("case crosswalk has no cases array");
  compare(casesDocument.cases.length, 160, "expected 160 selected cases");

  const byId = new Map();
  const counts = { "screen.payment.detail": 0, "screen.subscription.detail": 0, "screen.invoice.detail": 0 };
  const ledgerDocuments = new Map();
  for (const ledger of Object.values(casesDocument.immutable_source_ledgers || {})) {
    if (!ledger?.path || !ledger?.sha256) fail("immutable source ledger metadata is incomplete");
    const file = sourceCasePath(root, ledger.path);
    if (!existsSync(file)) fail(`immutable source ledger is missing: ${ledger.path}`);
    const bytes = readFileSync(file);
    compare(sha256(bytes), ledger.sha256, `${ledger.path} source ledger SHA-256`);
    ledgerDocuments.set(ledger.path, JSON.parse(bytes.toString("utf8")));
  }

  const aggregate = casesDocument.aggregate_source;
  if (!aggregate?.path || !aggregate?.sha256) fail("aggregate source metadata is incomplete");
  const aggregatePath = inside(root, path.join(PHASE_REL, aggregate.path), "aggregate source");
  if (!existsSync(aggregatePath)) fail(`aggregate source is missing: ${aggregate.path}`);
  compare(sha256(readFileSync(aggregatePath)), aggregate.sha256, "aggregate source SHA-256");

  for (const row of casesDocument.cases) {
    const id = row.canonical_case_id;
    if (typeof id !== "string" || !id) fail("selected source case has a blank canonical ID");
    if (byId.has(id)) fail(`duplicate selected source case ID: ${id}`);
    byId.set(id, row);
    compare(id, `${row.batch_id}::${row.bare_case_id}`, `${id} canonical ID`);
    if (!(row.entry_id in counts)) fail(`${id} has an unsupported selected entry`);
    counts[row.entry_id] += 1;
    compare(row.source_artifact_sha256, casesDocument.immutable_source_ledgers[row.batch_id === "customer-subscription" ? "customer_subscriptions" : "billing_records"]?.sha256, `${id} immutable ledger hash`);

    const ledger = ledgerDocuments.get(row.source_artifact);
    if (!ledger) fail(`${id} references an unlisted immutable source ledger: ${row.source_artifact}`);
    const actual = pointerValue(ledger, row.source_json_pointer, `${id} source JSON pointer`);
    const recordPointer = row.source_record_pointer;
    if (!recordPointer?.array || !recordPointer?.key || !recordPointer?.value) fail(`${id} source record pointer is incomplete`);
    compare(actual?.[recordPointer.key], recordPointer.value, `${id} resolved source record identity`);
    compare(ledger[recordPointer.array]?.[Number(row.source_json_pointer.split("/").at(-1))]?.[recordPointer.key], recordPointer.value, `${id} source pointer target`);
    compare(row.entry_id, actual.entry_id, `${id} source entry identity`);
    compare(row.state, actual.state, `${id} source state identity`);
    compare(row.theme, actual.theme, `${id} source theme identity`);
    compare(row.width, actual.width, `${id} source width identity`);

    const expectedSourceCaseId = row.entry_id === "screen.invoice.detail" ? row.bare_case_id : id;
    compare(row.source_case_id, expectedSourceCaseId, `${id} source case ID`);
    if (!row.prior_capture?.path || !row.prior_capture?.sha256) fail(`${id} has no retained Phase 257.1 baseline identity`);
  }
  compare(counts["screen.payment.detail"], 70, "payment selected case count");
  compare(counts["screen.subscription.detail"], 70, "subscription selected case count");
  compare(counts["screen.invoice.detail"], 20, "invoice selected case count");
  compare(JSON.stringify(counts), JSON.stringify(casesDocument.counts), "case count index");
  return { byId, caseIndexHash: sha256(readFileSync(casesFile)) };
}

function latestRows(evidence, mode, selectedIds) {
  if (evidence.schema_version !== 1 || evidence.artifact_kind !== "phase-257.2-append-only-rendered-evidence") {
    fail("evidence ledger has an unsupported schema or artifact kind");
  }
  if (!Array.isArray(evidence.runs)) fail("evidence ledger has no runs array");
  const selected = new Map();
  for (const run of evidence.runs) {
    const allowedSlice = mode === "before"
      ? ["baseline", "payment-baseline-debug", "invoice-baseline-debug", "subscription-baseline-debug"].includes(run.capture_slice)
      : ["payment", "invoice", "subscription", "payment-debug", "invoice-debug", "subscription-debug"].includes(run.capture_slice);
    if (run.mode !== mode || run.status !== "complete" || !allowedSlice) continue;
    compare(run.captured_case_count, run.expected_case_count, `${run.run_id} completed row count`);
    compare((run.failures || []).length, 0, `${run.run_id} failure count`);
    const seenInRun = new Set();
    for (const capture of run.captures || []) {
      if (!(["captured", "reused-from-preflight"].includes(capture.status))) continue;
      const id = capture.canonical_case_id;
      if (seenInRun.has(id)) fail(`${run.run_id} contains duplicate captured identity: ${id}`);
      seenInRun.add(id);
      if (!selectedIds.has(id)) continue;
      const previous = selected.get(id);
      if (!previous || run.completed_at > previous.run.completed_at) selected.set(id, { run, capture });
    }
  }
  return selected;
}

function validateReusedBaseline(evidence, item, row) {
  if (item.capture.status !== "reused-from-preflight") return;
  const priorRun = evidence.runs.find((run) => run.run_id === item.capture.reused_from_run_id);
  if (!priorRun || priorRun.mode !== "before" || priorRun.capture_slice !== "preflight" || priorRun.status !== "complete") {
    fail(`before ${row.canonical_case_id} reuses a missing or invalid preflight run`);
  }
  const prior = priorRun.captures.find((capture) => capture.canonical_case_id === row.canonical_case_id);
  if (!prior || prior.status !== "captured") fail(`before ${row.canonical_case_id} has no captured preflight source`);
  for (const key of ["capture_identity_sha256", "source_sha256", "route_path", "scenario", "viewport_css_px", "container_css_px", "theme", "zoom", "brand_profile"]) {
    compare(item.capture[key], prior[key], `before ${row.canonical_case_id} reused ${key}`);
  }
  compare(item.capture.capture.path, prior.capture?.path, `before ${row.canonical_case_id} reused image path`);
  compare(item.capture.capture.sha256, prior.capture?.sha256, `before ${row.canonical_case_id} reused image hash`);
}

function expectedReviewSelector(row, mode) {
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
  return row.state === "step_up" ? "#ax-overlay-root .ax-step-up-modal" : "#ax-overlay-root .ax-detail-drawer";
}

function expectedCaseIndex(row) {
  return {
    canonical_case_id: row.canonical_case_id,
    route_path: row.route_path,
    scenario: row.scenario,
    viewport_css_px: row.viewport_css_px,
    expected_container_css_px: row.expected_container_css_px,
    theme: row.theme,
    zoom: row.zoom,
    brand_profile: row.brand_profile,
    capture_region: SOURCE_CAPTURE_REGION,
    capture_selector: expectedReviewSelector(row, "after"),
    production_container_selector: SOURCE_CONTAINER_SELECTOR,
  };
}

const REQUIRED_VISIBLE_TEXT = {
  "screen.payment.detail": {
    review_refund: ["Review refund", "Refund charge"],
    awaiting_step_up: ["Step-up required", "refund for payment"],
    dispatching: ["Confirm refund", "Review refund"],
    result_confirmed: ["Refund created", "provider response"],
    result_pending: ["Refund pending", "will not retry automatically"],
    result_failed: ["Refund declined", "No refund was accepted"],
    result_unconfirmed: ["Refund status not confirmed", "may have reached the provider"],
  },
  "screen.subscription.detail": {
    review_cancel_now: ["Cancel immediately", "Cancel subscription"],
    awaiting_step_up: ["Step-up required", "Verify canceling subscription"],
    dispatching: ["Cancel immediately", "Confirm action"],
    result_confirmed: ["Subscription change confirmed", "Open scoped subscription activity"],
    result_pending: ["Subscription change pending", "remains pending"],
    result_failed: ["Subscription change rejected", "No change was accepted"],
    result_unconfirmed: ["Outcome not confirmed", "Check scoped subscription activity"],
  },
  "screen.invoice.detail": {
    action_review: ["Void invoice", "Confirm action"],
    step_up: ["Step-up required", "Verify void invoice"],
  },
};

function validateVisibleRegion(row, capture, label, mode) {
  const text = capture.visible_region_text;
  if (!text || text.trim().length < 16) fail(`${label} has no substantive visible result/action region`);
  const expected = mode === "after" ? (REQUIRED_VISIBLE_TEXT[row.entry_id]?.[row.state] || []) : [];
  for (const fragment of expected) {
    if (!text.toLocaleLowerCase().includes(fragment.toLocaleLowerCase())) {
      fail(`${label} visible region omits required ${JSON.stringify(fragment)} state content`);
    }
  }
}

function validateCapture(root, phaseDir, row, item, mode, caseIndexHash) {
  const { run, capture } = item;
  const label = `${mode} ${row.canonical_case_id}`;
  compare(run.source_case_index_sha256, caseIndexHash, `${label} source case index hash`);
  compare(run.owned_runtime?.brand_profile, "accrue", `${label} runtime brand profile`);
  compare(capture.canonical_case_id, row.canonical_case_id, `${label} canonical ID`);
  compare(capture.source_case_id, row.source_case_id, `${label} source ID`);
  compare(capture.entry_id, row.entry_id, `${label} entry ID`);
  compare(capture.job, row.job, `${label} job`);
  compare(capture.state, row.state, `${label} state`);
  compare(capture.route_path, row.route_path, `${label} route_path`);
  if (!capture.route_path.startsWith("/billing/dev/storybook/")) fail(`${label} does not point to Phoenix Storybook static evidence`);
  compare(capture.scenario, row.scenario, `${label} scenario`);
  compare(capture.viewport_css_px, row.viewport_css_px, `${label} viewport`);
  if (!Number.isInteger(capture.container_css_px) || capture.container_css_px <= 0) fail(`${label} has no positive measured container width`);
  if (row.requested_container_css_px !== null) {
    compare(capture.container_css_px, row.requested_container_css_px, `${label} constrained container`);
  }
  compare(capture.theme, row.theme, `${label} theme`);
  compare(capture.zoom, row.zoom, `${label} zoom`);
  compare(capture.brand_profile, "accrue", `${label} rendered brand profile`);
  if (capture.evidence_authority === "mounted") fail(`${label}: static Storybook capture cannot claim mounted authority`);
  compare(capture.evidence_authority, "static-phoenix-storybook", `${label} evidence authority`);
  compare(capture.capture_region, SOURCE_CAPTURE_REGION, `${label} capture region`);
  compare(capture.capture_selector, expectedReviewSelector(row, mode), `${label} review selector`);
  validateVisibleRegion(row, capture, label, mode);

  if (mode === "after") {
    compare(capture.production_container_selector, SOURCE_CONTAINER_SELECTOR, `${label} production container selector`);
    if (!capture.measured_container) fail(`${label} has no explicit current container measurement`);
    compare(capture.measured_container.actual_css_px, capture.container_css_px, `${label} measured container width`);
    if (row.requested_container_css_px !== null) {
      compare(capture.measured_container.requested_css_px, row.requested_container_css_px, `${label} requested container width`);
    }
    const expectedIdentity = sha256(Buffer.from(JSON.stringify({ ...expectedCaseIndex(row), capture_selector: expectedReviewSelector(row, mode) })));
    compare(capture.capture_identity_sha256, expectedIdentity, `${label} capture identity hash`);
  }
  if (!Array.isArray(capture.source_paths) || capture.source_paths.length === 0) fail(`${label} has no source bindings`);
  compare(capture.source_sha256, sha256(Buffer.from(JSON.stringify(capture.source_paths))), `${label} source aggregate hash`);
  const seenSources = new Set();
  for (const source of capture.source_paths) {
    if (seenSources.has(source.path)) fail(`${label} repeats a source binding: ${source.path}`);
    seenSources.add(source.path);
    if (mode === "after") {
      const sourcePath = inside(root, source.path, `${label} bound source`);
      if (!existsSync(sourcePath)) fail(`${label} bound source is missing: ${source.path}`);
      compare(sha256(readFileSync(sourcePath)), source.sha256, `${label} source SHA-256 for ${source.path}`);
    } else if (!source.path || !/^[a-f0-9]{64}$/.test(source.sha256 || "")) {
      fail(`${label} baseline source binding is malformed`);
    }
  }

  const screenshot = capture.capture;
  if (!screenshot?.path || !screenshot.sha256) fail(`${label} screenshot identity is incomplete`);
  const screenshotPath = inside(phaseDir, screenshot.path, `${label} screenshot`);
  if (!screenshotPath.startsWith(`${phaseDir}${path.sep}`) || !existsSync(screenshotPath)) fail(`${label} screenshot is missing or outside the evidence root`);
  const image = readFileSync(screenshotPath);
  if (image.length < 24 || image.toString("ascii", 1, 4) !== "PNG") fail(`${label} screenshot is not a PNG`);
  compare(sha256(image), screenshot.sha256, `${label} capture SHA-256`);
  compare(image.readUInt32BE(16), screenshot.image_width, `${label} PNG width metadata`);
  compare(image.readUInt32BE(20), screenshot.image_height, `${label} PNG height metadata`);
  compare(screenshot.image_width, row.viewport_css_px, `${label} viewport image width`);
  compare(screenshot.image_height, 900, `${label} viewport image height`);

  if (capture.settled_brand?.profile !== "accrue" || capture.settled_brand?.font_status !== "loaded") fail(`${label} Accrue profile or brand fonts are unsettled`);
  if (!Array.isArray(capture.settled_brand.marks) || !capture.settled_brand.marks.length || capture.settled_brand.marks.some((mark) => !mark.loaded)) fail(`${label} brand marks are missing or unsettled`);
  if (!capture.measured_entry) fail(`${label} has no measured page region`);
  if (mode === "after") {
    if (capture.measured_entry.horizontal_overflow !== false || capture.measured_entry.document_horizontal_overflow !== false) fail(`${label} has page horizontal overflow`);
    if (!capture.measured_action_region || capture.measured_action_region.horizontal_overflow !== false) fail(`${label} is missing clean action-region overflow measurements`);
  }
  if (!capture.accessibility || capture.accessibility.critical_or_serious_count !== 0) fail(`${label} has critical or serious accessibility findings, or no settled axe result`);

  const bounds = capture.visible_region_bounds_css_px;
  const visibleWidth = bounds && Math.min(bounds.x + bounds.width, row.viewport_css_px) - Math.max(bounds.x, 0);
  const visibleHeight = bounds && Math.min(bounds.y + bounds.height, 900) - Math.max(bounds.y, 0);
  if (!bounds || bounds.width <= 0 || bounds.height <= 0 || visibleWidth <= 0 || visibleHeight < 32) {
    fail(`${label} required result/action region has no substantive intersection with the saved viewport`);
  }
  const imageRunId = capture.status === "reused-from-preflight" ? capture.reused_from_run_id : run.run_id;
  const runDir = `evidence${path.sep}run-${imageRunId}${path.sep}captures${path.sep}`;
  const screenshotRelative = path.relative(phaseDir, screenshotPath);
  if (!screenshotRelative.startsWith(runDir)) fail(`${label} screenshot path is not bound to its recorded run`);
}

function validateReviewFiles(root, options) {
  if (options.regression) {
    const file = inside(root, options.regression, "regression report");
    if (!existsSync(file)) fail(`regression report is missing: ${options.regression}`);
    const text = readFileSync(file, "utf8");
    if (!/## Verification|## Runs/i.test(text) || !/static|storybook/i.test(text)) fail("regression report does not separate static evidence and recorded checks");
  }
  if (options.expert) {
    const file = inside(root, options.expert, "independent expert report");
    if (!existsSync(file)) fail(`independent expert report is missing: ${options.expert}`);
    const text = readFileSync(file, "utf8");
    if (!/independent/i.test(text) || !/verdict/i.test(text) || !/unmeasured/i.test(text)) fail("independent expert report lacks a distinct verdict or evidence limits");
    if (/^\s*(?:Verdict|Result):\s*(?:NEEDS_FIX|FAIL|REJECTED)\b/im.test(text)) fail("independent expert verdict has an unresolved selected task defect");
  }
  if (options.security) {
    const file = inside(root, options.security, "security report");
    if (!existsSync(file)) fail(`security report is missing: ${options.security}`);
    const text = readFileSync(file, "utf8");
    if (!/ASVS L1/i.test(text) || !/T-257\.2-/i.test(text) || !/unresolved high|high\/critical.*(?:none|zero|0)/i.test(text)) fail("security report is incomplete or leaves its high-severity status unclear");
  }
}

function validateDispositions(root, options, changedRows, before, after, selectedCases) {
  const resultStates = new Set(["result_confirmed", "result_failed", "result_pending", "result_unconfirmed"]);
  const unassessedRows = [...selectedCases].filter(([, row]) =>
    row.entry_id === "screen.subscription.detail"
      && resultStates.has(row.state)
      && ["embedded-320", "embedded-321"].includes(row.width),
  );
  if ((changedRows.length > 0 || unassessedRows.length > 0) && !options.dispositions) {
    fail(`${changedRows.length} measured container-width differences and ${unassessedRows.length} unassessed historical result images require explicit --dispositions records`);
  }
  if (!options.dispositions) return;

  const file = inside(root, options.dispositions, "visual evidence dispositions");
  if (!existsSync(file)) fail(`visual evidence dispositions are missing: ${options.dispositions}`);
  const document = readJson(file, "visual evidence dispositions");
  compare(document.schema_version, 1, "visual evidence disposition schema version");
  compare(document.artifact_kind, "phase-257.2-visual-evidence-dispositions", "visual evidence disposition artifact kind");
  compare(document.claim_limit, "A disposition records a measured-width mismatch or a baseline image that omits the selected result region; it does not establish visual equivalence.", "visual evidence disposition claim limit");
  if (!Array.isArray(document.dispositions)) fail("visual evidence dispositions has no dispositions array");
  compare(document.dispositions.length, changedRows.length + unassessedRows.length, "visual evidence disposition count");

  const mismatches = new Map(changedRows);
  const unassessed = new Map(unassessedRows);
  const seen = new Set();
  for (const disposition of document.dispositions) {
    const id = disposition.canonical_case_id;
    if (seen.has(id)) fail(`duplicate visual evidence disposition: ${id}`);
    seen.add(id);
    const widthMismatch = mismatches.has(id);
    const missingBeforeRegion = unassessed.has(id);
    if (!widthMismatch && !missingBeforeRegion) fail(`visual evidence disposition does not identify a known limitation: ${id}`);
    const row = selectedCases.get(id);
    const beforeItem = before.get(id);
    const afterItem = after.get(id);
    compare(
      disposition.reason,
      widthMismatch
        ? "before-and-after-measured-container-widths-differ"
        : "historical-before-image-omits-selected-result-region",
      `${id} disposition reason`,
    );
    compare(
      disposition.assessment,
      widthMismatch ? "not-exact-width-comparison" : "unassessed-before-image",
      `${id} disposition assessment`,
    );
    compare(
      disposition.claim,
      widthMismatch
        ? "This pair is not an exact-width visual comparison."
        : "The retained before image does not show the selected result region; no visual before/after judgment is assessed.",
      `${id} disposition claim`,
    );
    compare(disposition.evidence_authority, "static-phoenix-storybook", `${id} disposition evidence authority`);
    for (const key of ["route_path", "scenario", "viewport_css_px", "theme", "zoom", "brand_profile"]) {
      compare(disposition.shared_identity?.[key], row[key], `${id} disposition ${key}`);
      compare(beforeItem.capture[key], afterItem.capture[key], `${id} before/after ${key}`);
    }
    for (const [label, item] of [["before", beforeItem], ["after", afterItem]]) {
      const reference = disposition[`${label}_capture`];
      compare(reference?.run_id, item.run.run_id, `${id} ${label} disposition run ID`);
      compare(reference?.screenshot_path, item.capture.capture.path, `${id} ${label} disposition screenshot path`);
      compare(reference?.screenshot_sha256, item.capture.capture.sha256, `${id} ${label} disposition screenshot SHA-256`);
      compare(reference?.container_css_px, item.capture.container_css_px, `${id} ${label} disposition measured container width`);
      compare(reference?.source_sha256, item.capture.source_sha256, `${id} ${label} disposition source SHA-256`);
      compare(reference?.evidence_authority, "static-phoenix-storybook", `${id} ${label} disposition authority`);
    }
    if (widthMismatch && beforeItem.capture.container_css_px === afterItem.capture.container_css_px) {
      fail(`${id} disposition incorrectly labels an exact-width pair as mismatched`);
    }
    if (missingBeforeRegion && beforeItem.capture.container_css_px !== afterItem.capture.container_css_px) {
      fail(`${id} unassessed baseline disposition unexpectedly has a width mismatch`);
    }
  }
  for (const id of mismatches.keys()) {
    if (!seen.has(id)) fail(`missing measured-width disposition for ${id}`);
  }
  for (const id of unassessed.keys()) {
    if (!seen.has(id)) fail(`missing unassessed baseline disposition for ${id}`);
  }
}

function main(argv) {
  const options = parseArgs(argv);
  const root = path.resolve(options.root);
  if (!existsSync(root) || !statSync(root).isDirectory()) fail(`repository root does not exist: ${root}`);
  const casesFile = inside(root, options.cases, "case crosswalk");
  const evidenceFile = inside(root, options.evidence, "evidence ledger");
  if (!existsSync(casesFile)) fail(`case crosswalk is missing: ${options.cases}`);
  if (!existsSync(evidenceFile)) fail(`evidence ledger is missing: ${options.evidence}`);
  const phaseDir = inside(root, PHASE_REL, "phase evidence directory");
  const casesDocument = readJson(casesFile, "case crosswalk");
  const evidence = readJson(evidenceFile, "evidence ledger");
  const validated = validateCases(root, casesFile, casesDocument);
  const before = latestRows(evidence, "before", validated.byId);
  const after = latestRows(evidence, "after", validated.byId);
  compare(before.size, 160, "matched baseline captures");
  compare(after.size, 160, "current after captures");

  const afterImagePaths = new Map();
  for (const [id, row] of validated.byId) {
    validateReusedBaseline(evidence, before.get(id), row);
    validateCapture(root, phaseDir, row, before.get(id), "before", validated.caseIndexHash);
    validateCapture(root, phaseDir, row, after.get(id), "after", validated.caseIndexHash);
    const imagePath = after.get(id).capture.capture.path;
    const previousId = afterImagePaths.get(imagePath);
    if (previousId) fail(`after ${id} reuses the same screenshot path as ${previousId}: ${imagePath}`);
    afterImagePaths.set(imagePath, id);
  }
  const changedContainerRows = [...validated.byId].filter(([id]) =>
    before.get(id).capture.container_css_px !== after.get(id).capture.container_css_px,
  );
  const exactContainerPairs = validated.byId.size - changedContainerRows.length;
  const changedContainerPairs = validated.byId.size - exactContainerPairs;
  const unassessedBaselineCount = [...validated.byId.values()].filter((row) =>
    row.entry_id === "screen.subscription.detail"
      && ["result_confirmed", "result_failed", "result_pending", "result_unconfirmed"].includes(row.state)
      && ["embedded-320", "embedded-321"].includes(row.width),
  ).length;
  const assessableExactPairs = exactContainerPairs - unassessedBaselineCount;
  const changedByEntry = Object.entries(Object.groupBy(changedContainerRows.map(([, row]) => row.entry_id), (entry) => entry))
    .map(([entry, rows]) => `${entry}: ${rows.length}`)
    .join(", ") || "none";
  validateDispositions(root, options, changedContainerRows, before, after, validated.byId);
  validateReviewFiles(root, options);
  console.log(`Verified 160 selected cases with before/after screenshot coverage, current source bindings, Accrue settled profile, and separate static Storybook authority. Exact measured widths are available for ${assessableExactPairs}/160 visually assessable pairs; ${changedContainerPairs} pairs have different before/after container widths (${changedByEntry}), and ${unassessedBaselineCount} historical subscription embedded result images omit the selected result region and remain unassessed.`);
  return 0;
}

try {
  process.exitCode = main(process.argv.slice(2));
} catch (error) {
  console.error(`VALIDATION FAILED: ${error.message}`);
  process.exitCode = 1;
}
