import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import test from "node:test";
import { spawnSync } from "node:child_process";
import { BASE, CANDIDATE, ROOT, LEDGER, canonical, checkEvidence, collectChanges, digest, fullSha, loadLedger, parseNameStatus, safeReference, tuple, validateCompletion, validateLedger } from "./verify_candidate_lineage.mjs";
import { repositoryRelativePhaseEvidencePath } from "./phase_evidence_path.mjs";

// The 273 ledger snapshots the original, unfiltered candidate. A filtered release PR rewrites
// commit identities and omits most .planning content, so that history is absent there. Tests that
// need it are skipped LOUDLY when it is absent, and fail (not skip) when REQUIRE_HISTORY=1 -- the
// local release gate, which runs in the unfiltered repository, must set it. Corruption tests need
// it too: without the pinned history validateLedger throws for the wrong reason and would pass vacuously.
const PINNED_HISTORY_PRESENT = spawnSync("git", ["-C", ROOT, "cat-file", "-e", `${CANDIDATE}^{commit}`], { shell: false }).status === 0;
const REQUIRE_HISTORY = process.env.REQUIRE_HISTORY === "1";
const HISTORY_SKIP = `pinned candidate ${CANDIDATE.slice(0, 12)} is not in this checkout (filtered history); set REQUIRE_HISTORY=1 in the unfiltered local release gate`;
const historyTest = (name, fn) => (PINNED_HISTORY_PRESENT || REQUIRE_HISTORY) ? test(name, fn) : test(name, { skip: HISTORY_SKIP }, fn);

const tempRoots = new Set();
function withTemp(fn) {
  const dir = fs.mkdtempSync(path.join(fs.realpathSync(os.tmpdir()), "accrue-phase273-control-"));
  tempRoots.add(dir);
  try { return fn(dir); }
  finally { fs.rmSync(dir, { recursive: true, force: true }); assert.equal(fs.existsSync(dir), false); }
}
function runGit(repo, args, input) {
  const result = spawnSync("git", ["-C", repo, ...args], {
    input, shell: false, timeout: 10_000, maxBuffer: 32_000_000,
    env: { ...process.env, GIT_AUTHOR_NAME: "Fixture", GIT_AUTHOR_EMAIL: "fixture@example.com", GIT_COMMITTER_NAME: "Fixture", GIT_COMMITTER_EMAIL: "fixture@example.com", GIT_CONFIG_NOSYSTEM: "1" }
  });
  assert.equal(result.status, 0, result.stderr?.toString() || result.error?.message);
  return result.stdout;
}
function write(repo, name, content) { fs.mkdirSync(path.dirname(path.join(repo, name)), { recursive: true }); fs.writeFileSync(path.join(repo, name), content); }
function commit(repo, message) { runGit(repo, ["add", "--all"]); runGit(repo, ["-c", "commit.gpgsign=false", "commit", "-m", message]); return runGit(repo, ["rev-parse", "HEAD"]).toString().trim(); }
function initRepo(dir) { runGit(dir, ["init", "--quiet"]); runGit(dir, ["config", "core.autocrlf", "false"]); }

test("real Git comparisons preserve empty, single, unusual paths, changes, rename endpoints and immutable revisions", () => withTemp((dir) => {
  initRepo(dir);
  write(dir, "accrue/rename-old.txt", "unique rename content\n".repeat(10));
  write(dir, "accrue/modify.txt", "before\n"); write(dir, "accrue/delete.txt", "delete me\n");
  const base = commit(dir, "base");
  assert.deepEqual(collectChanges(dir, base, base), []);
  write(dir, "one.txt", "one\n"); const single = commit(dir, "one");
  assert.deepEqual(collectChanges(dir, base, single), [{ git_status: "A", path: "one.txt" }]);
  fs.mkdirSync(path.join(dir, "accrue_portal")); fs.renameSync(path.join(dir, "accrue/rename-old.txt"), path.join(dir, "accrue_portal/renamed.txt"));
  fs.unlinkSync(path.join(dir, "accrue/delete.txt")); write(dir, "accrue/modify.txt", "after\n");
  const names = ["-leading.txt", "space name.txt", "tab\tname.txt", "line\nname.txt", "日本語.txt"];
  for (const name of names) write(dir, name, `unique ${name}\n`);
  const candidate = commit(dir, "unusual and rename");
  const rows = collectChanges(dir, single, candidate);
  for (const name of names) assert(rows.some((r) => r.path === name));
  assert(rows.some((r) => r.git_status === "M" && r.path === "accrue/modify.txt"));
  assert(rows.some((r) => r.git_status === "D" && r.path === "accrue/delete.txt"));
  assert(rows.some((r) => r.git_status === "R100" && r.old_path === "accrue/rename-old.txt" && r.path === "accrue_portal/renamed.txt"));
  assert.deepEqual(canonical([...rows].reverse()), rows);
  runGit(dir, ["branch", "moving-candidate", candidate]);
  write(dir, "later.txt", "later\n"); const later = commit(dir, "later checkout");
  runGit(dir, ["branch", "--force", "moving-candidate", later]);
  assert.deepEqual(collectChanges(dir, single, candidate), rows);
  assert.notDeepEqual(collectChanges(dir, single, later), rows);
}));

