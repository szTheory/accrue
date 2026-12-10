#!/usr/bin/env node

import { createHash } from "node:crypto";
import { existsSync, readFileSync, statSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const DEFAULT_ROOT = path.resolve(SCRIPT_DIR, "../..");
const PHASE_REL = ".planning/phases/257.2-admin-shared-pattern-remediation";
const SOURCE_PHASE_REL = ".planning/phases/257.1-admin-scenario-design-review-and-coverage";
const SOURCE_REMEDIATION_REL = `${SOURCE_PHASE_REL}/257.1-REMEDIATION.json`;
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

function compareJson(actual, expected, label) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) fail(`${label} differs from its immutable source record`);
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

function validateCapture(root, phaseDir, row, item, mode, caseIndexHash, sourceSnapshots) {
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
      const snapshot = sourceSnapshots.get(source.path);
      if (!snapshot) fail(`${label} has no capture-time source snapshot: ${source.path}`);
      compare(snapshot.capture_sha256, source.sha256, `${label} historical source SHA-256 for ${source.path}`);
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

function validateHistoricalSourceSnapshots(root, phaseDir, evidence, after) {
  const reference = evidence.historical_source_snapshot;
  if (!reference || typeof reference.path !== "string") fail("historical source snapshot manifest is not bound in the evidence ledger");
  const manifestPath = inside(phaseDir, reference.path, "historical source snapshot manifest");
  if (!existsSync(manifestPath)) fail("historical source snapshot manifest is missing");
  const manifestBytes = readFileSync(manifestPath);
  compare(sha256(manifestBytes), reference.sha256, "historical source snapshot manifest SHA-256");
  const manifest = JSON.parse(manifestBytes.toString("utf8"));
  compare(manifest.schema_version, 1, "historical source snapshot schema version");
  compare(manifest.artifact_kind, "phase-257.2-capture-time-source-snapshots", "historical source snapshot artifact kind");
  if (!Array.isArray(manifest.files)) fail("historical source snapshot manifest has no files array");

  const snapshots = new Map();
  for (const entry of manifest.files) {
    if (!entry.source_path || snapshots.has(entry.source_path)) fail(`historical source snapshot path is blank or repeated: ${entry.source_path}`);
    if (!/^[a-f0-9]{64}$/.test(entry.capture_sha256 || "")) fail(`historical source snapshot hash is malformed: ${entry.source_path}`);
    if (!/^[a-f0-9]{40}$/.test(entry.revision || "")) fail(`historical source snapshot revision is malformed: ${entry.source_path}`);
    const snapshotPath = inside(phaseDir, entry.snapshot_path, `historical source snapshot ${entry.source_path}`);
    if (!existsSync(snapshotPath)) fail(`historical source snapshot is missing: ${entry.source_path}`);
    const snapshotBytes = readFileSync(snapshotPath);
    compare(snapshotBytes.length, entry.bytes, `historical source snapshot byte length for ${entry.source_path}`);
    compare(sha256(snapshotBytes), entry.capture_sha256, `historical source snapshot SHA-256 for ${entry.source_path}`);
    snapshots.set(entry.source_path, entry);
  }

  const expected = new Map();
  for (const item of after.values()) {
    for (const source of item.capture.source_paths || []) {
      const previous = expected.get(source.path);
      if (previous && previous !== source.sha256) fail(`after captures contain inconsistent historical source hashes for ${source.path}`);
      expected.set(source.path, source.sha256);
    }
  }
  compare(snapshots.size, expected.size, "historical source snapshot coverage count");
  for (const [sourcePath, captureSha256] of expected) {
    const entry = snapshots.get(sourcePath);
    if (!entry) fail(`historical source snapshot is missing from the manifest: ${sourcePath}`);
    compare(entry.capture_sha256, captureSha256, `manifest source SHA-256 for ${sourcePath}`);
  }
  return snapshots;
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

function validateSourceReconciliation(root, document, selectedCases, after, options) {
  const sourcePath = inside(root, SOURCE_REMEDIATION_REL, "canonical remediation source");
  if (!existsSync(sourcePath)) fail(`canonical remediation source is missing: ${SOURCE_REMEDIATION_REL}`);
  const sourceBytes = readFileSync(sourcePath);
  const source = readJson(sourcePath, "canonical remediation source");
  const reconciliation = document.source_reconciliation;
  if (!reconciliation || !Array.isArray(document.source_findings)) {
    fail("source finding dispositions are missing");
  }
  compare(reconciliation.path, SOURCE_REMEDIATION_REL, "canonical remediation source path");
  compare(reconciliation.sha256, sha256(sourceBytes), "canonical remediation source SHA-256");
  if (!Array.isArray(source.findings)) fail("canonical remediation source has no findings array");
  const findingsById = new Map(source.findings.map((finding) => [finding.canonical_finding_id, finding]));
  if (findingsById.size !== source.findings.length) fail("canonical remediation source contains duplicate finding IDs");
  if (document.source_findings.length !== source.findings.length) {
    fail(`source finding dispositions count differs: expected ${source.findings.length}, got ${document.source_findings.length}`);
  }

  const batchFiles = new Map();
  const aliasToSelected = new Map();
  const normalizeCaseAlias = (value) => value.replace(/^(?:billing-records|customer-subscription)::/, "");
  const addAlias = (alias, row) => {
    if (!alias) return;
    const normalized = normalizeCaseAlias(alias);
    const values = aliasToSelected.get(normalized) || new Map();
    values.set(row.canonical_case_id, row);
    aliasToSelected.set(normalized, values);
  };
  for (const row of selectedCases.values()) {
    addAlias(row.canonical_case_id, row);
    addAlias(row.source_case_id, row);
    addAlias(row.bare_case_id, row);
  }

  const sourceIndexes = new Map();
  for (const row of source.findings) {
    if (!row.source_ledger_path || !row.source_ledger_sha256 || !row.source_record_pointer) {
      fail(`${row.canonical_finding_id} canonical source pointer is incomplete`);
    }
    const ledgerFile = inside(root, path.join(SOURCE_PHASE_REL, row.source_ledger_path), "canonical finding source ledger");
    if (!existsSync(ledgerFile)) fail(`${row.canonical_finding_id} source ledger is missing: ${row.source_ledger_path}`);
    let ledger = sourceIndexes.get(row.source_ledger_path);
    if (!ledger) {
      const bytes = readFileSync(ledgerFile);
      compare(sha256(bytes), row.source_ledger_sha256, `${row.source_ledger_path} source ledger SHA-256`);
      ledger = readJson(ledgerFile, `${row.source_ledger_path} source ledger`);
      sourceIndexes.set(row.source_ledger_path, ledger);
      batchFiles.set(row.source_ledger_path, row.source_ledger_sha256);
    }
    const pointer = row.source_record_pointer;
    const originalRecord = ledger[pointer.array]?.[pointer.index];
    if (!originalRecord) fail(`${row.canonical_finding_id} source pointer does not resolve`);
    compare(originalRecord[pointer.key], pointer.value, `${row.canonical_finding_id} source pointer identity`);
    compareJson(row.source_record, originalRecord, `${row.canonical_finding_id} source record`);
  }

  const proposalIds = new Set(Array.from({ length: 11 }, (_, index) => `257.${index + 3}`));
  const seen = new Set();
  for (const row of document.source_findings) {
    const id = row.canonical_finding_id;
    if (typeof id !== "string" || !id) fail("source finding disposition has a blank canonical ID");
    if (seen.has(id)) fail(`duplicate source finding disposition: ${id}`);
    seen.add(id);
    const original = findingsById.get(id);
    if (!original) fail(`orphan source finding disposition: ${id}`);
    for (const key of [
      "batch", "source_finding_id", "source_ledger_path", "source_ledger_sha256",
      "source_record_pointer", "source_record", "source_disposition", "affected_case_ids",
    ]) compareJson(row[key], original[key], `${id} ${key}`);
    if (!Array.isArray(row.residual_case_ids) || !Array.isArray(row.selected_case_overlap)) {
      fail(`${id} lacks explicit selected and residual case identities`);
    }
    const sourceCases = original.affected_case_ids || [];
    const matched = sourceCases.map((sourceCaseId) => {
      const aliases = aliasToSelected.get(normalizeCaseAlias(sourceCaseId));
      if (!aliases || aliases.size !== 1) return null;
      return { source_case_id: sourceCaseId, row: [...aliases.values()][0] };
    });
    const overlap = matched.filter(Boolean).map((item) => item.source_case_id);
    compareJson(row.selected_case_overlap, overlap, `${id} selected case overlap`);

    if (row.terminal_status === "repaired") {
      if (!sourceCases.length || overlap.length !== sourceCases.length) {
        fail(`${id} cannot be marked repaired because its complete source case set is not in the selected 160 cases`);
      }
      const repair = row.repair_evidence;
      if (!repair || !Array.isArray(repair.case_ids) || !Array.isArray(repair.capture_refs)) {
        fail(`${id} repaired disposition lacks current selected case evidence`);
      }
      compareJson(repair.case_ids, sourceCases, `${id} repaired case IDs`);
      compare(repair.capture_refs.length, sourceCases.length, `${id} repaired capture count`);
      for (let index = 0; index < sourceCases.length; index += 1) {
        const selected = matched[index]?.row;
        const current = selected && after.get(selected.canonical_case_id);
        if (!current) fail(`${id} repaired case has no current after receipt: ${sourceCases[index]}`);
        const reference = repair.capture_refs[index];
        compare(reference?.source_case_id, sourceCases[index], `${id} repaired source case ID`);
        compare(reference?.canonical_case_id, selected.canonical_case_id, `${id} repaired canonical case ID`);
        compare(reference?.run_id, current.run.run_id, `${id} repaired current run ID`);
        compare(reference?.screenshot_path, current.capture.capture.path, `${id} repaired current screenshot path`);
        compare(reference?.screenshot_sha256, current.capture.capture.sha256, `${id} repaired current screenshot SHA-256`);
      }
      const report = repair.independent_review;
      const expertPath = inside(root, `${PHASE_REL}/257.2-EXPERT-REVIEW.md`, "independent expert review");
      if (!report || report.path !== `${PHASE_REL}/257.2-EXPERT-REVIEW.md` || !existsSync(expertPath)) {
        fail(`${id} repaired disposition lacks the current independent expert review`);
      }
      compare(report.sha256, sha256(readFileSync(expertPath)), `${id} independent expert review SHA-256`);
      if (!/no material blocker/i.test(readFileSync(expertPath, "utf8"))) fail(`${id} expert review does not accept the selected after-state`);
      if (row.followup_proposal_id) fail(`${id} repaired disposition cannot also claim a residual follow-up`);
      if (row.residual_case_ids.length) fail(`${id} repaired disposition has residual case IDs`);
    } else if (row.terminal_status === "source-backed-equivalent") {
      const sourceAllowsEquivalence = original.severity === "strength"
        || ["preserve", "dispositioned_provenance_note"].includes(original.source_status);
      if (!sourceAllowsEquivalence) fail(`${id} cannot be marked equivalent without a source-backed strength or dispositioned provenance note`);
      const equivalence = row.equivalence_evidence;
      if (!equivalence || typeof equivalence.rationale !== "string" || equivalence.rationale.trim().length < 40) {
        fail(`${id} equivalent disposition lacks a source-grounded rationale`);
      }
      if (/hash/i.test(equivalence.rationale) && !/source (?:record|status|finding)/i.test(equivalence.rationale)) {
        fail(`${id} cannot claim equivalence from matching image hashes alone`);
      }
      compare(equivalence.source_status, original.source_status, `${id} equivalent source status`);
      compare(equivalence.source_severity, original.severity, `${id} equivalent source severity`);
      compareJson(equivalence.exact_evidence, original.exact_evidence || [], `${id} source evidence references`);
      if (row.followup_proposal_id) fail(`${id} equivalent disposition cannot also claim a residual follow-up`);
      if (row.residual_case_ids.length) fail(`${id} equivalent disposition has residual case IDs`);
    } else if (row.terminal_status === "follow-up-assigned") {
      if (!proposalIds.has(row.followup_proposal_id)) fail(`${id} has no bounded assigned follow-up slot`);
      if (row.decision_status !== "OWNER-APPROVED") fail(`${id} follow-up assignment lacks the owner's approval`);
      compareJson(row.residual_case_ids, sourceCases, `${id} residual source case IDs`);
    } else {
      fail(`${id} has an unsupported terminal disposition: ${row.terminal_status}`);
    }
  }
  for (const id of findingsById.keys()) {
    if (!seen.has(id)) fail(`missing source finding disposition: ${id}`);
  }
  if (!Array.isArray(document.owner_feedback_dispositions)) fail("owner feedback dispositions are missing");
  if (!Array.isArray(source.owner_feedback)) fail("canonical remediation source has no owner feedback array");
  compare(document.owner_feedback_dispositions.length, source.owner_feedback.length, "owner feedback disposition count");
  const sourceOwners = new Map(source.owner_feedback.map((row) => [row.ref, row]));
  const seenOwners = new Set();
  for (const row of document.owner_feedback_dispositions) {
    const ref = row.ref;
    if (typeof ref !== "string" || !ref) fail("owner feedback disposition has a blank reference");
    if (seenOwners.has(ref)) fail(`duplicate owner feedback disposition: ${ref}`);
    seenOwners.add(ref);
    const original = sourceOwners.get(ref);
    if (!original) fail(`orphan owner feedback disposition: ${ref}`);
    compareJson(row.source_record, original, `${ref} owner feedback source record`);
    if (row.terminal_status !== "follow-up-assigned") fail(`${ref} owner feedback must retain a bounded assigned follow-up`);
    if (!proposalIds.has(row.followup_proposal_id)) fail(`${ref} owner feedback has no bounded assigned follow-up slot`);
    if (row.decision_status !== "OWNER-APPROVED") fail(`${ref} owner feedback assignment lacks the owner's approval`);
  }
  for (const ref of sourceOwners.keys()) {
    if (!seenOwners.has(ref)) fail(`missing owner feedback disposition: ${ref}`);
  }

  const notePath = inside(root, reconciliation.owner_feedback_note_path, "owner feedback note");
  if (!existsSync(notePath)) fail("owner feedback note is missing");
  compare(reconciliation.owner_feedback_note_sha256, sha256(readFileSync(notePath)), "owner feedback note SHA-256");
  const indexPath = inside(root, reconciliation.owner_feedback_index_path, "owner feedback image index");
  if (!existsSync(indexPath)) fail("owner feedback image index is missing");
  compare(reconciliation.owner_feedback_index_sha256, sha256(readFileSync(indexPath)), "owner feedback image index SHA-256");
  const imageIndex = readJson(indexPath, "owner feedback image index");
  const indexDir = path.dirname(reconciliation.owner_feedback_index_path);
  const imagesByName = new Map((imageIndex.images || []).map((image) => [image.file, image]));
  for (const owner of source.owner_feedback) {
    for (const image of owner.owner_image_refs || []) {
      const indexed = imagesByName.get(image.file);
      if (!indexed) fail(`${owner.ref} owner image is absent from the source index: ${image.file}`);
      compare(indexed.sha256, image.sha256, `${owner.ref} owner image index SHA-256`);
      const imagePath = inside(root, path.join(indexDir, image.file), "owner feedback image");
      if (!existsSync(imagePath)) fail(`${owner.ref} owner feedback image is missing: ${image.file}`);
      compare(sha256(readFileSync(imagePath)), image.sha256, `${owner.ref} owner feedback image SHA-256`);
    }
  }

  const batchesPath = inside(root, reconciliation.specimen_case_source_path, "specimen case source");
  if (!existsSync(batchesPath)) fail("shared specimen case source is missing");
  compare(reconciliation.specimen_case_source_sha256, sha256(readFileSync(batchesPath)), "shared specimen case source SHA-256");
  const batches = readJson(batchesPath, "shared specimen case source");
  const specimenBatchNames = ["shared-controls", "shared-evidence", "shared-patterns"];
  compareJson(reconciliation.specimen_batch_names, specimenBatchNames, "shared documentation specimen batch names");
  const specimenBatches = specimenBatchNames.map((name) => batches.batches.find((batch) => batch.name === name));
  if (specimenBatches.some((batch) => !batch)) fail("one or more shared documentation specimen batches are missing");
  const specimenIds = specimenBatches.flatMap((batch) => batch.case_ids || []);
  if (new Set(specimenIds).size !== specimenIds.length) fail("shared documentation specimen case IDs are duplicated");
  const followupPath = `${PHASE_REL}/257.2-FOLLOWUPS.md`;
  if (options.followups || options.require_assigned_followups) {
    validateFollowups(root, options, document, source, specimenIds, followupPath);
  }
  return {
    findingCount: source.findings.length,
    ownerCount: source.owner_feedback.length,
    repairedCount: document.source_findings.filter((row) => row.terminal_status === "repaired").length,
    equivalentCount: document.source_findings.filter((row) => row.terminal_status === "source-backed-equivalent").length,
    assignedCount: document.source_findings.filter((row) => row.terminal_status === "follow-up-assigned").length,
    specimenCount: specimenIds.length,
    ledgerCount: batchFiles.size,
  };
}

function parseFollowups(text, file) {
  const start = "<!-- phase-257.2-followups-json:start -->";
  const end = "<!-- phase-257.2-followups-json:end -->";
  const startIndex = text.indexOf(start);
  const endIndex = text.indexOf(end);
  if (startIndex === -1 || endIndex <= startIndex) fail(`follow-up proposal manifest is missing from ${file}`);
  try {
    return JSON.parse(text.slice(startIndex + start.length, endIndex).trim());
  } catch (error) {
    fail(`follow-up proposal manifest is invalid JSON: ${error.message}`);
  }
}

function validateFollowups(root, options, dispositions, source, specimenIds, followupPath) {
  const file = inside(root, options.followups || followupPath, "bounded follow-up proposals");
  if (!existsSync(file)) fail(`bounded follow-up proposals are missing: ${options.followups || followupPath}`);
  const manifest = parseFollowups(readFileSync(file, "utf8"), options.followups || followupPath);
  compare(manifest.schema_version, 1, "follow-up proposal schema version");
  compare(manifest.artifact_kind, "phase-257.2-owner-approved-followups", "follow-up assignment artifact kind");
  compare(manifest.source_reconciliation?.remediation_path, SOURCE_REMEDIATION_REL, "follow-up source remediation path");
  compare(manifest.source_reconciliation?.remediation_sha256, dispositions.source_reconciliation.sha256, "follow-up source remediation SHA-256");
  compare(manifest.source_reconciliation?.batches_path, dispositions.source_reconciliation.specimen_case_source_path, "follow-up specimen source path");
  compare(manifest.source_reconciliation?.batches_sha256, dispositions.source_reconciliation.specimen_case_source_sha256, "follow-up specimen source SHA-256");
  compareJson(dispositions.owner_decision, manifest.owner_decision, "dispositions owner decision");
  compare(dispositions.owner_decision_manifest_path, path.relative(root, file), "dispositions owner decision manifest path");
  compare(dispositions.owner_decision_manifest_sha256, sha256(readFileSync(file)), "dispositions owner decision manifest SHA-256");
  compareJson(
    dispositions.owner_feedback_addenda_refs,
    (manifest.owner_scope_addenda?.entries || []).map(({ feedback_ref, assigned_phase_ids }) => ({ feedback_ref, assigned_phase_ids })),
    "dispositions owner feedback addendum assignments",
  );
  if (!Array.isArray(manifest.proposals)) fail("follow-up assignment manifest has no proposals array");
  const decision = manifest.owner_decision;
  if (!decision || typeof decision !== "object") fail("follow-up assignments lack the recorded owner decision");
  compare(manifest.decision_status, "OWNER-APPROVED", "follow-up decision status");
  compare(decision.decision_id, "OWNER-DECISION-2026-11-13-01", "follow-up owner decision ID");
  compare(decision.outcome, "accept", "follow-up owner decision outcome");
  compare(decision.source, "Owner selected option 1 in the Codex conversation on 2026-11-13.", "follow-up owner decision source");
  compare(decision.recorded_at, "2026-11-13", "follow-up owner decision date");
  compareJson(decision.approved_proposal_ids, Array.from({ length: 11 }, (_, index) => `257.${index + 3}`), "owner-approved follow-up slot IDs");
  if (typeof decision.scope_boundary !== "string" || !/does not implement|does not activate/i.test(decision.scope_boundary)) {
    fail("owner decision does not preserve the phase implementation boundary");
  }
  const proposalById = new Map();
  for (const proposal of manifest.proposals) {
    if (proposalById.has(proposal.proposal_id)) fail(`duplicate proposed follow-up slot: ${proposal.proposal_id}`);
    proposalById.set(proposal.proposal_id, proposal);
    if (proposal.decision_status !== "OWNER-APPROVED") fail(`${proposal.proposal_id} lacks owner approval`);
    compare(proposal.owner_decision?.decision_id, decision.decision_id, `${proposal.proposal_id} owner decision ID`);
    compare(proposal.owner_decision?.source, decision.source, `${proposal.proposal_id} owner decision source`);
    compare(proposal.owner_decision?.recorded_at, decision.recorded_at, `${proposal.proposal_id} owner decision date`);
    compare(proposal.owner_decision?.outcome, decision.outcome, `${proposal.proposal_id} owner decision outcome`);
    for (const key of ["scope", "task_consequence", "accountable_role", "acceptance", "dependencies"]) {
      if (!proposal[key] || (Array.isArray(proposal[key]) && proposal[key].length === 0)) fail(`${proposal.proposal_id} lacks ${key}`);
    }
    for (const dependency of proposal.dependencies) {
      if (dependency !== "257.2" && !/^257\.(?:[3-9]|1[0-3])$/.test(dependency)) {
        fail(`${proposal.proposal_id} has an unsupported dependency: ${dependency}`);
      }
    }
  }
  compare(proposalById.size, 11, "owner-approved follow-up slot count");
  for (const proposalId of Array.from({ length: 11 }, (_, index) => `257.${index + 3}`)) {
    if (!proposalById.has(proposalId)) fail(`missing bounded follow-up proposal: ${proposalId}`);
  }

  const dispositionsByFinding = new Map(dispositions.source_findings.map((row) => [row.canonical_finding_id, row]));
  const canonicalByFinding = new Map(source.findings.map((row) => [row.canonical_finding_id, row]));
  const ownerSourceByRef = new Map(source.owner_feedback.map((row) => [row.ref, row]));
  const expectedFindings = new Map(dispositions.source_findings
    .filter((row) => row.terminal_status === "follow-up-assigned")
    .map((row) => [row.canonical_finding_id, row.followup_proposal_id]));
  const expectedOwners = new Map(dispositions.owner_feedback_dispositions
    .map((row) => [row.ref, row.followup_proposal_id]));
  const seenFindings = new Set();
  const seenOwners = new Set();
  for (const proposal of proposalById.values()) {
    for (const id of proposal.canonical_finding_ids || []) {
      if (seenFindings.has(id)) fail(`source finding is assigned to multiple proposals: ${id}`);
      seenFindings.add(id);
      if (expectedFindings.get(id) !== proposal.proposal_id) fail(`${id} proposal assignment differs from its disposition`);
    }
    for (const ref of proposal.owner_feedback_refs || []) {
      if (seenOwners.has(ref)) fail(`owner feedback is assigned to multiple proposals: ${ref}`);
      seenOwners.add(ref);
      if (expectedOwners.get(ref) !== proposal.proposal_id) fail(`${ref} proposal assignment differs from its disposition`);
    }
    for (const key of ["canonical_finding_ids", "owner_feedback_refs", "secondary_owner_feedback_refs", "source_batches", "catalog_entries", "jobs", "source_paths", "case_ids"]) {
      if (!Array.isArray(proposal[key])) fail(`${proposal.proposal_id} lacks its exact ${key} set`);
    }

    const assignedRows = (proposal.canonical_finding_ids || []).map((id) => {
      const canonical = canonicalByFinding.get(id);
      const disposition = dispositionsByFinding.get(id);
      if (!canonical || !disposition) fail(`${proposal.proposal_id} contains an unknown canonical finding: ${id}`);
      return { canonical, disposition };
    });
    const assignedOwnerRows = proposal.owner_feedback_refs.map((ref) => {
      const owner = ownerSourceByRef.get(ref);
      if (!owner) fail(`${proposal.proposal_id} contains an unknown owner feedback reference: ${ref}`);
      return owner;
    });
    const exactSet = (values) => [...values].sort();
    for (const key of ["canonical_finding_ids", "owner_feedback_refs", "secondary_owner_feedback_refs", "source_batches", "catalog_entries", "jobs", "source_paths", "case_ids"]) {
      const values = proposal[key];
      if (new Set(values).size !== values.length) fail(`${proposal.proposal_id} contains duplicate values in ${key}`);
    }
    compareJson(exactSet(proposal.source_batches), exactSet(new Set(assignedRows.map(({ canonical }) => canonical.batch))), `${proposal.proposal_id} source batch set`);
    compareJson(exactSet(proposal.catalog_entries), exactSet(new Set([
      ...assignedRows.flatMap(({ canonical }) => canonical.affected_catalog_entries || []),
      ...assignedOwnerRows.flatMap((owner) => owner.catalog_entries || []),
    ])), `${proposal.proposal_id} catalog entry set`);
    compareJson(exactSet(proposal.jobs), exactSet(new Set([
      ...assignedRows.flatMap(({ canonical }) => canonical.affected_jobs || []),
      ...assignedOwnerRows.flatMap((owner) => owner.jobs || []),
    ])), `${proposal.proposal_id} job set`);
    compareJson(exactSet(proposal.source_paths), exactSet(new Set([
      ...assignedRows.flatMap(({ canonical }) => canonical.source_paths || []),
      ...assignedOwnerRows.flatMap((owner) => owner.shared_source_owners || []),
    ])), `${proposal.proposal_id} source path set`);
    compareJson(exactSet(proposal.case_ids), exactSet(new Set(assignedRows.flatMap(({ disposition }) => disposition.residual_case_ids || []))), `${proposal.proposal_id} affected case ID set`);
    compare(proposal.case_count, new Set(assignedRows.flatMap(({ disposition }) => disposition.residual_case_ids || [])).size, `${proposal.proposal_id} affected case count`);
    const severityCounts = {};
    for (const { canonical } of assignedRows) severityCounts[canonical.severity] = (severityCounts[canonical.severity] || 0) + 1;
    compareJson(
      Object.fromEntries(Object.entries(proposal.severity_counts || {}).sort(([left], [right]) => left.localeCompare(right))),
      Object.fromEntries(Object.entries(severityCounts).sort(([left], [right]) => left.localeCompare(right))),
      `${proposal.proposal_id} source severity counts`,
    );
    const expectedSecondaryOwners = dispositions.owner_feedback_dispositions
      .filter((row) => (row.secondary_dependencies || []).length > 0
        && (row.followup_proposal_id === proposal.proposal_id
          || row.secondary_dependencies.includes(proposal.proposal_id)))
      .map((row) => row.ref)
      .sort();
    compareJson(exactSet(proposal.secondary_owner_feedback_refs), expectedSecondaryOwners, `${proposal.proposal_id} secondary owner feedback refs`);
  }
  compareJson([...seenFindings].sort(), [...expectedFindings.keys()].sort(), "follow-up finding ID set");
  compareJson([...seenOwners].sort(), [...expectedOwners.keys()].sort(), "follow-up owner observation set");
  const specimenProposal = proposalById.get("257.12");
  compareJson(specimenProposal.documentation_case_ids, specimenIds, "1,130 shared registry/contract case identities");
  validateOwnerFeedbackAddenda(root, manifest.owner_scope_addenda, proposalById);
  if (!options.allow_proposed_followups && !options.require_assigned_followups) {
    fail("owner-approved follow-up assignments require --require-assigned-followups");
  }
}

function validateOwnerFeedbackAddenda(root, addenda, proposalById) {
  if (!addenda || typeof addenda !== "object") fail("source-linked owner feedback addenda are missing");
  const noteFile = inside(root, addenda.provenance?.note_path, "owner feedback addendum note");
  const indexFile = inside(root, addenda.provenance?.index_path, "owner feedback addendum image index");
  if (!existsSync(noteFile)) fail("owner feedback addendum note is missing");
  if (!existsSync(indexFile)) fail("owner feedback addendum image index is missing");
  compare(addenda.provenance.note_sha256, sha256(readFileSync(noteFile)), "owner feedback addendum note SHA-256");
  compare(addenda.provenance.index_sha256, sha256(readFileSync(indexFile)), "owner feedback addendum index SHA-256");
  const imageIndex = readJson(indexFile, "owner feedback addendum image index");
  const imageDir = path.dirname(addenda.provenance.index_path);
  const imagesByName = new Map((imageIndex.images || []).map((image) => [image.file, image]));
  if (!Array.isArray(addenda.entries)) fail("owner feedback addenda have no entries array");
  compare(addenda.entries.length, 11, "2026-11-13 owner feedback addendum count");
  const seen = new Set();
  for (const entry of addenda.entries) {
    if (typeof entry.feedback_ref !== "string" || !entry.feedback_ref) fail("owner feedback addendum has a blank reference");
    if (seen.has(entry.feedback_ref)) fail(`duplicate owner feedback addendum: ${entry.feedback_ref}`);
    seen.add(entry.feedback_ref);
    for (const key of ["observation", "catalog_entries", "states", "scenario_routes", "source_paths", "owner_consequence", "assigned_phase_ids", "evidence_refs", "uncertainty"]) {
      if (!entry[key] || (Array.isArray(entry[key]) && key !== "evidence_refs" && entry[key].length === 0)) {
        fail(`${entry.feedback_ref} owner feedback addendum lacks ${key}`);
      }
    }
    for (const phaseId of entry.assigned_phase_ids) {
      if (!proposalById.has(phaseId)) fail(`${entry.feedback_ref} is assigned to an unapproved phase ${phaseId}`);
    }
    for (const sourcePath of entry.source_paths) {
      const sourceFile = inside(root, sourcePath, `${entry.feedback_ref} owner feedback source`);
      if (!existsSync(sourceFile)) fail(`${entry.feedback_ref} owner feedback source is missing: ${sourcePath}`);
    }
    for (const evidenceRef of entry.evidence_refs) {
      const indexed = imagesByName.get(evidenceRef.file);
      if (!indexed) fail(`${entry.feedback_ref} screenshot is absent from the owner feedback index: ${evidenceRef.file}`);
      compare(indexed.sha256, evidenceRef.sha256, `${entry.feedback_ref} indexed screenshot SHA-256`);
      const imageFile = inside(root, path.join(imageDir, evidenceRef.file), `${entry.feedback_ref} owner screenshot`);
      if (!existsSync(imageFile)) fail(`${entry.feedback_ref} owner screenshot is missing: ${evidenceRef.file}`);
      compare(sha256(readFileSync(imageFile)), evidenceRef.sha256, `${entry.feedback_ref} screenshot SHA-256`);
    }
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
  const sourceSnapshots = validateHistoricalSourceSnapshots(root, phaseDir, evidence, after);
  compare(before.size, 160, "matched baseline captures");
  compare(after.size, 160, "current after captures");

  const afterImagePaths = new Map();
  for (const [id, row] of validated.byId) {
    validateReusedBaseline(evidence, before.get(id), row);
    validateCapture(root, phaseDir, row, before.get(id), "before", validated.caseIndexHash, sourceSnapshots);
    validateCapture(root, phaseDir, row, after.get(id), "after", validated.caseIndexHash, sourceSnapshots);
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
  if (options.allow_proposed_followups || options.require_assigned_followups || options.followups) {
    const dispositionFile = inside(root, options.dispositions, "visual and source dispositions");
    const dispositionDocument = readJson(dispositionFile, "visual and source dispositions");
    const sourceSummary = validateSourceReconciliation(root, dispositionDocument, validated.byId, after, options);
    if (sourceSummary) console.log(`Source reconciliation: ${sourceSummary.findingCount} canonical findings, ${sourceSummary.ownerCount} historical owner observations; ${sourceSummary.repairedCount} repaired, ${sourceSummary.equivalentCount} source-backed, ${sourceSummary.assignedCount} assigned across 11 owner-approved follow-up slots; ${sourceSummary.specimenCount} static registry/contract IDs retained.`);
  }
  validateReviewFiles(root, options);
  console.log(`Verified 160 selected cases with before/after screenshot coverage, capture-time source snapshots, Accrue settled profile, and separate static Storybook authority. Exact measured widths are available for ${assessableExactPairs}/160 visually assessable pairs; ${changedContainerPairs} pairs have different before/after container widths (${changedByEntry}), and ${unassessedBaselineCount} historical subscription embedded result images omit the selected result region and remain unassessed.`);
  return 0;
}

try {
  process.exitCode = main(process.argv.slice(2));
} catch (error) {
  console.error(`VALIDATION FAILED: ${error.message}`);
  process.exitCode = 1;
}
