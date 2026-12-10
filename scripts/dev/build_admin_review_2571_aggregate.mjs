import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");
const PHASE = path.join(ROOT, ".planning/phases/257.1-admin-scenario-design-review-and-coverage");
const BATCHES_PATH = path.join(PHASE, "257.1-BATCHES.json");
const CATALOG_PATH = path.join(PHASE, "257.1-CATALOG.json");
const TRANSITIONS_PATH = path.join(PHASE, "257.1-TRANSITIONS.json");
const CROSSWALK_PATH = path.join(PHASE, "257.1-PROBE-CROSSWALK.json");
const OUTPUT_PATH = path.join(PHASE, "257.1-REVIEW-LEDGER.json");
const ASSESSMENTS = [
  "purpose", "hierarchy", "grid", "typography", "density", "domain_language",
  "recognition_burden", "brand", "controls", "feedback", "recovery", "return",
];

function readJson(file) {
  return JSON.parse(readFileSync(file, "utf8"));
}

function digest(file) {
  return createHash("sha256").update(readFileSync(file)).digest("hex");
}

function unique(values, label) {
  if (new Set(values).size !== values.length) throw new Error(`${label} contains duplicate identities`);
}

function exactSet(actual, expected, label) {
  unique(actual, `${label} actual`);
  const actualSet = new Set(actual);
  const expectedSet = new Set(expected);
  const missing = [...expectedSet].filter((value) => !actualSet.has(value));
  const extra = [...actualSet].filter((value) => !expectedSet.has(value));
  if (missing.length || extra.length) {
    throw new Error(`${label} differs: missing=${missing.slice(0, 8).join(",")}; extra=${extra.slice(0, 8).join(",")}`);
  }
}

