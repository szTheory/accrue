#!/usr/bin/env node

import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(scriptDir, "../..");
const themes = ["light", "dark"];
const widths = ["viewport-320", "viewport-321", "viewport-1280", "embedded-320", "embedded-321"];
const claimLimits = [
  "Static browser evidence does not establish mounted server authorization or scope authority.",
  "Synthetic Storybook fixtures do not establish provider outcomes, persisted mutations, or actor identity.",
  "Automated rendering does not measure operator comprehension or adopter fit.",
];
const auditDimensions = [
  "job_fit",
  "answer_first_hierarchy",
  "ownership_clarity",
  "domain_language",
  "accessibility",
  "brandbook_v2",
];
const phase255EvidenceLabels = ["Adopter research", "Owner / brand direction", "Current repository behavior"];
const boundedClaims = ["adopter_comprehension", "adopter_fit", "provider_outcome", "mounted_authorization"];

function validateBrowserEvidence({ phaseDir, outputDir, repositoryRoot = repoRoot }) {
  const root = path.resolve(repositoryRoot);
  const phase = path.resolve(phaseDir);
  const output = path.resolve(outputDir);
  const catalogPath = path.join(phase, "256.1-CATALOG.json");
  const evidencePath = path.join(phase, "256.1-BROWSER-EVIDENCE.json");
  const renderedPath = path.join(phase, "256.1-RENDERED-EVIDENCE.md");
  const receiptPath = path.join(output, "admin-catalog-browser-receipt.json");

  assertInside(root, phase, "phase directory");
  assertInside(root, output, "configured Playwright output directory");
  const catalogBytes = readRequired(catalogPath, "catalog snapshot");
  const catalog = parseJson(catalogBytes, catalogPath);
  const evidence = parseJson(readRequired(evidencePath, "browser evidence JSON"), evidencePath);
  const rendered = readRequired(renderedPath, "rendered evidence report").toString("utf8");
  const receipt = parseJson(readRequired(receiptPath, "raw browser receipt"), receiptPath);

  assert.equal(catalog.schema_version, 1, "catalog schema_version must be 1");
  assert.ok(Array.isArray(catalog.entries), "catalog entries must be an array");
  assert.equal(receipt.schema_version, 1, "raw receipt schema_version must be 1");
  assert.ok(
    ["passed", "complete_with_findings"].includes(receipt.run_status),
    "raw browser receipt must contain a complete matrix"
  );
  assert.ok(typeof receipt.run_id === "string" && receipt.run_id.length > 0, "raw receipt run_id is required");
  assert.ok(
    typeof receipt.producing_command === "string" && (
      receipt.producing_command.includes("npm run phase200:storybook") ||
      receipt.producing_command.includes("node scripts/dev/phase252_lab.mjs browser --lane admin-test")
    ),
    "raw receipt must identify the phase200 Storybook lane or its isolated phase252 admin-test wrapper"
  );
  assertValidTimes(receipt.started_at, receipt.finished_at);
  assert.equal(receipt.catalog_snapshot_digest, sha256(catalogBytes), "raw receipt catalog digest is stale");
  assert.equal(receipt.catalog_revision, catalog.revision, "raw receipt catalog revision differs");
  assert.equal(receipt.expected_case_count, expectedRows(catalog).length, "raw receipt expected case count differs");
  assert.deepEqual(receipt.failures, [], "a complete raw receipt cannot contain blocking failures");

  const expectedPaths = expectedSourcePaths(catalog, root);
  assert.deepEqual(
    Object.keys(receipt.source_file_digests || {}).sort(),
    expectedPaths,
    "raw receipt source digest set is incomplete or contains unexpected paths"
  );
  for (const [relative, digest] of Object.entries(receipt.source_file_digests)) {
    assert.match(digest, /^[a-f0-9]{64}$/, `source digest is missing or invalid for ${relative}`);
    const sourcePath = resolveSourcePath(root, relative, `source ${relative}`);
    const actual = sha256(readRequired(sourcePath, `source file ${relative}`));
    assert.equal(digest, actual, `source digest is stale for ${relative}`);
  }
  for (const [relative, digest] of Object.entries(catalog.source_file_digests || {})) {
    assert.equal(receipt.source_file_digests[relative], digest, `raw receipt and catalog disagree for ${relative}`);
  }

  const renderer = receipt.renderer_identity;
  assert.ok(renderer && renderer.module && renderer.entrypoint && renderer.path, "renderer identity is incomplete");
  assert.equal(
    renderer.sha256,
    receipt.source_file_digests[renderer.path],
    "renderer identity digest must match its source digest"
  );
  assert.ok(receipt.fixture_identity && receipt.fixture_identity.type, "fixture identity is required");
  assert.ok(Array.isArray(receipt.fixture_identity.source_paths), "fixture source paths are required");
  assert.deepEqual(
    receipt.fixture_identity.source_paths,
    expectedPaths.filter(
      (sourcePath) => /scenario/i.test(sourcePath) || sourcePath.endsWith("admin_catalog_test_fixtures.ex")
    )
  );
  assertNativeFolders(receipt.native_folder_routes, catalog);

  const expectedNonApplicable = expectedNonApplicableRows(catalog);
  assert.deepEqual(
    canonical([...(receipt.non_applicable_state_rows || [])].sort((a, b) => canonical(a).localeCompare(canonical(b)))),
    canonical([...expectedNonApplicable].sort((a, b) => canonical(a).localeCompare(canonical(b)))),
    "raw receipt non-applicable states differ from the catalog"
  );

  const expected = expectedRows(catalog);
  const expectedByKey = new Map(expected.map((row) => [rowKey(row), row]));
  const receiptRows = requireRows(receipt.rows, "raw receipt");
  assert.equal(receiptRows.length, expected.length, "raw receipt row count differs from expected catalog coverage");
  const seen = new Set();
  const observedFindings = [];
  const outputFileNames = new Set(requireStringArray(receipt.output_files, "raw receipt output_files"));
  for (const outputFile of outputFileNames) {
    const outputPath = safeResolve(output, outputFile, `receipt output file ${outputFile}`);
    readRequired(outputPath, `receipt output file ${outputFile}`);
  }

  const measurementDocs = new Map();
  for (const [index, row] of receiptRows.entries()) {
    const key = rowKey(row);
    assert.ok(expectedByKey.has(key), `unexpected raw receipt row ${key}`);
    assert.ok(!seen.has(key), `duplicate raw receipt row ${key}`);
    seen.add(key);
    const wanted = expectedByKey.get(key);
    assert.equal(row.tier, wanted.tier, `${key} tier differs from catalog`);
    assert.deepEqual(row.source_refs, wanted.source_refs, `${key} source references differ from catalog`);
    assertCompleteRowOutcome(row, wanted);
    if (row.result === "failed") {
      observedFindings.push({ row_key: key, error: row.error, output_locator: row.output_locator });
    }

    const locator = row.output_locator;
    assert.ok(locator && typeof locator.path === "string" && typeof locator.pointer === "string", `${key} lacks an output locator`);
    assert.ok(outputFileNames.has(locator.path), `${key} output locator is not listed by the receipt`);
    const targetPath = safeResolve(output, locator.path, `${key} output locator`);
    const pointerMatch = /^\/rows\/(0|[1-9]\d*)$/.exec(locator.pointer);
    assert.ok(pointerMatch, `${key} output locator must point to an exact rendered row`);
    const pointerIndex = Number(pointerMatch[1]);
    assert.equal(pointerIndex, index, `${key} output locator points at the wrong rendered row`);
    if (!measurementDocs.has(targetPath)) {
      measurementDocs.set(targetPath, parseJson(readRequired(targetPath, `${key} output target`), targetPath));
    }
    const measurement = measurementDocs.get(targetPath);
    assert.equal(measurement.run_id, receipt.run_id, `${key} rendered output run_id differs`);
    assert.ok(Array.isArray(measurement.rows), `${key} rendered output rows are missing`);
    assert.deepEqual(measurement.rows[pointerIndex], row, `${key} rendered output does not match its receipt row`);
  }
  assert.deepEqual([...seen].sort(), [...expectedByKey.keys()].sort(), "one or more expected raw receipt rows are missing");
  assert.deepEqual(
    receipt.open_findings,
    observedFindings,
    "raw receipt open findings do not exactly match the failed, measured UI rows"
  );
  const expectedRunStatus = observedFindings.length === 0 ? "passed" : "complete_with_findings";
  assert.equal(receipt.run_status, expectedRunStatus, "raw receipt run status does not match measured row outcomes");
  for (const measurement of measurementDocs.values()) {
    assert.equal(measurement.rows.length, expected.length, "rendered output has a missing or extra row");
  }

  const evidenceFields = [
    "schema_version",
    "run_id",
    "producing_command",
    "started_at",
    "finished_at",
    "run_status",
    "source_file_digests",
    "catalog_snapshot_digest",
    "catalog_revision",
    "fixture_identity",
    "renderer_identity",
    "non_applicable_state_rows",
    "open_findings",
    "rows",
  ];
  for (const field of evidenceFields) {
    assert.deepEqual(evidence[field], receipt[field], `browser evidence ${field} differs from the raw receipt`);
  }
  assert.deepEqual(evidence.claim_limits, claimLimits, "browser evidence claim limits are incomplete");
  assert.equal(evidence.run_status, expectedRunStatus, "browser evidence status differs from measured row outcomes");
  assertValidTimes(evidence.started_at, evidence.finished_at);
  validateRenderedReport(rendered, phase, output, receiptRows, root);
  return [];
}

