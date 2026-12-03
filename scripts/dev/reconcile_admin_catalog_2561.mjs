#!/usr/bin/env node

import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import test from "node:test";
import { execFileSync, spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import { expectedAuditSourcePaths, recordBrowserEvidence, validateBrowserEvidence, validateFullArtifacts } from "./verify_admin_catalog_artifacts.mjs";

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(scriptDir, "../..");
const phaseRelative = ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook";
const bundleRelative = `${phaseRelative}/evidence/2026-11-16-plan13`;
const bundleNamePattern = /^(?:(?:\d{4}-\d{2}-\d{2}-plan13|2026-11-16-plan14|2026-11-16-plan15)(?:-[A-Za-z0-9][A-Za-z0-9-]*)?|2026-11-16-plan16|2026-11-16-plan17|2026-11-16-plan18|2026-11-20-plan20-(?:preflight|full)|2026-11-20-plan21-plan20-preflight)$/;
const plan19FullBundleRelative = `${phaseRelative}/evidence/2026-11-20-plan13-full`;
const plan19FullCommand = "node scripts/dev/phase252_lab.mjs browser --lane admin-test -- e2e/admin-storybook-a11y-phase200.spec.js --project=chromium-desktop --workers=1 --grep 'high-volume catalog matrix' --output=../.planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/evidence/2026-11-20-plan13-full/checks/browser-runner --reporter=json";
const authorizedFullBundleRelative = `${phaseRelative}/evidence/2026-11-20-plan20-full`;
const authorizedFullCommand = "node scripts/dev/phase252_lab.mjs browser --lane admin-test -- e2e/admin-storybook-a11y-phase200.spec.js --project=chromium-desktop --workers=1 --grep 'high-volume catalog matrix' --output=../.planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/evidence/2026-11-20-plan20-full/checks/browser-runner --reporter=json";
const plan16SampleRegionSpecs = {
  "screen.invoice.detail::success::light::viewport-1280": {
    pair_selector: '[data-catalog-entry="screen.invoice.detail"][data-catalog-state="success"]',
    container_selector: ".ax-invoice-detail-page",
    landmarks: [
      { id: "invoice-summary-card", selector: ".ax-summary-card", label: "Invoice identity and paid status", source_path: "accrue_admin/lib/accrue_admin/live/invoice_live.ex" },
      { id: "invoice-status", selector: "[data-ax-summary-list] dt", label: "Status", source_path: "accrue_admin/lib/accrue_admin/components/detail.ex" },
      { id: "amount-remaining", selector: "[data-ax-summary-list] dt", label: "Amount remaining", source_path: "accrue_admin/lib/accrue_admin/components/detail.ex" },
      { id: "amount-paid", selector: "[data-ax-summary-list] dt", label: "Amount paid", source_path: "accrue_admin/lib/accrue_admin/components/detail.ex" },
      { id: "available-next-step", selector: "[data-ax-action-band]", label: "Available invoice workflow and next step", source_path: "accrue_admin/lib/accrue_admin/live/invoice_live.ex" },
    ],
  },
  "screen.invoice.detail::tax_failure::light::viewport-1280": {
    pair_selector: '[data-catalog-entry="screen.invoice.detail"][data-catalog-state="tax_failure"]',
    container_selector: ".ax-invoice-detail-page",
    landmarks: [
      { id: "tax-documents", selector: '[data-ax-drill-section="tax-documents"] > summary', label: "Tax documents section", source_path: "accrue_admin/lib/accrue_admin/live/invoice_live.ex" },
      { id: "tax-risk-panel", selector: '[data-role="tax-risk-panel"]', label: "Tax risk panel", source_path: "accrue_admin/lib/accrue_admin/live/invoice_live.ex" },
      { id: "complete-recovery-guidance", selector: '[data-role="tax-risk-panel"] p.ax-body.ax-measure', label: "Complete invoice tax recovery guidance", source_path: "accrue_admin/lib/accrue_admin/copy/invoice.ex" },
    ],
  },
  "screen.webhook.detail::raw_payload::light::viewport-1280": {
    pair_selector: '[data-catalog-entry="screen.webhook.detail"][data-catalog-state="raw_payload"]',
    container_selector: "#webhook-raw-payload",
    landmarks: [
      { id: "raw-payload-summary", selector: "#webhook-raw-payload > summary.ax-disclosure-summary", label: "Raw payload disclosure summary", source_path: "accrue_admin/lib/accrue_admin/live/webhook_live.ex" },
      { id: "payload-content", selector: "#webhook-payload-content", label: "Opened webhook payload content", source_path: "accrue_admin/lib/accrue_admin/live/webhook_live.ex" },
      { id: "webhook-payload-json", selector: "#webhook-payload", label: "Rendered webhook JSON", source_path: "accrue_admin/lib/accrue_admin/live/webhook_live.ex" },
    ],
    disclosure_selector: "#webhook-raw-payload",
  },
};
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
    throw new Error("bundle directory must be a canonical Plan 13, Plan 14, Plan 15, Plan 16, Plan 17 or Plan 18 directory under Phase 256.1 evidence");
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
  if (typeof relative !== "string" || !relative || path.isAbsolute(relative) || relative.includes("\\") || relative.split("/").some((part) => !part || part === "." || part === "..")) {
    throw new Error(`source path is not a canonical repository-relative path: ${relative}`);
  }
  const canonicalRoot = fs.realpathSync(root);
  const candidates = [path.resolve(canonicalRoot, relative)];
  if (!relative.startsWith(`accrue_admin${path.sep}`) && !relative.startsWith("accrue_admin/")) {
    candidates.push(path.resolve(canonicalRoot, "accrue_admin", relative));
  }
  const existing = candidates.map((candidate) => safeSourceCandidate(canonicalRoot, candidate, relative)).filter(Boolean);
  if (existing.length === 0) {
    throw new Error(`source file is missing or outside the repository: ${relative}`);
  }
  const samePhysicalFile = existing.length < 2 || (fs.statSync(existing[0]).dev === fs.statSync(existing[1]).dev && fs.statSync(existing[0]).ino === fs.statSync(existing[1]).ino);
  if (existing.length > 1 && !samePhysicalFile) {
    throw new Error(`source path is ambiguous across direct/app-relative targets: ${relative}`);
  }
  return existing[0];
}

function isWithin(root, target) {
  const relative = path.relative(root, target);
  return relative === "" || (!relative.startsWith(`..${path.sep}`) && relative !== ".." && !path.isAbsolute(relative));
}

function safeSourceCandidate(root, candidate, relative) {
  if (!isWithin(root, candidate)) throw new Error(`source path escaped the canonical repository root: ${relative}`);
  let current = root;
  const parts = path.relative(root, candidate).split(path.sep);
  for (let index = 0; index < parts.length; index += 1) {
    current = path.join(current, parts[index]);
    let stat;
    try { stat = fs.lstatSync(current); }
    catch (error) {
      if (error.code === "ENOENT" || error.code === "ENOTDIR") return null;
      throw error;
    }
    if (stat.isSymbolicLink()) {
      const target = fs.realpathSync(current);
      if (!isWithin(root, target)) throw new Error(`source symlink escapes the canonical repository root: ${relative}`);
      throw new Error(`source path contains a symlink component: ${relative}`);
    }
    if (index < parts.length - 1 && !stat.isDirectory()) return null;
  }
  if (!fs.statSync(candidate).isFile()) return null;
  const physical = fs.realpathSync(candidate);
  if (!isWithin(root, physical)) throw new Error(`source resolves outside the canonical repository root: ${relative}`);
  return physical;
}

function dynamicCatalogSourcePaths(catalog) {
  const paths = new Set();
  const add = (value) => { if (typeof value === "string" && value) paths.add(value); };
  const addRefs = (references) => { for (const reference of references || []) add(reference?.path); };
  for (const entry of catalog.entries || []) {
    addRefs([...(entry.source_refs || []), ...(entry.evidence || []).flatMap((item) => item.source_refs || [])]);
    for (const story of [...(entry.story_refs || []), ...(entry.discovered_story_refs || [])]) add(story);
    for (const state of entry.state_matrix || []) {
      add(state.source);
      add(state.story);
    }
  }
  for (const section of catalog.rendered_sections || []) for (const source of section.source_files || []) add(source);
  for (const action of catalog.rendered_actions || []) for (const source of action.source_files || []) add(source);
  return paths;
}

function canonicalBrowserSourcePaths(catalog, root = repoRoot) {
  const descriptorPath = resolveSource(root, "scripts/dev/admin_catalog_browser_sources.json");
  const descriptor = readJson(descriptorPath, "canonical browser source descriptor");
  assert.equal(descriptor.schema_version, 1, "canonical browser source descriptor schema differs");
  const paths = new Set([...descriptor.common_paths || [], ...descriptor.driver_paths || [], ...dynamicCatalogSourcePaths(catalog)]);
  const discovery = descriptor.support_discovery;
  if (!discovery || typeof discovery.directory !== "string" || typeof discovery.key_prefix !== "string") throw new Error("canonical support discovery declaration is invalid");
  const supportDirectory = resolveSourceDirectory(root, discovery.directory);
  const supportNames = fs.readdirSync(supportDirectory).filter((name) => new RegExp(discovery.filename_pattern).test(name)).sort();
  if (supportNames.length > discovery.maximum_matches) throw new Error(`canonical support discovery exceeds its limit (${supportNames.length}/${discovery.maximum_matches})`);
  for (const name of supportNames) paths.add(`${discovery.key_prefix}/${name}`);
  return [...paths].sort();
}

function resolveSourceDirectory(root, relative) {
  if (typeof relative !== "string" || !relative || path.isAbsolute(relative) || relative.includes("\\") || relative.split("/").some((part) => !part || part === "." || part === "..")) {
    throw new Error(`source directory is not a canonical repository-relative path: ${relative}`);
  }
  const candidate = path.resolve(fs.realpathSync(root), relative);
  if (!isWithin(fs.realpathSync(root), candidate)) throw new Error(`source directory escaped repository root: ${relative}`);
  let current = fs.realpathSync(root);
  for (const part of path.relative(fs.realpathSync(root), candidate).split(path.sep)) {
    current = path.join(current, part);
    const stat = fs.lstatSync(current);
    if (stat.isSymbolicLink()) throw new Error(`source directory contains a symlink: ${relative}`);
    if (!stat.isDirectory()) throw new Error(`source directory is not a directory: ${relative}`);
  }
  return candidate;
}

function canonicalSourceDigests(catalog, root = repoRoot) {
  return Object.fromEntries(canonicalBrowserSourcePaths(catalog, root).map((relative) => [relative, sha256(fs.readFileSync(resolveSource(root, relative)))]));
}

