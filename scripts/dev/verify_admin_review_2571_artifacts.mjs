import assert from "node:assert/strict";
import { constants as bufferConstants } from "node:buffer";
import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { copyFileSync, existsSync, linkSync, readFileSync, realpathSync, readdirSync, statSync } from "node:fs";
import { mkdir, mkdtemp, rm, symlink, writeFile } from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { test } from "node:test";
import { deflateSync, inflateSync } from "node:zlib";

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const DEFAULT_ROOT = path.resolve(SCRIPT_DIR, "../..");
const ROOT = path.resolve(process.env.ADMIN_REVIEW_2571_ROOT || DEFAULT_ROOT);
const PHASE_DIR = path.join(ROOT, ".planning/phases/257.1-admin-scenario-design-review-and-coverage");
const CATALOG_PATH = path.join(PHASE_DIR, "257.1-CATALOG.json");
const PILOT_PATH = path.join(PHASE_DIR, "257.1-PILOT-LEDGER.json");
const BATCHES_PATH = path.join(PHASE_DIR, "257.1-BATCHES.json");
const TRANSITIONS_PATH = path.join(PHASE_DIR, "257.1-TRANSITIONS.json");
const PROBE_CROSSWALK_PATH = path.join(PHASE_DIR, "257.1-PROBE-CROSSWALK.json");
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
const NATIVE_AREA_DOCUMENTATION_ROUTES = new Map([
  ["area.activity-development", "/billing/dev/storybook/areas/activity_development"],
  ["area.customer-billing", "/billing/dev/storybook/areas/customer_billing"],
  ["area.subscription-investigation", "/billing/dev/storybook/areas/investigation"],
  ["area.billing-records", "/billing/dev/storybook/areas/billing_records"],
  ["area.commercial", "/billing/dev/storybook/areas/commercial"],
  ["area.connected-accounts", "/billing/dev/storybook/areas/connected_accounts"],
  ["area.recovery-analytics", "/billing/dev/storybook/areas/recovery"],
  ["area.audit-delivery", "/billing/dev/storybook/areas/audit_delivery"],
]);
const COMPONENT_REGISTRY_STORY = "storybook/components/component_registry.story.exs";
const COMPONENT_SANDBOX_PROFILE_SOURCES = [
  "accrue_admin/lib/accrue_admin/dev/storybook.ex",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/assets/css/app.css",
];
const PATTERN_CONTRACT_STORY = "storybook/groups/component_groups.story.exs";
const PATTERN_CONTRACT_ROUTE = "/billing/dev/storybook/groups/component_groups";
const PATTERN_CONTRACT_STYLE_SOURCES = [
  PATTERN_CONTRACT_STORY,
  "accrue_admin/lib/accrue_admin/dev/component_registry.ex",
  "accrue_admin/assets/css/theme.css",
  "accrue_admin/assets/css/app.css",
];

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

function assertDigest(bytes, expected, label) {
  if (sha256(bytes) !== expected) fail(`${label} SHA-256 mismatch`);
}

function assertSortedIds(values, label) {
  assertUnique(values, label);
  if (JSON.stringify(values) !== JSON.stringify([...values].sort())) fail(`${label} are not in stable sorted order`);
}

function assertSameOrder(actual, expected, label) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) fail(`${label} order differs from its source contract`);
}

function validateFinding(finding) {
  nonEmpty(finding.id, "finding ID");
  nonEmpty(finding.source, `${finding.id} source`);
  nonEmpty(finding.task_consequence, `${finding.id} task consequence`);
  nonEmpty(finding.disposition, `${finding.id} disposition`);
}