function validateFullArtifacts({ phaseDir, outputDir, repositoryRoot = repoRoot }) {
  validateBrowserEvidence({ phaseDir, outputDir, repositoryRoot });
  const root = path.resolve(repositoryRoot);
  const phase = path.resolve(phaseDir);
  const catalogBytes = readRequired(path.join(phase, "256.1-CATALOG.json"), "catalog snapshot");
  const catalog = parseJson(catalogBytes, "catalog snapshot");
  const evidence = parseJson(readRequired(path.join(phase, "256.1-BROWSER-EVIDENCE.json"), "browser evidence"), "browser evidence");
  const auditPath = path.join(phase, "256.1-AUDIT.json");
  const audit = parseJson(readRequired(auditPath, "layered UI audit"), auditPath);

  assert.equal(audit.schema_version, 1, "audit schema_version must be 1");
  assert.equal(audit.catalog_revision, catalog.revision, "audit catalog revision differs");
  assert.equal(audit.catalog_snapshot_digest, sha256(catalogBytes), "audit catalog snapshot digest is stale");
  assert.equal(audit.browser_run_id, evidence.run_id, "audit browser run ID differs");
  assert.deepEqual(audit.dimensions, auditDimensions, "audit must declare the six required dimensions in order");
  assert.deepEqual(audit.claim_limits, claimLimits, "audit claim limits are incomplete");
  assert.deepEqual(Object.keys(audit.phase255_evidence_labels || {}).sort(), [...phase255EvidenceLabels].sort(), "audit must preserve the exact Phase 255 evidence labels");
  assert.equal(audit.phase255_evidence_labels["Adopter research"]?.status, "not supplied", "audit must disclose absent adopter research");
  assert.equal(audit.phase255_evidence_labels["Owner / brand direction"]?.status, "present", "audit must retain owner direction as a distinct evidence type");
  assert.equal(audit.phase255_evidence_labels["Current repository behavior"]?.status, "present", "audit must retain repository behavior as a distinct evidence type");
  assert.deepEqual(
    (audit.claims || []).map((claim) => claim.target).sort(),
    [...boundedClaims].sort(),
    "audit must retain each bounded evidence claim"
  );
  for (const claim of boundedClaims) {
    assert.equal(audit.claim_boundaries?.[claim]?.status, "unmeasured", `${claim} must remain unmeasured`);
  }
  assert.ok(Array.isArray(audit.claims), "audit claims must be an array");
  for (const claim of audit.claims) {
    assert.ok(boundedClaims.includes(claim.target), `unsupported audit claim target: ${claim.target}`);
    assert.equal(claim.status, "unmeasured", `${claim.target} cannot be marked as passed by repository or synthetic evidence`);
    assert.ok(["Adopter research", "Owner / brand direction", "Current repository behavior", "Reviewer assessment", "Synthetic demo scenario", "Synthetic Storybook scenario", "Browser measurement"].includes(claim.evidence_type), `unknown evidence label for ${claim.target}`);
  }
  assert.equal(audit.browser_summary?.run_status, evidence.run_status, "audit browser summary status differs");
  assert.equal(audit.browser_summary?.row_count, evidence.rows.length, "audit browser summary row count differs");
  assert.equal(audit.browser_summary?.failed_rows, evidence.open_findings.length, "audit browser summary finding count differs");

  const entryIds = catalog.entries.map((entry) => entry.id).sort();
  assert.deepEqual(Object.keys(audit.entries || {}).sort(), entryIds, "audit catalog entry IDs do not match the catalog");
  for (const entry of catalog.entries) {
    const record = audit.entries[entry.id];
    assert.equal(record.id, entry.id, `audit record ID differs for ${entry.id}`);
    assert.deepEqual(record.state_matrix, entry.state_matrix || [], `audit state matrix differs for ${entry.id}`);
  }
  const sectionKeys = (catalog.rendered_sections || []).map(sectionAuditKey).sort();
  assert.deepEqual(Object.keys(audit.sections || {}).sort(), sectionKeys, "audit rendered section crosswalks do not match the catalog");
  for (const section of catalog.rendered_sections || []) {
    const record = audit.sections[sectionAuditKey(section)];
    assert.equal(record.crosswalk_ref, section.crosswalk_ref, `audit crosswalk differs for ${section.crosswalk_ref}`);
    assert.equal(record.entry_id, section.entry_id, `audit parent entry differs for ${section.crosswalk_ref}`);
    assert.equal(record.locator, section.locator, `audit locator differs for ${section.crosswalk_ref}`);
    assert.deepEqual(record.states, section.states || [], `audit rendered states differ for ${section.crosswalk_ref}`);
  }
  const anchors = catalog.entries.flatMap((entry) => (entry.section_anchors || []).map((anchor) => `${entry.id}::${anchor}`)).sort();
  assert.deepEqual(Object.keys(audit.anchors || {}).sort(), anchors, "audit declared section anchors do not match the catalog");
  assert.equal(audit.coverage?.catalog_entries, entryIds.length, "audit catalog entry count differs");
  assert.equal(audit.coverage?.rendered_sections, sectionKeys.length, "audit rendered section count differs");
  assert.equal(audit.coverage?.declared_anchors, anchors.length, "audit declared anchor count differs");
  assert.equal(audit.coverage?.dimensions_per_record, auditDimensions.length, "audit dimension count differs");
  for (const section of catalog.rendered_sections || []) {
    assert.equal(audit.sections[sectionAuditKey(section)].record_key, sectionAuditKey(section), `audit record key differs for ${section.crosswalk_ref}`);
  }
  for (const anchor of anchors) assert.equal(audit.anchors[anchor].id, anchor, `audit anchor record ID differs for ${anchor}`);

  const browserRows = new Map(evidence.rows.map((row) => [rowKey(row), row]));
  const expectedDigestPaths = expectedAuditSourcePaths(catalog);
  const catalogEntries = new Map(catalog.entries.map((entry) => [entry.id, entry]));
  for (const record of [...Object.values(audit.entries), ...Object.values(audit.sections), ...Object.values(audit.anchors)]) {
    const parent = catalogEntries.get(record.entry_id || record.id);
    assert.ok(parent, `audit record ${record.id} references a missing parent catalog entry`);
    assert.deepEqual(record.parent_state_matrix || record.state_matrix, parent.state_matrix || [], `${record.id} parent state matrix differs from the catalog`);
    assert.deepEqual(
      record.non_applicable_states,
      (parent.state_matrix || []).filter((state) => !state.applicable),
      `${record.id} non-applicable states differ from the catalog`
    );
    validateAuditRecord(record, browserRows, expectedDigestPaths, parent);
  }
  assert.deepEqual(Object.keys(audit.source_file_digests || {}).sort(), [...expectedDigestPaths].sort(), "audit source digest set differs from its catalog and brand evidence");
  for (const [relative, digest] of Object.entries(audit.source_file_digests)) {
    assert.match(digest, /^[a-f0-9]{64}$/, `audit source digest is invalid for ${relative}`);
    const sourcePath = resolveSourcePath(root, relative, `audit source ${relative}`);
    assert.equal(sha256(readRequired(sourcePath, `audit source ${relative}`)), digest, `audit source digest is stale for ${relative}`);
    if (catalog.source_file_digests?.[relative]) {
      assert.equal(digest, catalog.source_file_digests[relative], `audit and catalog source digest differ for ${relative}`);
    }
  }
  return [];
}

function sectionAuditKey(section) {
  return `${section.crosswalk_ref}::${section.locator}`;
}

function expectedAuditSourcePaths(catalog) {
  const paths = new Set([
    "brandbook-v2/BRAND.md",
    "brandbook-v2/brand.json",
    "brandbook-v2/tokens.json",
    ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
    "accrue_admin/assets/css/theme.css",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/lib/accrue_admin/assets.ex",
    "accrue_admin/lib/accrue_admin/layouts.ex",
    "accrue_admin/lib/accrue_admin/components/sidebar.ex",
    "accrue_admin/lib/accrue_admin/dev/storybook.ex",
    "accrue_admin/storybook/_support/preview_brand.ex",
    "accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js",
  ]);
  for (const entry of catalog.entries || []) {
    for (const reference of [...(entry.source_refs || []), ...(entry.evidence || []).flatMap((item) => item.source_refs || [])]) {
      if (reference.path) paths.add(reference.path);
    }
    for (const story of [...(entry.story_refs || []), ...(entry.discovered_story_refs || [])]) paths.add(story);
    for (const state of entry.state_matrix || []) {
      if (state.source) paths.add(state.source);
      if (state.story) paths.add(state.story);
    }
  }
  for (const section of catalog.rendered_sections || []) {
    for (const source of section.source_files || []) paths.add(source);
  }
  return paths;
}