test("invalid UTF-8 from a real Git tree fails before evidence is accepted", () => withTemp((dir) => {
  initRepo(dir); write(dir, "normal.txt", "normal\n"); const base = commit(dir, "base");
  const blob = runGit(dir, ["hash-object", "-w", "--stdin"], Buffer.from("invalid filename fixture\n")).toString().trim();
  // mktree admits Git's raw path bytes independently of host filesystem Unicode rules.
  const raw = Buffer.concat([Buffer.from(`100644 blob ${blob}\tbad-`), Buffer.from([0xff]), Buffer.from(".txt\0")]);
  const tree = runGit(dir, ["mktree", "-z"], raw).toString().trim();
  const head = runGit(dir, ["commit-tree", tree, "-p", base, "-m", "invalid raw path"]).toString().trim();
  assert.throws(() => collectChanges(dir, base, head), /unsupported Git path: invalid UTF-8/);
}));

test("parser rejects malformed records and accepts Git's zero-padded rename scores", () => {
  assert.deepEqual(parseNameStatus(Buffer.from("R077\0old\0new\0")), [{ git_status: "R077", old_path: "old", path: "new" }]);
  for (const bytes of [Buffer.from("A\0x"), Buffer.from("R100\0old\0"), Buffer.from("A\0\0"), Buffer.from("Q\0x\0")]) assert.throws(() => parseNameStatus(bytes));
  assert.throws(() => parseNameStatus("A\0x\0"), /must be bytes/);
  for (const value of [undefined, "", "HEAD", BASE.slice(0, 12), `${BASE};touch x`, BASE.toUpperCase()]) assert.throws(() => fullSha(value), /full lowercase SHA/);
});

historyTest("an explicit CLI check still rejects a retargeted ledger when NODE_TEST_CONTEXT is set", () => withTemp((dir) => {
  const runCheck = (ledger) => spawnSync(process.execPath, ["scripts/ci/verify_candidate_lineage.mjs", "--check", ledger], {
    cwd: ROOT,
    env: { ...process.env, NODE_TEST_CONTEXT: "1" },
    encoding: "utf8",
    shell: false,
    timeout: 10_000,
    maxBuffer: 1_000_000
  });
  const cleanResult = runCheck(LEDGER);
  assert.equal(cleanResult.status, 0, cleanResult.stdout + cleanResult.stderr);
  assert.match(cleanResult.stdout, /candidate lineage: PASS/);

  const corrupted = clone();
  corrupted.candidate.sha = BASE;
  const ledger = path.join(dir, "retargeted-ledger.json");
  fs.writeFileSync(ledger, JSON.stringify(corrupted));
  const result = runCheck(ledger);
  assert.equal(result.status, 1, result.stdout + result.stderr);
  assert.match(result.stderr, /candidate lineage: FAIL/);
  assert.doesNotMatch(result.stdout, /candidate lineage: PASS/);
}));

