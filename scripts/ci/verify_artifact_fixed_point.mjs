#!/usr/bin/env node
//
// SL-G (quick task 260917-l7v): no generated artifact may derive a field from
// an artifact that, in turn, checksums it.
//
// THE DEFECT THIS ENCODES. `232-UAT.md` used to derive its `started:` and
// `updated:` front-matter fields from `232-VERIFICATION.md`'s `verified:`
// field, while `232-VERIFICATION.md`'s `covered_digest` covers
// `232-UAT.md`. That is a derivation CYCLE: every verifier run bumps
// `verified:`, which rewrites the UAT, which re-stales the digest, which
// requires another verifier run -- forever. The only fixed point reachable
// under that shape was a hand-written digest, and it cost real time during
// the phase-232 close. The cycle is broken at its source as part of this
// same task: scripts/ci/verify_executable_uat_contract.mjs's
// `renderAutomatedUat()` now sources `started:`/`updated:` from the phase's
// own SUMMARY `completed:` dates instead of VERIFICATION's `verified:` --
// those dates are written once when a plan finishes and do not change on a
// later verification re-run, so regenerating the UAT artifact is a fixed
// point. This file is the guard that proves it, and that catches the shape
// again if it ever comes back.
//
// THREE CHECKS, in increasing strength:
//
// CHECK 1 -- CYCLE DETECTION (--require-acyclic). Builds a directed graph
// over phase artifacts with two kinds of edge: a DERIVES edge (artifact A's
// front matter takes a value from artifact B, declared by a machine-readable
// `derived_from: <path>[#field]` key) and a COVERS edge (B's `covered_files`
// lists A, alongside a `covered_digest`). Fails on any cycle, printing the
// full edge list that closes it -- naming the specific edges is what makes a
// cycle fixable rather than merely reported. No live artifact declares
// `derived_from:` today (the fix above removed the only derivation this
// task found); the fixtures below reproduce the exact pre-fix 232 shape as a
// negative control.
//
// CHECK 2 -- FIXED POINT (--require-fixed-point). The weaker but
// always-available property: regenerate each known generated artifact into a
// scratch file and require its bytes to be identical to the committed file.
// Any diff is a FAIL naming the first changed line. Normalizes nothing -- a
// normalization step here would hide exactly the timestamp churn this exists
// to catch. Only artifacts this file KNOWS how to regenerate are checked
// (today: `*-UAT.md` files carrying `source: executable-summary-coverage`,
// regenerated via verify_executable_uat_contract.mjs's `renderAutomatedUat`)
// -- this is a deliberately narrow, documented registry, not a claim of
// covering every renderer in this repository.
//
// CHECK 3 -- DIGEST TRUTH (--require-digest-match). Recomputes each
// `covered_digest` from its declared `covered_files` set (sorted path order,
// `sha256` over `path \0 bytes \0` per file, prefixed `v1:sha256:`) and
// requires equality with the committed value. This is what makes a
// hand-written digest fail, closing the escape hatch that was used to break
// the cycle by hand before this task. A committed `covered_digest` goes
// stale the moment ANY of its covered files changes after this guard is
// wired in -- that is the check doing its job, not a bug; the remediation is
// to recompute and commit the new value alongside the change that touched a
// covered file.
//
// SCOPE. Default (no --phase) resolves the phase from .planning/STATE.md's
// `current_phase:`, matching this repo's other current-phase-scoped tools --
// NOT every phase in the repository. Recomputing every historical phase's
// covered_digest is out of scope for this task and would touch dozens of
// unrelated, already-closed phase directories; this guard only re-verifies
// the phase actively being worked on.
//
// ANTI-VACUITY. Cycle and digest checks fail when they inspect zero items.
// Fixed-point fails on zero generated artifacts unless every tracked plan in
// the active phase explicitly declares `generated_uat_artifacts: none`; only
// then is that check reported as NOT_APPLICABLE, never as a zero-item pass.
// The PASS line names the fixed-point disposition and counts for all checks.

import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { spawnSync } from "node:child_process";
import test from "node:test";
import { isMainModule } from "./main_module.mjs";
import { renderAutomatedUat } from "./verify_executable_uat_contract.mjs";

const fail = (message) => { throw new Error(`artifact fixed point: FAIL: ${message}`); };

// -- frontmatter parsing (self-contained; mirrors the convention already
// established in verify_executable_uat_contract.mjs) --------------------------

function frontmatter(source, file) {
  const match = source.match(/^---\n([\s\S]*?)\n---(?:\n|$)/);
  if (!match) fail(`${file}: missing YAML frontmatter`);
  return match[1];
}

function scalar(metadata, key) {
  const match = metadata.match(new RegExp(`^${key}:\\s*["']?([^\\n"']+)["']?\\s*$`, "m"));
  return match?.[1]?.trim();
}

function listField(metadata, key) {
  const lines = metadata.split("\n");
  const start = lines.findIndex((line) => line === `${key}:`);
  if (start === -1) return [];
  const items = [];
  for (const line of lines.slice(start + 1)) {
    const match = line.match(/^\s+-\s*["']?([^"'\n]+)["']?\s*$/);
    if (!match) break;
    items.push(match[1].trim());
  }
  return items;
}

// -- pure graph construction and cycle detection -------------------------------

export function scanArtifact(relativePath, source) {
  const metadata = frontmatter(source, relativePath);
  return {
    relativePath,
    derivedFrom: scalar(metadata, "derived_from"),
    coveredFiles: listField(metadata, "covered_files"),
    coveredDigest: scalar(metadata, "covered_digest")
  };
}

