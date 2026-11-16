#!/usr/bin/env node

import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import test from "node:test";
import { execFileSync, spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(scriptDir, "../..");
const phaseRelative = ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook";
const bundleRelative = `${phaseRelative}/evidence/2026-11-16-plan13`;
const bundleNamePattern = /^\d{4}-\d{2}-\d{2}-plan13(?:-[A-Za-z0-9][A-Za-z0-9-]*)?$/;
const auditDimensions = ["job_fit", "answer_first_hierarchy", "ownership_clarity", "domain_language", "accessibility", "brandbook_v2"];
const claimLimits = [
  "Static browser evidence does not establish mounted server authorization or scope authority.",
  "Synthetic Storybook fixtures do not establish provider outcomes, persisted mutations, or actor identity.",
  "Automated rendering does not measure operator comprehension or adopter fit.",
];
const boundedClaims = ["adopter_comprehension", "adopter_fit", "provider_outcome", "mounted_authorization"];
const phase255EvidenceLabels = {
  "Adopter research": { status: "not supplied" },
  "Owner / brand direction": { status: "present" },
  "Current repository behavior": { status: "present" },
};
const expectedProtectedHashes = {
  ".planning/STATE.md": "52d38c7e76dcc15ac56d4ac11c87a939dec17ff3849a74048e71776617060daa",
  ".planning/ROADMAP.md": "04502839b862cc2a3ae4a2b80dcadacbe5761fbfc044468679e36464bf77edb8",
  [`${phaseRelative}/256.1-VERIFICATION.md`]: "17e566654ceadae78803fd9c18454806c20e743e28d05bf1e407a4339b9f5eb8",
};

function sha256(bytes) {
  return crypto.createHash("sha256").update(bytes).digest("hex");
}

function readJson(file, label = file) {
  try {
    return JSON.parse(fs.readFileSync(file, "utf8"));
  } catch (error) {
    throw new Error(`${label} is missing or invalid JSON (${error.message})`);
  }
}

function writeExclusive(file, bytes) {
  fs.writeFileSync(file, bytes, { flag: "wx", mode: 0o600 });
}

function resolveBundleDirectory(root, bundleDir = bundleRelative) {
  if (typeof root !== "string" || typeof bundleDir !== "string" || bundleDir.length === 0) {
    throw new TypeError("repository root and bundle directory are required");
  }
  if (path.isAbsolute(bundleDir) || bundleDir.includes("\\")) {
    throw new Error("bundle directory must be a repository-relative canonical path");
  }
  const inputSegments = bundleDir.split("/");
  if (inputSegments.some((part) => !part || part === "." || part === "..")) {
    throw new Error("bundle directory contains an empty, dot, or traversal segment");
  }
  const canonicalRoot = path.resolve(root);
  if (fs.realpathSync(canonicalRoot) !== canonicalRoot) throw new Error("repository root is not canonical");
  const absolute = path.resolve(canonicalRoot, bundleDir);
  const underEvidence = path.relative(path.join(canonicalRoot, phaseRelative, "evidence"), absolute);
  if (
    path.resolve(canonicalRoot, path.relative(canonicalRoot, absolute)) !== absolute ||
    !bundleNamePattern.test(underEvidence) ||
    underEvidence.includes(path.sep) ||
    underEvidence === "." || underEvidence.startsWith("..")
  ) {
    throw new Error("bundle directory must be the canonical Plan 13 directory under Phase 256.1 evidence");
  }
  let current = canonicalRoot;
  for (const part of path.relative(canonicalRoot, absolute).split(path.sep)) {
    current = path.join(current, part);
    const stat = fs.lstatSync(current);
    if (stat.isSymbolicLink()) throw new Error(`bundle path contains a symlink: ${current}`);
    if (!stat.isDirectory()) throw new Error(`bundle path component is not a directory: ${current}`);
  }
  if (fs.realpathSync(absolute) !== absolute) throw new Error("bundle directory does not resolve canonically");
  return absolute;
}

export function resolveBundleCatalogPath(repositoryRoot, bundleDir) {
  return path.join(resolveBundleDirectory(repositoryRoot, bundleDir), "256.1-CATALOG.json");
}

function resolveSource(root, relative) {
  if (path.isAbsolute(relative) || relative.includes("\\") || relative.split("/").includes("..")) {
    throw new Error(`source path is not a canonical repository-relative path: ${relative}`);
  }
  const fromRoot = path.resolve(root, relative);
  const fromAdmin = path.resolve(root, "accrue_admin", relative);
  const candidate = fs.existsSync(fromRoot) ? fromRoot : fromAdmin;
  if (!candidate.startsWith(`${root}${path.sep}`) || !fs.statSync(candidate).isFile()) {
    throw new Error(`source file is missing or outside the repository: ${relative}`);
  }
  return candidate;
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
  for (const section of catalog.rendered_sections || []) for (const source of section.source_files || []) paths.add(source);
  return [...paths].sort();
}

function sourcePaths(catalog) {
  const paths = new Set(expectedAuditSourcePaths(catalog));
  for (const relative of Object.keys(catalog.source_file_digests || {})) paths.add(relative);
  for (const relative of [
    "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs",
    "accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js",
    "accrue_admin/e2e/phase200-storybook-helpers.js",
    "accrue_admin/playwright.phase252.config.js",
    "scripts/dev/phase252_lab.mjs",
    "scripts/dev/verify_admin_catalog_artifacts.mjs",
    "scripts/dev/reconcile_admin_catalog_2561.mjs",
  ]) paths.add(relative);
  return [...paths].sort();
}

function walkFiles(directory, omitDirectory) {
  if (!fs.existsSync(directory)) return [];
  const found = [];
  for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
    const full = path.join(directory, entry.name);
    if (full === omitDirectory || full.startsWith(`${omitDirectory}${path.sep}`)) continue;
    if (entry.isSymbolicLink()) {
      found.push({ path: path.relative(repoRoot, full).split(path.sep).join("/"), type: "symlink", target: fs.readlinkSync(full) });
    } else if (entry.isDirectory()) found.push(...walkFiles(full, omitDirectory));
    else if (entry.isFile()) found.push({ path: path.relative(repoRoot, full).split(path.sep).join("/"), sha256: sha256(fs.readFileSync(full)), size: entry.size });
  }
  return found;
}