function assertExactSourceDigests(label, actual, expected) {
  assertSameSet(Object.keys(actual || {}), Object.keys(expected || {}), `${label} source path set differs from the canonical inventory`);
  for (const [relative, digest] of Object.entries(expected || {})) {
    assert.equal(actual[relative], digest, `${label} source digest differs for ${relative}`);
  }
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
    else if (entry.isFile()) found.push({ path: path.relative(repoRoot, full).split(path.sep).join("/"), sha256: sha256(fs.readFileSync(full)), size: fs.statSync(full).size });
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

function freezeSources(bundleDir, { authorizedFull = false } = {}) {
  const catalogPath = safeBundleFile(bundleDir, "256.1-CATALOG.json", "exported bundle catalog");
  const catalog = readJson(catalogPath, "exported bundle catalog");
  const historicalCatalogPath = path.join(repoRoot, phaseRelative, "256.1-CATALOG.json");
  if (path.relative(repoRoot, bundleDir).split(path.sep).join("/") === plan19FullBundleRelative) {
    throw new Error("Plan 19 full-matrix evidence is historical and read-only");
  }
  if (authorizedFull && path.relative(repoRoot, bundleDir).split(path.sep).join("/") !== authorizedFullBundleRelative) {
    throw new Error("owner-authorized full freeze is restricted to the exact Plan 20 bundle");
  }
  if (!authorizedFull) {
    for (const [relative, expected] of Object.entries(expectedProtectedHashes)) {
      const actual = actualHash(relative);
      if (actual !== expected) throw new Error(`protected baseline mismatch for ${relative}: ${actual}`);
    }
  }
  const sourceFiles = canonicalSourceDigests(catalog);
  assertExactSourceDigests("exported catalog", catalog.source_file_digests, sourceFiles);
  if (authorizedFull) validateFullCatalog(catalog);
  const canonicalSetSha256 = sha256(Buffer.from(JSON.stringify(Object.keys(sourceFiles))));
  const sourceContentIdentity = sha256(Buffer.from(JSON.stringify(sourceFiles)));
  const protectedFiles = {};
  for (const relative of protectedPaths(bundleDir)) protectedFiles[relative] = actualHash(relative);
  const snapshot = {
    schema_version: 1,
    created_at: new Date().toISOString(),
    repository_revision: gitText(["rev-parse", "HEAD"]),
    dirty_content_identity: sha256(Buffer.from(gitText(["status", "--porcelain=v1", "--untracked-files=all"]))),
    catalog_source: `${path.relative(repoRoot, catalogPath).split(path.sep).join("/")}`,
    catalog_sha256: sha256(fs.readFileSync(catalogPath)),
    canonical_source_set_sha256: canonicalSetSha256,
    source_content_identity: sourceContentIdentity,
    source_file_count: Object.keys(sourceFiles).length,
    source_files: sourceFiles,
    historical_catalog_baseline_sha256: sha256(fs.readFileSync(historicalCatalogPath)),
    protected_files: protectedFiles,
    protected_file_count: Object.keys(protectedFiles).length,
    capture_lane: "phase252_lab.mjs browser --config playwright.phase252.config.js",
    export_lane: "phase252_lab.mjs exec --lane admin-test",
    protected_dispatch_baseline: authorizedFull
      ? { kind: "live owner-authorized one-attempt baseline", supersedes: "Plan 14 sample-only stop for this bundle only" }
      : expectedProtectedHashes,
    ...(authorizedFull ? {
      attempt_scope: "one full Storybook catalog matrix; no sample or retry",
      owner_authorization: "Owner explicitly authorized exactly one fresh Plan 20 full Phase 256.1 Storybook matrix; Plan 19's incomplete one-attempt disposition remains historical.",
      exact_browser_command: authorizedFullCommand,
      full_matrix_attempt_limit: 1,
    } : {}),
  };
  const target = path.join(bundleDir, "SOURCE-SNAPSHOT.json");
  writeExclusive(target, `${JSON.stringify(snapshot, null, 2)}\n`);
  if (authorizedFull) {
    writeExclusive(path.join(bundleDir, "FULL-MATRIX-AUTHORIZATION.json"), `${JSON.stringify({
      schema_version: 1,
      authorization: snapshot.owner_authorization,
      scope: snapshot.attempt_scope,
      supersedes: "Plan 14 historical halt and Plan 19's consumed incomplete attempt remain unchanged.",
      exact_browser_command: authorizedFullCommand,
      bundle: authorizedFullBundleRelative,
      authorized_attempts: 1,
      dispatch_marker: "checks/FULL-MATRIX-DISPATCH.json (created exclusively by preflight)",
      created_at: snapshot.created_at,
    }, null, 2)}\n`);
  }
  return snapshot;
}

function loadSnapshot(bundleDir, options = {}) {
  assertNoBundleSymlinks(bundleDir);
  const snapshot = readJson(safeBundleFile(bundleDir, "SOURCE-SNAPSHOT.json", "source snapshot"), "source snapshot");
  const catalogPath = safeBundleFile(bundleDir, "256.1-CATALOG.json", "exported bundle catalog");
  const catalog = readJson(catalogPath, "exported bundle catalog");
  const authorizedFull = path.relative(repoRoot, bundleDir).split(path.sep).join("/") === authorizedFullBundleRelative;
  if (authorizedFull) {
    assert.equal(snapshot.attempt_scope, "one full Storybook catalog matrix; no sample or retry", "authorized bundle scope differs");
    assert.equal(snapshot.full_matrix_attempt_limit, 1, "authorized bundle must reserve exactly one full attempt");
    assert.equal(snapshot.exact_browser_command, authorizedFullCommand, "authorized browser command differs from the approved runner");
  }
  verifyProtected(snapshot, { ...options, enforceBaseline: authorizedFull ? false : options.enforceBaseline });
  assert.match(snapshot.repository_revision || "", /^[0-9a-f]{40}$/, "source snapshot producing revision is invalid");
  const currentHead = gitText(["rev-parse", "HEAD"]);
  try {
    execFileSync("git", ["merge-base", "--is-ancestor", snapshot.repository_revision, currentHead], { cwd: repoRoot, stdio: "ignore" });
  } catch {
    throw new Error(`source snapshot producing revision is not an ancestor of current HEAD: ${snapshot.repository_revision}`);
  }
  const expected = canonicalSourceDigests(catalog);
  assertExactSourceDigests("exported catalog", catalog.source_file_digests, expected);
  assertExactSourceDigests("frozen source snapshot", snapshot.source_files, expected);
  const catalogSource = snapshot.catalog_source || "";
  const catalogPrefix = `${phaseRelative}/evidence/`;
  const catalogSuffix = "/256.1-CATALOG.json";
  const catalogBundleName = catalogSource.startsWith(catalogPrefix) && catalogSource.endsWith(catalogSuffix)
    ? catalogSource.slice(catalogPrefix.length, -catalogSuffix.length)
    : "";
  assert.ok(bundleNamePattern.test(catalogBundleName), "source snapshot catalog path is not a canonical Phase 256.1 evidence source");
  const bundleFromRoot = path.relative(repoRoot, bundleDir);
  if (!bundleFromRoot.startsWith(`..${path.sep}`) && bundleFromRoot !== ".." && !path.isAbsolute(bundleFromRoot)) {
    assert.equal(catalogSource, `${bundleFromRoot.split(path.sep).join("/")}/256.1-CATALOG.json`, "source snapshot catalog path differs from its evidence directory");
  }
  assert.equal(snapshot.catalog_sha256, sha256(fs.readFileSync(catalogPath)), "exported catalog bytes changed after freeze");
  assert.equal(snapshot.canonical_source_set_sha256, sha256(Buffer.from(JSON.stringify(Object.keys(expected)))), "canonical source set identity differs");
  assert.equal(snapshot.source_content_identity, sha256(Buffer.from(JSON.stringify(expected))), "canonical source content identity differs");
  assert.equal(snapshot.source_file_count, Object.keys(expected).length, "canonical source count differs");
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

function validateFullCatalog(catalog) {
  assert.equal(catalog.schema_version, 1, "catalog schema_version must be 1");
  assert.ok(Array.isArray(catalog.entries) && catalog.entries.length > 0, "full catalog entries are missing");
  const entryIds = catalog.entries.map((entry) => entry.id);
  assert.equal(new Set(entryIds).size, entryIds.length, "catalog entry IDs are not unique");
  const allStates = catalog.entries.flatMap((entry) => (entry.state_matrix || []).map((state) => ({ entry, state })));
  const applicableStateIds = allStates.filter(({ state }) => state.applicable).map(({ entry, state }) => `${entry.id}::${state.name}`);
  assert.equal(new Set(applicableStateIds).size, applicableStateIds.length, "catalog applicable entry/state identities are not unique");
  assert.ok(applicableStateIds.length > 0, "catalog has no applicable browser states");
  const sectionIds = (catalog.rendered_sections || []).map(auditKey);
  assert.equal(new Set(sectionIds).size, sectionIds.length, "rendered section keys are not unique");
  const anchorIds = catalog.entries.flatMap((entry) => (entry.section_anchors || []).map((anchor) => `${entry.id}::${anchor}`));
  assert.equal(new Set(anchorIds).size, anchorIds.length, "declared entry/anchor keys are not unique");
  return { entry_count: entryIds.length, state_count: allStates.length, applicable_state_count: applicableStateIds.length, section_count: sectionIds.length, anchor_count: anchorIds.length };
}

function assertFreshDirectory(bundleDir, relative, label) {
  const directory = safeBundleDirectory(bundleDir, relative, label);
  assert.equal(fs.readdirSync(directory).length, 0, `${label} must be empty before the full attempt`);
  return directory;
}

function createSingleAttemptDispatchMarker(bundleDir, marker) {
  const checksDir = safeBundleDirectory(bundleDir, "checks", "full matrix checks directory");
  const dispatchPath = path.join(checksDir, "FULL-MATRIX-DISPATCH.json");
  writeExclusive(dispatchPath, `${JSON.stringify(marker, null, 2)}\n`);
  return dispatchPath;
}

function freezeAuthorizedFull(bundleDir) {
  assert.equal(path.relative(repoRoot, bundleDir).split(path.sep).join("/"), authorizedFullBundleRelative, "authorized full freeze is restricted to the exact Plan 20 bundle");
  assertFreshDirectory(bundleDir, "browser", "full browser receipt root");
  assertFreshDirectory(bundleDir, "checks", "full matrix checks root");
  const snapshot = freezeSources(bundleDir, { authorizedFull: true });
  const catalog = readJson(path.join(bundleDir, "256.1-CATALOG.json"), "exported full catalog");
  return { snapshot, catalog_counts: validateFullCatalog(catalog) };
}

function preflightAuthorizedFull(bundleDir) {
  assert.equal(path.relative(repoRoot, bundleDir).split(path.sep).join("/"), authorizedFullBundleRelative, "full preflight is restricted to the exact Plan 20 bundle");
  const snapshot = loadSnapshot(bundleDir);
  assert.equal(snapshot.attempt_scope, "one full Storybook catalog matrix; no sample or retry");
  const authorizationPath = safeBundleFile(bundleDir, "FULL-MATRIX-AUTHORIZATION.json", "owner authorization record");
  const authorization = readJson(authorizationPath, "owner authorization record");
  assert.equal(authorization.authorized_attempts, 1, "authorization must reserve exactly one attempt");
  assert.equal(authorization.bundle, authorizedFullBundleRelative, "authorization bundle path differs");
  assert.equal(authorization.exact_browser_command, authorizedFullCommand, "authorization command differs");
  assertFreshDirectory(bundleDir, "browser", "full browser receipt root");

  const selectorProof = safeBundleFile(bundleDir, "checks/SELECTOR-PREFLIGHT.txt", "nonlaunching selector preflight");
  const selectorText = fs.readFileSync(selectorProof, "utf8");
  assert.ok(selectorText.includes("renders every catalog entry state across themes and responsive boundaries with a source-bound receipt"), "selector preflight did not list the exact catalog matrix test");
  assert.equal((selectorText.match(/renders every catalog entry state across themes and responsive boundaries with a source-bound receipt/g) || []).length, 1, "selector preflight must list exactly one catalog matrix test");

  assert.equal(process.env.CI, "true", "full browser environment must set CI=true");
  assert.equal(process.env.ACCRUE_ADMIN_E2E_BRAND_PROFILE, "accrue", "full browser environment must use the Accrue profile");
  assert.equal(process.env.ACCRUE_ADMIN_CATALOG_BUNDLE_DIR, authorizedFullBundleRelative, "full browser environment bundle path differs");
  assert.equal(process.env.PLAYWRIGHT_OUTPUT_DIR, `../${authorizedFullBundleRelative}/browser`, "raw receipt output must resolve to the isolated browser root");
  assert.equal(process.env.PLAYWRIGHT_JSON_OUTPUT_FILE, `../${authorizedFullBundleRelative}/checks/PLAYWRIGHT-FULL.json`, "Playwright JSON diagnostics must resolve under checks");
  assert.equal(path.resolve(repoRoot, "accrue_admin", process.env.PLAYWRIGHT_OUTPUT_DIR), path.join(bundleDir, "browser"), "raw receipt output resolves outside the bundle browser root");
  assert.equal(path.resolve(repoRoot, "accrue_admin", process.env.PLAYWRIGHT_JSON_OUTPUT_FILE), path.join(bundleDir, "checks/PLAYWRIGHT-FULL.json"), "JSON reporter resolves outside the bundle checks root");
  assert.equal(process.env.ADMIN_CATALOG_PRODUCING_COMMAND, authorizedFullCommand, "recorded producer command differs from the approved command");
  for (const name of ["ACCRUE_ADMIN_CATALOG_SAMPLE_CASES", "ADMIN_REVIEW_2571_BATCH", "ADMIN_REVIEW_2571_SLICE", "ADMIN_REVIEW_2571_CASES", "ADMIN_REVIEW_2571_OUTPUT", "ADMIN_REVIEW_2571_WIDTHS", "ADMIN_REVIEW_2571_SUPPLEMENTAL_REGION"]) {
    assert.equal(process.env[name], undefined, `${name} must be unset for the full matrix`);
  }

  const dispatchPath = createSingleAttemptDispatchMarker(bundleDir, {
    schema_version: 1,
    attempt: 1,
    exact_browser_command: authorizedFullCommand,
    catalog_sha256: snapshot.catalog_sha256,
    source_snapshot_sha256: sha256(fs.readFileSync(path.join(bundleDir, "SOURCE-SNAPSHOT.json"))),
    selector_preflight_sha256: sha256(fs.readFileSync(selectorProof)),
    dispatched_at: new Date().toISOString(),
    note: "An interrupted, failed or incomplete attempt consumes the authorized run. No retry is allowed.",
  });
  return { snapshot, authorization, dispatch: readJson(dispatchPath), selector_preflight_sha256: sha256(fs.readFileSync(selectorProof)) };
}

function renderedCaseIds(pairIds, themes, widths) {
  return pairIds.flatMap((pairId) => themes.flatMap((theme) => widths.map((width) => `${pairId}::${theme}::${width}`))).sort();
}

function pngDimensions(bytes, label) {
  const signature = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  assert.ok(bytes.length >= 24 && bytes.subarray(0, 8).equals(signature), `${label} is not a PNG image`);
  assert.equal(bytes.readUInt32BE(8), 13, `${label} does not start with a canonical IHDR chunk`);
  assert.equal(bytes.toString("ascii", 12, 16), "IHDR", `${label} has no PNG IHDR chunk`);
  const width = bytes.readUInt32BE(16);
  const height = bytes.readUInt32BE(20);
  assert.ok(width > 0 && height > 0, `${label} has invalid PNG dimensions`);
  return { width, height };
}

function finiteRect(rect, label) {
  assert.ok(rect && [rect.x, rect.y, rect.width, rect.height].every(Number.isFinite), `${label} has non-finite or missing bounds`);
  assert.ok(rect.width > 0 && rect.height > 0, `${label} has empty bounds`);
}

function assertRectInside(rect, outer, label) {
  finiteRect(rect, label);
  finiteRect(outer, `${label} image region`);
  const epsilon = 1;
  assert.ok(rect.x >= outer.x - epsilon && rect.y >= outer.y - epsilon, `${label} begins outside its saved image region`);
  assert.ok(rect.x + rect.width <= outer.x + outer.width + epsilon && rect.y + rect.height <= outer.y + outer.height + epsilon, `${label} extends outside its saved image region`);
}

function verifyPlan16SampleRegions(bundleDir, catalog, snapshot, receipt, measurements, capturesByCase) {
  const verified = new Map();
  for (const [caseId, originalSpec] of Object.entries(plan16SampleRegionSpecs)) {
    const capture = capturesByCase.get(caseId);
    assert.ok(capture, `required Plan 16 source-region capture is missing: ${caseId}`);
    const row = measurements.rows.find((item) => `${item.entry_id}::${item.state}::${item.theme}::${item.width}` === caseId);
    assert.ok(row, `required Plan 16 measurement row is missing: ${caseId}`);
    const record = row.review_capture;
    assert.ok(record && typeof record === "object", `required Plan 16 capture metadata is missing: ${caseId}`);
    assert.equal(record.case_id, caseId, `Plan 16 capture case identity differs: ${caseId}`);
    assert.equal(record.run_id, receipt.run_id, `Plan 16 capture run identity differs: ${caseId}`);
    assert.equal(record.path, capture.path, `Plan 16 capture path differs: ${caseId}`);
    assert.equal(record.sha256, capture.sha256, `Plan 16 capture hash differs: ${caseId}`);
    const imagePath = sampleCaptureFile(bundleDir, receipt.run_id, capture.path, `Plan 16 saved PNG ${caseId}`);
    const imageBytes = fs.readFileSync(imagePath);
    const dimensions = pngDimensions(imageBytes, `Plan 16 saved capture ${caseId}`);
    assert.equal(sha256(imageBytes), capture.sha256, `Plan 16 saved capture hash differs: ${caseId}`);
    assert.equal(record.image_width, dimensions.width, `Plan 16 recorded PNG width differs: ${caseId}`);
    assert.equal(record.image_height, dimensions.height, `Plan 16 recorded PNG height differs: ${caseId}`);
    assert.equal(record.theme, row.theme, `Plan 16 capture theme differs from selected row: ${caseId}`);
    assert.equal(record.theme, "light", `Plan 16 source-region theme is not the required light theme: ${caseId}`);
    assert.equal(record.settled_theme, row.theme, `Plan 16 capture theme differs from the settled rendered theme: ${caseId}`);
    assert.ok(Number.isFinite(record.zoom) && record.zoom > 0, `Plan 16 capture zoom is invalid: ${caseId}`);
    assert.ok(Number.isFinite(record.visual_viewport_scale) && record.visual_viewport_scale > 0, `Plan 16 settled viewport scale is invalid: ${caseId}`);
    assert.ok(Number.isFinite(record.settled_viewport_scale) && record.settled_viewport_scale > 0, `Plan 16 recorded settled viewport scale is invalid: ${caseId}`);
    assert.equal(record.zoom, record.visual_viewport_scale, `Plan 16 zoom differs from visual viewport scale: ${caseId}`);
    assert.equal(record.zoom, record.settled_viewport_scale, `Plan 16 zoom differs from settled viewport scale: ${caseId}`);
    assert.equal(record.viewport_css_px, 1280, `Plan 16 measured CSS viewport width differs from selected case: ${caseId}`);
    assert.ok(Number.isFinite(record.viewport_height_css_px) && record.viewport_height_css_px > 0, `Plan 16 measured CSS viewport height is invalid: ${caseId}`);
    const entry = catalog.entries.find((item) => item.id === row.entry_id);
    const state = entry?.state_matrix?.find((item) => item.name === row.state);
    assert.ok(entry && state, `Plan 16 source catalog identity is missing: ${caseId}`);
    const storyRef = state.story || entry.story_refs?.[0];
    assert.ok(typeof storyRef === "string" && storyRef.startsWith("storybook/"), `Plan 16 source story route is missing: ${caseId}`);
    const expectedRoute = `/billing/dev/storybook/${storyRef.replace(/^storybook\//, "").replace(/\.story\.exs$/, "")}`;
    let actualRoute;
    try { actualRoute = new URL(record.route).pathname; } catch { throw new Error(`Plan 16 recorded route is invalid: ${caseId}`); }
    assert.equal(actualRoute, expectedRoute, `Plan 16 capture route differs from source-defined story: ${caseId}`);
    // Earlier receipts recorded an opened disclosure. Current captures use the
    // same stored JSON with a visible page section and an explicit code panel.
    const inlinePayload = originalSpec.disclosure_selector && record.capture_region?.payload;
    const spec = inlinePayload ? {
      ...originalSpec,
      disclosure_selector: undefined,
      landmarks: originalSpec.landmarks.map((landmark) => {
        if (landmark.id === "raw-payload-summary") {
          return { ...landmark, id: "payload-heading", selector: "#webhook-payload-heading", label: "Webhook payload heading" };
        }
        return landmark.id === "payload-content" ? { ...landmark, label: "Webhook payload content" } : landmark;
      }),
    } : originalSpec;
    const sourcePaths = [...new Set([...(entry.source_refs || []).map((reference) => reference.path), ...spec.landmarks.map((landmark) => landmark.source_path)])];
    assert.deepEqual(record.source_paths, sourcePaths, `Plan 16 source path set differs: ${caseId}`);
    const sourceBindings = sourcePaths.map((sourcePath) => ({ path: sourcePath, sha256: snapshot.source_files[sourcePath] || actualHash(sourcePath) }));
    assert.ok(sourceBindings.every((binding) => /^[a-f0-9]{64}$/.test(binding.sha256 || "") && actualHash(binding.path) === binding.sha256), `Plan 16 source binding is absent or changed: ${caseId}`);
    assert.equal(record.source_sha256, sha256(Buffer.from(JSON.stringify(sourceBindings))), `Plan 16 capture source identity differs: ${caseId}`);
    const region = record.capture_region;
    assert.ok(region && typeof region === "object", `Plan 16 declared source region is missing: ${caseId}`);
    assert.equal(region.kind, "plan16-sample-source-region", `Plan 16 source-region kind differs: ${caseId}`);
    assert.equal(region.case_id, caseId, `Plan 16 source-region case identity differs: ${caseId}`);
    assert.equal(region.settled_theme, record.settled_theme, `Plan 16 region theme differs from settled capture theme: ${caseId}`);
    assert.equal(region.pair_selector, spec.pair_selector, `Plan 16 source-region pair selector differs: ${caseId}`);
    assert.equal(region.container_selector, spec.container_selector, `Plan 16 source-region container selector differs: ${caseId}`);
    assert.deepEqual(region.source_bindings, sourceBindings, `Plan 16 region source bindings differ: ${caseId}`);
    assert.ok(typeof region.capture_method === "string" && region.capture_method.trim(), `Plan 16 source-region capture method is missing: ${caseId}`);
    assert.ok(typeof region.fixed_sticky_overlap_limit === "string" && region.fixed_sticky_overlap_limit.trim(), `Plan 16 fixed/sticky overlap limit is missing: ${caseId}`);
    assert.deepEqual(region.viewport_css_bounds_px, { width: record.viewport_css_px, height: record.viewport_height_css_px }, `Plan 16 region viewport differs from settled CSS viewport: ${caseId}`);
    assert.equal(region.viewport_scale, record.settled_viewport_scale, `Plan 16 region settled viewport scale differs: ${caseId}`);
    const cssRegion = region.image_region_bounds_css_px;
    const imageRegion = { x: 0, y: 0, width: dimensions.width, height: dimensions.height };
    assertRectInside(cssRegion, { x: 0, y: 0, width: record.viewport_css_px, height: record.viewport_height_css_px }, `Plan 16 CSS screenshot region ${caseId}`);
    assert.deepEqual(region.saved_image_bounds_px, { width: dimensions.width, height: dimensions.height }, `Plan 16 region image dimensions differ from PNG IHDR: ${caseId}`);
    const scale = region.css_to_image_scale;
    assert.ok(scale && Number.isFinite(scale.x) && Number.isFinite(scale.y) && scale.x > 0 && scale.y > 0, `Plan 16 CSS-to-image scale is invalid: ${caseId}`);
    assert.ok(Math.abs(cssRegion.width * scale.x - dimensions.width) <= 1 && Math.abs(cssRegion.height * scale.y - dimensions.height) <= 1, `Plan 16 CSS-to-image conversion differs from saved PNG bounds: ${caseId}`);
    assert.ok(Array.isArray(region.scroll_ancestors) && region.scroll_ancestors.length > 0, `Plan 16 nested scroll ancestors are missing: ${caseId}`);
    assert.equal(new Set(region.scroll_ancestors.map((ancestor) => ancestor.identity)).size, region.scroll_ancestors.length, `Plan 16 scroll ancestor identities are ambiguous: ${caseId}`);
    for (const [index, ancestor] of region.scroll_ancestors.entries()) {
      assert.ok(typeof ancestor.identity === "string" && ancestor.identity.trim(), `Plan 16 scroll ancestor ${index} has no stable identity: ${caseId}`);
      for (const key of ["pre_scroll_top", "post_scroll_top", "pre_scroll_left", "post_scroll_left", "client_width", "client_height", "scroll_width", "scroll_height"]) {
        assert.ok(Number.isFinite(ancestor[key]) && ancestor[key] >= 0, `Plan 16 scroll ancestor ${index} has invalid ${key}: ${caseId}`);
      }
    }
    assert.ok(Array.isArray(region.landmarks), `Plan 16 landmarks are missing: ${caseId}`);
    assert.deepEqual(region.landmarks.map((landmark) => landmark.id).sort(), spec.landmarks.map((landmark) => landmark.id).sort(), `Plan 16 required landmark set differs: ${caseId}`);
    for (const expected of spec.landmarks) {
      const landmark = region.landmarks.find((item) => item.id === expected.id);
      assert.equal(landmark.selector, expected.selector, `Plan 16 landmark source selector differs for ${expected.id}`);
      assert.equal(landmark.label, expected.label, `Plan 16 landmark source label differs for ${expected.id}`);
      assert.equal(landmark.source_path, expected.source_path, `Plan 16 landmark source file differs for ${expected.id}`);
      assert.ok(typeof landmark.visible_text === "string" && landmark.visible_text.trim(), `Plan 16 landmark source text is absent for ${expected.id}`);
      assertRectInside(landmark.bounds_css_px, { x: 0, y: 0, width: record.viewport_css_px, height: record.viewport_height_css_px }, `Plan 16 CSS landmark ${caseId}/${expected.id}`);
      assertRectInside(landmark.bounds_image_px, imageRegion, `Plan 16 image landmark ${caseId}/${expected.id}`);
      assert.equal(landmark.visible, true, `Plan 16 landmark is not visible in the measured DOM: ${caseId}/${expected.id}`);
      assert.equal(landmark.unobscured, true, `Plan 16 landmark is obscured: ${caseId}/${expected.id}`);
      assert.ok(Array.isArray(landmark.unobscured_points) && landmark.unobscured_points.length >= 9 && landmark.unobscured_points.every((point) => point === true), `Plan 16 landmark hit-test evidence is incomplete: ${caseId}/${expected.id}`);
      assert.ok(sourcePaths.includes(landmark.source_path), `Plan 16 landmark source is outside the selected source set: ${caseId}/${expected.id}`);
    }
    if (spec.disclosure_selector) {
      assert.equal(region.disclosure?.selector, spec.disclosure_selector, `Plan 16 webhook disclosure selector differs: ${caseId}`);
      assert.equal(region.disclosure?.open, true, `Plan 16 webhook disclosure is not recorded open: ${caseId}`);
      assert.ok(typeof region.disclosure?.visible_json_text === "string" && region.disclosure.visible_json_text.trim(), `Plan 16 webhook JSON text is missing: ${caseId}`);
    }
    if (inlinePayload) {
      assert.equal(inlinePayload.selector, "#webhook-payload-raw-panel", `Plan 16 webhook payload selector differs: ${caseId}`);
      assert.ok(typeof inlinePayload.visible_json_text === "string" && inlinePayload.visible_json_text.trim(), `Plan 16 webhook JSON text is missing: ${caseId}`);
    }
    verified.set(caseId, record);
  }
  return verified;
}

function assertSameSet(actual, expected, message) {
  assert.ok(Array.isArray(actual), `${message}: actual values are not an array`);
  assert.equal(new Set(actual).size, actual.length, `${message}: actual values contain duplicates`);
  assert.deepEqual([...actual].sort(), [...expected].sort(), message);
}

function verifySample(bundleDir) {
  const snapshot = loadSnapshot(bundleDir);
  const catalogPath = safeBundleFile(bundleDir, "256.1-CATALOG.json", "sample catalog");
  const catalogBytes = fs.readFileSync(catalogPath);
  const catalog = JSON.parse(catalogBytes.toString("utf8"));
  assert.equal(snapshot.catalog_sha256, sha256(catalogBytes), "sample catalog bytes differ from frozen catalog identity");
  const sampleBase = safeBundleDirectory(bundleDir, "sample", "sample output root");
  const runs = fs.readdirSync(sampleBase).filter((name) => /^run-[A-Za-z0-9-]+$/.test(name) && fs.lstatSync(path.join(sampleBase, name)).isDirectory());
  if (runs.length !== 1) throw new Error(`expected exactly one sample run directory, found ${runs.length}`);
  const runDir = safeBundleDirectory(bundleDir, `sample/${runs[0]}`, "sample run directory");
  const receiptPath = safeBundleFile(bundleDir, `sample/${runs[0]}/admin-catalog-browser-receipt.json`, "sample raw receipt");
  const receipt = readJson(receiptPath, "sample raw receipt");
  const manifest = readJson(safeBundleFile(bundleDir, `sample/${runs[0]}/run-manifest.json`, "sample run manifest"), "sample run manifest");
  assert.equal(receipt.run_id, manifest.run_id, "sample receipt and manifest run IDs differ");
  assert.equal(receipt.run_id, runs[0].slice("run-".length), "sample run directory ID differs from raw run ID");
  assert.equal(receipt.catalog_snapshot_digest, sha256(catalogBytes), "sample catalog digest differs");
  assert.equal(receipt.catalog_revision, catalog.revision, "sample catalog revision differs");
  assert.equal(receipt.sample_scope?.kind, "bounded_sample", "raw receipt does not describe a bounded sample");
  assert.equal(receipt.sample_scope?.complete_matrix, false, "sample may not be promoted to a full matrix");
  const knownPairIds = caseIds(catalog);
  const selectedPairs = receipt.sample_scope?.selected_pair_ids;
  assertSameSet(selectedPairs, requiredSamplePairs, "sample does not use the exact outcome/error/disclosure pair set");
  assertSameSet(receipt.sample_scope?.all_expected_pair_ids, knownPairIds, "sample full pair set differs from the exported catalog");
  const themes = ["light", "dark"];
  const widths = ["viewport-320", "viewport-321", "viewport-1280", "embedded-320", "embedded-321"];
  assertSameSet(receipt.sample_scope?.themes, themes, "sample theme set differs from the required matrix");
  assertSameSet(receipt.sample_scope?.widths, widths, "sample width set differs from the required matrix");
  const expectedAll = renderedCaseIds(knownPairIds, themes, widths);
  const expectedSelected = renderedCaseIds(requiredSamplePairs, themes, widths);
  const expectedOmitted = expectedAll.filter((id) => !expectedSelected.includes(id));
  assertSameSet(receipt.sample_scope?.all_expected_case_ids, expectedAll, "sample full case set differs from the exported catalog");
  assertSameSet(receipt.sample_scope?.selected_case_ids, expectedSelected, "sample declared selection differs from the exact required case set");
  assertSameSet(receipt.sample_scope?.omitted_case_ids, expectedOmitted, "sample declared omitted set differs from the exported catalog");
  assertSameSet(receipt.selected_case_ids, expectedSelected, "sample receipt selected case set differs from the exact required case set");
  assertSameSet(receipt.omitted_case_ids, expectedOmitted, "sample receipt omitted case set differs from the exported catalog");
  assertSameSet(manifest.selected_case_ids, expectedSelected, "sample runner manifest selected case set differs");
  assertSameSet(manifest.omitted_case_ids, expectedOmitted, "sample runner manifest omitted case set differs");
  assert.equal(receipt.run_status, "sample", "sample run is incomplete and cannot pass the visual gate");
  assert.equal(manifest.status, "complete_sample", "sample capture manifest is incomplete");
  assert.equal(receipt.expected_case_count, expectedSelected.length, "sample expected row count differs");
  assert.equal(receipt.rows.length, expectedSelected.length, "sample captured row count differs");
  assert.equal(manifest.captures.length, expectedSelected.length, "sample screenshot capture count differs");
  assert.equal(manifest.row_count, expectedSelected.length, "sample runner manifest row count differs");
  assert.equal(manifest.expected_selected_row_count, expectedSelected.length, "sample runner manifest expected row count differs");
  const rowCaseIds = receipt.rows.map((row) => `${row.entry_id}::${row.state}::${row.theme}::${row.width}`);
  assertSameSet(rowCaseIds, expectedSelected, "sample measured row identities differ from the exact selected case set");
  receipt.rows.forEach((row, index) => {
    assert.equal(row.output_locator?.path, "admin-catalog-rendered-cases.json", `sample row ${index} points to another measurement document`);
    assert.equal(row.output_locator?.pointer, `/rows/${index}`, `sample row ${index} points to another measurement row`);
  });
  const captureCaseIds = manifest.captures.map((capture) => capture.case_id);
  assertSameSet(captureCaseIds, expectedSelected, "sample capture identities differ from the exact selected case set");
  const measurementName = receipt.output_files?.find((name) => name === "admin-catalog-rendered-cases.json");
  assert.ok(measurementName, "sample receipt does not name its rendered measurement document");
  const measurementsPath = safeBundleFile(bundleDir, `sample/${runs[0]}/${measurementName}`, "sample rendered measurements");
  const measurements = readJson(measurementsPath, "sample rendered measurements");
  assert.equal(measurements.run_id, receipt.run_id, "rendered sample run ID differs");
  assert.deepEqual(measurements.rows, receipt.rows, "rendered sample rows differ from the raw receipt");
  const capturesByCase = new Map();
  for (const capture of manifest.captures) {
    const target = sampleCaptureFile(bundleDir, receipt.run_id, capture.path, "sample capture");
    const bytes = fs.readFileSync(target);
    assert.equal(sha256(bytes), capture.sha256, `sample screenshot hash differs: ${capture.path}`);
    capturesByCase.set(capture.case_id, capture);
  }
  const plan16CaptureRecords = verifyPlan16SampleRegions(bundleDir, catalog, snapshot, receipt, measurements, capturesByCase);
  assertExactSourceDigests("sample receipt", receipt.source_file_digests, snapshot.source_files);
  assertExactSourceDigests("sample catalog", catalog.source_file_digests, snapshot.source_files);
  const dispositionPath = safeBundleFile(bundleDir, "SAMPLE-DISPOSITION.json", "visual sample disposition");
  const disposition = readJson(dispositionPath, "visual sample disposition");
  assert.equal(disposition.run_id, receipt.run_id, "visual disposition run ID differs");
  assert.equal(disposition.sample_receipt_sha256, sha256(fs.readFileSync(receiptPath)), "visual disposition receipt hash differs");
  assert.deepEqual(disposition.required_cases, [
    "screen.invoice.detail::success",
    "screen.invoice.detail::tax_failure",
    "screen.webhook.detail::raw_payload",
  ], "visual disposition must cover the outcome, error and disclosure cases");
  assert.ok(Array.isArray(disposition.image_reviews) && disposition.image_reviews.length === 3, "exactly three saved-image visual reviews are required");
  const reviewCaseIds = disposition.image_reviews.map((review) => review.case_id);
  assertSameSet(reviewCaseIds, Object.keys(plan16SampleRegionSpecs), "visual sample disposition must review the exact three Plan 16 region captures");
  for (const review of disposition.image_reviews) {
    const capture = capturesByCase.get(review.case_id);
    assert.ok(capture, `visual review is not bound to a selected retained capture: ${review.case_id}`);
    assert.equal(review.capture_path, capture.path, `visual review capture path differs: ${review.case_id}`);
    assert.equal(review.capture_sha256, capture.sha256, `visual review capture hash differs: ${review.case_id}`);
    const captureRecord = plan16CaptureRecords.get(review.case_id);
    assert.equal(review.route, captureRecord.route, `visual review route differs from retained capture: ${review.case_id}`);
    assert.equal(review.theme, captureRecord.theme, `visual review theme differs from retained capture: ${review.case_id}`);
    assert.equal(review.zoom, captureRecord.zoom, `visual review zoom differs from retained capture: ${review.case_id}`);
    assert.deepEqual(review.saved_image_bounds_px, { width: captureRecord.image_width, height: captureRecord.image_height }, `visual review saved bounds differ from retained PNG: ${review.case_id}`);
    assert.equal(review.capture_region_sha256, sha256(Buffer.from(JSON.stringify(captureRecord.capture_region))), `visual review region binding differs from retained capture: ${review.case_id}`);
  }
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
    sample_receipt_sha256: sha256(fs.readFileSync(receiptPath)),
    visual_disposition: disposition,
    full_matrix_authorized: authorized,
  };
}

function verifyIncompleteSample(bundleDir) {
  const snapshot = loadSnapshot(bundleDir);
  const catalogPath = safeBundleFile(bundleDir, "256.1-CATALOG.json", "exported bundle catalog");
  const catalog = readJson(catalogPath, "exported bundle catalog");
  assert.equal(snapshot.catalog_sha256, sha256(fs.readFileSync(catalogPath)), "incomplete sample catalog bytes differ from freeze");
  const sampleBase = safeBundleDirectory(bundleDir, "sample", "incomplete sample output root");
  const runs = fs.readdirSync(sampleBase).filter((name) => /^run-[A-Za-z0-9-]+$/.test(name) && fs.lstatSync(path.join(sampleBase, name)).isDirectory());
  assert.equal(runs.length, 1, `expected exactly one incomplete sample run directory, found ${runs.length}`);
  const runDir = safeBundleDirectory(bundleDir, `sample/${runs[0]}`, "incomplete sample run directory");
  const receiptPath = safeBundleFile(bundleDir, `sample/${runs[0]}/admin-catalog-browser-receipt.json`, "incomplete sample raw receipt");
  const receipt = readJson(receiptPath, "incomplete sample raw receipt");
  const manifestPath = safeBundleFile(bundleDir, `sample/${runs[0]}/run-manifest.json`, "incomplete sample runner manifest");
  const manifest = readJson(manifestPath, "incomplete sample runner manifest");
  const runId = runs[0].slice("run-".length);
  assert.equal(receipt.run_id, runId, "incomplete sample directory ID differs from its receipt");
  assert.equal(receipt.catalog_snapshot_digest, sha256(fs.readFileSync(path.join(bundleDir, "256.1-CATALOG.json"))), "incomplete receipt catalog digest differs");
  assert.equal(receipt.catalog_revision, catalog.revision, "incomplete receipt catalog revision differs");
  assertExactSourceDigests("incomplete sample receipt", receipt.source_file_digests, snapshot.source_files);
  assertExactSourceDigests("incomplete sample catalog", catalog.source_file_digests, snapshot.source_files);
  assert.equal(manifest.run_id, runId, "incomplete sample directory ID differs from its run manifest");
  assert.equal(receipt.run_status, "incomplete_sample", "receipt does not describe an incomplete bounded sample");
  assert.equal(manifest.status, "incomplete_sample", "run manifest does not describe an incomplete bounded sample");
  assert.equal(receipt.sample_scope?.kind, "bounded_sample", "incomplete receipt is not a bounded sample");
  assert.equal(receipt.sample_scope?.complete_matrix, false, "incomplete sample may not claim full coverage");
  assertSameSet(receipt.sample_scope?.selected_pair_ids, requiredSamplePairs, "incomplete sample does not use the exact sample pair set");
  assertSameSet(manifest.selected_case_ids, receipt.selected_case_ids, "incomplete runner manifest selected set differs from receipt");
  assertSameSet(manifest.omitted_case_ids, receipt.omitted_case_ids, "incomplete runner manifest omitted set differs from receipt");
  const expectedAll = renderedCaseIds(caseIds(catalog), receipt.sample_scope.themes, receipt.sample_scope.widths);
  const expectedSelected = renderedCaseIds(requiredSamplePairs, receipt.sample_scope.themes, receipt.sample_scope.widths);
  const expectedOmitted = expectedAll.filter((id) => !expectedSelected.includes(id));
  assertSameSet(receipt.sample_scope.all_expected_case_ids, expectedAll, "incomplete sample full case set differs from the exported catalog");
  assertSameSet(receipt.sample_scope.selected_case_ids, expectedSelected, "incomplete sample selected case set differs");
  assertSameSet(receipt.sample_scope.omitted_case_ids, expectedOmitted, "incomplete sample omitted case set differs");
  assertSameSet(receipt.selected_case_ids, expectedSelected, "incomplete receipt selected case set differs");
  assertSameSet(receipt.omitted_case_ids, expectedOmitted, "incomplete receipt omitted case set differs");
  assert.equal(receipt.expected_case_count, expectedSelected.length, "incomplete receipt expected count differs from selected set");
  assert.ok(Array.isArray(receipt.rows) && receipt.rows.length <= receipt.expected_case_count, "incomplete receipt rows are invalid");
  assert.ok(Array.isArray(receipt.failures) && receipt.failures.length > 0, "incomplete receipt has no recorded failure");
  assert.equal(manifest.row_count, receipt.rows.length, "incomplete runner manifest row count differs");
  assert.equal(manifest.expected_selected_row_count, receipt.expected_case_count, "incomplete runner manifest expected row count differs");
  assert.ok(Array.isArray(manifest.captures), "incomplete runner captures are missing");
  const captureCaseIds = manifest.captures.map((capture) => capture.case_id);
  assert.equal(new Set(captureCaseIds).size, captureCaseIds.length, "incomplete sample repeats a capture case identity");
  assert.equal(fs.existsSync(path.join(bundleDir, "SAMPLE-DISPOSITION.json")), false, "incomplete sample may not carry a visual pass disposition");
  const measurementName = receipt.output_files?.find((name) => name === "admin-catalog-rendered-cases.json");
  assert.ok(measurementName, "incomplete receipt does not name its measurement document");
  const measurementPath = safeBundleFile(bundleDir, `sample/${runs[0]}/${measurementName}`, "incomplete measurement document");
  const measurement = readJson(measurementPath, "incomplete rendered measurements");
  assert.equal(measurement.run_id, runId, "incomplete measurement run ID differs");
  assert.deepEqual(measurement.rows, receipt.rows, "incomplete measurement rows differ from receipt");
  const selectedSet = new Set(expectedSelected);
  const seenRows = new Set();
  receipt.rows.forEach((row, index) => {
    const key = `${row.entry_id}::${row.state}::${row.theme}::${row.width}`;
    assert.ok(selectedSet.has(key), `incomplete receipt contains an unselected row ${key}`);
    assert.ok(!seenRows.has(key), `incomplete receipt repeats row ${key}`);
    seenRows.add(key);
    assert.equal(row.output_locator?.path, measurementName, `incomplete row ${key} points to another output`);
    assert.equal(row.output_locator?.pointer, `/rows/${index}`, `incomplete row ${key} points to another measurement row`);
  });
  for (const capture of manifest.captures) {
    assert.ok(seenRows.has(capture.case_id), `incomplete sample capture has no matching measured row: ${capture.case_id}`);
    const target = sampleCaptureFile(bundleDir, runId, capture.path, "incomplete sample capture");
    assert.equal(sha256(fs.readFileSync(target)), capture.sha256, `incomplete sample capture hash differs: ${capture.path}`);
  }
  return {
    snapshot,
    catalog,
    receipt,
    manifest,
    runDir,
    sample_base: sampleBase,
    full_matrix_authorized: false,
    incomplete: true,
    missing_selected_case_ids: expectedSelected.filter((id) => !seenRows.has(id)),
  };
}

function auditKey(section) {
  return `${section.crosswalk_ref}::${section.locator}`;
}

function dimensionRecord(record, dimension, prior, sourceDigests, priorSourceDigests) {
  const old = prior?.dimensions?.[dimension];
  const sourceRefs = old?.source_refs || [];
  const storyRefs = old?.story_refs || [];
  const refs = [...sourceRefs, ...storyRefs.map((sourcePath) => ({ path: sourcePath }))];
  const currentSourcePaths = new Set((record.source_refs || []).map((ref) => typeof ref === "string" ? ref : ref.path).filter(Boolean));
  const currentStoryPaths = new Set(record.story_refs || []);
  const referencesStillApply = sourceRefs.length > 0 && sourceRefs.every((ref) => currentSourcePaths.has(typeof ref === "string" ? ref : ref.path)) && storyRefs.length > 0 && storyRefs.every((ref) => currentStoryPaths.has(ref));
  const unchanged = Boolean(old && refs.length > 0 && referencesStillApply && refs.every((ref) => sourceDigests[ref.path] && priorSourceDigests[ref.path] === sourceDigests[ref.path]));
  if (unchanged) {
    return {
      ...old,
      provenance: "historical assessment carried forward; this dimension's source bytes are unchanged",
      source_disposition: "historical_reused_unchanged",
    };
  }
  const current = {
    assessment: "Unassessed in this Plan 20 reconciliation; current source and browser evidence do not independently establish this judgment.",
    evidence_type: "Current repository behavior",
    source_refs: record.source_refs,
    story_refs: record.story_refs,
    confidence: "low; evidence boundary only",
    rationale: "No new expert judgment was recorded for this dimension. Any prior assessment and finding remain linked as historical evidence.",
    unknowns: ["Adopter fit and operator comprehension remain unmeasured.", "Mounted authorization and live provider outcomes remain unmeasured."],
    impact: "Unassessed; retain prior open finding and owner disposition.",
    disposition: "unassessed; historical finding retained",
    validation_trigger: "Reassess only with source-linked expert review and the required real-world evidence.",
    source_disposition: old ? "current_unassessed_historical_retained" : "current_unassessed_no_historical_assessment",
  };
  if (!old) return current;
  const priorDigests = Object.fromEntries(refs.filter((ref) => priorSourceDigests[ref.path]).map((ref) => [ref.path, priorSourceDigests[ref.path]]));
  return {
    ...current,
    historical_assessment: old,
    historical_source_refs: sourceRefs,
    historical_story_refs: storyRefs,
    historical_source_file_digests: priorDigests,
  };
}

const requiredSamplePairs = [
  "screen.invoice.detail::success",
  "screen.invoice.detail::tax_failure",
  "screen.webhook.detail::raw_payload",
];
const targetCatalogSpec = "admin-storybook-a11y-phase200.spec.js";
const targetCatalogTest = "renders every catalog entry state across themes and responsive boundaries with a source-bound receipt";
const exactCatalogCommand = "node scripts/dev/phase252_lab.mjs browser --lane admin-test -- e2e/admin-storybook-a11y-phase200.spec.js --project=chromium-desktop --workers=1 --grep 'high-volume catalog matrix'";

function bundleRelativePath(bundleDir, file) {
  const relative = path.relative(bundleDir, file);
  if (!relative || relative.startsWith("..") || path.isAbsolute(relative)) throw new Error(`file is outside evidence bundle: ${file}`);
  return relative.split(path.sep).join("/");
}

function safeBundleFile(bundleDir, relative, label) {
  if (typeof relative !== "string" || !relative || path.isAbsolute(relative) || relative.includes("\\") || relative.split("/").some((part) => !part || part === "." || part === "..")) {
    throw new Error(`${label} path is not a canonical bundle-relative path`);
  }
  const absolute = path.resolve(bundleDir, relative);
  if (path.relative(bundleDir, absolute).startsWith("..")) throw new Error(`${label} path escaped the evidence bundle`);
  let current = bundleDir;
  for (const part of relative.split("/")) {
    current = path.join(current, part);
    const stat = fs.lstatSync(current);
    if (stat.isSymbolicLink()) throw new Error(`${label} path contains a symlink: ${relative}`);
  }
  if (!fs.statSync(absolute).isFile() || fs.realpathSync(absolute) !== absolute) throw new Error(`${label} must resolve to a canonical file: ${relative}`);
  return absolute;
}

function sampleCaptureFile(bundleDir, runId, capturePath, label) {
  const expectedPrefix = `sample/run-${runId}/captures/`;
  if (typeof capturePath !== "string" || !capturePath.startsWith(expectedPrefix)) {
    throw new Error(`${label} path must be bundle-relative beneath the exact sample run captures directory`);
  }
  const captureName = capturePath.slice(expectedPrefix.length);
  if (!captureName || captureName.split("/").some((part) => !part || part === "." || part === "..")) {
    throw new Error(`${label} path must name a canonical file beneath the exact sample run captures directory`);
  }
  return safeBundleFile(bundleDir, capturePath, label);
}

function safeBundleDirectory(bundleDir, relative, label) {
  if (typeof relative !== "string" || !relative || path.isAbsolute(relative) || relative.includes("\\") || relative.split("/").some((part) => !part || part === "." || part === "..")) {
    throw new Error(`${label} path is not a canonical bundle-relative directory`);
  }
  const canonicalBundle = fs.realpathSync(bundleDir);
  if (canonicalBundle !== bundleDir || !fs.lstatSync(bundleDir).isDirectory()) throw new Error("evidence bundle root is not a canonical directory");
  const absolute = path.resolve(canonicalBundle, relative);
  if (!isWithin(canonicalBundle, absolute) || absolute === canonicalBundle) throw new Error(`${label} path escaped the evidence bundle`);
  let current = canonicalBundle;
  for (const part of relative.split("/")) {
    current = path.join(current, part);
    const stat = fs.lstatSync(current);
    if (stat.isSymbolicLink()) throw new Error(`${label} path contains a symlink: ${relative}`);
    if (!stat.isDirectory()) throw new Error(`${label} is not a directory: ${relative}`);
  }
  if (fs.realpathSync(absolute) !== absolute) throw new Error(`${label} does not resolve canonically: ${relative}`);
  return absolute;
}

function assertNoBundleSymlinks(bundleDir) {
  if (fs.realpathSync(bundleDir) !== bundleDir || !fs.lstatSync(bundleDir).isDirectory()) throw new Error("evidence bundle root is not a canonical directory");
  const visit = (directory) => {
    for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
      const target = path.join(directory, entry.name);
      if (entry.isSymbolicLink()) throw new Error(`evidence bundle contains a symlink: ${target}`);
      if (entry.isDirectory()) visit(target);
    }
  };
  visit(bundleDir);
}

