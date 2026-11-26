#!/usr/bin/env node

import { createHash } from "node:crypto";
import { execFileSync } from "node:child_process";
import { existsSync, lstatSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, realpathSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");
const PHASE_DIR = ".planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint";
const DEFAULT_EVIDENCE = path.join(PHASE_DIR, "265-EVIDENCE.json");
const DEFAULT_FINDINGS = path.join(PHASE_DIR, "265-FINDINGS.json");
const ARCHIVE_DIR = ".planning/milestones/v1.71-phases";
const CATALOG_PATH = ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-CATALOG.json";
const DISPOSITIONS = new Set(["fix", "remove", "consolidate", "reshape", "retain-with-reason", "defer"]);
const TIERS = new Set(["Primitive", "Pattern", "Area", "Screen", "Flow"]);
const PHASE263_FLAGS = [
  "Keep Storybook controls non-dispatching and do not present them as mounted-authorization evidence.",
  "Keep implementation within the approved refund scope.",
  "Do not reject supported Braintree-settling or missing-evidence payments solely because unrelated metadata is absent.",
  "Keep pending, declined, and unconfirmed outcomes truthful; do not promise a safe automatic retry.",
  "Do not use static screenshots to claim provider results, mounted guards, or operator comprehension.",
  "Keep the UIQ-09 edge probe unclassified and unresolved.",
  "Keep the UIQ-10 edge probe unclassified and unresolved.",
];

function fail(message) {
  throw new Error(message);
}

function assert(condition, message) {
  if (!condition) fail(message);
}

function digest(bytes) {
  return createHash("sha256").update(bytes).digest("hex");
}

function insideRoot(root, relativePath, label) {
  assert(typeof relativePath === "string" && relativePath.length > 0, `${label}: path is required`);
  const absoluteRoot = path.resolve(root);
  const realRoot = realpathSync(absoluteRoot);
  const phase = /^\.planning\/phases\/(26[2-5]-[a-z0-9-]+)\//.exec(relativePath)?.[1];
  const archivedPhase = phase && path.join(ARCHIVE_DIR, phase);
  // Manifests keep the paths that were in use when their evidence was captured.
  const useArchive = archivedPhase &&
    !existsSync(path.join(absoluteRoot, ".planning/phases", phase)) &&
    existsSync(path.join(absoluteRoot, archivedPhase));
  const location = useArchive
    ? relativePath.replace(".planning/phases/", `${ARCHIVE_DIR}/`)
    : relativePath;
  const absolute = path.resolve(absoluteRoot, location);
  assert(
    absolute === absoluteRoot || absolute.startsWith(`${absoluteRoot}${path.sep}`),
    `${label}: path escapes repository root`,
  );

  let current = absoluteRoot;
  const relative = path.relative(absoluteRoot, absolute);
  for (const segment of relative.split(path.sep).filter(Boolean)) {
    current = path.join(current, segment);
    try {
      const metadata = lstatSync(current);
      assert(!metadata.isSymbolicLink(), `${label}: path contains a symlink component`);
      const realCurrent = realpathSync(current);
      assert(
        realCurrent === realRoot || realCurrent.startsWith(`${realRoot}${path.sep}`),
        `${label}: canonical path escapes repository root`,
      );
    } catch (error) {
      if (error.code === "ENOENT") break;
      throw error;
    }
  }

  return absolute;
}

function loadJson(filePath, label) {
  try {
    return JSON.parse(readFileSync(filePath, "utf8"));
  } catch (error) {
    fail(`${label}: cannot read valid JSON (${error.message})`);
  }
}

function snapshotKey(revision, sourcePath, sha256) {
  return `${revision}\n${sourcePath}\n${sha256}`;
}

function readBoundSource(root, binding, sourceMap, label, allowWorkingFallback = false) {
  assert(
    binding.git_revision === "working-tree" || /^[a-f0-9]{40,64}$/.test(binding.git_revision || ""),
    `${label}: source revision must be working-tree or a full commit object ID`,
  );

  let snapshotPath = sourceMap?.[snapshotKey(binding.git_revision, binding.path, binding.sha256)];
  if (!snapshotPath && sourceMap) {
    const prefix = `${binding.git_revision}\n${binding.path}\n`;
    snapshotPath = Object.entries(sourceMap).find(([key]) => key.startsWith(prefix))?.[1];
  }
  if (!snapshotPath && binding.snapshot_path) snapshotPath = binding.snapshot_path;
  if (snapshotPath) return readFileSync(insideRoot(root, snapshotPath, `${label} snapshot`));

  const absolute = insideRoot(root, binding.path, label);
  if (binding.git_revision === "working-tree") return readFileSync(absolute);

  let committed;
  try {
    committed = execFileSync(
      "git",
      ["show", "--end-of-options", `${binding.git_revision}:${binding.path}`],
      { cwd: root, maxBuffer: 8 * 1024 * 1024 },
    );
  } catch (error) {
    if (!allowWorkingFallback) throw error;
  }
  if (committed && digest(committed) === binding.sha256) return committed;

  if (allowWorkingFallback && existsSync(absolute)) {
    const workingTree = readFileSync(absolute);
    if (digest(workingTree) === binding.sha256) return workingTree;
  }
  return committed || Buffer.alloc(0);
}

function checkBinding(root, binding, sourceMap, label, allowWorkingFallback = false) {
  assert(binding && typeof binding === "object", `${label}: source binding is required`);
  assert(/^[a-f0-9]{64}$/.test(binding.sha256 || ""), `${label}: source SHA-256 is malformed`);
  const bytes = readBoundSource(root, binding, sourceMap, label, allowWorkingFallback);
  assert(digest(bytes) === binding.sha256, `${label}: source binding hash mismatch for ${binding.path}`);
}

function checkArtifact(root, artifact, label) {
  const absolute = insideRoot(root, artifact.path, label);
  const bytes = readFileSync(absolute);
  assert(/^[a-f0-9]{64}$/.test(artifact.sha256 || ""), `${label}: SHA-256 is malformed`);
  assert(digest(bytes) === artifact.sha256, `${label}: hash mismatch for ${artifact.path}`);
  if (artifact.bytes != null) assert(bytes.length === artifact.bytes, `${label}: byte count mismatch for ${artifact.path}`);
  return bytes;
}

function validatePhase264Index(root, artifact, sourceMap) {
  const index = loadJson(insideRoot(root, artifact.path, artifact.id), `${artifact.id} index`);
  assert(index.schema === "phase264-evidence-index-v1", `${artifact.id}: unsupported index schema`);
  assert(Array.isArray(index.images) && index.images.length > 0, `${artifact.id}: image records are required`);
  const selectedSet = index.selected_sets?.current_tree_reverification_after;
  assert(typeof selectedSet === "string" && selectedSet.length > 0, `${artifact.id}: current re-verification set is required`);
  const selectedImages = index.images.filter((image) => image.path.includes(`/${selectedSet}/`));
  assert(selectedImages.length > 0, `${artifact.id}: current re-verification images are missing`);
  const manifests = new Map();
  for (const [indexPosition, image] of selectedImages.entries()) {
    checkArtifact(root, image, `${artifact.id} image ${indexPosition + 1}`);
    assert(image.capture_manifest && image.source_revision, `${artifact.id} image ${indexPosition + 1}: source manifest is required`);
    let manifest = manifests.get(image.capture_manifest);
    if (!manifest) {
      manifest = loadJson(insideRoot(root, image.capture_manifest, `${artifact.id} manifest`), `${artifact.id} manifest`);
      assert(manifest.source_revision, `${artifact.id} manifest: source revision is required`);
      assert(manifest.source_hashes && typeof manifest.source_hashes === "object", `${artifact.id} manifest: source hashes are required`);
      for (const [sourcePath, sha256] of Object.entries(manifest.source_hashes)) {
        checkBinding(root, { path: sourcePath, git_revision: manifest.source_revision, sha256 }, sourceMap, `${artifact.id} manifest source`, true);
      }
      manifests.set(image.capture_manifest, manifest);
    }
    assert(manifest.source_revision === image.source_revision, `${artifact.id} image ${indexPosition + 1}: source revision differs from manifest`);
    const region = manifest.regions?.find((entry) => entry.path === image.path);
    assert(region && region.sha256 === image.sha256 && region.bytes === image.bytes, `${artifact.id} image ${indexPosition + 1}: capture differs from its manifest`);
  }
  return { images: selectedImages.length, manifests: manifests.size };
}

function validate(root = ROOT, evidencePath = insideRoot(root, DEFAULT_EVIDENCE, "evidence ledger"), findingsPath = insideRoot(root, DEFAULT_FINDINGS, "findings ledger")) {
  const evidence = loadJson(evidencePath, "evidence ledger");
  const findings = loadJson(findingsPath, "findings ledger");
  const sourceMapPath = path.join(root, ".phase265-test-source-map.json");
  const sourceMap = existsSync(sourceMapPath) ? loadJson(sourceMapPath, "test source map") : null;
  assert(evidence.schema === "phase265-evidence-v1", "evidence ledger: unsupported schema");
  assert(findings.schema === "phase265-findings-v1", "findings ledger: unsupported schema");
  assert(evidence.phase === 265 && findings.phase === 265, "ledger phase must be 265");

  const coverage = evidence.design_coverage;
  assert(coverage && coverage.surface_count === 5 && coverage.category_count === 8, "design coverage must name five surfaces and eight categories");
  assert(coverage.applicable_combinations === 36 && coverage.resolved === 36 && coverage.unresolved === 0, "design coverage must preserve the 36/36 contract claim");
  assert(coverage.claim_type === "design-analysis-only", "design coverage must remain distinct from runtime evidence");

  const bindingSets = evidence.binding_sets || {};
  let indexedCurrentImages = 0;

  const evidenceIds = new Set();
  for (const set of evidence.capture_sets || []) {
    assert(set.id && !evidenceIds.has(set.id), `duplicate evidence id: ${set.id}`);
    evidenceIds.add(set.id);
    assert(set.route && set.scenario && set.region, `${set.id}: route, scenario and region are required`);
    assert(set.source_revision && set.theme && set.zoom === 100, `${set.id}: source revision, theme and 100% zoom are required`);
    const bindings = Array.isArray(set.source_bindings) ? set.source_bindings : bindingSets[set.source_binding_set];
    assert(Array.isArray(bindings) && bindings.length > 0, `${set.id}: recursive source bindings are required`);
    for (const [index, binding] of bindings.entries()) checkBinding(root, binding, sourceMap, `${set.id} source ${index + 1}`);
    assert(Array.isArray(set.captures) && set.captures.length > 0, `${set.id}: capture list is empty`);
    for (const [index, capture] of set.captures.entries()) {
      assert(capture.viewport?.width > 0 && capture.viewport?.height > 0, `${set.id} capture ${index + 1}: viewport is required`);
      checkArtifact(root, capture, `${set.id} capture ${index + 1}`);
    }
  }

  for (const check of evidence.check_runs || []) {
    assert(check.id && !evidenceIds.has(check.id), `duplicate evidence id: ${check.id}`);
    evidenceIds.add(check.id);
    assert(check.command && check.run_id && check.source_revision && check.outcome, `${check.id}: command/run/source/outcome fields are required`);
    const bindings = Array.isArray(check.source_bindings) ? check.source_bindings : bindingSets[check.source_binding_set];
    assert(Array.isArray(bindings) && bindings.length > 0, `${check.id}: recursive source bindings are required`);
    for (const [index, binding] of bindings.entries()) checkBinding(root, binding, sourceMap, `${check.id} source ${index + 1}`);
    if (check.output_path) checkArtifact(root, { path: check.output_path, sha256: check.output_sha256 }, `${check.id} output`);
  }

  for (const artifact of evidence.reused_artifacts || []) {
    assert(artifact.id && !evidenceIds.has(artifact.id), `duplicate evidence id: ${artifact.id}`);
    evidenceIds.add(artifact.id);
    checkArtifact(root, artifact, `${artifact.id} reused artifact`);
    if (artifact.id === "phase-264-index") indexedCurrentImages = validatePhase264Index(root, artifact, sourceMap).images;
  }

  for (const observation of evidence.reused_observations || []) {
    assert(observation.id && !evidenceIds.has(observation.id), `duplicate evidence id: ${observation.id}`);
    evidenceIds.add(observation.id);
    assert(observation.run_id && observation.source_revision && observation.claim, `${observation.id}: reused run, source revision and claim are required`);
    assert(observation.hash_status === "unpersisted-reused-execution" && observation.sha256 === null, `${observation.id}: unpersisted execution evidence must be labeled without an invented hash`);
    assert(observation.limitation, `${observation.id}: missing evidence limitation`);
  }

  const flagIds = ["P263-01", "P263-02", "P263-03", "P263-04", "P263-05", "P263-06", "P263-07"];
  assert(JSON.stringify((findings.phase263_flags || []).map((flag) => flag.id)) === JSON.stringify(flagIds), "the seven Phase 263 flags must remain present and ordered");
  assert(JSON.stringify(findings.phase263_flags.map((flag) => flag.text)) === JSON.stringify(PHASE263_FLAGS), "Phase 263 flags must match their exact approved wording");
  assert(findings.phase263_flags.every((flag) => flag.status === "unresolved"), "Phase 263 flags must stay unresolved");

  assert(Array.isArray(findings.findings) && findings.findings.length > 0, "findings list is required");
  const findingIds = new Set();
  for (const finding of findings.findings) {
    assert(finding.id && !findingIds.has(finding.id), `duplicate finding id: ${finding.id}`);
    findingIds.add(finding.id);
    assert(TIERS.has(finding.tier), `${finding.id}: canonical catalog tier is required`);
    assert(finding.catalog_id && finding.job && finding.state, `${finding.id}: catalog/job/state linkage is required`);
    assert(finding.source?.path && finding.source?.locator && /^[a-f0-9]{64}$/.test(finding.source.sha256 || ""), `${finding.id}: source path, locator and SHA-256 are required`);
    assert(DISPOSITIONS.has(finding.disposition), `${finding.id}: missing or invalid disposition`);
    assert(finding.owner_consequence && finding.reopen_trigger, `${finding.id}: owner consequence and reopening trigger are required`);
    assert(Array.isArray(finding.adjacent_consumers) && finding.adjacent_consumers.length > 0, `${finding.id}: adjacent-consumer inventory is required`);
    assert(Array.isArray(finding.evidence_refs) && finding.evidence_refs.length > 0, `${finding.id}: evidence references are required`);
    for (const reference of finding.evidence_refs) assert(evidenceIds.has(reference), `${finding.id}: unknown evidence reference ${reference}`);
    checkBinding(root, { path: finding.source.path, sha256: finding.source.sha256, git_revision: finding.source.git_revision || "working-tree" }, sourceMap, `${finding.id} owning source`);
  }
  const catalog = loadJson(insideRoot(root, CATALOG_PATH, "Admin JTBD catalog"), "Admin JTBD catalog");
  const catalogRows = new Map((catalog.entries || []).map((entry) => [entry.id, entry]));
  for (const finding of findings.findings) {
    const row = catalogRows.get(finding.catalog_id);
    assert(row, `${finding.id}: catalog row ${finding.catalog_id} is missing`);
    assert(row.phase265_review?.status === "agent-first-pass-complete-owner-review-pending", `${finding.id}: catalog row is not marked for owner review`);
    assert(row.phase265_review.findings.includes(finding.id), `${finding.id}: catalog row does not link this finding`);
  }
  return { captures: (evidence.capture_sets || []).reduce((count, set) => count + set.captures.length, 0), checks: (evidence.check_runs || []).length, reused: (evidence.reused_artifacts || []).length, findings: findings.findings.length, indexedCurrentImages };
}

function collectTestCopy(tempDir, evidence, findings) {
  assert(readdirSync(tempDir).length === 0, "temporary test copy must start clean");
  const artifactPaths = new Set([CATALOG_PATH]);
  const sourceSpecs = new Map();
  const registerSource = (binding, label, allowWorkingFallback = false) => {
    assert(binding && binding.path && binding.sha256, `${label}: source binding is incomplete`);
    const revision = binding.git_revision || "working-tree";
    const key = snapshotKey(revision, binding.path, binding.sha256);
    sourceSpecs.set(key, {
      path: binding.path,
      git_revision: revision,
      sha256: binding.sha256,
      snapshot_path: binding.snapshot_path,
      allowWorkingFallback,
    });
  };
  const registerArtifact = (relativePath) => artifactPaths.add(relativePath);
  const bindingSets = evidence.binding_sets || {};

  for (const set of evidence.capture_sets || []) {
    const bindings = Array.isArray(set.source_bindings) ? set.source_bindings : bindingSets[set.source_binding_set];
    for (const binding of bindings || []) registerSource(binding, `${set.id} source`);
    for (const capture of set.captures || []) registerArtifact(capture.path);
  }
  for (const check of evidence.check_runs || []) {
    const bindings = Array.isArray(check.source_bindings) ? check.source_bindings : bindingSets[check.source_binding_set];
    for (const binding of bindings || []) registerSource(binding, `${check.id} source`);
    if (check.output_path) registerArtifact(check.output_path);
  }
  for (const artifact of evidence.reused_artifacts || []) {
    registerArtifact(artifact.path);
    if (artifact.id !== "phase-264-index") continue;
    const index = loadJson(insideRoot(ROOT, artifact.path, artifact.id), `${artifact.id} index`);
    const selectedSet = index.selected_sets?.current_tree_reverification_after;
    assert(typeof selectedSet === "string" && selectedSet.length > 0, `${artifact.id}: current re-verification set is required for test copy`);
    for (const image of (index.images || []).filter((entry) => entry.path.includes(`/${selectedSet}/`))) {
      registerArtifact(image.path);
      if (!image.capture_manifest) continue;
      registerArtifact(image.capture_manifest);
      const manifest = loadJson(insideRoot(ROOT, image.capture_manifest, `${artifact.id} manifest`), `${artifact.id} manifest`);
      for (const [sourcePath, sha256] of Object.entries(manifest.source_hashes || {})) {
        registerSource({ path: sourcePath, git_revision: manifest.source_revision, sha256 }, `${artifact.id} manifest source`, true);
      }
    }
  }
  for (const finding of findings.findings || []) {
    registerSource({ path: finding.source?.path, git_revision: finding.source?.git_revision || "working-tree", sha256: finding.source?.sha256 }, `${finding.id} owning source`);
  }

  let artifactCount = 0;
  for (const relativePath of artifactPaths) {
    const source = insideRoot(ROOT, relativePath, "test-copy artifact source");
    const target = insideRoot(tempDir, relativePath, "test-copy artifact target");
    mkdirSync(path.dirname(target), { recursive: true });
    writeFileSync(target, readFileSync(source));
    artifactCount += 1;
  }

  const sourceMap = {};
  let sourceCount = 0;
  for (const [key, binding] of sourceSpecs) {
    const bytes = readBoundSource(ROOT, binding, null, "test-copy source", binding.allowWorkingFallback);
    assert(digest(bytes) === binding.sha256, `test-copy source does not match its declared hash: ${binding.path}`);
    const snapshot = `.phase265-test-sources/${sourceCount}/${binding.path}`;
    const target = insideRoot(tempDir, snapshot, "test-copy source target");
    mkdirSync(path.dirname(target), { recursive: true });
    writeFileSync(target, bytes);
    sourceMap[key] = snapshot;
    sourceCount += 1;
  }
  writeFileSync(path.join(tempDir, ".phase265-test-source-map.json"), JSON.stringify(sourceMap, null, 2) + "\n");

  const evidencePath = insideRoot(tempDir, DEFAULT_EVIDENCE, "test-copy evidence ledger");
  const findingsPath = insideRoot(tempDir, DEFAULT_FINDINGS, "test-copy findings ledger");
  mkdirSync(path.dirname(evidencePath), { recursive: true });
  writeFileSync(evidencePath, JSON.stringify(evidence, null, 2) + "\n");
  writeFileSync(findingsPath, JSON.stringify(findings, null, 2) + "\n");
  return { evidencePath, findingsPath, sourceCount, artifactCount };
}

function selfTest() {
  const evidence = loadJson(insideRoot(ROOT, DEFAULT_EVIDENCE, "evidence ledger"), "evidence ledger");
  const findings = loadJson(insideRoot(ROOT, DEFAULT_FINDINGS, "findings ledger"), "findings ledger");
  const tempDir = mkdtempSync(path.join(os.tmpdir(), "phase265-evidence-selftest-"));
  try {
    const liveBaseline = validate();
    const copied = collectTestCopy(tempDir, evidence, findings);
    const copiedBaseline = validate(tempDir, copied.evidencePath, copied.findingsPath);
    const writeCopy = (name, e, f) => {
      const caseDir = insideRoot(tempDir, path.join("corruptions", name), "corruption copy");
      mkdirSync(caseDir, { recursive: true });
      const evidencePath = path.join(caseDir, "265-EVIDENCE.json");
      const findingsPath = path.join(caseDir, "265-FINDINGS.json");
      writeFileSync(evidencePath, JSON.stringify(e, null, 2) + "\n");
      writeFileSync(findingsPath, JSON.stringify(f, null, 2) + "\n");
      return { evidencePath, findingsPath };
    };
    const expectReject = (name, e, f, expectedText) => {
      const paths = writeCopy(name, e, f);
      let rejected = false;
      try {
        validate(tempDir, paths.evidencePath, paths.findingsPath);
      } catch (error) {
        rejected = String(error.message).includes(expectedText);
      }
      assert(rejected, `${name}: corrupted evidence was not rejected for ${expectedText}`);
    };

    assert(JSON.stringify(liveBaseline) === JSON.stringify(copiedBaseline), "temporary test copy baseline differs from the live ledger baseline");
    console.log(`Phase 265 evidence baseline copied and valid: ${copied.sourceCount} source snapshots, ${copied.artifactCount} referenced artifacts, ${copiedBaseline.captures} captures.`);

    const badCapture = structuredClone(evidence);
    badCapture.capture_sets[0].captures[0].sha256 = "0".repeat(64);
    expectReject("changed-capture-hash", badCapture, findings, "hash mismatch");

    const badSource = structuredClone(evidence);
    badSource.binding_sets[badSource.capture_sets[0].source_binding_set][0].sha256 = "0".repeat(64);
    expectReject("broken-source-binding", badSource, findings, "source binding hash mismatch");

    const badCheckSource = structuredClone(evidence);
    const checkBindingSet = badCheckSource.check_runs.find((check) => check.source_binding_set)?.source_binding_set;
    assert(checkBindingSet, "self-test requires at least one check run with a recursive source-binding set");
    badCheckSource.binding_sets[checkBindingSet][0].sha256 = "0".repeat(64);
    expectReject("broken-check-source-binding", badCheckSource, findings, "source binding hash mismatch");

    const missingDisposition = structuredClone(findings);
    missingDisposition.findings[0].disposition = "";
    expectReject("missing-disposition", evidence, missingDisposition, "missing or invalid disposition");

    symlinkSync(os.tmpdir(), path.join(tempDir, "outside-link"), "dir");
    let symlinkRejected = false;
    try {
      insideRoot(tempDir, "outside-link/host-file", "symlink self-test");
    } catch (error) {
      symlinkRejected = String(error.message).includes("symlink component");
    }
    assert(symlinkRejected, "symlinked evidence path was not rejected");

    let revisionRejected = false;
    try {
      readBoundSource(
        tempDir,
        { path: "missing-source", git_revision: "not-a-full-commit-id", sha256: "0".repeat(64) },
        null,
        "revision self-test",
      );
    } catch (error) {
      revisionRejected = String(error.message).includes("full commit object ID");
    }
    assert(revisionRejected, "malformed source revision was not rejected");
  } finally {
    rmSync(tempDir, { recursive: true, force: true });
  }
  console.log("Phase 265 evidence self-test passed: capture hash, recursive source binding and disposition corruptions rejected; the clean temporary copy was removed.");
}

try {
  const mode = process.argv[2];
  if (mode === "--check") {
    const result = validate();
    console.log(`Phase 265 evidence valid: ${result.captures} captures, ${result.checks} checks, ${result.reused} reused artifacts, ${result.indexedCurrentImages} current Phase 264 images, ${result.findings} findings.`);
  } else if (mode === "--self-test") {
    selfTest();
  } else {
    console.error("Usage: node scripts/dev/phase265_evidence.mjs --check|--self-test");
    process.exitCode = 2;
  }
} catch (error) {
  console.error(`Phase 265 evidence error: ${error.message}`);
  process.exitCode = 1;
}