function validateOwnershipRoles(ownership) {
  for (const role of ["current_admin", "billed_customer", "billed_owner", "event_actor"]) {
    nonEmpty(ownership?.[role], `ownership ${role}`);
  }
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

function validateBatchAssignments(manifest, expected) {
  if (!Array.isArray(expected) || expected.length === 0) fail("current expected case inventory is empty");
  if (!manifest || !Array.isArray(manifest.batches) || manifest.batches.length === 0) {
    fail("batch definitions are empty");
  }
  assertUnique(manifest.batches.map((batch) => batch.name), "batch names");
  const assigned = [];
  for (const batch of manifest.batches) {
    nonEmpty(batch.name, "batch name");
    if (!Array.isArray(batch.case_ids)) fail(`${batch.name} case_ids are missing`);
    assigned.push(...batch.case_ids);
  }
  assertExactSet(assigned, expected, "all current visual case assignments");
  return { batch_count: manifest.batches.length, assigned_case_count: assigned.length };
}

const BATCH_NAMES = [
  "customer-subscription",
  "billing-records",
  "recovery",
  "audit-delivery",
  "connected-accounts",
  "commercial",
  "activity-development",
  "shared-controls",
  "shared-evidence",
  "shared-patterns",
];

const SHARED_CONTROL_ENTRIES = new Set([
  "primitive.button", "primitive.checkbox", "primitive.form-field",
  "primitive.foundation-disabled-readonly", "primitive.foundation-focus", "primitive.foundation-interactive",
  "primitive.foundation-layer", "primitive.foundation-measure", "primitive.foundation-scrollbar",
  "primitive.foundation-type", "primitive.icon", "primitive.input", "primitive.radio", "primitive.segmented",
  "primitive.select", "primitive.spinner", "primitive.textarea", "primitive.theme-picker", "primitive.toggle",
  "primitive.tooltip",
]);

const SHARED_EVIDENCE_ENTRIES = new Set([
  "primitive.card", "primitive.empty-state", "primitive.id-badge", "primitive.inline-id",
  "primitive.json-viewer", "primitive.money", "primitive.stat-strip", "primitive.status",
  "primitive.timeline", "primitive.foundation-status",
]);

function expectedBatchForEntry(id) {
  if (SHARED_CONTROL_ENTRIES.has(id)) return "shared-controls";
  if (SHARED_EVIDENCE_ENTRIES.has(id)) return "shared-evidence";
  if (id.startsWith("pattern.group.")) return "shared-patterns";
  const key = id.split(".")[1] || "";
  if (key === "activity-development" || key.startsWith("activity-development-") || key === "development" || key === "development-tool-inspection") return "activity-development";
  if (key === "connected-accounts" || key === "connected-account" || key === "connected-account-investigation") return "connected-accounts";
  if (key === "commercial" || key === "coupon" || key === "promotion-code" || key === "coupon-review" || key === "promotion-code-review") return "commercial";
  if (key === "audit-delivery" || key === "event" || key === "webhook" || key === "event-investigation" || key === "webhook-recovery") return "audit-delivery";
  if (key === "billing-records" || key === "invoice" || key === "payment" || key === "invoice-investigation" || key === "payment-investigation") return "billing-records";
  if (key === "recovery-analytics" || key === "recovery" || key === "recovery-campaign-investigation") return "recovery";
  if (key === "customer-billing" || key === "subscription-investigation" || key === "customer" || key === "subscription" || key === "customer-subscription-investigation") return "customer-subscription";
  return null;
}

function catalogTransitions(catalog) {
  const transitions = [];
  for (const entry of catalog.entries.filter((row) => row.tier === "Flow")) {
    const contract = entry.flow_contract || {};
    for (const step of contract.steps || []) {
      transitions.push({ id: `${entry.id}::step::${String(step.order).padStart(2, "0")}::${step.id}`, flow_id: entry.id, kind: "flow-step" });
    }
    for (const [index, control] of (contract.controls || []).entries()) {
      transitions.push({ id: `${entry.id}::control::${String(index + 1).padStart(2, "0")}::${control.event}`, flow_id: entry.id, kind: "flow-control" });
    }
    if (contract.return_context) transitions.push({ id: `${entry.id}::return`, flow_id: entry.id, kind: "return-context" });
  }
  assertUnique(transitions.map((row) => row.id), "catalog material transition IDs");
  return transitions;
}

function validateClaimLimits(limits) {
  if (!limits || limits.adopter_comprehension !== "unmeasured_nonblocking") {
    fail("adopter comprehension must stay unmeasured and nonblocking");
  }
  if (limits.provider_outcomes !== "not_observed") fail("provider outcomes cannot be claimed from this evidence");
  if (limits.mounted_authorization && !["not_observed", "verified"].includes(limits.mounted_authorization)) fail("unsupported mounted authorization claim");
  if (limits.mounted_authorization === "verified" && !limits.authorization_proof) fail("mounted authorization claim has no proof");
}

function validateTransitionInventory(transitions, expectedIds) {
  if (!Array.isArray(transitions)) fail("material transition inventory is not an array");
  if (expectedIds.length === 0) {
    if (transitions.length > 0) fail("unexpected material transitions are present");
    return [];
  }
  if (transitions.length === 0) fail("material transition inventory is empty");
  const actualIds = assertUnique(transitions.map((row) => row.id), "material transition IDs");
  assertExactSet(actualIds, expectedIds, "current material transition assignments");
  for (const transition of transitions) {
    nonEmpty(transition.source, `${transition.id} source`);
    nonEmpty(transition.proof_mode, `${transition.id} proof mode`);
    if (transition.applicable === true && !transition.proof) fail(`${transition.id} has no proof binding`);
    if (transition.applicable === false) nonEmpty(transition.exclusion_reason, `${transition.id} exclusion reason`);
  }
  return actualIds;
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

function validateEquivalenceGroups(groups, availableIds) {
  if (!Array.isArray(groups)) fail("equivalence_groups must be an array");
  assertUnique(groups.map((group) => group.id), "equivalence group IDs");
  const byId = new Map(groups.map((group) => [group.id, group]));
  const available = new Set(availableIds);
  for (const group of groups) {
    nonEmpty(group.id, "equivalence group ID");
    nonEmpty(group.reason, `${group.id} equivalence reason`);
    nonEmpty(group.source, `${group.id} equivalence source`);
    if (group.distinct_outcomes === true) fail(`${group.id} cannot equate distinct outcomes`);
    if (!Array.isArray(group.member_case_ids) || group.member_case_ids.length < 2) {
      fail(`${group.id} must name at least two equivalent cases`);
    }
    assertUnique(group.member_case_ids, `${group.id} equivalence members`);
    if (!group.member_case_ids.includes(group.representative_case_id)) fail(`${group.id} representative is not a member`);
    for (const member of group.member_case_ids) if (!available.has(member)) fail(`${group.id} has an unresolved case ${member}`);
    if (group.representative_reviewed !== true) fail(`${group.id} representative has not been independently reviewed`);
    if (group.covered_inputs_match !== true) fail(`${group.id} representative inputs are not proven to match`);
    if (group.equivalent_to && !byId.has(group.equivalent_to)) fail(`${group.id} has an unresolved equivalence target`);
  }
  for (const group of groups) {
    const visited = new Set();
    let current = group;
    while (current?.equivalent_to) {
      if (visited.has(current.id)) fail(`${group.id} has a cyclic equivalence chain`);
      visited.add(current.id);
      current = byId.get(current.equivalent_to);
    }
  }
}

function validateRunManifest(manifest, expectedSelectedIds) {
  nonEmpty(manifest?.run_id, "run manifest ID");
  nonEmpty(manifest?.input_sha256, `${manifest.run_id} input hash`);
  if (!Array.isArray(manifest.selected_case_ids) || manifest.selected_case_ids.length === 0) {
    fail(`${manifest.run_id} selected case set is empty`);
  }
  assertUnique(manifest.selected_case_ids, `${manifest.run_id} selected case IDs`);
  assertExactSet(manifest.selected_case_ids, expectedSelectedIds, `${manifest.run_id} selected cases`);
  const captured = (manifest.captures || []).map((capture) => capture.case_id);
  assertUnique(captured, `${manifest.run_id} captured case IDs`);
  if (manifest.status === "complete") {
    assertExactSet(captured, expectedSelectedIds, `${manifest.run_id} completed captures`);
    if (manifest.failure_count !== 0 || manifest.row_count !== expectedSelectedIds.length) {
      fail(`${manifest.run_id} complete status conflicts with its row/failure counts`);
    }
  } else if (manifest.status === "in_progress" || manifest.status === "partial" || manifest.status === "failed") {
    if (captured.length === expectedSelectedIds.length) fail(`${manifest.run_id} has a complete selection but is labeled ${manifest.status}`);
  } else {
    fail(`${manifest.run_id} has an unsupported status`);
  }
  return { selected_count: expectedSelectedIds.length, captured_count: captured.length, status: manifest.status };
}

function validateBatchManifest(catalog, manifest) {
  const expected = catalogExpected(catalog);
  if (manifest.schema_version !== 1) fail("batch manifest schema is invalid");
  if (manifest.catalog_revision !== catalog.revision || manifest.catalog_sha256 !== sha256(readFileSync(CATALOG_PATH))) {
    fail("batch manifest source catalog is stale");
  }
  assertSortedIds(manifest.expected_entry_ids || [], "batch manifest current entry IDs");
  assertSortedIds(manifest.expected_case_ids || [], "batch manifest current visual cases");
  assertSortedIds(manifest.expected_transition_ids || [], "batch manifest current transitions");
  assertSortedIds((manifest.entry_assignments || []).map((row) => row.entry_id), "entry assignment IDs");
  assertExactSet(manifest.expected_entry_ids, expected.entryIds, "batch manifest current entry IDs");
  assertExactSet(manifest.expected_case_ids, expected.caseIds, "batch manifest current visual cases");
  const names = (manifest.batches || []).map((batch) => batch.name);
  assertSameOrder(names, BATCH_NAMES, "batch names");
  validateBatchAssignments(manifest, expected.caseIds);

  const entryById = new Map(catalog.entries.map((entry) => [entry.id, entry]));
  const assignmentRows = manifest.entry_assignments || [];
  assertExactSet(assignmentRows.map((row) => row.entry_id), expected.entryIds, "entry assignment IDs");
  for (const row of assignmentRows) {
    const entry = entryById.get(row.entry_id);
    const owner = expectedBatchForEntry(row.entry_id);
    if (!owner || row.batch !== owner) fail(`${row.entry_id} has an unsupported batch owner`);
    if (JSON.stringify(row.source_refs) !== JSON.stringify(entry.source_refs)) fail(`${row.entry_id} source references are stale`);
    if (JSON.stringify(row.story_refs) !== JSON.stringify(entry.story_refs)) fail(`${row.entry_id} story references are stale`);
  }

  const expectedTransitionRows = catalogTransitions(catalog);
  const expectedTransitionIds = expectedTransitionRows.map((row) => row.id);
  assertExactSet(manifest.expected_transition_ids, expectedTransitionIds, "batch manifest current transitions");
  const transitionRows = [];
  for (const batch of manifest.batches) {
    const ownedEntries = expected.entryIds.filter((id) => expectedBatchForEntry(id) === batch.name).sort();
    assertSortedIds(batch.entry_ids || [], `${batch.name} entry assignment`);
    assertExactSet(batch.entry_ids || [], ownedEntries, `${batch.name} entry assignment`);
    const ownedCases = expected.caseIds.filter((id) => expectedBatchForEntry(id.split("::")[0]) === batch.name).sort();
    assertSortedIds(batch.case_ids || [], `${batch.name} visual assignment`);
    assertExactSet(batch.case_ids, ownedCases, `${batch.name} visual assignment`);
    const selections = batch.ordinary_state_selection || [];
    assertUnique(selections.map((selection) => selection.entry_id), `${batch.name} ordinary state selections`);
    const ordinary = [];
    for (const selection of selections) {
      const entry = entryById.get(selection.entry_id);
      if (!entry || expectedBatchForEntry(selection.entry_id) !== batch.name) fail(`${batch.name} ordinary selection has an unknown entry`);
      nonEmpty(selection.state, `${selection.entry_id} ordinary state`);
      nonEmpty(selection.reason, `${selection.entry_id} ordinary slice reason`);
      if (!entry.state_matrix.some((state) => state.name === selection.state && state.applicable === true)) {
        fail(`${selection.entry_id} ordinary state is not currently applicable`);
      }
      for (const theme of THEMES) for (const width of WIDTHS) ordinary.push(`${selection.entry_id}::${selection.state}::${theme}::${width}`);
    }
    assertSortedIds(batch.ordinary_case_ids || [], `${batch.name} ordinary slice`);
    assertExactSet(batch.ordinary_case_ids || [], ordinary, `${batch.name} ordinary slice`);
    assertSortedIds(batch.remaining_case_ids || [], `${batch.name} remaining slice`);
    assertExactSet(batch.remaining_case_ids || [], batch.case_ids.filter((id) => !ordinary.includes(id)), `${batch.name} remaining slice`);
    validateEquivalenceGroups(batch.equivalence_groups || [], batch.case_ids);
    const ownedTransitions = expectedTransitionRows.filter((row) => expectedBatchForEntry(row.flow_id) === batch.name).map((row) => row.id);
    assertSortedIds(batch.transition_ids || [], `${batch.name} transition assignment`);
    assertExactSet(batch.transition_ids || [], ownedTransitions, `${batch.name} transition assignment`);
    transitionRows.push(...batch.transition_ids);
    if (!batch.ledger_path || !batch.report_path || !batch.evidence_path) fail(`${batch.name} review paths are incomplete`);
    if (batch.reuse_status !== "exact_only") fail(`${batch.name} reuse policy is unsupported`);
  }
  assertExactSet(transitionRows, expectedTransitionIds, "all current transition assignments");
  if (JSON.stringify(manifest.source_exclusions) !== JSON.stringify(catalog.exclusions)) fail("source exclusions differ from the current catalog");
  if (JSON.stringify(manifest.state_exclusions) !== JSON.stringify(expected.nonApplicable)) fail("state exclusions differ from the current catalog");
  if (JSON.stringify(manifest.uncovered) !== JSON.stringify(catalog.uncovered)) fail("source reconciliation status is stale");
  return { batch_count: names.length, entry_count: expected.entryIds.length, case_count: expected.caseIds.length, transition_count: expectedTransitionIds.length };
}

function validateProbeCrosswalk(catalog, crosswalk, manifest) {
  const edgePath = path.join(PHASE_DIR, "257.1-EDGE-PROBE.json");
  const uiPath = path.join(PHASE_DIR, "257.1-UI-PROBE.json");
  const edgeProbe = readJson(edgePath, "edge probe");
  const uiProbe = readJson(uiPath, "UI probe");
  if (crosswalk.catalog_sha256 !== sha256(readFileSync(CATALOG_PATH)) || crosswalk.catalog_revision !== catalog.revision) {
    fail("probe crosswalk catalog identity is stale");
  }
  if (crosswalk.source_artifacts?.edge_probe?.sha256 !== sha256(readFileSync(edgePath))) fail("edge probe crosswalk source hash is stale");
  if (crosswalk.source_artifacts?.ui_probe?.sha256 !== sha256(readFileSync(uiPath))) fail("UI probe crosswalk source hash is stale");
  assertSameOrder((crosswalk.edge_criteria || []).map((row) => row.id), edgeProbe.items.map((row) => row.category), "edge probe criteria");
  assertSameOrder((crosswalk.ui_backstops || []).map((row) => row.id), uiProbe.items.map((row) => `${row.requirement_id}::${row.category}`), "UI probe pairs");
  const stateIds = new Set(catalog.entries.flatMap((entry) => entry.state_matrix.filter((state) => state.applicable).map((state) => `${entry.id}::${state.name}`)));
  const transitionIds = new Set(catalogTransitions(catalog).map((row) => row.id));
  const ownerByEntry = new Map(manifest.entry_assignments.map((row) => [row.entry_id, row.batch]));
  for (const row of crosswalk.edge_criteria) {
    nonEmpty(row.resolution, `${row.id} edge resolution`);
    nonEmpty(row.executable_control, `${row.id} executable control`);
    nonEmpty(row.negative_control, `${row.id} negative control`);
  }
  for (const row of crosswalk.ui_backstops) {
    if (!Array.isArray(row.matching_source_state_ids) || !Array.isArray(row.transition_ids) || !Array.isArray(row.source_backed_non_applicability)) {
      fail(`${row.id} has an incomplete UI crosswalk row`);
    }
    for (const id of row.matching_source_state_ids) if (!stateIds.has(id)) fail(`${row.id} names an unknown current state ${id}`);
    for (const id of row.transition_ids) if (!transitionIds.has(id)) fail(`${row.id} names an unknown material transition ${id}`);
    const expectedBatches = [...new Set([
      ...row.matching_source_state_ids.map((id) => ownerByEntry.get(id.split("::")[0])),
      ...row.transition_ids.map((id) => ownerByEntry.get(id.split("::")[0])),
    ].filter(Boolean))].sort();
    assertExactSet(row.assigned_batches || [], expectedBatches, `${row.id} assigned batches`);
    if (!row.matching_source_state_ids.length && !row.transition_ids.length) {
      if (row.source_backed_non_applicability.length === 0) fail(`${row.id} has neither current cases/transitions nor a source-backed applicability reason`);
      for (const reason of row.source_backed_non_applicability) nonEmpty(reason, `${row.id} applicability reason`);
    }
  }
  return { edge_criteria: crosswalk.edge_criteria.length, ui_pairs: crosswalk.ui_backstops.length };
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

const PNG_SIGNATURE = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
const PNG_CRC_TABLE = Uint32Array.from({ length: 256 }, (_, index) => {
  let value = index;
  for (let bit = 0; bit < 8; bit += 1) value = (value & 1) ? (0xedb88320 ^ (value >>> 1)) : (value >>> 1);
  return value >>> 0;
});

function pngChunkCrc(typeBytes, data) {
  let crc = 0xffffffff;
  for (const part of [typeBytes, data]) {
    for (const byte of part) crc = PNG_CRC_TABLE[(crc ^ byte) & 0xff] ^ (crc >>> 8);
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function pngBytesPerRow(width, bitDepth, channels) {
  return Math.ceil((width * bitDepth * channels) / 8);
}

function pngPasses(width, height, interlace) {
  if (interlace === 0) return [{ startX: 0, startY: 0, stepX: 1, stepY: 1, width, height }];
  const startsX = [0, 4, 0, 2, 0, 1, 0];
  const startsY = [0, 0, 4, 0, 2, 0, 1];
  const stepsX = [8, 8, 4, 4, 2, 2, 1];
  const stepsY = [8, 8, 8, 4, 4, 2, 2];
  return startsX.map((startX, index) => ({
    startX,
    startY: startsY[index],
    stepX: stepsX[index],
    stepY: stepsY[index],
    width: width <= startX ? 0 : Math.ceil((width - startX) / stepsX[index]),
    height: height <= startsY[index] ? 0 : Math.ceil((height - startsY[index]) / stepsY[index]),
  }));
}

function pngExpectedPayloadLength(width, height, bitDepth, channels, interlace) {
  return pngPasses(width, height, interlace).reduce((total, pass) => {
    if (pass.width === 0 || pass.height === 0) return total;
    return total + (pngBytesPerRow(pass.width, bitDepth, channels) + 1) * pass.height;
  }, 0);
}

function pngPaeth(left, up, upLeft) {
  const estimate = left + up - upLeft;
  const leftDistance = Math.abs(estimate - left);
  const upDistance = Math.abs(estimate - up);
  const upLeftDistance = Math.abs(estimate - upLeft);
  if (leftDistance <= upDistance && leftDistance <= upLeftDistance) return left;
  return upDistance <= upLeftDistance ? up : upLeft;
}

function validatePngRows(decoded, width, height, bitDepth, colorType, interlace, paletteEntries, label) {
  const channels = ({ 0: 1, 2: 3, 3: 1, 4: 2, 6: 4 })[colorType];
  const bytesPerPixel = Math.max(1, Math.ceil((bitDepth * channels) / 8));
  let offset = 0;

  for (const pass of pngPasses(width, height, interlace)) {
    if (pass.width === 0 || pass.height === 0) continue;
    const rowBytes = pngBytesPerRow(pass.width, bitDepth, channels);
    let previous = Buffer.alloc(rowBytes);
    let current = Buffer.allocUnsafe(rowBytes);
    for (let rowIndex = 0; rowIndex < pass.height; rowIndex += 1) {
      const filter = decoded[offset];
      offset += 1;
      if (filter > 4) fail(`${label} PNG scanline uses an invalid filter`);
      const rawRow = decoded.subarray(offset, offset + rowBytes);
      if (rawRow.length !== rowBytes) fail(`${label} PNG scanline payload is truncated`);
      for (let index = 0; index < rowBytes; index += 1) {
        const left = index >= bytesPerPixel ? current[index - bytesPerPixel] : 0;
        const up = previous[index];
        const upLeft = index >= bytesPerPixel ? previous[index - bytesPerPixel] : 0;
        let predictor = 0;
        if (filter === 1) predictor = left;
        else if (filter === 2) predictor = up;
        else if (filter === 3) predictor = Math.floor((left + up) / 2);
        else if (filter === 4) predictor = pngPaeth(left, up, upLeft);
        current[index] = (rawRow[index] + predictor) & 0xff;
      }
      if (colorType === 3) {
        const mask = (1 << bitDepth) - 1;
        for (let pixel = 0; pixel < pass.width; pixel += 1) {
          const bitOffset = pixel * bitDepth;
          const paletteIndex = (current[Math.floor(bitOffset / 8)] >> (8 - bitDepth - (bitOffset % 8))) & mask;
          if (paletteIndex >= paletteEntries) fail(`${label} PNG pixel references a missing palette entry`);
        }
      }
      offset += rowBytes;
      [previous, current] = [current, previous];
    }
  }
  if (offset !== decoded.length) fail(`${label} PNG decompressed payload has trailing bytes`);
}

function pngInfo(bytes, label) {
  if (!Buffer.isBuffer(bytes) || bytes.length < PNG_SIGNATURE.length || !bytes.subarray(0, 8).equals(PNG_SIGNATURE)) {
    fail(`${label} is not a PNG`);
  }

  let offset = PNG_SIGNATURE.length;
  let chunkIndex = 0;
  let width = 0;
  let height = 0;
  let bitDepth = 0;
  let colorType = -1;
  let interlace = -1;
  let paletteEntries = null;
  let seenPalette = false;
  let sawImageData = false;
  let imageDataClosed = false;
  let sawEnd = false;
  const imageDataChunks = [];

  while (offset < bytes.length) {
    if (bytes.length - offset < 12) fail(`${label} PNG contains a truncated chunk`);
    const length = bytes.readUInt32BE(offset);
    const typeBytes = bytes.subarray(offset + 4, offset + 8);
    const type = typeBytes.toString("ascii");
    if (!/^[A-Za-z]{4}$/.test(type) || typeBytes[2] < 65 || typeBytes[2] > 90) {
      fail(`${label} PNG contains an invalid chunk type`);
    }
    if (chunkIndex === 0 && (type !== "IHDR" || length !== 13)) fail(`${label} PNG must begin with a 13-byte IHDR`);
    if (length > bytes.length - offset - 12) fail(`${label} PNG contains a truncated ${type} chunk`);

    const dataStart = offset + 8;
    const crcOffset = dataStart + length;
    const data = bytes.subarray(dataStart, crcOffset);
    if (bytes.readUInt32BE(crcOffset) !== pngChunkCrc(typeBytes, data)) fail(`${label} PNG ${type} chunk checksum is invalid`);
    const nextOffset = crcOffset + 4;

    if (type === "IHDR") {
      if (chunkIndex !== 0 || length !== 13) fail(`${label} PNG IHDR is duplicated or malformed`);
      width = data.readUInt32BE(0);
      height = data.readUInt32BE(4);
      bitDepth = data[8];
      colorType = data[9];
      if (width < 1 || height < 1 || width > 0x7fffffff || height > 0x7fffffff) {
        fail(`${label} PNG dimensions must be positive and within the format limit`);
      }
      const allowedDepths = ({ 0: [1, 2, 4, 8, 16], 2: [8, 16], 3: [1, 2, 4, 8], 4: [8, 16], 6: [8, 16] })[colorType];
      if (!allowedDepths?.includes(bitDepth)) fail(`${label} PNG color type and bit depth are invalid`);
      if (data[10] !== 0 || data[11] !== 0 || ![0, 1].includes(data[12])) {
        fail(`${label} PNG compression, filter, or interlace method is invalid`);
      }
      interlace = data[12];
    } else {
      if (chunkIndex === 0 || width === 0) fail(`${label} PNG is missing its initial IHDR`);
      if (type === "PLTE") {
        if (seenPalette || sawImageData || colorType === 0 || colorType === 4 || length < 3 || length > 768 || length % 3 !== 0) {
          fail(`${label} PNG palette is malformed or out of order`);
        }
        paletteEntries = length / 3;
        if (colorType === 3 && paletteEntries > (1 << bitDepth)) fail(`${label} PNG palette exceeds its indexed bit depth`);
        seenPalette = true;
      } else if (type === "IDAT") {
        if (imageDataClosed) fail(`${label} PNG IDAT chunks are not consecutive`);
        if (colorType === 3 && !seenPalette) fail(`${label} indexed PNG is missing its palette`);
        sawImageData = true;
        imageDataChunks.push(data);
      } else if (type === "IEND") {
        if (length !== 0 || !sawImageData) fail(`${label} PNG IEND is malformed or precedes image data`);
        sawEnd = true;
        offset = nextOffset;
        if (offset !== bytes.length) fail(`${label} PNG has trailing bytes after IEND`);
        break;
      } else if (sawImageData) {
        imageDataClosed = true;
      }

      if (!["PLTE", "IDAT", "IEND"].includes(type) && type[0] === type[0].toUpperCase()) {
        fail(`${label} PNG contains an unknown critical ${type} chunk`);
      }
    }

    offset = nextOffset;
    chunkIndex += 1;
  }

  if (!sawEnd) fail(`${label} PNG is missing IEND`);
  if (!imageDataChunks.length) fail(`${label} PNG has no image data`);
  const channels = ({ 0: 1, 2: 3, 3: 1, 4: 2, 6: 4 })[colorType];
  const expectedLength = pngExpectedPayloadLength(width, height, bitDepth, channels, interlace);
  if (!Number.isSafeInteger(expectedLength) || expectedLength < 1 || expectedLength > bufferConstants.MAX_LENGTH) {
    fail(`${label} PNG decompressed payload exceeds safe limits`);
  }

  let inflated;
  const compressed = Buffer.concat(imageDataChunks);
  try {
    inflated = inflateSync(compressed, { maxOutputLength: expectedLength, info: true });
  } catch {
    fail(`${label} PNG image payload is empty, corrupt, or inconsistent with its dimensions`);
  }
  if (inflated.engine.bytesWritten !== compressed.length) fail(`${label} PNG image payload has trailing compressed data`);
  if (inflated.buffer.length !== expectedLength) fail(`${label} PNG image payload length does not match its dimensions`);
  if (colorType === 3 && !seenPalette) fail(`${label} indexed PNG is missing its palette`);
  validatePngRows(inflated.buffer, width, height, bitDepth, colorType, interlace, paletteEntries, label);
  return { width, height };
}

function makeTestPng({ width = 1, height = 1, idatPayload } = {}) {
  const header = Buffer.alloc(13);
  header.writeUInt32BE(width, 0);
  header.writeUInt32BE(height, 4);
  header[8] = 8;
  header[9] = 6;
  const pixels = Buffer.from([0, 25, 80, 140, 255]);
  const imageData = idatPayload ?? deflateSync(pixels);
  const chunk = (type, data) => {
    const typeBytes = Buffer.from(type, "ascii");
    const prefix = Buffer.alloc(8);
    prefix.writeUInt32BE(data.length, 0);
    typeBytes.copy(prefix, 4);
    const checksum = Buffer.alloc(4);
    checksum.writeUInt32BE(pngChunkCrc(typeBytes, data), 0);
    return Buffer.concat([prefix, data, checksum]);
  };
  return Buffer.concat([
    PNG_SIGNATURE,
    chunk("IHDR", header),
    chunk("IDAT", imageData),
    chunk("IEND", Buffer.alloc(0)),
  ]);
}

function validateCapture(capture, runId, evidenceRoot = PHASE_DIR) {
  nonEmpty(capture.id, "capture ID");
  nonEmpty(capture.path, `${capture.id} path`);
  if (capture.run_id !== runId) fail(`${capture.id} belongs to a different run`);
  if (!Number.isInteger(capture.viewport_css_px) || capture.viewport_css_px < 1) fail(`${capture.id} viewport is not an integer CSS width`);
  if (!Number.isFinite(capture.container_css_px) || capture.container_css_px < 1) fail(`${capture.id} preview container width is invalid`);
  if (capture.zoom !== 1) fail(`${capture.id} browser zoom is not 100%`);
  if (!THEMES.includes(capture.theme)) fail(`${capture.id} has an unknown theme`);
  const absolute = resolvedInside(evidenceRoot, capture.path, `${capture.id} image`);
  const bytes = readFileSync(absolute);
  assertDigest(bytes, capture.sha256, `${capture.id} image`);
  const dimensions = pngInfo(bytes, capture.id);
  if (capture.image_width !== dimensions.width || capture.image_height !== dimensions.height) {
    fail(`${capture.id} PNG dimensions do not match the recorded dimensions`);
  }
  if (capture.visual_viewport_scale !== 1) fail(`${capture.id} visual viewport scale is not 1`);
  nonEmpty(capture.route, `${capture.id} route`);
  nonEmpty(capture.scenario, `${capture.id} scenario`);
  nonEmpty(capture.raw_domain_text, `${capture.id} raw domain text`);
  const entryId = capture.id.split("::", 1)[0];
  const nativeAreaRoute = NATIVE_AREA_DOCUMENTATION_ROUTES.get(entryId);
  if (nativeAreaRoute) {
    if (capture.profile?.name !== "storybook-native-shell" || capture.profile?.product_profile !== "not-present") {
      fail(`${capture.id} does not identify its native Storybook shell without claiming a product profile`);
    }
    if (
      capture.presentation_scope?.kind !== "storybook-area-documentation" ||
      capture.presentation_scope?.product_ui_preview !== false
    ) {
      fail(`${capture.id} does not declare the native area documentation claim limit`);
    }
    let routePath = "";
    try {
      routePath = new URL(capture.route, "http://phase.invalid").pathname;
    } catch {
      fail(`${capture.id} has an invalid native Storybook route`);
    }
    if (routePath !== nativeAreaRoute) fail(`${capture.id} does not use its exact source-confirmed native Storybook route`);
  } else if (capture.profile?.name === "storybook-accrue-admin-sandbox") {
    if (
      capture.profile?.product_profile !== "not-present" ||
      capture.profile?.host_context?.kind !== "phoenix-storybook-component-sandbox" ||
      capture.profile?.host_context?.data_admin_profile_marker !== null ||
      capture.presentation_scope?.kind !== "storybook-component-preview" ||
      capture.presentation_scope?.product_ui_preview !== false ||
      capture.presentation_scope?.profile !== "storybook-accrue-admin-sandbox"
    ) {
      fail(`${capture.id} does not preserve the component sandbox's claim limits`);
    }
    if (!capture.profile.host_context.claim_limit?.includes("no data-admin-profile marker, full AppShell")) {
      fail(`${capture.id} overstates its Storybook component-sandbox claim`);
    }
  } else if (capture.profile?.name === "storybook-pattern-contract-documentation") {
    if (
      !capture.id.startsWith("pattern.group.") ||
      capture.profile?.product_profile !== "not-present" ||
      capture.profile?.host_context?.kind !== "phoenix-storybook-pattern-contract-index" ||
      capture.profile?.host_context?.data_admin_profile_marker !== null ||
      capture.presentation_scope?.kind !== "storybook-pattern-contract-documentation" ||
      capture.presentation_scope?.product_ui_preview !== false ||
      capture.presentation_scope?.profile !== "storybook-pattern-contract-documentation"
    ) {
      fail(`${capture.id} does not preserve the static pattern documentation claim boundary`);
    }
    let routePath = "";
    try {
      routePath = new URL(capture.route, "http://phase.invalid").pathname;
    } catch {
      fail(`${capture.id} has an invalid pattern documentation route`);
    }
    if (routePath !== PATTERN_CONTRACT_ROUTE || capture.profile.host_context.route !== PATTERN_CONTRACT_ROUTE) {
      fail(`${capture.id} does not use its exact source-confirmed pattern documentation route`);
    }
    if (!capture.profile.host_context.claim_limit?.includes("do not preview the Accrue product")) {
      fail(`${capture.id} overstates its static Storybook documentation claim`);
    }
  } else {
    if (!capture.profile || capture.profile.name !== "accrue") fail(`${capture.id} does not record the explicit Accrue profile`);
    if (capture.presentation_scope?.kind === "storybook-area-documentation") {
      fail(`${capture.id} cannot use the native Storybook documentation exception`);
    }
  }
  if (!capture.settled || capture.settled.fonts !== true || capture.settled.images !== true || capture.settled.layout !== true) {
    fail(`${capture.id} was not recorded as a settled capture`);
  }
  return { absolute, bytes, dimensions };
}

function validateComponentRegistryCompatibilityCapture(capture, entry) {
  if (capture.profile?.name !== "storybook-accrue-admin-sandbox") return;
  const host = capture.profile.host_context;
  const routePath = new URL(capture.route, "http://phase.invalid").pathname;
  if (routePath !== "/billing/dev/storybook/components/component_registry") {
    fail(`${capture.id} does not use the source-confirmed component-registry route`);
  }
  if (!entry.id.startsWith("primitive.") || !(entry.story_refs || []).includes(COMPONENT_REGISTRY_STORY)) {
    fail(`${capture.id} uses the component sandbox lane outside its source-linked registry specimen`);
  }
  if (
    !host.class_tokens?.includes("psb-sandbox") ||
    !host.class_tokens?.includes("accrue-admin") ||
    host.data_admin_profile_marker !== null
  ) {
    fail(`${capture.id} does not bind the actual Phoenix Storybook component host`);
  }
  const expectedTokens = capture.theme === "dark"
    ? { base: "#17392D", elevated: "#1F4538", primary: "#F3EEDF", muted: "#A7BCAE", accent: "#8FCBAA" }
    : { base: "#F3EEDF", elevated: "#FBF8F0", primary: "#17392D", muted: "#5B6A60", accent: "#17392D" };
  for (const [name, expected] of Object.entries(expectedTokens)) {
    if (String(host.tokens?.[name] || "").toUpperCase() !== expected) {
      fail(`${capture.id} Storybook ${name} token differs from its settled ${capture.theme} theme`);
    }
  }
  if (host.color_scheme !== capture.theme) fail(`${capture.id} Storybook color scheme differs from its selected theme`);
  if (
    !host.tokens?.font_sans?.includes("Public Sans") ||
    !host.tokens?.font_display?.includes("Besley") ||
    !host.tokens?.font_mono?.includes("IBM Plex Mono")
  ) {
    fail(`${capture.id} Storybook typography differs from the source-defined Accrue brand roles`);
  }
  for (const [label, style] of [["registry row", host.registry_row], ["state marker", host.state_marker]]) {
    for (const field of ["font_family", "color", "background_color", "border_color"]) {
      nonEmpty(style?.[field], `${capture.id} settled ${label} style ${field}`);
    }
    if (!style.font_family.includes("Public Sans")) fail(`${capture.id} settled ${label} font is not the source-defined Public Sans role`);
  }
  const expectedSettledStyles = capture.theme === "dark"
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
  const actualSettledStyles = {
    row_background: host.registry_row.background_color,
    row_color: host.registry_row.color,
    row_border: host.registry_row.border_color,
    state_background: host.state_marker.background_color,
    state_color: host.state_marker.color,
    state_border: host.state_marker.border_color,
  };
  for (const [name, expected] of Object.entries(expectedSettledStyles)) {
    if (actualSettledStyles[name] !== expected) {
      fail(`${capture.id} settled Storybook component-registry ${name} differs from its ${capture.theme} Accrue role`);
    }
  }
  if (host.registry_row?.family !== entry.id.replace(/^primitive\./, "")) fail(`${capture.id} registry row belongs to a different component family`);
  if (host.state_marker?.state !== capture.id.split("::")[1]) fail(`${capture.id} registry state marker differs from its exact state`);
  if (host.rendered_control_count !== 0 || host.specimen_scope !== "Aggregate registry row only; referenced component variations are not rendered in this page.") {
    fail(`${capture.id} incorrectly claims the aggregate registry row renders its referenced component specimen`);
  }
  const [, state] = capture.id.split("::");
  const family = entry.id.replace(/^primitive\./, "");
  const expectedSelector = `[data-storybook-family="${family}"]`;
  const expectedMarkerSelector = `${expectedSelector} [data-storybook-state="${state}"]`;
  const region = capture.capture_region;
  const regionIdentityMatches = region &&
    region.selector === expectedSelector &&
    region.marker_selector === expectedMarkerSelector &&
    region.selected_marker_text === host.state_marker.text &&
    region.selected_marker_visible_and_unobscured === true &&
    region.bounds_css_px?.width === capture.container_css_px &&
    region.bounds_css_px?.width >= 1 &&
    region.bounds_css_px?.height >= 1 &&
    region.viewport_bounds_css_px?.width === capture.viewport_css_px &&
    region.viewport_bounds_css_px?.height >= 1 &&
    region.bounds_css_px?.x >= 0 &&
    region.bounds_css_px?.x + region.bounds_css_px?.width <= region.viewport_bounds_css_px?.width &&
    region.selected_marker_bounds_css_px?.x >= region.bounds_css_px?.x &&
    region.selected_marker_bounds_css_px?.x + region.selected_marker_bounds_css_px?.width <= region.bounds_css_px?.x + region.bounds_css_px?.width &&
    region.selected_marker_bounds_css_px?.y >= region.bounds_css_px?.y &&
    region.selected_marker_bounds_css_px?.y + region.selected_marker_bounds_css_px?.height <= region.bounds_css_px?.y + region.bounds_css_px?.height &&
    region.selected_marker_bounds_css_px?.x >= 0 &&
    region.selected_marker_bounds_css_px?.x + region.selected_marker_bounds_css_px?.width <= region.viewport_bounds_css_px?.width &&
    region.selected_marker_bounds_css_px?.y >= 0 &&
    region.selected_marker_bounds_css_px?.y + region.selected_marker_bounds_css_px?.height <= region.viewport_bounds_css_px?.height;
  const completeRowCapture = region?.kind === "source-bound-index-card-row" &&
    regionIdentityMatches &&
    region.scroll_method === "Element.scrollIntoView({ block: center, inline: nearest, behavior: instant })" &&
    region.bounds_css_px.y >= 0 &&
    region.bounds_css_px.y + region.bounds_css_px.height <= region.viewport_bounds_css_px.height &&
    (region.row_entirely_within_viewport === undefined || region.row_entirely_within_viewport === true) &&
    (!region.capture_bounds_css_px || (
      region.capture_bounds_css_px.x === region.bounds_css_px.x &&
      region.capture_bounds_css_px.y === region.bounds_css_px.y &&
      region.capture_bounds_css_px.width === region.bounds_css_px.width &&
      region.capture_bounds_css_px.height === region.bounds_css_px.height
    )) &&
    (!region.capture_scope || region.capture_scope === "Complete registry index-card row; referenced component variations are not rendered in this page.");
  const focusedStateBandCapture = region?.kind === "source-bound-index-card-state-band" &&
    regionIdentityMatches &&
    region.scroll_method === "Temporarily set 132px scroll-margin, scroll family row to start, restore style before capture" &&
    region.row_entirely_within_viewport === false &&
    region.capture_bounds_css_px?.x === region.bounds_css_px.x &&
    region.capture_bounds_css_px?.y === region.bounds_css_px.y &&
    region.capture_bounds_css_px?.width === region.bounds_css_px.width &&
    region.capture_bounds_css_px?.height >= region.selected_marker_bounds_css_px?.y + region.selected_marker_bounds_css_px?.height - region.bounds_css_px?.y &&
    region.capture_bounds_css_px?.x >= 0 &&
    region.capture_bounds_css_px?.y >= 0 &&
    region.capture_bounds_css_px?.x + region.capture_bounds_css_px?.width <= region.viewport_bounds_css_px?.width &&
    region.capture_bounds_css_px?.y + region.capture_bounds_css_px?.height <= region.viewport_bounds_css_px?.height &&
    region.heading_visible_and_unobscured === true &&
    region.applicable_states_field_visible_and_unobscured === true &&
    region.capture_scope === "Family heading, variants, and applicable states field through the selected static state label; remaining index-card content is outside this viewport crop.";
  if (!completeRowCapture && !focusedStateBandCapture) {
    fail(`${capture.id} does not show its exact selected state in a visible, source-bound index-card row capture`);
  }
  sameJson(host.source_bindings?.map((item) => item.path), COMPONENT_SANDBOX_PROFILE_SOURCES, `${capture.id} profile source binding paths`);
  for (const binding of host.source_bindings) {
    const sourcePath = resolveRepoSourceFile(binding.path, `${capture.id} profile source`);
    const sourceBytes = readFileSync(sourcePath);
    assertDigest(sourceBytes, binding.sha256, `${capture.id} profile source ${binding.path}`);
  }
  const storybookConfig = readFileSync(resolveRepoSourceFile(COMPONENT_SANDBOX_PROFILE_SOURCES[0], "Storybook configuration"), "utf8");
  const themeCss = readFileSync(resolveRepoSourceFile(COMPONENT_SANDBOX_PROFILE_SOURCES[1], "theme tokens"), "utf8");
  const appCss = readFileSync(resolveRepoSourceFile(COMPONENT_SANDBOX_PROFILE_SOURCES[2], "profile typography"), "utf8");
  if (!storybookConfig.includes('sandbox_class: "accrue-admin"')) fail(`${capture.id} Storybook source no longer declares its branded sandbox`);
  if (
    !themeCss.includes('.psb-sandbox.accrue-admin {\n  --ax-font-sans: "Public Sans"') ||
    !themeCss.includes(".psb-sandbox.accrue-admin") ||
    !appCss.includes('.psb-sandbox.accrue-admin .ax-shell[data-admin-profile="accrue"]')
  ) {
    fail(`${capture.id} source no longer supports the recorded Storybook brand/shell boundary`);
  }
  if (!host.claim_limit?.includes("no data-admin-profile marker, full AppShell")) {
    fail(`${capture.id} Storybook component-sandbox claim limit is missing`);
  }
}

function validatePatternContractDocumentationCapture(capture, entry) {
  if (capture.profile?.name !== "storybook-pattern-contract-documentation") return;
  const host = capture.profile.host_context;
  const routePath = new URL(capture.route, "http://phase.invalid").pathname;
  const caseParts = capture.id.split("::");
  const expectedSlug = entry.id.startsWith("pattern.group.") ? entry.id.slice("pattern.group.".length) : "";
  const expectedState = caseParts[1];
  if (routePath !== PATTERN_CONTRACT_ROUTE || host.route !== PATTERN_CONTRACT_ROUTE) {
    fail(`${capture.id} does not use the exact pattern documentation route`);
  }
  if (
    !entry.id.startsWith("pattern.group.") ||
    !(entry.story_refs || []).includes(PATTERN_CONTRACT_STORY) ||
    !(entry.source_refs || []).some((reference) => reference.path === "accrue_admin/lib/accrue_admin/dev/component_registry.ex") ||
    host.story_ref !== PATTERN_CONTRACT_STORY ||
    host.group_slug !== expectedSlug ||
    host.state_marker?.state !== expectedState ||
    String(host.state_marker?.text || "").trim() !== expectedState
  ) {
    fail(`${capture.id} does not bind the exact current group, state token, and source story`);
  }
  if (
    host.rendered_control_count !== 0 ||
    host.specimen_scope !== "Static component-group contract card; no component controls, selected state, outcome, or interaction are rendered on this page."
  ) {
    fail(`${capture.id} incorrectly claims a static group contract renders product controls or state behavior`);
  }
  for (const [label, style] of [["group", host.group_style], ["heading", host.heading_style], ["state token", host.state_marker]]) {
    for (const field of label === "heading" ? ["font_family", "color"] : ["font_family", "color", "background_color", "border_color"]) {
      nonEmpty(style?.[field], `${capture.id} settled ${label} style ${field}`);
    }
  }
  const expectedThemeStyle = capture.theme === "dark"
    ? { background_color: "rgb(31, 69, 56)", color: "rgb(243, 238, 223)", border_color: "rgba(242, 237, 222, 0.16)" }
    : { background_color: "rgb(251, 248, 240)", color: "rgb(23, 57, 45)", border_color: "rgb(216, 208, 188)" };
  if (
    host.group_style.background_color !== expectedThemeStyle.background_color ||
    host.group_style.color !== expectedThemeStyle.color ||
    host.group_style.border_color !== expectedThemeStyle.border_color ||
    host.heading_style.color !== expectedThemeStyle.color ||
    host.state_marker.color !== expectedThemeStyle.color ||
    host.state_marker.border_color !== expectedThemeStyle.color ||
    host.state_marker.background_color !== "rgba(0, 0, 0, 0)" ||
    !host.group_style.font_family.includes("Public Sans") ||
    !host.heading_style.font_family.includes("Public Sans")
  ) {
    fail(`${capture.id} settled group palette or typography does not match its actual light/dark Storybook style`);
  }
  if (!Array.isArray(host.document_class_tokens) || !host.document_class_tokens.every((item) => typeof item === "string")) {
    fail(`${capture.id} has no measured Storybook document theme class context`);
  }
  if (host.document_class_tokens.includes("psb:dark") !== (capture.theme === "dark")) {
    fail(`${capture.id} settled Storybook document theme class does not match its exact capture theme`);
  }
  const region = capture.capture_region;
  const expectedSelector = `[data-component-group="${expectedSlug}"]`;
  const expectedTaxonomySelector = `${expectedSelector} [data-group-state="${expectedState}"]`;
  // Earlier immutable probes used “selected marker” field names. Accept those
  // only as capture metadata compatibility; the source is a taxonomy token,
  // never a visually selected or active product state.
  const taxonomySelector = region.state_taxonomy_selector || region.marker_selector;
  const taxonomyText = region.state_taxonomy_text ?? region.selected_marker_text;
  const taxonomyBounds = region.state_taxonomy_bounds_css_px || region.selected_marker_bounds_css_px;
  const imageRegionBounds = region.image_region_bounds_css_px || region.bounds_css_px;
  if (![imageRegionBounds?.x, imageRegionBounds?.y, imageRegionBounds?.width, imageRegionBounds?.height].every(Number.isFinite) || imageRegionBounds.width < 1 || imageRegionBounds.height < 1) {
    fail(`${capture.id} has invalid measured image region bounds`);
  }
  if (![region.viewport_bounds_css_px?.width, region.viewport_bounds_css_px?.height].every(Number.isFinite) || region.viewport_bounds_css_px.width < 1 || region.viewport_bounds_css_px.height < 1) {
    fail(`${capture.id} has invalid measured viewport bounds`);
  }
  const taxonomyWithinImageRegion = Boolean(
    taxonomyBounds && imageRegionBounds &&
    taxonomyBounds.x >= imageRegionBounds.x &&
    taxonomyBounds.x + taxonomyBounds.width <= imageRegionBounds.x + imageRegionBounds.width &&
    taxonomyBounds.y >= imageRegionBounds.y &&
    taxonomyBounds.y + taxonomyBounds.height <= imageRegionBounds.y + imageRegionBounds.height
  );
  const taxonomyVisibleInImage = region.state_taxonomy_visible_in_saved_image ??
    region.selected_marker_visible_in_saved_image ?? taxonomyWithinImageRegion;
  const taxonomyUnobscured = region.viewport_visibility?.state_taxonomy_nine_point_hit_test_unobscured ?? true;
  const taxonomyActuallyVisibleInImage = taxonomyWithinImageRegion && taxonomyUnobscured;
  const cardBoundsFullyInSavedImage = region.card_bounds_fully_in_saved_image ?? region.full_card_image;
  const acceptedVisibilityBasis =
    typeof region.visibility_basis === "string" && (
      region.visibility_basis.includes("Complete Playwright locator screenshot") ||
      region.visibility_basis.includes("Page screenshot clip at measured current viewport coordinates") ||
      region.visibility_basis.includes("Unmodified full-viewport page screenshot")
    );
  const acceptedCaptureScope = [
    "Complete static group-contract card; the requested state is a listed contract token, not an active control, rendered outcome, or observed behavior.",
    "Complete static group-contract card plus any requested taxonomy-token overflow still inside the viewport; off-viewport content is not captured. The token is listed taxonomy, not an active control, rendered outcome, or observed behavior.",
    "Complete viewport after an explicit centered scroll, including the static group-contract card and any visible Storybook chrome. Off-viewport content is not captured. The token is listed taxonomy, not an active control, rendered outcome, or observed behavior.",
  ].includes(region.capture_scope);
  const captureContractFailures = [
    ...(region?.kind !== "source-bound-pattern-contract-card" ? ["capture kind"] : []),
    ...(region.selector !== expectedSelector ? ["group selector"] : []),
    ...(taxonomySelector !== expectedTaxonomySelector ? ["taxonomy selector"] : []),
    ...(String(taxonomyText || "").trim() !== expectedState ? ["taxonomy text"] : []),
    ...(typeof taxonomyVisibleInImage !== "boolean" ? ["taxonomy image visibility type"] : []),
    ...(taxonomyVisibleInImage !== taxonomyActuallyVisibleInImage ? ["taxonomy image visibility disagrees with geometry/hit test"] : []),
    ...(cardBoundsFullyInSavedImage !== true ? ["card bounds are not fully in saved image"] : []),
    ...(region.visibility_basis && !acceptedVisibilityBasis ? ["visibility basis"] : []),
    ...(!acceptedCaptureScope ? ["capture scope"] : []),
  ];
  if (captureContractFailures.length) {
    fail(`${capture.id} does not show the exact source-bound static contract card and state taxonomy: ${captureContractFailures.join(", ")}`);
  }
  for (const [label, bounds] of [
    ["card", region.bounds_css_px],
    ["state taxonomy token", taxonomyBounds],
    ["heading", region.heading_bounds_css_px],
  ]) {
    if (![bounds?.x, bounds?.y, bounds?.width, bounds?.height].every(Number.isFinite) || bounds.width < 1 || bounds.height < 1) {
      fail(`${capture.id} has invalid measured ${label} bounds`);
    }
  }
  if (
    region.viewport_bounds_css_px?.width !== capture.viewport_css_px ||
    (region.host_container_css_px !== undefined && region.host_container_css_px !== capture.container_css_px) ||
    (host.container_css_px !== undefined && host.container_css_px !== capture.container_css_px) ||
    imageRegionBounds.x < 0 ||
    imageRegionBounds.y < 0 ||
    imageRegionBounds.x + imageRegionBounds.width > region.viewport_bounds_css_px.width ||
    imageRegionBounds.y + imageRegionBounds.height > (region.viewport_bounds_css_px.height || Number.POSITIVE_INFINITY) ||
    region.bounds_css_px.x < imageRegionBounds.x ||
    region.bounds_css_px.x + region.bounds_css_px.width > imageRegionBounds.x + imageRegionBounds.width ||
    region.bounds_css_px.y < imageRegionBounds.y ||
    region.bounds_css_px.y + region.bounds_css_px.height > imageRegionBounds.y + imageRegionBounds.height
  ) {
    fail(`${capture.id} pattern card geometry does not contain its requested state token`);
  }
  const savedImageBounds = region.saved_image_bounds_px || { width: capture.image_width, height: capture.image_height };
  const rasterizedCardBounds = {
    width: Math.ceil(imageRegionBounds.x + imageRegionBounds.width) - Math.floor(imageRegionBounds.x),
    height: Math.ceil(imageRegionBounds.y + imageRegionBounds.height) - Math.floor(imageRegionBounds.y),
  };
  if (
    savedImageBounds.width !== capture.image_width || savedImageBounds.height !== capture.image_height ||
    Math.abs(capture.image_width - rasterizedCardBounds.width) > 1 ||
    Math.abs(capture.image_height - rasterizedCardBounds.height) > 1
  ) {
    fail(`${capture.id} saved image does not contain the complete measured pattern contract card`);
  }
  if (region.viewport_visibility !== undefined) {
    for (const field of ["heading_fully_visible_and_unobscured", "state_taxonomy_fully_visible_and_unobscured"]) {
      const legacyField = field === "state_taxonomy_fully_visible_and_unobscured"
        ? "selected_marker_fully_visible_and_unobscured"
        : null;
      if (
        typeof region.viewport_visibility[field] !== "boolean" &&
        !(legacyField && typeof region.viewport_visibility[legacyField] === "boolean")
      ) {
        fail(`${capture.id} has no honest viewport visibility result for ${field}`);
      }
    }
    for (const field of ["heading_fully_in_saved_image", "state_taxonomy_fully_in_saved_image"]) {
      if (region.viewport_visibility[field] !== undefined && typeof region.viewport_visibility[field] !== "boolean") {
        fail(`${capture.id} has no honest saved-image region result for ${field}`);
      }
    }
    nonEmpty(region.viewport_visibility.fixed_overlay_limit, `${capture.id} viewport/fixed-overlay visibility limit`);
  }
  if (
    region.card_fully_unobscured_in_viewport !== undefined &&
    typeof region.card_fully_unobscured_in_viewport !== "boolean"
  ) {
    fail(`${capture.id} has no honest whole-card overlay result`);
  }
  sameJson(host.source_bindings?.map((item) => item.path), PATTERN_CONTRACT_STYLE_SOURCES, `${capture.id} pattern documentation source bindings`);
  for (const binding of host.source_bindings) {
    const sourcePath = resolveRepoSourceFile(binding.path, `${capture.id} pattern documentation source`);
    assertDigest(readFileSync(sourcePath), binding.sha256, `${capture.id} source ${binding.path}`);
  }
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
  if (!pilot.run.manifest_path || !pilot.run.manifest_sha256 || !pilot.run.receipt_path || !pilot.run.receipt_sha256) {
    fail("pilot run receipt references are incomplete");
  }
  const manifestPath = resolvedInside(PHASE_DIR, pilot.run.manifest_path, "pilot run manifest");
  const receiptPath = resolvedInside(PHASE_DIR, pilot.run.receipt_path, "pilot capture receipt");
  if (sha256(readFileSync(manifestPath)) !== pilot.run.manifest_sha256) fail("pilot run manifest digest is stale");
  if (sha256(readFileSync(receiptPath)) !== pilot.run.receipt_sha256) fail("pilot capture receipt digest is stale");
  const runManifest = readJson(manifestPath, "pilot run manifest");
  const runResult = validateRunManifest(runManifest, expectedPilotCases);
  if (runManifest.run_id !== pilot.run.id || runResult.captured_count !== pilot.captures.length) {
    fail("pilot run manifest identity or capture count differs from the ledger");
  }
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
    if (["storybook-accrue-admin-sandbox", "storybook-pattern-contract-documentation"].includes(capture.profile?.name) && inspected.claim_scope !== "state_identity_only") {
      fail(`${inspected.capture_id} reviewer scope overstates the aggregate registry index card`);
    }
  }
  for (const field of ASSESSMENT_FIELDS) nonEmpty(review.assessment?.[field], `review assessment ${field}`);
  validateOwnershipRoles(review.ownership);
  if (
    !Array.isArray(review.evidence_labels) ||
    !review.evidence_labels.some((label) => String(label).trim().toLowerCase() === "observed" || String(label).trim().toLowerCase().startsWith("observed:"))
  ) {
    fail("review must distinguish observed evidence from hypothesis");
  }
  if (!Array.isArray(review.findings)) fail("review findings must be an array, including when empty");
  for (const finding of review.findings) validateFinding(finding);
  if (!review.verdict || !["accepted", "accepted_with_findings", "reject"].includes(review.verdict)) fail("review verdict is invalid");
  validateClaimLimits(review.claim_limits);
}

function captureReviewAdapter(review) {
  const claimLimits = Array.isArray(review.claim_limits)
    ? {
        adopter_comprehension: "unmeasured_nonblocking",
        provider_outcomes: "not_observed",
        mounted_authorization: "not_observed",
        source_claim_limits: review.claim_limits,
      }
    : review.claim_limits;
  return {
    status: "reviewed",
    ...review,
    findings: review.findings || [],
    claim_limits: claimLimits,
  };
}

function sameJson(actual, expected, label) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) fail(`${label} differs from its source record`);
}

function resolveRepoSourceFile(relative, label) {
  const candidates = [relative, path.posix.join("accrue_admin", relative)];
  const candidate = candidates.find((item) => existsSync(path.resolve(ROOT, item)));
  if (!candidate) fail(`${label} does not exist: ${relative}`);
  return resolvedInside(ROOT, candidate, label);
}

function caseIdentity(row) {
  const [entryId, state, theme, width, ...rest] = row.case_id.split("::");
  if (!entryId || !state || !theme || !width || rest.length) fail(`${row.case_id} has an invalid case identity`);
  return { entryId, state, theme, width };
}

function loadBatchRuns(ledger) {
  if (!Array.isArray(ledger.runs) || ledger.runs.length === 0) fail(`${ledger.batch} has no retained capture runs`);
  const runIds = assertUnique(ledger.runs.map((row) => row.id), `${ledger.batch} run IDs`);
  const byId = new Map();
  for (const run of ledger.runs) {
    nonEmpty(run.id, "batch run ID");
    const manifestPath = resolvedInside(PHASE_DIR, run.manifest_path, `${run.id} run manifest`);
    const receiptPath = resolvedInside(PHASE_DIR, run.receipt_path, `${run.id} capture receipt`);
    const renderedPath = resolvedInside(PHASE_DIR, run.rendered_cases_path, `${run.id} rendered cases`);
    assertDigest(readFileSync(manifestPath), run.manifest_sha256, `${run.id} run manifest`);
    assertDigest(readFileSync(receiptPath), run.receipt_sha256, `${run.id} capture receipt`);
    assertDigest(readFileSync(renderedPath), run.rendered_cases_sha256, `${run.id} rendered cases`);
    const manifest = readJson(manifestPath, `${run.id} run manifest`);
    const receipt = readJson(receiptPath, `${run.id} capture receipt`);
    const rendered = readJson(renderedPath, `${run.id} rendered cases`);
    if (manifest.run_id !== run.id || receipt.run_id !== run.id || rendered.run_id !== run.id) {
      fail(`${run.id} referenced run/receipt identity does not match`);
    }
    if (manifest.status !== run.manifest_status || receipt.run_status !== run.receipt_status) {
      fail(`${run.id} recorded status differs from its immutable run evidence`);
    }
    if (manifest.selected_case_ids.length !== run.selected_case_count || manifest.captures.length !== run.actual_capture_count) {
      fail(`${run.id} recorded selection/capture counts differ from its run manifest`);
    }
    if (receipt.selected_case_ids.length !== manifest.selected_case_ids.length) fail(`${run.id} receipt selection count differs from its manifest`);
    assertExactSet(receipt.selected_case_ids, manifest.selected_case_ids, `${run.id} receipt selected cases`);
    const currentCatalogDigest = sha256(readFileSync(CATALOG_PATH));
    const catalog = readJson(CATALOG_PATH, "catalog");
    if (receipt.catalog_snapshot_digest !== currentCatalogDigest || receipt.catalog_revision !== catalog.revision) {
      fail(`${run.id} capture receipt is not bound to the current catalog`);
    }
    if (!Array.isArray(rendered.rows) || rendered.rows.length !== receipt.rows.length) {
      fail(`${run.id} rendered-case rows differ from its capture receipt`);
    }
    const missingCaptureIds = manifest.selected_case_ids.filter((id) => !manifest.captures.some((item) => item.case_id === id));
    if (manifest.status === "complete" && missingCaptureIds.length) {
      if (!run.disposition_path) fail(`${run.id} claims complete with missing captures and has no retained disposition`);
      const dispositionPath = resolvedInside(PHASE_DIR, run.disposition_path, `${run.id} run disposition`);
      const disposition = readJson(dispositionPath, `${run.id} run disposition`);
      if (
        disposition.run_id !== run.id ||
        !String(disposition.disposition || "").includes("partial-retained-captures") ||
        !String(disposition.disposition || "").includes("not accepted as a complete")
      ) {
        fail(`${run.id} complete/missing-capture mismatch is not honestly dispositioned`);
      }
      const mismatch = disposition.observed_mismatch || {};
      if (
        mismatch.selected_case_count !== manifest.selected_case_ids.length ||
        mismatch.manifest_capture_count !== manifest.captures.length ||
        mismatch.missing_capture_case_count !== missingCaptureIds.length
      ) {
        fail(`${run.id} partial-retained disposition counts differ from its immutable run`);
      }
      const missingEntries = [...new Set(missingCaptureIds.map((id) => id.split("::")[0]))].sort();
      assertExactSet(mismatch.missing_entries || [], missingEntries, `${run.id} disposition missing entries`);
    } else if (manifest.status !== "complete" && missingCaptureIds.length) {
      if (!run.disposition_path) fail(`${run.id} incomplete run has no retained disposition`);
      const disposition = readJson(resolvedInside(PHASE_DIR, run.disposition_path, `${run.id} run disposition`), `${run.id} run disposition`);
      if (disposition.run_id !== run.id) fail(`${run.id} disposition identity does not match`);
      assertExactSet(disposition.missing_case_ids || [], missingCaptureIds, `${run.id} disposition missing captures`);
    }
    byId.set(run.id, { record: run, manifest, receipt, rendered });
  }
  return byId;
}

function receiptRowFor(receipt, row) {
  const identity = caseIdentity(row);
  return receipt.rows.find((item) => item.entry_id === identity.entryId && item.state === identity.state && item.theme === identity.theme && item.width === identity.width);
}

function validateCaptureProvenance(row, capture, run, captureProperty = "review_capture") {
  const adapted = {
    ...capture,
    id: capture.id || row.capture_id,
    case_id: capture.case_id || row.case_id,
    image_width: capture.image_width ?? capture.image_width_px,
    image_height: capture.image_height ?? capture.image_height_px,
  };
  const { bytes } = validateCapture(adapted, capture.run_id);
  if (adapted.case_id !== row.case_id || adapted.id !== row.capture_id) fail(`${row.case_id} capture ID binding differs`);
  if (row.theme !== adapted.theme || row.capture.sha256 !== adapted.sha256) fail(`${row.case_id} capture theme/hash differs`);
  const identity = caseIdentity(row);
  if (identity.entryId !== row.entry_id || identity.state !== row.state || identity.theme !== row.theme || identity.width !== row.width) {
    fail(`${row.case_id} ledger identity fields differ from its exact case ID`);
  }
  if (identity.width.startsWith("viewport-") && adapted.viewport_css_px !== Number(identity.width.slice("viewport-".length))) {
    fail(`${row.case_id} viewport width differs from its capture`);
  }
  if (identity.width.startsWith("embedded-") && Math.abs(adapted.container_css_px - Number(identity.width.slice("embedded-".length))) > 1) {
    fail(`${row.case_id} embedded container width differs from its capture`);
  }
  if (adapted.run_id !== run.record.id) fail(`${row.case_id} references the wrong capture run`);
  const image = run.manifest.captures.find((item) => item.case_id === row.case_id && item.id === adapted.id);
  if (!image || image.path !== adapted.path || image.sha256 !== adapted.sha256) fail(`${row.case_id} is missing an exact run-manifest image binding`);
  const receiptRow = receiptRowFor(run.receipt, row);
  const receiptCapture = receiptRow?.[captureProperty];
  if (!receiptCapture) fail(`${row.case_id} is missing its receipt capture record`);
  const renderedRow = run.rendered.rows.find((item) => item.entry_id === identity.entryId && item.state === identity.state && item.theme === identity.theme && item.width === identity.width);
  const renderedCapture = renderedRow?.[captureProperty];
  if (!renderedCapture) fail(`${row.case_id} is missing its rendered-case record`);
  const fields = ["id", "case_id", "run_id", "path", "sha256", "image_width", "image_height", "viewport_css_px", "container_css_px", "theme", "zoom", "visual_viewport_scale", "route", "scenario", "as_of", "fixture_identity", "renderer_identity", "source_sha256", "source_paths", "raw_domain_text", "profile", "presentation_scope", "settled"];
  if (adapted.capture_region) fields.push("capture_region");
  for (const field of fields) {
    sameJson(adapted[field], receiptCapture[field], `${row.case_id} receipt ${field}`);
    sameJson(adapted[field], renderedCapture[field], `${row.case_id} rendered ${field}`);
  }
  if (row.source_sha256 !== adapted.source_sha256) fail(`${row.case_id} source identity differs from its capture`);
  sameJson(row.source_paths, adapted.source_paths, `${row.case_id} source paths`);
  const sourceRefs = row.source_refs || [];
  const sourcePaths = sourceRefs.map((item) => item.path).filter(Boolean);
  sameJson(adapted.source_paths, sourcePaths, `${row.case_id} source references`);
  const entry = readJson(CATALOG_PATH, "catalog").entries.find((item) => item.id === row.entry_id);
  if (!entry) fail(`${row.case_id} references an unknown catalog entry`);
  validateComponentRegistryCompatibilityCapture(adapted, entry);
  validatePatternContractDocumentationCapture(adapted, entry);
  sameJson(row.source_refs || [], entry.source_refs, `${row.case_id} catalog source references`);
  sameJson(row.story_refs || [], entry.story_refs, `${row.case_id} catalog story references`);
  if (adapted.scenario !== `${row.entry_id}/${row.state}`) fail(`${row.case_id} scenario identity differs`);
  if (adapted.fixture_identity?.provider !== (entry.scenario_provider || "not declared")) fail(`${row.case_id} fixture provider differs from the current catalog`);
  const digestValues = run.receipt.source_file_digests || {};
  const sourcePairs = [];
  for (const relative of adapted.source_paths) {
    const sourcePath = resolveRepoSourceFile(relative, `${row.case_id} source file`);
    const actual = sha256(readFileSync(sourcePath));
    if (digestValues[relative] !== actual) fail(`${row.case_id} source digest is stale for ${relative}`);
    sourcePairs.push({ path: relative, sha256: digestValues[relative] || "missing" });
  }
  const sourceDigest = sha256(Buffer.from(JSON.stringify(sourcePairs)));
  if (sourceDigest !== adapted.source_sha256) fail(`${row.case_id} source provenance hash is inconsistent`);
  if (adapted.profile?.name === "storybook-accrue-admin-sandbox") {
    const scope = row.claim_scope_provenance;
    if (
      row.claim_scope !== "state_identity_only" ||
      scope?.source_profile !== adapted.profile.name ||
      scope?.source_field !== "profile.host_context.specimen_scope" ||
      scope?.specimen_scope !== "Aggregate registry row only; referenced component variations are not rendered in this page." ||
      scope?.rendered_control_count !== 0 ||
      scope?.visible_state_evidence !== "family_and_applicable_state_taxonomy_only" ||
      scope?.requested_state_identity_basis !== "case_id/source/receipt metadata; not a visually selected state" ||
      scope?.resolution !== "Pixels establish the family and listed applicable-state taxonomy; requested case/state identity comes from source/receipt metadata, not a visually selected state; no component control or state change is rendered."
    ) {
      fail(`${row.case_id} resolved claim promotes its aggregate index card beyond state identity only`);
    }
    sameJson(scope.source_bindings, adapted.profile.host_context.source_bindings, `${row.case_id} claim scope source provenance`);
  } else if (adapted.profile?.name === "storybook-pattern-contract-documentation") {
    const scope = row.claim_scope_provenance;
    if (
      row.claim_scope !== "state_identity_only" ||
      scope?.source_profile !== adapted.profile.name ||
      scope?.source_field !== "profile.host_context.specimen_scope" ||
      scope?.specimen_scope !== adapted.profile.host_context.specimen_scope ||
      scope?.rendered_control_count !== 0 ||
      scope?.visible_state_evidence !== "group_contract_state_taxonomy_only" ||
      scope?.requested_state_identity_basis !== "case_id/source/receipt metadata; not a visually selected state" ||
      scope?.resolution !== "Pixels establish the static group contract and listed state taxonomy only; requested case/state identity comes from source/receipt metadata; no product control, outcome, or state change is rendered."
    ) {
      fail(`${row.case_id} resolved claim promotes static group documentation beyond state identity only`);
    }
    sameJson(scope.source_bindings, adapted.profile.host_context.source_bindings, `${row.case_id} pattern documentation source provenance`);
  } else if (row.claim_scope !== undefined || row.claim_scope_provenance !== undefined) {
    fail(`${row.case_id} carries an index-card claim outside the source-supported Storybook registry lane`);
  }
  const rendererPath = adapted.renderer_identity?.path;
  if (!rendererPath || !digestValues[rendererPath]) fail(`${row.case_id} renderer provenance is missing from the receipt`);
  const rendererFile = resolveRepoSourceFile(rendererPath, `${row.case_id} renderer file`);
  if (sha256(readFileSync(rendererFile)) !== digestValues[rendererPath] || adapted.renderer_identity.sha256 !== digestValues[rendererPath]) {
    fail(`${row.case_id} renderer source digest is stale`);
  }
  if (bytes.length === 0) fail(`${row.case_id} image is empty`);
  return adapted;
}

function validateReviewerArtifact(review, caseId, capture) {
  if (!review.reviewer_artifact_path || !review.reviewer_artifact_sha256) return;
  const artifactPath = resolvedInside(PHASE_DIR, review.reviewer_artifact_path, `${caseId} reviewer artifact`);
  const bytes = readFileSync(artifactPath);
  assertDigest(bytes, review.reviewer_artifact_sha256, `${caseId} reviewer artifact`);
  const artifact = readJson(artifactPath, `${caseId} reviewer artifact`);
  if (artifact.reviewer !== review.independent_reviewer.identity) fail(`${caseId} reviewer identity differs from the source output`);
  if (JSON.stringify(artifact.assessment) !== JSON.stringify(review.assessment)) fail(`${caseId} assessment differs from the source reviewer output`);
  const inspected = (artifact.reviewed_cases || []).find((item) => item.case_id === caseId && item.sha256 === capture.sha256);
  if (!inspected) fail(`${caseId} has no independent review record for the exact image hash`);
  const recorded = (review.inspected_captures || []).find((item) => item.capture_id === capture.id);
  if (!recorded || recorded.sha256 !== capture.sha256 || recorded.content_specific_reason !== inspected.content_specific_reason) {
    fail(`${caseId} independent reviewer hash/reason binding differs`);
  }
  if (recorded.claim_scope !== inspected.claim_scope) fail(`${caseId} independent reviewer claim scope differs from the case ledger`);
  return artifact;
}

function validateSupplementalIndex(ledger, definition, runById, catalog, fullBatch) {
  if (!ledger.supplemental_evidence) {
    if (fullBatch && definition.name === "customer-subscription") fail("customer-subscription supplemental evidence index is missing");
    return;
  }
  const index = ledger.supplemental_evidence;
  const records = index.records || [];
  const expectedIds = [];
  const dispositionIds = [];
  const coverageGapIds = [];
  const artifactDispositions = new Map();
  const artifactCoverageGaps = new Map();
  const artifacts = new Map();
  const artifactReferences = index.reviewer_artifacts || [];
  if (!Array.isArray(artifactReferences)) fail(`${definition.name} supplemental reviewer artifacts must be an array`);
  for (const reference of artifactReferences) {
    const relative = reference.path;
    nonEmpty(relative, `${definition.name} supplemental reviewer artifact path`);
    const absolute = resolvedInside(PHASE_DIR, relative, "supplemental reviewer output");
    const bytes = readFileSync(absolute);
    assertDigest(bytes, reference.sha256, `${definition.name} supplemental reviewer output`);
    const artifact = readJson(absolute, "supplemental reviewer output");
    if (reference.reviewer !== artifact.reviewer) fail(`${relative} reviewer identity differs from its index record`);
    artifacts.set(relative, artifact);
    for (const reviewed of artifact.reviewed_cases || []) {
      if (reviewed.supplemental_capture_id) expectedIds.push(reviewed.supplemental_capture_id);
    }
    for (const disposition of artifact.capture_dispositions || []) {
      if (disposition.supplemental_capture_id) {
        dispositionIds.push(disposition.supplemental_capture_id);
        artifactDispositions.set(disposition.supplemental_capture_id, { disposition, artifact, relative });
      }
    }
    for (const gap of artifact.coverage_gaps || []) {
      if (gap.supplemental_capture_id) {
        coverageGapIds.push(gap.supplemental_capture_id);
        artifactCoverageGaps.set(gap.supplemental_capture_id, { gap, artifact, relative });
      }
    }
  }
  assertUnique(expectedIds, `${definition.name} supplemental reviewer capture IDs`);
  assertUnique(dispositionIds, `${definition.name} supplemental capture disposition IDs`);
  if (expectedIds.some((id) => dispositionIds.includes(id))) fail(`${definition.name} supplemental capture cannot be both reviewed and dispositioned`);
  assertExactSet(records.map((row) => row.capture.id), expectedIds, "supplemental independent image reviews");
  const indexedDispositions = index.capture_dispositions || [];
  assertUnique(indexedDispositions.map((row) => row.capture?.id), `${definition.name} ledger capture disposition IDs`);
  assertExactSet(indexedDispositions.map((row) => row.capture?.id), dispositionIds, "supplemental capture dispositions");
  assertUnique(coverageGapIds, `${definition.name} supplemental coverage gap IDs`);
  const indexedCoverageGaps = index.coverage_gaps || [];
  assertUnique(indexedCoverageGaps.map((row) => row.supplemental_capture_id), `${definition.name} ledger coverage gap IDs`);
  assertExactSet(indexedCoverageGaps.map((row) => row.supplemental_capture_id), coverageGapIds, "supplemental state-specific coverage gaps");
  if (runById.size) {
    const capturedSupplementalIds = [];
    for (const run of runById.values()) {
      for (const capture of run.manifest.captures || []) {
        if (String(capture.id).includes("::supplemental::")) capturedSupplementalIds.push(capture.id);
      }
    }
    assertUnique(capturedSupplementalIds, `${definition.name} captured supplemental IDs`);
    assertExactSet(
      [...expectedIds, ...dispositionIds],
      capturedSupplementalIds,
      "captured supplemental images reconciled to independent reviews or explicit dispositions",
    );
    if (index.captured_image_count !== undefined && index.captured_image_count !== capturedSupplementalIds.length) {
      fail(`${definition.name} supplemental captured-image count differs from its retained manifests`);
    }
    if (index.expected_capture_count !== undefined && index.expected_capture_count !== records.length) {
      fail(`${definition.name} supplemental reviewed-image count differs from its retained reviews`);
    }
  }
  if (fullBatch && definition.name === "customer-subscription" && expectedIds.length !== 20) {
    fail(`customer-subscription supplemental review set expected 20 images, found ${expectedIds.length}`);
  }
  if (!fullBatch) return;
  const rowById = new Map(ledger.cases.map((row) => [row.case_id, row]));
  for (const record of records) {
    const base = rowById.get(record.case_id);
    if (!base || !definition.case_ids.includes(record.case_id)) fail(`${record.case_id} supplemental image has no exact main case`);
    if (record.capture.case_id !== record.case_id || !record.capture.id.endsWith("::supplemental::" + record.region_id)) {
      fail(`${record.case_id} supplemental capture region identity differs`);
    }
    if (!record.capture.capture_region?.kind || !record.capture.capture_region?.selector || !record.capture.capture_region?.scroll_method) {
      fail(`${record.capture.id} has no source-bound scroll/disclosure capture region`);
    }
    const run = runById.get(record.capture.run_id);
    if (!run) fail(`${record.capture.id} references an unknown capture run`);
    const source = artifacts.get(record.reviewer_artifact_path);
    const artifactReference = artifactReferences.find((reference) => reference.path === record.reviewer_artifact_path);
    if (!source || !artifactReference || record.reviewer_artifact_sha256 !== artifactReference.sha256) {
      fail(`${record.capture.id} reviewer output hash is stale`);
    }
    const reviewed = (source.reviewed_cases || []).find((item) => item.case_id === record.case_id && item.supplemental_capture_id === record.capture.id);
    if (!reviewed || reviewed.sha256 !== record.capture.sha256) fail(`${record.capture.id} independent review does not match its image hash`);
    validateCaptureProvenance({ ...base, capture_id: record.capture.id, capture: record.capture, source_sha256: record.capture.source_sha256, source_paths: record.capture.source_paths }, record.capture, run, "supplemental_capture");
    const captureReview = record.review;
    validateReview(captureReviewAdapter(captureReview), [record.capture], run.record.producer);
    validateReviewerArtifact(captureReview, record.case_id, record.capture);
  }
  const rowByCaptureId = new Map(records.map((record) => [record.capture.id, record]));
  const dispositionByCaptureId = new Map(indexedDispositions.map((record) => [record.capture.id, record]));
  for (const record of indexedDispositions) {
    if (record.status !== "duplicate_unaccepted") fail(`${record.capture?.id || "supplemental disposition"} has an unsupported disposition`);
    nonEmpty(record.reason, `${record.capture?.id} disposition reason`);
    const capture = record.capture;
    const base = rowById.get(record.case_id);
    if (!base || !definition.case_ids.includes(record.case_id)) fail(`${record.case_id} disposition has no exact main case`);
    if (capture?.case_id !== record.case_id || !capture.id.includes("::supplemental::")) {
      fail(`${record.case_id} disposition capture identity differs`);
    }
    const run = runById.get(capture.run_id);
    if (!run) fail(`${capture.id} disposition references an unknown capture run`);
    const artifactReference = artifactReferences.find((reference) => reference.path === record.reviewer_artifact_path);
    const source = artifacts.get(record.reviewer_artifact_path);
    const sourceRow = artifactDispositions.get(capture.id);
    if (
      !artifactReference || !source || !sourceRow ||
      record.reviewer_artifact_sha256 !== artifactReference.sha256 ||
      sourceRow.relative !== record.reviewer_artifact_path ||
      sourceRow.disposition.path !== capture.path ||
      sourceRow.disposition.sha256 !== capture.sha256 ||
      sourceRow.disposition.case_id !== record.case_id ||
      sourceRow.disposition.status !== record.status ||
      sourceRow.disposition.reason !== record.reason ||
      sourceRow.artifact.reviewer !== record.disposition_reviewer
    ) {
      fail(`${capture.id} disposition differs from its source reviewer artifact`);
    }
    const representative = rowByCaptureId.get(record.duplicate_of?.capture_id);
    if (
      !representative ||
      representative.capture.path !== record.duplicate_of?.path ||
      representative.capture.sha256 !== record.duplicate_of?.sha256 ||
      representative.capture.sha256 !== capture.sha256
    ) {
      fail(`${capture.id} duplicate disposition has no exact independently reviewed representative`);
    }
    const caseIdentityParts = record.case_id.split("::");
    const representativeCaseParts = representative.case_id.split("::");
    if (
      caseIdentityParts[0] !== representativeCaseParts[0] ||
      caseIdentityParts[2] !== representativeCaseParts[2] ||
      caseIdentityParts[3] !== representativeCaseParts[3]
    ) {
      fail(`${capture.id} duplicate disposition crosses entry/theme/width identity`);
    }
    const adapted = validateCaptureProvenance(
      { ...base, capture_id: capture.id, capture, source_sha256: capture.source_sha256, source_paths: capture.source_paths },
      capture,
      run,
      "supplemental_capture",
    );
    if (sourceRow.disposition.duplicate_of?.supplemental_capture_id !== representative.capture.id) {
      fail(`${capture.id} duplicate representative differs from its source reviewer artifact`);
    }
    if (
      sourceRow.disposition.duplicate_of?.path !== representative.capture.path ||
      sourceRow.disposition.duplicate_of?.sha256 !== representative.capture.sha256
    ) {
      fail(`${capture.id} duplicate path/hash differs from its source reviewer artifact`);
    }
    if (adapted.sha256 !== record.duplicate_of.sha256) fail(`${capture.id} duplicate hash differs from its exact representative`);
  }
  for (const gap of indexedCoverageGaps) {
    const sourceGap = artifactCoverageGaps.get(gap.supplemental_capture_id);
    const disposition = dispositionByCaptureId.get(gap.supplemental_capture_id);
    const relatedSupplemental = rowByCaptureId.get(gap.related_reviewed_region?.supplemental_capture_id);
    const relatedBase = gap.related_reviewed_region?.capture_id
      ? rowById.get(gap.related_reviewed_region.case_id)
      : undefined;
    const related = relatedSupplemental || relatedBase;
    const relatedCaptureIdentityMatches = relatedSupplemental
      ? relatedSupplemental.capture.id === gap.related_reviewed_region?.supplemental_capture_id
      : relatedBase?.capture_id === gap.related_reviewed_region?.capture_id && gap.related_reviewed_region?.claim_scope === "state_identity_only";
    if (
      !sourceGap || !disposition || !related ||
      sourceGap.relative !== gap.reviewer_artifact_path ||
      sourceGap.gap.case_id !== gap.case_id ||
      sourceGap.gap.path !== gap.path ||
      sourceGap.gap.sha256 !== gap.sha256 ||
      sourceGap.gap.status !== gap.status ||
      sourceGap.gap.reason !== gap.reason ||
      sourceGap.gap.source_region_selector !== gap.source_region_selector ||
      sourceGap.artifact.reviewer !== gap.reviewer ||
      gap.reviewer_artifact_sha256 !== artifactReferences.find((reference) => reference.path === gap.reviewer_artifact_path)?.sha256 ||
      disposition.case_id !== gap.case_id ||
      disposition.capture.path !== gap.path ||
      disposition.capture.sha256 !== gap.sha256 ||
      disposition.duplicate_of.capture_id !== gap.duplicate_of?.supplemental_capture_id ||
      disposition.duplicate_of.path !== gap.duplicate_of?.path ||
      disposition.duplicate_of.sha256 !== gap.duplicate_of?.sha256 ||
      !relatedCaptureIdentityMatches ||
      related.case_id !== gap.related_reviewed_region.case_id ||
      related.case_id !== gap.case_id ||
      related.capture.path !== gap.related_reviewed_region.path ||
      related.capture.sha256 !== gap.related_reviewed_region.sha256
    ) {
      fail(`${gap.supplemental_capture_id} coverage gap differs from its source-bound duplicate and reviewed companion`);
    }
  }
}

function validateBatchTransitions(definition, ledger) {
  const transitions = ledger.transitions || {};
  const records = transitions.records || [];
  const inventoryRows = records.map((row) => ({
    ...row,
    proof: row.proof || (row.reviewed_evidence_gap ? { status: "not_observed", mode: row.proof_mode } : undefined),
  }));
  validateTransitionInventory(inventoryRows, definition.transition_ids || []);
  if (transitions.total !== records.length) fail(`${definition.name} transition total differs from its records`);
  const observed = records.filter((row) => row.status === "observed_narrow_proof");
  const gaps = records.filter((row) => row.status === "reviewed_evidence_gap");
  if (transitions.observed_narrow_proof_count !== observed.length || transitions.reviewed_evidence_gap_count !== gaps.length) {
    fail(`${definition.name} transition summary counts differ from its records`);
  }
  const source = readJson(TRANSITIONS_PATH, "transition inventory");
  const sourceById = new Map(source.transitions.map((row) => [row.id, row]));
  for (const row of records) {
    const current = sourceById.get(row.id);
    if (!current || current.assigned_batch !== definition.name) fail(`${row.id} is not currently assigned to ${definition.name}`);
    if (row.source !== current.source || row.proof_mode !== current.proof_mode) fail(`${row.id} transition source or proof lane is stale`);
    if (row.status === "observed_narrow_proof") {
      if (row.proof_mode !== "mounted-interaction" || current.proof?.status !== "observed" || !row.proof) fail(`${row.id} has unsupported observed-proof claims`);
      const receiptPath = resolvedInside(PHASE_DIR, row.proof.receipt_path, `${row.id} transition receipt`);
      assertDigest(readFileSync(receiptPath), row.proof.receipt_sha256, `${row.id} transition receipt`);
      const receipt = readJson(receiptPath, `${row.id} transition receipt`);
      if (receipt.status !== "complete" || receipt.run_id !== row.proof.run_id) fail(`${row.id} mounted receipt is incomplete or mismatched`);
      const events = (receipt.actions || []).map((action) => action.event);
      for (const assertion of row.proof.assertions || []) if (!events.includes(assertion)) fail(`${row.id} observed assertion ${assertion} is absent from its receipt`);
      if (row.proof.independent_reviewer) {
        nonEmpty(row.proof.independent_reviewer.identity, `${row.id} reviewer identity`);
        nonEmpty(row.proof.independent_reviewer.role, `${row.id} reviewer role`);
      }
      for (const capture of receipt.captures || []) {
        const absolute = resolvedInside(PHASE_DIR, capture.path, `${row.id} transition image`);
        assertDigest(readFileSync(absolute), capture.sha256, `${row.id} transition image`);
      }
    } else if (row.status === "reviewed_evidence_gap") {
      if (row.proof_mode !== "source-only" || current.proof?.status !== "not_observed") fail(`${row.id} source gap is presented as interaction proof`);
      const gap = row.reviewed_evidence_gap;
      nonEmpty(gap?.source_claim, `${row.id} source claim`);
      nonEmpty(gap?.consequence, `${row.id} task consequence`);
      nonEmpty(gap?.disposition, `${row.id} gap disposition`);
      nonEmpty(gap?.review_basis, `${row.id} review basis`);
    } else {
      fail(`${row.id} has an unsupported transition status`);
    }
  }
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
  const manifest = readJson(BATCHES_PATH, "batches manifest");
  const assignments = validateBatchManifest(catalog, manifest);
  const crosswalk = readJson(path.join(PHASE_DIR, "257.1-PROBE-CROSSWALK.json"), "probe crosswalk");
  const probes = validateProbeCrosswalk(catalog, crosswalk, manifest);
  const expected = catalogExpected(catalog);
  const transitions = catalogTransitions(catalog);
  return {
    status: "inventory_ready",
    catalog_revision: catalog.revision,
    catalog_sha256: sha256(readFileSync(CATALOG_PATH)),
    entry_count: expected.entryIds.length,
    applicable_state_count: expected.stateIds.length,
    applicable_visual_case_count: expected.caseIds.length,
    material_transition_count: transitions.length,
    assignment_manifest: assignments,
    probe_crosswalk: probes,
    transition_ids: transitions.map((row) => row.id),
    non_applicable_state_count: expected.nonApplicable.length,
    entry_ids: expected.entryIds,
    state_ids: expected.stateIds,
    case_ids: expected.caseIds,
    non_applicable: expected.nonApplicable,
    source_mismatches: [],
  };
}

function batch(options) {
  const catalog = readJson(CATALOG_PATH, "catalog");
  const mismatches = sourceMismatches(catalog);
  if (mismatches.length) fail(`catalog source digests are stale: ${JSON.stringify(mismatches.slice(0, 20))}`);
  const manifest = readJson(BATCHES_PATH, "batches manifest");
  const manifestResult = validateBatchManifest(catalog, manifest);
  const crosswalk = readJson(path.join(PHASE_DIR, "257.1-PROBE-CROSSWALK.json"), "probe crosswalk");
  const probeSummary = validateProbeCrosswalk(catalog, crosswalk, manifest);
  if (options.name === "pilot") {
    const loaded = loadPilot({ requireReview: options.requireReview });
    return { status: options.requireReview ? "reviewed_batch_pass" : "batch_pass", batch: "pilot", ...loaded.result, assignment_manifest: manifestResult, probe_crosswalk: probeSummary };
  }
  const definition = manifest.batches?.find((row) => row.name === options.name);
  if (!definition) fail(`unknown batch: ${options.name}`);
  const allIds = definition.case_ids || [];
  const selected = options.slice === "ordinary" ? definition.ordinary_case_ids : allIds;
  if (!Array.isArray(selected) || !selected.length) fail(`${options.name} selected case set is empty`);
  if (options.slice === "ordinary") assertExactSet(selected, definition.ordinary_case_ids || [], `${options.name} ordinary slice`);
  const ledgerPath = resolvedInside(PHASE_DIR, definition.ledger_path, `${options.name} ledger`);
  const ledger = readJson(ledgerPath, `${options.name} ledger`);
  validateBatchLedger(catalog, manifest, definition, ledger, selected, options.requireReview, { fullBatch: options.slice === "all" });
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

function validateBatchLedger(catalog, manifest, definition, ledger, selected, requireReview, { fullBatch = true } = {}) {
  if (ledger.batch !== definition.name) fail(`${definition.name} ledger identity does not match manifest`);
  if (ledger.catalog_sha256 !== sha256(readFileSync(CATALOG_PATH))) fail(`${definition.name} ledger uses a stale catalog`);
  const cases = ledger.cases || [];
  const ledgerCaseIds = cases.map((row) => row.case_id);
  if (fullBatch) {
    assertExactSet(ledgerCaseIds, definition.case_ids, `${definition.name} ledger full set`);
  } else {
    assertUnique(ledgerCaseIds, `${definition.name} ledger case IDs`);
    if (ledgerCaseIds.some((id) => !definition.case_ids.includes(id))) fail(`${definition.name} ledger contains a case outside its batch`);
    for (const id of selected) if (!ledgerCaseIds.includes(id)) fail(`${id} is missing from ${definition.name} ledger`);
  }
  if (!Array.isArray(definition.case_ids) || definition.case_ids.some((id) => !catalogExpected(catalog).caseIds.includes(id))) {
    fail(`${definition.name} contains cases outside the current catalog`);
  }
  const runById = loadBatchRuns(ledger);
  const rowsToValidate = fullBatch ? cases : cases.filter((row) => selected.includes(row.case_id));
  for (const row of rowsToValidate) {
    if (row.status !== "reviewed" && row.status !== "finding") fail(`${row.case_id} is not reviewed`);
    if (!row.review || !row.review.assessment) fail(`${row.case_id} has no assessment`);
    for (const field of ASSESSMENT_FIELDS) nonEmpty(row.review.assessment[field], `${row.case_id} ${field}`);
    const capture = row.capture;
    if (!capture) fail(`${row.case_id} has no retained capture object`);
    const run = runById.get(capture.run_id);
    if (!run) fail(`${row.case_id} references an unknown capture run`);
    const adapted = validateCaptureProvenance(row, capture, run);
    if (requireReview) {
      const normalized = captureReviewAdapter(row.review);
      validateReview(normalized, [adapted], run.record.producer);
      validateReviewerArtifact(row.review, row.case_id, adapted);
    }
  }
  validateSupplementalIndex(ledger, definition, runById, catalog, fullBatch);
  const findingIds = assertUnique((ledger.findings || []).map((finding) => finding.id), `${definition.name} finding IDs`);
  const findingSet = new Set(findingIds);
  if (fullBatch) {
    const rowById = new Map(cases.map((row) => [row.case_id, row]));
    for (const finding of ledger.findings || []) {
      validateFinding(finding);
      nonEmpty(finding.severity, `${finding.id} severity`);
      if (!Array.isArray(finding.evidence) || finding.evidence.length === 0) fail(`${finding.id} has no exact image evidence`);
      for (const item of finding.evidence) {
        if (item.capture_id) {
          const supplemental = (ledger.supplemental_evidence?.records || []).find((record) => record.capture.id === item.capture_id);
          if (supplemental) {
            if (supplemental.capture.case_id !== item.case_id || supplemental.capture.path !== item.path || supplemental.capture.sha256 !== item.sha256) {
              fail(`${finding.id} evidence references a missing or mismatched supplemental image`);
            }
          } else {
            const caseRow = item.case_id ? rowById.get(item.case_id) : undefined;
            if (!caseRow || caseRow.capture.id !== item.capture_id || caseRow.capture.path !== item.path || caseRow.capture.sha256 !== item.sha256) {
              fail(`${finding.id} evidence references a missing or mismatched exact image`);
            }
          }
        } else if (item.case_id) {
          const caseRow = rowById.get(item.case_id);
          if (!caseRow || item.path !== caseRow.capture.path || item.sha256 !== caseRow.capture.sha256) {
            fail(`${finding.id} evidence references a missing or mismatched case image`);
          }
        } else {
          const evidencePath = resolvedInside(PHASE_DIR, item.path, `${finding.id} evidence`);
          assertDigest(readFileSync(evidencePath), item.sha256, `${finding.id} evidence`);
        }
      }
    }
    for (const row of cases) {
      for (const findingId of row.finding_ids || []) if (!findingSet.has(findingId)) fail(`${row.case_id} references an unknown finding ${findingId}`);
    }
    validateBatchTransitions(definition, ledger);
  }
}

function aggregateCaptureReference(capture) {
  return {
    id: capture.id,
    path: capture.path,
    sha256: capture.sha256,
    run_id: capture.run_id,
    route: capture.route,
    scenario: capture.scenario,
    viewport_css_px: capture.viewport_css_px,
    container_css_px: capture.container_css_px,
    theme: capture.theme,
    zoom: capture.zoom,
    visual_viewport_scale: capture.visual_viewport_scale,
    fixture_identity: capture.fixture_identity,
    renderer_identity: capture.renderer_identity,
    source_sha256: capture.source_sha256,
    source_paths: capture.source_paths,
    presentation_scope: capture.presentation_scope,
    claim_limits: capture.claim_limits,
  };
}

function validateAggregateLinks(manifest) {
  if (manifest.aggregate_review_ledger?.path !== "257.1-REVIEW-LEDGER.json") {
    fail("batch manifest does not name the canonical aggregate review ledger");
  }
  nonEmpty(manifest.aggregate_review_ledger.purpose, "aggregate review ledger purpose");
  const expected = [
    { from: "257.1-BATCHES.json", to: "257.1-REVIEW-LEDGER.json", via: "Recomputed exact case and transition union with all exclusions retained.", pattern: "257[.]1-REVIEW-LEDGER[.]json" },
    { from: "257.1-REVIEW-LEDGER.json", to: "257.1-DESIGN-REVIEW.md", via: "Independent whole-job judgments cite the aggregate's immutable case and transition evidence.", pattern: "257[.]1-REVIEW-LEDGER[.]json" },
    { from: "257.1-DESIGN-REVIEW.md", to: "257.1-REMEDIATION.json", via: "Observed findings and owner feedback map to prioritized bounded proposals and accountable follow-up.", pattern: "257[.]1-REMEDIATION[.]json" },
  ];
  if (JSON.stringify(manifest.key_links) !== JSON.stringify(expected)) fail("batch manifest aggregate artifact links differ from the required three-link chain");
  for (const link of manifest.key_links) {
    const pattern = new RegExp(link.pattern);
    if (!pattern.test(link.from) && !pattern.test(link.to)) fail(`${link.from} to ${link.to} does not match its declared artifact pattern`);
  }
}

function validateAggregateReview(manifest, transitionManifest, crosswalk, ledgers) {
  validateAggregateLinks(manifest);
  const ledgerPath = resolvedInside(PHASE_DIR, manifest.aggregate_review_ledger.path, "aggregate review ledger");
  const aggregate = readJson(ledgerPath, "aggregate review ledger");
  if (aggregate.schema_version !== 1 || aggregate.artifact_kind !== "source-bound-admin-design-review-aggregate") {
    fail("aggregate review ledger schema or artifact identity is invalid");
  }
  if (aggregate.status !== "current-source-reconciled") fail("aggregate review ledger is not marked current-source-reconciled");
  if (aggregate.catalog?.path !== "257.1-CATALOG.json" || aggregate.catalog.revision !== manifest.catalog_revision || aggregate.catalog.sha256 !== manifest.catalog_sha256) {
    fail("aggregate catalog revision or digest differs from the current batch manifest");
  }
  if (JSON.stringify(aggregate.exact_expected_case_ids) !== JSON.stringify(manifest.expected_case_ids)) fail("aggregate exact expected case IDs differ from the current source inventory");
  if (JSON.stringify(aggregate.exact_expected_transition_ids) !== JSON.stringify(manifest.expected_transition_ids)) fail("aggregate exact expected transition IDs differ from the current source inventory");
  if (JSON.stringify(aggregate.source_exclusions) !== JSON.stringify(manifest.source_exclusions)) fail("aggregate source exclusions differ from the current catalog");
  if (JSON.stringify(aggregate.non_applicable_state_rows) !== JSON.stringify(manifest.state_exclusions)) fail("aggregate non-applicable source rows differ from the current catalog");
  if (JSON.stringify(aggregate.uncovered_source_rows) !== JSON.stringify(manifest.uncovered)) fail("aggregate uncovered source rows differ from the current catalog");
  if (JSON.stringify(aggregate.supplemental_expected_case_ids) !== JSON.stringify(manifest.supplemental_expected_case_ids)) fail("aggregate supplemental expected cases differ from the current source inventory");
  if (JSON.stringify(aggregate.flow_edge_inventory) !== JSON.stringify(manifest.flow_edge_inventory)) fail("aggregate flow-edge inventory differs from the current source inventory");
  if (JSON.stringify(aggregate.edge_criteria) !== JSON.stringify(crosswalk.edge_criteria) || JSON.stringify(aggregate.ui_backstops) !== JSON.stringify(crosswalk.ui_backstops)) {
    fail("aggregate edge or UI-backstop crosswalk differs from the current probe records");
  }
  const sourceReconciliation = aggregate.source_reconciliation || {};
  if (sourceReconciliation.report_path !== "257.1-SOURCE-RECONCILIATION.md" ||
      sourceReconciliation.batch_manifest_path !== "257.1-BATCHES.json" ||
      sourceReconciliation.transition_manifest_path !== "257.1-TRANSITIONS.json" ||
      sourceReconciliation.probe_crosswalk_path !== "257.1-PROBE-CROSSWALK.json") {
    fail("aggregate source reconciliation links are incomplete");
  }
  if (sourceReconciliation.batch_manifest_sha256 !== sha256(readFileSync(BATCHES_PATH)) ||
      sourceReconciliation.transition_manifest_sha256 !== sha256(readFileSync(TRANSITIONS_PATH)) ||
      sourceReconciliation.probe_crosswalk_sha256 !== sha256(readFileSync(PROBE_CROSSWALK_PATH)) ||
      JSON.stringify(sourceReconciliation.source_file_digests) !== JSON.stringify(manifest.source_file_digests)) {
    fail("aggregate source reconciliation digests are stale");
  }
  if (JSON.stringify(aggregate.downstream_artifacts) !== JSON.stringify({ design_review_path: "257.1-DESIGN-REVIEW.md", remediation_path: "257.1-REMEDIATION.json" })) {
    fail("aggregate downstream artifact links are incomplete");
  }

  const expectedCaseIds = [];
  const expectedTransitions = [];
  const expectedFindings = [];
  const expectedBatchSources = [];
  const sourceFindingIdCounts = new Map();
  let observedTransitionCount = 0;
  let sourceOnlyGapCount = 0;
  const expectedCasesByCanonicalId = new Map();
  const expectedTransitionsByCanonicalId = new Map();
  const expectedFindingsByCanonicalId = new Map();
  const catalog = readJson(CATALOG_PATH, "catalog");
  const expectedCoverageDetail = {
    by_batch: {},
    by_tier: {},
    by_presentation_scope: {},
    by_product_preview_claim: {},
    by_case_review_status: {},
    by_independent_verdict: {},
    transitions: { expected: manifest.expected_transition_ids.length, observed: 0, source_only_gaps: 0 },
  };
  for (const definition of manifest.batches) {
    const ledgerFile = resolvedInside(PHASE_DIR, definition.ledger_path, `${definition.name} ledger`);
    const ledger = ledgers.get(definition.name) || readJson(ledgerFile, `${definition.name} ledger`);
    const ledgerSha = sha256(readFileSync(ledgerFile));
    const records = ledger.cases || [];
    expectedCoverageDetail.by_batch[definition.name] = {
      cases: records.length,
      findings: (ledger.findings || []).length,
      transitions: ledger.transitions?.records?.length || 0,
      observed_transitions: ledger.transitions?.observed_narrow_proof_count || 0,
      source_only_gaps: ledger.transitions?.reviewed_evidence_gap_count || 0,
      ledger_path: definition.ledger_path,
      report_path: definition.report_path,
    };
    expectedCoverageDetail.transitions.observed += ledger.transitions?.observed_narrow_proof_count || 0;
    expectedCoverageDetail.transitions.source_only_gaps += ledger.transitions?.reviewed_evidence_gap_count || 0;
    for (const record of records) {
      const canonicalId = `${definition.name}::${record.case_id}`;
      expectedCaseIds.push(canonicalId);
      const review = record.review || {};
      const scope = record.capture?.presentation_scope || {};
      const tier = catalog.entries.find((entry) => entry.id === record.entry_id)?.tier || "unknown";
      const presentation = scope.kind || "unspecified";
      const previewClaim = scope.product_ui_preview === true ? "product-preview-declared" : scope.product_ui_preview === false ? "documentation-only-declared" : "scope-unspecified";
      expectedCoverageDetail.by_tier[tier] = (expectedCoverageDetail.by_tier[tier] || 0) + 1;
      expectedCoverageDetail.by_presentation_scope[presentation] = (expectedCoverageDetail.by_presentation_scope[presentation] || 0) + 1;
      expectedCoverageDetail.by_product_preview_claim[previewClaim] = (expectedCoverageDetail.by_product_preview_claim[previewClaim] || 0) + 1;
      expectedCoverageDetail.by_case_review_status[record.status] = (expectedCoverageDetail.by_case_review_status[record.status] || 0) + 1;
      expectedCoverageDetail.by_independent_verdict[review.verdict] = (expectedCoverageDetail.by_independent_verdict[review.verdict] || 0) + 1;
      const expectedRecord = {
        canonical_case_id: canonicalId,
        batch: definition.name,
        source_case_id: record.case_id,
        entry_id: record.entry_id,
        state: record.state,
        theme: record.theme,
        width: record.width,
        case_status: record.status,
        source_ledger_path: definition.ledger_path,
        source_ledger_sha256: ledgerSha,
        source_record_pointer: { array: "cases", key: "case_id", value: record.case_id },
        capture: aggregateCaptureReference(record.capture),
        finding_refs: (record.finding_ids || []).map((sourceId) => `${definition.name}::${sourceId}`),
        source_finding_ids: record.finding_ids || [],
        independent_review: {
          reviewer: review.independent_reviewer?.identity,
          role: review.independent_reviewer?.role,
          verdict: review.verdict,
          assessment: review.assessment,
          ownership: review.ownership,
          evidence_labels: review.evidence_labels,
          claim_limits: review.claim_limits,
          reviewer_artifact_path: review.reviewer_artifact_path,
          reviewer_artifact_sha256: review.reviewer_artifact_sha256,
          claim_scope: review.claim_scope || record.claim_scope || "case-bound; see source record",
          inspection_records: (review.inspected_captures || []).map((inspection) => ({ capture_id: inspection.capture_id, sha256: inspection.sha256, content_specific_reason: inspection.content_specific_reason, claim_scope: inspection.claim_scope })),
        },
        presentation_scope: scope,
      };
      expectedCasesByCanonicalId.set(canonicalId, expectedRecord);
    }
    const localTransitions = ledger.transitions?.records || [];
    observedTransitionCount += ledger.transitions?.observed_narrow_proof_count || 0;
    sourceOnlyGapCount += ledger.transitions?.reviewed_evidence_gap_count || 0;
    for (const record of localTransitions) {
      const canonicalId = `${definition.name}::${record.id}`;
      expectedTransitions.push(canonicalId);
      expectedTransitionsByCanonicalId.set(canonicalId, {
        canonical_transition_id: canonicalId,
        batch: definition.name,
        source_transition_id: record.id,
        source_ledger_path: definition.ledger_path,
        source_ledger_sha256: ledgerSha,
        source_record_pointer: { object: "transitions.records", key: "id", value: record.id },
        record,
      });
    }
    for (let index = 0; index < (ledger.findings || []).length; index += 1) {
      const finding = ledger.findings[index];
      sourceFindingIdCounts.set(finding.id, (sourceFindingIdCounts.get(finding.id) || 0) + 1);
      const canonicalId = `${definition.name}::${finding.id}`;
      expectedFindings.push(canonicalId);
      expectedFindingsByCanonicalId.set(canonicalId, {
        canonical_finding_id: canonicalId,
        batch: definition.name,
        source_finding_id: finding.id,
        source_ledger_path: definition.ledger_path,
        source_ledger_sha256: ledgerSha,
        source_record_pointer: { array: "findings", index, key: "id", value: finding.id },
        title: finding.title,
        source: finding.source,
        severity: finding.severity,
        reach: finding.reach,
        task_consequence: finding.task_consequence,
        disposition: finding.disposition,
        evidence: finding.evidence,
        source_record: finding,
      });
    }
    expectedBatchSources.push({
      batch: definition.name,
      ledger_path: definition.ledger_path,
      ledger_sha256: ledgerSha,
      report_path: definition.report_path,
      task_context: ledger.task,
      case_count: records.length,
      finding_count: (ledger.findings || []).length,
      transition_count: localTransitions.length,
      supplemental_review_records: (ledger.supplemental_evidence?.records || []).map((record) => ({
        capture_id: record.capture?.id,
        case_id: record.capture?.case_id,
        path: record.capture?.path,
        sha256: record.capture?.sha256,
        reviewer: record.review?.independent_reviewer?.identity || record.independent_reviewer?.identity,
        claim_scope: record.review?.claim_scope || record.claim_scope,
      })),
      supplemental_reviewer_artifacts: (ledger.supplemental_evidence?.reviewer_artifacts || []).map((artifact) => ({ path: artifact.path, sha256: artifact.sha256, reviewer: artifact.reviewer })),
    });
  }

  assertExactSet((aggregate.cases || []).map((record) => record.canonical_case_id), expectedCaseIds, "aggregate canonical case records");
  for (const record of aggregate.cases) {
    const expected = expectedCasesByCanonicalId.get(record.canonical_case_id);
    if (JSON.stringify(record) !== JSON.stringify(expected)) fail(`${record.canonical_case_id} aggregate case pointer, capture hash, or judgment differs from its immutable source record`);
  }
  assertExactSet((aggregate.transitions || []).map((record) => record.canonical_transition_id), expectedTransitions, "aggregate canonical transition records");
  for (const record of aggregate.transitions) {
    const expected = expectedTransitionsByCanonicalId.get(record.canonical_transition_id);
    if (JSON.stringify(record) !== JSON.stringify(expected)) fail(`${record.canonical_transition_id} aggregate transition differs from its immutable source record`);
  }
  assertExactSet((aggregate.findings || []).map((record) => record.canonical_finding_id), expectedFindings, "aggregate canonical finding records");
  for (const record of aggregate.findings) {
    const expected = expectedFindingsByCanonicalId.get(record.canonical_finding_id);
    if (JSON.stringify(record) !== JSON.stringify(expected)) fail(`${record.canonical_finding_id} aggregate finding differs from its immutable source record`);
  }
  assertExactSet((aggregate.batch_sources || []).map((record) => record.batch), manifest.batches.map((definition) => definition.name), "aggregate batch sources");
  for (const record of aggregate.batch_sources || []) {
    const expected = expectedBatchSources.find((item) => item.batch === record.batch);
    if (JSON.stringify(record) !== JSON.stringify(expected)) fail(`${record.batch} aggregate source context or supplemental-review pointers differ from its immutable ledger`);
  }
  const duplicateSourceIds = [...sourceFindingIdCounts.entries()].filter(([, count]) => count > 1).map(([source_finding_id, batch_count]) => ({ source_finding_id, batch_count }));
  if (aggregate.coverage?.current_catalog_entries !== manifest.expected_entry_ids.length || aggregate.coverage?.applicable_visual_cases !== expectedCaseIds.length || aggregate.coverage?.material_transitions !== expectedTransitions.length ||
      aggregate.coverage?.source_exclusions !== manifest.source_exclusions.length || aggregate.coverage?.non_applicable_state_rows !== manifest.state_exclusions.length ||
      aggregate.coverage?.edge_criteria !== crosswalk.edge_criteria.length || aggregate.coverage?.ui_backstops !== crosswalk.ui_backstops.length ||
      aggregate.coverage?.source_finding_ids !== sourceFindingIdCounts.size || aggregate.coverage?.canonical_finding_records !== expectedFindings.length || JSON.stringify(aggregate.coverage?.duplicate_source_finding_ids_require_batch_qualification) !== JSON.stringify(duplicateSourceIds) ||
      JSON.stringify(aggregate.coverage?.detail) !== JSON.stringify(expectedCoverageDetail) ||
      aggregate.coverage?.detail?.transitions?.observed !== observedTransitionCount || aggregate.coverage?.detail?.transitions?.source_only_gaps !== sourceOnlyGapCount ||
      observedTransitionCount + sourceOnlyGapCount !== expectedTransitions.length) {
    fail("aggregate coverage totals do not match the exact source-bound rows");
  }
  return { status: "aggregate_pass", case_count: expectedCaseIds.length, transition_count: expectedTransitions.length, finding_count: expectedFindings.length, observed_transition_count: observedTransitionCount, source_only_gap_count: sourceOnlyGapCount };
}

function captureBindingKey(id, capturePath, captureHash) {
  return JSON.stringify([id, capturePath, captureHash]);
}

function assertSynthesisCapturesBoundToCurrentEvidence(captureRows, currentCaptureBindings) {
  for (const { id, path: capturePath, sha256: captureHash } of captureRows) {
    if (!currentCaptureBindings.has(captureBindingKey(id, capturePath, captureHash))) {
      fail(`independent inspected capture ${id} is not bound to a current batch, supplemental, or transition capture`);
    }
  }
}

function addValidatedCaptureBindings(bindings, capture, caseId = null) {
  if (!capture || typeof capture.path !== "string" || typeof capture.sha256 !== "string") return;
  for (const id of new Set([capture.id, capture.case_id, caseId].filter((value) => typeof value === "string" && value.length > 0))) {
    bindings.add(captureBindingKey(id, capture.path, capture.sha256));
  }
}

function currentValidatedCaptureBindings(manifest, ledgers) {
  const bindings = new Set();
  for (const definition of manifest.batches) {
    const ledger = ledgers.get(definition.name);
    if (!ledger) fail(`${definition.name} validated ledger is missing for independent synthesis`);
    for (const row of ledger.cases || []) addValidatedCaptureBindings(bindings, row.capture, row.case_id);
    for (const row of ledger.supplemental_evidence?.records || []) {
      addValidatedCaptureBindings(bindings, row.capture, row.case_id);
    }
    for (const transition of ledger.transitions?.records || []) {
      if (transition.status !== "observed_narrow_proof" || !transition.proof?.receipt_path) continue;
      const receiptPath = resolvedInside(PHASE_DIR, transition.proof.receipt_path, `${transition.id} synthesis transition receipt`);
      assertDigest(readFileSync(receiptPath), transition.proof.receipt_sha256, `${transition.id} synthesis transition receipt`);
      const receipt = readJson(receiptPath, `${transition.id} synthesis transition receipt`);
      if (receipt.status !== "complete" || receipt.run_id !== transition.proof.run_id || !Array.isArray(receipt.captures)) {
        fail(`${transition.id} synthesis transition receipt is incomplete or mismatched`);
      }
      for (const capture of receipt.captures) {
        const capturePath = resolvedInside(PHASE_DIR, capture.path, `${transition.id} synthesis transition image`);
        assertDigest(readFileSync(capturePath), capture.sha256, `${transition.id} synthesis transition image`);
        addValidatedCaptureBindings(bindings, capture);
      }
    }
  }
  return bindings;
}

function validateIndependentSynthesis(manifest, ledgers) {
  const reportPath = resolvedInside(PHASE_DIR, "257.1-DESIGN-REVIEW.md", "independent synthesis report");
  const report = readFileSync(reportPath, "utf8");
  for (const required of [
    "independent synthesis reviewer (Codex)",
    "Operator/adopter comprehension remains unmeasured and nonblocking",
    "No broad interaction claim follows from the 82-row inventory.",
    "1,130 static registry/contract cases",
    "should have been treated as explicit source-backed specimen gaps",
  ]) {
    if (!report.includes(required)) fail(`independent synthesis report omits required claim limit or review lesson: ${required}`);
  }
  const expectedJobs = [
    "flow.customer-subscription-investigation", "flow.invoice-investigation", "flow.payment-investigation",
    "flow.recovery-campaign-investigation", "flow.event-investigation", "flow.webhook-recovery",
    "flow.connected-account-investigation", "flow.coupon-review", "flow.promotion-code-review",
    "flow.activity-development-review", "flow.development-tool-inspection", "primitive.button",
    "primitive.empty-state", "pattern.group.table-empty-loading-error-pagination",
  ];
  for (const job of expectedJobs) if (!report.includes(job)) fail(`independent synthesis report omits job or materially distinct family ${job}`);
  const captureRows = [...report.matchAll(/^\| `([^`]+)` \| `([^`]+)` \| `([a-f0-9]{64})` \|$/gm)];
  if (captureRows.length !== 35) fail(`independent synthesis report must retain 35 directly inspected image identities; found ${captureRows.length}`);
  const identities = new Set();
  const inspectedCaptures = [];
  for (const [, id, candidate, expectedHash] of captureRows) {
    if (identities.has(id)) fail(`independent synthesis repeats direct image identity ${id}`);
    identities.add(id);
    const file = resolvedInside(PHASE_DIR, candidate, `independent inspected capture ${id}`);
    if (sha256(readFileSync(file)) !== expectedHash) fail(`independent inspected capture ${id} has a stale SHA-256`);
    inspectedCaptures.push({ id, path: candidate, sha256: expectedHash });
  }
  assertSynthesisCapturesBoundToCurrentEvidence(inspectedCaptures, currentValidatedCaptureBindings(manifest, ledgers));
  return { status: "independent_synthesis_pass", directly_inspected_images: captureRows.length, jobs_and_families: expectedJobs.length };
}

function validateRemediation(remediation, aggregate) {
  if (remediation.schema_version !== 1 || remediation.artifact_kind !== "source-qualified-admin-remediation-proposals" || remediation.status !== "proposal-only-not-activated") {
    fail("remediation ledger schema, identity, or non-activation status is invalid");
  }
  const aggregatePath = resolvedInside(PHASE_DIR, "257.1-REVIEW-LEDGER.json", "remediation source aggregate");
  if (remediation.source_aggregate_path !== "257.1-REVIEW-LEDGER.json" || remediation.source_aggregate_sha256 !== sha256(readFileSync(aggregatePath))) {
    fail("remediation source aggregate pointer or digest is stale");
  }
  if (remediation.design_review_path !== "257.1-DESIGN-REVIEW.md" || !/Do not activate Phase 257\.2 or Phase 258/.test(remediation.phase_boundary || "")) {
    fail("remediation does not preserve the design-review link and phase boundary");
  }
  nonEmpty(remediation.recommendation, "remediation recommendation");

  const groupRows = remediation.priority_groups || [];
  const groupsById = new Map(groupRows.map((group) => [group.id, group]));
  assertExactSet([...groupsById.keys()], [
    "money-action-truth-context", "shared-collection-controls-identity-empty", "recovery-queue-outcome-truth",
    "activity-actor-return-context", "integration-failure-reachability", "customer-job-coherence",
    "storybook-specimen-and-contract-gaps", "billing-detail-evidence-and-legibility",
  ], "remediation priority groups");
  assertUnique(groupRows.map((group) => group.rank), "remediation priority ranks");
  for (const group of groupRows) {
    nonEmpty(group.title, `${group.id} title`);
    nonEmpty(group.task_consequence, `${group.id} task consequence`);
    nonEmpty(group.accountable_role, `${group.id} accountable role`);
    nonEmpty(group.target, `${group.id} target`);
  }

  const expectedFindings = aggregate.findings || [];
  const remediationFindings = remediation.findings || [];
  assertExactSet(remediationFindings.map((finding) => finding.canonical_finding_id), expectedFindings.map((finding) => finding.canonical_finding_id), "source-qualified remediation finding union");
  const aggregateCases = new Map((aggregate.cases || []).map((record) => [record.canonical_case_id, record]));
  const catalog = readJson(CATALOG_PATH, "catalog");
  const catalogById = new Map(catalog.entries.map((entry) => [entry.id, entry]));
  const flows = new Set(catalog.entries.filter((entry) => entry.tier === "Flow").map((entry) => entry.id));
  for (const finding of remediationFindings) {
    const original = expectedFindings.find((record) => record.canonical_finding_id === finding.canonical_finding_id);
    if (!original) fail(`${finding.canonical_finding_id} has no aggregate finding source`);
    for (const [actual, expected, label] of [
      [finding.batch, original.batch, "batch"],
      [finding.source_finding_id, original.source_finding_id, "source finding ID"],
      [finding.source_ledger_path, original.source_ledger_path, "source ledger path"],
      [finding.source_ledger_sha256, original.source_ledger_sha256, "source ledger digest"],
      [finding.title, original.title, "title"],
      [finding.source, original.source, "source"],
      [finding.severity, original.severity, "severity"],
      [JSON.stringify(finding.reach), JSON.stringify(original.reach), "reach"],
      [finding.task_consequence, original.task_consequence, "task consequence"],
      [JSON.stringify(finding.exact_evidence), JSON.stringify(original.evidence), "exact image evidence"],
      [finding.source_disposition, original.disposition, "source disposition"],
      [finding.source_status, original.source_record?.status || "open", "source status"],
      [JSON.stringify(finding.source_record), JSON.stringify(original.source_record), "complete source finding record"],
    ]) if (actual !== expected) fail(`${finding.canonical_finding_id} remediation ${label} differs from the immutable aggregate source`);
    nonEmpty(finding.source_record_pointer?.value, `${finding.canonical_finding_id} source pointer`);
    nonEmpty(finding.source_record_pointer?.key, `${finding.canonical_finding_id} source pointer key`);
    const group = groupsById.get(finding.followup_group_id);
    if (!group) fail(`${finding.canonical_finding_id} has no accountable follow-up group`);
    if (finding.followup_rank !== group.rank || finding.followup_accountable_role !== group.accountable_role || finding.followup_target !== group.target) {
      fail(`${finding.canonical_finding_id} follow-up rank, owner, or target differs from its reviewed group`);
    }
    if (![
      "preserved-source-bound-limit", "evidence-gap-open", "product-or-review-finding-open",
    ].includes(finding.followup_status)) fail(`${finding.canonical_finding_id} has an invalid follow-up status`);
    nonEmpty(finding.disposition, `${finding.canonical_finding_id} disposition`);
    for (const caseId of finding.affected_case_ids || []) if (!aggregateCases.has(caseId)) fail(`${finding.canonical_finding_id} points to unknown affected case ${caseId}`);
    for (const entryId of finding.affected_catalog_entries || []) if (!catalogById.has(entryId)) fail(`${finding.canonical_finding_id} points to unknown catalog entry ${entryId}`);
    for (const jobId of finding.affected_jobs || []) if (!flows.has(jobId)) fail(`${finding.canonical_finding_id} points to unknown current job ${jobId}`);
  }

  const observationIds = Array.from({ length: 16 }, (_, index) => `F${String(index + 1).padStart(2, "0")}`);
  const observations = remediation.owner_feedback || [];
  assertExactSet(observations.map((observation) => observation.ref), observationIds, "owner feedback observations");
  const ownerDirectory = path.join(ROOT, ".planning/todos/evidence/2026-11-11-admin-collection-feedback");
  const ownerIndexPath = resolvedInside(ROOT, ".planning/todos/evidence/2026-11-11-admin-collection-feedback/INDEX.json", "owner screenshot index");
  if (remediation.owner_feedback_source_index !== ".planning/todos/evidence/2026-11-11-admin-collection-feedback/INDEX.json") fail("remediation owner feedback source index is missing");
  const ownerIndex = readJson(ownerIndexPath, "owner screenshot index");
  for (const observation of observations) {
    if (observation.status !== "open-for-257.2-disposition-and-source-bound-follow-up" || observation.comprehension_status !== "unmeasured; waived manual gate remains nonblocking") {
      fail(`${observation.ref} owner feedback status or comprehension limit is incorrect`);
    }
    nonEmpty(observation.owner_observation, `${observation.ref} owner observation`);
    nonEmpty(observation.proposed_remediation, `${observation.ref} proposed remediation`);
    if (observation.source_feedback_note !== ".planning/notes/2026-11-11-admin-ui-owner-feedback.md") fail(`${observation.ref} does not cite the owner feedback note`);
    const group = groupsById.get(observation.proposed_followup_group_id);
    if (!group || observation.proposed_followup_rank !== group.rank) fail(`${observation.ref} has no ranked accountable follow-up group`);
    if (!Array.isArray(observation.catalog_entries) || observation.catalog_entries.length === 0) fail(`${observation.ref} is not mapped to a current catalog entry`);
    for (const entryId of observation.catalog_entries) if (!catalogById.has(entryId)) fail(`${observation.ref} points to unknown catalog entry ${entryId}`);
    if (!Array.isArray(observation.jobs) || observation.jobs.length === 0) fail(`${observation.ref} is not mapped to a current Admin job`);
    for (const jobId of observation.jobs) if (!flows.has(jobId)) fail(`${observation.ref} points to unknown current job ${jobId}`);
    if (!Array.isArray(observation.shared_source_owners) || observation.shared_source_owners.length === 0) fail(`${observation.ref} has no source owner`);
    for (const source of observation.shared_source_owners) resolveRepoSourceFile(source, `${observation.ref} source owner`);
    for (const image of observation.owner_image_refs || []) {
      const source = ownerIndex.images.find((row) => row.file === image.file);
      if (!source || JSON.stringify(image) !== JSON.stringify({ file: source.file, sha256: source.sha256, image_pixels: source.image_pixels, theme_observed: source.theme_observed, css_viewport: source.css_viewport, browser_zoom: source.browser_zoom, provenance: source.source })) {
        fail(`${observation.ref} owner screenshot reference differs from its original index`);
      }
      const file = resolvedInside(ownerDirectory, image.file, `${observation.ref} owner screenshot`);
      if (sha256(readFileSync(file)) !== image.sha256) fail(`${observation.ref} owner screenshot hash differs from the original`);
    }
    if (["F01", "F16"].includes(observation.ref) && !/not establish|not established|unknown/i.test(observation.proposed_remediation)) fail(`${observation.ref} overstates owner screenshot evidence`);
    if (observation.ref === "F04" && !/Invoices/.test(observation.proposed_remediation)) fail("F04 delegated naming recommendation is missing");
    if (observation.ref === "F14" && !/without a small copy icon/.test(observation.proposed_remediation)) fail("F14 owner copy interaction is missing");
  }

  const primary = remediation.primary_257_2_batch;
  if (primary?.proposal_id !== "money-action-truth-context" || primary.status !== "proposed-not-activated") fail("bounded Phase 257.2 primary batch is missing or activated");
  const primaryCases = (aggregate.cases || []).filter((record) =>
    ["screen.invoice.detail", "screen.payment.detail", "screen.subscription.detail"].includes(record.entry_id) &&
    /^(review_|awaiting_step_up|dispatching|result_|void|refund|confirmed|pending|failed|unconfirmed|uncertain)/i.test(record.state));
  assertExactSet(primary.source_case_ids || [], primaryCases.map((record) => record.canonical_case_id), "primary Phase 257.2 source cases");
  assertExactSet(primary.distinct_states || [], [...new Set(primaryCases.map((record) => record.state))], "primary Phase 257.2 states");
  const expectedBindings = [...new Map(primaryCases.map((record) => {
    const capture = record.capture;
    const binding = { entry_id: record.entry_id, state: record.state, route: capture.route, scenario: capture.scenario, theme: capture.theme, viewport_css_px: capture.viewport_css_px, container_css_px: capture.container_css_px, zoom: capture.zoom };
    return [JSON.stringify(binding), binding];
  })).values()].sort((a, b) => JSON.stringify(a).localeCompare(JSON.stringify(b)));
  if (JSON.stringify(primary.route_scenario_state_bindings) !== JSON.stringify(expectedBindings)) fail("primary Phase 257.2 route/scenario/state and capture dimensions differ from the selected aggregate cases");
  const requiredSourceFiles = [
    "accrue_admin/lib/accrue_admin/live/invoice_live.ex", "accrue_admin/lib/accrue_admin/live/charge_live.ex",
    "accrue_admin/lib/accrue_admin/live/subscription_live.ex", "accrue_admin/lib/accrue_admin/components/overlay.ex",
    "accrue_admin/lib/accrue_admin/components/step_up_auth_modal.ex", "accrue_admin/lib/accrue_admin/copy.ex",
    "accrue_admin/assets/css/theme.css", "accrue_admin/assets/css/app.css",
  ];
  assertExactSet(primary.production_source_owners || [], requiredSourceFiles, "primary Phase 257.2 production source owners");
  for (const file of [...primary.production_source_owners, ...(primary.story_sources || []), ...(primary.focused_existing_test_owners || [])]) resolveRepoSourceFile(file, "primary Phase 257.2 source, story, or focused test");
  for (const required of ["A pending result is not confirmed", "dismiss/back does not dispatch", "authorization", "scoped activity evidence"]) {
    if (!(primary.preserve || []).some((item) => item.includes(required))) fail(`primary Phase 257.2 proposal omits preserved behavior: ${required}`);
  }
  nonEmpty(primary.independent_rendered_acceptance, "primary Phase 257.2 independent rendered acceptance");
  const confirmedPending = primary.inspected_payment_result_evidence || [];
  if (confirmedPending.length !== 2 || confirmedPending[0].sha256 !== confirmedPending[1].sha256 || confirmedPending[0].path === confirmedPending[1].path) {
    fail("primary Phase 257.2 proposal must retain the distinct confirmed/pending identities and their byte-identical evidence");
  }
  for (const image of confirmedPending) {
    const file = resolvedInside(PHASE_DIR, image.path, "primary payment outcome image");
    if (sha256(readFileSync(file)) !== image.sha256) fail(`${image.case_id} primary proposal image hash is stale`);
  }
  const remaining = remediation.remaining_ranked_followups || [];
  assertExactSet(remaining.map((proposal) => proposal.proposal_id), groupRows.filter((group) => group.id !== primary.proposal_id).map((group) => group.id), "remaining ranked follow-up proposals");
  for (const proposal of remaining) {
    const group = groupsById.get(proposal.proposal_id);
    if (proposal.rank !== group.rank || proposal.status !== "open-and-accountable; no phase slot assigned") fail(`${proposal.proposal_id} follow-up ranking or phase-slot status is invalid`);
  }
  return { status: "remediation_pass", finding_count: remediationFindings.length, owner_observation_count: observations.length, primary_case_count: primaryCases.length, remaining_group_count: remaining.length };
}

function complete(options) {
  const catalog = readJson(CATALOG_PATH, "catalog");
  const mismatches = sourceMismatches(catalog);
  if (mismatches.length) fail(`catalog source digests are stale: ${JSON.stringify(mismatches.slice(0, 20))}`);
  const manifest = readJson(BATCHES_PATH, "batches manifest");
  const assignmentSummary = validateBatchManifest(catalog, manifest);
  const crosswalk = readJson(PROBE_CROSSWALK_PATH, "probe crosswalk");
  validateProbeCrosswalk(catalog, crosswalk, manifest);
  const transitions = readJson(TRANSITIONS_PATH, "transitions manifest");
  const ledgerResults = [];
  const ledgers = new Map();
  for (const definition of manifest.batches) {
    const file = resolvedInside(PHASE_DIR, definition.ledger_path, `${definition.name} ledger`);
    const ledger = readJson(file, `${definition.name} ledger`);
    validateBatchLedger(catalog, manifest, definition, ledger, definition.case_ids, true);
    ledgers.set(definition.name, ledger);
    ledgerResults.push({ batch: definition.name, reviewed: exactReviewedCases(ledger) });
  }
  const transitionIds = validateTransitionInventory(transitions.transitions, manifest.expected_transition_ids);
  const aggregateSummary = validateAggregateReview(manifest, transitions, crosswalk, ledgers);
  const synthesisSummary = validateIndependentSynthesis(manifest, ledgers);
  if (options.stage === "assessments") {
    return { status: "assessments_complete", assignments: assignmentSummary, batches: ledgerResults, transition_count: transitionIds.length, aggregate: aggregateSummary, independent_synthesis: synthesisSummary, remediation_required: true };
  }
  const remediationPath = path.join(PHASE_DIR, "257.1-REMEDIATION.json");
  if (!existsSync(remediationPath)) fail("final completion requires 257.1-REMEDIATION.json");
  const remediation = readJson(remediationPath, "remediation ledger");
  const remediationSummary = validateRemediation(remediation, readJson(resolvedInside(PHASE_DIR, manifest.aggregate_review_ledger.path, "aggregate review ledger"), "aggregate review ledger"));
  return { status: "complete", assignments: assignmentSummary, batches: ledgerResults, transition_count: transitionIds.length, aggregate: aggregateSummary, independent_synthesis: synthesisSummary, remediation: remediationSummary };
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
  const phaseTemporary = await mkdtemp(path.join(PHASE_DIR, ".review-self-test-"));
  let pngValidationNegativeControls = 0;
  try {
    const catalog = readJson(CATALOG_PATH, "catalog");
    const manifest = readJson(BATCHES_PATH, "batches manifest");
    const crosswalk = readJson(path.join(PHASE_DIR, "257.1-PROBE-CROSSWALK.json"), "probe crosswalk");
    const outside = path.join(temporary, "outside.png");
    const pngBytes = makeTestPng();
    await writeFile(outside, pngBytes);
    assert.equal(phaseCatalogExportAllowed("../.planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-CATALOG.json", path.resolve("accrue_admin")), true);
    assert.equal(phaseCatalogExportAllowed("../.planning/elsewhere.json", path.resolve("accrue_admin")), false);
    assert.deepEqual(validateBatchManifest(catalog, manifest), { batch_count: 10, entry_count: 83, case_count: 2970, transition_count: manifest.expected_transition_ids.length });
    assert.deepEqual(validateProbeCrosswalk(catalog, crosswalk, manifest), { edge_criteria: 8, ui_pairs: 22 });
    assert.throws(() => validateBatchAssignments({ batches: [] }, ["case-a"]), /batch definitions are empty/);
    assert.throws(() => validateBatchAssignments({ batches: [{ name: "empty", case_ids: [] }] }, []), /expected case inventory is empty/);
    assert.throws(() => assertUnique(["case-a", "case-a"], "fixture"), /duplicate IDs/);
    assert.throws(() => assertExactSet(["screen-x::empty"], ["screen-x::failure"], "same-count semantic substitution"), /differs/);
    assert.deepEqual(validateTransitionInventory([], []), []);
    assert.throws(() => validateTransitionInventory([{ id: "unassigned-transition" }], []), /unexpected material transitions/);
    assert.throws(() => assertDigest(Buffer.from("altered image"), sha256(pngBytes), "fixture image"), /SHA-256 mismatch/);
    assert.throws(() => assertDigest(Buffer.from("e\u0301"), sha256(Buffer.from("\u00e9")), "Unicode bytes"), /SHA-256 mismatch/);
    assert.throws(() => resolvedInside(temporary, "../outside.png", "fixture"), /escapes/);
    const symlinkRoot = path.join(temporary, "contained-root");
    await mkdir(symlinkRoot);
    await symlink(temporary, path.join(symlinkRoot, "outside-link"));
    assert.throws(() => resolvedInside(symlinkRoot, "outside-link/outside.png", "fixture"), /symlink outside/);
    assert.deepEqual(pngInfo(pngBytes, "fixture"), { width: 1, height: 1 });
    assert.equal(sha256(pngBytes).length, 64);
    const validCapture = {
      id: "fixture-case", path: "outside.png", run_id: "run-fixture", sha256: sha256(pngBytes),
      viewport_css_px: 320, container_css_px: 300, zoom: 1, theme: "light",
      image_width: 1, image_height: 1, visual_viewport_scale: 1,
      route: "/fixture", scenario: "fixture/default", raw_domain_text: "Riverside Dental 顧客🧾",
      profile: { name: "accrue" }, settled: { fonts: true, images: true, layout: true },
    };
    validateCapture(validCapture, "run-fixture", temporary);
    const malformedHeader = Buffer.from(pngBytes);
    malformedHeader.writeUInt32BE(12, 8);
    const invalidCrc = Buffer.from(pngBytes);
    invalidCrc[invalidCrc.length - 1] ^= 1;
    const malformedPngs = [
      ["truncated", pngBytes.subarray(0, pngBytes.length - 5)],
      ["malformed-ihdr", malformedHeader],
      ["empty-idat", makeTestPng({ idatPayload: Buffer.alloc(0) })],
      ["invalid-idat", makeTestPng({ idatPayload: Buffer.from("not a zlib stream") })],
      ["zero-width", makeTestPng({ width: 0 })],
      ["zero-height", makeTestPng({ height: 0 })],
      ["invalid-crc", invalidCrc],
    ];
    for (const [name, invalidBytes] of malformedPngs) {
      assert.throws(() => pngInfo(invalidBytes, name), /PNG/);
      const invalidPath = `${name}.png`;
      await writeFile(path.join(temporary, invalidPath), invalidBytes, { flag: "wx" });
      assert.throws(() => validateCapture({
        ...validCapture,
        path: invalidPath,
        sha256: sha256(invalidBytes),
      }, "run-fixture", temporary), /PNG/);
      pngValidationNegativeControls += 1;
    }
    const componentEntry = catalog.entries.find((item) => item.id === "primitive.input");
    const componentSandboxCapture = {
      ...validCapture,
      route: "http://127.0.0.1:4000/billing/dev/storybook/components/component_registry",
      id: "primitive.input::default::light::viewport-1280",
      case_id: "primitive.input::default::light::viewport-1280",
      theme: "light",
      viewport_css_px: 1280,
      profile: {
        name: "storybook-accrue-admin-sandbox",
        product_profile: "not-present",
        host_context: {
          kind: "phoenix-storybook-component-sandbox",
          data_admin_profile_marker: null,
          class_tokens: ["accrue-admin", "psb-sandbox"],
          document_class_tokens: ["psb"],
          color_scheme: "light",
          tokens: {
            base: "#F3EEDF", elevated: "#FBF8F0", primary: "#17392D", muted: "#5B6A60", accent: "#17392D",
            font_sans: '"Public Sans", sans-serif', font_display: '"Besley", serif', font_mono: '"IBM Plex Mono", monospace',
          },
          registry_row: { family: "input", font_family: '"Public Sans", sans-serif', color: "rgb(23, 57, 45)", background_color: "rgb(251, 248, 240)", border_color: "rgb(216, 208, 188)" },
          state_marker: { state: "default", text: "default", font_family: '"Public Sans", sans-serif', color: "rgb(23, 57, 45)", background_color: "rgba(0, 0, 0, 0)", border_color: "rgb(23, 57, 45)" },
          rendered_control_count: 0,
          specimen_scope: "Aggregate registry row only; referenced component variations are not rendered in this page.",
          source_bindings: COMPONENT_SANDBOX_PROFILE_SOURCES.map((relative) => ({
            path: relative,
            sha256: sha256(readFileSync(resolveRepoSourceFile(relative, "fixture profile source"))),
          })),
          claim_limit: "This static specimen has no data-admin-profile marker, full AppShell or mounted saved-preference behavior.",
        },
      },
      presentation_scope: {
        kind: "storybook-component-preview",
        product_ui_preview: false,
        profile: "storybook-accrue-admin-sandbox",
        claim_limit: "Static registry row only.",
      },
      capture_region: {
        kind: "source-bound-index-card-row",
        selector: '[data-storybook-family="input"]',
        marker_selector: '[data-storybook-family="input"] [data-storybook-state="default"]',
        scroll_method: "Element.scrollIntoView({ block: center, inline: nearest, behavior: instant })",
        bounds_css_px: { x: 100, y: 200, width: 300, height: 180 },
        capture_bounds_css_px: { x: 100, y: 200, width: 300, height: 180 },
        selected_marker_bounds_css_px: { x: 120, y: 280, width: 50, height: 20 },
        viewport_bounds_css_px: { width: 1280, height: 900 },
        row_entirely_within_viewport: true,
        capture_scope: "Complete registry index-card row; referenced component variations are not rendered in this page.",
        selected_marker_text: "default",
        selected_marker_visible_and_unobscured: true,
      },
    };
    validateCapture(componentSandboxCapture, "run-fixture", temporary);
    validateComponentRegistryCompatibilityCapture(componentSandboxCapture, componentEntry);
    assert.throws(
      () => validateComponentRegistryCompatibilityCapture({ ...componentSandboxCapture, route: "/billing/customers" }, componentEntry),
      /does not use the source-confirmed component-registry route/
    );
    assert.throws(
      () => validateComponentRegistryCompatibilityCapture({
        ...componentSandboxCapture,
        capture_region: { ...componentSandboxCapture.capture_region, selected_marker_visible_and_unobscured: false },
      }, componentEntry),
      /does not show its exact selected state in a visible, source-bound index-card row capture/
    );
    assert.throws(
      () => validateComponentRegistryCompatibilityCapture(componentSandboxCapture, catalog.entries.find((item) => item.id === "screen.customer.collection")),
      /outside its source-linked registry specimen/
    );
    assert.throws(
      () => validateComponentRegistryCompatibilityCapture({
        ...componentSandboxCapture,
        profile: { ...componentSandboxCapture.profile, host_context: { ...componentSandboxCapture.profile.host_context, rendered_control_count: 1 } },
      }, componentEntry),
      /incorrectly claims the aggregate registry row renders/
    );
    assert.throws(
      () => validateComponentRegistryCompatibilityCapture({
        ...componentSandboxCapture,
        profile: { ...componentSandboxCapture.profile, host_context: { ...componentSandboxCapture.profile.host_context, tokens: { ...componentSandboxCapture.profile.host_context.tokens, font_sans: '"Geist", sans-serif' } } },
      }, componentEntry),
      /typography differs from the source-defined Accrue brand roles/
    );
    assert.throws(
      () => validateComponentRegistryCompatibilityCapture({
        ...componentSandboxCapture,
        profile: { ...componentSandboxCapture.profile, host_context: { ...componentSandboxCapture.profile.host_context, registry_row: { ...componentSandboxCapture.profile.host_context.registry_row, background_color: "rgb(255, 255, 255)" } } },
      }, componentEntry),
      /settled Storybook component-registry row_background differs from its light Accrue role/
    );
    const validNativeAreaCapture = {
      ...validCapture,
      id: "area.activity-development::catalog::light::viewport-1280",
      route: "http://127.0.0.1:4000/billing/dev/storybook/areas/activity_development",
      profile: { name: "storybook-native-shell", product_profile: "not-present" },
      presentation_scope: { kind: "storybook-area-documentation", product_ui_preview: false },
    };
    validateCapture(validNativeAreaCapture, "run-fixture", temporary);
    assert.throws(
      () => validateCapture({ ...validNativeAreaCapture, id: "screen.customer.collection::default::light::viewport-1280", route: "/billing/customers" }, "run-fixture", temporary),
      /does not record the explicit Accrue profile/
    );
    assert.throws(
      () => validateCapture({ ...validNativeAreaCapture, route: "/billing/dev/storybook/areas/activity-development" }, "run-fixture", temporary),
      /exact source-confirmed native Storybook route/
    );
    const patternContractEntry = catalog.entries.find((item) => item.id === "pattern.group.toolbar-search-filter-sort");
    const patternContractState = "selected-filter-active";
    const patternContractCapture = {
      ...validCapture,
      id: `pattern.group.toolbar-search-filter-sort::${patternContractState}::light::viewport-320`,
      case_id: `pattern.group.toolbar-search-filter-sort::${patternContractState}::light::viewport-320`,
      route: `http://127.0.0.1:4000${PATTERN_CONTRACT_ROUTE}`,
      viewport_css_px: 320,
      container_css_px: 288,
      image_width: 1,
      image_height: 1,
      profile: {
        name: "storybook-pattern-contract-documentation",
        product_profile: "not-present",
        host_context: {
          kind: "phoenix-storybook-pattern-contract-index",
          data_admin_profile_marker: null,
          route: PATTERN_CONTRACT_ROUTE,
          story_ref: PATTERN_CONTRACT_STORY,
          group_slug: "toolbar-search-filter-sort",
          state_marker: {
            state: patternContractState, text: patternContractState,
            background_color: "rgba(0, 0, 0, 0)", color: "rgb(23, 57, 45)",
            border_color: "rgb(23, 57, 45)", font_family: '"Public Sans", sans-serif',
          },
          group_style: {
            class_name: "ax-card ax-stack-md", background_color: "rgb(251, 248, 240)",
            color: "rgb(23, 57, 45)", border_color: "rgb(216, 208, 188)", font_family: '"Public Sans", sans-serif',
          },
          heading_style: { text: "toolbar/search/filter/sort", font_family: '"Public Sans", sans-serif', color: "rgb(23, 57, 45)" },
          color_scheme: "normal",
          document_class_tokens: [],
          rendered_control_count: 0,
          specimen_scope: "Static component-group contract card; no component controls, selected state, outcome, or interaction are rendered on this page.",
          source_bindings: PATTERN_CONTRACT_STYLE_SOURCES.map((relative) => ({
            path: relative,
            sha256: sha256(readFileSync(resolveRepoSourceFile(relative, "pattern documentation fixture source"))),
          })),
          claim_limit: "Phoenix Storybook documentation only; these pixels do not preview the Accrue product.",
        },
      },
      presentation_scope: {
        kind: "storybook-pattern-contract-documentation",
        product_ui_preview: false,
        profile: "storybook-pattern-contract-documentation",
        claim_limit: "Static contract documentation only.",
      },
      capture_region: {
        kind: "source-bound-pattern-contract-card",
        selector: '[data-component-group="toolbar-search-filter-sort"]',
        state_taxonomy_selector: '[data-component-group="toolbar-search-filter-sort"] [data-group-state="selected-filter-active"]',
        scroll_method: "Element.scrollIntoView({ block: center, inline: nearest, behavior: instant })",
        bounds_css_px: { x: 0, y: 0, width: 1, height: 1 },
        state_taxonomy_bounds_css_px: { x: 0, y: 0, width: 1, height: 1 },
        heading_bounds_css_px: { x: 0, y: 0, width: 1, height: 1 },
        viewport_bounds_css_px: { width: 320, height: 900 },
        host_container_css_px: 288,
        full_card_image: true,
        state_taxonomy_text: patternContractState,
        state_taxonomy_visible_in_saved_image: true,
        saved_image_bounds_px: { width: 1, height: 1 },
        viewport_visibility: {
          heading_fully_visible_and_unobscured: true,
          state_taxonomy_fully_visible_and_unobscured: true,
          fixed_overlay_limit: "Unit fixture only; production visibility is measured in the capture receipt.",
        },
        capture_scope: "Complete static group-contract card; the requested state is a listed contract token, not an active control, rendered outcome, or observed behavior.",
      },
    };
    validateCapture(patternContractCapture, "run-fixture", temporary);
    validatePatternContractDocumentationCapture(patternContractCapture, patternContractEntry);
    assert.throws(
      () => validateCapture({ ...patternContractCapture, route: "/billing/dev/storybook/groups/subscriptions_collection" }, "run-fixture", temporary),
      /exact source-confirmed pattern documentation route/
    );
    assert.throws(
      () => validatePatternContractDocumentationCapture(patternContractCapture, catalog.entries.find((item) => item.id === "screen.customer.collection")),
      /exact current group, state token, and source story/
    );
    assert.throws(
      () => validatePatternContractDocumentationCapture({
        ...patternContractCapture,
        profile: { ...patternContractCapture.profile, host_context: { ...patternContractCapture.profile.host_context, rendered_control_count: 1 } },
      }, patternContractEntry),
      /incorrectly claims a static group contract renders/
    );
    assert.throws(
      () => validatePatternContractDocumentationCapture({
        ...patternContractCapture,
        capture_region: { ...patternContractCapture.capture_region, state_taxonomy_selector: '[data-component-group="tabs-subviews"] [data-group-state="selected-filter-active"]' },
      }, patternContractEntry),
      /does not show the exact source-bound static contract card/
    );
    assert.throws(() => validateCapture({ ...validCapture, sha256: "0".repeat(64) }, "run-fixture", temporary), /SHA-256 mismatch/);
    const partialRun = { run_id: "run-fixture", input_sha256: "fixture-hash", status: "partial", selected_case_ids: ["a", "b"], captures: [{ case_id: "a" }] };
    assert.equal(validateRunManifest(partialRun, ["a", "b"]).status, "partial");
    assert.throws(() => validateRunManifest({ ...partialRun, status: "complete", row_count: 2, failure_count: 0 }, ["a", "b"]), /completed captures differs/);
    assert.throws(() => validateReview(null, [], "producer"), /no completed independent review/);
    assert.throws(() => validateReview({ status: "reviewed", independent_reviewer: { identity: "producer", role: "expert" } }, [], "producer"), /missing or is the capture producer/);
    validateOwnershipRoles({ current_admin: "synthetic operator", billed_customer: "fixture customer", billed_owner: "fixture organization", event_actor: "unknown" });
    assert.throws(() => validateOwnershipRoles({ current_admin: "synthetic operator", billed_customer: "fixture customer", billed_owner: "fixture organization" }), /event_actor is empty/);
    assert.throws(() => validateClaimLimits({ adopter_comprehension: "unmeasured_nonblocking", provider_outcomes: "confirmed" }), /provider outcomes/);
    assert.throws(() => validateClaimLimits({ adopter_comprehension: "measured_pass", provider_outcomes: "not_observed" }), /comprehension/);
    assert.throws(() => validateFinding({ id: "finding-1", source: "source", task_consequence: "consequence", disposition: "" }), /disposition is empty/);
    assert.throws(() => validateEquivalenceGroups([{ id: "group-a", reason: "same state", source: "source", member_case_ids: ["a", "b"], representative_case_id: "a", representative_reviewed: true, covered_inputs_match: true, equivalent_to: "missing-group" }], ["a", "b"]), /unresolved equivalence target/);
    assert.throws(() => validateEquivalenceGroups([{ id: "group-a", reason: "same state", source: "source", member_case_ids: ["a", "b"], representative_case_id: "a", representative_reviewed: true, covered_inputs_match: true, equivalent_to: "group-b" }, { id: "group-b", reason: "same state", source: "source", member_case_ids: ["b", "c"], representative_case_id: "b", representative_reviewed: true, covered_inputs_match: true, equivalent_to: "group-a" }], ["a", "b", "c"]), /cyclic equivalence/);
    assert.throws(() => validateEquivalenceGroups([{ id: "group-a", reason: "same state", source: "source", member_case_ids: ["a", "b"], representative_case_id: "a", representative_reviewed: true, covered_inputs_match: true, distinct_outcomes: true }], ["a", "b"]), /distinct outcomes/);
    assert.throws(() => validateTransitionInventory([{ id: "transition-a", source: "source", proof_mode: "mounted", applicable: true }], ["transition-a"]), /no proof binding/);
    assert.throws(() => validateBatchManifest(catalog, { ...manifest, state_exclusions: [] }), /state exclusions differ/);
    assert.throws(() => validateProbeCrosswalk(catalog, { ...crosswalk, ui_backstops: crosswalk.ui_backstops.slice(0, -1) }, manifest), /UI probe pairs order differs/);
    const immutable = path.join(temporary, "immutable.png");
    await writeFile(immutable, pngBytes, { flag: "wx" });
    await assert.rejects(writeFile(immutable, Buffer.from("changed"), { flag: "wx" }), (error) => error.code === "EEXIST");
    await mkdir(path.join(temporary, "run-unique"));
    await assert.rejects(mkdir(path.join(temporary, "run-unique")), (error) => error.code === "EEXIST");
    const customerDefinition = manifest.batches.find((row) => row.name === "customer-subscription");
    const customerLedger = readJson(path.join(PHASE_DIR, customerDefinition.ledger_path), "customer-subscription ledger");
    const selectedRow = customerLedger.cases[0];
    const selected = [selectedRow.case_id];
    const miniLedger = () => ({
      ...customerLedger,
      cases: [structuredClone(selectedRow)],
      supplemental_evidence: structuredClone(customerLedger.supplemental_evidence),
    });
    const batchGate = (candidate, alteredDefinition = customerDefinition) =>
      validateBatchLedger(catalog, manifest, alteredDefinition, candidate, selected, true, { fullBatch: false });
    assert.throws(() => {
      const candidate = miniLedger();
      candidate.cases[0].capture.sha256 = "0".repeat(64);
      batchGate(candidate);
    }, /SHA-256 mismatch/);
    assert.throws(() => {
      const candidate = miniLedger();
      candidate.cases[0].capture.path = "../../outside.png";
      batchGate(candidate);
    }, /escapes/);
    assert.throws(() => {
      const candidate = miniLedger();
      candidate.cases[0].review.inspected_captures[0].sha256 = "0".repeat(64);
      batchGate(candidate);
    }, /missing or mismatched image/);
    assert.throws(() => {
      const candidate = miniLedger();
      candidate.supplemental_evidence.records.pop();
      batchGate(candidate);
    }, /supplemental independent image reviews differs/);
    const billingDefinition = manifest.batches.find((row) => row.name === "billing-records");
    const billingLedgerPath = path.join(PHASE_DIR, billingDefinition.ledger_path);
    if (existsSync(billingLedgerPath)) {
      const billingLedger = readJson(billingLedgerPath, "billing-records ledger");
      const validateBillingSupplementalIndex = (candidate) =>
        validateSupplementalIndex(candidate, billingDefinition, new Map(), catalog, false);
      assert.throws(() => {
        const candidate = structuredClone(billingLedger);
        candidate.supplemental_evidence.records.pop();
        validateBillingSupplementalIndex(candidate);
      }, /supplemental independent image reviews differs/);
      assert.throws(() => {
        const candidate = structuredClone(billingLedger);
        candidate.supplemental_evidence.reviewer_artifacts[0].sha256 = "0".repeat(64);
        validateBillingSupplementalIndex(candidate);
      }, /SHA-256 mismatch/);
    }
    assert.throws(() => {
      const candidate = miniLedger();
      candidate.cases[0].source_paths = ["../outside-source.ex"];
      candidate.cases[0].capture.source_paths = ["../outside-source.ex"];
      batchGate(candidate);
    }, /source_paths differs/);
    const tamperedBytes = Buffer.from(selectedRow.capture.path ? readFileSync(resolvedInside(PHASE_DIR, selectedRow.capture.path, "self-test original image")) : pngBytes);
    tamperedBytes[tamperedBytes.length - 1] ^= 1;
    const tamperedPath = path.join(phaseTemporary, "tampered.png");
    await writeFile(tamperedPath, tamperedBytes, { flag: "wx" });
    assert.throws(() => {
      const candidate = miniLedger();
      candidate.cases[0].capture.path = path.relative(PHASE_DIR, tamperedPath).split(path.sep).join("/");
      batchGate(candidate);
    }, /SHA-256 mismatch/);
    let exactPrimaryNegativeControls = 0;
    const recoveryDefinition = manifest.batches.find((row) => row.name === "recovery");
    const recoveryLedgerPath = path.join(PHASE_DIR, recoveryDefinition.ledger_path);
    if (existsSync(recoveryLedgerPath)) {
      const candidate = structuredClone(readJson(recoveryLedgerPath, "recovery ledger"));
      const capturesByCase = new Map(candidate.cases.map((row) => [row.case_id, row.capture]));
      const primaryEvidence = candidate.findings.flatMap((finding) => finding.evidence).find((item) =>
        item.capture_id && capturesByCase.get(item.case_id)?.id === item.capture_id
      );
      assert.ok(primaryEvidence, "recovery fixture must exercise exact primary capture IDs");
      primaryEvidence.capture_id = `forged-${primaryEvidence.capture_id}`;
      assert.throws(() => validateBatchLedger(catalog, manifest, recoveryDefinition, candidate, recoveryDefinition.case_ids, true),
        /missing or mismatched exact image/);
      exactPrimaryNegativeControls = 1;
    }
    let dispositionNegativeControls = 0;
    const commercialDefinition = manifest.batches.find((row) => row.name === "commercial");
    const commercialLedgerPath = path.join(PHASE_DIR, commercialDefinition.ledger_path);
    if (existsSync(commercialLedgerPath)) {
      const commercialLedger = readJson(commercialLedgerPath, "commercial ledger");
      if (commercialLedger.cases.length === commercialDefinition.case_ids.length) {
        assert.ok(commercialLedger.supplemental_evidence.capture_dispositions.length, "commercial fixture must exercise unaccepted duplicates");
        const commercialGate = (candidate) => validateBatchLedger(catalog, manifest, commercialDefinition, candidate, commercialDefinition.case_ids, true);
        assert.throws(() => {
          const candidate = structuredClone(commercialLedger);
          candidate.supplemental_evidence.capture_dispositions[0].reason = "Passing independent observation";
          commercialGate(candidate);
        }, /disposition differs from its source reviewer artifact/);
        assert.throws(() => {
          const candidate = structuredClone(commercialLedger);
          candidate.supplemental_evidence.capture_dispositions[0].disposition_reviewer = "capture-producer";
          commercialGate(candidate);
        }, /disposition differs from its source reviewer artifact/);
        assert.throws(() => {
          const candidate = structuredClone(commercialLedger);
          candidate.supplemental_evidence.coverage_gaps.pop();
          commercialGate(candidate);
        }, /supplemental state-specific coverage gaps differs/);
        assert.throws(() => {
          const candidate = structuredClone(commercialLedger);
          candidate.supplemental_evidence.records.push(structuredClone(candidate.supplemental_evidence.capture_dispositions[0]));
          commercialGate(candidate);
        }, /supplemental independent image reviews differs/);
        dispositionNegativeControls = 4;
      }
    }
    let baseIdentityNegativeControls = 0;
    const activityDefinition = manifest.batches.find((row) => row.name === "activity-development");
    const activityLedgerPath = path.join(PHASE_DIR, activityDefinition.ledger_path);
    if (existsSync(activityLedgerPath)) {
      const activityLedger = readJson(activityLedgerPath, "activity-development ledger");
      if (activityLedger.cases.length === activityDefinition.case_ids.length) {
        const identityGapIndex = activityLedger.supplemental_evidence.coverage_gaps.findIndex((gap) => gap.related_reviewed_region?.capture_id);
        assert.ok(identityGapIndex >= 0, "activity fixture must exercise an identity-only base reference");
        const activityGate = (candidate) => validateBatchLedger(catalog, manifest, activityDefinition, candidate, activityDefinition.case_ids, true);
        for (const field of ["path", "capture_id", "case_id", "claim_scope"]) {
          const candidate = structuredClone(activityLedger);
          const reference = candidate.supplemental_evidence.coverage_gaps[identityGapIndex].related_reviewed_region;
          reference[field] = `forged-${reference[field]}`;
          assert.throws(() => activityGate(candidate), /coverage gap differs from its source-bound duplicate and reviewed companion/);
          baseIdentityNegativeControls += 1;
        }
      }
    }
    async function mutateTemporaryRun(candidate, row, mutateCapture, prefix) {
      mutateCapture(row.capture);
      const run = candidate.runs.find((item) => item.id === row.capture.run_id);
      for (const [pathField, hashField] of [["manifest_path", "manifest_sha256"], ["receipt_path", "receipt_sha256"], ["rendered_cases_path", "rendered_cases_sha256"]]) {
        const source = readJson(resolvedInside(PHASE_DIR, run[pathField], "negative source"), "negative source");
        for (const capture of source.captures || []) if (capture.case_id === row.case_id) mutateCapture(capture);
        for (const capturedRow of source.rows || []) if (capturedRow.entry_id === row.entry_id && capturedRow.state === row.state && capturedRow.theme === row.theme && capturedRow.width === row.width) mutateCapture(capturedRow.review_capture);
        const bytes = Buffer.from(JSON.stringify(source));
        const destination = path.join(phaseTemporary, `${prefix}-${pathField}.json`);
        await writeFile(destination, bytes, { flag: "wx" });
        run[pathField] = path.relative(PHASE_DIR, destination).split(path.sep).join("/");
        run[hashField] = sha256(bytes);
      }
    }
    let registryRouteNegativeControls = 0;
    const controlsDefinition = manifest.batches.find((row) => row.name === "shared-controls");
    const controlsLedgerPath = path.join(PHASE_DIR, controlsDefinition.ledger_path);
    if (existsSync(controlsLedgerPath)) {
      const candidate = structuredClone(readJson(controlsLedgerPath, "shared-controls ledger"));
      if (candidate.cases.length === controlsDefinition.case_ids.length) {
        const row = candidate.cases[0];
        await mutateTemporaryRun(candidate, row, (capture) => { capture.route = "/billing/customers"; }, "registry-route");
        assert.throws(() => validateBatchLedger(catalog, manifest, controlsDefinition, candidate, controlsDefinition.case_ids, true),
          /does not use the source-confirmed component-registry route/);
        registryRouteNegativeControls = 1;
      }
    }
    let patternGeometryNegativeControls = 0;
    const patternsDefinition = manifest.batches.find((row) => row.name === "shared-patterns");
    const patternsLedgerPath = path.join(PHASE_DIR, patternsDefinition.ledger_path);
    if (existsSync(patternsLedgerPath)) {
      const patternsLedger = readJson(patternsLedgerPath, "shared-patterns ledger");
      if (patternsLedger.cases.length === patternsDefinition.case_ids.length) {
        for (const [regionField, field] of [["image_region_bounds_css_px", "x"], ["image_region_bounds_css_px", "y"], ["image_region_bounds_css_px", "width"], ["image_region_bounds_css_px", "height"], ["viewport_bounds_css_px", "height"]]) {
          const candidate = structuredClone(patternsLedger);
          const row = candidate.cases.find((item) => item.capture.capture_region?.state_taxonomy_visible_in_saved_image === false);
          assert.ok(row, "pattern fixture must exercise conservative visibility metadata");
          await mutateTemporaryRun(candidate, row, (capture) => {
            if (capture.capture_region) delete capture.capture_region[regionField][field];
          }, `pattern-missing-${regionField}-${field}`);
          assert.throws(() => validateBatchLedger(catalog, manifest, patternsDefinition, candidate, patternsDefinition.case_ids, true),
            /invalid measured (image region|viewport) bounds/);
          patternGeometryNegativeControls += 1;
        }
      }
    }
    const consumerRoot = path.join(phaseTemporary, "aggregate-consumer-root");
    const consumerPhase = path.join(consumerRoot, ".planning/phases/257.1-admin-scenario-design-review-and-coverage");
    await mkdir(consumerPhase, { recursive: true });
    for (const entry of readdirSync(PHASE_DIR, { withFileTypes: true })) {
      const source = path.join(PHASE_DIR, entry.name);
      const destination = path.join(consumerPhase, entry.name);
      if (entry.isFile()) {
        copyFileSync(source, destination);
      } else if (entry.isDirectory() && entry.name === "evidence") {
        const linkEvidenceTree = async (sourceDir, destinationDir) => {
          await mkdir(destinationDir, { recursive: true });
          for (const child of readdirSync(sourceDir, { withFileTypes: true })) {
            const from = path.join(sourceDir, child.name);
            const to = path.join(destinationDir, child.name);
            if (child.isDirectory()) await linkEvidenceTree(from, to);
            else if (child.isFile()) {
              try { linkSync(from, to); }
              catch (error) {
                if (error.code !== "EXDEV") throw error;
                copyFileSync(from, to);
              }
            }
          }
        };
        await linkEvidenceTree(source, destination);
      }
    }
    const consumerCatalog = readJson(path.join(consumerPhase, "257.1-CATALOG.json"), "temporary consumer catalog");
    for (const relative of Object.keys(consumerCatalog.source_file_digests)) {
      const source = path.resolve(ROOT, relative);
      const destination = path.resolve(consumerRoot, relative);
      await mkdir(path.dirname(destination), { recursive: true });
      try { linkSync(source, destination); }
      catch (error) {
        if (error.code !== "EXDEV") throw error;
        copyFileSync(source, destination);
      }
    }
    const ownerSourceDirectory = path.join(ROOT, ".planning/todos/evidence/2026-11-11-admin-collection-feedback");
    const ownerConsumerDirectory = path.join(consumerRoot, ".planning/todos/evidence/2026-11-11-admin-collection-feedback");
    await mkdir(ownerConsumerDirectory, { recursive: true });
    for (const entry of readdirSync(ownerSourceDirectory, { withFileTypes: true })) {
      if (!entry.isFile()) continue;
      const source = path.join(ownerSourceDirectory, entry.name);
      const destination = path.join(ownerConsumerDirectory, entry.name);
      try { linkSync(source, destination); }
      catch (error) {
        if (error.code !== "EXDEV") throw error;
        copyFileSync(source, destination);
      }
    }
    const goodAggregate = readJson(path.join(consumerPhase, "257.1-REVIEW-LEDGER.json"), "temporary aggregate baseline");
    const consumerRemediationBaseline = readJson(path.join(consumerPhase, "257.1-REMEDIATION.json"), "temporary consumer remediation baseline");
    const sourcePathReferences = new Set();
    const collectSourcePathReferences = (value) => {
      if (!value || typeof value !== "object") return;
      if (Array.isArray(value.source_paths)) for (const item of value.source_paths) if (typeof item === "string") sourcePathReferences.add(item);
      if (typeof value.renderer_identity?.path === "string") sourcePathReferences.add(value.renderer_identity.path);
      if (Array.isArray(value.source_bindings)) for (const binding of value.source_bindings) if (typeof binding?.path === "string") sourcePathReferences.add(binding.path);
      for (const child of Object.values(value)) collectSourcePathReferences(child);
    };
    collectSourcePathReferences(goodAggregate);
    collectSourcePathReferences(consumerRemediationBaseline);
    collectSourcePathReferences(readJson(path.join(consumerPhase, "257.1-TRANSITIONS.json"), "temporary transition source bindings"));
    collectSourcePathReferences(readJson(path.join(consumerPhase, "257.1-PROBE-CROSSWALK.json"), "temporary probe source bindings"));
    for (const definition of manifest.batches) {
      const originalLedger = readJson(path.join(PHASE_DIR, definition.ledger_path), `${definition.name} source closure ledger`);
      collectSourcePathReferences(originalLedger);
    }
    for (const observation of consumerRemediationBaseline.owner_feedback || []) {
      for (const source of observation.shared_source_owners || []) sourcePathReferences.add(source);
    }
    for (const source of [
      ...(consumerRemediationBaseline.primary_257_2_batch?.production_source_owners || []),
      ...(consumerRemediationBaseline.primary_257_2_batch?.story_sources || []),
      ...(consumerRemediationBaseline.primary_257_2_batch?.focused_existing_test_owners || []),
    ]) sourcePathReferences.add(source);
    for (const relative of sourcePathReferences) {
      const source = resolveRepoSourceFile(relative, "temporary consumer source closure");
      const destination = path.resolve(consumerRoot, relative);
      if (existsSync(destination)) continue;
      await mkdir(path.dirname(destination), { recursive: true });
      try { linkSync(source, destination); }
      catch (error) {
        if (error.code !== "EXDEV") throw error;
        copyFileSync(source, destination);
      }
    }
    const runConsumer = (args) => {
      const environment = { ...process.env, ADMIN_REVIEW_2571_ROOT: consumerRoot };
      delete environment.NODE_TEST_CONTEXT;
      return spawnSync(process.execPath, [fileURLToPath(import.meta.url), ...args], {
        cwd: consumerRoot,
        env: environment,
        encoding: "utf8",
        timeout: 180000,
        maxBuffer: 2 * 1024 * 1024,
      });
    };
    const cleanBaselineConsumer = runConsumer(["--complete", "--require-independent", "--stage", "assessments"]);
    assert.equal(cleanBaselineConsumer.status, 0, `temporary clean baseline must pass the required assessment consumer: ${cleanBaselineConsumer.stderr}`);
    const synthesisReportPath = path.join(consumerPhase, "257.1-DESIGN-REVIEW.md");
    const cleanSynthesisReport = readFileSync(synthesisReportPath, "utf8");
    const firstSynthesisImage = /^(\| `)([^`]+)(` \| `[^`]+` \| `[a-f0-9]{64}` \|)$/m;
    assert.match(cleanSynthesisReport, firstSynthesisImage, "consumer fixture must include a directly inspected image row");
    const forgedSynthesisReport = cleanSynthesisReport.replace(firstSynthesisImage, (_row, prefix, id, suffix) => `${prefix}forged::${id}${suffix}`);
    await writeFile(synthesisReportPath, forgedSynthesisReport);
    const corruptedSynthesisConsumer = runConsumer(["--complete", "--require-independent"]);
    assert.notEqual(corruptedSynthesisConsumer.status, 0, "required complete consumer must reject an unbound synthesis capture tuple");
    assert.match(corruptedSynthesisConsumer.stderr, /not bound to a current batch, supplemental, or transition capture/);
    await writeFile(synthesisReportPath, cleanSynthesisReport);
    const badAggregate = structuredClone(goodAggregate);
    badAggregate.cases[0].capture.sha256 = "0".repeat(64);
    await writeFile(path.join(consumerPhase, "257.1-REVIEW-LEDGER.json"), `${JSON.stringify(badAggregate, null, 2)}\n`);
    const corruptedAssessmentConsumer = runConsumer(["--complete", "--require-independent", "--stage", "assessments"]);
    assert.notEqual(corruptedAssessmentConsumer.status, 0, "required assessment consumer must reject a forged aggregate image hash");
    assert.match(corruptedAssessmentConsumer.stderr, /aggregate case pointer, capture hash, or judgment differs/);
    await writeFile(path.join(consumerPhase, "257.1-REVIEW-LEDGER.json"), `${JSON.stringify(goodAggregate, null, 2)}\n`);
    const remediationPath = path.join(consumerPhase, "257.1-REMEDIATION.json");
    const goodRemediation = readJson(remediationPath, "temporary remediation baseline");
    const badRemediation = structuredClone(goodRemediation);
    badRemediation.findings[0].disposition = "";
    await writeFile(remediationPath, `${JSON.stringify(badRemediation, null, 2)}\n`);
    const corruptedFinalConsumer = runConsumer(["--complete", "--require-independent"]);
    assert.notEqual(corruptedFinalConsumer.status, 0, "required final consumer must reject a missing finding disposition");
    assert.match(corruptedFinalConsumer.stderr, /disposition/);
    console.log(JSON.stringify({ status: "self_test_passed", controls: 30, png_validation_negative_controls: pngValidationNegativeControls, batch_negative_controls: (existsSync(path.join(PHASE_DIR, manifest.batches.find((row) => row.name === "billing-records").ledger_path)) ? 8 : 6) + exactPrimaryNegativeControls + dispositionNegativeControls + baseIdentityNegativeControls + registryRouteNegativeControls + patternGeometryNegativeControls, required_consumer_negative_controls: 3 }));
  } finally {
    await rm(phaseTemporary, { recursive: true, force: true });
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
  test("independent synthesis capture identities bind exact current ID, path, and hash tuples", () => {
    const current = new Set([captureBindingKey("case-a", "evidence/current.png", "a".repeat(64))]);
    assert.doesNotThrow(() => assertSynthesisCapturesBoundToCurrentEvidence([
      { id: "case-a", path: "evidence/current.png", sha256: "a".repeat(64) },
    ], current));
    assert.throws(() => assertSynthesisCapturesBoundToCurrentEvidence([
      { id: "forged-case", path: "evidence/current.png", sha256: "a".repeat(64) },
    ], current), /not bound to a current batch, supplemental, or transition capture/);
    assert.throws(() => assertSynthesisCapturesBoundToCurrentEvidence([
      { id: "case-a", path: "evidence/other.png", sha256: "a".repeat(64) },
    ], current), /not bound to a current batch, supplemental, or transition capture/);
    assert.throws(() => assertSynthesisCapturesBoundToCurrentEvidence([
      { id: "case-a", path: "evidence/current.png", sha256: "b".repeat(64) },
    ], current), /not bound to a current batch, supplemental, or transition capture/);
  });
} else {
  await main();
}