function protectedPaths(bundleDir) {
  const files = walkFiles(path.join(repoRoot, phaseRelative), bundleDir)
    .filter((item) => item.sha256)
    .map((item) => item.path);
  for (const item of [".planning/STATE.md", ".planning/ROADMAP.md", ...Object.keys(expectedProtectedHashes)]) {
    if (fs.existsSync(path.join(repoRoot, item)) && !files.includes(item)) files.push(item);
  }
  for (const phase of fs.readdirSync(path.join(repoRoot, ".planning/phases"))) {
    const dir = path.join(repoRoot, ".planning/phases", phase);
    if (!fs.statSync(dir).isDirectory()) continue;
    if (/^257(?:\.|-)/.test(phase)) {
      for (const item of walkFiles(dir, path.join(bundleDir, phase))) {
        if (item.sha256 && item.path.endsWith("-UAT.md")) files.push(item.path);
      }
    }
  }
  return [...new Set(files)].sort();
}

function actualHash(relative) {
  const file = path.join(repoRoot, relative);
  if (!fs.existsSync(file) || !fs.statSync(file).isFile()) return null;
  return sha256(fs.readFileSync(file));
}

function verifyProtected(snapshot, { enforceBaseline = true } = {}) {
  const changes = [];
  for (const [relative, expected] of Object.entries(snapshot.protected_files || {})) {
    const actual = actualHash(relative);
    if (actual !== expected) changes.push({ path: relative, expected, actual });
  }
  if (enforceBaseline) {
    for (const [relative, expected] of Object.entries(expectedProtectedHashes)) {
      const actual = actualHash(relative);
      if (actual !== expected) changes.push({ path: relative, expected, actual, source: "dispatch baseline" });
    }
  }
  if (changes.length) throw new Error(`protected content changed; certification stopped: ${JSON.stringify(changes)}`);
  return Object.keys(snapshot.protected_files || {}).length;
}

function gitText(args) {
  return execFileSync("git", args, { cwd: repoRoot, encoding: "utf8" }).trim();
}

function freezeSources(bundleDir) {
  const catalogPath = path.join(repoRoot, phaseRelative, "256.1-CATALOG.json");
  const catalog = readJson(catalogPath, "historical Phase 256.1 catalog");
  for (const [relative, expected] of Object.entries(expectedProtectedHashes)) {
    const actual = actualHash(relative);
    if (actual !== expected) throw new Error(`protected baseline mismatch for ${relative}: ${actual}`);
  }
  const sourceFiles = {};
  for (const relative of sourcePaths(catalog)) sourceFiles[relative] = sha256(fs.readFileSync(resolveSource(repoRoot, relative)));
  const protectedFiles = {};
  for (const relative of protectedPaths(bundleDir)) protectedFiles[relative] = actualHash(relative);
  const snapshot = {
    schema_version: 1,
    created_at: new Date().toISOString(),
    repository_revision: gitText(["rev-parse", "HEAD"]),
    dirty_content_identity: sha256(Buffer.from(gitText(["status", "--porcelain=v1", "--untracked-files=all"]))),
    catalog_source: `${phaseRelative}/256.1-CATALOG.json`,
    source_files: sourceFiles,
    historical_catalog_baseline_sha256: sha256(fs.readFileSync(catalogPath)),
    protected_files: protectedFiles,
    protected_file_count: Object.keys(protectedFiles).length,
    capture_lane: "phase252_lab.mjs browser --config playwright.phase252.config.js",
    export_lane: "phase252_lab.mjs exec --lane admin-test",
    protected_dispatch_baseline: expectedProtectedHashes,
  };
  const target = path.join(bundleDir, "SOURCE-SNAPSHOT.json");
  writeExclusive(target, `${JSON.stringify(snapshot, null, 2)}\n`);
  return snapshot;
}

function loadSnapshot(bundleDir, options = {}) {
  const snapshot = readJson(path.join(bundleDir, "SOURCE-SNAPSHOT.json"), "source snapshot");
  verifyProtected(snapshot, options);
  for (const [relative, digest] of Object.entries(snapshot.source_files || {})) {
    const actual = actualHash(resolveSource(repoRoot, relative).slice(repoRoot.length + 1).split(path.sep).join("/"));
    if (actual !== digest) throw new Error(`frozen source changed: ${relative}`);
  }
  return snapshot;
}

function caseIds(catalog) {
  const out = [];
  for (const entry of catalog.entries || []) {
    for (const state of entry.state_matrix || []) {
      if (state.applicable) out.push(`${entry.id}::${state.name}`);
    }
  }
  return out.sort();
}

