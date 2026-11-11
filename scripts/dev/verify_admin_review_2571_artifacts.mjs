import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { existsSync, readFileSync, realpathSync, statSync } from "node:fs";
import { mkdtemp, rm, writeFile } from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { test } from "node:test";

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const DEFAULT_ROOT = path.resolve(SCRIPT_DIR, "../..");
const ROOT = path.resolve(process.env.ADMIN_REVIEW_2571_ROOT || DEFAULT_ROOT);
const PHASE_DIR = path.join(ROOT, ".planning/phases/257.1-admin-scenario-design-review-and-coverage");
const CATALOG_PATH = path.join(PHASE_DIR, "257.1-CATALOG.json");
const PILOT_PATH = path.join(PHASE_DIR, "257.1-PILOT-LEDGER.json");
const BATCHES_PATH = path.join(PHASE_DIR, "257.1-BATCHES.json");
const TRANSITIONS_PATH = path.join(PHASE_DIR, "257.1-TRANSITIONS.json");
const WIDTHS = ["viewport-320", "viewport-321", "viewport-1280", "embedded-320", "embedded-321"];
const THEMES = ["light", "dark"];
const ASSESSMENT_FIELDS = [
  "purpose",
  "hierarchy",
  "grid",
  "typography",
  "density",
  "domain_language",
  "recognition_burden",
  "brand",
  "controls",
  "feedback",
  "recovery",
  "return",
];
const GENERIC_REASONS = new Set(["looks good", "looks fine", "good", "pass", "ok", "n/a", "reviewed"]);

export function phaseCatalogExportAllowed(requested, cwd) {
  const targets = [
    "../.planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-CATALOG.json",
    "../.planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-CATALOG.json",
  ].map((relative) => path.resolve(cwd, relative));

  return targets.includes(path.resolve(cwd, requested));
}

function fail(message) {
  throw new Error(message);
}

function sha256(bytes) {
  return createHash("sha256").update(bytes).digest("hex");
}

function nonEmpty(value, label) {
  if (typeof value !== "string" || !value.trim()) fail(`${label} is empty`);
  if (GENERIC_REASONS.has(value.trim().toLowerCase())) fail(`${label} is generic`);
}

function assertUnique(values, label) {
  const seen = new Set();
  const duplicates = [];
  for (const value of values) {
    if (seen.has(value)) duplicates.push(value);
    seen.add(value);
  }
  if (duplicates.length) fail(`${label} contains duplicate IDs: ${[...new Set(duplicates)].join(", ")}`);
  return values;
}

function assertExactSet(actual, expected, label) {
  assertUnique(actual, `${label} actual set`);
  const actualSorted = [...actual].sort();
  const expectedSorted = [...expected].sort();
  const missing = expectedSorted.filter((id) => !actualSorted.includes(id));
  const extra = actualSorted.filter((id) => !expectedSorted.includes(id));
  if (missing.length || extra.length) {
    fail(`${label} differs: missing=${JSON.stringify(missing.slice(0, 30))}; extra=${JSON.stringify(extra.slice(0, 30))}`);
  }
}

function resolvedInside(root, candidate, label) {
  if (path.isAbsolute(candidate)) fail(`${label} must be phase-relative: ${candidate}`);
  const absolute = path.resolve(root, candidate);
  const relative = path.relative(root, absolute);
  if (relative === ".." || relative.startsWith(`..${path.sep}`) || path.isAbsolute(relative)) {
    fail(`${label} escapes its root: ${candidate}`);
  }
  if (!existsSync(absolute)) fail(`${label} does not exist: ${candidate}`);
  const realRoot = realpathSync(root);
  const realCandidate = realpathSync(absolute);
  const realRelative = path.relative(realRoot, realCandidate);
  if (realRelative === ".." || realRelative.startsWith(`..${path.sep}`) || path.isAbsolute(realRelative)) {
    fail(`${label} resolves through a symlink outside its root: ${candidate}`);
  }
  return realCandidate;
}