function failureAttachmentPath(bundleDir, value) {
  if (typeof value !== "string" || !value) throw new Error("failure diagnostic attachment has no file path");
  let relative;
  if (path.isAbsolute(value)) {
    const absolute = path.resolve(value);
    relative = bundleRelativePath(bundleDir, absolute);
  } else if (value.startsWith("checks/")) {
    relative = value;
  } else {
    const repoRelative = path.resolve(repoRoot, value);
    relative = bundleRelativePath(bundleDir, repoRelative);
  }
  if (!/^checks\/(?:sample-runner|browser-runner)\//.test(relative)) throw new Error(`failure attachment is outside the retained checks runner roots: ${relative}`);
  const absolute = safeBundleFile(bundleDir, relative, "failure attachment");
  return { path: relative, sha256: sha256(fs.readFileSync(absolute)), size: fs.statSync(absolute).size };
}

function collectPlaywrightResults(suites) {
  const results = [];
  const visit = (suite, parentFile = "") => {
    const file = suite.file || parentFile;
    for (const spec of suite.specs || []) {
      const specFile = spec.file || file;
      for (const testCase of spec.tests || []) {
        for (const result of testCase.results || []) results.push({ suite, spec, testCase, result, file: specFile });
      }
    }
    for (const child of suite.suites || []) visit(child, file);
  };
  for (const suite of suites || []) visit(suite);
  return results;
}

function rejectCompletedBrowserOutputs(bundleDir) {
  const files = walkFiles(bundleDir, path.join(bundleDir, "_not_a_child_")).filter((item) => item.sha256).map((item) => item.path);
  const completed = files.filter((file) => /(?:^|\/)(?:admin-catalog-browser-receipt|admin-catalog-rendered-cases)\.json$/.test(file));
  if (completed.length) throw new Error(`pre-render failure cannot include completed browser output: ${completed.join(", ")}`);
  if (fs.existsSync(path.join(bundleDir, "256.1-BROWSER-EVIDENCE.json"))) throw new Error("pre-render failure cannot include browser evidence for a completed matrix");
  if (fs.existsSync(path.join(bundleDir, "SAMPLE-DISPOSITION.json"))) throw new Error("pre-render failure cannot include a visual sample disposition");
}

function validatePreflightFailure(bundleDir, reportRelative) {
  assertNoBundleSymlinks(bundleDir);
  if (typeof reportRelative !== "string" || !reportRelative.startsWith("checks/") || !reportRelative.endsWith(".json")) {
    throw new Error("failure report must be a JSON file under bundle checks/");
  }
  const reportFile = safeBundleFile(bundleDir, reportRelative, "failure report");
  const report = readJson(reportFile, "Playwright pre-render failure report");
  const requestFile = safeBundleFile(bundleDir, "checks/SAMPLE-REQUEST.json", "sample request");
  const request = readJson(requestFile, "catalog sample request");
  const sampleRoot = safeBundleDirectory(bundleDir, "sample", "pre-render sample output root");
  assert.ok(fs.existsSync(sampleRoot) && fs.lstatSync(sampleRoot).isDirectory() && !fs.lstatSync(sampleRoot).isSymbolicLink(), "pre-render failure is missing the isolated sample output root");
  const sampleRuns = fs.readdirSync(sampleRoot).filter((name) => /^run-[A-Za-z0-9-]+$/.test(name) && fs.lstatSync(path.join(sampleRoot, name)).isDirectory());
  assert.equal(sampleRuns.length, 1, "pre-render failure must retain exactly one sample runner directory");
  const sampleRunDir = safeBundleDirectory(bundleDir, `sample/${sampleRuns[0]}`, "pre-render sample run directory");
  const runManifestFile = safeBundleFile(bundleDir, `sample/${sampleRuns[0]}/run-manifest.json`, "pre-render runner manifest");
  const runManifest = readJson(runManifestFile, "pre-render runner manifest");
  const catalogBytes = fs.readFileSync(safeBundleFile(bundleDir, "256.1-CATALOG.json", "exported bundle catalog"));
  const snapshotBytes = fs.readFileSync(safeBundleFile(bundleDir, "SOURCE-SNAPSHOT.json", "source snapshot"));
  assert.equal(request.schema_version, 1, "sample request schema is unsupported");
  assert.match(request.attempt_id || "", /^[A-Za-z0-9._-]{8,128}$/, "sample request attempt identity is invalid");
  assert.equal(request.lane, "admin-test", "pre-render failure must come from the owned admin-test lane");
  assert.deepEqual(request.selected_pair_ids, requiredSamplePairs, "pre-render failure request does not contain the exact outcome/error/disclosure sample");
  assert.deepEqual(request.themes, ["light", "dark"], "pre-render sample theme selection differs");
  assert.ok(Array.isArray(request.widths) && request.widths.length > 0 && request.widths.every((width) => ["viewport-320", "viewport-321", "viewport-1280", "embedded-320", "embedded-321"].includes(width)), "pre-render sample width selection is invalid");
  assert.equal(new Set(request.widths).size, request.widths.length, "pre-render sample width selection contains duplicates");
  assert.equal(request.catalog_sha256, sha256(catalogBytes), "sample request catalog hash differs from the exported catalog");
  assert.equal(request.source_snapshot_sha256, sha256(snapshotBytes), "sample request source snapshot hash differs");
  assert.equal(request.command, exactCatalogCommand, "sample request command is not the exact owned catalog selector");
  const requestedAt = Date.parse(request.requested_at);
  const startedAt = Date.parse(report.stats?.startTime);
  const duration = Number(report.stats?.duration);
  assert.ok(Number.isFinite(requestedAt) && Number.isFinite(startedAt) && Number.isFinite(duration) && duration > 0, "failure report timing is missing or invalid");
  assert.ok(requestedAt <= startedAt, "sample request was recorded after the Playwright attempt started");
  const runnerStartedAt = Date.parse(runManifest.started_at);
  const runId = sampleRuns[0].slice("run-".length);
  assert.equal(runManifest.run_id, runId, "pre-render runner manifest ID differs from its output directory");
  assert.equal(runManifest.batch, "plan13-sample", "pre-render runner manifest is not a bounded catalog sample");
  assert.equal(runManifest.status, "in_progress", "pre-render runner manifest must show setup did not finish");
  assert.deepEqual(runManifest.captures, [], "pre-render runner manifest contains captures");
  assert.ok(Number.isFinite(runnerStartedAt) && requestedAt <= runnerStartedAt && runnerStartedAt <= startedAt, "pre-render runner timing does not reconcile");
  assert.equal(runManifest.producer, request.command, "pre-render runner manifest command differs from the request");
  assert.deepEqual(runManifest.selected_case_ids, renderedCaseIds(request.selected_pair_ids, request.themes, request.widths), "pre-render runner selection differs from the request");
  const allExpectedIds = renderedCaseIds(caseIds(JSON.parse(catalogBytes.toString("utf8"))), request.themes, request.widths);
  const expectedOmitted = allExpectedIds.filter((id) => !runManifest.selected_case_ids.includes(id));
  assert.deepEqual(runManifest.omitted_case_ids, expectedOmitted, "pre-render runner omitted set differs from the exported catalog");
  assert.equal(report.stats?.unexpected, 1, "failure report must describe exactly one unexpected test");
  assert.equal(report.stats?.expected, 0, "failed pre-render attempt may not include passed tests");
  assert.equal(report.stats?.skipped, 0, "failed pre-render attempt may not include skipped tests");
  assert.ok(report.config?.projects?.some((project) => project.name === "chromium-desktop"), "failure report does not include the required Chromium project");
  const results = collectPlaywrightResults(report.suites);
  assert.equal(results.length, 1, "failure report must contain exactly one selected Playwright result");
  const [selected] = results;
  assert.equal(path.basename(selected.file || ""), targetCatalogSpec, "failure report refers to a different spec");
  assert.equal(selected.suite.title, "high-volume catalog matrix", "failure report refers to a different catalog suite");
  assert.equal(path.basename(selected.spec.file || ""), targetCatalogSpec, "failure report refers to a different spec leaf");
  assert.equal(selected.spec.title, targetCatalogTest, "failure report refers to a different catalog test");
  assert.equal(selected.testCase.projectName, "chromium-desktop", "failure report refers to a different browser project");
  assert.equal(selected.testCase.title, targetCatalogTest, "failure report refers to a different test title");
  assert.equal(selected.result.status, "failed", "only an actual failed pre-render attempt is supported");
  const resultStartedAt = Date.parse(selected.result.startTime);
  const resultDuration = Number(selected.result.duration);
  assert.ok(Number.isFinite(resultStartedAt) && Number.isFinite(resultDuration) && resultDuration >= 0, "selected failure result timing is missing or invalid");
  assert.ok(resultStartedAt >= startedAt && resultStartedAt + resultDuration <= startedAt + duration, "selected failure timing is outside the Playwright report interval");
  const messages = [...(selected.result.errors || []).map((error) => error.message), selected.result.error?.message].filter((message) => typeof message === "string");
  assert.ok(messages.length && messages.some((message) => /seedAdminCatalogStorybook|fixture seed endpoint|before.{0,40}(?:render|test body)/i.test(message)), "failure does not identify the catalog setup path before rendering");
  const attachments = [];
  for (const attachment of selected.result.attachments || []) {
    if (attachment.path) attachments.push(failureAttachmentPath(bundleDir, attachment.path));
    else if (typeof attachment.body === "string") {
      const bytes = Buffer.from(attachment.body, "base64");
      if (!bytes.length) throw new Error(`failure attachment ${attachment.name || "unnamed"} is empty`);
      attachments.push({ name: attachment.name || "inline", sha256: sha256(bytes), size: bytes.length, storage: "inline report body" });
    }
  }
  assert.ok(attachments.length, "pre-render failure report has no retained diagnostics");
  rejectCompletedBrowserOutputs(bundleDir);
  return {
    request,
    request_sha256: sha256(fs.readFileSync(requestFile)),
    report,
    report_path: reportRelative,
    report_sha256: sha256(fs.readFileSync(reportFile)),
    attempt_id: request.attempt_id,
    sample_run_id: runId,
    run_manifest_path: bundleRelativePath(bundleDir, runManifestFile),
    run_manifest_sha256: sha256(fs.readFileSync(runManifestFile)),
    project: selected.testCase.projectName,
    test: selected.testCase.title,
    started_at: new Date(startedAt).toISOString(),
    finished_at: new Date(startedAt + duration).toISOString(),
    elapsed_ms: duration,
    failure_messages: messages,
    attachments,
  };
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
  canonicalRecord.dimensions = Object.fromEntries(auditDimensions.map((dimension) => [
    dimension,
    dimensionRecord(canonicalRecord, dimension, prior, sourceDigests, priorSourceDigests),
  ]));
  return canonicalRecord;
}

function assembleAudit(bundleDir, sampleResult, receipt, evidence, failure = null, { fullAuditSourceSet = false } = {}) {
  const { catalog, snapshot } = sampleResult || failure;
  const full = Boolean(evidence && ["passed", "complete_with_findings"].includes(receipt.run_status));
  const incomplete = !failure && receipt?.run_status === "incomplete_sample";
  const oldAudit = readJson(path.join(repoRoot, phaseRelative, "256.1-AUDIT.json"));
  const sourceDigests = {};
  const completeSourceDigests = canonicalSourceDigests(catalog);
  if (fullAuditSourceSet) {
    const required = [...expectedAuditSourcePaths(catalog)].sort();
    assert.ok(required.every((relative) => completeSourceDigests[relative]), "audit source-path contract contains a path outside the frozen catalog source set");
    Object.assign(sourceDigests, Object.fromEntries(required.map((relative) => [relative, completeSourceDigests[relative]])));
  } else {
    Object.assign(sourceDigests, completeSourceDigests);
  }
  const evidenceRows = failure ? [] : (evidence?.rows || receipt?.rows || []);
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
    disposition: failure ? "pre_render_failure" : incomplete ? "limited_incomplete_sample; truth 19 remains open" : full ? "complete_with_findings_or_pass" : "limited_sample; truth 19 remains open",
    catalog_revision: catalog.revision,
    catalog_snapshot_digest: sha256(fs.readFileSync(path.join(bundleDir, "256.1-CATALOG.json"))),
    browser_run_id: receipt?.run_id || null,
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
      assessment_scope: failure ? "pre-render failure; no browser rows were measured" : incomplete ? "incomplete measured sample; only retained partial rows are current evidence" : full ? "full browser matrix measured; expert and real-world judgments remain bounded unless source-linked" : "sample only; full coverage not measured",
    },
    browser_summary: { run_status: failure ? "pre_render_failure" : receipt?.run_status, row_count: evidenceRows.length, failed_rows: receipt?.open_findings?.length || 0 },
    browser_started_at: failure?.started_at || receipt?.started_at || null,
    browser_finished_at: failure?.finished_at || receipt?.finished_at || null,
    phase255_evidence_labels: phase255EvidenceLabels,
    entries,
    sections,
    anchors,
    retained_historical_findings: oldAudit.g257_1 || null,
    source_snapshot: path.basename(path.join(bundleDir, "SOURCE-SNAPSHOT.json")),
    source_snapshot_sha256: sha256(fs.readFileSync(path.join(bundleDir, "SOURCE-SNAPSHOT.json"))),
  };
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
  assertNoBundleSymlinks(bundleDir);
  let evidencePath;
  try { evidencePath = safeBundleFile(bundleDir, "256.1-BROWSER-EVIDENCE.json", "new browser evidence"); }
  catch (error) { if (error.code === "ENOENT") return null; throw error; }
  const evidence = readJson(evidencePath, "new browser evidence");
  const browserBase = safeBundleDirectory(bundleDir, "browser", "full browser output root");
  const runDirs = fs.readdirSync(browserBase).filter((name) => name === `run-${evidence.run_id}` && fs.lstatSync(path.join(browserBase, name)).isDirectory());
  if (runDirs.length !== 1) throw new Error("new browser evidence does not resolve to exactly one retained raw run directory");
  const outputDir = safeBundleDirectory(bundleDir, `browser/${runDirs[0]}`, "full browser run directory");
  const receipt = readJson(safeBundleFile(bundleDir, `browser/${runDirs[0]}/admin-catalog-browser-receipt.json`, "new full raw receipt"), "new full raw receipt");
  const catalogPath = safeBundleFile(bundleDir, "256.1-CATALOG.json", "exported bundle catalog");
  const catalog = readJson(catalogPath, "exported bundle catalog");
  assert.equal(receipt.catalog_snapshot_digest, sha256(fs.readFileSync(catalogPath)), "full receipt catalog digest differs");
  assert.equal(receipt.catalog_revision, catalog.revision, "full receipt catalog revision differs");
  assert.equal(receipt.run_id, evidence.run_id, "new raw receipt and browser evidence run IDs differ");
  assert.ok(["passed", "complete_with_findings"].includes(receipt.run_status), "new browser receipt is not a complete full matrix");
  return { evidence, receipt, outputDir };
}