export function buildEdges(artifacts) {
  const edges = [];
  for (const artifact of artifacts) {
    if (artifact.derivedFrom) {
      const [target] = artifact.derivedFrom.split("#");
      edges.push({ from: artifact.relativePath, to: target.trim(), kind: "DERIVES", label: artifact.derivedFrom });
    }
    for (const covered of artifact.coveredFiles) {
      edges.push({ from: artifact.relativePath, to: covered, kind: "COVERS" });
    }
  }
  return edges;
}

// Colour-marking DFS over the directed edge list; returns the edge sequence
// closing the first cycle found, or null. A self-loop (an artifact whose own
// covered_files or derived_from names itself) is a length-1 cycle and is
// caught by the same mechanism.
export function findCycle(edges) {
  const adjacency = new Map();
  const nodes = new Set();
  for (const edge of edges) {
    if (!adjacency.has(edge.from)) adjacency.set(edge.from, []);
    adjacency.get(edge.from).push(edge);
    nodes.add(edge.from);
    nodes.add(edge.to);
  }

  const state = new Map(); // undefined = unvisited, 1 = visiting, 2 = done
  const pathStack = [];

  function dfs(node) {
    state.set(node, 1);
    for (const edge of adjacency.get(node) || []) {
      pathStack.push(edge);
      const nextState = state.get(edge.to);
      if (nextState === 1) {
        const cycleStart = pathStack.findIndex((candidate) => candidate.from === edge.to);
        return pathStack.slice(cycleStart === -1 ? 0 : cycleStart);
      }
      if (nextState !== 2) {
        const found = dfs(edge.to);
        if (found) return found;
      }
      pathStack.pop();
    }
    state.set(node, 2);
    return null;
  }

  for (const node of nodes) {
    if (state.get(node) === undefined) {
      const found = dfs(node);
      if (found) return found;
    }
  }
  return null;
}

export function assertAcyclic(edges) {
  if (!Array.isArray(edges) || edges.length === 0) {
    fail("zero artifact pairs discovered -- refusing to report a pass over zero inspected edges");
  }
  const cycle = findCycle(edges);
  if (cycle) {
    const named = cycle.map((edge) => `${edge.from} --${edge.kind}--> ${edge.to}`).join("; ");
    fail(`derivation cycle detected: ${named}`);
  }
  return edges.length;
}

// -- CHECK 2: fixed point --------------------------------------------------------

function firstDiffLine(committed, regenerated) {
  const committedLines = committed.split("\n");
  const regeneratedLines = regenerated.split("\n");
  const max = Math.max(committedLines.length, regeneratedLines.length);
  for (let index = 0; index < max; index += 1) {
    if (committedLines[index] !== regeneratedLines[index]) {
      return { line: index + 1, before: committedLines[index] ?? "<missing>", after: regeneratedLines[index] ?? "<missing>" };
    }
  }
  return null;
}

export function assertFixedPoint(pairs) {
  if (!Array.isArray(pairs) || pairs.length === 0) {
    fail("zero generated artifacts discovered -- refusing to report a pass over zero regenerations");
  }
  for (const pair of pairs) {
    if (pair.committedContent !== pair.regeneratedContent) {
      const diff = firstDiffLine(pair.committedContent, pair.regeneratedContent);
      fail(
        `${pair.relativePath}: regeneration is not a byte-level no-op -- first changed field at line ${diff.line}: ` +
        `"${diff.before}" -> "${diff.after}"`
      );
    }
  }
  return pairs.length;
}

// -- CHECK 3: digest truth -------------------------------------------------------

// `covered_digest` is GSD-owned evidence. Recompute according to the version
// stored in each report, matching verification.cjs: v1 retains raw declared
// bytes, v2 excludes shared planning documents, v3 also excludes verification
// reports and unions live phase plans/summaries, and v4 normalizes CRLF pairs.
const SUPPORTED_FINGERPRINT_VERSIONS = new Set([1, 2, 3, 4]);

function fingerprintVersion(digest) {
  const match = /^v(\d+):sha256:[a-f0-9]{64}$/.exec(digest || "");
  const version = match ? Number(match[1]) : null;
  if (!SUPPORTED_FINGERPRINT_VERSIONS.has(version)) fail(`unsupported covered_digest version: ${digest || "<missing>"}`);
  return version;
}

function isVerificationReportPath(relativePath) {
  const basename = path.posix.basename(relativePath);
  return basename === "VERIFICATION.md" || basename.endsWith("-VERIFICATION.md");
}

function canonicalizeCoveredFiles(files, version = 1) {
  const normalized = files.map((file) => path.posix.normalize(String(file).replace(/\\/g, "/")));
  const filtered = version >= 3 ? normalized.filter((file) => !isVerificationReportPath(file)) : normalized;
  return Array.from(new Set(filtered)).sort();
}

// A covered_files entry is recorded relative to the repo at mint time. A later
// milestone close moves .planning/phases/NNN-*/ under
// .planning/milestones/<version>-phases/, so resolve the recorded path first
// and fall back to the archive rather than failing on a correct move.
function resolveCoveredPath(repo, rel) {
  const direct = path.resolve(repo, rel);
  if (fs.existsSync(direct)) return direct;
  const prefix = ".planning/phases/";
  if (!rel.startsWith(prefix)) return null;
  const remainder = rel.slice(prefix.length);
  const milestonesRoot = path.join(repo, ".planning", "milestones");
  for (const archive of archivePhaseRoots(repo)) {
    const candidate = path.join(milestonesRoot, archive, remainder);
    if (fs.existsSync(candidate)) return candidate;
  }
  return null;
}

function resolveContainedPath(repo, absolutePath, label) {
  let realRoot, realPath;
  try {
    realRoot = fs.realpathSync(repo);
    realPath = fs.realpathSync(absolutePath);
  } catch {
    fail(`${label} is unreadable`);
  }
  const relative = path.relative(realRoot, realPath);
  if (relative === ".." || relative.startsWith(`..${path.sep}`) || path.isAbsolute(relative)) {
    fail(`${label} escapes the repository root`);
  }
  return realPath;
}