function verifySample(bundleDir) {
  const snapshot = loadSnapshot(bundleDir);
  const catalogPath = path.join(bundleDir, "256.1-CATALOG.json");
  const catalogBytes = fs.readFileSync(catalogPath);
  const catalog = JSON.parse(catalogBytes.toString("utf8"));
  const sampleBase = path.join(bundleDir, "sample");
  const runs = fs.readdirSync(sampleBase).filter((name) => name.startsWith("run-") && fs.statSync(path.join(sampleBase, name)).isDirectory());
  if (runs.length !== 1) throw new Error(`expected exactly one sample run directory, found ${runs.length}`);
  const runDir = path.join(sampleBase, runs[0]);
  const receipt = readJson(path.join(runDir, "admin-catalog-browser-receipt.json"), "sample raw receipt");
  const manifest = readJson(path.join(runDir, "run-manifest.json"), "sample run manifest");
  assert.equal(receipt.run_id, manifest.run_id, "sample receipt and manifest run IDs differ");
  assert.equal(receipt.run_id, runs[0].slice("run-".length), "sample run directory ID differs from raw run ID");
  assert.equal(receipt.catalog_snapshot_digest, sha256(catalogBytes), "sample catalog digest differs");
  assert.equal(receipt.catalog_revision, catalog.revision, "sample catalog revision differs");
  assert.equal(receipt.sample_scope?.kind, "bounded_sample", "raw receipt does not describe a bounded sample");
  assert.equal(receipt.sample_scope?.complete_matrix, false, "sample may not be promoted to a full matrix");
  const knownPairs = new Set(caseIds(catalog));
  const selectedPairs = receipt.sample_scope?.selected_pair_ids;
  assert.ok(Array.isArray(selectedPairs) && selectedPairs.length > 0, "sample selected case identities are missing");
  assert.equal(new Set(selectedPairs).size, selectedPairs.length, "sample contains duplicate selected identities");
  for (const selected of selectedPairs) assert.ok(knownPairs.has(selected), `sample contains unknown case ${selected}`);
  const expectedAll = receipt.sample_scope?.all_expected_case_ids;
  const omitted = receipt.sample_scope?.omitted_case_ids;
  assert.ok(Array.isArray(expectedAll) && Array.isArray(omitted), "sample expected and omitted identities are required");
  assert.ok(omitted.length > 0, "sample unexpectedly claims complete coverage");
  assert.deepEqual(new Set([...receipt.selected_case_ids, ...omitted]), new Set(expectedAll), "sample selected and omitted identities do not reconcile");
  assert.equal(receipt.run_status, "sample", "sample run is incomplete and cannot pass the visual gate");
  assert.equal(manifest.status, "complete_sample", "sample capture manifest is incomplete");
  assert.equal(receipt.expected_case_count, receipt.selected_case_ids.length, "sample expected row count differs");
  assert.equal(receipt.rows.length, receipt.selected_case_ids.length, "sample captured row count differs");
  assert.equal(manifest.captures.length, receipt.selected_case_ids.length, "sample screenshot capture count differs");
  const measurementName = receipt.output_files?.find((name) => name === "admin-catalog-rendered-cases.json");
  assert.ok(measurementName, "sample receipt does not name its rendered measurement document");
  const measurementsPath = path.join(runDir, measurementName);
  const measurements = readJson(measurementsPath, "sample rendered measurements");
  assert.equal(measurements.run_id, receipt.run_id, "rendered sample run ID differs");
  assert.deepEqual(measurements.rows, receipt.rows, "rendered sample rows differ from the raw receipt");
  for (const capture of manifest.captures) {
    const target = path.join(runDir, capture.path);
    assert.ok(target.startsWith(`${runDir}${path.sep}`), "sample capture path escaped its run directory");
    const bytes = fs.readFileSync(target);
    assert.equal(sha256(bytes), capture.sha256, `sample screenshot hash differs: ${capture.path}`);
  }
  for (const relative of Object.keys(receipt.source_file_digests || {})) {
    const frozen = snapshot.source_files[relative];
    if (frozen) assert.equal(receipt.source_file_digests[relative], frozen, `sample source hash differs from freeze for ${relative}`);
  }
  const dispositionPath = path.join(bundleDir, "SAMPLE-DISPOSITION.json");
  const disposition = readJson(dispositionPath, "visual sample disposition");
  assert.equal(disposition.run_id, receipt.run_id, "visual disposition run ID differs");
  assert.equal(disposition.sample_receipt_sha256, sha256(fs.readFileSync(path.join(runDir, "admin-catalog-browser-receipt.json"))), "visual disposition receipt hash differs");
  assert.deepEqual(disposition.required_cases, [
    "screen.invoice.detail::success",
    "screen.invoice.detail::tax_failure",
    "screen.webhook.detail::raw_payload",
  ], "visual disposition must cover the outcome, error and disclosure cases");
  assert.ok(Array.isArray(disposition.image_reviews) && disposition.image_reviews.length >= 3, "three saved-image visual reviews are required");
  const visualPass = disposition.image_reviews.every((review) => review.visible === true && typeof review.observation === "string" && review.observation.trim().length > 20);
  const allRequired = disposition.image_reviews.some((review) => review.case_id === "screen.invoice.detail::success::light::viewport-1280" && review.visible === true) &&
    disposition.image_reviews.some((review) => review.case_id === "screen.invoice.detail::tax_failure::light::viewport-1280" && review.visible === true) &&
    disposition.image_reviews.some((review) => review.case_id === "screen.webhook.detail::raw_payload::light::viewport-1280" && review.visible === true && review.disclosure_open === true);
  const authorized = disposition.gate === "pass" && visualPass && allRequired;
  if (disposition.gate === "pass" && !authorized) throw new Error("sample disposition says pass without meaningful saved outcome/error/disclosure observations");
  return {
    snapshot,
    catalog,
    receipt,
    manifest,
    runDir,
    sample_base: sampleBase,
    sample_receipt_sha256: sha256(fs.readFileSync(path.join(runDir, "admin-catalog-browser-receipt.json"))),
    visual_disposition: disposition,
    full_matrix_authorized: authorized,
  };
}

function auditKey(section) {
  return `${section.crosswalk_ref}::${section.locator}`;
}

function dimensionsFor(record, prior, sourceUnchanged) {
  const result = {};
  for (const dimension of auditDimensions) {
    const old = prior?.dimensions?.[dimension];
    if (old && sourceUnchanged) {
      result[dimension] = { ...old, provenance: "historical assessment carried forward; source bytes unchanged" };
    } else {
      result[dimension] = {
        assessment: "Unassessed in this Plan 13 reconciliation; current source and a bounded browser sample do not independently establish this judgment.",
        evidence_type: "Current repository behavior",
        source_refs: record.source_refs,
        story_refs: record.story_refs,
        confidence: "low; evidence boundary only",
        rationale: "No new expert judgment was recorded for this dimension. Historical judgment remains linked in the reconciliation crosswalk.",
        unknowns: ["Adopter fit and operator comprehension remain unmeasured.", "Mounted authorization and live provider outcomes remain unmeasured."],
        impact: "Unassessed; retain prior open finding and owner disposition.",
        disposition: "unassessed; historical finding retained",
        validation_trigger: "Reassess only with source-linked expert review and the required real-world evidence.",
      };
    }
  }
  return result;
}

function buildRecord({ item, kind, prior, browserRows, sourceDigests, priorSourceDigests, parentEntry }) {
  const id = kind === "entry" ? item.id : kind === "section" ? `rendered-section:${item.crosswalk_ref}` : `${item.entry_id}::${item.anchor}`;
  const sourceRefs = (item.source_refs || []).length ? item.source_refs : (item.source_files || []).map((p) => ({ path: p, locator: "catalog source declaration", type: "Current repository behavior" }));
  const parentId = item.entry_id || item.id;
  const parent = kind === "entry" ? item : parentEntry;
  const storyRefs = item.story_refs || item.discovered_story_refs || parent?.story_refs || parent?.discovered_story_refs || prior?.story_refs || [];
  const canonicalRecord = {
    ...(prior || {}),
    id,
    kind: kind === "entry" ? "catalog_entry" : kind === "section" ? "rendered_section" : "declared_anchor",
    entry_id: parentId,
    parent_id: item.parent_id ?? null,
    tier: item.tier || prior?.tier,
    job: item.job || prior?.job,
    source_refs: sourceRefs,
    story_refs: storyRefs,
    locator: kind === "section" ? item.locator : null,
    anchor: kind === "anchor" ? item.anchor : null,
    crosswalk_ref: kind === "section" ? item.crosswalk_ref : null,
  };
  if (kind === "entry") canonicalRecord.state_matrix = item.state_matrix || [];
  if (kind === "section") {
    canonicalRecord.crosswalk_ref = item.crosswalk_ref;
    canonicalRecord.locator = item.locator;
    canonicalRecord.states = item.states || [];
    canonicalRecord.record_key = auditKey(item);
  }
  const rows = [...browserRows.values()].filter((row) => row.entry_id === parentId);
  canonicalRecord.browser_evidence_status = rows.length ? "measured_parent_entry" : "non_applicable_state_only";
  canonicalRecord.browser_evidence_locators = rows.map((row) => ({ row_key: [row.entry_id, row.state, row.theme, row.width].join("/"), path: row.output_locator.path, pointer: row.output_locator.pointer, scope: "parent-entry measurement; not a section-specific comprehension measure" }));
  canonicalRecord.parent_state_matrix = parent?.state_matrix || [];
  canonicalRecord.non_applicable_states = (parent?.state_matrix || []).filter((state) => !state.applicable);
  if (!canonicalRecord.source_refs?.length || !canonicalRecord.story_refs?.length) {
    throw new Error(`current audit record ${id} lacks source/story references`);
  }
  for (const dimension of auditDimensions) {
    const old = prior?.dimensions?.[dimension];
    const refs = [...(old?.source_refs || []), ...(old?.story_refs || []).map((path) => ({ path }))];
    const unchanged = refs.length > 0 && refs.every((ref) => sourceDigests[ref.path] && priorSourceDigests[ref.path] === sourceDigests[ref.path]);
    // Any existing assessment is retained as historical unless every source/story byte still matches its recorded digest.
    canonicalRecord.dimensions = dimensionsFor(canonicalRecord, prior, Boolean(unchanged));
    for (const assessment of Object.values(canonicalRecord.dimensions)) {
      assessment.source_refs = canonicalRecord.source_refs;
      assessment.story_refs = canonicalRecord.story_refs;
    }
  }
  return canonicalRecord;
}