function readJson(file, label) {
  try {
    return JSON.parse(readFileSync(file, "utf8"));
  } catch (error) {
    fail(`${label} cannot be read as JSON: ${error.message}`);
  }
}

function catalogExpected(catalog) {
  if (!Array.isArray(catalog.entries) || catalog.entries.length === 0) fail("catalog entries are empty or missing");
  const entryIds = assertUnique(catalog.entries.map((entry) => entry.id), "catalog entry IDs");
  const stateIds = [];
  const caseIds = [];
  const nonApplicable = [];
  for (const entry of catalog.entries) {
    if (!Array.isArray(entry.state_matrix)) fail(`${entry.id} has no state matrix`);
    const applicableNames = entry.state_matrix.filter((state) => state.applicable).map((state) => state.name);
    assertUnique(applicableNames, `${entry.id} applicable state names`);
    for (const [stateIndex, state] of entry.state_matrix.entries()) {
      const stateId = `${entry.id}::${state.name}`;
      if (state.applicable) {
        stateIds.push(stateId);
        for (const theme of THEMES) for (const width of WIDTHS) caseIds.push(`${stateId}::${theme}::${width}`);
      } else {
        nonEmpty(state.reason, `${stateId} exclusion reason`);
        nonApplicable.push({
          id: `${stateId}::excluded-row-${String(stateIndex + 1).padStart(2, "0")}`,
          entry_id: entry.id,
          state: state.name,
          reason: state.reason,
          source: state.source || "",
          story: state.story || "",
          source_index: stateIndex,
        });
      }
    }
  }
  assertUnique(stateIds, "catalog state IDs");
  assertUnique(caseIds, "catalog visual case IDs");
  return { entryIds, stateIds, caseIds, nonApplicable };
}

function sourceMismatches(catalog) {
  const digests = catalog.source_file_digests;
  if (!digests || !Object.keys(digests).length) fail("catalog source_file_digests is empty");
  return Object.entries(digests).flatMap(([relative, expected]) => {
    const absolute = path.resolve(ROOT, relative);
    const local = path.relative(ROOT, absolute);
    if (local === ".." || local.startsWith(`..${path.sep}`) || path.isAbsolute(local)) {
      return [{ path: relative, expected, actual: "outside-root" }];
    }
    if (!existsSync(absolute) || !statSync(absolute).isFile()) return [{ path: relative, expected, actual: "missing" }];
    const actual = sha256(readFileSync(absolute));
    return actual === expected ? [] : [{ path: relative, expected, actual }];
  });
}

function pngInfo(bytes, label) {
  const signature = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  if (bytes.length < 24 || !bytes.subarray(0, 8).equals(signature)) fail(`${label} is not a PNG`);
  return { width: bytes.readUInt32BE(16), height: bytes.readUInt32BE(20) };
}

function validateCapture(capture, runId) {
  nonEmpty(capture.id, "capture ID");
  nonEmpty(capture.path, `${capture.id} path`);
  if (capture.run_id !== runId) fail(`${capture.id} belongs to a different run`);
  if (!Number.isInteger(capture.viewport_css_px) || capture.viewport_css_px < 1) fail(`${capture.id} viewport is not an integer CSS width`);
  if (!Number.isFinite(capture.container_css_px) || capture.container_css_px < 1) fail(`${capture.id} preview container width is invalid`);
  if (capture.zoom !== 1) fail(`${capture.id} browser zoom is not 100%`);
  if (!THEMES.includes(capture.theme)) fail(`${capture.id} has an unknown theme`);
  const absolute = resolvedInside(PHASE_DIR, capture.path, `${capture.id} image`);
  const bytes = readFileSync(absolute);
  const digest = sha256(bytes);
  if (digest !== capture.sha256) fail(`${capture.id} image SHA-256 mismatch`);
  const dimensions = pngInfo(bytes, capture.id);
  if (capture.image_width !== dimensions.width || capture.image_height !== dimensions.height) {
    fail(`${capture.id} PNG dimensions do not match the recorded dimensions`);
  }
  if (capture.visual_viewport_scale !== 1) fail(`${capture.id} visual viewport scale is not 1`);
  nonEmpty(capture.route, `${capture.id} route`);
  nonEmpty(capture.scenario, `${capture.id} scenario`);
  nonEmpty(capture.raw_domain_text, `${capture.id} raw domain text`);
  if (!capture.profile || capture.profile.name !== "accrue") fail(`${capture.id} does not record the explicit Accrue profile`);
  if (!capture.settled || capture.settled.fonts !== true || capture.settled.images !== true || capture.settled.layout !== true) {
    fail(`${capture.id} was not recorded as a settled capture`);
  }
  return { absolute, bytes, dimensions };
}