function digestOver(coveredFiles, readBlob, version = 1) {
  if (!Array.isArray(coveredFiles) || coveredFiles.length === 0) {
    fail("covered_files is empty -- refusing to compute a digest over zero files");
  }
  const uniqueSorted = canonicalizeCoveredFiles(coveredFiles, version);
  if (uniqueSorted.length === 0) {
    fail("covered_files canonicalized to zero entries -- refusing to compute a digest over zero files");
  }
  const parts = [];
  for (const rel of uniqueSorted) {
    if (rel === "" || rel === ".." || rel.startsWith("../") || path.isAbsolute(rel)) {
      fail(`covered file escapes the repository root: ${rel}`);
    }
    const fileHash = crypto.createHash("sha256").update(readBlob(rel)).digest("hex");
    // The recorded `rel` string -- never the resolved location -- feeds the
    // digest, so archiving a phase directory does not perturb a fingerprint
    // minted before the move.
    parts.push(`${rel}\n${fileHash}\n`);
  }
  const aggregate = crypto
    .createHash("sha256")
    .update(`v${version}\n${parts.join("")}`, "utf-8")
    .digest("hex");
  return `v${version}:sha256:${aggregate}`;
}

function isRootPlanFile(name) {
  if (/-OUTLINE\.md$/i.test(name) || /\.pre-bounce\.md$/i.test(name) || /-PLAN-REVIEW\.md$/i.test(name)) return false;
  if (name.endsWith("-PLAN.md") || name === "PLAN.md") return true;
  if (name.endsWith("-SUMMARY.md") || name === "SUMMARY.md") return false;
  return /(^|-)PLAN(-\d+.*)?\.md$/i.test(name);
}

function phaseArtifactPaths(repo, phaseDir) {
  if (!phaseDir) fail("v3+ covered_digest requires the phase directory for its live-plan union");
  const absolutePhase = path.resolve(phaseDir);
  const safePhase = resolveContainedPath(repo, absolutePhase, "phase directory");
  if (!fs.statSync(safePhase).isDirectory()) fail("phase directory is not a directory");
  const relativePhase = path.relative(path.resolve(repo), absolutePhase).split(path.sep).join("/");
  if (!relativePhase || relativePhase === ".." || relativePhase.startsWith("../") || path.isAbsolute(relativePhase)) {
    fail("phase directory escapes the repository root");
  }
  let rootNames;
  try { rootNames = fs.readdirSync(safePhase); }
  catch { fail(`phase directory is unreadable: ${relativePhase}`); }
  const names = [
    ...rootNames.filter(isRootPlanFile),
    ...rootNames.filter((name) => name.endsWith("-SUMMARY.md") || name === "SUMMARY.md")
  ];
  const plansDir = path.join(safePhase, "plans");
  if (fs.existsSync(plansDir)) {
    let nestedNames;
    try { nestedNames = fs.readdirSync(plansDir); }
    catch { fail(`nested plans directory is unreadable: ${relativePhase}/plans`); }
    names.push(
      ...nestedNames.filter((name) => !/-OUTLINE\.md$/i.test(name) && !/\.pre-bounce\.md$/i.test(name) && (/^PLAN-\d+.*\.md$/i.test(name) || /-PLAN-\d+.*\.md$/i.test(name))).map((name) => `plans/${name}`),
      ...nestedNames.filter((name) => /^SUMMARY-\d+.*\.md$/i.test(name) || /-SUMMARY-\d+.*\.md$/i.test(name)).map((name) => `plans/${name}`)
    );
  }
  return names.filter((name) => !isVerificationReportPath(name)).map((name) =>
    path.posix.join(relativePhase, name.split(path.sep).join("/"))
  );
}

function sharedPlanningRoots(repo, phaseDir) {
  const roots = [".planning"];
  if (!phaseDir) return roots;
  const phasesDir = path.dirname(path.resolve(phaseDir));
  const planningDir = path.dirname(phasesDir);
  const relative = path.relative(path.resolve(repo), planningDir).split(path.sep).join("/");
  if (path.basename(phasesDir) === "phases" && relative.startsWith(".planning/") && !relative.includes("/../") && !roots.includes(relative)) roots.push(relative);
  return roots;
}

function isSharedPlanningDocument(relativePath, roots) {
  return roots.includes(path.posix.dirname(relativePath));
}

function hashBytes(bytes, version) {
  const digest = crypto.createHash("sha256");
  if (version < 4) return digest.update(bytes).digest("hex");
  let start = 0;
  for (let crlf = bytes.indexOf("\r\n"); crlf !== -1; crlf = bytes.indexOf("\r\n", start)) {
    digest.update(bytes.subarray(start, crlf));
    start = crlf + 1;
  }
  digest.update(bytes.subarray(start));
  return digest.digest("hex");
}