const ledgerPath = safeReference(ROOT, LEDGER);
const clean = loadLedger();
const clone = () => structuredClone(clean);
function reference(filename, needle) {
  return { path: filename, sha256: digest(fs.readFileSync(safeReference(ROOT, filename))), needle };
}
const cases = [
  ["missing ledger", () => null],
  ["malformed schema", (l) => { l.schema_version = 0; }],
  ["retargeted candidate", (l) => { l.candidate.sha = BASE; }],
  ["omitted row", (l) => { l.package_changes.pop(); }],
  ["extra row", (l) => { l.package_changes.push({ ...l.package_changes[0], path: "accrue/extra.ex" }); l.package_changes = canonical(l.package_changes); }],
  ["duplicate row", (l) => { l.package_changes.push(l.package_changes[0]); l.package_changes = canonical(l.package_changes); }],
  ["status mismatch", (l) => { l.package_changes[0].git_status = "D"; l.package_changes = canonical(l.package_changes); }],
  ["old path mismatch", (l) => { l.package_changes[0].old_path = "accrue/fiction.ex"; l.package_changes[0].old_owner = "accrue"; l.package_changes = canonical(l.package_changes); }],
  ["owner mismatch", (l) => { l.package_changes[0].owner = "accrue_portal"; }],
  ["cross package old owner mismatch", (l) => { const r = l.repository_changes.find((r) => r.old_path); r.old_owner = "accrue"; }],
  ["unsorted records", (l) => { l.package_changes.reverse(); }],
  ["missing artifact", (l) => { l.evidence_groups[0].source.path = "missing-proof.md"; }],
  ["escaping artifact", (l) => { l.evidence_groups[0].source.path = "../outside.md"; }],
  ["wrong evidence digest", (l) => { l.evidence_groups[0].source.sha256 = "0".repeat(64); }],
  ["research cannot establish completion", (l) => { l.evidence_groups[0].completion = reference(repositoryRelativePhaseEvidencePath("273-candidate-lineage-and-source-reconciliation", "273-RESEARCH.md"), "## Summary"); }],
  ["unrelated completed quick task cannot establish phase completion", (l) => { l.evidence_groups[0].completion = structuredClone(l.evidence_groups.find((g) => g.completion.path.includes("/quick/")).completion); }],
  ["irrelevant completed mapping", (l) => { const r = l.package_changes.find((r) => r.mapping === "literal-path"); r.evidence_group = l.evidence_groups.find((g) => !fs.readFileSync(safeReference(ROOT, g.source.path), "utf8").includes(r.path)).id; }],
  ["unresolved disposition", (l) => { l.package_changes[0].disposition = "unexplained"; }],
  ["fabricated change commit", (l) => { l.package_changes.find((r) => r.mapping === "explicit-disposition").last_change = BASE; }],
  ["missing completed milestone", (l) => { l.completed_source_work.pop(); }],
  ["retargeted milestone-index proof", (l) => { l.completed_source_work[0].evidence.revision = BASE; }],
  ["short tested SHA", (l) => { l.prior_ci_evidence[0].tested_sha = clean.prior_ci_evidence[0].tested_sha.slice(0, 12); }],
  ["one character SHA difference", (l) => { l.prior_ci_evidence[0].tested_sha = `0${clean.prior_ci_evidence[0].tested_sha.slice(1)}`; }],
  ["numeric run ID", (l) => { l.prior_ci_evidence[0].run_id = Number(l.prior_ci_evidence[0].run_id); }],
  ["altered historical outcome", (l) => { l.prior_ci_evidence[0].conclusion = "success"; }],
  ["candidate applicable transfer", (l) => { l.prior_ci_evidence[1].candidate_applicable = true; }]
];

test("every source group has a supported same-identity completion summary, including quick tasks", () => {
  const identities = new Set();
  for (const group of clean.evidence_groups) {
    const text = fs.readFileSync(safeReference(ROOT, group.completion.path), "utf8");
    validateCompletion(group.source, group.completion, text);
    identities.add(path.posix.dirname(group.completion.path));
    assert.throws(() => validateCompletion(group.source, group.completion, text.replace(/^status: complete$/m, "status: pending").replace(/^requirements-completed:.*$/m, "requirements-completed: []")), /completion/);
  }
  assert(identities.size > 1);
  assert([...identities].some((identity) => identity.includes("/quick/")));
});

test("immutable milestone proof survives unrelated bookkeeping and rejects altered bound proof", () => withTemp((dir) => {
  initRepo(dir);
  const filename = ".planning/MILESTONES.md", original = "# Milestones\n\n## v1.68 completed\nHistorical completion fact.\n";
  write(dir, filename, original); const revision = commit(dir, "historical milestone completion");
  const evidence = { path: filename, revision, sha256: digest(Buffer.from(original)), needle: "## v1.68 completed" };
  assert.equal(checkEvidence(dir, evidence), original);
  write(dir, filename, `${original}\n## v1.74 completed\nUnrelated later bookkeeping.\n`);
  const later = commit(dir, "later milestone completion");
  assert.equal(checkEvidence(dir, evidence), original);
  assert.throws(() => checkEvidence(dir, { ...evidence, sha256: "0".repeat(64) }), /digest mismatch/);
  assert.throws(() => checkEvidence(dir, { ...evidence, needle: "invented completion fact" }), /assertion missing/);
  assert.throws(() => checkEvidence(dir, { ...evidence, revision: later }), /digest mismatch/);
}));

historyTest("full clean ledger validates against pinned source after later checkout commits", () => {
  const result = validateLedger(clean);
  assert.equal(result.package_changes, 407); assert.equal(result.repository_changes, 9415);
  assert.equal(result.candidate, CANDIDATE);
});