function validateAuditRecord(record, browserRows, expectedDigestPaths, parent) {
  assert.ok(record && typeof record === "object", "audit record must be an object");
  assert.ok(typeof record.id === "string" && record.id.length > 0, "audit record ID is required");
  assert.ok(Array.isArray(record.source_refs) && record.source_refs.length > 0, `${record.id} requires source references`);
  for (const source of record.source_refs) {
    assert.ok(typeof source.path === "string" && source.path.length > 0, `${record.id} has a source reference without a path`);
    assert.ok(expectedDigestPaths.has(source.path), `${record.id} source ${source.path} is not digest-bound`);
    assert.ok(typeof source.locator === "string" && source.locator.length > 0, `${record.id} source ${source.path} lacks a locator`);
    if (source.type) assert.ok([...phase255EvidenceLabels, "Synthetic demo scenario", "Synthetic Storybook scenario", "Phase 255 journey evidence", "Component contract", "Reviewer assessment", "Browser measurement", "Catalog metadata", "Source declaration"].includes(source.type), `${record.id} uses an unknown evidence label ${source.type}`);
  }
  const parentStoryRefs = new Set([...(parent.story_refs || []), ...(parent.discovered_story_refs || [])]);
  const validateStoryRefs = (storyRefs, owner) => {
    assert.ok(Array.isArray(storyRefs) && storyRefs.length > 0, `${owner} requires story references`);
    for (const story of storyRefs) {
      assert.ok(typeof story === "string" && story.length > 0, `${owner} has an invalid story reference`);
      assert.ok(parentStoryRefs.has(story), `${owner} story reference ${story} is not declared by catalog entry ${parent.id}`);
      assert.ok(expectedDigestPaths.has(story), `${owner} story reference ${story} is not digest-bound`);
    }
  };
  validateStoryRefs(record.story_refs, record.id);
  assert.ok(record.dimensions && typeof record.dimensions === "object", `${record.id} dimensions are missing`);
  assert.deepEqual(Object.keys(record.dimensions).sort(), [...auditDimensions].sort(), `${record.id} does not have all six dimensions`);
  for (const [dimension, assessment] of Object.entries(record.dimensions)) {
    assert.ok(typeof assessment.assessment === "string" && assessment.assessment.length > 0, `${record.id}/${dimension} assessment is missing`);
    assert.ok(typeof assessment.evidence_type === "string" && assessment.evidence_type.length > 0, `${record.id}/${dimension} evidence type is missing`);
    assert.ok(typeof assessment.confidence === "string" && assessment.confidence.length > 0, `${record.id}/${dimension} confidence is missing`);
    assert.ok(typeof assessment.rationale === "string" && assessment.rationale.length > 0, `${record.id}/${dimension} rationale is missing`);
    assert.ok(Array.isArray(assessment.source_refs), `${record.id}/${dimension} source references are missing`);
    for (const source of assessment.source_refs) {
      assert.ok(typeof source.path === "string" && expectedDigestPaths.has(source.path), `${record.id}/${dimension} source is not digest-bound`);
      assert.ok(typeof source.locator === "string" && source.locator.length > 0, `${record.id}/${dimension} source locator is missing`);
      if (source.type) assert.ok([...phase255EvidenceLabels, "Synthetic demo scenario", "Synthetic Storybook scenario", "Phase 255 journey evidence", "Component contract", "Reviewer assessment", "Browser measurement", "Catalog metadata", "Source declaration"].includes(source.type), `${record.id}/${dimension} uses an unknown evidence label ${source.type}`);
    }
    validateStoryRefs(assessment.story_refs, `${record.id}/${dimension}`);
    assert.ok(Array.isArray(assessment.unknowns), `${record.id}/${dimension} unknowns are missing`);
    assert.ok(typeof assessment.impact === "string" && assessment.impact.length > 0, `${record.id}/${dimension} impact is missing`);
    assert.ok(typeof assessment.disposition === "string" && assessment.disposition.length > 0, `${record.id}/${dimension} disposition is missing`);
    assert.ok(typeof assessment.validation_trigger === "string" && assessment.validation_trigger.length > 0, `${record.id}/${dimension} validation trigger is missing`);
    assert.ok(["Adopter research", "Owner / brand direction", "Current repository behavior", "Synthetic demo scenario", "Synthetic Storybook scenario", "Phase 255 journey evidence", "Reviewer assessment", "Browser measurement", "Catalog metadata", "Source declaration", "Not applicable"].includes(assessment.evidence_type), `${record.id}/${dimension} has an unknown evidence label`);
    if (assessment.claim) {
      assert.ok(boundedClaims.includes(assessment.claim.target), `${record.id}/${dimension} has an unknown claim target`);
      assert.equal(assessment.claim.status, "unmeasured", `${record.id}/${dimension} makes an unsupported ${assessment.claim.target} pass claim`);
    }
  }
  assert.ok(Array.isArray(record.browser_evidence_locators), `${record.id} browser evidence locators are missing`);
  const parentRows = [...browserRows.values()].filter((row) => row.entry_id === record.entry_id);
  assert.equal(record.browser_evidence_locators.length > 0, parentRows.length > 0, `${record.id} browser locator presence differs from applicable measured states`);
  assert.equal(
    record.browser_evidence_status,
    parentRows.length > 0 ? "measured_parent_entry" : "non_applicable_state_only",
    `${record.id} browser evidence status is inaccurate`
  );
  for (const locator of record.browser_evidence_locators) {
    const key = locator.row_key;
    assert.ok(browserRows.has(key), `${record.id} points to missing browser row ${key}`);
    const row = browserRows.get(key);
    assert.equal(row.entry_id, record.entry_id, `${record.id} browser pointer belongs to another parent entry`);
    assert.equal(locator.path, row.output_locator.path, `${record.id} browser evidence path differs from the measured row`);
    assert.equal(locator.pointer, row.output_locator.pointer, `${record.id} browser evidence pointer differs from the measured row`);
    assert.equal(locator.scope, "parent-entry measurement; not a section-specific comprehension measure", `${record.id} overstates its browser evidence scope`);
  }
}

function expectedRows(catalog) {
  const pairs = [];
  for (const entry of catalog.entries) {
    const applicable = new Map();
    for (const state of entry.state_matrix || []) {
      if (state.applicable && !applicable.has(state.name)) applicable.set(state.name, state);
    }
    for (const state of applicable.keys()) {
      for (const theme of themes) {
        for (const width of widths) {
          pairs.push({
            entry_id: entry.id,
            tier: entry.tier,
            state,
            theme,
            width,
            source_refs: entry.source_refs || [],
          });
        }
      }
    }
  }
  return pairs.sort((a, b) => rowKey(a).localeCompare(rowKey(b)));
}

function expectedNonApplicableRows(catalog) {
  const rows = [];
  for (const entry of catalog.entries) {
    for (const state of entry.state_matrix || []) {
      if (!state.applicable) {
        const row = { entry_id: entry.id, state: state.name, reason: state.reason, source: state.source };
        if (state.story !== undefined) row.story = state.story;
        rows.push(row);
      }
    }
  }
  return rows.sort((a, b) => canonical(a).localeCompare(canonical(b)));
}

function expectedSourcePaths(catalog, root) {
  const paths = new Set([
    ...Object.keys(catalog.source_file_digests || {}),
    "accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js",
    "accrue_admin/e2e/phase200-storybook-helpers.js",
    "accrue_admin/assets/js/storybook_hooks.js",
    "accrue_admin/deps/phoenix_storybook/lib/phoenix_storybook/templates/layout/root.html.heex",
    "accrue_admin/mix.lock",
    "accrue_admin/package-lock.json",
    "accrue_admin/priv/static/storybook.css",
    "accrue_admin/priv/static/storybook.js",
    "accrue_admin/test/support/admin_catalog_test_fixtures.ex",
    "accrue_admin/test/support/admin_catalog_router_fixtures.ex",
    "accrue_admin/test/support/e2e_fixtures.ex",
    "accrue_admin/test/support/e2e_plug.ex",
    "storybook/_support/admin_catalog_story.ex",
    "storybook/_support/subscription_page_scenarios.ex",
  ]);
  for (const entry of catalog.entries || []) {
    for (const reference of [...(entry.source_refs || []), ...(entry.evidence || []).flatMap((item) => item.source_refs || [])]) {
      if (reference.path) paths.add(reference.path);
    }
    for (const story of [...(entry.story_refs || []), ...(entry.discovered_story_refs || [])]) paths.add(story);
    for (const state of entry.state_matrix || []) {
      if (state.source) paths.add(state.source);
      if (state.story) paths.add(state.story);
    }
  }
  const appSupportDir = path.join(root, "accrue_admin", "storybook", "_support");
  const supportDir = fs.existsSync(appSupportDir) ? appSupportDir : path.join(root, "storybook", "_support");
  assert.ok(fs.existsSync(supportDir), "Storybook support source directory is missing");
  for (const name of fs.readdirSync(supportDir)) {
    if (/^admin_catalog_.*scenarios\.ex$/.test(name)) paths.add(path.posix.join("storybook", "_support", name));
  }
  return [...paths].sort();
}

function assertCompleteRowOutcome(row, expected) {
  const key = rowKey(row);
  assert.ok(["passed", "failed"].includes(row.result), `${key} result must be passed or failed`);
  const measured = row.measured_property;
  assert.ok(measured && typeof measured === "object", `${key} measured properties are missing`);
  assert.equal(measured.rendered, true, `${key} rendered content is absent`);
  const geometry = measured.geometry;
  assert.ok(geometry && geometry.marker, `${key} geometry or catalog marker is absent`);
  assert.equal(geometry.marker.entry_id, expected.entry_id, `${key} marker entry ID differs`);
  assert.equal(geometry.marker.state, expected.state, `${key} marker state differs`);
  assert.equal(geometry.marker.tier, expected.tier, `${key} marker tier differs`);
  assert.ok(geometry.rendered_text_chars > 0, `${key} has no visible text`);
  for (const field of ["container_width", "container_overflow_px", "viewport_overflow_px", "viewport_width", "hostile_markup_nodes"]) {
    assert.ok(Number.isFinite(geometry[field]), `${key} geometry ${field} is missing`);
  }
  assert.equal(typeof geometry.marker_outside_container, "boolean", `${key} marker containment measurement is missing`);
  assert.ok(Array.isArray(geometry.controls), `${key} control measurements are missing`);
  assert.equal(geometry.hostile_markup_nodes, 0, `${key} contains executable or embedded markup`);
  assert.equal(geometry.viewport_width, expectedViewportWidth(row.width), `${key} measured the wrong viewport width`);
  if (row.width === "embedded-320") assert.ok(geometry.container_width <= 321, `${key} embedded container exceeds 321px`);
  if (row.width === "embedded-321") assert.ok(geometry.container_width >= 320 && geometry.container_width <= 322, `${key} embedded container misses 321px boundary`);
  assert.ok(Array.isArray(measured.axe_critical_serious), `${key} axe result is missing`);
  const blockingAxeViolations = measured.axe_critical_serious.map((violation) => ({ id: violation?.id, impact: violation?.impact }));
  for (const violation of blockingAxeViolations) {
    assert.ok(typeof violation.id === "string" && violation.id.length > 0, `${key} measured Axe violation ID is missing`);
    assert.ok(typeof violation.impact === "string" && violation.impact.length > 0, `${key} measured Axe violation impact is missing`);
  }
  assert.ok(measured.keyboard && typeof measured.keyboard.applicable === "boolean", `${key} keyboard evidence is missing`);
  assert.equal(typeof measured.keyboard.target_active, "boolean", `${key} keyboard target assertion is missing`);
  assert.equal(typeof measured.keyboard.focus_visible, "boolean", `${key} visible focus measurement is missing`);
  assert.equal(typeof measured.keyboard.accessible_name, "string", `${key} computed accessible name is missing`);
  assert.deepEqual(measured.claim_limits, claimLimits, `${key} claim limits are incomplete`);

  const missingControlNames = (geometry.controls || []).filter((control) => !control.name && !control.disabled);
  const hasUiFinding =
    geometry.container_overflow_px > 1 ||
    geometry.viewport_overflow_px > 1 ||
    geometry.marker_outside_container === true ||
    missingControlNames.length > 0 ||
    blockingAxeViolations.length > 0 ||
    (measured.keyboard.applicable &&
      (!measured.keyboard.target_active || !measured.keyboard.focus_visible || !measured.keyboard.accessible_name));

  if (row.result === "passed") {
    assert.equal(row.error, "", `${key} passing row has a recorded error`);
    assert.equal(hasUiFinding, false, `${key} hides a measured UI finding behind a passed result`);
    return;
  }

  assert.ok(hasUiFinding, `${key} failed without a measured UI finding`);
  assert.ok(typeof row.error === "string" && row.error.length > 0, `${key} failed without an explanation`);
  let failure;
  try {
    failure = JSON.parse(row.error);
  } catch (error) {
    throw new Error(`${key} failed without a structured measured finding: ${error.message}`);
  }
  assert.deepEqual(failure.geometry, geometry, `${key} finding geometry differs from measured geometry`);
  assert.deepEqual(failure.missingControlNames, missingControlNames, `${key} missing control names differ from the measured controls`);
  assert.deepEqual(failure.keyboard, measured.keyboard, `${key} keyboard finding differs from measured keyboard evidence`);
  assert.deepEqual(failure.blockingAxeViolations, blockingAxeViolations, `${key} Axe finding IDs or impacts differ from measured results`);
}