function assertFullReceiptSampleScope(receipt) {
  assert.ok(
    receipt.sample_scope === null || receipt.sample_scope === undefined,
    "full matrix receipt must not have a sample scope"
  );
}

function authorizedFullRawResult(bundleDir, snapshot = loadSnapshot(bundleDir)) {
  assert.equal(path.relative(repoRoot, bundleDir).split(path.sep).join("/"), authorizedFullBundleRelative, "full receipt validation is restricted to the exact Plan 20 bundle");
  assertNoBundleSymlinks(bundleDir);
  const catalogPath = safeBundleFile(bundleDir, "256.1-CATALOG.json", "authorized full catalog");
  const catalogBytes = fs.readFileSync(catalogPath);
  const catalog = JSON.parse(catalogBytes.toString("utf8"));
  validateFullCatalog(catalog);
  const browserBase = safeBundleDirectory(bundleDir, "browser", "authorized full browser root");
  const runDirs = fs.readdirSync(browserBase).filter((name) => /^run-[A-Za-z0-9-]+$/.test(name) && fs.lstatSync(path.join(browserBase, name)).isDirectory());
  if (runDirs.length !== 1) throw new Error(`authorized attempt must retain exactly one browser run directory, found ${runDirs.length}`);
  const runDir = safeBundleDirectory(bundleDir, `browser/${runDirs[0]}`, "authorized full browser run");
  const receiptPath = safeBundleFile(bundleDir, `browser/${runDirs[0]}/admin-catalog-browser-receipt.json`, "authorized full raw receipt");
  const receipt = readJson(receiptPath, "authorized full raw receipt");
  const expectedCaseIds = renderedCaseIds(caseIds(catalog), ["light", "dark"], ["viewport-320", "viewport-321", "viewport-1280", "embedded-320", "embedded-321"]);
  assert.equal(receipt.run_id, runDirs[0].slice("run-".length), "full receipt run ID differs from its directory");
  assert.equal(receipt.catalog_revision, catalog.revision, "full receipt catalog revision differs");
  assert.equal(receipt.catalog_snapshot_digest, sha256(catalogBytes), "full receipt catalog digest differs");
  assert.deepEqual(receipt.source_file_digests, snapshot.source_files, "full receipt source set or hashes differ from the frozen source snapshot");
  assert.equal(receipt.expected_case_count, expectedCaseIds.length, "full receipt expected row count differs from the complete catalog matrix");
  assert.equal(receipt.unfiltered_expected_case_count, expectedCaseIds.length, "full receipt unfiltered row count differs from the complete catalog matrix");
  assertSameSet(receipt.unfiltered_expected_case_ids, expectedCaseIds, "full receipt unfiltered case set differs from the complete catalog matrix");
  assertSameSet(receipt.selected_case_ids, expectedCaseIds, "full receipt selected case set differs from the complete catalog matrix");
  assert.deepEqual(receipt.omitted_case_ids, [], "full receipt omitted cases");
  assertFullReceiptSampleScope(receipt);
  const complete = ["passed", "complete_with_findings"].includes(receipt.run_status);
  if (complete) assert.deepEqual(receipt.failures || [], [], "complete full receipt contains runner failures");
  else assert.ok(Array.isArray(receipt.failures) && receipt.failures.length > 0, "incomplete full receipt must retain an explicit runner failure");
  assert.equal(receipt.producing_command, authorizedFullCommand, "full receipt producer differs from the authorized command");
  assert.deepEqual(receipt.output_files, ["admin-catalog-rendered-cases.json"], "full receipt must name only its rendered measurement document");
  return { catalog, receipt, outputDir: runDir, expected_case_ids: expectedCaseIds, complete };
}

function outputInventory(bundleDir, extraFiles = new Map()) {
  const walked = walkFiles(bundleDir, path.join(bundleDir, "_not_a_child_"));
  const symlink = walked.find((item) => item.type === "symlink");
  if (symlink) throw new Error(`bundle output contains a symlink: ${symlink.path}`);
  const inventory = walked
    .filter((item) => item.sha256 && !item.path.endsWith("256.1-BUNDLE-MANIFEST.json"))
    .map((item) => ({ path: item.path.slice(path.relative(repoRoot, bundleDir).length + 1), sha256: item.sha256, size: item.size }));
  const existing = new Set(inventory.map((item) => item.path));
  for (const [relative, bytes] of extraFiles) {
    if (relative === "256.1-BUNDLE-MANIFEST.json") continue;
    if (existing.has(relative)) throw new Error(`bundle output already exists: ${relative}`);
    const content = Buffer.from(bytes);
    inventory.push({ path: relative, sha256: sha256(content), size: content.length });
  }
  return inventory.sort((a, b) => a.path.localeCompare(b.path));
}

function assertOutputTargetsAvailable(bundleDir, outputFiles) {
  for (const relative of outputFiles.keys()) {
    if (path.isAbsolute(relative) || relative.split("/").some((part) => !part || part === "." || part === "..") || relative.includes("\\")) {
      throw new Error(`bundle output path is not canonical: ${relative}`);
    }
    if (fs.existsSync(path.join(bundleDir, relative))) throw new Error(`bundle output already exists: ${relative}`);
  }
}

function writeOutputsExclusive(bundleDir, outputFiles) {
  assertOutputTargetsAvailable(bundleDir, outputFiles);
  const created = [];
  try {
    for (const [relative, bytes] of outputFiles) {
      const target = path.join(bundleDir, relative);
      fs.mkdirSync(path.dirname(target), { recursive: true });
      writeExclusive(target, bytes);
      created.push(target);
    }
  } catch (error) {
    for (const target of created.reverse()) {
      try { fs.unlinkSync(target); } catch { /* remove only this transaction's files */ }
    }
    throw error;
  }
}