function captureReference(capture) {
  if (!capture?.id || !capture.path || !capture.sha256) throw new Error("case capture identity, path, or hash is missing");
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

const manifest = readJson(BATCHES_PATH);
const catalog = readJson(CATALOG_PATH);
const transitionManifest = readJson(TRANSITIONS_PATH);
const crosswalk = readJson(CROSSWALK_PATH);
const cases = [];
const findings = [];
const transitions = [];
const batchSources = [];
const sourceFindingIdCounts = new Map();
const seenCaseIds = [];
const seenTransitionIds = [];
const coverage = {
  by_batch: {},
  by_tier: {},
  by_presentation_scope: {},
  by_product_preview_claim: {},
  by_case_review_status: {},
  by_independent_verdict: {},
  transitions: { expected: manifest.expected_transition_ids.length, observed: 0, source_only_gaps: 0 },
};

for (const definition of manifest.batches) {
  const ledgerPath = path.join(PHASE, definition.ledger_path);
  const ledger = readJson(ledgerPath);
  const ledgerHash = digest(ledgerPath);
  const records = ledger.cases || [];
  exactSet(records.map((record) => record.case_id), definition.case_ids, `${definition.name} case records`);
  coverage.by_batch[definition.name] = {
    cases: records.length,
    findings: (ledger.findings || []).length,
    transitions: ledger.transitions?.records?.length || 0,
    observed_transitions: ledger.transitions?.observed_narrow_proof_count || 0,
    source_only_gaps: ledger.transitions?.reviewed_evidence_gap_count || 0,
    ledger_path: definition.ledger_path,
    report_path: definition.report_path,
  };
  batchSources.push({
    batch: definition.name,
    ledger_path: definition.ledger_path,
    ledger_sha256: ledgerHash,
    report_path: definition.report_path,
    task_context: ledger.task,
    case_count: records.length,
    finding_count: (ledger.findings || []).length,
    transition_count: ledger.transitions?.records?.length || 0,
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

  for (const record of records) {
    const review = record.review || {};
    if (!review.independent_reviewer?.identity || !review.verdict || !review.assessment) {
      throw new Error(`${definition.name} ${record.case_id} is missing an independent judgment`);
    }
    for (const dimension of ASSESSMENTS) {
      if (typeof review.assessment[dimension] !== "string" || !review.assessment[dimension].trim()) {
        throw new Error(`${definition.name} ${record.case_id} is missing assessment ${dimension}`);
      }
    }
    const scope = record.capture?.presentation_scope || {};
    const previewClaim = scope.product_ui_preview === true ? "product-preview-declared" : scope.product_ui_preview === false ? "documentation-only-declared" : "scope-unspecified";
    const presentation = scope.kind || "unspecified";
    const tier = catalog.entries.find((entry) => entry.id === record.entry_id)?.tier || "unknown";
    coverage.by_tier[tier] = (coverage.by_tier[tier] || 0) + 1;
    coverage.by_presentation_scope[presentation] = (coverage.by_presentation_scope[presentation] || 0) + 1;
    coverage.by_product_preview_claim[previewClaim] = (coverage.by_product_preview_claim[previewClaim] || 0) + 1;
    coverage.by_case_review_status[record.status] = (coverage.by_case_review_status[record.status] || 0) + 1;
    coverage.by_independent_verdict[review.verdict] = (coverage.by_independent_verdict[review.verdict] || 0) + 1;
    seenCaseIds.push(record.case_id);
    cases.push({
      canonical_case_id: `${definition.name}::${record.case_id}`,
      batch: definition.name,
      source_case_id: record.case_id,
      entry_id: record.entry_id,
      state: record.state,
      theme: record.theme,
      width: record.width,
      case_status: record.status,
      source_ledger_path: definition.ledger_path,
      source_ledger_sha256: ledgerHash,
      source_record_pointer: { array: "cases", key: "case_id", value: record.case_id },
      capture: captureReference(record.capture),
      finding_refs: (record.finding_ids || []).map((sourceId) => `${definition.name}::${sourceId}`),
      source_finding_ids: record.finding_ids || [],
      independent_review: {
        reviewer: review.independent_reviewer.identity,
        role: review.independent_reviewer.role,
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
    });
  }

  const localTransitionRows = ledger.transitions?.records || [];
  exactSet(localTransitionRows.map((record) => record.id), definition.transition_ids || [], `${definition.name} transition records`);
  coverage.transitions.observed += ledger.transitions?.observed_narrow_proof_count || 0;
  coverage.transitions.source_only_gaps += ledger.transitions?.reviewed_evidence_gap_count || 0;
  for (const record of localTransitionRows) {
    seenTransitionIds.push(record.id);
    transitions.push({
      canonical_transition_id: `${definition.name}::${record.id}`,
      batch: definition.name,
      source_transition_id: record.id,
      source_ledger_path: definition.ledger_path,
      source_ledger_sha256: ledgerHash,
      source_record_pointer: { object: "transitions.records", key: "id", value: record.id },
      record,
    });
  }

  for (let index = 0; index < (ledger.findings || []).length; index += 1) {
    const finding = ledger.findings[index];
    sourceFindingIdCounts.set(finding.id, (sourceFindingIdCounts.get(finding.id) || 0) + 1);
    findings.push({
      canonical_finding_id: `${definition.name}::${finding.id}`,
      batch: definition.name,
      source_finding_id: finding.id,
      source_ledger_path: definition.ledger_path,
      source_ledger_sha256: ledgerHash,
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
}

exactSet(seenCaseIds, manifest.expected_case_ids, "aggregate current case union");
exactSet(seenTransitionIds, manifest.expected_transition_ids, "aggregate material transition union");
exactSet(transitionManifest.transitions.map((record) => record.id), manifest.expected_transition_ids, "transition manifest");
if (cases.length !== manifest.expected_case_ids.length) throw new Error("aggregate case count differs from current source inventory");
if (transitions.length !== manifest.expected_transition_ids.length) throw new Error("aggregate transition count differs from current source inventory");

const aggregate = {
  schema_version: 1,
  artifact_kind: "source-bound-admin-design-review-aggregate",
  status: "current-source-reconciled",
  artifact_links: {
    design_review: ".planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-DESIGN-REVIEW.md",
    remediation: ".planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-REMEDIATION.json",
  },
  downstream_artifacts: {
    design_review_path: "257.1-DESIGN-REVIEW.md",
    remediation_path: "257.1-REMEDIATION.json",
  },
  catalog: { path: "257.1-CATALOG.json", revision: manifest.catalog_revision, sha256: manifest.catalog_sha256 },
  source_reconciliation: {
    report_path: "257.1-SOURCE-RECONCILIATION.md",
    batch_manifest_path: "257.1-BATCHES.json",
    batch_manifest_sha256: digest(BATCHES_PATH),
    transition_manifest_path: "257.1-TRANSITIONS.json",
    transition_manifest_sha256: digest(TRANSITIONS_PATH),
    probe_crosswalk_path: "257.1-PROBE-CROSSWALK.json",
    probe_crosswalk_sha256: digest(CROSSWALK_PATH),
    source_file_digests: manifest.source_file_digests,
  },
  exact_expected_case_ids: manifest.expected_case_ids,
  exact_expected_transition_ids: manifest.expected_transition_ids,
  source_exclusions: manifest.source_exclusions,
  non_applicable_state_rows: manifest.state_exclusions,
  uncovered_source_rows: manifest.uncovered,
  supplemental_expected_case_ids: manifest.supplemental_expected_case_ids,
  flow_edge_inventory: manifest.flow_edge_inventory,
  edge_criteria: crosswalk.edge_criteria,
  ui_backstops: crosswalk.ui_backstops,
  coverage: {
    current_catalog_entries: manifest.expected_entry_ids.length,
    applicable_visual_cases: cases.length,
    material_transitions: transitions.length,
    source_exclusions: manifest.source_exclusions.length,
    non_applicable_state_rows: manifest.state_exclusions.length,
    edge_criteria: crosswalk.edge_criteria.length,
    ui_backstops: crosswalk.ui_backstops.length,
    source_finding_ids: [...sourceFindingIdCounts.keys()].length,
    canonical_finding_records: findings.length,
    duplicate_source_finding_ids_require_batch_qualification: [...sourceFindingIdCounts.entries()].filter(([, count]) => count > 1).map(([id, count]) => ({ source_finding_id: id, batch_count: count })),
    detail: coverage,
  },
  batch_sources: batchSources,
  cases,
  transitions,
  findings,
};

writeFileSync(OUTPUT_PATH, `${JSON.stringify(aggregate, null, 2)}\n`);
console.log(JSON.stringify({ status: "aggregate_written", path: path.relative(ROOT, OUTPUT_PATH), cases: cases.length, transitions: transitions.length, findings: findings.length, state_exclusions: manifest.state_exclusions.length, source_exclusions: manifest.source_exclusions.length }));