function expectedViewportWidth(width) {
  if (width === "viewport-320") return 320;
  if (width === "viewport-321") return 321;
  return 1280;
}

function assertNativeFolders(routes, catalog) {
  const tiers = { Primitive: "components", Pattern: "groups", Area: "areas", Screen: "pages", Flow: "flows" };
  assert.ok(routes && typeof routes === "object", "native Storybook folder routes are missing");
  for (const [tier, folder] of Object.entries(tiers)) {
    const nav = routes[tier];
    assert.ok(nav, `native ${tier} folder navigation is missing`);
    assert.equal(nav.folder, folder, `native ${tier} source folder differs`);
    assert.equal(nav.label, tier, `native ${tier} label differs`);
    assert.equal(nav.navigation_root, "/billing/dev/storybook", `native ${tier} navigation root differs`);
    assert.equal(nav.linked_from_root, true, `native ${tier} folder is not present in root navigation`);

    const expectedRoutes = new Set();
    for (const entry of catalog.entries.filter((item) => item.tier === tier)) {
      const references = [...(entry.story_refs || []), ...(entry.discovered_story_refs || [])];
      for (const reference of references) {
        if (!reference.startsWith(`storybook/${folder}/`)) continue;
        expectedRoutes.add(`/billing/dev/storybook/${reference.slice("storybook/".length).replace(/\.story\.exs$/, "")}`);
      }
    }
    const expected = [...expectedRoutes].sort();
    assert.ok(Array.isArray(nav.required_story_routes), `native ${tier} required routes are missing`);
    assert.equal(
      new Set(nav.required_story_routes).size,
      nav.required_story_routes.length,
      `native ${tier} required routes contain duplicates`
    );
    assert.deepEqual(
      [...nav.required_story_routes].sort(),
      expected,
      `native ${tier} required routes differ from the catalog`
    );
    assert.ok(Array.isArray(nav.story_routes), `native ${tier} visible story links are missing`);
    assert.equal(new Set(nav.story_routes).size, nav.story_routes.length, `native ${tier} story links contain duplicates`);
    for (const storyRoute of nav.story_routes) {
      assert.ok(storyRoute.startsWith(`/billing/dev/storybook/${folder}/`), `native ${tier} story route escapes its folder`);
    }
    for (const storyRoute of expected) {
      assert.ok(nav.story_routes.includes(storyRoute), `native ${tier} navigation omits ${storyRoute}`);
    }
  }
}

function validateRenderedReport(markdown, phaseDir, outputDir, rows, repositoryRoot) {
  for (const limit of claimLimits) assert.ok(markdown.includes(limit), `rendered report omits claim limit: ${limit}`);
  const lines = markdown.split(/\r?\n/);
  const tableRows = [];
  for (const line of lines) {
    const match = /^\|\s*`([^`]+)`\s*\|\s*(passed|failed|incomplete)\s*\|\s*\[browser output\]\(([^)]+)\)\s*\|$/.exec(line);
    if (match) tableRows.push({ key: match[1], result: match[2], href: match[3] });
  }
  assert.equal(tableRows.length, rows.length, "rendered report row count differs from raw receipt");
  const seen = new Set();
  for (const [index, row] of rows.entries()) {
    const key = rowKey(row);
    const renderedRow = tableRows[index];
    const locator = row.output_locator;
    assert.ok(locator && typeof locator.path === "string" && typeof locator.pointer === "string", `${key} raw output locator is missing`);
    const expectedHref = `${path.relative(phaseDir, path.join(outputDir, locator.path)).split(path.sep).join("/")}#${locator.pointer}`;
    assert.equal(renderedRow.key, key, `rendered report order or identity differs at row ${index}`);
    assert.equal(renderedRow.result, row.result, `${key} readable outcome differs from raw receipt`);
    assert.equal(renderedRow.href, expectedHref, `${key} output link differs from raw locator`);
    assert.ok(!seen.has(key), `rendered report duplicates ${key}`);
    seen.add(key);
    const linkedFile = renderedRow.href.split("#")[0];
    const resolvedLink = path.resolve(phaseDir, linkedFile);
    safeResolve(repositoryRoot, path.relative(repositoryRoot, resolvedLink), `${key} rendered report link`);
    assert.equal(resolvedLink, path.join(outputDir, locator.path), `${key} report link is outside the run output`);
  }
}

function assertValidTimes(startedAt, finishedAt) {
  const start = Date.parse(startedAt);
  const finish = Date.parse(finishedAt);
  assert.ok(Number.isFinite(start), "run started_at is not a valid timestamp");
  assert.ok(Number.isFinite(finish), "run finished_at is not a valid timestamp");
  assert.ok(finish >= start, "run finished_at precedes started_at");
}

function requireRows(value, label) {
  assert.ok(Array.isArray(value), `${label} rows must be an array`);
  return value;
}

function requireStringArray(value, label) {
  assert.ok(Array.isArray(value) && value.every((entry) => typeof entry === "string"), `${label} must be a string array`);
  return value;
}

function rowKey(row) {
  return [row.entry_id, row.state, row.theme, row.width].join("/");
}

function canonical(value) {
  if (Array.isArray(value)) return `[${value.map(canonical).join(",")}]`;
  if (value && typeof value === "object") {
    return `{${Object.keys(value)
      .sort()
      .map((key) => `${JSON.stringify(key)}:${canonical(value[key])}`)
      .join(",")}}`;
  }
  return JSON.stringify(value);
}

function assertInside(root, target, label) {
  const relative = path.relative(root, target);
  assert.ok(relative === "" || (relative !== ".." && !relative.startsWith(`..${path.sep}`) && !path.isAbsolute(relative)), `${label} escapes repository root`);
}

function safeResolve(root, relative, label) {
  assert.ok(typeof relative === "string" && relative.length > 0, `${label} path is empty`);
  assert.ok(!path.isAbsolute(relative), `${label} path must be relative`);
  const absolute = path.resolve(root, relative);
  assertInside(root, absolute, label);
  if (fs.existsSync(absolute)) {
    const realRoot = fs.realpathSync(root);
    const realTarget = fs.realpathSync(absolute);
    assertInside(realRoot, realTarget, `${label} resolved path`);
  }
  return absolute;
}

function resolveSourcePath(root, relative, label) {
  const direct = safeResolve(root, relative, label);
  if (fs.existsSync(direct)) return direct;
  const appRelative = path.posix.join("accrue_admin", relative);
  const appPath = safeResolve(root, appRelative, label);
  return fs.existsSync(appPath) ? appPath : direct;
}

function readRequired(filePath, label) {
  assert.ok(fs.existsSync(filePath) && fs.statSync(filePath).isFile(), `${label} is missing: ${filePath}`);
  return fs.readFileSync(filePath);
}

function parseJson(bytes, label) {
  try {
    return JSON.parse(bytes.toString("utf8"));
  } catch (error) {
    throw new Error(`${label} is not valid JSON: ${error.message}`);
  }
}

function sha256(value) {
  return crypto.createHash("sha256").update(value).digest("hex");
}

function writeJson(filePath, value) {
  fs.writeFileSync(filePath, `${JSON.stringify(value, null, 2)}\n`);
}

function writeExclusive(filePath, bytes) {
  fs.writeFileSync(filePath, bytes, { flag: "wx", mode: 0o600 });
}

function writeExclusivePair(outputs) {
  for (const [filePath] of outputs) {
    try {
      fs.lstatSync(filePath);
    } catch (error) {
      if (error.code === "ENOENT") continue;
      throw error;
    }
    throw new Error(`refusing to replace existing browser evidence output: ${filePath}`);
  }

  const created = [];
  try {
    for (const [filePath, bytes] of outputs) {
      const item = { filePath, opened: false, identity: null };
      created.push(item);
      let descriptor;
      let operationError = null;
      try {
        descriptor = fs.openSync(filePath, "wx", 0o600);
        item.opened = true;
        const identity = fs.fstatSync(descriptor);
        item.identity = { dev: identity.dev, ino: identity.ino };
        fs.writeFileSync(descriptor, bytes);
      } catch (error) {
        operationError = error;
      } finally {
        if (descriptor !== undefined) {
          try {
            fs.closeSync(descriptor);
          } catch (closeError) {
            operationError = operationError
              ? new AggregateError([operationError, closeError], `browser evidence output descriptor could not be closed: ${filePath}`)
              : closeError;
          }
        }
      }
      if (operationError) throw operationError;
    }
  } catch (error) {
    const cleanupErrors = [];
    for (const item of created.reverse()) {
      if (!item.opened) continue;
      if (!item.identity) {
        cleanupErrors.push(new Error(`partial browser evidence output identity could not be verified; left in place for safety: ${item.filePath}`));
        continue;
      }
      try {
        const current = fs.lstatSync(item.filePath);
        if (!current.isFile() || current.dev !== item.identity.dev || current.ino !== item.identity.ino) {
          throw new Error(`partial browser evidence output changed before cleanup: ${item.filePath}`);
        }
        fs.unlinkSync(item.filePath);
      } catch (cleanupError) {
        if (cleanupError.code !== "ENOENT") cleanupErrors.push(cleanupError);
      }
    }
    if (cleanupErrors.length > 0) {
      throw new AggregateError([error, ...cleanupErrors], "browser evidence output pair failed and partial-file cleanup was incomplete");
    }
    throw error;
  }
}