function validatePilot(catalog, pilot, { requireReview = false } = {}) {
  const expected = catalogExpected(catalog);
  if (pilot.schema_version !== 1 || pilot.batch !== "pilot") fail("pilot ledger schema or batch is invalid");
  if (pilot.catalog_sha256 !== sha256(readFileSync(CATALOG_PATH))) fail("pilot catalog snapshot digest is stale");
  if (pilot.catalog_revision !== catalog.revision) fail("pilot catalog revision does not match the current snapshot");
  if (!pilot.run || pilot.run.status !== "complete") fail("pilot run is incomplete");
  nonEmpty(pilot.run.id, "pilot run ID");
  nonEmpty(pilot.run.producer, "pilot producer identity");
  if (!Array.isArray(pilot.cases) || pilot.cases.length === 0) fail("pilot case set is empty");
  const entry = catalog.entries.find((row) => row.id === "flow.customer-subscription-investigation");
  if (!entry) fail("pilot flow is not present in the current catalog");
  const state = entry.state_matrix.find((row) => row.name === "journey" && row.applicable === true);
  if (!state) fail("pilot ordinary journey state is not applicable in the current catalog");
  const expectedPilotCases = THEMES.flatMap((theme) => WIDTHS.map((width) => `${entry.id}::journey::${theme}::${width}`));
  const cases = pilot.cases.map((row) => row.case_id);
  assertExactSet(cases, expectedPilotCases, "pilot reviewed case set");
  const captureIds = assertUnique(pilot.captures.map((row) => row.id), "pilot capture IDs");
  const capturePaths = assertUnique(pilot.captures.map((row) => row.path), "pilot capture paths");
  if (captureIds.length !== expectedPilotCases.length || capturePaths.length !== expectedPilotCases.length) {
    fail("pilot must retain one distinct image for each selected theme/viewport case");
  }
  for (const capture of pilot.captures) validateCapture(capture, pilot.run.id);
  for (const row of pilot.cases) {
    const capture = pilot.captures.find((item) => item.id === row.capture_id);
    if (!capture || capture.case_id !== row.case_id) fail(`${row.case_id} does not reference its matching capture`);
    if (row.source_sha256 !== capture.source_sha256) fail(`${row.case_id} source identity differs from its capture`);
  }
  if (requireReview) validateReview(pilot.review, pilot.captures, pilot.run.producer);
  return { expectedCases: expectedPilotCases.length, captures: pilot.captures.length, reviewed: Boolean(requireReview) };
}