function computeVersionedDigest(repo, coveredFiles, version, phaseDir) {
  if (!Array.isArray(coveredFiles) || coveredFiles.length === 0) fail("covered_files is empty -- refusing to compute a digest over zero files");
  let files = canonicalizeCoveredFiles(coveredFiles, version);
  if (version >= 3) files = canonicalizeCoveredFiles([...files, ...phaseArtifactPaths(repo, phaseDir)], version);
  if (files.length === 0) fail("covered_files canonicalized to zero entries -- refusing to compute a digest over zero files");
  const roots = version >= 2 ? sharedPlanningRoots(repo, phaseDir) : [];
  const parts = [];
  for (const relativePath of files) {
    if (relativePath === "" || relativePath === ".." || relativePath.startsWith("../") || path.isAbsolute(relativePath)) {
      fail(`covered file escapes the repository root: ${relativePath}`);
    }
    const unresolved = resolveCoveredPath(repo, relativePath);
    if (!unresolved) fail(`covered file missing on disk: ${relativePath}`);
    const absolute = resolveContainedPath(repo, unresolved, `covered file ${relativePath}`);
    let stat;
    try { stat = fs.statSync(absolute); }
    catch { fail(`covered file is unreadable: ${relativePath}`); }
    if (!stat.isFile()) fail(`covered path is not a regular file: ${relativePath}`);
    if (isSharedPlanningDocument(relativePath, roots)) continue;
    const fileHash = hashBytes(fs.readFileSync(absolute), version);
    parts.push(`${relativePath}\n${fileHash}\n`);
  }
  if (version >= 2 && parts.length === 0) fail("covered_files contains no non-shared evidence to fingerprint");
  const aggregate = crypto.createHash("sha256").update(`v${version}\n${parts.join("")}`, "utf-8").digest("hex");
  return `v${version}:sha256:${aggregate}`;
}

export function computeDigest(repo, coveredFiles, version = 1, phaseDir = null) {
  if (!SUPPORTED_FINGERPRINT_VERSIONS.has(version)) fail(`unsupported covered_digest version: ${version}`);
  if (version === 1) {
    return digestOver(coveredFiles, (rel) => {
      const unresolved = resolveCoveredPath(repo, rel);
      if (!unresolved) fail(`covered file missing on disk: ${rel}`);
      return fs.readFileSync(resolveContainedPath(repo, unresolved, `covered file ${rel}`));
    }, version);
  }
  return computeVersionedDigest(repo, coveredFiles, version, phaseDir);
}

// Same digest, but every recorded path is read as a git blob at `commit`: the
// tree the fingerprint was minted against. Archived fingerprints are frozen by
// design, so they are checked here and never against live files.
export function computeDigestAtCommit(repo, commit, coveredFiles) {
  const show = (spec) => spawnSync("git", ["-C", repo, "--no-optional-locks", "show", spec], { shell: false, timeout: 20000, maxBuffer: 50_000_000 });
  return digestOver(coveredFiles, (rel) => {
    let result = show(`${commit}:${rel}`);
    // A milestone close can already have moved the phase directory by the time a
    // fingerprint is re-stamped; the recorded string stays, the blob is read from
    // the archive that existed at that commit.
    if ((result.error || result.status !== 0) && rel.startsWith(".planning/phases/")) {
      const remainder = rel.slice(".planning/phases/".length);
      const archives = git(repo, ["ls-tree", "--name-only", commit, ".planning/milestones/"]).split("\n").filter((n) => /-phases$/.test(n));
      for (const archive of archives) {
        result = show(`${commit}:${archive}/${remainder}`);
        if (!result.error && result.status === 0) break;
      }
    }
    if (result.error || result.status !== 0) fail(`covered file missing at commit ${commit}: ${rel}`);
    return result.stdout;
  });
}

export function assertDigestMatch(repo, verificationArtifacts) {
  if (!Array.isArray(verificationArtifacts) || verificationArtifacts.length === 0) {
    fail("zero covered_digest artifacts discovered -- refusing to report a pass over zero inspected digests");
  }
  for (const artifact of verificationArtifacts) {
    const version = fingerprintVersion(artifact.coveredDigest);
    const fresh = computeDigest(repo, artifact.coveredFiles, version, artifact.phaseDir);
    if (fresh !== artifact.coveredDigest) {
      fail(
        `${artifact.relativePath}: covered_digest mismatch over ${artifact.coveredFiles.length} covered files -- ` +
        `committed "${artifact.coveredDigest}", recomputed "${fresh}"`
      );
    }
  }
  return verificationArtifacts.length;
}

// -- repo-level enumeration, scoped to the current phase -----------------------

function git(repo, args) {
  const result = spawnSync("git", ["-C", repo, "--no-optional-locks", ...args], { encoding: "utf8", shell: false, timeout: 20000, maxBuffer: 5_000_000 });
  if (result.error || result.status !== 0) fail(`git ${args[0]} failed: ${(result.stderr || result.error?.message || "unknown error").trim().slice(0, 400)}`);
  return result.stdout;
}

function readStateCurrentPhase(repo) {
  const source = fs.readFileSync(path.join(repo, ".planning", "STATE.md"), "utf8");
  const metadata = frontmatter(source, ".planning/STATE.md");
  const phase = scalar(metadata, "current_phase");
  if (!phase) fail(".planning/STATE.md: current_phase is missing");
  return phase;
}

function matchPhaseDir(root, phase) {
  let entries;
  try {
    entries = fs.readdirSync(root, { withFileTypes: true }).filter((entry) => entry.isDirectory());
  } catch {
    return null;
  }
  return entries.find((entry) => entry.name === phase || entry.name.startsWith(`${phase}-`)) || null;
}

function archivePhaseRoots(repo) {
  try {
    return fs.readdirSync(path.join(repo, ".planning", "milestones"), { withFileTypes: true })
      .filter((entry) => entry.isDirectory() && entry.name.endsWith("-phases"))
      .map((entry) => entry.name)
      .sort();
  } catch {
    return [];
  }
}

// A milestone close archives .planning/phases/NNN-*/ into
// .planning/milestones/<version>-phases/NNN-*/ while STATE.md's current_phase
// still names the last phase of the milestone that just shipped. Resolving the
// active tree only would fail on that routine, correct operation, so fall back
// to the archive -- the same archive-aware fallback the phase-230 evidence-path
// sweep established for this class of regression.
function resolveActivePhaseDir(repo, phase) {
  const activeRoot = path.join(repo, ".planning", "phases");
  const active = matchPhaseDir(activeRoot, phase);
  if (active) {
    return { name: active.name, prefix: `.planning/phases/${active.name}`, absolute: path.join(activeRoot, active.name) };
  }
  const milestonesRoot = path.join(repo, ".planning", "milestones");
  for (const archive of archivePhaseRoots(repo)) {
    const archived = matchPhaseDir(path.join(milestonesRoot, archive), phase);
    if (archived) {
      return {
        name: archived.name,
        prefix: `.planning/milestones/${archive}/${archived.name}`,
        absolute: path.join(milestonesRoot, archive, archived.name)
      };
    }
  }
  fail(`phase ${phase}: no phase directory found under ${activeRoot} or any .planning/milestones/*-phases/`);
}