function recordBrowserEvidence(phaseDir, outputDir) {
  const receiptPath = path.join(outputDir, "admin-catalog-browser-receipt.json");
  const receipt = parseJson(readRequired(receiptPath, "raw browser receipt"), receiptPath);
  const evidence = {
    schema_version: receipt.schema_version,
    run_id: receipt.run_id,
    producing_command: receipt.producing_command,
    started_at: receipt.started_at,
    finished_at: receipt.finished_at,
    run_status: receipt.run_status,
    source_file_digests: receipt.source_file_digests,
    catalog_snapshot_digest: receipt.catalog_snapshot_digest,
    catalog_revision: receipt.catalog_revision,
    fixture_identity: receipt.fixture_identity,
    renderer_identity: receipt.renderer_identity,
    claim_limits: claimLimits,
    non_applicable_state_rows: receipt.non_applicable_state_rows,
    open_findings: receipt.open_findings,
    rows: receipt.rows,
  };
  const evidencePath = path.join(phaseDir, "256.1-BROWSER-EVIDENCE.json");

  const sourceRows = Object.entries(receipt.source_file_digests || {})
    .sort(([left], [right]) => left.localeCompare(right))
    .map(([sourcePath, digest]) => `| \`${sourcePath}\` | \`${digest}\` |`)
    .join("\n");
  const caseRows = (receipt.rows || [])
    .map((row) => {
      const locator = row.output_locator || {};
      const href = `${path.relative(phaseDir, path.join(outputDir, locator.path || "")).split(path.sep).join("/")}#${locator.pointer || ""}`;
      return `| \`${rowKey(row)}\` | ${row.result || "incomplete"} | [browser output](${href}) |`;
    })
    .join("\n");
  const markdown = [
    "# Rendered browser evidence",
    "",
    `- Run ID: \`${receipt.run_id || "missing"}\``,
    `- Result: \`${receipt.run_status || "incomplete"}\``,
    `- Producing command: \`${receipt.producing_command || "missing"}\``,
    `- Started: \`${receipt.started_at || "missing"}\``,
    `- Finished: \`${receipt.finished_at || "missing"}\``,
    `- Catalog revision: \`${receipt.catalog_revision || "missing"}\``,
    `- Catalog SHA-256: \`${receipt.catalog_snapshot_digest || "missing"}\``,
    "",
    "## Source digests",
    "",
    "| Source path | SHA-256 |",
    "| --- | --- |",
    sourceRows,
    "",
    "## Claim limits",
    "",
    ...claimLimits.map((limit) => `- ${limit}`),
    "",
    "## Catalog cases",
    "",
    "| Case | Result | Output |",
    "| --- | --- | --- |",
    caseRows,
    "",
  ].join("\n");
  const renderedPath = path.join(phaseDir, "256.1-RENDERED-EVIDENCE.md");
  writeExclusivePair([
    [evidencePath, `${JSON.stringify(evidence, null, 2)}\n`],
    [renderedPath, markdown],
  ]);
}

function createFixture() {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), "admin-catalog-verifier-"));
  const phaseDir = path.join(root, "phase");
  const outputDir = path.join(root, "playwright-output");
  fs.mkdirSync(phaseDir, { recursive: true });
  fs.mkdirSync(outputDir, { recursive: true });

  const sourcePath = "fixture/source.ex";
  const sourceContents = new Map([
    [sourcePath, "source bytes\n"],
    ["storybook/pages/fixture.story.exs", "fixture story\n"],
    ["storybook/pages/fixture-extra.story.exs", "fixture extra story\n"],
    ["accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js", "fixture spec\n"],
    ["accrue_admin/e2e/phase200-storybook-helpers.js", "fixture helpers\n"],
    ["accrue_admin/assets/js/storybook_hooks.js", "fixture Storybook hooks\n"],
    ["accrue_admin/deps/phoenix_storybook/lib/phoenix_storybook/templates/layout/root.html.heex", "fixture Storybook root layout\n"],
    ["accrue_admin/mix.lock", "fixture Mix lock\n"],
    ["accrue_admin/package-lock.json", "fixture package lock\n"],
    ["accrue_admin/priv/static/storybook.css", "fixture Storybook stylesheet\n"],
    ["accrue_admin/priv/static/storybook.js", "fixture Storybook hooks bundle\n"],
    ["accrue_admin/test/support/admin_catalog_test_fixtures.ex", "fixture catalog seed\n"],
    ["accrue_admin/test/support/admin_catalog_router_fixtures.ex", "fixture routers\n"],
    ["accrue_admin/test/support/e2e_fixtures.ex", "fixture E2E fixtures\n"],
    ["accrue_admin/test/support/e2e_plug.ex", "fixture E2E plug\n"],
    ["storybook/_support/admin_catalog_story.ex", "fixture renderer\n"],
    ["storybook/_support/subscription_page_scenarios.ex", "fixture subscription scenarios\n"],
    ["storybook/_support/admin_catalog_fixture_scenarios.ex", "fixture scenario\n"],
  ]);
  for (const [relative, contents] of sourceContents) {
    const sourceFile = relative.startsWith("storybook/_support/")
      ? path.join(root, "accrue_admin", relative)
      : path.join(root, relative);
    fs.mkdirSync(path.dirname(sourceFile), { recursive: true });
    fs.writeFileSync(sourceFile, contents);
  }
  const sourceFile = path.join(root, sourcePath);
  const sourceDigests = Object.fromEntries(
    [...sourceContents.keys()]
      .sort()
      .map((relative) => [relative, sha256(fs.readFileSync(resolveSourcePath(root, relative, `fixture source ${relative}`)))])
  );
  const catalog = {
    schema_version: 1,
    revision: "fixture-revision",
    source_file_digests: { [sourcePath]: sourceDigests[sourcePath] },
    entries: [
      {
        id: "screen-fixture",
        tier: "Screen",
        state_matrix: [
          { name: "ready", applicable: true, source: sourcePath, story: "storybook/pages/fixture.story.exs" },
          { name: "empty", applicable: false, reason: "No source-backed empty state", source: sourcePath },
          { name: "unknown", applicable: false, reason: "No source-backed unknown state", source: sourcePath },
        ],
        source_refs: [{ path: sourcePath }],
        story_refs: ["storybook/pages/fixture-extra.story.exs", "storybook/pages/fixture.story.exs"],
      },
    ],
  };
  const catalogBytes = Buffer.from(`${JSON.stringify(catalog, null, 2)}\n`);
  fs.writeFileSync(path.join(phaseDir, "256.1-CATALOG.json"), catalogBytes);

  const runId = "fixture-run-id";
  const measurementName = "admin-catalog-rendered-cases.json";
  const receiptRows = [];
  for (const theme of themes) {
    for (const width of widths) {
      const index = receiptRows.length;
      receiptRows.push({
        entry_id: "screen-fixture",
        tier: "Screen",
        state: "ready",
        theme,
        width,
        source_refs: [{ path: sourcePath }],
        measured_property: {
          rendered: true,
          geometry: {
            marker: { entry_id: "screen-fixture", state: "ready", tier: "Screen" },
            rendered_text_chars: 32,
            viewport_width: expectedViewportWidth(width),
            container_width: width === "embedded-320" ? 320 : width === "embedded-321" ? 321 : 1280,
            container_overflow_px: 0,
            viewport_overflow_px: 0,
            marker_outside_container: false,
            controls: [{ tag: "a", name: "Fixture control", disabled: false }],
            hostile_markup_nodes: 0,
          },
          keyboard: { applicable: true, target_active: true, focus_visible: true, accessible_name: "Fixture" },
          axe_critical_serious: [],
          claim_limits: claimLimits,
        },
        result: "passed",
        error: "",
        output_locator: { path: measurementName, pointer: `/rows/${index}` },
      });
    }
  }
  const measurementDoc = { schema_version: 1, run_id: runId, rows: receiptRows };
  writeJson(path.join(outputDir, measurementName), measurementDoc);
  const startedAt = "2026-11-07T15:00:00.000Z";
  const finishedAt = "2026-11-07T15:00:15.000Z";
  const receipt = {
    schema_version: 1,
    run_id: runId,
    producing_command: "npm run phase200:storybook",
    started_at: startedAt,
    finished_at: finishedAt,
    run_status: "passed",
    source_file_digests: sourceDigests,
    catalog_snapshot_digest: sha256(catalogBytes),
    catalog_revision: catalog.revision,
    fixture_identity: {
      type: "deterministic synthetic Storybook scenarios",
      source_paths: Object.keys(sourceDigests)
        .filter((relative) => /scenario/i.test(relative) || relative.endsWith("admin_catalog_test_fixtures.ex"))
        .sort(),
    },
    renderer_identity: {
      module: "AccrueAdmin.Storybook.AdminCatalogStory",
      entrypoint: "render/1",
      path: "storybook/_support/admin_catalog_story.ex",
      sha256: sourceDigests["storybook/_support/admin_catalog_story.ex"],
    },
    native_folder_routes: {
      Primitive: { folder: "components", label: "Primitive", navigation_root: "/billing/dev/storybook", linked_from_root: true, story_routes: [], required_story_routes: [] },
      Pattern: { folder: "groups", label: "Pattern", navigation_root: "/billing/dev/storybook", linked_from_root: true, story_routes: [], required_story_routes: [] },
      Area: { folder: "areas", label: "Area", navigation_root: "/billing/dev/storybook", linked_from_root: true, story_routes: [], required_story_routes: [] },
      Screen: {
        folder: "pages",
        label: "Screen",
        navigation_root: "/billing/dev/storybook",
        linked_from_root: true,
        story_routes: ["/billing/dev/storybook/pages/fixture", "/billing/dev/storybook/pages/fixture-extra"],
        required_story_routes: ["/billing/dev/storybook/pages/fixture-extra", "/billing/dev/storybook/pages/fixture"],
      },
      Flow: { folder: "flows", label: "Flow", navigation_root: "/billing/dev/storybook", linked_from_root: true, story_routes: [], required_story_routes: [] },
    },
    expected_case_count: receiptRows.length,
    non_applicable_state_rows: [
      { entry_id: "screen-fixture", state: "empty", reason: "No source-backed empty state", source: sourcePath },
      { entry_id: "screen-fixture", state: "unknown", reason: "No source-backed unknown state", source: sourcePath },
    ],
    open_findings: [],
    rows: receiptRows,
    output_files: [measurementName],
    failures: [],
  };
  writeJson(path.join(outputDir, "admin-catalog-browser-receipt.json"), receipt);

  const evidence = {
    schema_version: 1,
    run_id: runId,
    producing_command: receipt.producing_command,
    started_at: startedAt,
    finished_at: finishedAt,
    run_status: "passed",
    source_file_digests: receipt.source_file_digests,
    catalog_snapshot_digest: receipt.catalog_snapshot_digest,
    catalog_revision: catalog.revision,
    fixture_identity: receipt.fixture_identity,
    renderer_identity: receipt.renderer_identity,
    claim_limits: claimLimits,
    non_applicable_state_rows: receipt.non_applicable_state_rows,
    open_findings: receipt.open_findings,
    rows: receiptRows,
  };
  writeJson(path.join(phaseDir, "256.1-BROWSER-EVIDENCE.json"), evidence);
  const renderedRows = receiptRows
    .map((row) => {
      const key = [row.entry_id, row.state, row.theme, row.width].join("/");
      const href = `${path.relative(phaseDir, path.join(outputDir, row.output_locator.path)).split(path.sep).join("/")}#${row.output_locator.pointer}`;
      return `| \`${key}\` | ${row.result} | [browser output](${href}) |`;
    })
    .join("\n");
  fs.writeFileSync(
    path.join(phaseDir, "256.1-RENDERED-EVIDENCE.md"),
    `# Rendered browser evidence\n\n${claimLimits.map((limit) => `- ${limit}`).join("\n")}\n\n| Case | Result | Output |\n| --- | --- | --- |\n${renderedRows}\n`
  );

  return { root, repositoryRoot: root, phaseDir, outputDir, sourceFile, receiptRows };
}