function validateReview(review, captures, producer) {
  if (!review || review.status !== "reviewed") fail("pilot has no completed independent review");
  const reviewer = review.independent_reviewer;
  if (!reviewer || reviewer.identity === producer) fail("pilot reviewer is missing or is the capture producer");
  nonEmpty(reviewer.identity, "independent reviewer identity");
  nonEmpty(reviewer.role, "independent reviewer role");
  if (!Array.isArray(review.inspected_captures) || review.inspected_captures.length !== captures.length) {
    fail("review must name every retained capture it actually inspected");
  }
  for (const inspected of review.inspected_captures) {
    const capture = captures.find((item) => item.id === inspected.capture_id);
    if (!capture || inspected.sha256 !== capture.sha256) fail("review references a missing or mismatched image");
    nonEmpty(inspected.content_specific_reason, `${inspected.capture_id} inspection reason`);
    if (inspected.content_specific_reason.trim().length < 40) fail(`${inspected.capture_id} inspection reason is not specific enough`);
  }
  for (const field of ASSESSMENT_FIELDS) nonEmpty(review.assessment?.[field], `review assessment ${field}`);
  for (const role of ["current_admin", "billed_customer", "billed_owner", "event_actor"]) {
    nonEmpty(review.ownership?.[role], `review ownership ${role}`);
  }
  if (!Array.isArray(review.evidence_labels) || !review.evidence_labels.includes("observed")) fail("review must distinguish observed evidence from hypothesis");
  if (!Array.isArray(review.findings)) fail("review findings must be an array, including when empty");
  for (const finding of review.findings) {
    nonEmpty(finding.id, "finding ID");
    nonEmpty(finding.source, `${finding.id} source`);
    nonEmpty(finding.task_consequence, `${finding.id} task consequence`);
    nonEmpty(finding.disposition, `${finding.id} disposition`);
  }
  if (!review.verdict || !["accepted", "accepted_with_findings", "reject"].includes(review.verdict)) fail("review verdict is invalid");
  if (!review.claim_limits || review.claim_limits.adopter_comprehension !== "unmeasured_nonblocking") {
    fail("review must keep adopter comprehension unmeasured and nonblocking");
  }
  if (review.claim_limits.provider_outcomes !== "not_observed") fail("review must not claim provider outcomes");
}

function loadPilot(options) {
  const catalog = readJson(CATALOG_PATH, "catalog");
  const mismatches = sourceMismatches(catalog);
  if (mismatches.length) fail(`catalog source digests are stale: ${JSON.stringify(mismatches.slice(0, 20))}`);
  const pilot = readJson(PILOT_PATH, "pilot ledger");
  const result = validatePilot(catalog, pilot, options);
  return { catalog, pilot, result };
}

function inventory() {
  const catalog = readJson(CATALOG_PATH, "catalog");
  const mismatch = sourceMismatches(catalog);
  if (mismatch.length) fail(`catalog source digests are stale: ${JSON.stringify(mismatch.slice(0, 20))}`);
  const expected = catalogExpected(catalog);
  return {
    status: "inventory_ready",
    catalog_revision: catalog.revision,
    catalog_sha256: sha256(readFileSync(CATALOG_PATH)),
    entry_count: expected.entryIds.length,
    applicable_state_count: expected.stateIds.length,
    applicable_visual_case_count: expected.caseIds.length,
    non_applicable_state_count: expected.nonApplicable.length,
    entry_ids: expected.entryIds,
    state_ids: expected.stateIds,
    case_ids: expected.caseIds,
    non_applicable: expected.nonApplicable,
    source_mismatches: [],
  };
}

function batch(options) {
  if (options.name === "pilot") {
    const loaded = loadPilot({ requireReview: options.requireReview });
    return { status: options.requireReview ? "reviewed_batch_pass" : "batch_pass", batch: "pilot", ...loaded.result };
  }
  const catalog = readJson(CATALOG_PATH, "catalog");
  const manifest = readJson(BATCHES_PATH, "batches manifest");
  const definition = manifest.batches?.find((row) => row.name === options.name);
  if (!definition) fail(`unknown batch: ${options.name}`);
  const allIds = definition.case_ids || [];
  const selected = options.slice === "ordinary" ? definition.ordinary_case_ids : allIds;
  if (!Array.isArray(selected) || !selected.length) fail(`${options.name} selected case set is empty`);
  if (options.slice === "ordinary") assertExactSet(selected, definition.ordinary_case_ids || [], `${options.name} ordinary slice`);
  const ledgerPath = resolvedInside(PHASE_DIR, definition.ledger_path, `${options.name} ledger`);
  const ledger = readJson(ledgerPath, `${options.name} ledger`);
  validateBatchLedger(catalog, manifest, definition, ledger, selected, options.requireReview);
  return {
    status: options.slice === "ordinary" ? "slice_pass_batch_incomplete" : "batch_pass",
    batch: options.name,
    selected_case_count: selected.length,
    batch_case_count: allIds.length,
    complete: options.slice !== "ordinary" && exactReviewedCases(ledger) === allIds.length,
  };
}