historyTest("complete ledger rejects each meaningful corruption", async (t) => {
  for (const [name, mutate] of cases) await t.test(name, () => {
    let subject = clone(); const result = mutate(subject); if (result === null) subject = result;
    assert.throws(() => validateLedger(subject), `corruption accepted: ${name}`);
  });
});

function cli(subject) {
  return spawnSync(process.execPath, [path.join(ROOT, "scripts/ci/verify_candidate_lineage.mjs"), "--check", subject], { cwd: ROOT, env: { ...process.env, NODE_TEST_CONTEXT: "" }, encoding: "utf8", timeout: 10_000, maxBuffer: 1_000_000 });
}
historyTest("real CLI accepts disposable clean copies, rejects corrupted/partial JSON and remains read-only", () => withTemp((dir) => {
  const subject = path.join(dir, "subject.json"); fs.writeFileSync(subject, JSON.stringify(clean));
  const before = fs.readFileSync(subject), canonicalBefore = fs.readFileSync(ledgerPath);
  const accepted = cli(subject); assert.equal(accepted.status, 0, accepted.stderr); assert.match(accepted.stdout, /candidate lineage: PASS/);
  assert.deepEqual(fs.readFileSync(subject), before); assert.deepEqual(fs.readFileSync(ledgerPath), canonicalBefore);
  const corrupt = clone(); corrupt.prior_ci_evidence[0].candidate_applicable = true; fs.writeFileSync(subject, JSON.stringify(corrupt));
  const rejected = cli(subject); assert.notEqual(rejected.status, 0); assert.match(rejected.stderr, /candidate lineage: FAIL/); assert.doesNotMatch(rejected.stdout, /PASS/);
  fs.writeFileSync(subject, '{"schema_version":1,"package_changes":[');
  const partial = cli(subject); assert.notEqual(partial.status, 0); assert.doesNotMatch(partial.stdout, /PASS/);
  assert.deepEqual(fs.readdirSync(dir), ["subject.json"]);
}));

test("reference resolver rejects traversal, ambiguity, missing evidence and symlink escape", () => withTemp((dir) => {
  for (const ref of ["../escape", "/absolute", "a/../escape", "a//b", "a\\..\\b"]) assert.throws(() => safeReference(dir, ref));
  assert.throws(() => safeReference(dir, "missing.md"), /missing artifact/);
  fs.symlinkSync(path.join(ROOT, "AGENTS.md"), path.join(dir, "escape.md"));
  assert.throws(() => safeReference(dir, "escape.md"), /escapes repository/);
  for (const m of ["v1-a", "v2-b"]) write(dir, `.planning/milestones/${m}-phases/999-fixture/proof.md`, "proof");
  assert.throws(() => safeReference(dir, ".planning/phases/999-fixture/proof.md"), /ambiguous/); // archive-sweep-exempt: synthetic input path resolved only inside the temporary fixture root
}));

test("default ledger loader and evidence references resolve an archived-only phase", () => withTemp((dir) => {
  const archived = LEDGER.replace(".planning/phases/", ".planning/milestones/v1.74-phases/");
  write(dir, archived, JSON.stringify({ archive_fixture: true }));
  assert.equal(fs.existsSync(path.join(dir, LEDGER)), false);
  assert.equal(safeReference(dir, LEDGER), path.join(dir, archived));
  assert.deepEqual(loadLedger(dir), { archive_fixture: true });
  const source = ".planning/phases/999-fixture/999-01-SUMMARY.md"; // archive-sweep-exempt: synthetic input path created only inside the temporary fixture root
  write(dir, source.replace(".planning/phases/", ".planning/milestones/v1.74-phases/"), "archived source proof");
  assert.equal(fs.readFileSync(safeReference(dir, source), "utf8"), "archived source proof");
  fs.unlinkSync(path.join(dir, archived));
  assert.throws(() => loadLedger(dir), /missing phase evidence/);
  for (const milestone of ["v1.74", "v1.75"]) write(dir, LEDGER.replace(".planning/phases/", `.planning/milestones/${milestone}-phases/`), "{}");
  assert.throws(() => loadLedger(dir), /ambiguous/);
}));

test("all task-owned Git and subject fixture directories were removed", () => {
  assert(tempRoots.size >= 4);
  for (const dir of tempRoots) assert.equal(fs.existsSync(dir), false, `fixture remains: ${dir}`);
  assert.deepEqual(canonical(clean.package_changes).map(tuple), clean.package_changes.map(tuple));
});