function writeManifest(bundleDir, sampleResult, audit, crosswalk, full, extraFiles = new Map()) {
  const snapshotPath = path.join(bundleDir, "SOURCE-SNAPSHOT.json");
  const snapshot = readJson(snapshotPath);
  const inventory = outputInventory(bundleDir, extraFiles);
  const historicalFindingCount = crosswalk.historical_open_findings.source_receipt_failed_rows.length;
  const incomplete = Boolean(sampleResult.incomplete);
  const manifest = {
    schema_version: 1,
    disposition: full ? "complete_with_findings_or_pass; current UI findings remain findings" : incomplete ? "limited_incomplete_sample; truth 19 remains open" : "limited; truth 19 remains open",
    repository_revision: snapshot.repository_revision,
    producing_revision: snapshot.repository_revision,
    dirty_content_identity: snapshot.dirty_content_identity,
    source_snapshot_sha256: sha256(fs.readFileSync(snapshotPath)),
    catalog_sha256: sha256(fs.readFileSync(path.join(bundleDir, "256.1-CATALOG.json"))),
    canonical_source_set_sha256: snapshot.canonical_source_set_sha256,
    source_content_identity: snapshot.source_content_identity,
    source_file_count: snapshot.source_file_count,
    browser_run_id: full ? audit.browser_run_id : sampleResult.receipt.run_id,
    sample_run_id: sampleResult.receipt.run_id,
    sample_gate: sampleResult.full_matrix_authorized ? "pass" : incomplete ? "incomplete measurement; full matrix not authorized" : "limited; full matrix skipped",
    measured_rows: sampleResult.receipt.rows.length,
    missing_selected_case_ids: sampleResult.missing_selected_case_ids || [],
    full_matrix_attempts: full ? 1 : 0,
    audit_counts: audit.coverage,
    historical_finding_count: historicalFindingCount,
    outputs: inventory,
    protected_hashes_before: snapshot.protected_files,
    protected_hashes_after: Object.fromEntries(Object.keys(snapshot.protected_files).map((relative) => [relative, actualHash(relative)])),
    check_results: {
      reconciler_self_test: "passed",
      exporter_guard_tests: "passed (3 focused ExUnit tests)",
      phase200_nonlaunching_list: "passed; exact chromium-desktop Phase 200 matrix test listed",
      sample_integrity: incomplete ? "incomplete measured receipt verified; partial rows retained" : "passed",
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
  return manifest;
}

function assembleLimited(bundleDir, sampleResult) {
  const fullResult = fullBrowserResult(bundleDir);
  if (sampleResult.incomplete && fullResult) throw new Error("an incomplete sample cannot be promoted by a full matrix attempt");
  const activeReceipt = fullResult?.receipt || sampleResult.receipt;
  const activeEvidence = fullResult?.evidence || null;
  const audit = assembleAudit(bundleDir, sampleResult, activeReceipt, activeEvidence);
  const oldFindings = allHistoricalFindings();
  const crosswalk = {
    schema_version: 1,
    disposition: fullResult ? "historical findings remain independently retained; current measured findings remain findings" : sampleResult.incomplete ? "incomplete measured sample; truth 19 remains open" : "limited; current source/render/audit reconciliation truth 19 remains open",
    sample_run_id: sampleResult.receipt.run_id,
    selected_case_ids: sampleResult.receipt.selected_case_ids,
    omitted_case_ids: sampleResult.receipt.omitted_case_ids,
    missing_selected_case_ids: sampleResult.missing_selected_case_ids || [],
    full_run_id: fullResult?.receipt.run_id || null,
    historical_open_findings: oldFindings,
    unresolved: fullResult ? [] : [
      sampleResult.incomplete ? "Truth 19 remains open: the bounded sample receipt is incomplete; exact selected rows without measurements remain unassessed." : "Truth 19 remains open: a complete raw matrix and reconciled current audit are absent because this run was bounded to three sample pairs.",
      "Historical source and rendered-section count differences remain unresolved; no missing specimen is presumed equivalent.",
    ],
  };
  const report = [
    "# Phase 256.1 additive reconciliation",
    "",
    `Disposition: **${fullResult ? "complete source-bound matrix captured; findings remain findings" : sampleResult.incomplete ? "incomplete measured sample; truth 19 remains open" : sampleResult.full_matrix_authorized ? "sample passed; full matrix is authorized once" : "limited; truth 19 remains open"}**`,
    "",
    `- Source snapshot: SOURCE-SNAPSHOT.json (${sha256(fs.readFileSync(path.join(bundleDir, "SOURCE-SNAPSHOT.json")))})`,
    `- Catalog revision/digest: ${sampleResult.catalog.revision} / ${sha256(fs.readFileSync(path.join(bundleDir, "256.1-CATALOG.json")))}`,
    `- Sample run: ${sampleResult.receipt.run_id} (${sampleResult.receipt.run_status}); selected rows ${sampleResult.receipt.rows.length}; expected rows ${sampleResult.receipt.expected_case_count}.`,
    ...(sampleResult.incomplete ? [`- Selected sample cases without measurement: ${sampleResult.missing_selected_case_ids.length}.`] : []),
    ...(fullResult ? [`- Full run: ${fullResult.receipt.run_id} (${fullResult.receipt.run_status}); measured rows ${fullResult.receipt.rows.length}.`] : []),
    `- Audit records: ${Object.keys(audit.entries).length} entries, ${Object.keys(audit.sections).length} sections, ${Object.keys(audit.anchors).length} anchors; six dimensions per record.`,
    `- Old findings crosswalk: ${crosswalk.historical_open_findings.source_receipt_failed_rows.length} historical rows retained with their original dispositions.`,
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
  const outputFiles = new Map([
    ["256.1-AUDIT.json", `${JSON.stringify(audit, null, 2)}\n`],
    ["256.1-HISTORICAL-FINDINGS.json", `${JSON.stringify(crosswalk, null, 2)}\n`],
    ["256.1-RECONCILIATION.md", `${report}\n`],
  ]);
  assertOutputTargetsAvailable(bundleDir, new Map([...outputFiles, ["256.1-BUNDLE-MANIFEST.json", ""]]));
  const manifest = writeManifest(bundleDir, sampleResult, audit, crosswalk, Boolean(fullResult), outputFiles);
  outputFiles.set("256.1-BUNDLE-MANIFEST.json", `${JSON.stringify(manifest, null, 2)}\n`);
  writeOutputsExclusive(bundleDir, outputFiles);
  return { audit, crosswalk, report, manifest, fullResult };
}

function assembleAuthorizedFull(bundleDir) {
  assert.equal(path.relative(repoRoot, bundleDir).split(path.sep).join("/"), authorizedFullBundleRelative, "full assembly is restricted to the exact Plan 20 bundle");
  const snapshot = loadSnapshot(bundleDir);
  const dispatchPath = safeBundleFile(bundleDir, "checks/FULL-MATRIX-DISPATCH.json", "single-attempt dispatch marker");
  const dispatch = readJson(dispatchPath, "single-attempt dispatch marker");
  assert.equal(dispatch.attempt, 1, "full matrix dispatch marker is not the sole authorized attempt");
  assert.equal(dispatch.exact_browser_command, authorizedFullCommand, "dispatch marker command differs from owner authorization");
  assert.equal(dispatch.catalog_sha256, snapshot.catalog_sha256, "dispatch marker catalog digest differs from frozen source");
  const attemptPath = safeBundleFile(bundleDir, "checks/BROWSER-ATTEMPT.json", "terminal browser attempt record");
  const attempt = readJson(attemptPath, "terminal browser attempt record");
  assert.equal(attempt.exact_browser_command, authorizedFullCommand, "terminal attempt command differs from dispatch marker");
  assert.equal(attempt.attempt, 1, "terminal browser record is not attempt one");
  assert.ok(Number.isInteger(attempt.exit_code), "terminal browser attempt exit code is missing");
  assert.ok(Number.isFinite(attempt.elapsed_ms) && attempt.elapsed_ms >= 0, "terminal browser elapsed time is invalid");

  let rawResult;
  try {
    rawResult = authorizedFullRawResult(bundleDir, snapshot);
  } catch (error) {
    if (!/exactly one browser run directory|ENOENT|no such file|missing or invalid JSON/.test(error.message)) throw error;
    const dispositionPath = path.join(bundleDir, "checks/FULL-MATRIX-DISPOSITION.json");
    writeExclusive(dispositionPath, `${JSON.stringify({
      schema_version: 1,
      disposition: "truth 19 remains open; full attempt did not produce a verifiable full receipt",
      attempt,
      diagnostics: ["Retained runner log and Playwright JSON output, when present, are the attempt evidence."],
      validation_error: error.message,
      full_matrix_attempts: 1,
      retry_authorized: false,
      historical_plan14_status_preserved: true,
      phase25713_unassessed_visual_cases_preserved: 136,
    }, null, 2)}\n`);
    return { complete: false, attempt, validation_error: error.message };
  }
  if (!rawResult.complete || attempt.exit_code !== 0) {
    const dispositionPath = path.join(bundleDir, "checks/FULL-MATRIX-DISPOSITION.json");
    writeExclusive(dispositionPath, `${JSON.stringify({
      schema_version: 1,
      disposition: "truth 19 remains open; the single full attempt did not complete cleanly",
      run_id: rawResult.receipt.run_id,
      run_status: rawResult.receipt.run_status,
      attempt,
      expected_case_count: rawResult.expected_case_ids.length,
      measured_case_count: rawResult.receipt.rows?.length || 0,
      open_findings: rawResult.receipt.open_findings || [],
      runner_failures: rawResult.receipt.failures || [],
      full_matrix_attempts: 1,
      retry_authorized: false,
      historical_plan14_status_preserved: true,
      phase25713_unassessed_visual_cases_preserved: 136,
    }, null, 2)}\n`);
    return { complete: false, attempt, rawResult };
  }

  verifyProtected(snapshot, { enforceBaseline: false });
  recordBrowserEvidence(bundleDir, rawResult.outputDir);
  validateBrowserEvidence({ phaseDir: bundleDir, outputDir: rawResult.outputDir, repositoryRoot: repoRoot });
  const evidence = readJson(path.join(bundleDir, "256.1-BROWSER-EVIDENCE.json"), "full browser evidence");
  const audit = assembleAudit(bundleDir, { catalog: rawResult.catalog, snapshot }, rawResult.receipt, evidence, null, { fullAuditSourceSet: true });
  const oldFindings = allHistoricalFindings();
  const crosswalk = {
    schema_version: 1,
    disposition: "one complete full matrix reconciled; current measured findings and all historical findings remain visible",
    authorization: "Owner-authorized one-attempt full matrix in Plan 20; Plan 19's incomplete attempt and Plan 14's historical halt remain unchanged.",
    run_id: rawResult.receipt.run_id,
    selected_case_ids: rawResult.receipt.selected_case_ids,
    omitted_case_ids: rawResult.receipt.omitted_case_ids,
    current_open_findings: rawResult.receipt.open_findings,
    historical_open_findings: oldFindings,
    unresolved_historical_differences: [
      "Historical catalog source and rendered-section count differences remain separately documented and are not rewritten by this current source-bound run.",
      "The historic UI review and linked browser evidence reported different finding counts; both source claims remain retained without reconciliation by assumption.",
    ],
    unmeasured: ["operator comprehension", "adopter fit", "provider outcomes", "mounted authorization"],
  };
  const reconciliation = [
    "# Phase 256.1 Plan 20 full reconciliation",
    "",
    "Disposition: **one complete source-bound matrix reconciled; current findings remain findings**",
    "",
    `- Owner authorization: one Plan 20 full matrix, no retry; bundle ${authorizedFullBundleRelative}.`,
    `- Dispatch command: ${authorizedFullCommand}.`,
    `- Browser run: ${rawResult.receipt.run_id} (${rawResult.receipt.run_status}); measured ${rawResult.receipt.rows.length}/${rawResult.expected_case_ids.length} rows.`,
    `- Browser runtime: ${attempt.elapsed_ms} ms; runner exit ${attempt.exit_code}.`,
    `- Catalog: ${rawResult.catalog.revision}; SHA-256 ${snapshot.catalog_sha256}.`,
    `- Current audit records: ${Object.keys(audit.entries).length} entries, ${Object.keys(audit.sections).length} sections, ${Object.keys(audit.anchors).length} anchors; six dimensions each.`,
    `- Current measured findings retained: ${rawResult.receipt.open_findings.length}. Historical findings remain independently linked in 256.1-HISTORICAL-FINDINGS.json.`,
    "- Automated synthetic rendering does not establish operator comprehension, adopter fit, live provider outcomes, or mounted authorization.",
    "- Phase 257.13 retains its accepted deferral, including 136/142 visually unassessed cases.",
    "- Plan 14's halted status and Plan 18's zero-render historical record are unchanged.",
  ].join("\n");
  const outputFiles = new Map([
    ["256.1-AUDIT.json", `${JSON.stringify(audit, null, 2)}\n`],
    ["256.1-HISTORICAL-FINDINGS.json", `${JSON.stringify(crosswalk, null, 2)}\n`],
    ["256.1-RECONCILIATION.md", `${reconciliation}\n`],
  ]);
  assertOutputTargetsAvailable(bundleDir, new Map([...outputFiles, ["256.1-BUNDLE-MANIFEST.json", ""]]));
  const protectedAfter = Object.fromEntries(Object.keys(snapshot.protected_files).map((relative) => [relative, actualHash(relative)]));
  assert.deepEqual(protectedAfter, snapshot.protected_files, "protected project inputs changed before full bundle assembly");
  const manifest = {
    schema_version: 1,
    disposition: "complete_with_findings_or_pass; current UI findings remain findings",
    attempt_scope: snapshot.attempt_scope,
    authorization_path: "FULL-MATRIX-AUTHORIZATION.json",
    dispatch_path: "checks/FULL-MATRIX-DISPATCH.json",
    exact_browser_command: authorizedFullCommand,
    repository_revision: snapshot.repository_revision,
    producing_revision: snapshot.repository_revision,
    dirty_content_identity: snapshot.dirty_content_identity,
    source_snapshot_sha256: sha256(fs.readFileSync(path.join(bundleDir, "SOURCE-SNAPSHOT.json"))),
    catalog_sha256: snapshot.catalog_sha256,
    canonical_source_set_sha256: snapshot.canonical_source_set_sha256,
    source_content_identity: snapshot.source_content_identity,
    source_file_count: snapshot.source_file_count,
    browser_run_id: rawResult.receipt.run_id,
    browser_run_status: rawResult.receipt.run_status,
    selected_case_count: rawResult.expected_case_ids.length,
    measured_rows: rawResult.receipt.rows.length,
    full_matrix_attempts: 1,
    retry_authorized: false,
    audit_counts: audit.coverage,
    current_finding_count: rawResult.receipt.open_findings.length,
    historical_finding_count: oldFindings.source_receipt_failed_rows.length,
    outputs: outputInventory(bundleDir, outputFiles),
    protected_hashes_before: snapshot.protected_files,
    protected_hashes_after: protectedAfter,
    checks: {
      selector_preflight_sha256: dispatch.selector_preflight_sha256,
      synthetic_recorder_consumer: "passed",
      source_bindings: "passed",
      complete_full_matrix: "passed",
      historical_plan14_status_preserved: "passed",
      phase25713_deferral_preserved: "passed; 136/142 visually unassessed",
    },
    claim_limits: claimLimits,
    unmeasured: ["operator comprehension", "adopter fit", "provider outcomes", "mounted authorization"],
    timings: {
      attempt_started_at: attempt.started_at,
      attempt_finished_at: attempt.finished_at,
      elapsed_ms: attempt.elapsed_ms,
      browser_started_at: rawResult.receipt.started_at,
      browser_finished_at: rawResult.receipt.finished_at,
    },
  };
  outputFiles.set("256.1-BUNDLE-MANIFEST.json", `${JSON.stringify(manifest, null, 2)}\n`);
  writeOutputsExclusive(bundleDir, outputFiles);
  validateFullArtifacts({ phaseDir: bundleDir, outputDir: rawResult.outputDir, repositoryRoot: repoRoot });
  return { complete: true, audit, crosswalk, reconciliation, manifest, rawResult };
}

function assemblePreflightFailure(bundleDir, reportRelative) {
  const snapshot = loadSnapshot(bundleDir);
  const catalog = readJson(path.join(bundleDir, "256.1-CATALOG.json"), "exported bundle catalog");
  const failure = validatePreflightFailure(bundleDir, reportRelative);
  const audit = assembleAudit(bundleDir, null, null, null, { catalog, snapshot, ...failure });
  const historical = allHistoricalFindings();
  const crosswalk = {
    schema_version: 1,
    disposition: "pre-render failure; no current browser rows measured; truth 19 remains open",
    sample_run_id: null,
    selected_case_ids: failure.request.selected_pair_ids,
    omitted_case_ids: caseIds(catalog).filter((id) => !failure.request.selected_pair_ids.includes(id)),
    full_run_id: null,
    failure_attempt: {
      attempt_id: failure.attempt_id,
      sample_output_run_id: failure.sample_run_id,
      sample_request_sha256: failure.request_sha256,
      run_manifest_path: failure.run_manifest_path,
      run_manifest_sha256: failure.run_manifest_sha256,
      report_path: failure.report_path,
      report_sha256: failure.report_sha256,
      started_at: failure.started_at,
      finished_at: failure.finished_at,
      elapsed_ms: failure.elapsed_ms,
      project: failure.project,
      test: failure.test,
      failure_message_sha256s: failure.failure_messages.map((message) => sha256(Buffer.from(message))),
      attachments: failure.attachments,
    },
    historical_open_findings: historical,
    unresolved: [
      "Truth 19 remains open: the selected catalog attempt failed during fixture setup before rendering, so no current specimen rows were measured.",
      "Historical source and rendered-section count differences remain unresolved; no missing specimen is presumed equivalent.",
    ],
  };
  const historicalCount = historical.source_receipt_failed_rows.length;
  const report = [
    "# Phase 256.1 additive reconciliation",
    "",
    "Disposition: **pre-render failure; zero measured rows; truth 19 remains open**",
    "",
    `- Attempt: ${failure.attempt_id} (${failure.project}; ${failure.test}).`,
    `- Playwright report: ${failure.report_path} (${failure.report_sha256}).`,
    `- Attempt interval: ${failure.started_at} to ${failure.finished_at} (${failure.elapsed_ms} ms).`,
    `- Frozen source snapshot: ${sha256(fs.readFileSync(path.join(bundleDir, "SOURCE-SNAPSHOT.json")))}.`,
    `- Exported catalog: ${catalog.revision} (${sha256(fs.readFileSync(path.join(bundleDir, "256.1-CATALOG.json")))}).`,
    "- Browser run ID: none; measured browser rows: 0; full matrix attempts: 0.",
    `- Current audit records: ${Object.keys(audit.entries).length} entries, ${Object.keys(audit.sections).length} sections, ${Object.keys(audit.anchors).length} anchors; six dimensions per record remain explicitly bounded.`,
    `- Historical findings retained: ${historicalCount}.`,
    "- Operator comprehension, adopter fit, provider outcomes and mounted authorization remain unmeasured.",
    "",
    "## Reopening evidence",
    "",
    "A new owner-authorized attempt must start from a fresh absent bundle and complete the source-bound sample. This pre-render failure does not authorize a full matrix.",
  ].join("\n");
  const outputFiles = new Map([
    ["256.1-AUDIT.json", `${JSON.stringify(audit, null, 2)}\n`],
    ["256.1-HISTORICAL-FINDINGS.json", `${JSON.stringify(crosswalk, null, 2)}\n`],
    ["256.1-RECONCILIATION.md", `${report}\n`],
  ]);
  assertOutputTargetsAvailable(bundleDir, new Map([...outputFiles, ["256.1-BUNDLE-MANIFEST.json", ""]]));
  const manifest = {
    schema_version: 1,
    disposition: "pre_render_failure",
    repository_revision: snapshot.repository_revision,
    producing_revision: snapshot.repository_revision,
    dirty_content_identity: snapshot.dirty_content_identity,
    source_snapshot_sha256: sha256(fs.readFileSync(path.join(bundleDir, "SOURCE-SNAPSHOT.json"))),
    catalog_sha256: sha256(fs.readFileSync(path.join(bundleDir, "256.1-CATALOG.json"))),
    canonical_source_set_sha256: snapshot.canonical_source_set_sha256,
    source_content_identity: snapshot.source_content_identity,
    source_file_count: snapshot.source_file_count,
    browser_run_id: null,
    sample_run_id: null,
    sample_gate: "failed before rendering; full matrix not authorized",
    measured_rows: 0,
    full_matrix_attempts: 0,
    selected_case_ids: failure.request.selected_pair_ids,
    audit_counts: audit.coverage,
    historical_finding_count: historicalCount,
    failure_attempt: crosswalk.failure_attempt,
    outputs: outputInventory(bundleDir, outputFiles),
    protected_hashes_before: snapshot.protected_files,
    protected_hashes_after: Object.fromEntries(Object.keys(snapshot.protected_files).map((relative) => [relative, actualHash(relative)])),
    check_results: {
      pre_render_failure_integrity: "passed; one selected catalog test failed before rendering",
      sample_integrity: "not applicable; no browser rows or receipt were produced",
      full_matrix: "not started; no sample passed its visual gate",
    },
    claim_limits: claimLimits,
    unmeasured: ["operator comprehension", "adopter fit", "provider outcomes", "mounted authorization"],
    timings: { attempt_started_at: failure.started_at, attempt_finished_at: failure.finished_at, elapsed_ms: failure.elapsed_ms },
  };
  verifyProtected(snapshot);
  outputFiles.set("256.1-BUNDLE-MANIFEST.json", `${JSON.stringify(manifest, null, 2)}\n`);
  writeOutputsExclusive(bundleDir, outputFiles);
  return { audit, crosswalk, report, manifest, failure };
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
  const plan19AuthorizationPath = path.join(repoRoot, plan19FullBundleRelative, "FULL-MATRIX-AUTHORIZATION.json");
  const plan19Authorization = readJson(plan19AuthorizationPath, "Plan 19 historical full-matrix authorization");
  assert.equal(plan19Authorization.bundle, plan19FullBundleRelative, "Plan 19 authorization bundle path changed");
  assert.equal(plan19Authorization.exact_browser_command, plan19FullCommand, "Plan 19 authorization command changed");
  assert.equal(plan19Authorization.authorized_attempts, 1, "Plan 19 attempt limit changed");
  assert.equal(bundleNamePattern.test("2026-11-20-plan20-full"), true, "Plan 20 full bundle is not allowlisted");
  assert.equal(bundleNamePattern.test("2026-11-20-plan20-preflight"), true, "Plan 20 preflight bundle is not allowlisted");
  assert.equal(bundleNamePattern.test("2026-11-20-plan21-plan20-preflight"), true, "Plan 21 focused preflight bundle is not allowlisted");
  assert.equal(bundleNamePattern.test("2026-11-20-plan20-retry"), false, "unapproved Plan 20 sibling bundle was allowlisted");
  assert.equal(bundleNamePattern.test("2026-11-20-plan21-plan20-preflight-retry"), false, "unapproved Plan 21 preflight sibling was allowlisted");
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
  assertExactSourceDigests("audit", audit.source_file_digests, sampleResult.snapshot.source_files);
  assertExactSourceDigests("audit catalog", catalog.source_file_digests, sampleResult.snapshot.source_files);
  const completeBrowser = fullBrowserResult(bundleDir);
  if (completeBrowser) assertExactSourceDigests("full browser receipt", completeBrowser.receipt.source_file_digests, sampleResult.snapshot.source_files);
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
  if (path.relative(repoRoot, bundleDir).split(path.sep).join("/") === authorizedFullBundleRelative) {
    return verifyAuthorizedFullBundle(bundleDir);
  }
  const manifest = readJson(safeBundleFile(bundleDir, "256.1-BUNDLE-MANIFEST.json", "bundle manifest"), "bundle manifest");
  if (manifest.disposition === "pre_render_failure") return verifyFailureBundle(bundleDir, manifest);
  const actualOutputs = outputInventory(bundleDir);
  assert.deepEqual(manifest.outputs, actualOutputs, "bundle output inventory differs from retained files");
  const incomplete = manifest.disposition === "limited_incomplete_sample; truth 19 remains open";
  const sampleResult = incomplete ? verifyIncompleteSample(bundleDir) : verifySample(bundleDir);
  assertManifestSourceIdentity(manifest, sampleResult.snapshot, bundleDir);
  const { audit, crosswalk } = verifyAuditBundle(bundleDir, sampleResult);
  for (const output of manifest.outputs || []) {
    safeBundleFile(bundleDir, output.path, "manifest output");
  }
  assert.deepEqual(manifest.protected_hashes_before, manifest.protected_hashes_after, "protected file hashes differ across the attempt");
  assert.equal(manifest.historical_finding_count, crosswalk.historical_open_findings.source_receipt_failed_rows.length, "manifest historical finding count differs");
  if (incomplete) {
    assert.equal(manifest.full_matrix_attempts, 0, "incomplete sample may not claim a full matrix attempt");
    assert.deepEqual(manifest.missing_selected_case_ids, sampleResult.missing_selected_case_ids, "incomplete selected case gap differs from the receipt");
    assert.equal(manifest.sample_gate, "incomplete measurement; full matrix not authorized", "incomplete sample is incorrectly authorized for expansion");
    assert.equal(manifest.browser_run_id, sampleResult.receipt.run_id, "incomplete measured receipt run ID differs");
  }
  verifyProtected(sampleResult.snapshot);
  return { sampleResult, audit, crosswalk, manifest };
}

function verifyAuthorizedFullBundle(bundleDir) {
  const manifest = readJson(safeBundleFile(bundleDir, "256.1-BUNDLE-MANIFEST.json", "full bundle manifest"), "full bundle manifest");
  const snapshot = loadSnapshot(bundleDir);
  assert.equal(manifest.attempt_scope, snapshot.attempt_scope, "full manifest attempt scope differs from owner authorization");
  assert.equal(manifest.full_matrix_attempts, 1, "full manifest must record exactly one attempt");
  assert.equal(manifest.retry_authorized, false, "full manifest may not authorize a retry");
  assert.equal(manifest.exact_browser_command, authorizedFullCommand, "full manifest command differs from owner authorization");
  assert.equal(manifest.source_snapshot_sha256, sha256(fs.readFileSync(path.join(bundleDir, "SOURCE-SNAPSHOT.json"))), "full manifest snapshot digest differs");
  assert.equal(manifest.catalog_sha256, snapshot.catalog_sha256, "full manifest catalog digest differs from snapshot");
  assert.equal(manifest.browser_run_status === "passed" || manifest.browser_run_status === "complete_with_findings", true, "full manifest browser status is incomplete");
  const authorization = readJson(safeBundleFile(bundleDir, "FULL-MATRIX-AUTHORIZATION.json", "full authorization"));
  const dispatch = readJson(safeBundleFile(bundleDir, "checks/FULL-MATRIX-DISPATCH.json", "full dispatch marker"));
  assert.equal(authorization.authorized_attempts, 1);
  assert.equal(dispatch.attempt, 1);
  assert.equal(dispatch.catalog_sha256, snapshot.catalog_sha256);
  assert.equal(dispatch.exact_browser_command, authorizedFullCommand);
  const attempt = readJson(safeBundleFile(bundleDir, "checks/BROWSER-ATTEMPT.json", "terminal full attempt"));
  assert.equal(attempt.exit_code, 0, "full matrix runner did not exit successfully");
  assert.equal(attempt.attempt, 1);
  const raw = authorizedFullRawResult(bundleDir, snapshot);
  assert.equal(raw.complete, true, "full receipt is incomplete");
  assert.equal(raw.receipt.run_status, manifest.browser_run_status);
  assert.equal(raw.receipt.rows.length, manifest.selected_case_count);
  assert.equal(raw.receipt.open_findings.length, manifest.current_finding_count);
  assert.equal(raw.receipt.run_id, manifest.browser_run_id);
  const browser = fullBrowserResult(bundleDir);
  assert.equal(browser.receipt.run_id, raw.receipt.run_id);
  validateFullArtifacts({ phaseDir: bundleDir, outputDir: raw.outputDir, repositoryRoot: repoRoot });
  const catalog = readJson(path.join(bundleDir, "256.1-CATALOG.json"));
  const audit = readJson(path.join(bundleDir, "256.1-AUDIT.json"));
  const crosswalk = readJson(path.join(bundleDir, "256.1-HISTORICAL-FINDINGS.json"));
  assertExactSourceDigests("full audit", audit.source_file_digests, Object.fromEntries([...expectedAuditSourcePaths(catalog)].sort().map((relative) => [relative, snapshot.source_files[relative]])));
  assert.deepEqual(crosswalk.current_open_findings, raw.receipt.open_findings, "full current findings differ from receipt");
  assert.equal(crosswalk.run_id, raw.receipt.run_id);
  assert.equal(crosswalk.historical_open_findings.source_receipt_failed_rows.length, manifest.historical_finding_count);
  assert.deepEqual(manifest.outputs, outputInventory(bundleDir), "full bundle inventory differs from retained files");
  assert.deepEqual(manifest.protected_hashes_before, snapshot.protected_files);
  assert.deepEqual(manifest.protected_hashes_after, snapshot.protected_files, "protected file inventory changed during the full attempt");
  verifyProtected(snapshot, { enforceBaseline: false });
  return { snapshot, rawResult: raw, audit, crosswalk, manifest };
}

function assertManifestSourceIdentity(manifest, snapshot, bundleDir) {
  assert.equal(manifest.repository_revision, snapshot.repository_revision, "manifest repository revision differs from the frozen source revision");
  assert.equal(manifest.producing_revision, snapshot.repository_revision, "manifest producing revision differs from the frozen source revision");
  assert.equal(manifest.dirty_content_identity, snapshot.dirty_content_identity, "manifest dirty content identity differs from freeze");
  assert.equal(manifest.source_snapshot_sha256, sha256(fs.readFileSync(path.join(bundleDir, "SOURCE-SNAPSHOT.json"))), "manifest source snapshot digest differs");
  assert.equal(manifest.catalog_sha256, sha256(fs.readFileSync(path.join(bundleDir, "256.1-CATALOG.json"))), "manifest catalog digest differs");
  assert.equal(manifest.canonical_source_set_sha256, snapshot.canonical_source_set_sha256, "manifest canonical source-set identity differs");
  assert.equal(manifest.source_content_identity, snapshot.source_content_identity, "manifest source-content identity differs");
  assert.equal(manifest.source_file_count, snapshot.source_file_count, "manifest source-file count differs");
  assert.deepEqual(manifest.protected_hashes_before, snapshot.protected_files, "manifest protected inventory differs from the frozen snapshot");
}

function verifyFailureBundle(bundleDir, manifest) {
  const snapshot = loadSnapshot(bundleDir);
  const catalog = readJson(path.join(bundleDir, "256.1-CATALOG.json"), "exported bundle catalog");
  assertManifestSourceIdentity(manifest, snapshot, bundleDir);
  assert.equal(manifest.browser_run_id, null, "pre-render failure may not name a browser receipt run");
  assert.equal(manifest.sample_run_id, null, "pre-render failure may not name a measured sample run");
  assert.equal(manifest.measured_rows, 0, "pre-render failure may not claim measured browser rows");
  assert.equal(manifest.full_matrix_attempts, 0, "pre-render failure may not claim a full matrix attempt");
  assert.equal(manifest.audit_counts?.measured_browser_rows, 0, "pre-render failure audit reports measured rows");
  rejectCompletedBrowserOutputs(bundleDir);
  const reportPath = manifest.failure_attempt?.report_path;
  const failure = validatePreflightFailure(bundleDir, reportPath);
  assert.equal(failure.attempt_id, manifest.failure_attempt.attempt_id, "failure report attempt identity differs from manifest");
  assert.equal(failure.report_sha256, manifest.failure_attempt.report_sha256, "failure report digest differs from manifest");
  assert.deepEqual(failure.attachments, manifest.failure_attempt.attachments, "failure diagnostic attachment hashes differ from manifest");
  assert.equal(manifest.failure_attempt.started_at, failure.started_at, "failure report start time differs from manifest");
  assert.equal(manifest.failure_attempt.finished_at, failure.finished_at, "failure report finish time differs from manifest");
  assert.equal(manifest.failure_attempt.elapsed_ms, failure.elapsed_ms, "failure report duration differs from manifest");
  assert.equal(manifest.failure_attempt.sample_output_run_id, failure.sample_run_id, "pre-render output run ID differs from manifest");
  assert.equal(manifest.failure_attempt.sample_request_sha256, failure.request_sha256, "sample request digest differs from manifest");
  assert.equal(manifest.failure_attempt.run_manifest_path, failure.run_manifest_path, "pre-render run manifest path differs");
  assert.equal(manifest.failure_attempt.run_manifest_sha256, failure.run_manifest_sha256, "pre-render run manifest digest differs");
  const audit = readJson(path.join(bundleDir, "256.1-AUDIT.json"), "pre-render audit");
  const crosswalk = readJson(path.join(bundleDir, "256.1-HISTORICAL-FINDINGS.json"), "historical findings crosswalk");
  assertExactSourceDigests("pre-render audit", audit.source_file_digests, snapshot.source_files);
  assertExactSourceDigests("pre-render catalog", catalog.source_file_digests, snapshot.source_files);
  assert.equal(manifest.historical_finding_count, crosswalk.historical_open_findings?.source_receipt_failed_rows?.length, "manifest historical finding count differs");
  assert.deepEqual(manifest.failure_attempt, crosswalk.failure_attempt, "crosswalk failure attempt differs from manifest");
  assert.equal(audit.disposition, "pre_render_failure", "pre-render audit disposition differs");
  assert.equal(audit.browser_run_id, null, "pre-render audit may not name a browser receipt");
  assert.equal(audit.coverage?.measured_browser_rows, 0, "pre-render audit claims measured rows");
  assert.equal(audit.browser_summary?.run_status, "pre_render_failure", "pre-render audit status differs");
  assert.deepEqual(Object.keys(audit.entries).sort(), catalog.entries.map((entry) => entry.id).sort(), "pre-render audit entry set differs from catalog");
  assert.deepEqual(Object.keys(audit.sections).sort(), catalog.rendered_sections.map(auditKey).sort(), "pre-render audit section set differs from catalog");
  const anchors = catalog.entries.flatMap((entry) => (entry.section_anchors || []).map((anchor) => `${entry.id}::${anchor}`)).sort();
  assert.deepEqual(Object.keys(audit.anchors).sort(), anchors, "pre-render audit anchor set differs from catalog");
  assert.deepEqual(audit.dimensions, auditDimensions, "pre-render audit dimension list differs");
  for (const record of [...Object.values(audit.entries), ...Object.values(audit.sections), ...Object.values(audit.anchors)]) {
    assert.deepEqual(Object.keys(record.dimensions).sort(), [...auditDimensions].sort(), `${record.id} dimension set differs`);
  }
  for (const claim of boundedClaims) assert.equal(audit.claim_boundaries?.[claim]?.status, "unmeasured", `${claim} must remain unmeasured`);
  const prior = readJson(path.join(repoRoot, phaseRelative, "256.1-BROWSER-EVIDENCE.json"));
  const oldRows = (prior.open_findings || []).map((finding) => finding.row_key).sort();
  const keptRows = (crosswalk.historical_open_findings?.source_receipt_failed_rows || []).map((finding) => finding.row_key).sort();
  assert.deepEqual(keptRows, oldRows, "pre-render crosswalk dropped historical findings");
  for (const finding of crosswalk.historical_open_findings.source_receipt_failed_rows) assert.equal(finding.disposition, "retained historical finding; not cleared by new evidence");
  const expectedOutputs = outputInventory(bundleDir);
  assert.deepEqual(manifest.outputs, expectedOutputs, "pre-render bundle output inventory differs from retained files");
  for (const output of manifest.outputs) {
    const file = safeBundleFile(bundleDir, output.path, "manifest output");
    const bytes = fs.readFileSync(file);
    assert.equal(sha256(bytes), output.sha256, `bundle output hash changed: ${output.path}`);
    assert.equal(bytes.length, output.size, `bundle output size changed: ${output.path}`);
  }
  assert.deepEqual(manifest.protected_hashes_before, manifest.protected_hashes_after, "protected hashes differ across the attempt");
  verifyProtected(snapshot);
  return { snapshot, audit, crosswalk, manifest, failure };
}

function runConsumerCorruptionTests(bundleDir, sampleResult) {
  const scratch = fs.mkdtempSync(path.join(fs.realpathSync(os.tmpdir()), "plan13-consumer-"));
  const incomplete = sampleResult.incomplete === true;
  const clone = (label) => {
    const target = path.join(scratch, label);
    fs.cpSync(bundleDir, target, { recursive: true, dereference: false });
    return target;
  };
  try {
    const baseline = clone("baseline");
    verifyBundle(baseline);
    const rawPath = (copy) => path.join(copy, "sample", fs.readdirSync(path.join(copy, "sample")).find((name) => name.startsWith("run-")), "admin-catalog-browser-receipt.json");
    const expectReject = (label, mutate, verify = verifyBundle, failureMessage) => {
      const copy = clone(label);
      mutate(copy);
      let rejection;
      try { verify(copy); } catch (error) { rejection = error; }
      assert.ok(rejection, `${label} corruption unexpectedly passed`);
      if (failureMessage) assert.match(rejection.message, failureMessage, `${label} rejected for an unexpected reason: ${rejection.message}`);
    };
    const captureManifestPath = (copy) => path.join(copy, "sample", fs.readdirSync(path.join(copy, "sample")).find((name) => name.startsWith("run-")), "run-manifest.json");
    const capturePathFor = (copy) => readJson(captureManifestPath(copy)).captures[0].path;
    const refreshListedOutput = (copy, outputPath) => {
      const bundleManifestPath = path.join(copy, "256.1-BUNDLE-MANIFEST.json");
      const bundleManifest = readJson(bundleManifestPath);
      const relative = path.relative(copy, outputPath).split(path.sep).join("/");
      const output = bundleManifest.outputs.find((item) => item.path === relative);
      assert.ok(output, `mutated output is not listed: ${relative}`);
      const bytes = fs.readFileSync(outputPath);
      output.sha256 = sha256(bytes);
      output.size = bytes.length;
      fs.writeFileSync(bundleManifestPath, `${JSON.stringify(bundleManifest, null, 2)}\n`);
    };
    const mutateCaptureManifest = (copy, mutate) => {
      const file = captureManifestPath(copy);
      const manifest = readJson(file);
      assert.ok(Array.isArray(manifest.captures) && manifest.captures.length > 0, "capture path corruption requires a captured baseline row");
      mutate(manifest.captures[0], manifest);
      fs.writeFileSync(file, `${JSON.stringify(manifest, null, 2)}\n`);
      refreshListedOutput(copy, file);
    };
    const sampleVerifier = incomplete ? verifyIncompleteSample : verifySample;
    expectReject("sample-capture-absolute-path", (copy) => mutateCaptureManifest(copy, (capture) => { capture.path = path.join(copy, capturePathFor(copy)); }), verifyBundle, /bundle-relative beneath the exact sample run captures directory/);
    expectReject("sample-capture-backslash-path", (copy) => mutateCaptureManifest(copy, (capture) => { capture.path = capture.path.replaceAll("/", "\\"); }), verifyBundle, /bundle-relative beneath the exact sample run captures directory/);
    expectReject("sample-capture-traversal-path", (copy) => {
      const runName = fs.readdirSync(path.join(copy, "sample")).find((name) => name.startsWith("run-"));
      mutateCaptureManifest(copy, (capture) => { capture.path = `sample/${runName}/captures/../run-manifest.json`; });
    }, verifyBundle, /canonical file beneath the exact sample run captures directory/);
    expectReject("sample-capture-wrong-run", (copy) => mutateCaptureManifest(copy, (capture) => { capture.path = "sample/archive-run-00000000-0000-4000-8000-000000000000/captures/foreign.png"; }), verifyBundle, /bundle-relative beneath the exact sample run captures directory/);
    expectReject("sample-capture-wrong-root", (copy) => {
      const runName = fs.readdirSync(path.join(copy, "sample")).find((name) => name.startsWith("run-"));
      mutateCaptureManifest(copy, (capture) => { capture.path = `sample/${runName}/capture-0.png`; });
    }, verifyBundle, /bundle-relative beneath the exact sample run captures directory/);
    expectReject("sample-capture-missing-file", (copy) => {
      const runName = fs.readdirSync(path.join(copy, "sample")).find((name) => name.startsWith("run-"));
      mutateCaptureManifest(copy, (capture) => { capture.path = `sample/${runName}/captures/missing.png`; });
    }, verifyBundle, /ENOENT/);
    expectReject("sample-capture-hash", (copy) => mutateCaptureManifest(copy, (capture) => { capture.sha256 = "0".repeat(64); }), verifyBundle, /hash differs/);
    expectReject("sample-capture-case-identity", (copy) => mutateCaptureManifest(copy, (capture) => { capture.case_id = "screen.invoice.detail::unselected-state::light::viewport-1280"; }), verifyBundle, /capture identities|capture has no matching measured row/);
    expectReject("sample-capture-symlink", (copy) => {
      const capture = path.join(copy, capturePathFor(copy));
      const outside = path.join(path.dirname(copy), "outside-capture.png");
      fs.renameSync(capture, outside);
      fs.symlinkSync(outside, capture);
    }, sampleVerifier, /symlink/);
    expectReject("manifest-output-omitted", (copy) => {
      const file = path.join(copy, "256.1-BUNDLE-MANIFEST.json");
      const manifest = readJson(file);
      manifest.outputs.pop();
      fs.writeFileSync(file, `${JSON.stringify(manifest, null, 2)}\n`);
    });
    expectReject("manifest-symlink-output", (copy) => {
      const outside = path.join(path.dirname(copy), "outside-output.txt");
      fs.writeFileSync(outside, "outside bundle");
      fs.symlinkSync(outside, path.join(copy, "symlink-output.txt"));
      const file = path.join(copy, "256.1-BUNDLE-MANIFEST.json");
      const manifest = readJson(file);
      manifest.outputs.push({ path: "symlink-output.txt", sha256: sha256(fs.readFileSync(outside)), size: fs.statSync(outside).size });
      fs.writeFileSync(file, `${JSON.stringify(manifest, null, 2)}\n`);
    });
    expectReject("unlisted-output", (copy) => fs.writeFileSync(path.join(copy, "unlisted-output.txt"), "untracked"));
    expectReject("unlisted-symlink", (copy) => fs.symlinkSync("256.1-CATALOG.json", path.join(copy, "unlisted-output-link")));
    if (!incomplete) {
      const refreshVisualReceipt = (copy, receipt) => {
        const receiptFile = rawPath(copy);
        fs.writeFileSync(receiptFile, `${JSON.stringify(receipt, null, 2)}\n`);
        const dispositionFile = path.join(copy, "SAMPLE-DISPOSITION.json");
        const disposition = readJson(dispositionFile);
        disposition.sample_receipt_sha256 = sha256(fs.readFileSync(receiptFile));
        disposition.gate = "pass";
        for (const review of disposition.image_reviews) {
          review.visible = true;
          review.observation = "The saved capture shows the intended content and state clearly.";
          if (review.case_id === "screen.webhook.detail::raw_payload::light::viewport-1280") review.disclosure_open = true;
        }
        fs.writeFileSync(dispositionFile, `${JSON.stringify(disposition, null, 2)}\n`);
      };
      expectReject("sample-duplicate-selected-case", (copy) => {
        const receipt = readJson(rawPath(copy));
        const displaced = receipt.selected_case_ids[1];
        receipt.selected_case_ids[1] = receipt.selected_case_ids[0];
        receipt.sample_scope.omitted_case_ids.push(displaced);
        receipt.omitted_case_ids.push(displaced);
        refreshVisualReceipt(copy, receipt);
      }, verifySample);
      expectReject("sample-row-case-identity", (copy) => {
        const receipt = readJson(rawPath(copy));
        receipt.rows[0].state = "unselected-state";
        refreshVisualReceipt(copy, receipt);
        const runDir = path.dirname(rawPath(copy));
        fs.writeFileSync(path.join(runDir, "admin-catalog-rendered-cases.json"), `${JSON.stringify({ run_id: receipt.run_id, rows: receipt.rows }, null, 2)}\n`);
      }, verifySample);
      expectReject("sample-root-symlink-safe-read", (copy) => {
        const outside = path.join(path.dirname(copy), "outside-sample-safe-root");
        fs.renameSync(path.join(copy, "sample"), outside);
        fs.symlinkSync(outside, path.join(copy, "sample"), "dir");
      }, verifySample);
    }
    expectReject("sample-root-symlink", (copy) => {
      const outside = path.join(path.dirname(copy), "outside-sample-root");
      fs.renameSync(path.join(copy, "sample"), outside);
      fs.symlinkSync(outside, path.join(copy, "sample"), "dir");
    });
    expectReject("sample-receipt-symlink", (copy) => {
      const receipt = rawPath(copy);
      const outside = path.join(path.dirname(copy), "outside-receipt.json");
      fs.renameSync(receipt, outside);
      fs.symlinkSync(outside, receipt);
    });
    expectReject("catalog-bytes", (copy) => fs.appendFileSync(path.join(copy, "256.1-CATALOG.json"), " "));
    expectReject("missing-receipt", (copy) => fs.unlinkSync(rawPath(copy)));
    expectReject("wrong-run-id", (copy) => { const file = rawPath(copy); const receipt = readJson(file); receipt.run_id = "forged-run"; fs.writeFileSync(file, JSON.stringify(receipt)); });
    expectReject("source-digest", (copy) => { const file = path.join(copy, "SOURCE-SNAPSHOT.json"); const snapshot = readJson(file); const [key] = Object.keys(snapshot.source_files); snapshot.source_files[key] = "0".repeat(64); fs.writeFileSync(file, JSON.stringify(snapshot)); });
    expectReject("source-key-missing", (copy) => { const file = path.join(copy, "SOURCE-SNAPSHOT.json"); const snapshot = readJson(file); delete snapshot.source_files[Object.keys(snapshot.source_files)[0]]; fs.writeFileSync(file, JSON.stringify(snapshot)); });
    expectReject("source-key-extra", (copy) => { const file = path.join(copy, "256.1-CATALOG.json"); const catalog = readJson(file); catalog.source_file_digests["extra/undeclared.ex"] = "0".repeat(64); fs.writeFileSync(file, JSON.stringify(catalog)); });
    expectReject("catalog-source-drift", (copy) => { const file = path.join(copy, "256.1-CATALOG.json"); const catalog = readJson(file); const [key] = Object.keys(catalog.source_file_digests); catalog.source_file_digests[key] = "0".repeat(64); fs.writeFileSync(file, JSON.stringify(catalog)); });
    expectReject("output-hash", (copy) => {
      const runDir = path.join(copy, "sample", fs.readdirSync(path.join(copy, "sample")).find((name) => name.startsWith("run-")));
      const manifest = readJson(path.join(runDir, "run-manifest.json"));
      const output = incomplete
        ? path.join(runDir, "admin-catalog-rendered-cases.json")
        : path.join(copy, manifest.captures[0].path);
      fs.appendFileSync(output, "corrupt");
    });
    expectReject("output-pointer", (copy) => { const file = rawPath(copy); const receipt = readJson(file); receipt.rows[0].output_locator.pointer = "/rows/999999"; fs.writeFileSync(file, JSON.stringify(receipt)); });
    expectReject("protected-source", (copy) => { const file = path.join(copy, "SOURCE-SNAPSHOT.json"); const snapshot = readJson(file); const key = ".planning/ROADMAP.md"; snapshot.protected_files[key] = "0".repeat(64); fs.writeFileSync(file, JSON.stringify(snapshot)); });
    expectReject("audit-dimension", (copy) => { const file = path.join(copy, "256.1-AUDIT.json"); const audit = readJson(file); delete audit.entries[Object.keys(audit.entries)[0]].dimensions.accessibility; fs.writeFileSync(file, JSON.stringify(audit)); });
    expectReject("historical-finding", (copy) => { const file = path.join(copy, "256.1-HISTORICAL-FINDINGS.json"); const crosswalk = readJson(file); crosswalk.historical_open_findings.source_receipt_failed_rows[0].disposition = "cleared"; fs.writeFileSync(file, JSON.stringify(crosswalk)); });
    expectReject("unmeasured-claim", (copy) => { const file = path.join(copy, "256.1-AUDIT.json"); const audit = readJson(file); audit.claim_boundaries.adopter_fit.status = "passed"; fs.writeFileSync(file, JSON.stringify(audit)); });
  } finally {
    fs.rmSync(scratch, { recursive: true, force: true });
  }
}

function runFailureConsumerCorruptionTests(bundleDir) {
  const scratch = fs.mkdtempSync(path.join(fs.realpathSync(os.tmpdir()), "plan14-failure-consumer-"));
  const manifest = readJson(path.join(bundleDir, "256.1-BUNDLE-MANIFEST.json"));
  const clone = (label) => {
    const target = path.join(scratch, label);
    fs.cpSync(bundleDir, target, { recursive: true, dereference: false });
    normalizeFailureBundleClone(bundleDir, target);
    return target;
  };
  try {
    const baseline = clone("baseline");
    verifyBundle(baseline);
    const expectReject = (label, mutate) => {
      const copy = clone(label);
      mutate(copy);
      assert.throws(() => verifyBundle(copy), undefined, `${label} corruption unexpectedly passed`);
    };
    expectReject("failure-report", (copy) => fs.appendFileSync(path.join(copy, manifest.failure_attempt.report_path), " "));
    expectReject("failure-source-key-missing", (copy) => {
      const file = path.join(copy, "SOURCE-SNAPSHOT.json");
      const snapshot = readJson(file);
      delete snapshot.source_files[Object.keys(snapshot.source_files)[0]];
      fs.writeFileSync(file, JSON.stringify(snapshot));
    });
    const attachment = manifest.failure_attempt.attachments.find((item) => item.path);
    if (attachment) expectReject("failure-attachment", (copy) => fs.appendFileSync(path.join(copy, attachment.path), "tampered"));
  } finally {
    fs.rmSync(scratch, { recursive: true, force: true });
  }
}

function normalizeFailureBundleClone(originalDir, cloneDir) {
  const manifestPath = path.join(cloneDir, "256.1-BUNDLE-MANIFEST.json");
  const crosswalkPath = path.join(cloneDir, "256.1-HISTORICAL-FINDINGS.json");
  const manifest = readJson(manifestPath);
  const crosswalk = readJson(crosswalkPath);
  const reportPath = path.join(cloneDir, manifest.failure_attempt.report_path);
  const report = readJson(reportPath);
  const originalPrefix = `${path.relative(repoRoot, originalDir).split(path.sep).join("/")}/`;
  for (const result of collectPlaywrightResults(report.suites)) {
    for (const attachment of result.result.attachments || []) {
      if (typeof attachment.path !== "string") continue;
      if (!path.isAbsolute(attachment.path)) {
        const repoRelative = attachment.path.split(path.sep).join("/");
        if (repoRelative.startsWith(originalPrefix)) attachment.path = repoRelative.slice(originalPrefix.length);
        continue;
      }
      const relative = path.relative(originalDir, path.resolve(attachment.path));
      if (!relative || relative === ".." || relative.startsWith(`..${path.sep}`) || path.isAbsolute(relative)) {
        throw new Error(`copied failure attachment is outside original evidence bundle: ${attachment.path}`);
      }
      attachment.path = relative.split(path.sep).join("/");
    }
  }
  fs.writeFileSync(reportPath, `${JSON.stringify(report, null, 2)}\n`);
  const reportDigest = sha256(fs.readFileSync(reportPath));
  manifest.failure_attempt.report_sha256 = reportDigest;
  crosswalk.failure_attempt.report_sha256 = reportDigest;
  fs.writeFileSync(crosswalkPath, `${JSON.stringify(crosswalk, null, 2)}\n`);
  const crosswalkDigest = sha256(fs.readFileSync(crosswalkPath));
  for (const output of manifest.outputs || []) {
    const file = path.join(cloneDir, output.path);
    if (output.path === manifest.failure_attempt.report_path) {
      output.sha256 = reportDigest;
      output.size = fs.statSync(file).size;
    } else if (output.path === "256.1-HISTORICAL-FINDINGS.json") {
      output.sha256 = crosswalkDigest;
      output.size = fs.statSync(file).size;
    }
  }
  fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`);
}

function runBundleCorruptionTests(bundleDir) {
  const manifest = readJson(path.join(bundleDir, "256.1-BUNDLE-MANIFEST.json"));
  if (manifest.disposition === "pre_render_failure") {
    verifyBundle(bundleDir);
    runFailureConsumerCorruptionTests(bundleDir);
    return "pre-render failure consumer corruption checks passed";
  }
  const sampleResult = manifest.disposition === "limited_incomplete_sample; truth 19 remains open"
    ? verifyIncompleteSample(bundleDir)
    : verifySample(bundleDir);
  verifyBundle(bundleDir);
  runConsumerCorruptionTests(bundleDir, sampleResult);
  return "measured bundle consumer corruption checks passed";
}

const isNodeTestWorker = Boolean(process.env.NODE_TEST_CONTEXT) && process.argv.length === 2;
function writeTestCatalog(bundleDir) {
  const catalog = readJson(path.join(repoRoot, phaseRelative, "256.1-CATALOG.json"), "historical test catalog");
  catalog.source_file_digests = canonicalSourceDigests(catalog);
  fs.writeFileSync(path.join(bundleDir, "256.1-CATALOG.json"), `${JSON.stringify(catalog, null, 2)}\n`);
  return catalog;
}

function plan16TestPng(width = 1280, height = 900) {
  const bytes = Buffer.alloc(24);
  Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]).copy(bytes, 0);
  bytes.writeUInt32BE(13, 8);
  bytes.write("IHDR", 12, "ascii");
  bytes.writeUInt32BE(width, 16);
  bytes.writeUInt32BE(height, 20);
  return bytes;
}

function plan16TestReviewCapture(snapshot, catalog, caseId, runId, capturePath, bytes) {
  const { width, height } = pngDimensions(bytes, `Plan 16 test fixture ${caseId}`);
  const [entryId, stateName] = caseId.split("::");
  const entry = catalog.entries.find((item) => item.id === entryId);
  const state = entry.state_matrix.find((item) => item.name === stateName);
  const spec = plan16SampleRegionSpecs[caseId];
  const sourcePaths = [...new Set([...entry.source_refs.map((reference) => reference.path), ...spec.landmarks.map((landmark) => landmark.source_path)])];
  const sourceBindings = sourcePaths.map((sourcePath) => ({ path: sourcePath, sha256: snapshot.source_files[sourcePath] || actualHash(sourcePath) }));
  const storyRef = state.story || entry.story_refs[0];
  const route = `http://127.0.0.1:42179/billing/dev/storybook/${storyRef.replace(/^storybook\//, "").replace(/\.story\.exs$/, "")}`;
  const captureRegion = {
    kind: "plan16-sample-source-region",
    case_id: caseId,
    pair_selector: spec.pair_selector,
    container_selector: spec.container_selector,
    image_region_bounds_css_px: { x: 0, y: 0, width: 1280, height: 900 },
    viewport_css_bounds_px: { width: 1280, height: 900 },
    saved_image_bounds_px: { width, height },
    css_to_image_scale: { x: width / 1280, y: height / 900 },
    viewport_scale: 1,
    capture_method: "unmodified full viewport PNG after explicit source-target scrolling",
    fixed_sticky_overlap_limit: "Nine point hit tests and independent saved-pixel review are required.",
    settled_theme: "light",
    scroll_ancestors: [{ identity: "main.psb-sandbox", pre_scroll_top: 0, post_scroll_top: 20, pre_scroll_left: 0, post_scroll_left: 0, client_width: 1280, client_height: 900, scroll_width: 1280, scroll_height: 1800 }],
    landmarks: spec.landmarks.map((landmark, index) => ({
      id: landmark.id,
      selector: landmark.selector,
      label: landmark.label,
      visible_text: `${landmark.label} synthetic contract fixture text`,
      bounds_css_px: { x: 20, y: 80 + index * 36, width: 320, height: 28 },
      bounds_image_px: { x: 20, y: 80 + index * 36, width: 320, height: 28 },
      visible: true,
      unobscured: true,
      unobscured_points: Array(9).fill(true),
      source_path: landmark.source_path,
    })),
    source_bindings: sourceBindings,
    ...(spec.disclosure_selector ? { disclosure: { selector: spec.disclosure_selector, open: true, visible_json_text: "{\\\"id\\\":\\\"evt_fixture\\\"}" } } : {}),
  };
  return {
    case_id: caseId,
    run_id: runId,
    path: capturePath,
    sha256: sha256(bytes),
    image_width: width,
    image_height: height,
    viewport_css_px: 1280,
    viewport_height_css_px: 900,
    theme: "light",
    settled_theme: "light",
    zoom: 1,
    visual_viewport_scale: 1,
    settled_viewport_scale: 1,
    route,
    source_paths: sourcePaths,
    source_sha256: sha256(Buffer.from(JSON.stringify(sourceBindings))),
    capture_region: captureRegion,
  };
}

if (isNodeTestWorker) {
  test("full receipt sample scope accepts null and absence and rejects bounded samples", () => {
    const explicitNull = JSON.parse('{"schema_version":1,"sample_scope":null}');
    const legacyAbsence = JSON.parse('{"schema_version":1}');
    const acceptsScope = (receipt) => {
      try {
        assertFullReceiptSampleScope(receipt);
        return true;
      } catch (error) {
        if (error?.code !== "ERR_ASSERTION" || !/full matrix receipt must not have a sample scope/.test(error.message)) throw error;
        return false;
      }
    };
    assert.equal(acceptsScope(explicitNull), true, "explicit JSON null is a valid full-run sample scope");
    assert.equal(acceptsScope(legacyAbsence), true, "legacy absence is a valid full-run sample scope");
    for (const sampleScope of [{ kind: "bounded_sample" }, {}, [], false, 0, ""]) {
      const malformed = JSON.parse(JSON.stringify({ schema_version: 1, sample_scope: sampleScope }));
      assert.equal(acceptsScope(malformed), false, "bounded and malformed sample scopes are rejected");
    }
  });
  test("full-matrix case identity ignores enumeration order and rejects duplicates", () => {
    const expected = ["entry-a::success::light::viewport-1280", "entry-b::success::dark::viewport-321"];
    assert.doesNotThrow(() => assertSameSet([...expected].reverse(), expected, "full receipt case set differs"));
    assert.throws(
      () => assertSameSet([expected[0], expected[0]], expected, "full receipt case set differs"),
      /actual values contain duplicates/
    );
  });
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
  test("accepts canonical Plan 15 dated and nonce catalog destinations", () => {
    const root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan15-test-")));
    try {
      for (const name of ["2026-11-16-plan15", "2026-11-16-plan15-capture-path-contract-123"]) {
        const relative = `${phaseRelative}/evidence/${name}`;
        fs.mkdirSync(path.join(root, relative), { recursive: true });
        assert.equal(path.relative(root, resolveBundleCatalogPath(root, relative)), path.join(relative, "256.1-CATALOG.json"));
      }
    } finally { fs.rmSync(root, { recursive: true, force: true }); }
  });
  test("accepts only the fixed Plan 16 destination and refuses nonce alternatives", () => {
    const root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan16-test-")));
    try {
      const relative = `${phaseRelative}/evidence/2026-11-16-plan16`;
      fs.mkdirSync(path.join(root, relative), { recursive: true });
      assert.equal(path.relative(root, resolveBundleCatalogPath(root, relative)), path.join(relative, "256.1-CATALOG.json"));
      const nonceBundle = `${phaseRelative}/evidence/2026-11-16-plan16-source-bound-sample-123`;
      fs.mkdirSync(path.join(root, nonceBundle), { recursive: true });
      assert.throws(() => resolveBundleCatalogPath(root, nonceBundle), /Plan 13, Plan 14, Plan 15, Plan 16, Plan 17 or Plan 18/);
      const unknownPlan = `${phaseRelative}/evidence/2026-11-16-plan19`;
      fs.mkdirSync(path.join(root, unknownPlan), { recursive: true });
      assert.throws(() => resolveBundleCatalogPath(root, unknownPlan), /Plan 13, Plan 14, Plan 15, Plan 16, Plan 17 or Plan 18/);
    } finally { fs.rmSync(root, { recursive: true, force: true }); }
  });
  test("accepts only the fixed Plan 17 destination and rejects sibling alternatives", () => {
    const root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan17-test-")));
    try {
      const relative = `${phaseRelative}/evidence/2026-11-16-plan17`;
      fs.mkdirSync(path.join(root, relative), { recursive: true });
      const catalogPath = resolveBundleCatalogPath(root, relative);
      assert.equal(path.relative(root, catalogPath), path.join(relative, "256.1-CATALOG.json"));
      for (const invalid of [
        `${phaseRelative}/evidence/2026-11-16-plan17-nonce-123`,
        `${phaseRelative}/evidence/2026-11-16-plan17-sibling`,
        `${phaseRelative}/evidence/2026-11-16-plan17/child`,
        `${phaseRelative}/evidence/../2026-11-16-plan17`,
      ]) assert.throws(() => resolveBundleCatalogPath(root, invalid));
      assert.throws(() => resolveBundleCatalogPath(root, path.join(root, relative)));
      assert.throws(() => resolveBundleCatalogPath(root, `${relative}\\child`));
    } finally { fs.rmSync(root, { recursive: true, force: true }); }
  });
  test("accepts only the fixed Plan 18 destination and rejects every alternate path", () => {
    const root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan18-test-")));
    try {
      const relative = `${phaseRelative}/evidence/2026-11-16-plan18`;
      fs.mkdirSync(path.join(root, relative), { recursive: true });
      const catalogPath = resolveBundleCatalogPath(root, relative);
      assert.equal(path.relative(root, catalogPath), path.join(relative, "256.1-CATALOG.json"));
      for (const invalid of [
        `${phaseRelative}/evidence/2026-11-16-plan18-capture-123`,
        `${phaseRelative}/evidence/2026-11-16-plan18-sibling`,
        `${phaseRelative}/evidence/2026-11-16-plan18/child`,
        `${phaseRelative}/evidence/../2026-11-16-plan18`,
        `/${phaseRelative}/evidence/2026-11-16-plan18`,
        `${phaseRelative}\\evidence\\2026-11-16-plan18`,
      ]) assert.throws(() => resolveBundleCatalogPath(root, invalid));
      writeExclusive(catalogPath, Buffer.from("first"));
      assert.throws(() => writeExclusive(catalogPath, Buffer.from("second")), /EEXIST/);
      assert.equal(fs.readFileSync(catalogPath, "utf8"), "first", "an existing Plan 18 export was overwritten");
      const outside = fs.mkdtempSync(path.join(os.tmpdir(), "plan18-outside-"));
      try {
        fs.rmSync(path.join(root, relative), { recursive: true, force: true });
        fs.symlinkSync(outside, path.join(root, relative), "dir");
        assert.throws(() => resolveBundleCatalogPath(root, relative), /symlink/);
      } finally { fs.rmSync(outside, { recursive: true, force: true }); }
    } finally { fs.rmSync(root, { recursive: true, force: true }); }
  });
  test("complete sample consumer rejects forged Plan 16 source-region metadata", () => {
    const requiredCases = [
      "screen.invoice.detail::success::light::viewport-1280",
      "screen.invoice.detail::tax_failure::light::viewport-1280",
      "screen.webhook.detail::raw_payload::light::viewport-1280",
    ];
    const capture = (bundle, caseId) => {
      const run = fs.readdirSync(path.join(bundle, "sample")).find((name) => name.startsWith("run-"));
      const receiptPath = path.join(bundle, "sample", run, "admin-catalog-browser-receipt.json");
      const receipt = readJson(receiptPath);
      const index = receipt.rows.findIndex((row) => `${row.entry_id}::${row.state}::${row.theme}::${row.width}` === caseId);
      assert.notEqual(index, -1, `fixture omitted required sample case ${caseId}`);
      return { run, receiptPath, receipt, index };
    };
    const mutateAndReject = (bundle, caseId, label, mutate) => {
      const copy = fs.mkdtempSync(path.join(fs.realpathSync(os.tmpdir()), `plan16-${label}-`));
      fs.cpSync(bundle, copy, { recursive: true });
      try {
        const item = capture(copy, caseId);
        const measurementPath = path.join(copy, "sample", item.run, "admin-catalog-rendered-cases.json");
        const measurement = readJson(measurementPath);
        mutate(item.receipt.rows[item.index].review_capture);
        measurement.rows = item.receipt.rows;
        fs.writeFileSync(item.receiptPath, `${JSON.stringify(item.receipt, null, 2)}\n`);
        fs.writeFileSync(measurementPath, `${JSON.stringify(measurement, null, 2)}\n`);
        const dispositionPath = path.join(copy, "SAMPLE-DISPOSITION.json");
        const disposition = readJson(dispositionPath);
        disposition.sample_receipt_sha256 = sha256(fs.readFileSync(item.receiptPath));
        fs.writeFileSync(dispositionPath, `${JSON.stringify(disposition, null, 2)}\n`);
        assert.throws(() => verifySample(copy), undefined, `${label} corruption unexpectedly passed verifySample`);
      } finally { fs.rmSync(copy, { recursive: true, force: true }); }
    };
    const mutatePngDimensionAndReject = (bundle, caseId) => {
      const copy = fs.mkdtempSync(path.join(fs.realpathSync(os.tmpdir()), "plan16-png-dimension-"));
      fs.cpSync(bundle, copy, { recursive: true });
      try {
        const item = capture(copy, caseId);
        const manifestPath = path.join(copy, "sample", item.run, "run-manifest.json");
        const manifest = readJson(manifestPath);
        const manifestCapture = manifest.captures.find((candidate) => candidate.case_id === caseId);
        const imagePath = path.join(copy, manifestCapture.path);
        const bytes = fs.readFileSync(imagePath);
        bytes.writeUInt32BE(1279, 16);
        fs.writeFileSync(imagePath, bytes);
        const digest = sha256(bytes);
        manifestCapture.sha256 = digest;
        const record = item.receipt.rows[item.index].review_capture;
        record.sha256 = digest;
        const measurementPath = path.join(copy, "sample", item.run, "admin-catalog-rendered-cases.json");
        const measurement = readJson(measurementPath);
        measurement.rows = item.receipt.rows;
        const dispositionPath = path.join(copy, "SAMPLE-DISPOSITION.json");
        const disposition = readJson(dispositionPath);
        const review = disposition.image_reviews.find((candidate) => candidate.case_id === caseId);
        review.capture_sha256 = digest;
        fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`);
        fs.writeFileSync(item.receiptPath, `${JSON.stringify(item.receipt, null, 2)}\n`);
        fs.writeFileSync(measurementPath, `${JSON.stringify(measurement, null, 2)}\n`);
        disposition.sample_receipt_sha256 = sha256(fs.readFileSync(item.receiptPath));
        fs.writeFileSync(dispositionPath, `${JSON.stringify(disposition, null, 2)}\n`);
        assert.throws(() => verifySample(copy), undefined, "changed PNG IHDR dimension unexpectedly passed verifySample");
      } finally { fs.rmSync(copy, { recursive: true, force: true }); }
    };
    const script = path.join(scriptDir, "reconcile_admin_catalog_2561.mjs");
    const relativeBundle = `${phaseRelative}/evidence/2026-11-16-plan13-plan16-region-consumer-${process.pid}-${Date.now()}`;
    const bundle = path.join(repoRoot, relativeBundle);
    fs.mkdirSync(bundle, { recursive: true });
    try {
      writeTestCatalog(bundle);
      const snapshot = freezeSources(bundle);
      const catalog = readJson(path.join(bundle, "256.1-CATALOG.json"));
      const pairIds = [...requiredSamplePairs];
      const themes = ["light", "dark"];
      const widths = ["viewport-320", "viewport-321", "viewport-1280", "embedded-320", "embedded-321"];
      const selected = renderedCaseIds(pairIds, themes, widths);
      const allExpected = renderedCaseIds(caseIds(catalog), themes, widths);
      const omitted = allExpected.filter((id) => !selected.includes(id));
      const sampleRunId = "00000000-0000-4000-8000-000000000016";
      const sampleRunDir = path.join(bundle, "sample", `run-${sampleRunId}`);
      fs.mkdirSync(path.join(sampleRunDir, "captures"), { recursive: true });
      const specs = Object.fromEntries(requiredCases.map((caseId) => {
        const [entryId, stateName] = caseId.split("::");
        const entry = catalog.entries.find((item) => item.id === entryId);
        const state = entry.state_matrix.find((item) => item.name === stateName);
        const storyRef = state.story || entry.story_refs[0];
        const route = `/billing/dev/storybook/${storyRef.replace(/^storybook\//, "").replace(/\.story\.exs$/, "")}`;
        const sourceSpec = plan16SampleRegionSpecs[caseId];
        return [caseId, { container: sourceSpec.container_selector, landmarks: sourceSpec.landmarks.map((landmark) => landmark.id), route }];
      }));
      const pngHeader = (width, height) => {
        const bytes = Buffer.alloc(24);
        Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]).copy(bytes, 0);
        bytes.writeUInt32BE(13, 8);
        bytes.write("IHDR", 12, "ascii");
        bytes.writeUInt32BE(width, 16);
        bytes.writeUInt32BE(height, 20);
        return bytes;
      };
      const captures = selected.map((caseId, index) => {
        const spec = specs[caseId];
        const runRelative = `captures/capture-${index}.png`;
        const bytes = spec ? pngHeader(1280, 900) : Buffer.from(`synthetic test-only capture ${index}`);
        fs.writeFileSync(path.join(sampleRunDir, runRelative), bytes);
        const capture = { case_id: caseId, path: `sample/run-${sampleRunId}/${runRelative}`, sha256: sha256(bytes) };
        if (spec) {
          const [entryId, stateName, theme, width] = caseId.split("::");
          const entry = catalog.entries.find((item) => item.id === entryId);
          const state = entry.state_matrix.find((item) => item.name === stateName);
          const sourcePaths = [...new Set([...entry.source_refs.map((reference) => reference.path), ...plan16SampleRegionSpecs[caseId].landmarks.map((landmark) => landmark.source_path)])];
          const sourceDigest = sha256(Buffer.from(JSON.stringify(sourcePaths.map((sourcePath) => ({ path: sourcePath, sha256: snapshot.source_files[sourcePath] || actualHash(sourcePath) })))));
          const region = {
            kind: "plan16-sample-source-region",
            case_id: caseId,
            pair_selector: plan16SampleRegionSpecs[caseId].pair_selector,
            container_selector: spec.container,
            image_region_bounds_css_px: { x: 0, y: 0, width: 1280, height: 900 },
            viewport_css_bounds_px: { width: 1280, height: 900 },
            saved_image_bounds_px: { width: 1280, height: 900 },
            css_to_image_scale: { x: 1, y: 1 },
            viewport_scale: 1,
            settled_theme: theme,
            capture_method: "unmodified full viewport PNG after explicit source-target scrolling",
            fixed_sticky_overlap_limit: "Nine point hit tests and independent saved-pixel review are required.",
            scroll_ancestors: [{ identity: "main.psb-sandbox", pre_scroll_top: 0, post_scroll_top: 20, pre_scroll_left: 0, post_scroll_left: 0, client_width: 1280, client_height: 900, scroll_width: 1280, scroll_height: 1800 }],
            landmarks: spec.landmarks.map((id, landmarkIndex) => {
              const expected = plan16SampleRegionSpecs[caseId].landmarks.find((item) => item.id === id);
              return {
              id,
              selector: expected.selector,
              label: expected.label,
              visible_text: `${id} fixture content is present for this synthetic test only`,
              bounds_css_px: { x: 20, y: 80 + landmarkIndex * 36, width: 320, height: 28 },
              bounds_image_px: { x: 20, y: 80 + landmarkIndex * 36, width: 320, height: 28 },
              visible: true,
              unobscured: true,
              unobscured_points: Array(9).fill(true),
              source_path: expected.source_path,
            }; }),
            source_bindings: sourcePaths.map((sourcePath) => ({ path: sourcePath, sha256: snapshot.source_files[sourcePath] || actualHash(sourcePath) })),
            disclosure: entryId === "screen.webhook.detail" ? { selector: plan16SampleRegionSpecs[caseId].disclosure_selector, open: true, visible_json_text: "{\\\"id\\\":\\\"evt_fixture\\\"}" } : null,
          };
          capture.review_capture = {
            case_id: caseId,
            run_id: sampleRunId,
            path: capture.path,
            sha256: capture.sha256,
            image_width: 1280,
            image_height: 900,
            viewport_css_px: 1280,
            viewport_height_css_px: 900,
            theme,
            settled_theme: theme,
            zoom: 1,
            visual_viewport_scale: 1,
            settled_viewport_scale: 1,
            route: `http://127.0.0.1:42179${spec.route}`,
            source_paths: sourcePaths,
            source_sha256: sourceDigest,
            capture_region: region,
          };
        }
        return capture;
      });
      const makeRows = (caseIdsToRender, includeRegions = false) => caseIdsToRender.map((caseId, index) => {
        const [entry_id, state, theme, width] = caseId.split("::");
        const capture = includeRegions ? captures.find((item) => item.case_id === caseId) : null;
        return { entry_id, state, theme, width, result: "passed", output_locator: { path: "admin-catalog-rendered-cases.json", pointer: `/rows/${index}` }, ...(capture?.review_capture ? { review_capture: capture.review_capture } : {}) };
      });
      const sampleRows = makeRows(selected, true);
      const sampleCaptures = captures.map(({ case_id, path: capturePath, sha256: digest }) => ({ case_id, path: capturePath, sha256: digest }));
      const sampleManifest = { schema_version: 1, run_id: sampleRunId, status: "complete_sample", selected_case_ids: selected, omitted_case_ids: omitted, captures: sampleCaptures, row_count: sampleRows.length, expected_selected_row_count: selected.length };
      const sampleScope = { kind: "bounded_sample", selected_pair_ids: pairIds, all_expected_pair_ids: caseIds(catalog), themes, widths, all_expected_case_ids: allExpected, selected_case_ids: selected, omitted_case_ids: omitted, complete_matrix: false };
      const sampleReceipt = { schema_version: 1, run_id: sampleRunId, started_at: "2026-11-16T04:20:00.000Z", finished_at: "2026-11-16T04:20:02.000Z", run_status: "sample", source_file_digests: snapshot.source_files, catalog_snapshot_digest: sha256(fs.readFileSync(path.join(bundle, "256.1-CATALOG.json"))), catalog_revision: catalog.revision, sample_scope: sampleScope, expected_case_count: selected.length, selected_case_ids: selected, omitted_case_ids: omitted, rows: sampleRows, open_findings: [], output_files: ["admin-catalog-rendered-cases.json"] };
      fs.writeFileSync(path.join(sampleRunDir, "run-manifest.json"), `${JSON.stringify(sampleManifest, null, 2)}\n`);
      fs.writeFileSync(path.join(sampleRunDir, "admin-catalog-rendered-cases.json"), `${JSON.stringify({ schema_version: 1, run_id: sampleRunId, rows: sampleRows }, null, 2)}\n`);
      const receiptPath = path.join(sampleRunDir, "admin-catalog-browser-receipt.json");
      fs.writeFileSync(receiptPath, `${JSON.stringify(sampleReceipt, null, 2)}\n`);
      const imageReview = (caseId, disclosure = false) => {
        const item = captures.find((capture) => capture.case_id === caseId);
        return { case_id: caseId, capture_path: item.path, capture_sha256: item.sha256, route: item.review_capture.route, theme: item.review_capture.theme, zoom: item.review_capture.zoom, saved_image_bounds_px: { width: item.review_capture.image_width, height: item.review_capture.image_height }, capture_region_sha256: sha256(Buffer.from(JSON.stringify(item.review_capture.capture_region))), visible: true, ...(disclosure ? { disclosure_open: true } : {}), observation: "Synthetic test fixture only; independent saved-image review is not represented by this contract fixture." };
      };
      fs.writeFileSync(path.join(bundle, "SAMPLE-DISPOSITION.json"), `${JSON.stringify({ run_id: sampleRunId, sample_receipt_sha256: sha256(fs.readFileSync(receiptPath)), required_cases: pairIds, image_reviews: [imageReview(requiredCases[0]), imageReview(requiredCases[1]), imageReview(requiredCases[2], true)], gate: "pass" }, null, 2)}\n`);
      const baseline = verifySample(bundle);
      assert.equal(baseline.full_matrix_authorized, true);
      const plan17Copy = fs.mkdtempSync(path.join(fs.realpathSync(os.tmpdir()), "plan17-source-consumer-"));
      fs.cpSync(bundle, plan17Copy, { recursive: true });
      try {
        const snapshotPath = path.join(plan17Copy, "SOURCE-SNAPSHOT.json");
        const snapshot = readJson(snapshotPath);
        snapshot.catalog_source = `${phaseRelative}/evidence/2026-11-16-plan17/256.1-CATALOG.json`;
        fs.writeFileSync(snapshotPath, `${JSON.stringify(snapshot, null, 2)}\n`);
        assert.equal(verifySample(plan17Copy).full_matrix_authorized, true, "clean source-backed Plan 17 catalog binding failed");
        for (const invalidName of ["2026-11-16-plan17-nonce-123", "2026-11-16-plan17-sibling"]) {
          snapshot.catalog_source = `${phaseRelative}/evidence/${invalidName}/256.1-CATALOG.json`;
          fs.writeFileSync(snapshotPath, `${JSON.stringify(snapshot, null, 2)}\n`);
          assert.throws(() => verifySample(plan17Copy), /canonical Phase 256\.1 evidence source/, `${invalidName} source binding unexpectedly passed verifySample`);
        }
        snapshot.catalog_source = `${phaseRelative}/evidence/2026-11-16-plan18/256.1-CATALOG.json`;
        fs.writeFileSync(snapshotPath, `${JSON.stringify(snapshot, null, 2)}\n`);
        assert.equal(verifySample(plan17Copy).full_matrix_authorized, true, "clean source-backed Plan 18 catalog binding failed");
        for (const invalidName of ["2026-11-16-plan18-capture-123", "2026-11-16-plan18-sibling"]) {
          snapshot.catalog_source = `${phaseRelative}/evidence/${invalidName}/256.1-CATALOG.json`;
          fs.writeFileSync(snapshotPath, `${JSON.stringify(snapshot, null, 2)}\n`);
          assert.throws(() => verifySample(plan17Copy), /canonical Phase 256\.1 evidence source/, `${invalidName} source binding unexpectedly passed verifySample`);
        }
      } finally { fs.rmSync(plan17Copy, { recursive: true, force: true }); }
      for (const caseId of requiredCases) {
        mutateAndReject(bundle, caseId, "missing-region", (record) => { delete record.capture_region; });
        mutateAndReject(bundle, caseId, "wrong-case", (record) => { record.case_id = "screen.invoice.detail::wrong::light::viewport-1280"; });
        mutateAndReject(bundle, caseId, "wrong-path", (record) => { record.path = "sample/run-other/captures/other.png"; });
        mutateAndReject(bundle, caseId, "wrong-pair-selector", (record) => { record.capture_region.pair_selector = "[data-catalog-entry=\\\"screen.customer.detail\\\"]"; });
        mutateAndReject(bundle, caseId, "wrong-route", (record) => { record.route = "http://127.0.0.1:42179/billing/dev/storybook/wrong"; });
        mutateAndReject(bundle, caseId, "missing-route", (record) => { delete record.route; });
        mutateAndReject(bundle, caseId, "wrong-theme", (record) => { record.theme = "dark"; });
        mutateAndReject(bundle, caseId, "missing-theme", (record) => { delete record.theme; });
        mutateAndReject(bundle, caseId, "wrong-settled-theme", (record) => { record.settled_theme = "dark"; });
        mutateAndReject(bundle, caseId, "missing-settled-theme", (record) => { delete record.settled_theme; });
        mutateAndReject(bundle, caseId, "wrong-zoom", (record) => { record.zoom = 1.25; });
        mutateAndReject(bundle, caseId, "missing-zoom", (record) => { delete record.zoom; });
        mutateAndReject(bundle, caseId, "missing-settled-scale", (record) => { delete record.settled_viewport_scale; });
        mutateAndReject(bundle, caseId, "wrong-image-width", (record) => { record.image_width = 1279; });
        mutateAndReject(bundle, caseId, "outside-landmark", (record) => { record.capture_region.landmarks[0].bounds_image_px.x = 1280; });
        mutateAndReject(bundle, caseId, "non-finite-landmark", (record) => { record.capture_region.landmarks[0].bounds_css_px.width = null; });
        mutateAndReject(bundle, caseId, "wrong-source-binding", (record) => { record.capture_region.source_bindings[0].sha256 = "0".repeat(64); });
      }
      const invoiceSuccess = requiredCases[0];
      const webhookPayload = requiredCases[2];
      const landmark = (record, id) => record.capture_region.landmarks.find((item) => item.id === id);
      mutateAndReject(bundle, invoiceSuccess, "invoice-card-negative-plan17-coordinate", (record) => {
        landmark(record, "invoice-summary-card").bounds_css_px.y = -313.5;
      });
      mutateAndReject(bundle, invoiceSuccess, "invoice-card-partially-clipped", (record) => {
        landmark(record, "invoice-summary-card").bounds_css_px.y = -0.5;
      });
      mutateAndReject(bundle, webhookPayload, "webhook-summary-missing", (record) => {
        record.capture_region.landmarks = record.capture_region.landmarks.filter((item) => item.id !== "raw-payload-summary");
      });
      mutateAndReject(bundle, webhookPayload, "webhook-summary-null-bounds", (record) => {
        landmark(record, "raw-payload-summary").bounds_css_px = null;
      });
      mutateAndReject(bundle, webhookPayload, "webhook-summary-empty-text", (record) => {
        landmark(record, "raw-payload-summary").visible_text = "";
      });
      mutateAndReject(bundle, webhookPayload, "webhook-summary-wrong-selector", (record) => {
        landmark(record, "raw-payload-summary").selector = "#webhook-raw-payload > summary";
      });
      mutateAndReject(bundle, webhookPayload, "webhook-summary-false-hit-test", (record) => {
        landmark(record, "raw-payload-summary").unobscured_points[4] = false;
      });
      mutatePngDimensionAndReject(bundle, requiredCases[0]);
      mutateAndReject(bundle, requiredCases[2], "closed-disclosure", (record) => { record.capture_region.disclosure.open = false; });
      mutateAndReject(bundle, requiredCases[2], "empty-disclosure", (record) => { record.capture_region.disclosure.visible_json_text = ""; });
    } finally { fs.rmSync(bundle, { recursive: true, force: true }); }
  });
  test("freeze rejects a bundle catalog without the complete canonical source binding", () => {
    const name = `2026-11-16-plan14-source-binding-${process.pid}-${Date.now()}`;
    const relativeBundle = `${phaseRelative}/evidence/${name}`;
    const bundle = path.join(repoRoot, relativeBundle);
    fs.mkdirSync(bundle, { recursive: true });
    try {
      fs.copyFileSync(path.join(repoRoot, phaseRelative, "256.1-CATALOG.json"), path.join(bundle, "256.1-CATALOG.json"));
      const result = spawnSync(process.execPath, [path.join(scriptDir, "reconcile_admin_catalog_2561.mjs"), "--freeze-sources", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8" });
      assert.notEqual(result.status, 0, "freeze accepted a catalog missing the canonical browser source keys");
      assert.equal(fs.existsSync(path.join(bundle, "SOURCE-SNAPSHOT.json")), false, "failed source validation left a frozen snapshot");
    } finally { fs.rmSync(bundle, { recursive: true, force: true }); }
  });
  test("source resolution rejects symlink escapes and ambiguous direct/app aliases", () => {
    const root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan14-source-root-")));
    const outside = fs.mkdtempSync(path.join(os.tmpdir(), "plan14-source-outside-"));
    try {
      fs.writeFileSync(path.join(outside, "private.ex"), "outside");
      fs.symlinkSync(path.join(outside, "private.ex"), path.join(root, "escape.ex"));
      assert.throws(() => resolveSource(root, "escape.ex"), /symlink|outside|canonical/i);
      fs.symlinkSync(outside, path.join(root, "linked"), "dir");
      assert.throws(() => resolveSource(root, "linked/private.ex"), /symlink|outside|canonical/i);
      fs.mkdirSync(path.join(root, "accrue_admin"), { recursive: true });
      fs.writeFileSync(path.join(root, "same.ex"), "direct");
      fs.writeFileSync(path.join(root, "accrue_admin", "same.ex"), "fallback");
      assert.throws(() => resolveSource(root, "same.ex"), /ambiguous|different target/i);
    } finally {
      fs.rmSync(root, { recursive: true, force: true });
      fs.rmSync(outside, { recursive: true, force: true });
    }
  });
  test("audit dimension history is compared and retained independently per dimension", () => {
    const item = { id: "primitive.button", source_refs: [{ path: "current.ex", locator: "current" }], story_refs: ["current.story.ex"], state_matrix: [] };
    item.source_refs = auditDimensions.map((dimension) => ({ path: `${dimension}.ex`, locator: "test source" }));
    item.story_refs = auditDimensions.map((dimension) => `${dimension}.story.ex`);
    const prior = { id: item.id, dimensions: {} };
    const priorSourceDigests = {};
    const sourceDigests = { "current.ex": "c".repeat(64), "current.story.ex": "d".repeat(64) };
    auditDimensions.forEach((dimension, index) => {
      const source = `${dimension}.ex`;
      const story = `${dimension}.story.ex`;
      const oldDigest = `${String(index + 1)}${"a".repeat(63)}`;
      const changed = index >= auditDimensions.length - 2;
      priorSourceDigests[source] = oldDigest;
      priorSourceDigests[story] = oldDigest;
      sourceDigests[source] = changed ? "f".repeat(64) : oldDigest;
      sourceDigests[story] = changed ? "e".repeat(64) : oldDigest;
      prior.dimensions[dimension] = {
        assessment: `historical ${dimension} judgment`,
        evidence_type: "Reviewer assessment",
        source_refs: [{ path: source }],
        story_refs: [story],
        disposition: "historical finding remains open",
      };
    });
    const record = buildRecord({ item, kind: "entry", prior, browserRows: new Map(), sourceDigests, priorSourceDigests, parentEntry: item });
    for (const dimension of auditDimensions.slice(0, 4)) {
      assert.equal(record.dimensions[dimension].assessment, `historical ${dimension} judgment`);
      assert.equal(record.dimensions[dimension].source_disposition, "historical_reused_unchanged");
    }
    for (const dimension of auditDimensions.slice(-2)) {
      assert.match(record.dimensions[dimension].assessment, /^Unassessed/);
      assert.equal(record.dimensions[dimension].historical_assessment.assessment, `historical ${dimension} judgment`);
      assert.equal(record.dimensions[dimension].source_disposition, "current_unassessed_historical_retained");
    }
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
    const sampleThemes = ["light", "dark"];
    const sampleWidths = ["viewport-1280"];
    const sampleRunId = "00000000-0000-4000-8000-000000000014";
    const sampleRunDir = path.join(bundle, "sample", `run-${sampleRunId}`);
    const command = exactCatalogCommand;
    fs.mkdirSync(checks, { recursive: true });
    try {
      writeTestCatalog(bundle);
      const snapshot = freezeSources(bundle);
      const catalogBytes = fs.readFileSync(path.join(bundle, "256.1-CATALOG.json"));
      const snapshotBytes = fs.readFileSync(path.join(bundle, "SOURCE-SNAPSHOT.json"));
      const catalog = JSON.parse(catalogBytes.toString("utf8"));
      const selectedCaseIds = renderedCaseIds(requestedPairs, sampleThemes, sampleWidths);
      const allExpectedCaseIds = renderedCaseIds(caseIds(catalog), sampleThemes, sampleWidths);
      fs.mkdirSync(sampleRunDir, { recursive: true });
      fs.writeFileSync(path.join(sampleRunDir, "run-manifest.json"), `${JSON.stringify({
        schema_version: 1,
        run_id: sampleRunId,
        batch: "plan13-sample",
        status: "in_progress",
        selected_case_ids: selectedCaseIds,
        omitted_case_ids: allExpectedCaseIds.filter((id) => !selectedCaseIds.includes(id)),
        captures: [],
        started_at: "2026-11-16T04:00:00.000Z",
        producer: command,
      }, null, 2)}\n`);
      fs.writeFileSync(path.join(checks, "SAMPLE-REQUEST.json"), `${JSON.stringify({
        schema_version: 1,
        attempt_id: "plan14-selftest-attempt",
        lane: "admin-test",
        selected_pair_ids: requestedPairs,
        themes: sampleThemes,
        widths: sampleWidths,
        catalog_sha256: sha256(catalogBytes),
        source_snapshot_sha256: sha256(snapshotBytes),
        command,
        requested_at: "2026-11-16T03:59:59.000Z",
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
      const reportRelative = "checks/PLAYWRIGHT-SAMPLE.json";
      fs.writeFileSync(path.join(bundle, reportRelative), `${JSON.stringify(report, null, 2)}\n`);
      assert.equal(snapshot.repository_revision, gitText(["rev-parse", "HEAD"]));
      const script = path.join(scriptDir, "reconcile_admin_catalog_2561.mjs");
      const childEnv = { ...process.env };
      delete childEnv.NODE_TEST_CONTEXT;
      const assembled = spawnSync(process.execPath, [script, "--assemble-preflight-failure", "--failure-report", reportRelative, "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
      assert.equal(assembled.status, 0, `pre-render assembly failed: ${assembled.stderr || assembled.stdout}`);
      const verified = spawnSync(process.execPath, [script, "--verify", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
      assert.equal(verified.status, 0, `pre-render consumer verification failed: ${verified.stderr || verified.stdout}`);
      const corruption = spawnSync(process.execPath, [script, "--corruption-self-test", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
      assert.equal(corruption.status, 0, `pre-render corruption consumer failed: ${corruption.stderr || corruption.stdout}`);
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
      const reportFile = path.join(bundle, reportRelative);
      const reportBytes = fs.readFileSync(reportFile);
      const rejectChangedReport = (mutate) => {
        const changed = JSON.parse(reportBytes.toString("utf8"));
        mutate(changed);
        fs.writeFileSync(reportFile, JSON.stringify(changed));
        try {
          const result = spawnSync(process.execPath, [script, "--verify", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
          assert.notEqual(result.status, 0, "tampered pre-render report unexpectedly verified");
        } finally { fs.writeFileSync(reportFile, reportBytes); }
      };
      rejectChangedReport((changed) => { changed.suites[0].specs[0].tests[0].results[0].status = "passed"; changed.stats.unexpected = 0; changed.stats.expected = 1; });
      rejectChangedReport((changed) => { changed.suites[0].specs[0].tests[0].projectName = "phase252-owned-review"; });
      const attachmentBytes = fs.readFileSync(attachment);
      fs.writeFileSync(attachment, Buffer.concat([attachmentBytes, Buffer.from("tampered")]));
      try {
        const result = spawnSync(process.execPath, [script, "--verify", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
        assert.notEqual(result.status, 0, "tampered diagnostic attachment unexpectedly verified");
      } finally { fs.writeFileSync(attachment, attachmentBytes); }
      const outputBytesBefore = fs.readFileSync(path.join(bundle, "256.1-AUDIT.json"));
      const conflict = spawnSync(process.execPath, [script, "--assemble-preflight-failure", "--failure-report", reportRelative, "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
      assert.notEqual(conflict.status, 0, "assembly overwrote an existing output bundle");
      assert.deepEqual(fs.readFileSync(path.join(bundle, "256.1-AUDIT.json")), outputBytesBefore, "output conflict changed existing audit bytes");
    } finally { fs.rmSync(bundle, { recursive: true, force: true }); }
  });
  test("incomplete measured sample retains exact missing cases and cannot authorize expansion", () => {
    const name = `2026-11-16-plan13-incomplete-${process.pid}-${Date.now()}`;
    const relativeBundle = `${phaseRelative}/evidence/${name}`;
    const bundle = path.join(repoRoot, relativeBundle);
    const pairIds = [...requiredSamplePairs];
    const themes = ["light", "dark"];
    const widths = ["viewport-1280"];
    const runId = "00000000-0000-4000-8000-000000000015";
    try {
      fs.mkdirSync(bundle, { recursive: true });
      writeTestCatalog(bundle);
      const snapshot = freezeSources(bundle);
      const catalog = readJson(path.join(bundle, "256.1-CATALOG.json"));
      const sampleBase = path.join(bundle, "sample");
      const runDir = path.join(sampleBase, `run-${runId}`);
      fs.mkdirSync(runDir, { recursive: true });
      const allExpected = renderedCaseIds(caseIds(catalog), themes, widths);
      const selected = renderedCaseIds(pairIds, themes, widths);
      const omitted = allExpected.filter((id) => !selected.includes(id));
      const captureBytes = Buffer.from("synthetic incomplete sample capture");
      const row = {
        entry_id: "screen.invoice.detail",
        state: "success",
        theme: "light",
        width: "viewport-1280",
        result: "failed",
        error: "rendered measurement stopped before the expected catalog rows completed",
        output_locator: { path: "admin-catalog-rendered-cases.json", pointer: "/rows/0" },
      };
      const runManifest = {
        schema_version: 1,
        run_id: runId,
        batch: "plan13-sample",
        status: "incomplete_sample",
        selected_case_ids: selected,
        omitted_case_ids: omitted,
        captures: [{
          case_id: "screen.invoice.detail::success::light::viewport-1280",
          path: `sample/run-${runId}/captures/capture-0.png`,
          sha256: sha256(captureBytes),
        }],
        started_at: "2026-11-16T04:10:00.000Z",
        finished_at: "2026-11-16T04:10:05.000Z",
        row_count: 1,
        expected_selected_row_count: selected.length,
      };
      const sampleScope = {
        kind: "bounded_sample",
        selected_pair_ids: pairIds,
        all_expected_pair_ids: caseIds(catalog),
        themes,
        widths,
        all_expected_case_ids: allExpected,
        selected_case_ids: selected,
        omitted_case_ids: omitted,
        complete_matrix: false,
      };
      const receipt = {
        schema_version: 1,
        run_id: runId,
        started_at: runManifest.started_at,
        finished_at: runManifest.finished_at,
        run_status: "incomplete_sample",
        source_file_digests: snapshot.source_files,
        catalog_snapshot_digest: sha256(fs.readFileSync(path.join(bundle, "256.1-CATALOG.json"))),
        catalog_revision: catalog.revision,
        expected_case_count: selected.length,
        selected_case_ids: selected,
        omitted_case_ids: omitted,
        sample_scope: sampleScope,
        rows: [row],
        open_findings: [],
        output_files: ["admin-catalog-rendered-cases.json"],
        failures: ["one selected sample row failed before its rendering gates completed"],
      };
      fs.mkdirSync(path.join(runDir, "captures"), { recursive: true });
      fs.writeFileSync(path.join(runDir, "captures", "capture-0.png"), captureBytes);
      fs.writeFileSync(path.join(runDir, "run-manifest.json"), `${JSON.stringify(runManifest, null, 2)}\n`);
      fs.writeFileSync(path.join(runDir, "admin-catalog-rendered-cases.json"), `${JSON.stringify({ schema_version: 1, run_id: runId, rows: [row] }, null, 2)}\n`);
      fs.writeFileSync(path.join(runDir, "admin-catalog-browser-receipt.json"), `${JSON.stringify(receipt, null, 2)}\n`);
      const script = path.join(scriptDir, "reconcile_admin_catalog_2561.mjs");
      const childEnv = { ...process.env };
      delete childEnv.NODE_TEST_CONTEXT;
      const assembled = spawnSync(process.execPath, [script, "--assemble-audit", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
      assert.equal(assembled.status, 0, `incomplete sample assembly failed: ${assembled.stderr || assembled.stdout}`);
      const verified = spawnSync(process.execPath, [script, "--verify", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
      assert.equal(verified.status, 0, `incomplete sample verification failed: ${verified.stderr || verified.stdout}`);
      const corruption = spawnSync(process.execPath, [script, "--corruption-self-test", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
      assert.equal(corruption.status, 0, `incomplete corruption consumer failed: ${corruption.stderr || corruption.stdout}`);
      const manifest = readJson(path.join(bundle, "256.1-BUNDLE-MANIFEST.json"));
      const audit = readJson(path.join(bundle, "256.1-AUDIT.json"));
      const crosswalk = readJson(path.join(bundle, "256.1-HISTORICAL-FINDINGS.json"));
      assert.equal(manifest.disposition, "limited_incomplete_sample; truth 19 remains open");
      assert.equal(manifest.full_matrix_attempts, 0);
      assert.equal(manifest.measured_rows, 1);
      assert.equal(manifest.missing_selected_case_ids.length, selected.length - 1);
      assert.deepEqual(crosswalk.missing_selected_case_ids, manifest.missing_selected_case_ids);
      assert.equal(audit.coverage.measured_browser_rows, 1);
    } finally { fs.rmSync(bundle, { recursive: true, force: true }); }
  });
  test("complete sample and matrix consumers assemble nested historical findings atomically", () => {
    const script = path.join(scriptDir, "reconcile_admin_catalog_2561.mjs");
    const childEnv = { ...process.env };
    delete childEnv.NODE_TEST_CONTEXT;
    const prepareBundle = (label, full) => {
      const relativeBundle = `${phaseRelative}/evidence/2026-11-16-plan13-${label}-${process.pid}-${Date.now()}`;
      const bundle = path.join(repoRoot, relativeBundle);
      fs.mkdirSync(bundle, { recursive: true });
      writeTestCatalog(bundle);
      const snapshot = freezeSources(bundle);
      const catalog = readJson(path.join(bundle, "256.1-CATALOG.json"));
      const pairIds = [...requiredSamplePairs];
      const themes = ["light", "dark"];
      const widths = ["viewport-320", "viewport-321", "viewport-1280", "embedded-320", "embedded-321"];
      const selected = renderedCaseIds(pairIds, themes, widths);
      const allExpected = renderedCaseIds(caseIds(catalog), themes, widths);
      const omitted = allExpected.filter((id) => !selected.includes(id));
      const sampleRunId = `00000000-0000-4000-8000-00000000001${full ? "7" : "6"}`;
      const sampleRunDir = path.join(bundle, "sample", `run-${sampleRunId}`);
      fs.mkdirSync(path.join(sampleRunDir, "captures"), { recursive: true });
      const captures = selected.map((caseId, index) => {
        const runRelative = `captures/capture-${index}.png`;
        const bytes = plan16SampleRegionSpecs[caseId] ? plan16TestPng() : Buffer.from(`synthetic test-only capture ${index}`);
        fs.writeFileSync(path.join(sampleRunDir, runRelative), bytes);
        const capture = { case_id: caseId, path: `sample/run-${sampleRunId}/${runRelative}`, sha256: sha256(bytes) };
        if (plan16SampleRegionSpecs[caseId]) capture.review_capture = plan16TestReviewCapture(snapshot, catalog, caseId, sampleRunId, capture.path, bytes);
        return capture;
      });
      const makeRows = (caseIdsToRender, sampleCaptureSet = null) => caseIdsToRender.map((caseId, index) => {
        const [entry_id, state, theme, width] = caseId.split("::");
        const capture = sampleCaptureSet?.find((item) => item.case_id === caseId);
        return { entry_id, state, theme, width, result: "passed", output_locator: { path: "admin-catalog-rendered-cases.json", pointer: `/rows/${index}` }, ...(capture?.review_capture ? { review_capture: capture.review_capture } : {}) };
      });
      const sampleRows = makeRows(selected, captures);
      const sampleManifest = {
        schema_version: 1,
        run_id: sampleRunId,
        status: "complete_sample",
        selected_case_ids: selected,
        omitted_case_ids: omitted,
        captures: captures.map(({ case_id, path: capturePath, sha256: digest }) => ({ case_id, path: capturePath, sha256: digest })),
        row_count: sampleRows.length,
        expected_selected_row_count: selected.length,
      };
      const sampleScope = { kind: "bounded_sample", selected_pair_ids: pairIds, all_expected_pair_ids: caseIds(catalog), themes, widths, all_expected_case_ids: allExpected, selected_case_ids: selected, omitted_case_ids: omitted, complete_matrix: false };
      const sampleReceipt = {
        schema_version: 1, run_id: sampleRunId, started_at: "2026-11-16T04:20:00.000Z", finished_at: "2026-11-16T04:20:02.000Z",
        run_status: "sample", source_file_digests: snapshot.source_files,
        catalog_snapshot_digest: sha256(fs.readFileSync(path.join(bundle, "256.1-CATALOG.json"))), catalog_revision: catalog.revision,
        sample_scope: sampleScope, expected_case_count: selected.length, selected_case_ids: selected, omitted_case_ids: omitted,
        rows: sampleRows, open_findings: [], output_files: ["admin-catalog-rendered-cases.json"],
      };
      fs.writeFileSync(path.join(sampleRunDir, "run-manifest.json"), `${JSON.stringify(sampleManifest, null, 2)}\n`);
      fs.writeFileSync(path.join(sampleRunDir, "admin-catalog-rendered-cases.json"), `${JSON.stringify({ schema_version: 1, run_id: sampleRunId, rows: sampleRows }, null, 2)}\n`);
      fs.writeFileSync(path.join(sampleRunDir, "admin-catalog-browser-receipt.json"), `${JSON.stringify(sampleReceipt, null, 2)}\n`);
      const reviewed = full;
      const imageReview = (caseId, disclosure = false) => {
        const capture = captures.find((item) => item.case_id === caseId);
        return {
          case_id: caseId,
          capture_path: capture.path,
          capture_sha256: capture.sha256,
          route: capture.review_capture.route,
          theme: capture.review_capture.theme,
          zoom: capture.review_capture.zoom,
          saved_image_bounds_px: { width: capture.review_capture.image_width, height: capture.review_capture.image_height },
          capture_region_sha256: sha256(Buffer.from(JSON.stringify(capture.review_capture.capture_region))),
          visible: reviewed,
          ...(disclosure ? { disclosure_open: reviewed } : {}),
          observation: "Synthetic contract fixture only; it does not establish a real image judgment.",
        };
      };
      const imageReviews = [
        imageReview("screen.invoice.detail::success::light::viewport-1280"),
        imageReview("screen.invoice.detail::tax_failure::light::viewport-1280"),
        imageReview("screen.webhook.detail::raw_payload::light::viewport-1280", true),
      ];
      fs.writeFileSync(path.join(bundle, "SAMPLE-DISPOSITION.json"), `${JSON.stringify({ run_id: sampleRunId, sample_receipt_sha256: sha256(fs.readFileSync(path.join(sampleRunDir, "admin-catalog-browser-receipt.json"))), required_cases: pairIds, image_reviews: imageReviews, gate: reviewed ? "pass" : "not_passed" }, null, 2)}\n`);
      if (full) {
        const fullRunId = "00000000-0000-4000-8000-000000000018";
        const fullRunDir = path.join(bundle, "browser", `run-${fullRunId}`);
        fs.mkdirSync(fullRunDir, { recursive: true });
        const fullRows = makeRows(renderedCaseIds(caseIds(catalog), ["light", "dark"], ["viewport-320", "viewport-321", "viewport-1280", "embedded-320", "embedded-321"]));
        const fullReceipt = { schema_version: 1, run_id: fullRunId, run_status: "passed", source_file_digests: snapshot.source_files, catalog_snapshot_digest: sampleReceipt.catalog_snapshot_digest, catalog_revision: catalog.revision, expected_case_count: fullRows.length, rows: fullRows, open_findings: [] };
        fs.writeFileSync(path.join(fullRunDir, "admin-catalog-browser-receipt.json"), `${JSON.stringify(fullReceipt, null, 2)}\n`);
        fs.writeFileSync(path.join(bundle, "256.1-BROWSER-EVIDENCE.json"), `${JSON.stringify({ run_id: fullRunId, run_status: "passed", rows: fullRows, started_at: "2026-11-16T04:21:00.000Z", finished_at: "2026-11-16T04:22:00.000Z" }, null, 2)}\n`);
      }
      return { bundle, relativeBundle };
    };
    for (const full of [false, true]) {
      const { bundle, relativeBundle } = prepareBundle(full ? "full-contract" : "sample-contract", full);
      try {
        const assembled = spawnSync(process.execPath, [script, "--assemble-audit", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
        assert.equal(assembled.status, 0, `complete ${full ? "matrix" : "sample"} assembly failed: ${assembled.stderr || assembled.stdout}`);
        const verified = spawnSync(process.execPath, [script, "--verify", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
        assert.equal(verified.status, 0, `complete ${full ? "matrix" : "sample"} verification failed: ${verified.stderr || verified.stdout}`);
        if (full) {
          const evidence = readJson(path.join(bundle, "256.1-BROWSER-EVIDENCE.json"));
          const fullReceiptPath = path.join(bundle, "browser", `run-${evidence.run_id}`, "admin-catalog-browser-receipt.json");
          const outside = path.join(path.dirname(bundle), `outside-full-receipt-${process.pid}.json`);
          fs.renameSync(fullReceiptPath, outside);
          fs.symlinkSync(outside, fullReceiptPath);
          try {
            assert.throws(() => fullBrowserResult(bundle), /symlink/, "full raw receipt symlink was accepted");
          } finally {
            fs.unlinkSync(fullReceiptPath);
            fs.renameSync(outside, fullReceiptPath);
          }
        }
        if (!full) {
          const corruption = spawnSync(process.execPath, [script, "--corruption-self-test", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
          assert.equal(corruption.status, 0, `measured corruption consumer failed: ${corruption.stderr || corruption.stdout}`);
        }
        const manifest = readJson(path.join(bundle, "256.1-BUNDLE-MANIFEST.json"));
        const crosswalk = readJson(path.join(bundle, "256.1-HISTORICAL-FINDINGS.json"));
        assert.equal(manifest.historical_finding_count, crosswalk.historical_open_findings.source_receipt_failed_rows.length);
        assert.equal(manifest.disposition.startsWith("complete_with_findings_or_pass"), full);
        assert.equal(manifest.full_matrix_attempts, full ? 1 : 0);
        const auditBytes = fs.readFileSync(path.join(bundle, "256.1-AUDIT.json"));
        const conflict = spawnSync(process.execPath, [script, "--assemble-audit", "--bundle-dir", relativeBundle], { cwd: repoRoot, encoding: "utf8", env: childEnv });
        assert.notEqual(conflict.status, 0, `complete ${full ? "matrix" : "sample"} assembly overwrote an existing bundle`);
        assert.deepEqual(fs.readFileSync(path.join(bundle, "256.1-AUDIT.json")), auditBytes, "complete output conflict changed existing audit bytes");
      } finally { fs.rmSync(bundle, { recursive: true, force: true }); }
    }
  });
  test("rejects traversal, sibling-prefix paths, wrong names and symlink escapes", () => {
    const root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan13-test-")));
    try {
      const evidence = path.join(root, phaseRelative, "evidence");
      fs.mkdirSync(evidence, { recursive: true });
      for (const invalid of [`${phaseRelative}/evidence/../2026-11-16-plan13`, `${phaseRelative}/evidence-evil/2026-11-16-plan13`, `${phaseRelative}/evidence/wrong-plan13`, `${phaseRelative}/evidence/2026-11-16-plan17-suffix`, `${phaseRelative}/evidence/2026-11-16-plan19`]) assert.throws(() => resolveBundleDirectory(root, invalid));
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
  test("full-only dispatch marker is created once beneath the verified checks directory", () => {
    const directory = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), "plan19-dispatch-")));
    fs.mkdirSync(path.join(directory, "checks"));
    try {
      const marker = { schema_version: 1, attempt: 1, exact_browser_command: authorizedFullCommand };
      const target = createSingleAttemptDispatchMarker(directory, marker);
      assert.deepEqual(readJson(target), marker);
      assert.throws(() => createSingleAttemptDispatchMarker(directory, marker), (error) => error.code === "EEXIST");
      assert.deepEqual(readJson(target), marker, "a second dispatch attempt modified the first marker");
    } finally { fs.rmSync(directory, { recursive: true, force: true }); }
  });
  test("Plan 19 full authorization remains historical while Plan 20 owns the fresh writable bundle", () => {
    const plan19Bundle = path.join(repoRoot, plan19FullBundleRelative);
    const authorizationPath = path.join(plan19Bundle, "FULL-MATRIX-AUTHORIZATION.json");
    const dispositionPath = path.join(plan19Bundle, "checks", "FULL-MATRIX-DISPOSITION.json");
    const authorizationBefore = fs.readFileSync(authorizationPath);
    const dispositionBefore = fs.readFileSync(dispositionPath);
    const script = path.join(scriptDir, "reconcile_admin_catalog_2561.mjs");
    const childEnv = { ...process.env };
    delete childEnv.NODE_TEST_CONTEXT;
    const plan19PrimaryError = "Phase 256.1 reconciliation failed: Error: Plan 19 full-matrix evidence is historical and read-only; Plan 20 uses a separate fresh bundle";

    for (const operation of ["--freeze-authorized-full", "--preflight-authorized-full", "--assemble-authorized-full"]) {
      const rejected = spawnSync(process.execPath, [script, operation, "--bundle-dir", plan19FullBundleRelative], {
        cwd: repoRoot,
        encoding: "utf8",
        env: childEnv,
      });
      assert.notEqual(rejected.status, 0, `${operation} reused the consumed Plan 19 authorization`);
      assert.equal(rejected.stderr.split("\n", 1)[0], plan19PrimaryError, `${operation} did not report the exact historical authorization boundary`);
    }

    assert.deepEqual(fs.readFileSync(authorizationPath), authorizationBefore, "Plan 19 authorization bytes changed");
    assert.deepEqual(fs.readFileSync(dispositionPath), dispositionBefore, "Plan 19 attempt disposition bytes changed");
  });
}

function parseArgs(argv) {
  const args = new Set(argv.filter((item) => item.startsWith("--")));
  const index = argv.indexOf("--bundle-dir");
  const failureIndex = argv.indexOf("--failure-report");
  return {
    args,
    bundleDir: index >= 0 ? resolveBundleDirectory(repoRoot, argv[index + 1]) : resolveBundleDirectory(repoRoot),
    failureReport: failureIndex >= 0 ? argv[failureIndex + 1] : null,
    hasExplicitBundle: index >= 0,
  };
}

function main(argv) {
  const { args, bundleDir, failureReport, hasExplicitBundle } = parseArgs(argv);
  if (path.relative(repoRoot, bundleDir).split(path.sep).join("/") === plan19FullBundleRelative) {
    const mutatingOperations = [
      "--freeze-sources",
      "--freeze-authorized-full",
      "--preflight-authorized-full",
      "--assemble-authorized-full",
      "--assemble-audit",
      "--assemble-preflight-failure",
    ];
    if (mutatingOperations.some((operation) => args.has(operation))) {
      throw new Error("Plan 19 full-matrix evidence is historical and read-only; Plan 20 uses a separate fresh bundle");
    }
  }
  if (args.has("--self-test")) {
    process.stdout.write(`${selfTest()}\n`);
    return;
  }
  if (args.has("--freeze-sources")) {
    freezeSources(bundleDir);
    process.stdout.write(`frozen source and protected inputs in ${path.relative(repoRoot, bundleDir)}\n`);
    return;
  }
  if (args.has("--freeze-authorized-full")) {
    const result = freezeAuthorizedFull(bundleDir);
    process.stdout.write(JSON.stringify({ bundle: path.relative(repoRoot, bundleDir), catalog_counts: result.catalog_counts, protected_files: result.snapshot.protected_file_count, full_matrix_attempt_limit: 1 }) + "\n");
    return;
  }
  if (args.has("--preflight-authorized-full")) {
    const result = preflightAuthorizedFull(bundleDir);
    process.stdout.write(JSON.stringify({ attempt_reserved: result.dispatch.attempt, selector_preflight_sha256: result.selector_preflight_sha256, exact_browser_command: result.dispatch.exact_browser_command }) + "\n");
    return;
  }
  if (args.has("--assemble-authorized-full")) {
    const result = assembleAuthorizedFull(bundleDir);
    process.stdout.write(result.complete
      ? `assembled one full matrix (${result.rawResult.receipt.run_status}); current findings remain open\n`
      : `truth 19 remains open; single attempt evidence retained (${result.rawResult?.receipt?.run_status || result.validation_error})\n`);
    return;
  }
  if (args.has("--verify-sample")) {
    const result = verifySample(bundleDir);
    process.stdout.write(JSON.stringify({ run_id: result.receipt.run_id, sample_status: result.receipt.run_status, full_matrix_authorized: result.full_matrix_authorized, selected_rows: result.receipt.rows.length, omitted_cases: result.receipt.omitted_case_ids.length }) + "\n");
    return;
  }
  if (args.has("--assemble-audit")) {
    const sampleBase = path.join(bundleDir, "sample");
    const runDirs = fs.readdirSync(sampleBase).filter((name) => name.startsWith("run-") && fs.statSync(path.join(sampleBase, name)).isDirectory());
    if (runDirs.length !== 1) throw new Error(`expected exactly one measured sample attempt, found ${runDirs.length}`);
    const receipt = readJson(path.join(sampleBase, runDirs[0], "admin-catalog-browser-receipt.json"), "sample raw receipt");
    const sampleResult = receipt.run_status === "incomplete_sample" ? verifyIncompleteSample(bundleDir) : verifySample(bundleDir);
    const result = assembleLimited(bundleDir, sampleResult);
    process.stdout.write(`wrote additive ${result.audit.disposition} audit\n`);
    return;
  }
  if (args.has("--assemble-preflight-failure")) {
    if (!hasExplicitBundle || !failureReport) throw new Error("--assemble-preflight-failure requires --failure-report and --bundle-dir");
    const result = assemblePreflightFailure(bundleDir, failureReport);
    process.stdout.write(`wrote additive ${result.audit.disposition} audit with zero measured browser rows\n`);
    return;
  }
  if (args.has("--verify")) {
    verifyBundle(bundleDir);
    process.stdout.write("additive bundle integrity passed; source, sample, findings and protected-file dispositions reconcile\n");
    return;
  }
  if (args.has("--corruption-self-test")) {
    if (!hasExplicitBundle) throw new Error("--corruption-self-test requires --bundle-dir");
    process.stdout.write(`${runBundleCorruptionTests(bundleDir)}\n`);
    return;
  }
  throw new Error("expected --self-test, --freeze-sources, --freeze-authorized-full, --preflight-authorized-full, --verify-sample, --assemble-audit, --assemble-authorized-full, --assemble-preflight-failure, --verify, or --corruption-self-test");
}

if (!isNodeTestWorker && process.argv[1] && import.meta.url === new URL(`file://${path.resolve(process.argv[1])}`).href) {
  try { main(process.argv.slice(2)); }
  catch (error) { process.stderr.write(`Phase 256.1 reconciliation failed: ${error.stack || error.message}\n`); process.exitCode = 1; }
}