function exactReviewedCases(ledger) {
  return (ledger.cases || []).filter((row) => row.status === "reviewed" || row.status === "finding").length;
}

function validateBatchLedger(catalog, manifest, definition, ledger, selected, requireReview) {
  if (ledger.batch !== definition.name) fail(`${definition.name} ledger identity does not match manifest`);
  if (ledger.catalog_sha256 !== sha256(readFileSync(CATALOG_PATH))) fail(`${definition.name} ledger uses a stale catalog`);
  const cases = ledger.cases || [];
  assertExactSet(cases.map((row) => row.case_id), selected, `${definition.name} ledger selected set`);
  for (const row of cases) {
    if (row.status !== "reviewed" && row.status !== "finding") fail(`${row.case_id} is not reviewed`);
    if (!row.review || !row.review.assessment) fail(`${row.case_id} has no assessment`);
    for (const field of ASSESSMENT_FIELDS) nonEmpty(row.review.assessment[field], `${row.case_id} ${field}`);
  }
  if (requireReview) {
    for (const row of cases) {
      if (!row.review.independent_reviewer || !Array.isArray(row.review.inspected_captures)) fail(`${row.case_id} is missing independent image review`);
    }
  }
  const current = catalogExpected(catalog).caseIds;
  if (!Array.isArray(definition.case_ids) || definition.case_ids.some((id) => !current.includes(id))) {
    fail(`${definition.name} contains cases outside the current catalog`);
  }
  if (!Array.isArray(manifest.batches) || manifest.batches.length === 0) fail("batch definitions are empty");
}

function complete(options) {
  const catalog = readJson(CATALOG_PATH, "catalog");
  const manifest = readJson(BATCHES_PATH, "batches manifest");
  const transitions = readJson(TRANSITIONS_PATH, "transitions manifest");
  const current = catalogExpected(catalog).caseIds;
  const assigned = manifest.batches.flatMap((row) => row.case_ids || []);
  assertExactSet(assigned, current, "all current visual case assignments");
  const ledgerResults = [];
  for (const definition of manifest.batches) {
    const file = resolvedInside(PHASE_DIR, definition.ledger_path, `${definition.name} ledger`);
    const ledger = readJson(file, `${definition.name} ledger`);
    validateBatchLedger(catalog, manifest, definition, ledger, definition.case_ids, true);
    ledgerResults.push({ batch: definition.name, reviewed: exactReviewedCases(ledger) });
  }
  if (!Array.isArray(transitions.transitions) || transitions.transitions.length === 0) fail("material transition inventory is empty");
  const transitionIds = assertUnique(transitions.transitions.map((row) => row.id), "material transition IDs");
  for (const transition of transitions.transitions) {
    nonEmpty(transition.source, `${transition.id} source`);
    nonEmpty(transition.proof_mode, `${transition.id} proof mode`);
    if (transition.applicable === true && !transition.proof) fail(`${transition.id} has no proof binding`);
    if (transition.applicable === false) nonEmpty(transition.exclusion_reason, `${transition.id} exclusion reason`);
  }
  if (options.stage === "assessments") {
    return { status: "assessments_complete", batches: ledgerResults, transition_count: transitionIds.length, remediation_required: true };
  }
  const remediationPath = path.join(PHASE_DIR, "257.1-REMEDIATION.json");
  if (!existsSync(remediationPath)) fail("final completion requires 257.1-REMEDIATION.json");
  const remediation = readJson(remediationPath, "remediation ledger");
  for (const finding of remediation.findings || []) nonEmpty(finding.disposition, `${finding.id} disposition`);
  return { status: "complete", batches: ledgerResults, transition_count: transitionIds.length };
}