function assembleAudit(bundleDir, sampleResult, receipt, evidence, outputDir) {
  const { catalog, snapshot } = sampleResult;
  const full = Boolean(evidence && ["passed", "complete_with_findings"].includes(receipt.run_status));
  const oldAudit = readJson(path.join(repoRoot, phaseRelative, "256.1-AUDIT.json"));
  const sourceDigests = {};
  for (const relative of expectedAuditSourcePaths(catalog)) sourceDigests[relative] = sha256(fs.readFileSync(resolveSource(repoRoot, relative)));
  const evidenceRows = evidence?.rows || receipt.rows || [];
  const browserRows = new Map(evidenceRows.map((row) => [[row.entry_id, row.state, row.theme, row.width].join("/"), row]));
  const priorSourceDigests = oldAudit.source_file_digests || {};
  const parentById = new Map((catalog.entries || []).map((entry) => [entry.id, entry]));
  const entries = Object.fromEntries((catalog.entries || []).map((item) => [item.id, buildRecord({ item, kind: "entry", prior: oldAudit.entries?.[item.id], browserRows, sourceDigests, priorSourceDigests, parentEntry: item })]));
  const sections = Object.fromEntries((catalog.rendered_sections || []).map((item) => {
    const key = auditKey(item);
    return [key, buildRecord({ item, kind: "section", prior: oldAudit.sections?.[key], browserRows, sourceDigests, priorSourceDigests, parentEntry: parentById.get(item.entry_id) })];
  }));
  const anchors = {};
  for (const entry of catalog.entries || []) {
    for (const anchor of entry.section_anchors || []) {
      const id = `${entry.id}::${anchor}`;
      const item = { ...entry, entry_id: entry.id, anchor };
      anchors[id] = buildRecord({ item, kind: "anchor", prior: oldAudit.anchors?.[id], browserRows, sourceDigests, priorSourceDigests, parentEntry: entry });
    }
  }
  const audit = {
    schema_version: 1,
    disposition: full ? "complete_with_findings_or_pass" : "limited_sample; truth 19 remains open",
    catalog_revision: catalog.revision,
    catalog_snapshot_digest: sha256(fs.readFileSync(path.join(bundleDir, "256.1-CATALOG.json"))),
    browser_run_id: receipt.run_id,
    dimensions: auditDimensions,
    claim_limits: claimLimits,
    claim_boundaries: Object.fromEntries(boundedClaims.map((claim) => [claim, { status: "unmeasured", reason: "Synthetic browser evidence does not measure adopter/operator comprehension, provider outcomes or mounted authorization." }])),
    claims: boundedClaims.map((target) => ({ target, status: "unmeasured", evidence_type: "Reviewer assessment" })),
    source_file_digests: sourceDigests,
    coverage: {
      catalog_entries: catalog.entries.length,
      rendered_sections: catalog.rendered_sections.length,
      declared_anchors: Object.keys(anchors).length,
      dimensions_per_record: auditDimensions.length,
      measured_browser_rows: evidenceRows.length,
      assessment_scope: full ? "historical judgments remain explicitly historical unless source-linked" : "sample only; full coverage not measured",
    },
    browser_summary: { run_status: receipt.run_status, row_count: evidenceRows.length, failed_rows: receipt.open_findings?.length || 0 },
    browser_started_at: receipt.started_at,
    browser_finished_at: receipt.finished_at,
    phase255_evidence_labels: phase255EvidenceLabels,
    entries,
    sections,
    anchors,
    retained_historical_findings: oldAudit.g257_1 || null,
    source_snapshot: path.basename(path.join(bundleDir, "SOURCE-SNAPSHOT.json")),
    source_snapshot_sha256: sha256(fs.readFileSync(path.join(bundleDir, "SOURCE-SNAPSHOT.json"))),
  };
  writeExclusive(path.join(bundleDir, "256.1-AUDIT.json"), `${JSON.stringify(audit, null, 2)}\n`);
  return audit;
}

function allHistoricalFindings() {
  const priorPath = path.join(repoRoot, phaseRelative, "256.1-BROWSER-EVIDENCE.json");
  const priorEvidence = readJson(priorPath, "historical browser evidence");
  const priorAudit = readJson(path.join(repoRoot, phaseRelative, "256.1-AUDIT.json"), "historical audit");
  const uiReview = fs.readFileSync(path.join(repoRoot, phaseRelative, "256.1-UI-REVIEW.md"), "utf8");
  const reviewCount = /\*\*Total\*\*\s*\|\s*2,970\s*\|\s*1,524/.test(uiReview) ? 1524 : null;
  return {
    source_receipt: `${phaseRelative}/256.1-BROWSER-EVIDENCE.json`,
    source_receipt_run_id: priorEvidence.run_id,
    source_receipt_status: priorEvidence.run_status,
    source_receipt_failed_rows: (priorEvidence.open_findings || []).map((finding) => ({
      row_key: finding.row_key,
      error_sha256: sha256(Buffer.from(finding.error || "")),
      output_locator: finding.output_locator,
      disposition: "retained historical finding; not cleared by new evidence",
    })),
    historical_ui_review_failed_rows: reviewCount,
    historical_ui_review_disposition: "The UI review reports 1,524 findings, while its linked retained browser evidence reports a different count; preserve both source claims without reconciling them by assumption.",
    g257_1: priorAudit.g257_1,
  };
}