function expectRejected(name, action) {
  assert.throws(action, undefined, `${name} should be rejected`);
}

function runSelfTests() {
  const fixture = createFixture();
  try {
    {
      const transactionFixture = createFixture();
      const evidencePath = path.join(transactionFixture.phaseDir, "256.1-BROWSER-EVIDENCE.json");
      const renderedPath = path.join(transactionFixture.phaseDir, "256.1-RENDERED-EVIDENCE.md");
      const originalOpenSync = fs.openSync;
      const originalWriteFileSync = fs.writeFileSync;
      const originalFstatSync = fs.fstatSync;
      const originalCloseSync = fs.closeSync;
      const openedPaths = new Map();
      try {
        fs.rmSync(evidencePath, { force: true });
        fs.rmSync(renderedPath, { force: true });
        try {
          fs.openSync = function (filePath, ...args) {
            const descriptor = originalOpenSync.call(fs, filePath, ...args);
            openedPaths.set(descriptor, path.resolve(filePath));
            return descriptor;
          };
          fs.writeFileSync = function (file, ...args) {
            if (typeof file === "number" && openedPaths.get(file) === renderedPath) {
              throw new Error("simulated rendered evidence write failure");
            }
            return originalWriteFileSync.call(fs, file, ...args);
          };
          assert.throws(() => recordBrowserEvidence(transactionFixture.phaseDir, transactionFixture.outputDir), /simulated rendered evidence write failure/);
        } finally {
          fs.openSync = originalOpenSync;
          fs.writeFileSync = originalWriteFileSync;
        }
        assert.equal(fs.existsSync(evidencePath), false, "failed second output left browser evidence JSON behind");
        assert.equal(fs.existsSync(renderedPath), false, "failed second output left rendered evidence behind");

        fs.writeFileSync(renderedPath, "pre-existing rendered evidence\n");
        assert.throws(() => recordBrowserEvidence(transactionFixture.phaseDir, transactionFixture.outputDir), /refusing to replace existing browser evidence output/);
        assert.equal(fs.existsSync(evidencePath), false, "existing second output allowed a partial JSON artifact");
        assert.equal(fs.readFileSync(renderedPath, "utf8"), "pre-existing rendered evidence\n", "existing rendered evidence was changed");

        fs.rmSync(renderedPath);
        let firstDescriptor = null;
        let firstDescriptorClosed = false;
        let identityFailure;
        try {
          fs.openSync = function (filePath, ...args) {
            const descriptor = originalOpenSync.call(fs, filePath, ...args);
            if (path.resolve(filePath) === evidencePath) firstDescriptor = descriptor;
            return descriptor;
          };
          fs.fstatSync = function (descriptor, ...args) {
            if (descriptor === firstDescriptor) throw new Error("simulated file identity lookup failure");
            return originalFstatSync.call(fs, descriptor, ...args);
          };
          fs.closeSync = function (descriptor, ...args) {
            if (descriptor === firstDescriptor) firstDescriptorClosed = true;
            return originalCloseSync.call(fs, descriptor, ...args);
          };
          try {
            recordBrowserEvidence(transactionFixture.phaseDir, transactionFixture.outputDir);
          } catch (error) {
            identityFailure = error;
          }
        } finally {
          fs.openSync = originalOpenSync;
          fs.fstatSync = originalFstatSync;
          fs.closeSync = originalCloseSync;
        }
        assert.ok(identityFailure instanceof AggregateError, "identity lookup failure should report incomplete cleanup");
        assert.ok(identityFailure.errors.some((error) => /identity could not be verified/.test(error.message)), "identity lookup failure should explain why the partial file remains");
        assert.equal(firstDescriptorClosed, true, "identity lookup failure left the output descriptor open");
        assert.equal(fs.existsSync(evidencePath), true, "unverified partial output should remain rather than unlinking without identity proof");
        assert.equal(fs.existsSync(renderedPath), false, "second output should not be created after identity lookup failure");
      } finally {
        fs.openSync = originalOpenSync;
        fs.writeFileSync = originalWriteFileSync;
        fs.fstatSync = originalFstatSync;
        fs.closeSync = originalCloseSync;
        fs.rmSync(transactionFixture.root, { recursive: true, force: true });
      }
    }

    const validErrors = validateBrowserEvidence(fixture);
    assert.equal(validErrors.length, 0, "valid evidence fixture should pass");
    const auditPath = path.join(fixture.phaseDir, "256.1-AUDIT.json");
    const audit = createAuditFixture(fixture);
    writeJson(auditPath, audit);
    assert.equal(validateFullArtifacts(fixture).length, 0, "valid complete artifact fixture should pass");

    {
      const receiptPath = path.join(fixture.outputDir, "admin-catalog-browser-receipt.json");
      const measurementPath = path.join(fixture.outputDir, "admin-catalog-rendered-cases.json");
      const originalReceipt = parseJson(readRequired(receiptPath, "self-test receipt"), "self-test receipt");
      const originalMeasurement = parseJson(readRequired(measurementPath, "self-test measurements"), "self-test measurements");
      const findingReceipt = structuredClone(originalReceipt);
      const findingMeasurement = structuredClone(originalMeasurement);
      findingReceipt.producing_command = "node scripts/dev/phase252_lab.mjs browser --lane admin-test -- e2e/admin-storybook-a11y-phase200.spec.js --project=chromium-desktop --workers=1 --grep 'high-volume catalog matrix' --output=../evidence/checks/browser-runner --reporter=json";
      const findingRow = findingReceipt.rows[0];
      findingRow.result = "failed";
      findingRow.measured_property.geometry.container_overflow_px = 2;
      findingRow.error = JSON.stringify({
        geometry: findingRow.measured_property.geometry,
        missingControlNames: [],
        keyboard: findingRow.measured_property.keyboard,
        blockingAxeViolations: [],
      });
      findingReceipt.run_status = "complete_with_findings";
      findingReceipt.open_findings = [{
        row_key: rowKey(findingRow),
        error: findingRow.error,
        output_locator: findingRow.output_locator,
      }];
      findingMeasurement.rows[0] = structuredClone(findingRow);
      writeJson(measurementPath, findingMeasurement);
      writeJson(receiptPath, findingReceipt);
      fs.rmSync(path.join(fixture.phaseDir, "256.1-BROWSER-EVIDENCE.json"));
      fs.rmSync(path.join(fixture.phaseDir, "256.1-RENDERED-EVIDENCE.md"));
      recordBrowserEvidence(fixture.phaseDir, fixture.outputDir);
      const findingAudit = createAuditFixture(fixture);
      writeJson(auditPath, findingAudit);
      assert.equal(validateFullArtifacts(fixture).length, 0, "complete finding evidence should pass the recorder and full consumer");

      const axeFindingReceipt = structuredClone(originalReceipt);
      const axeFindingMeasurement = structuredClone(originalMeasurement);
      const axeFindingRow = axeFindingReceipt.rows[0];
      const blockingAxeViolations = [{ id: "link-name", impact: "serious" }];
      axeFindingRow.result = "failed";
      axeFindingRow.measured_property.axe_critical_serious = structuredClone(blockingAxeViolations);
      axeFindingRow.error = JSON.stringify({
        geometry: axeFindingRow.measured_property.geometry,
        missingControlNames: [],
        keyboard: axeFindingRow.measured_property.keyboard,
        blockingAxeViolations,
      });
      axeFindingReceipt.run_status = "complete_with_findings";
      axeFindingReceipt.open_findings = [{
        row_key: rowKey(axeFindingRow),
        error: axeFindingRow.error,
        output_locator: axeFindingRow.output_locator,
      }];
      axeFindingMeasurement.rows[0] = structuredClone(axeFindingRow);
      writeJson(measurementPath, axeFindingMeasurement);
      writeJson(receiptPath, axeFindingReceipt);
      fs.rmSync(path.join(fixture.phaseDir, "256.1-BROWSER-EVIDENCE.json"));
      fs.rmSync(path.join(fixture.phaseDir, "256.1-RENDERED-EVIDENCE.md"));
      recordBrowserEvidence(fixture.phaseDir, fixture.outputDir);
      writeJson(auditPath, createAuditFixture(fixture));
      assert.equal(validateFullArtifacts(fixture).length, 0, "complete Axe finding evidence should pass with its measured violation retained");

      const mismatchedAxeErrorReceipt = structuredClone(axeFindingReceipt);
      mismatchedAxeErrorReceipt.rows[0].error = JSON.stringify({
        geometry: mismatchedAxeErrorReceipt.rows[0].measured_property.geometry,
        missingControlNames: [],
        keyboard: mismatchedAxeErrorReceipt.rows[0].measured_property.keyboard,
        blockingAxeViolations: [{ id: "label", impact: "serious" }],
      });
      mismatchedAxeErrorReceipt.open_findings[0].error = mismatchedAxeErrorReceipt.rows[0].error;
      const mismatchedAxeErrorMeasurement = structuredClone(axeFindingMeasurement);
      mismatchedAxeErrorMeasurement.rows[0] = structuredClone(mismatchedAxeErrorReceipt.rows[0]);
      writeJson(measurementPath, mismatchedAxeErrorMeasurement);
      writeJson(receiptPath, mismatchedAxeErrorReceipt);
      fs.rmSync(path.join(fixture.phaseDir, "256.1-BROWSER-EVIDENCE.json"));
      fs.rmSync(path.join(fixture.phaseDir, "256.1-RENDERED-EVIDENCE.md"));
      recordBrowserEvidence(fixture.phaseDir, fixture.outputDir);
      expectRejected("Axe finding error that differs from measured violations", () => validateFullArtifacts(fixture));

      const missingAxeReceipt = structuredClone(axeFindingReceipt);
      delete missingAxeReceipt.rows[0].measured_property.axe_critical_serious;
      const missingAxeMeasurement = structuredClone(axeFindingMeasurement);
      delete missingAxeMeasurement.rows[0].measured_property.axe_critical_serious;
      writeJson(measurementPath, missingAxeMeasurement);
      writeJson(receiptPath, missingAxeReceipt);
      fs.rmSync(path.join(fixture.phaseDir, "256.1-BROWSER-EVIDENCE.json"));
      fs.rmSync(path.join(fixture.phaseDir, "256.1-RENDERED-EVIDENCE.md"));
      recordBrowserEvidence(fixture.phaseDir, fixture.outputDir);
      expectRejected("Axe finding row with missing measured Axe result", () => validateFullArtifacts(fixture));

      const mismatchedReceipt = structuredClone(findingReceipt);
      mismatchedReceipt.catalog_snapshot_digest = "0".repeat(64);
      writeJson(receiptPath, mismatchedReceipt);
      fs.rmSync(path.join(fixture.phaseDir, "256.1-BROWSER-EVIDENCE.json"));
      fs.rmSync(path.join(fixture.phaseDir, "256.1-RENDERED-EVIDENCE.md"));
      recordBrowserEvidence(fixture.phaseDir, fixture.outputDir);
      expectRejected("mismatched full receipt catalog digest", () => validateFullArtifacts(fixture));

      writeJson(receiptPath, originalReceipt);
      writeJson(measurementPath, originalMeasurement);
      fs.rmSync(path.join(fixture.phaseDir, "256.1-BROWSER-EVIDENCE.json"));
      fs.rmSync(path.join(fixture.phaseDir, "256.1-RENDERED-EVIDENCE.md"));
      recordBrowserEvidence(fixture.phaseDir, fixture.outputDir);
      writeJson(auditPath, audit);
      assert.equal(validateFullArtifacts(fixture).length, 0, "restored complete evidence should pass the full consumer");
    }

    const droppedEntry = structuredClone(audit);
    droppedEntry.entries = {};
    writeJson(auditPath, droppedEntry);
    expectRejected("dropped catalog audit row", () => validateFullArtifacts(fixture));

    const missingDimension = structuredClone(audit);
    delete missingDimension.entries["screen-fixture"].dimensions.accessibility;
    writeJson(auditPath, missingDimension);
    expectRejected("missing audit dimension", () => validateFullArtifacts(fixture));

    const staleAuditDigest = structuredClone(audit);
    staleAuditDigest.source_file_digests["fixture/source.ex"] = "0".repeat(64);
    writeJson(auditPath, staleAuditDigest);
    expectRejected("stale audit source digest", () => validateFullArtifacts(fixture));

    const mismatchedStoryReference = structuredClone(audit);
    mismatchedStoryReference.entries["screen-fixture"].story_refs = ["storybook/pages/unlisted.story.exs"];
    writeJson(auditPath, mismatchedStoryReference);
    expectRejected("audit story reference absent from catalog", () => validateFullArtifacts(fixture));

    const mismatchedDimensionStoryReference = structuredClone(audit);
    mismatchedDimensionStoryReference.entries["screen-fixture"].dimensions.job_fit.story_refs = [
      "storybook/flows/unlisted.story.exs",
    ];
    writeJson(auditPath, mismatchedDimensionStoryReference);
    expectRejected("dimension story reference absent from catalog", () => validateFullArtifacts(fixture));

    const syntheticComprehension = structuredClone(audit);
    syntheticComprehension.claims[0] = {
      target: "adopter_comprehension",
      status: "pass",
      evidence_type: "Synthetic Storybook scenario",
    };
    writeJson(auditPath, syntheticComprehension);
    expectRejected("synthetic comprehension pass claim", () => validateFullArtifacts(fixture));
    writeJson(auditPath, audit);

    {
      const routeReceiptPath = path.join(fixture.outputDir, "admin-catalog-browser-receipt.json");
      const routeEvidencePath = path.join(fixture.phaseDir, "256.1-BROWSER-EVIDENCE.json");
      const routeReceipt = JSON.parse(fs.readFileSync(routeReceiptPath, "utf8"));
      const routeEvidence = JSON.parse(fs.readFileSync(routeEvidencePath, "utf8"));

      const missingRequiredRoute = structuredClone(routeReceipt);
      missingRequiredRoute.native_folder_routes.Screen.required_story_routes.pop();
      writeJson(routeReceiptPath, missingRequiredRoute);
      expectRejected("missing required native story route", () => validateBrowserEvidence(fixture));

      const duplicateRequiredRoute = structuredClone(routeReceipt);
      duplicateRequiredRoute.native_folder_routes.Screen.required_story_routes.push(
        duplicateRequiredRoute.native_folder_routes.Screen.required_story_routes[0]
      );
      writeJson(routeReceiptPath, duplicateRequiredRoute);
      expectRejected("duplicate required native story route", () => validateBrowserEvidence(fixture));

      const missingVisibleRoute = structuredClone(routeReceipt);
      missingVisibleRoute.native_folder_routes.Screen.story_routes.pop();
      writeJson(routeReceiptPath, missingVisibleRoute);
      expectRejected("missing visible native story route", () => validateBrowserEvidence(fixture));

      const reorderedNonApplicable = structuredClone(routeReceipt);
      reorderedNonApplicable.non_applicable_state_rows.reverse();
      writeJson(routeReceiptPath, reorderedNonApplicable);
      const reorderedEvidence = structuredClone(routeEvidence);
      reorderedEvidence.non_applicable_state_rows.reverse();
      writeJson(routeEvidencePath, reorderedEvidence);
      assert.equal(
        validateBrowserEvidence(fixture).length,
        0,
        "non-applicable states should validate independently of display order"
      );
      writeJson(routeEvidencePath, routeEvidence);

      const missingNonApplicable = structuredClone(routeReceipt);
      missingNonApplicable.non_applicable_state_rows.pop();
      writeJson(routeReceiptPath, missingNonApplicable);
      expectRejected("missing non-applicable state", () => validateBrowserEvidence(fixture));

      const duplicateNonApplicable = structuredClone(routeReceipt);
      duplicateNonApplicable.non_applicable_state_rows.push(
        duplicateNonApplicable.non_applicable_state_rows[0]
      );
      writeJson(routeReceiptPath, duplicateNonApplicable);
      expectRejected("duplicate non-applicable state", () => validateBrowserEvidence(fixture));

      writeJson(routeReceiptPath, routeReceipt);
      writeJson(routeEvidencePath, routeEvidence);
    }

    const findingFixture = createFixture();
    try {
      applyFixtureGeometryFinding(findingFixture);
      assert.equal(
        validateBrowserEvidence(findingFixture).length,
        0,
        "complete, source-linked UI findings should validate"
      );
      const findingReceiptPath = path.join(findingFixture.outputDir, "admin-catalog-browser-receipt.json");
      const findingReceipt = JSON.parse(fs.readFileSync(findingReceiptPath, "utf8"));
      findingReceipt.run_status = "passed";
      writeJson(findingReceiptPath, findingReceipt);
      expectRejected("failed UI row mislabeled as passing run", () => validateBrowserEvidence(findingFixture));
    } finally {
      fs.rmSync(findingFixture.root, { recursive: true, force: true });
    }

    const receiptPath = path.join(fixture.outputDir, "admin-catalog-browser-receipt.json");
    const evidencePath = path.join(fixture.phaseDir, "256.1-BROWSER-EVIDENCE.json");
    const renderedPath = path.join(fixture.phaseDir, "256.1-RENDERED-EVIDENCE.md");

    fs.rmSync(receiptPath);
    expectRejected("missing raw receipt", () => validateBrowserEvidence(fixture));
    createFixtureFileFrom(fixture, receiptPath);

    const evidenceOriginal = JSON.parse(fs.readFileSync(evidencePath, "utf8"));
    const receiptOriginal = JSON.parse(fs.readFileSync(receiptPath, "utf8"));
    const outputOriginal = fs.readFileSync(path.join(fixture.outputDir, "admin-catalog-rendered-cases.json"));
    const renderedOriginal = fs.readFileSync(renderedPath, "utf8");

    const dropped = structuredClone(receiptOriginal);
    dropped.rows.pop();
    writeJson(receiptPath, dropped);
    expectRejected("dropped row", () => validateBrowserEvidence(fixture));
    writeJson(receiptPath, receiptOriginal);

    const duplicate = structuredClone(receiptOriginal);
    duplicate.rows[1] = structuredClone(duplicate.rows[0]);
    writeJson(receiptPath, duplicate);
    expectRejected("duplicate row", () => validateBrowserEvidence(fixture));
    writeJson(receiptPath, receiptOriginal);

    const incomplete = structuredClone(receiptOriginal);
    incomplete.run_status = "incomplete";
    writeJson(receiptPath, incomplete);
    expectRejected("incomplete receipt", () => validateBrowserEvidence(fixture));
    writeJson(receiptPath, receiptOriginal);

    fs.writeFileSync(fixture.sourceFile, "changed source bytes\n");
    expectRejected("changed input digest", () => validateBrowserEvidence(fixture));
    fs.writeFileSync(fixture.sourceFile, "source bytes\n");

    const altered = structuredClone(evidenceOriginal);
    altered.rows[0].result = "failed";
    writeJson(evidencePath, altered);
    expectRejected("altered pass result", () => validateBrowserEvidence(fixture));
    writeJson(evidencePath, evidenceOriginal);

    fs.rmSync(path.join(fixture.outputDir, "admin-catalog-rendered-cases.json"));
    expectRejected("missing output file", () => validateBrowserEvidence(fixture));
    fs.writeFileSync(path.join(fixture.outputDir, "admin-catalog-rendered-cases.json"), outputOriginal);

    const missingLocator = structuredClone(receiptOriginal);
    missingLocator.rows[0].output_locator = { path: "missing.json", pointer: "/rows/0" };
    writeJson(receiptPath, missingLocator);
    expectRejected("missing output locator target", () => validateBrowserEvidence(fixture));
    writeJson(receiptPath, receiptOriginal);

    const markdown = renderedOriginal.replace("| passed | [browser output]", "| failed | [browser output]");
    fs.writeFileSync(renderedPath, markdown);
    expectRejected("readable outcome mismatch", () => validateBrowserEvidence(fixture));

    process.stdout.write("Admin catalog evidence verifier self-tests passed.\n");
  } finally {
    fs.rmSync(fixture.root, { recursive: true, force: true });
  }
}