function parseArgs(args) {
  const result = { command: null, name: null, requireReview: false, requireIndependent: false, stage: "final", slice: "all" };
  for (let index = 0; index < args.length; index++) {
    const arg = args[index];
    if (!arg.startsWith("--") && !result.command) result.command = arg;
    else if (arg === "--batch") {
      result.command = "batch";
      result.name = args[++index];
    }
    else if (arg === "--require-review") result.requireReview = true;
    else if (arg === "--require-independent") result.requireIndependent = true;
    else if (arg === "--stage") result.stage = args[++index];
    else if (arg === "--slice") result.slice = args[++index];
    else if (arg === "--inventory" || arg === "--self-test" || arg === "--complete") result.command = arg.slice(2);
    else fail(`unknown argument: ${arg}`);
  }
  if (result.command === "batch" && !result.name) fail("--batch requires a name");
  if (!["all", "ordinary"].includes(result.slice)) fail("--slice must be all or ordinary");
  if (!["final", "assessments"].includes(result.stage)) fail("--stage must be final or assessments");
  return result;
}

async function selfTest() {
  const temporary = await mkdtemp(path.join(os.tmpdir(), "admin-review-2571-"));
  try {
    const outside = path.join(temporary, "outside.png");
    await writeFile(outside, Buffer.from([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1]));
    assert.equal(phaseCatalogExportAllowed("../.planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-CATALOG.json", path.resolve("accrue_admin")), true);
    assert.equal(phaseCatalogExportAllowed("../.planning/elsewhere.json", path.resolve("accrue_admin")), false);
    assert.throws(() => assertUnique(["case-a", "case-a"], "fixture"), /duplicate IDs/);
    assert.throws(() => resolvedInside(temporary, "../outside.png", "fixture"), /escapes/);
    const png = readFileSync(outside);
    assert.deepEqual(pngInfo(png, "fixture"), { width: 1, height: 1 });
    assert.equal(sha256(png).length, 64);
    assert.throws(() => validateReview(null, [], "producer"), /no completed independent review/);
    assert.throws(() => validateReview({ status: "reviewed", independent_reviewer: { identity: "producer", role: "expert" } }, [], "producer"), /missing or is the capture producer/);
    assert.throws(() => assertExactSet(["a", "b"], ["a"], "fixture"), /differs/);
    console.log(JSON.stringify({ status: "self_test_passed", controls: 9 }));
  } finally {
    await rm(temporary, { recursive: true, force: true });
  }
}

async function main() {
  try {
    const options = parseArgs(process.argv.slice(2));
    let result;
    if (options.command === "self-test") return await selfTest();
    if (options.command === "inventory") result = inventory();
    else if (options.command === "batch") result = batch(options);
    else if (options.command === "complete") result = complete(options);
    else fail("choose --self-test, --inventory, --batch NAME, or --complete");
    console.log(JSON.stringify(result, null, 2));
  } catch (error) {
    console.error(`FAIL: ${error.message}`);
    process.exitCode = 1;
  }
}

if (process.env.NODE_TEST_CONTEXT) {
  test("phase 257.1 catalog export is allowlisted without changing the historical target", () => {
    const cwd = path.resolve("accrue_admin");
    const requested = "../.planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-CATALOG.json";
    assert.equal(phaseCatalogExportAllowed(requested, cwd), true);
    assert.equal(
      phaseCatalogExportAllowed("../.planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-CATALOG.json", cwd),
      true
    );
    assert.equal(phaseCatalogExportAllowed("../.planning/other.json", cwd), false);
  });
  test("current catalog cases belong to exactly one batch", () => {
    assert.equal(
      typeof validateBatchAssignments,
      "function",
      "batch assignment validator must be present before a batch can be accepted"
    );

    const manifest = {
      batches: [
        { name: "one", case_ids: ["case-a"] },
        { name: "two", case_ids: ["case-b"] },
      ],
    };

    assert.deepEqual(validateBatchAssignments(manifest, ["case-a", "case-b"]), {
      batch_count: 2,
      assigned_case_count: 2,
    });
    assert.throws(
      () => validateBatchAssignments({ batches: [{ name: "one", case_ids: ["case-a", "case-a"] }] }, ["case-a"]),
      /duplicate IDs/
    );
    assert.throws(
      () => validateBatchAssignments({ batches: [{ name: "one", case_ids: ["case-a"] }] }, ["case-a", "case-b"]),
      /differs/
    );
  });
} else {
  await main();
}