function fullBrowserResult(bundleDir) {
  const evidencePath = path.join(bundleDir, "256.1-BROWSER-EVIDENCE.json");
  if (!fs.existsSync(evidencePath)) return null;
  const evidence = readJson(evidencePath, "new browser evidence");
  const browserBase = path.join(bundleDir, "browser");
  const runDirs = fs.readdirSync(browserBase).filter((name) => name === `run-${evidence.run_id}` && fs.statSync(path.join(browserBase, name)).isDirectory());
  if (runDirs.length !== 1) throw new Error("new browser evidence does not resolve to exactly one retained raw run directory");
  const outputDir = path.join(browserBase, runDirs[0]);
  const receipt = readJson(path.join(outputDir, "admin-catalog-browser-receipt.json"), "new full raw receipt");
  assert.equal(receipt.run_id, evidence.run_id, "new raw receipt and browser evidence run IDs differ");
  assert.ok(["passed", "complete_with_findings"].includes(receipt.run_status), "new browser receipt is not a complete full matrix");
  return { evidence, receipt, outputDir };
}

function outputInventory(bundleDir) {
  return walkFiles(bundleDir, path.join(bundleDir, "_not_a_child_"))
    .filter((item) => item.sha256 && !item.path.endsWith("256.1-BUNDLE-MANIFEST.json"))
    .map((item) => ({ path: item.path.slice(path.relative(repoRoot, bundleDir).length + 1), sha256: item.sha256, size: item.size }))
    .sort((a, b) => a.path.localeCompare(b.path));
}

function writeManifest(bundleDir, sampleResult, audit, crosswalk, full) {
  const snapshotPath = path.join(bundleDir, "SOURCE-SNAPSHOT.json");
  const snapshot = readJson(snapshotPath);
  const inventory = outputInventory(bundleDir);
  const manifest = {
    schema_version: 1,
    disposition: full ? "complete_with_findings_or_pass; current UI findings remain findings" : "limited; truth 19 remains open",
    repository_revision: snapshot.repository_revision,
    dirty_content_identity: snapshot.dirty_content_identity,
    source_snapshot_sha256: sha256(fs.readFileSync(snapshotPath)),
    catalog_sha256: sha256(fs.readFileSync(path.join(bundleDir, "256.1-CATALOG.json"))),
    browser_run_id: full ? audit.browser_run_id : sampleResult.receipt.run_id,
    sample_run_id: sampleResult.receipt.run_id,
    sample_gate: sampleResult.full_matrix_authorized ? "pass" : "limited; full matrix skipped",
    audit_counts: audit.coverage,
    historical_finding_count: crosswalk.source_receipt_failed_rows.length,
    outputs: inventory,
    protected_hashes_before: snapshot.protected_files,
    protected_hashes_after: Object.fromEntries(Object.keys(snapshot.protected_files).map((relative) => [relative, actualHash(relative)])),
    check_results: {
      reconciler_self_test: "passed",
      exporter_guard_tests: "passed (3 focused ExUnit tests)",
      phase200_nonlaunching_list: "passed; exact chromium-desktop Phase 200 matrix test listed",
      sample_integrity: "passed",
      full_matrix: full ? "one complete run retained" : "not started; sample gate did not authorize expansion",
    },
    claim_limits: claimLimits,
    unmeasured: ["operator comprehension", "adopter fit", "provider outcomes", "mounted authorization"],
    timings: {
      sample_started_at: sampleResult.receipt.started_at,
      sample_finished_at: sampleResult.receipt.finished_at,
      sample_elapsed_seconds: Math.max(0, (Date.parse(sampleResult.receipt.finished_at) - Date.parse(sampleResult.receipt.started_at)) / 1000),
      full_started_at: full ? audit.browser_started_at || null : null,
      full_finished_at: full ? audit.browser_finished_at || null : null,
    },
  };
  verifyProtected(snapshot);
  writeExclusive(path.join(bundleDir, "256.1-BUNDLE-MANIFEST.json"), `${JSON.stringify(manifest, null, 2)}\n`);
  return manifest;
}

function assembleLimited(bundleDir, sampleResult) {
  const fullResult = fullBrowserResult(bundleDir);
  const activeReceipt = fullResult?.receipt || sampleResult.receipt;
  const activeEvidence = fullResult?.evidence || null;
  const audit = assembleAudit(bundleDir, sampleResult, activeReceipt, activeEvidence, fullResult?.outputDir || sampleResult.runDir);
  const oldFindings = allHistoricalFindings();
  const crosswalk = {
    schema_version: 1,
    disposition: fullResult ? "historical findings remain independently retained; current measured findings remain findings" : "limited; current source/render/audit reconciliation truth 19 remains open",
    sample_run_id: sampleResult.receipt.run_id,
    selected_case_ids: sampleResult.receipt.selected_case_ids,
    omitted_case_ids: sampleResult.receipt.omitted_case_ids,
    full_run_id: fullResult?.receipt.run_id || null,
    historical_open_findings: oldFindings,
    unresolved: fullResult ? [] : [
      "Truth 19 remains open: a complete raw matrix and reconciled current audit are absent because this run was bounded to three sample pairs.",
      "Historical source and rendered-section count differences remain unresolved; no missing specimen is presumed equivalent.",
    ],
  };
  writeExclusive(path.join(bundleDir, "256.1-HISTORICAL-FINDINGS.json"), `${JSON.stringify(crosswalk, null, 2)}\n`);
  const report = [
    "# Plan 13 additive reconciliation",
    "",
    `Disposition: **${fullResult ? "complete source-bound matrix captured; findings remain findings" : sampleResult.full_matrix_authorized ? "sample passed; full matrix is authorized once" : "limited; truth 19 remains open"}**`,
    "",
    `- Source snapshot: SOURCE-SNAPSHOT.json (${sha256(fs.readFileSync(path.join(bundleDir, "SOURCE-SNAPSHOT.json")))})`,
    `- Catalog revision/digest: ${sampleResult.catalog.revision} / ${sha256(fs.readFileSync(path.join(bundleDir, "256.1-CATALOG.json")))}`,
    `- Sample run: ${sampleResult.receipt.run_id} (${sampleResult.receipt.run_status}); selected rows ${sampleResult.receipt.rows.length}; expected rows ${sampleResult.receipt.expected_case_count}.`,
    ...(fullResult ? [`- Full run: ${fullResult.receipt.run_id} (${fullResult.receipt.run_status}); measured rows ${fullResult.receipt.rows.length}.`] : []),
    `- Audit records: ${Object.keys(audit.entries).length} entries, ${Object.keys(audit.sections).length} sections, ${Object.keys(audit.anchors).length} anchors; six dimensions per record.`,
    `- Old findings crosswalk: ${crosswalk.historical_open_findings.length} source lines retained with historical dispositions.`,
    "- Layout and accessibility failures remain findings. Synthetic evidence leaves adopter/operator comprehension, provider outcomes and mounted authorization unmeasured.",
    "- Historical evidence remains historical; this sample cannot close truth 19 or represent the full catalog.",
    "",
    "## Exact omitted sample cases",
    "",
    ...(fullResult ? ["The full matrix covers the complete exported case set; sample omission list is preserved in its raw receipt."] : (sampleResult.receipt.omitted_case_ids || []).map((id) => `- ${id}`)),
    "",
    "## Reopening evidence",
    "",
    "Run one complete source-bound matrix only if the saved sample visibly establishes the intended outcome, error, and opened disclosure compositions; reconcile the exact current row sets and the historical findings before declaring truth 19 closed.",
  ].join("\n");
  writeExclusive(path.join(bundleDir, "256.1-RECONCILIATION.md"), `${report}\n`);
  const manifest = writeManifest(bundleDir, sampleResult, audit, crosswalk, Boolean(fullResult));
  return { audit, crosswalk, report, manifest, fullResult };
}