function liveArtifactFiles(repo, phase) {
  const { prefix } = resolveActivePhaseDir(repo, phase);
  const tracked = git(repo, ["ls-files", `${prefix}/*`]).split("\n").filter(Boolean);
  return tracked.filter((file) => /-VERIFICATION\.md$|-UAT\.md$/.test(file)).sort();
}

function loadArtifacts(repo, files) {
  return files.map((relativePath) => scanArtifact(relativePath, fs.readFileSync(path.join(repo, relativePath), "utf8")));
}

export function liveEdges(repo, phase) {
  return buildEdges(loadArtifacts(repo, liveArtifactFiles(repo, phase)));
}

export function liveVerificationArtifacts(repo, phase) {
  const files = liveArtifactFiles(repo, phase).filter((file) => /-VERIFICATION\.md$/.test(file));
  const phaseDir = resolveActivePhaseDir(repo, phase).absolute;
  return loadArtifacts(repo, files)
    .filter((artifact) => artifact.coveredDigest && artifact.coveredFiles.length > 0)
    .map((artifact) => ({ ...artifact, phaseDir }));
}

// The narrow, documented generator registry (see header CHECK 2): only
// `*-UAT.md` files carrying the executable-summary-coverage marker are known
// generated artifacts today.
export function liveGeneratedUatPairs(repo, phase) {
  const { absolute: phaseDir } = resolveActivePhaseDir(repo, phase);
  const uatFiles = liveArtifactFiles(repo, phase).filter((file) => /-UAT\.md$/.test(file));
  const generated = uatFiles.filter((relativePath) =>
    /^source:\s*executable-summary-coverage\s*$/m.test(fs.readFileSync(path.join(repo, relativePath), "utf8"))
  );
  if (generated.length === 0) return [];
  const scratch = fs.mkdtempSync(path.join(fs.realpathSync(os.tmpdir()), "gsd-artifact-fixed-point-"));
  try {
    return generated.map((relativePath) => {
      const committedContent = fs.readFileSync(path.join(repo, relativePath), "utf8");
      const regeneratedContent = renderAutomatedUat(phaseDir);
      const scratchFile = path.join(scratch, path.basename(relativePath));
      fs.writeFileSync(scratchFile, regeneratedContent);
      return { relativePath, committedContent, regeneratedContent: fs.readFileSync(scratchFile, "utf8") };
    });
  } finally {
    fs.rmSync(scratch, { recursive: true, force: true });
  }
}

// Fixed-point validation remains anti-vacuous. A phase with no generated UAT
// may opt out only when every tracked plan says so explicitly; if a generator
// artifact appears under that declaration, treat it as plan drift.
export function fixedPointApplicability(pairCount, planDeclarations) {
  if (!Number.isInteger(pairCount) || pairCount < 0) fail("generated artifact count must be a non-negative integer");
  if (!Array.isArray(planDeclarations)) fail("active phase plan declarations must be an array");
  for (const declaration of planDeclarations) {
    if (declaration !== null && declaration !== undefined && !["none", "required"].includes(declaration)) {
      fail(`unknown generated_uat_artifacts declaration: ${declaration}`);
    }
  }
  if (pairCount > 0 && planDeclarations.includes("none")) {
    fail("generated UAT artifacts exist while an active plan declares generated_uat_artifacts: none");
  }
  if (pairCount === 0 && planDeclarations.length > 0 && planDeclarations.every((value) => value === "none")) {
    return {
      status: "not_applicable",
      reason: "every tracked active phase plan declares generated_uat_artifacts: none"
    };
  }
  return { status: "required", reason: null };
}

function liveGeneratedUatPlanDeclarations(repo, phase) {
  const { prefix } = resolveActivePhaseDir(repo, phase);
  const plans = git(repo, ["ls-files", `${prefix}/*`]).split("\n").filter((file) => /-PLAN\.md$/.test(file)).sort();
  return plans.map((file) => {
    const source = fs.readFileSync(path.join(repo, file), "utf8");
    return scalar(frontmatter(source, file), "generated_uat_artifacts") ?? null;
  });
}

// -- fixtures ------------------------------------------------------------------