function createAuditFixture(fixture) {
  const catalog = parseJson(readRequired(path.join(fixture.phaseDir, "256.1-CATALOG.json"), "fixture catalog"), "fixture catalog");
  const evidence = parseJson(readRequired(path.join(fixture.phaseDir, "256.1-BROWSER-EVIDENCE.json"), "fixture browser evidence"), "fixture browser evidence");
  const sourcePaths = expectedAuditSourcePaths(catalog);
  for (const relative of [
    "brandbook-v2/BRAND.md",
    "brandbook-v2/brand.json",
    "brandbook-v2/tokens.json",
    ".planning/phases/255-audience-jobs-journey-priorities/255-AUDIENCE-JOBS-JOURNEYS.md",
    "accrue_admin/assets/css/theme.css",
    "accrue_admin/assets/css/app.css",
    "accrue_admin/lib/accrue_admin/assets.ex",
    "accrue_admin/lib/accrue_admin/layouts.ex",
    "accrue_admin/lib/accrue_admin/components/sidebar.ex",
    "accrue_admin/lib/accrue_admin/dev/storybook.ex",
    "accrue_admin/storybook/_support/preview_brand.ex",
    "accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js",
  ]) {
    const absolute = path.join(fixture.repositoryRoot, relative);
    if (fs.existsSync(absolute)) continue;
    fs.mkdirSync(path.dirname(absolute), { recursive: true });
    fs.writeFileSync(absolute, `fixture ${path.basename(relative)}\n`);
  }
  const sourceFileDigests = Object.fromEntries(
    [...sourcePaths].sort().map((relative) => [relative, sha256(readRequired(resolveSourcePath(fixture.repositoryRoot, relative, `fixture source ${relative}`), `fixture source ${relative}`))])
  );
  const entry = catalog.entries[0];
  const row = evidence.rows[0];
  const sourceRef = { path: "fixture/source.ex", locator: "screen-fixture source", type: "Current repository behavior" };
  const dimensionRecord = () => ({
    assessment: "documented; comprehension remains unmeasured",
    evidence_type: "Current repository behavior",
    source_refs: [sourceRef],
    story_refs: ["storybook/pages/fixture.story.exs"],
    confidence: "high for the declared source contract; low for adopter fit",
    rationale: "The fixture source documents a bounded contract and does not establish real operator outcomes.",
    unknowns: ["Operator comprehension is unmeasured."],
    impact: "maintain evidence boundary",
    disposition: "recorded",
    validation_trigger: "Reassess when the source contract or representative human evidence changes.",
  });
  const dimensions = Object.fromEntries(auditDimensions.map((dimension) => [dimension, dimensionRecord()]));
  const record = {
    id: entry.id,
    entry_id: entry.id,
    source_refs: [sourceRef],
    story_refs: ["storybook/pages/fixture.story.exs"],
    state_matrix: entry.state_matrix,
    non_applicable_states: entry.state_matrix.filter((state) => !state.applicable),
    browser_evidence_status: "measured_parent_entry",
    dimensions,
    browser_evidence_locators: [{ row_key: rowKey(row), path: row.output_locator.path, pointer: row.output_locator.pointer, scope: "parent-entry measurement; not a section-specific comprehension measure" }],
  };
  return {
    schema_version: 1,
    catalog_revision: catalog.revision,
    catalog_snapshot_digest: sha256(readRequired(path.join(fixture.phaseDir, "256.1-CATALOG.json"), "fixture catalog")),
    browser_run_id: evidence.run_id,
    dimensions: auditDimensions,
    claim_limits: claimLimits,
    phase255_evidence_labels: {
      "Adopter research": { status: "not supplied" },
      "Owner / brand direction": { status: "present" },
      "Current repository behavior": { status: "present" },
    },
    browser_summary: {
      run_status: evidence.run_status,
      row_count: evidence.rows.length,
      failed_rows: evidence.open_findings.length,
    },
    claim_boundaries: Object.fromEntries(boundedClaims.map((claim) => [claim, { status: "unmeasured", reason: "Fixture does not contain adopter, provider or mounted authorization evidence." }])),
    claims: boundedClaims.map((target) => ({ target, status: "unmeasured", evidence_type: "Reviewer assessment" })),
    source_file_digests: sourceFileDigests,
    coverage: { catalog_entries: 1, rendered_sections: 0, declared_anchors: 0, dimensions_per_record: auditDimensions.length },
    entries: { [entry.id]: record },
    sections: {},
    anchors: {},
  };
}