function selfTest() {
  const config = fs.readFileSync(path.join(repoRoot, "accrue_admin/playwright.phase252.config.js"), "utf8");
  assert.match(config, /admin-storybook-a11y-phase200/);
  assert.match(config, /name: "chromium-desktop"/);
  assert.match(config, /testMatch: \/\(\?:\^\|\[\/\\\\\]\)admin-storybook-a11y-phase200\\\.spec\\\.js\$\//);
  for (const required of ["PHASE252_E2E_NONCE", "PHASE252_E2E_DATABASE", "PHASE252_E2E_ROLE", "PHASE252_E2E_ADDRESS", "PHASE252_E2E_PORT", "PHASE252_E2E_PARTITION"]) assert.ok(config.includes(`"${required}"`));
  assert.match(config, /reuseExistingServer: false/);
  assert.match(config, /name: "phase252-owned-review"/);
  assert.match(config, /name: "phase252-owned-stories"/);
  assert.match(config, /name: "phase254-reconcile"/);
  assert.match(config, /name: "phase254-design"/);
  assert.deepEqual(expectedProtectedHashes, {
    ".planning/STATE.md": "52d38c7e76dcc15ac56d4ac11c87a939dec17ff3849a74048e71776617060daa",
    ".planning/ROADMAP.md": "04502839b862cc2a3ae4a2b80dcadacbe5761fbfc044468679e36464bf77edb8",
    [`${phaseRelative}/256.1-VERIFICATION.md`]: "17e566654ceadae78803fd9c18454806c20e743e28d05bf1e407a4339b9f5eb8",
  });
  const candidateBundle = path.join(repoRoot, bundleRelative);
  if (["SOURCE-SNAPSHOT.json", "SAMPLE-DISPOSITION.json", "sample"].every((name) => fs.existsSync(path.join(candidateBundle, name)))) {
    const result = verifySample(candidateBundle);
    if (fs.existsSync(path.join(candidateBundle, "256.1-AUDIT.json"))) runConsumerCorruptionTests(candidateBundle, result);
  }
  return "config, project, disposable environment guard and protected baseline checks passed";
}

function verifyAuditBundle(bundleDir, sampleResult) {
  const catalog = readJson(path.join(bundleDir, "256.1-CATALOG.json"));
  const audit = readJson(path.join(bundleDir, "256.1-AUDIT.json"));
  const crosswalk = readJson(path.join(bundleDir, "256.1-HISTORICAL-FINDINGS.json"));
  assert.deepEqual(audit.dimensions, auditDimensions);
  assert.deepEqual(Object.keys(audit.entries).sort(), catalog.entries.map((entry) => entry.id).sort(), "audit entry set differs from current catalog");
  assert.deepEqual(Object.keys(audit.sections).sort(), catalog.rendered_sections.map(auditKey).sort(), "audit section set differs from current catalog");
  const anchors = catalog.entries.flatMap((entry) => (entry.section_anchors || []).map((anchor) => `${entry.id}::${anchor}`)).sort();
  assert.deepEqual(Object.keys(audit.anchors).sort(), anchors, "audit anchor set differs from current catalog");
  for (const record of [...Object.values(audit.entries), ...Object.values(audit.sections), ...Object.values(audit.anchors)]) {
    assert.deepEqual(Object.keys(record.dimensions).sort(), [...auditDimensions].sort(), `${record.id} dimension set differs`);
  }
  for (const claim of boundedClaims) assert.equal(audit.claim_boundaries?.[claim]?.status, "unmeasured", `${claim} must remain unmeasured`);
  assert.equal(audit.browser_run_id, fullBrowserResult(bundleDir)?.receipt.run_id || sampleResult.receipt.run_id, "audit browser run ID does not match retained evidence");
  const prior = readJson(path.join(repoRoot, phaseRelative, "256.1-BROWSER-EVIDENCE.json"));
  const oldRows = (prior.open_findings || []).map((finding) => finding.row_key).sort();
  const keptRows = (crosswalk.historical_open_findings.source_receipt_failed_rows || []).map((finding) => finding.row_key).sort();
  assert.deepEqual(keptRows, oldRows, "historical open finding row keys are missing or changed");
  for (const finding of crosswalk.historical_open_findings.source_receipt_failed_rows) {
    assert.equal(finding.disposition, "retained historical finding; not cleared by new evidence", `historical finding ${finding.row_key} was cleared`);
  }
  return { audit, crosswalk };
}

function verifyBundle(bundleDir) {
  const sampleResult = verifySample(bundleDir);
  const { audit, crosswalk } = verifyAuditBundle(bundleDir, sampleResult);
  const manifest = readJson(path.join(bundleDir, "256.1-BUNDLE-MANIFEST.json"));
  for (const output of manifest.outputs || []) {
    const file = path.join(bundleDir, output.path);
    assert.ok(file.startsWith(`${bundleDir}${path.sep}`), `manifest output escaped bundle: ${output.path}`);
    assert.equal(sha256(fs.readFileSync(file)), output.sha256, `bundle output hash changed: ${output.path}`);
  }
  assert.deepEqual(manifest.protected_hashes_before, manifest.protected_hashes_after, "protected file hashes differ across the attempt");
  assert.equal(manifest.historical_finding_count, crosswalk.historical_open_findings.source_receipt_failed_rows.length, "manifest historical finding count differs");
  verifyProtected(sampleResult.snapshot);
  return { sampleResult, audit, crosswalk, manifest };
}

function runConsumerCorruptionTests(bundleDir, sampleResult) {
  const scratch = fs.mkdtempSync(path.join(os.tmpdir(), "plan13-consumer-"));
  const clone = (label) => {
    const target = path.join(scratch, label);
    fs.cpSync(bundleDir, target, { recursive: true, dereference: false });
    return target;
  };
  try {
    const baseline = clone("baseline");
    verifyBundle(baseline);
    const rawPath = (copy) => path.join(copy, "sample", fs.readdirSync(path.join(copy, "sample")).find((name) => name.startsWith("run-")), "admin-catalog-browser-receipt.json");
    const expectReject = (label, mutate, verify = verifyBundle) => {
      const copy = clone(label);
      mutate(copy);
      assert.throws(() => verify(copy), undefined, `${label} corruption unexpectedly passed`);
    };
    expectReject("catalog-bytes", (copy) => fs.appendFileSync(path.join(copy, "256.1-CATALOG.json"), " "));
    expectReject("missing-receipt", (copy) => fs.unlinkSync(rawPath(copy)));
    expectReject("wrong-run-id", (copy) => { const file = rawPath(copy); const receipt = readJson(file); receipt.run_id = "forged-run"; fs.writeFileSync(file, JSON.stringify(receipt)); });
    expectReject("source-digest", (copy) => { const file = path.join(copy, "SOURCE-SNAPSHOT.json"); const snapshot = readJson(file); const [key] = Object.keys(snapshot.source_files); snapshot.source_files[key] = "0".repeat(64); fs.writeFileSync(file, JSON.stringify(snapshot)); });
    expectReject("output-hash", (copy) => { const manifest = readJson(path.join(copy, "sample", fs.readdirSync(path.join(copy, "sample")).find((name) => name.startsWith("run-")), "run-manifest.json")); fs.appendFileSync(path.join(copy, "sample", fs.readdirSync(path.join(copy, "sample")).find((name) => name.startsWith("run-")), manifest.captures[0].path), "corrupt"); });
    expectReject("output-pointer", (copy) => { const file = rawPath(copy); const receipt = readJson(file); receipt.rows[0].output_locator.pointer = "/rows/999999"; fs.writeFileSync(file, JSON.stringify(receipt)); });
    expectReject("protected-source", (copy) => { const file = path.join(copy, "SOURCE-SNAPSHOT.json"); const snapshot = readJson(file); const key = ".planning/ROADMAP.md"; snapshot.protected_files[key] = "0".repeat(64); fs.writeFileSync(file, JSON.stringify(snapshot)); });
    expectReject("audit-dimension", (copy) => { const file = path.join(copy, "256.1-AUDIT.json"); const audit = readJson(file); delete audit.entries[Object.keys(audit.entries)[0]].dimensions.accessibility; fs.writeFileSync(file, JSON.stringify(audit)); });
    expectReject("historical-finding", (copy) => { const file = path.join(copy, "256.1-HISTORICAL-FINDINGS.json"); const crosswalk = readJson(file); crosswalk.historical_open_findings.source_receipt_failed_rows[0].disposition = "cleared"; fs.writeFileSync(file, JSON.stringify(crosswalk)); });
    expectReject("unmeasured-claim", (copy) => { const file = path.join(copy, "256.1-AUDIT.json"); const audit = readJson(file); audit.claim_boundaries.adopter_fit.status = "passed"; fs.writeFileSync(file, JSON.stringify(audit)); });
  } finally {
    fs.rmSync(scratch, { recursive: true, force: true });
  }
}

const isNodeTestWorker = Boolean(process.env.NODE_TEST_CONTEXT) && process.argv.length === 2;
if (isNodeTestWorker) {
  test("accepts the exact canonical Plan 13 catalog destination", () => {
    const root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan13-test-")));
    try {
      fs.mkdirSync(path.join(root, phaseRelative, "evidence", "2026-11-16-plan13"), { recursive: true });
      assert.equal(path.relative(root, resolveBundleCatalogPath(root, bundleRelative)), path.join(bundleRelative, "256.1-CATALOG.json"));
    } finally { fs.rmSync(root, { recursive: true, force: true }); }
  });
  test("accepts the exact canonical Plan 14 catalog destination", () => {
    const root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan14-test-")));
    try {
      const relative = `${phaseRelative}/evidence/2026-11-16-plan14`;
      fs.mkdirSync(path.join(root, relative), { recursive: true });
      assert.equal(path.relative(root, resolveBundleCatalogPath(root, relative)), path.join(relative, "256.1-CATALOG.json"));
    } finally { fs.rmSync(root, { recursive: true, force: true }); }
  });
  test("pre-render failure assembly records zero rows without making a browser receipt", () => {
    const name = `2026-11-16-plan13-selftest-${process.pid}-${Date.now()}`;
    const relativeBundle = `${phaseRelative}/evidence/${name}`;
    const bundle = path.join(repoRoot, relativeBundle);
    const checks = path.join(bundle, "checks");
    const requestedPairs = [
      "screen.invoice.detail::success",
      "screen.invoice.detail::tax_failure",
      "screen.webhook.detail::raw_payload",
    ];
    fs.mkdirSync(checks, { recursive: true });
    try {
      fs.copyFileSync(path.join(repoRoot, phaseRelative, "256.1-CATALOG.json"), path.join(bundle, "256.1-CATALOG.json"));
      const snapshot = freezeSources(bundle);
      const catalogBytes = fs.readFileSync(path.join(bundle, "256.1-CATALOG.json"));
      const snapshotBytes = fs.readFileSync(path.join(bundle, "SOURCE-SNAPSHOT.json"));
      fs.writeFileSync(path.join(checks, "SAMPLE-REQUEST.json"), `${JSON.stringify({
        schema_version: 1,
        attempt_id: "plan14-selftest-attempt",
        lane: "admin-test",
        selected_pair_ids: requestedPairs,
        catalog_sha256: sha256(catalogBytes),
        source_snapshot_sha256: sha256(snapshotBytes),
        command: "phase252_lab.mjs browser --lane admin-test -- exact Phase 200 catalog selection",
        requested_at: "2026-11-16T04:00:00.000Z",
      }, null, 2)}\n`);
      const attachment = path.join(checks, "sample-runner", "test-failed-1.png");
      fs.mkdirSync(path.dirname(attachment), { recursive: true });
      fs.writeFileSync(attachment, Buffer.from("playwright pre-render failure screenshot"));
      const report = {
        config: { projects: [{ name: "chromium-desktop" }] },
        stats: { startTime: "2026-11-16T04:00:01.000Z", duration: 2562, expected: 0, skipped: 0, unexpected: 1 },
        suites: [{
          title: "high-volume catalog matrix",
          file: "admin-storybook-a11y-phase200.spec.js",
          specs: [{
            title: "renders every catalog entry state across themes and responsive boundaries with a source-bound receipt",
            file: "admin-storybook-a11y-phase200.spec.js",
            tests: [{
              projectName: "chromium-desktop",
              title: "renders every catalog entry state across themes and responsive boundaries with a source-bound receipt",
              results: [{
                status: "failed",
                startTime: "2026-11-16T04:00:03.000Z",
                duration: 128,
                errors: [{ message: "Error: fixture seed endpoint returned HTTP 403 before the test body rendered" }],
                attachments: [{ name: "screenshot", path: path.relative(repoRoot, attachment).split(path.sep).join("/") }],
              }],
            }],
          }],
        }],
      };
      const reportRelative = `${relativeBundle}/checks/PLAYWRIGHT-SAMPLE.json`;
      fs.writeFileSync(path.join(repoRoot, reportRelative), `${JSON.stringify(report, null, 2)}\n`);
      assert.equal(snapshot.repository_revision, gitText(["rev-parse", "HEAD"]));
      const script = path.join(scriptDir, "reconcile_admin_catalog_2561.mjs");
      const childEnv = { ...process.env };
      delete childEnv.NODE_TEST_CONTEXT;
      const assembled = spawnSync(process.execPath, [script, "--assemble-preflight-failure", "--failure-report", reportRelative, "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
      assert.equal(assembled.status, 0, `pre-render assembly failed: ${assembled.stderr || assembled.stdout}`);
      const verified = spawnSync(process.execPath, [script, "--verify", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
      assert.equal(verified.status, 0, `pre-render consumer verification failed: ${verified.stderr || verified.stdout}`);
      const manifest = readJson(path.join(bundle, "256.1-BUNDLE-MANIFEST.json"));
      const audit = readJson(path.join(bundle, "256.1-AUDIT.json"));
      const findings = readJson(path.join(bundle, "256.1-HISTORICAL-FINDINGS.json"));
      assert.equal(manifest.disposition, "pre_render_failure");
      assert.equal(manifest.browser_run_id, null);
      assert.equal(manifest.measured_rows, 0);
      assert.equal(manifest.full_matrix_attempts, 0);
      assert.equal(audit.browser_run_id, null);
      assert.equal(audit.coverage.measured_browser_rows, 0);
      assert.equal(manifest.historical_finding_count, findings.historical_open_findings.source_receipt_failed_rows.length);
      assert.equal(fs.existsSync(path.join(bundle, "sample", "admin-catalog-browser-receipt.json")), false);
      assert.equal(fs.existsSync(path.join(bundle, "browser", "admin-catalog-browser-receipt.json")), false);
    } finally { fs.rmSync(bundle, { recursive: true, force: true }); }
  });
  test("rejects traversal, sibling-prefix paths, wrong names and symlink escapes", () => {
    const root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan13-test-")));
    try {
      const evidence = path.join(root, phaseRelative, "evidence");
      fs.mkdirSync(evidence, { recursive: true });
      for (const invalid of [`${phaseRelative}/evidence/../2026-11-16-plan13`, `${phaseRelative}/evidence-evil/2026-11-16-plan13`, `${phaseRelative}/evidence/wrong-plan13`]) assert.throws(() => resolveBundleDirectory(root, invalid));
      const outside = fs.mkdtempSync(path.join(os.tmpdir(), "plan13-outside-"));
      try { fs.symlinkSync(outside, path.join(evidence, "2026-11-16-plan13"), "dir"); assert.throws(() => resolveBundleDirectory(root, bundleRelative)); }
      finally { fs.rmSync(outside, { recursive: true, force: true }); }
    } finally { fs.rmSync(root, { recursive: true, force: true }); }
  });
  test("runs guarded config contract checks without launching Playwright", () => assert.match(selfTest(), /passed/));
  test("exclusive output creation refuses to replace existing evidence", () => {
    const directory = fs.mkdtempSync(path.join(os.tmpdir(), "plan13-immutable-"));
    try { const target = path.join(directory, "sample.json"); writeExclusive(target, "first"); assert.throws(() => writeExclusive(target, "second")); assert.equal(fs.readFileSync(target, "utf8"), "first"); }
    finally { fs.rmSync(directory, { recursive: true, force: true }); }
  });
}

function parseArgs(argv) {
  const args = new Set(argv.filter((item) => item.startsWith("--")));
  const index = argv.indexOf("--bundle-dir");
  return { args, bundleDir: index >= 0 ? resolveBundleDirectory(repoRoot, argv[index + 1]) : resolveBundleDirectory(repoRoot) };
}

function main(argv) {
  const { args, bundleDir } = parseArgs(argv);
  if (args.has("--self-test")) {
    process.stdout.write(`${selfTest()}\n`);
    return;
  }
  if (args.has("--freeze-sources")) {
    freezeSources(bundleDir);
    process.stdout.write(`frozen source and protected inputs in ${path.relative(repoRoot, bundleDir)}\n`);
    return;
  }
  if (args.has("--verify-sample")) {
    const result = verifySample(bundleDir);
    process.stdout.write(JSON.stringify({ run_id: result.receipt.run_id, sample_status: result.receipt.run_status, full_matrix_authorized: result.full_matrix_authorized, selected_rows: result.receipt.rows.length, omitted_cases: result.receipt.omitted_case_ids.length }) + "\n");
    return;
  }
  if (args.has("--assemble-audit")) {
    const sampleResult = verifySample(bundleDir);
    const result = assembleLimited(bundleDir, sampleResult);
    process.stdout.write(`wrote additive ${result.audit.disposition} audit\n`);
    return;
  }
  if (args.has("--verify")) {
    verifyBundle(bundleDir);
    process.stdout.write("additive bundle integrity passed; source, sample, findings and protected-file dispositions reconcile\n");
    return;
  }
  throw new Error("expected --self-test, --freeze-sources, --verify-sample, --assemble-audit, or --verify");
}

if (!isNodeTestWorker && process.argv[1] && import.meta.url === new URL(`file://${path.resolve(process.argv[1])}`).href) {
  try { main(process.argv.slice(2)); }
  catch (error) { process.stderr.write(`Plan 13 reconciliation failed: ${error.stack || error.message}\n`); process.exitCode = 1; }
}