function withScratch(fn) {
  const dir = fs.mkdtempSync(path.join(fs.realpathSync(os.tmpdir()), "gsd-artifact-fixed-point-fixture-"));
  try {
    return fn(dir);
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

const SCENARIOS = [
  [
    "a fixture pair where A's front matter derives from B, and B's covered_digest covers A, fails -- naming both artifacts and the two edges that close the cycle (the exact pre-fix 232-UAT.md / 232-VERIFICATION.md shape)",
    () => {
      const artifacts = [
        scanArtifact("fixtures/A-UAT.md", '---\nstatus: complete\nderived_from: "fixtures/B-VERIFICATION.md#verified"\n---\n'),
        scanArtifact("fixtures/B-VERIFICATION.md", '---\ncovered_files:\n  - "fixtures/A-UAT.md"\ncovered_digest: "v1:sha256:deadbeef"\n---\n')
      ];
      assert.throws(
        () => assertAcyclic(buildEdges(artifacts)),
        /fixtures\/A-UAT\.md --DERIVES--> fixtures\/B-VERIFICATION\.md.*fixtures\/B-VERIFICATION\.md --COVERS--> fixtures\/A-UAT\.md/s
      );
    }
  ],
  [
    "a fixture pair at a non-fixed point (regenerating A changes A's bytes) fails, naming the changed field",
    () => {
      const pairs = [{
        relativePath: "fixtures/A-UAT.md",
        committedContent: "---\nupdated: 2026-01-01\nfoo: bar\n---\n",
        regeneratedContent: "---\nupdated: 2026-01-02\nfoo: bar\n---\n"
      }];
      assert.throws(
        () => assertFixedPoint(pairs),
        /fixtures\/A-UAT\.md.*not a byte-level no-op.*updated: 2026-01-01.*updated: 2026-01-02/s
      );
    }
  ],
  [
    "a fixture whose covered_digest does not match a freshly computed digest of its covered set fails",
    () => {
      withScratch((dir) => {
        fs.writeFileSync(path.join(dir, "covered.txt"), "hello\n");
        const artifact = {
          relativePath: "fixtures/V.md",
          coveredFiles: ["covered.txt"],
          coveredDigest: "v1:sha256:0000000000000000000000000000000000000000000000000000000000000000"
        };
        assert.throws(() => assertDigestMatch(dir, [artifact]), /fixtures\/V\.md.*covered_digest mismatch/s);
      });
    }
  ],
  [
    "a run inspecting zero artifact pairs fails rather than reporting a pass (acyclic)",
    () => {
      assert.throws(() => assertAcyclic([]), /zero artifact pairs discovered/);
    }
  ],
  [
    "a run regenerating zero generated artifacts fails rather than reporting a pass (fixed-point)",
    () => {
      assert.throws(() => assertFixedPoint([]), /zero generated artifacts discovered/);
    }
  ],
  [
    "a phase with no generated UAT is not applicable only when every tracked plan declares none",
    () => {
      assert.deepEqual(fixedPointApplicability(0, ["none"]), {
        status: "not_applicable",
        reason: "every tracked active phase plan declares generated_uat_artifacts: none"
      });
      assert.deepEqual(fixedPointApplicability(0, ["none", "none"]), {
        status: "not_applicable",
        reason: "every tracked active phase plan declares generated_uat_artifacts: none"
      });
      assert.equal(fixedPointApplicability(0, []).status, "required");
      assert.equal(fixedPointApplicability(0, [null]).status, "required");
      assert.throws(() => assertFixedPoint([]), /zero generated artifacts discovered/);
    }
  ],
  [
    "a generated UAT contradicting a plan declaration of none fails closed",
    () => {
      assert.throws(
        () => fixedPointApplicability(1, ["none"]),
        /generated UAT artifacts exist while an active plan declares generated_uat_artifacts: none/
      );
      assert.equal(fixedPointApplicability(1, ["required"]).status, "required");
      assert.throws(() => fixedPointApplicability(0, ["unknown"]), /unknown generated_uat_artifacts declaration/);
    }
  ],
  [
    "a run inspecting zero covered_digest artifacts fails rather than reporting a pass (digest-match)",
    () => {
      assert.throws(() => assertDigestMatch(process.cwd(), []), /zero covered_digest artifacts discovered/);
    }
  ],
  [
    "a pair where A's derived fields come only from sources OUTSIDE B's covered set passes",
    () => {
      const artifacts = [
        scanArtifact("fixtures/A.md", '---\nderived_from: "fixtures/C.md#value"\n---\n'),
        scanArtifact("fixtures/B.md", '---\ncovered_files:\n  - "fixtures/A.md"\ncovered_digest: "v1:sha256:xyz"\n---\n'),
        scanArtifact("fixtures/C.md", '---\nvalue: 1\n---\n')
      ];
      assert.doesNotThrow(() => assertAcyclic(buildEdges(artifacts)));
    }
  ],
  [
    "a pair at a fixed point -- regenerating A is a byte-level no-op -- passes",
    () => {
      const content = "---\nstarted: 2026-01-01\nupdated: 2026-01-02\n---\n";
      assert.doesNotThrow(() => assertFixedPoint([{ relativePath: "fixtures/A.md", committedContent: content, regeneratedContent: content }]));
    }
  ],
  [
    "computeDigest reproduces GSD's covered-input fingerprint exactly (golden vector)",
    () => {
      // NOT `computeDigest(...) === computeDigest(...)`: that is a self-referential
      // oracle -- it holds for ANY deterministic formula, including the wrong one
      // this file originally shipped. The constant below was cross-checked against
      // the GSD runtime's own computeCoveredDigest (gsd-core/bin/lib/verification.cjs)
      // for the single file "covered.txt" containing "hello\n". If a future edit to
      // computeDigest changes the formula, this fails -- which is the point: GSD
      // reads the same `covered_digest` field under the same v1 tag, and a second
      // definition of v1 makes every fingerprinted phase permanently stale.
      withScratch((dir) => {
        fs.writeFileSync(path.join(dir, "covered.txt"), "hello\n");
        assert.strictEqual(
          computeDigest(dir, ["covered.txt"]),
          "v1:sha256:7611c9ba460e3089f57dd59c63321e6c5065b0d6bf5ac037dda0224bcbed6256"
        );
      });
    }
  ],
  [
    "stored v2, v3, and v4 fingerprints match their versioned GSD input rules",
    () => {
      withScratch((dir) => {
        const phaseRel = path.posix.join(".planning", "phases", "299-digest-fixture");
        const phaseDir = path.join(dir, phaseRel);
        fs.mkdirSync(phaseDir, { recursive: true });
        fs.mkdirSync(path.join(dir, ".planning"), { recursive: true });
        fs.writeFileSync(path.join(dir, ".planning/REQUIREMENTS.md"), "shared\r\nplanning\r\n");
        fs.writeFileSync(path.join(dir, "README.md"), Buffer.from("alpha\r\nbeta\rgamma\r\n", "utf8"));
        fs.writeFileSync(path.join(phaseDir, "299-01-PLAN.md"), "plan\r\nbody\r\n");
        fs.writeFileSync(path.join(phaseDir, "299-01-SUMMARY.md"), "summary\n");
        fs.writeFileSync(path.join(phaseDir, "299-VERIFICATION.md"), "must be excluded\n");
        const files = [
          ".planning/REQUIREMENTS.md", "README.md", "./README.md",
          `${phaseRel}/299-01-PLAN.md`, `${phaseRel}/299-01-SUMMARY.md`, `${phaseRel}/299-VERIFICATION.md`
        ];
        assert.equal(computeDigest(dir, files, 2, phaseDir), "v2:sha256:6cd52a1e320767a5f756165595ab4a68e38b7ee5cd28ad4f58aa9cee25caa1a6");
        assert.equal(computeDigest(dir, files, 3, phaseDir), "v3:sha256:59ba537fbecd1e225943437a944668acc9a2c9803f160ba5546639eb3f22a335");
        assert.equal(computeDigest(dir, files, 4, phaseDir), "v4:sha256:25228d2c65e903ccdcb2680aaf96f53ba0090a80ad3ebd4e61fc51c88c3665a0");

        const declaredOnlyReadme = ["README.md"];
        const v2BeforePlanChange = computeDigest(dir, declaredOnlyReadme, 2, phaseDir);
        const v3BeforePlanChange = computeDigest(dir, declaredOnlyReadme, 3, phaseDir);
        fs.appendFileSync(path.join(phaseDir, "299-01-PLAN.md"), "changed\n");
        assert.equal(computeDigest(dir, declaredOnlyReadme, 2, phaseDir), v2BeforePlanChange, "v2 does not union phase artifacts");
        assert.notEqual(computeDigest(dir, declaredOnlyReadme, 3, phaseDir), v3BeforePlanChange, "v3 unions the live phase plan");
      });
    }
  ],
  [
    "covered-file and phase-directory symlinks that escape the checkout fail closed",
    () => {
      withScratch((dir) => {
        const repo = path.join(dir, "repo");
        const outside = path.join(dir, "outside");
        fs.mkdirSync(path.join(repo, ".planning", "phases"), { recursive: true });
        fs.mkdirSync(outside, { recursive: true });
        fs.writeFileSync(path.join(outside, "secret.txt"), "outside evidence\n");
        fs.symlinkSync(path.join(outside, "secret.txt"), path.join(repo, "README.md"));
        fs.symlinkSync(outside, path.join(repo, ".planning", "phases", "299-external"), "dir");
        assert.throws(() => computeDigest(repo, ["README.md"]), /covered file README\.md escapes the repository root/);
        assert.throws(() => computeDigest(repo, ["README.md"], 4, path.join(repo, ".planning", "phases", "299-external")), /phase directory escapes the repository root/);
      });
    }
  ],
  [
    "computeDigest canonicalizes like GSD does -- de-duplicated, posix-normalized, sorted",
    () => {
      withScratch((dir) => {
        fs.writeFileSync(path.join(dir, "covered.txt"), "hello\n");
        // Same single distinct file expressed three ways must fold to the same
        // digest as the canonical one-entry list, because GSD folds them too.
        assert.strictEqual(
          computeDigest(dir, ["./covered.txt", "covered.txt", "a/../covered.txt"]),
          "v1:sha256:7611c9ba460e3089f57dd59c63321e6c5065b0d6bf5ac037dda0224bcbed6256"
        );
      });
    }
  ],
  [
    "a covered_digest matching a freshly computed digest over real files on disk passes",
    () => {
      withScratch((dir) => {
        fs.writeFileSync(path.join(dir, "covered.txt"), "hello\n");
        const digest = computeDigest(dir, ["covered.txt"]);
        assert.doesNotThrow(() => assertDigestMatch(dir, [{ relativePath: "fixtures/V.md", coveredFiles: ["covered.txt"], coveredDigest: digest }]));
        assert.throws(
          () => assertDigestMatch(dir, [{ relativePath: "fixtures/V.md", coveredFiles: ["covered.txt"], coveredDigest: `v99:sha256:${"a".repeat(64)}` }]),
          /unsupported covered_digest version/
        );
      });
    }
  ],
  [
    "a covered_digest computed under the SUPERSEDED rolling-hash formula is rejected",
    () => {
      withScratch((dir) => {
        fs.writeFileSync(path.join(dir, "covered.txt"), "hello\n");
        // The formula this file originally shipped: sha256 over `path \0 bytes \0`
        // streamed into one rolling hash, stamped -- fatally -- as the same `v1`.
        const legacy = crypto.createHash("sha256");
        legacy.update(Buffer.from("covered.txt", "utf8"));
        legacy.update(Buffer.from([0]));
        legacy.update(fs.readFileSync(path.join(dir, "covered.txt")));
        legacy.update(Buffer.from([0]));
        const stale = `v1:sha256:${legacy.digest("hex")}`;
        assert.throws(() => assertDigestMatch(dir, [{ relativePath: "fixtures/V.md", coveredFiles: ["covered.txt"], coveredDigest: stale }]));
      });
    }
  ],
  [
    "the archived 232 pair is acyclic, a fixed point, and its covered_digest matches the tree it was minted at",
    () => {
      const repo = path.resolve(process.cwd());
      const phase = "232";
      const edges = liveEdges(repo, phase);
      assert.ok(edges.length > 0, "expected covered_files edges to be discovered for phase 232");
      assert.doesNotThrow(() => assertAcyclic(edges));
      const pairs = liveGeneratedUatPairs(repo, phase);
      assert.ok(pairs.length > 0, "expected at least one generated UAT artifact for phase 232");
      assert.doesNotThrow(() => assertFixedPoint(pairs));
      const verificationArtifacts = liveVerificationArtifacts(repo, phase);
      assert.ok(verificationArtifacts.length > 0, "expected at least one covered_digest artifact for phase 232");
      for (const artifact of verificationArtifacts) {
        // The minting commit is the one that introduced the archived covered_digest string.
        const introduced = git(repo, ["log", "--format=%H", "-S", artifact.coveredDigest, "--", ".planning"]).split("\n").filter(Boolean);
        assert.ok(introduced.length >= 1, "expected the covered_digest to be found in git history (fetch-depth: 0)");
        const mint = introduced[introduced.length - 1];
        assert.equal(computeDigestAtCommit(repo, mint, artifact.coveredFiles), artifact.coveredDigest);
        // negative control: the tree one commit earlier must NOT reproduce the digest
        assert.notEqual(computeDigestAtCommit(repo, `${mint}~1`, artifact.coveredFiles), artifact.coveredDigest);
      }
    }
  ]
];

export function verifyFixtures() {
  for (const [, scenario] of SCENARIOS) scenario();
  return SCENARIOS.length;
}

// -- entrypoint ------------------------------------------------------------------

const BOOLEAN_FLAGS = new Set(["fixtures", "require-acyclic", "require-fixed-point", "require-digest-match"]);
const VALUE_OPTIONS = new Set(["repo", "phase"]);

function options(argv) {
  const flags = new Set(); const values = {};
  for (let index = 0; index < argv.length; index += 1) {
    const token = argv[index]; if (!token.startsWith("--")) fail(`unexpected argument: ${token}`);
    const key = token.slice(2);
    if (BOOLEAN_FLAGS.has(key)) { flags.add(key); continue; }
    if (!VALUE_OPTIONS.has(key)) fail(`unknown option: --${key}`);
    if (index + 1 >= argv.length || argv[index + 1].startsWith("--")) fail(`--${key} requires a value`);
    values[key] = argv[++index];
  }
  return { flags, values };
}

function main() {
  const parsed = options(process.argv.slice(2));
  const requestedStrictFlags = [...BOOLEAN_FLAGS].filter((flag) => flag !== "fixtures" && parsed.flags.has(flag)).sort();

  if (parsed.flags.has("fixtures")) {
    const count = verifyFixtures();
    const suffix = requestedStrictFlags.length
      ? ` (fixtures: ${requestedStrictFlags.join(", ")}; ${count} scenarios)`
      : ` (fixtures: no strict flags requested; ${count} scenarios)`;
    console.log(`artifact fixed point: PASS${suffix}`);
    return;
  }

  // path.resolve, not a bare fallback to process.cwd(): a relative --repo
  // (e.g. the literal "--repo ." this guard is wired with in ci.yml) breaks
  // verify_executable_uat_contract.mjs's archiveAwareVerificationRef, whose
  // archive-vs-active resolution depends on finding a leading "/.planning/"
  // in the phaseDir string it is handed -- a relative phaseDir silently
  // short-circuits that resolution and leaves a stale, unresolved ref in
  // place instead of throwing, which is exactly the kind of silent-pass this
  // guard exists to catch. Always hand renderAutomatedUat an absolute path.
  const repo = path.resolve(parsed.values.repo || process.cwd());
  const phase = parsed.values.phase || readStateCurrentPhase(repo);

  const files = liveArtifactFiles(repo, phase);
  if (files.length === 0) fail(`phase ${phase}: zero artifacts discovered -- refusing to report a pass over zero inspected artifacts`);

  let edgesBuilt = 0, regenerationsCompared = 0, digestsChecked = 0, fixedPointStatus = null;
  if (parsed.flags.has("require-acyclic")) edgesBuilt = assertAcyclic(liveEdges(repo, phase));
  if (parsed.flags.has("require-fixed-point")) {
    const pairs = liveGeneratedUatPairs(repo, phase);
    const applicability = fixedPointApplicability(pairs.length, liveGeneratedUatPlanDeclarations(repo, phase));
    if (applicability.status === "not_applicable") {
      fixedPointStatus = `NOT_APPLICABLE (${applicability.reason})`;
    } else {
      regenerationsCompared = assertFixedPoint(pairs);
      fixedPointStatus = `PASS (${regenerationsCompared} regenerations compared)`;
    }
  }
  if (parsed.flags.has("require-digest-match")) digestsChecked = assertDigestMatch(repo, liveVerificationArtifacts(repo, phase));

  const suffix = requestedStrictFlags.length
    ? ` (verified: ${requestedStrictFlags.join(", ")}; phase ${phase}, artifacts: ${files.length}, edges: ${edgesBuilt}, fixed point: ${fixedPointStatus || "not requested"}, digests checked: ${digestsChecked})`
    : ` (schema-only: no strict flags supplied; phase ${phase}, ${files.length} artifacts)`;
  console.log(`artifact fixed point: PASS${suffix}`);
}

// D-29: isMainModule() throws (never returns a silent false) when there is no
// invoking entrypoint; caught here and treated as "not the entrypoint" so a
// bare import stays side-effect-free (established pattern, 232-01).
let invokedAsEntrypoint = false;
try {
  invokedAsEntrypoint = isMainModule(import.meta.url);
} catch {
  invokedAsEntrypoint = false;
}
if (invokedAsEntrypoint && process.env.NODE_TEST_CONTEXT) {
  for (const [name, scenario] of SCENARIOS) test(name, scenario);
} else if (invokedAsEntrypoint) {
  try {
    main();
  } catch (error) {
    console.error(error.message.startsWith("artifact fixed point:") ? error.message : `artifact fixed point: FAIL: ${error.message}`);
    process.exitCode = 1;
  }
}