function applyFixtureGeometryFinding(fixture) {
  const receiptPath = path.join(fixture.outputDir, "admin-catalog-browser-receipt.json");
  const measurementPath = path.join(fixture.outputDir, "admin-catalog-rendered-cases.json");
  const evidencePath = path.join(fixture.phaseDir, "256.1-BROWSER-EVIDENCE.json");
  const renderedPath = path.join(fixture.phaseDir, "256.1-RENDERED-EVIDENCE.md");
  const receipt = parseJson(readRequired(receiptPath, "fixture receipt"), receiptPath);
  const measurements = parseJson(readRequired(measurementPath, "fixture measurements"), measurementPath);
  const row = receipt.rows[0];
  row.measured_property.geometry.container_overflow_px = 8;
  row.measured_property.geometry.overflowing_elements = [{ id: "fixture-section", overflow_px: 8 }];
  row.result = "failed";
  row.error = JSON.stringify({
    geometry: row.measured_property.geometry,
    missingControlNames: [],
    keyboard: row.measured_property.keyboard,
    blockingAxeViolations: [],
  });
  measurements.rows[0] = row;
  receipt.run_status = "complete_with_findings";
  receipt.open_findings = [{ row_key: rowKey(row), error: row.error, output_locator: row.output_locator }];
  writeJson(measurementPath, measurements);
  writeJson(receiptPath, receipt);
  writeJson(evidencePath, {
    schema_version: receipt.schema_version,
    run_id: receipt.run_id,
    producing_command: receipt.producing_command,
    started_at: receipt.started_at,
    finished_at: receipt.finished_at,
    run_status: receipt.run_status,
    source_file_digests: receipt.source_file_digests,
    catalog_snapshot_digest: receipt.catalog_snapshot_digest,
    catalog_revision: receipt.catalog_revision,
    fixture_identity: receipt.fixture_identity,
    renderer_identity: receipt.renderer_identity,
    claim_limits: claimLimits,
    non_applicable_state_rows: receipt.non_applicable_state_rows,
    open_findings: receipt.open_findings,
    rows: receipt.rows,
  });
  const key = rowKey(row);
  const href = `${path.relative(fixture.phaseDir, path.join(fixture.outputDir, row.output_locator.path)).split(path.sep).join("/")}#${row.output_locator.pointer}`;
  const oldRow = `| \`${key}\` | passed | [browser output](${href}) |`;
  const newRow = `| \`${key}\` | failed | [browser output](${href}) |`;
  fs.writeFileSync(renderedPath, fs.readFileSync(renderedPath, "utf8").replace(oldRow, newRow));
}

function createFixtureFileFrom(fixture, destination) {
  const fresh = createFixture();
  try {
    fs.copyFileSync(path.join(fresh.outputDir, "admin-catalog-browser-receipt.json"), destination);
  } finally {
    fs.rmSync(fresh.root, { recursive: true, force: true });
  }
}

function parseArgs(argv) {
  const options = { selfTest: false, browserOnly: false, recordBrowserEvidence: false, phaseDir: null };
  for (let index = 0; index < argv.length; index += 1) {
    const argument = argv[index];
    if (argument === "--self-test") options.selfTest = true;
    else if (argument === "--browser-evidence-only") options.browserOnly = true;
    else if (argument === "--record-browser-evidence") options.recordBrowserEvidence = true;
    else if (argument === "--phase-dir") {
      options.phaseDir = argv[index + 1];
      index += 1;
    } else {
      throw new Error(`Unknown argument: ${argument}`);
    }
  }
  return options;
}

function resolveBrowserOutputDir(phaseDir, adminRoot, recordBrowserEvidence) {
  if (process.env.PLAYWRIGHT_OUTPUT_DIR) {
    return path.resolve(adminRoot, process.env.PLAYWRIGHT_OUTPUT_DIR);
  }
  const defaultDir = path.resolve(adminRoot, "test-results");
  if (recordBrowserEvidence || fs.existsSync(path.join(defaultDir, "admin-catalog-browser-receipt.json"))) {
    return defaultDir;
  }

  const evidencePath = path.join(phaseDir, "256.1-BROWSER-EVIDENCE.json");
  const runId = parseJson(readRequired(evidencePath, "browser evidence"), evidencePath).run_id;
  const matches = [];
  const pending = [defaultDir];
  let visited = 0;
  while (pending.length > 0) {
    const directory = pending.pop();
    if (!fs.existsSync(directory)) continue;
    visited += 1;
    assert.ok(visited <= 10000, "too many Playwright output directories to resolve the retained browser receipt");
    for (const item of fs.readdirSync(directory, { withFileTypes: true })) {
      const absolute = path.join(directory, item.name);
      if (item.isDirectory()) pending.push(absolute);
      else if (item.isFile() && item.name === "admin-catalog-browser-receipt.json") {
        const receipt = parseJson(readRequired(absolute, "candidate browser receipt"), absolute);
        if (receipt.run_id === runId) matches.push(directory);
      }
    }
  }
  assert.equal(
    matches.length,
    1,
    matches.length === 0
      ? `no retained browser receipt matches run ${runId}; set PLAYWRIGHT_OUTPUT_DIR explicitly`
      : `multiple retained receipts match run ${runId}; set PLAYWRIGHT_OUTPUT_DIR explicitly`
  );
  return matches[0];
}

function main() {
  const options = parseArgs(process.argv.slice(2));
  if (options.selfTest) {
    runSelfTests();
    return;
  }
  assert.ok(options.phaseDir, "--phase-dir is required");
  const phaseDir = path.resolve(repoRoot, options.phaseDir);
  const adminRoot = path.join(repoRoot, "accrue_admin");
  const outputDir = resolveBrowserOutputDir(phaseDir, adminRoot, options.recordBrowserEvidence);
  if (options.recordBrowserEvidence) recordBrowserEvidence(phaseDir, outputDir);
  const errors = options.browserOnly || options.recordBrowserEvidence
    ? validateBrowserEvidence({ phaseDir, outputDir, repositoryRoot: repoRoot })
    : validateFullArtifacts({ phaseDir, outputDir, repositoryRoot: repoRoot });
  if (errors.length !== 0) throw new Error(errors.join("\n"));
  process.stdout.write(options.browserOnly || options.recordBrowserEvidence
    ? "Admin catalog browser evidence verified against the retained receipt and current sources.\n"
    : "Admin catalog browser evidence and six-dimension audit verified against the current catalog and sources.\n");
}

export {
  expectedAuditSourcePaths,
  recordBrowserEvidence,
  validateBrowserEvidence,
  validateFullArtifacts,
};

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    main();
  } catch (error) {
    process.stderr.write(`Admin catalog artifact verification failed: ${error.stack || error.message}\n`);
    process.exitCode = 1;
  }
}
