#!/usr/bin/env node
// Local, read-only source reconciliation. The authority is two immutable trees.
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import test from "node:test";
import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { fileURLToPath } from "node:url";
import { isMainModule } from "./main_module.mjs";
import { resolvePhaseEvidencePath } from "./phase_evidence_path.mjs";

export const BASE = "20a3982c2b0fe834773efcd7be803d19981a2b26";
export const CANDIDATE = "fba997d62ebda741350fe0c5cd8f7829bb1bbe4d";
export const HISTORICAL_SHA = "48500df706abda8afbf760c49bf5fb0f18f00625";
export const PACKAGE_ROOTS = ["accrue/", "accrue_admin/", "accrue_portal/"];
const LEDGER_PHASE = "273-candidate-lineage-and-source-reconciliation";
const LEDGER_FILE = "273-SOURCE-INVENTORY.json";
export const LEDGER = `.planning/phases/${LEDGER_PHASE}/${LEDGER_FILE}`;
export const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");
export const digest = (bytes) => createHash("sha256").update(bytes).digest("hex");
const requireValue = (ok, message) => { if (!ok) throw new Error(message); };
export function fullSha(value) {
  requireValue(typeof value === "string" && /^[a-f0-9]{40}$/.test(value), "revision must be a full lowercase SHA");
  return value;
}
export function git(root, args) {
  const r = spawnSync("git", ["-C", root, ...args], { shell: false, timeout: 30_000, maxBuffer: 32_000_000 });
  requireValue(!r.error && r.status === 0, `git ${args[0]} failed: ${r.error?.message || r.stderr?.toString().slice(0, 300)}`);
  return r.stdout;
}
export function owner(p) { return PACKAGE_ROOTS.find((r) => p.startsWith(r))?.slice(0, -1) || "repository"; }
export function tuple(row) { return [row.git_status, row.old_path ?? null, row.path]; }
export function canonical(rows) {
  return [...rows].sort((a, b) => Buffer.compare(Buffer.from(JSON.stringify(tuple(a))), Buffer.from(JSON.stringify(tuple(b)))));
}
export function parseNameStatus(bytes) {
  requireValue(Buffer.isBuffer(bytes), "Git output must be bytes");
  if (!bytes.length) return [];
  requireValue(bytes.at(-1) === 0, "truncated NUL record");
  let text;
  try { text = new TextDecoder("utf-8", { fatal: true }).decode(bytes); }
  catch { throw new Error("unsupported Git path: invalid UTF-8 bytes; evidence rejected"); }
  const fields = text.split("\0"); fields.pop();
  const rows = [];
  for (let i = 0; i < fields.length;) {
    const status = fields[i++];
    requireValue(/^(?:[ADMTUXB]|[RC](?:100|0\d{2}))$/.test(status), `invalid Git status: ${status}`);
    const renamed = /^[RC]/.test(status);
    requireValue(i + (renamed ? 2 : 1) <= fields.length, "truncated NUL record");
    const old = renamed ? fields[i++] : undefined, p = fields[i++];
    requireValue(p.length > 0 && (!renamed || old.length > 0), "empty Git path");
    rows.push({ git_status: status, path: p, ...(renamed ? { old_path: old } : {}) });
  }
  return canonical(rows);
}
export function collectChanges(root, base, candidate) {
  fullSha(base); fullSha(candidate);
  for (const sha of [base, candidate]) assert.equal(git(root, ["rev-parse", "--verify", `${sha}^{commit}`]).toString().trim(), sha);
  return parseNameStatus(git(root, ["diff", "--name-status", "-z", "--find-renames", base, candidate, "--"]));
}
function validateReferencePath(reference) {
  requireValue(typeof reference === "string" && reference.length > 0 && !path.isAbsolute(reference), "invalid artifact reference");
  requireValue(!reference.split(/[\\/]/).some((v) => ["", ".", ".."].includes(v)), "unsafe artifact reference");
}
export function safeReference(root, reference) {
  validateReferencePath(reference);
  let absolute = path.resolve(root, reference);
  const phase = reference.match(/^\.planning\/(?:phases|milestones\/[^/]+-phases)\/(\d+(?:\.\d+)?-[a-z0-9-]+)\/(.+)$/);
  // Existing shared resolver accepts whole-number phases. Decimal archives retain direct paths.
  if (phase && !phase[1].match(/^\d+\./)) absolute = resolvePhaseEvidencePath(phase[1], phase[2], { root });
  requireValue(fs.existsSync(absolute) && fs.statSync(absolute).isFile(), `missing artifact: ${reference}`);
  const real = fs.realpathSync(absolute), rootReal = fs.realpathSync(root);
  requireValue(real.startsWith(`${rootReal}${path.sep}`), "artifact escapes repository");
  return real;
}
export function loadLedger(root = ROOT) {
  // Route the read through the archive-aware resolver: the phase directory moves to milestones/<version>-phases/ at milestone close.
  const ledgerReference = path.relative(root, resolvePhaseEvidencePath(LEDGER_PHASE, LEDGER_FILE, { root })).split(path.sep).join("/");
  return JSON.parse(fs.readFileSync(safeReference(root, ledgerReference), "utf8"));
}
export function checkEvidence(root, evidence) {
  requireValue(evidence && typeof evidence === "object", "missing evidence reference");
  let bytes;
  if (evidence.revision !== undefined) {
    fullSha(evidence.revision); validateReferencePath(evidence.path);
    assert.equal(git(root, ["rev-parse", "--verify", `${evidence.revision}^{commit}`]).toString().trim(), evidence.revision);
    const object = `${evidence.revision}:${evidence.path}`;
    assert.equal(git(root, ["cat-file", "-t", object]).toString().trim(), "blob", "evidence must bind a Git blob");
    bytes = git(root, ["cat-file", "blob", object]);
  } else bytes = fs.readFileSync(safeReference(root, evidence.path));
  requireValue(digest(bytes) === evidence.sha256, `evidence digest mismatch: ${evidence.path}`);
  const text = bytes.toString("utf8");
  requireValue(typeof evidence.needle === "string" && evidence.needle.length > 4 && text.includes(evidence.needle), `evidence assertion missing: ${evidence.path}`);
  return text;
}
function evidenceIdentity(reference) {
  const phase = reference.match(/^\.planning\/(?:phases|milestones\/[^/]+-phases)\/(\d+(?:\.\d+)?-[a-z0-9-]+)\/([^/]+)$/);
  if (phase) return { kind: "phase", slug: phase[1], filename: phase[2] };
  const quick = reference.match(/^\.planning\/quick\/([a-z0-9-]+)\/([^/]+)$/);
  requireValue(quick, `unsupported completion identity: ${reference}`);
  return { kind: "quick", slug: quick[1], filename: quick[2] };
}
export function validateCompletion(source, completion, text) {
  const sourceId = evidenceIdentity(source.path), completionId = evidenceIdentity(completion.path);
  requireValue(sourceId.kind === completionId.kind && sourceId.slug === completionId.slug, "completion identity differs from source");
  const frontmatter = text.match(/^---\r?\n([\s\S]*?)\r?\n---(?:\r?\n|$)/)?.[1];
  requireValue(frontmatter, "completion summary requires frontmatter");
  const scalar = (key) => frontmatter.match(new RegExp(`^${key}:\\s*([^\\r\\n]+)$`, "m"))?.[1].trim().replace(/^(["'])(.*)\1$/, "$2");
  const status = scalar("status");
  if (completionId.kind === "quick") {
    requireValue(completionId.filename === "SUMMARY.md" && status === "complete", "quick-task completion requires a complete SUMMARY.md");
  } else {
    const number = completionId.slug.split("-")[0];
    requireValue(new RegExp(`^${number.replaceAll(".", "\\.")}-\\d+-SUMMARY\\.md$`).test(completionId.filename), "phase completion requires a plan SUMMARY.md");
    requireValue(scalar("phase") === completionId.slug && /^\d+$/.test(scalar("plan") || ""), "completion summary phase/plan identity mismatch");
    const completedRequirements = scalar("requirements-completed");
    requireValue(status === "complete" || (!status && /^\[\s*[^\]\s][^\]]*\]$/.test(completedRequirements || "")), "completion summary has no authoritative completion status");
  }
}
export function validateLedger(ledger, { root = ROOT, pinned = true } = {}) {
  const commitPaths = new Map();
  requireValue(ledger?.schema_version === 1, "unsupported or missing ledger schema");
  fullSha(ledger.base?.sha); fullSha(ledger.candidate?.sha);
  if (pinned) { assert.equal(ledger.base.sha, BASE); assert.equal(ledger.candidate.sha, CANDIDATE); }
  assert.deepEqual(ledger.package_roots, PACKAGE_ROOTS);
  requireValue(Array.isArray(ledger.release_tags) && ledger.release_tags.length === 3, "three release tags required");
  for (const [i, tag] of ledger.release_tags.entries()) {
    assert.equal(tag.name, `${PACKAGE_ROOTS[i].slice(0, -1)}-v1.7.0`);
    assert.equal(tag.sha, ledger.base.sha);
    assert.equal(git(root, ["rev-parse", "--verify", `refs/tags/${tag.name}^{commit}`]).toString().trim(), tag.sha);
  }
  const groups = new Map();
  requireValue(Array.isArray(ledger.evidence_groups), "evidence groups required");
  for (const group of ledger.evidence_groups) {
    requireValue(typeof group.id === "string" && !groups.has(group.id), "duplicate or missing evidence group");
    const text = checkEvidence(root, group.source);
    const completion = checkEvidence(root, group.completion);
    validateCompletion(group.source, group.completion, completion);
    requireValue(typeof group.rationale === "string" && group.rationale.length >= 30, "group rationale required");
    groups.set(group.id, { ...group, text });
  }
  const all = [], seen = new Set();
  for (const field of ["package_changes", "repository_changes"]) {
    requireValue(Array.isArray(ledger[field]), `missing ${field}`);
    assert.deepEqual(ledger[field], canonical(ledger[field]), `noncanonical ordering: ${field}`);
    for (const row of ledger[field]) {
      const key = JSON.stringify(tuple(row));
      requireValue(!seen.has(key), `duplicate change: ${key}`); seen.add(key);
      requireValue(typeof row.path === "string" && row.path.length > 0, "missing path");
      assert.equal(row.owner, owner(row.path), `ownership mismatch: ${row.path}`);
      if (row.old_path !== undefined) assert.equal(row.old_owner, owner(row.old_path), "old ownership mismatch");
      const isPackage = row.owner !== "repository" || (row.old_owner && row.old_owner !== "repository");
      assert.equal(field === "package_changes", Boolean(isPackage), "package/repository partition mismatch");
      requireValue(typeof row.role === "string" && row.role.length > 2, "source role required");
      requireValue(["reconciled", "retained-support", "removed", "repository-only"].includes(row.disposition), `unresolved disposition: ${row.path}`);
      if (isPackage) {
        const group = groups.get(row.evidence_group);
        requireValue(group, `missing evidence group: ${row.path}`);
        requireValue(typeof row.relevance === "string" && row.relevance.length > 20, `missing relevance: ${row.path}`);
        if (row.mapping === "literal-path") requireValue(group.text.includes(row.path) || (row.old_path && group.text.includes(row.old_path)), `irrelevant completion mapping: ${row.path}`);
        else {
          requireValue(row.mapping === "explicit-disposition" && row.relevance.includes(path.posix.basename(row.path)), `unsubstantiated disposition: ${row.path}`);
          fullSha(row.last_change);
          if (!commitPaths.has(row.last_change)) {
            git(root, ["merge-base", "--is-ancestor", row.last_change, ledger.candidate.sha]);
            const touched = parseNameStatus(git(root, ["diff-tree", "--root", "-m", "--no-commit-id", "--name-status", "-r", "-z", row.last_change, "--"]));
            commitPaths.set(row.last_change, new Set(touched.flatMap((r) => [r.path, r.old_path].filter(Boolean))));
          }
          requireValue(commitPaths.get(row.last_change).has(row.path), `change commit does not touch path: ${row.path}`);
        }
      } else requireValue(typeof row.reason === "string" && row.reason.length > 20, "repository disposition reason required");
      all.push(row);
    }
  }
  assert.deepEqual(canonical(all).map(tuple), collectChanges(root, ledger.base.sha, ledger.candidate.sha).map(tuple), "ledger differs from pinned Git change set");
  requireValue(Array.isArray(ledger.completed_source_work) && ledger.completed_source_work.length === 7, "six milestones and Event task required");
  assert.deepEqual(ledger.completed_source_work.map((w) => w.id), ["v1.68", "v1.69", "v1.70", "v1.71", "v1.72", "v1.73", "event-utc"]);
  for (const work of ledger.completed_source_work) {
    if (work.id === "v1.68") {
      assert.equal(work.evidence.path, ".planning/MILESTONES.md");
      assert.equal(work.evidence.revision, ledger.candidate.sha, "milestone-index proof must bind the pinned candidate tree");
    }
    checkEvidence(root, work.evidence);
    requireValue(Array.isArray(work.commits) && work.commits.length > 0, "completion commits required");
    for (const commit of work.commits) { fullSha(commit); git(root, ["merge-base", "--is-ancestor", commit, ledger.candidate.sha]); }
  }
  assert.equal(ledger.prior_pull_request.number, "58"); assert.equal(ledger.prior_pull_request.draft, true);
  assert.equal(ledger.prior_pull_request.head, HISTORICAL_SHA);
  requireValue(Array.isArray(ledger.prior_ci_evidence) && ledger.prior_ci_evidence.length === 2, "two historical workflow records required");
  for (const [i, record] of ledger.prior_ci_evidence.entries()) {
    assert.equal(typeof record.run_id, "string", "run ID must remain a string");
    assert.equal(record.run_id, ["41763455384", "41763455382"][i]);
    fullSha(record.tested_sha); assert.equal(record.tested_sha, HISTORICAL_SHA);
    assert.equal(record.conclusion, ["failure", "success"][i]);
    assert.equal(record.candidate_applicable, false); requireValue(record.tested_sha !== ledger.candidate.sha, "historical source must remain distinct");
    requireValue(record.reason?.includes("SHA"), "SHA mismatch reason required");
    checkEvidence(root, record.source);
  }
  return { package_changes: ledger.package_changes.length, repository_changes: ledger.repository_changes.length, groups: groups.size, base: ledger.base.sha, candidate: ledger.candidate.sha };
}

if (process.env.NODE_TEST_CONTEXT) {
  test("candidate lineage accepts only full lowercase commit identities", () => {
    assert.equal(fullSha("a".repeat(40)), "a".repeat(40));
    assert.throws(() => fullSha("ABC"), /full lowercase SHA/);
  });
  test("candidate lineage parser preserves rename paths and rejects truncated records", () => {
    assert.deepEqual(parseNameStatus(Buffer.from("R100\0old name.md\0new name.md\0")), [
      { git_status: "R100", path: "new name.md", old_path: "old name.md" }
    ]);
    assert.throws(() => parseNameStatus(Buffer.from("M\0file.md")), /truncated NUL record/);
  });
}

// Read-only CLI: never produces or overwrites a success artifact.
let invokedAsEntrypoint = false;
try {
  invokedAsEntrypoint = isMainModule(import.meta.url);
} catch {
  invokedAsEntrypoint = false;
}
const cliArgs = process.argv.slice(2);
if (invokedAsEntrypoint && process.env.NODE_TEST_CONTEXT && cliArgs.length === 0) {
  // The in-module tests above provide non-vacuity for the script contract.
} else if (invokedAsEntrypoint) {
  try {
    const args = cliArgs;
    requireValue(args[0] === "--check" && (args.length === 1 || args.length === 2), "usage: verify_candidate_lineage.mjs --check [ledger.json]");
    const ledger = args[1] ? JSON.parse(fs.readFileSync(args[1], "utf8")) : loadLedger();
    console.log(`candidate lineage: PASS ${JSON.stringify(validateLedger(ledger))}`);
  } catch (error) { console.error(`candidate lineage: FAIL ${error.message}`); process.exitCode = 1; }
}
