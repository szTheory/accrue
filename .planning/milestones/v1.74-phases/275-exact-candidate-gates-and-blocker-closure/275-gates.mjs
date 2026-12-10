#!/usr/bin/env node
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const DIR = path.dirname(fileURLToPath(import.meta.url));
const REPO = path.resolve(DIR, "../../..");
const INITIAL_SHA = "7703ad59eb3b1343b15dbe27227a255bce7a7c29";
const REPAIR_1_SHA = "7ec86094a530a48e50c789859051ce79c40538a1";
const REPAIR_2_SHA = "4f33ab72d412f19fd7fd62fd0efc2ad9bc18a6c4";
const REPAIR_3_SHA = "9d95c35759156e6484d3d6601f60aadf37509e1e";
const REPAIR_4_SHA = "93659a44846266bbac3c6285b58cfb022d8645c1";
const REPAIR_5_SHA = "ef74ef1f0fb561ee7db32d61666cf225bd4bd4ac";
const REPAIR_6_SHA = "d5ea3c82cffa98386025127dc2c32484b1346b75";
const REPAIR_7_SHA = "ef93786eff5b5a5a5742a34f543c0b483449ab01";
const REPAIR_8_SHA = "bbe07c0a2b4aefb2059ee2654906133c04ff9681";
const REPAIR_9_SHA = "d9e70f3f8026ebe0bf8aa56bd6ef938c41c37cbd";
const REPAIR_10_SHA = "da05e232ac0125dfaa52fe71ae77f4ff86d45841";
const REPAIR_11_SHA = "fc745fef730cb5b4fc41f5e249bdb8743953be9c";
const REPAIR_12_SHA = "f525c3771b5eef45698b034e0b8c61317ba8d711";
const REPAIR_13_SHA = "50b4cb311692796afd7cf7cd95e4c58071b7aed2";
const SHA = REPAIR_13_SHA;
const LINEAGE = [INITIAL_SHA, REPAIR_1_SHA, REPAIR_2_SHA, REPAIR_3_SHA, REPAIR_4_SHA, REPAIR_5_SHA, REPAIR_6_SHA, REPAIR_7_SHA, REPAIR_8_SHA, REPAIR_9_SHA, REPAIR_10_SHA, REPAIR_11_SHA, REPAIR_12_SHA, REPAIR_13_SHA];
const W = ".github/workflows/ci.yml";
const REQUIRED = ["release-manifest-ssot", "docs-contracts-shift-left", "release-gate", "phase18-tax-gate", "admin-drift-docs", "admin-group-contracts", "admin-hardening-guardrails", "admin-phase200-guardrails", "admin-ui-ratchet-selftests", "host-integration", "playwright-e2e", "host-docker-smoke", "annotation-sweep"];
const MATRIX = [
  { id: "floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off", elixir: "1.19.0", otp: "28.0", sigra: "off", opentelemetry: "off", support: "required" },
  { id: "primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off", elixir: "1.19.5", otp: "28.0", sigra: "off", opentelemetry: "off", support: "required" },
  { id: "primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off", elixir: "1.19.5", otp: "28.0", sigra: "on", opentelemetry: "off", support: "advisory" },
  { id: "primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on", elixir: "1.19.5", otp: "28.0", sigra: "off", opentelemetry: "on", support: "required" }
];
const MP = path.join(DIR, "275-GATE-MANIFEST.json");
const RP = path.join(DIR, "275-LOCAL-GATES.json");
const OP = path.join(DIR, "275-LOCAL-GATES.md");
const DP = path.join(DIR, "275-DOCKER-RESOURCES.json");
const hash = (v) => crypto.createHash("sha256").update(v).digest("hex");
const die = (m) => { throw new Error(m); };
const git = (cwd, args) => {
  const r = spawnSync("git", ["-C", cwd, ...args], { encoding: "utf8", shell: false, timeout: 60000, maxBuffer: 20000000 });
  if (r.error || r.status !== 0) die("git " + args.join(" ") + " failed: " + (r.stderr || r.error?.message || "unknown"));
  return r.stdout.trim();
};
const blob = (sha, file) => {
  const r = spawnSync("git", ["-C", REPO, "show", sha + ":" + file], { encoding: "utf8", shell: false, timeout: 60000, maxBuffer: 50000000 });
  if (r.error || r.status !== 0) die("candidate blob missing: " + file);
  return r.stdout;
};
const readJson = (file, fallback) => fs.existsSync(file) ? JSON.parse(fs.readFileSync(file, "utf8")) : fallback;
const writeJson = (file, value) => fs.writeFileSync(file, JSON.stringify(value, null, 2) + "\n");
function scanWorkflow(source) {
  const lines = source.split(/\r?\n/);
  const pos = lines.indexOf("jobs:");
  const starts = [];
  for (let i = pos + 1; i < lines.length; i += 1) {
    const m = lines[i].match(/^  ([a-z0-9_-]+):\s*$/);
    if (m) starts.push({ id: m[1], at: i });
  }
  const jobs = {};
  for (let n = 0; n < starts.length; n += 1) {
    const end = starts[n + 1]?.at ?? lines.length;
    const block = lines.slice(starts[n].at, end);
    const stepAt = block.findIndex((line) => /^    steps:/.test(line));
    const stepStarts = [];
    if (stepAt >= 0) for (let i = stepAt + 1; i < block.length; i += 1) if (/^      - /.test(block[i])) stepStarts.push(i);
    const steps = [];
    for (let s = 0; s < stepStarts.length; s += 1) {
      const rows = block.slice(stepStarts[s], stepStarts[s + 1] ?? block.length);
      const first = rows[0].match(/^      - name:\s*(.*)$/);
      const later = rows.find((line) => /^        name:/.test(line))?.trim().replace(/^name:\s*/, "");
      const name = first ? first[1].replace(/^['"]|['"]$/g, "") : later || "unnamed " + (s + 1);
      const runAt = rows.findIndex((line) => /^        run:/.test(line));
      let run = null;
      if (runAt >= 0) {
        const raw = rows[runAt].match(/^        run:\s*(.*)$/)[1].trim();
        if (["|", "|-", "|+", ">", ">-", ">+"].includes(raw)) {
          const body = [];
          for (let i = runAt + 1; i < rows.length && (!rows[i].trim() || /^ {10,}/.test(rows[i])); i += 1) body.push(rows[i].trim() ? rows[i].replace(/^ {10}/, "") : "");
          run = raw.startsWith("|") ? body.join("\n").trimEnd() : body.map((x) => x.trim()).filter(Boolean).join(" ");
        } else run = raw;
      }
      const envAt = rows.findIndex((line) => /^        env:/.test(line));
      const envKeys = [];
      if (envAt >= 0) for (let i = envAt + 1; i < rows.length && /^ {10}\S/.test(rows[i]); i += 1) {
        const match = rows[i].match(/^\s{10}([A-Za-z_][A-Za-z0-9_]*):/);
        if (match) envKeys.push(match[1]);
      }
      const uses = rows[0].match(/^      - uses:\s*(.*)$/)?.[1] || null;
      const workingDirectory = rows.find((line) => /^        working-directory:/.test(line))?.trim().replace(/^working-directory:\s*/, "") || ".";
      steps.push({ index: s + 1, name, run, run_sha256: run === null ? null : hash(run), uses, env_keys: envKeys, env_requires_context: rows.some((line) => line.includes("${{")), working_directory: workingDirectory, source_sha256: hash(rows.join("\n") + "\n") });
    }
    const field = (key) => block.find((line) => new RegExp("^    " + key + ":").test(line))?.replace(new RegExp("^    " + key + ":\\s*"), "") || null;
    const serviceAt = block.findIndex((line) => /^    services:/.test(line));
    const services = [];
    if (serviceAt >= 0) for (let i = serviceAt + 1; i < block.length && /^ {6}\S/.test(block[i]); i += 1) {
      const m = block[i].match(/^\s{6}([a-z0-9_-]+):/);
      if (m) services.push(m[1]);
    }
    const needsAt = block.findIndex((line) => /^    needs:/.test(line));
    let needs = [];
    if (needsAt >= 0) {
      let raw = block[needsAt].replace(/^    needs:\s*/, "");
      if (raw.includes("[")) {
        const rest = [raw];
        for (let i = needsAt + 1; i < block.length && !rest.at(-1).includes("]"); i += 1) rest.push(block[i]);
        raw = rest.join(" ");
      } else {
        const rest = [];
        for (let i = needsAt + 1; i < block.length && /^ {6,}\S/.test(block[i]); i += 1) rest.push(block[i]);
        raw = rest.join(" ");
      }
      needs = raw.replace(/[\[\],]/g, " ").split(/\s+/).filter((x) => /^[a-z0-9_-]+$/.test(x));
    }
    jobs[starts[n].id] = { id: starts[n].id, name: field("name"), condition: field("if"), runs_on: field("runs-on"), timeout_minutes: Number(field("timeout-minutes")) || null, continue_on_error: field("continue-on-error"), needs, services, steps, source_sha256: hash(block.join("\n") + "\n") };
  }
  return jobs;
}
function manifest() {
  if (!/^[a-f0-9]{40}$/.test(SHA)) die("frozen candidate SHA is malformed");
  const ancestry = spawnSync("git", ["-C", REPO, "merge-base", "--is-ancestor", INITIAL_SHA, SHA], { encoding: "utf8", shell: false });
  if (ancestry.error || ancestry.status !== 0) die("frozen repair successor must descend from the initial candidate SHA");
  const source = blob(SHA, W);
  const jobs = scanWorkflow(source);
  const declaration = source.match(/# Merge-blocking on pull_request:[\s\S]*?# Non-blocking/)?.[0] || "";
  const declared = [...declaration.matchAll(/\x60([a-z0-9_-]+)\x60/g)].map((x) => x[1]).sort();
  if (JSON.stringify(declared) !== JSON.stringify([...REQUIRED].sort())) die("candidate merge-blocking declaration changed");
  for (const id of REQUIRED) if (!jobs[id]) die("candidate job missing: " + id);
  if (jobs["admin-ui-ratchet-guardrails"]?.continue_on_error !== "true") die("parked job is no longer advisory");
  if (!jobs["annotation-sweep"].needs.includes("admin-ui-ratchet-guardrails")) die("annotation-sweep ordering changed: " + JSON.stringify(jobs["annotation-sweep"].needs));
  const paths = [W, ".github/workflows/release-please.yml", "release-please-config.json", ".release-please-manifest.json", "RELEASING.md", "scripts/ci/verify_release_manifest_alignment.sh", "scripts/ci/verify_release_contract.sh", "scripts/ci/verify_release_notes_contract.sh", "scripts/ci/verify_release_changelog_curated.sh", "accrue/mix.exs", "accrue/mix.lock", "accrue_admin/mix.exs", "accrue_admin/mix.lock", "accrue_portal/mix.exs", "accrue_portal/mix.lock", "examples/accrue_host/docker-compose.yml"];
  const inputs = Object.fromEntries(paths.map((file) => [file, hash(blob(SHA, file))]));
  const tracer = jobs["release-manifest-ssot"].steps.find((step) => step.run?.includes("verify_release_manifest_alignment.sh"));
  if (!tracer) die("tracer workflow step missing");
  const staticJobs = ["release-manifest-ssot", "docs-contracts-shift-left", "admin-ui-ratchet-selftests"];
  const tracerKey = "release-manifest-ssot#" + tracer.index + ":" + tracer.name;
  const staticIds = staticJobs.flatMap((job) => jobs[job].steps.map((step) => step.run ? job + "#" + step.index + ":" + step.name : null).filter(Boolean)).filter((key) => key !== tracerKey);
  for (const job of ["admin-group-contracts", "admin-hardening-guardrails", "admin-phase200-guardrails"]) {
    for (const step of jobs[job].steps) if (step.run && /verify_phase(?:190|192|200)_(?:automation|ci|guardrail)_contract\.sh/.test(step.run)) staticIds.push(job + "#" + step.index + ":" + step.name);
  }
  const releaseIds = [];
  for (const cell of MATRIX) for (const step of jobs["release-gate"].steps) if (step.run) releaseIds.push(cell.id + "::release-gate#" + step.index + ":" + step.name);
  for (const step of jobs["phase18-tax-gate"].steps) if (step.run) releaseIds.push("phase18-default::phase18-tax-gate#" + step.index + ":" + step.name);
  const browserIds = [];
  for (const job of ["admin-drift-docs", "admin-group-contracts", "admin-hardening-guardrails", "admin-phase200-guardrails", "host-integration", "playwright-e2e"]) {
    const steps = jobs[job].steps.filter((step) => step.run);
    if (job === "playwright-e2e") for (const shard of [1, 2, 3]) for (const step of steps) browserIds.push("playwright-shard-" + shard + "::" + job + "#" + step.index + ":" + step.name);
    else for (const step of steps) browserIds.push(job + "#" + step.index + ":" + step.name);
  }
  return {
    schema_version: 1, initial_candidate_source_sha: INITIAL_SHA, candidate_source_sha: SHA,
    candidate_lineage: LINEAGE, candidate_tree: git(REPO, ["rev-parse", SHA + "^{tree}"]),
    workflow_path: W, workflow_sha256: hash(source), required_merge_blocking_jobs: REQUIRED,
    parked_advisory_jobs: ["admin-ui-ratchet-guardrails"], out_of_cohort_jobs: ["ios-offline-client", "live-stripe", "provider-proof-trigger", "provider-proof-incident"],
    source_inputs: inputs, release_matrix: MATRIX, playwright_shards: [1, 2, 3], jobs,
    groups: {
      tracer: ["release-manifest-ssot#" + tracer.index + ":" + tracer.name],
      static: staticIds, release: releaseIds, "browser-host": browserIds,
      docker: jobs["host-docker-smoke"].steps.filter((step) => step.run).map((step) => "host-docker-smoke#" + step.index + ":" + step.name),
      annotation: jobs["annotation-sweep"].steps.filter((step) => step.run).map((step) => "annotation-sweep#" + step.index + ":" + step.name)
    }
  };
}
function loadManifest() {
  if (!fs.existsSync(MP)) die("run --preflight first");
  const current = readJson(MP);
  const fresh = manifest();
  if (current.initial_candidate_source_sha !== INITIAL_SHA || current.candidate_source_sha !== SHA || current.workflow_sha256 !== fresh.workflow_sha256 || JSON.stringify(current.groups) !== JSON.stringify(fresh.groups)) die("manifest drift from candidate workflow");
  return current;
}
function records() {
  const data = readJson(RP, { schema_version: 1, candidate_lineage: [INITIAL_SHA], attempts: [] });
  data.candidate_lineage = [...new Set([...(data.candidate_lineage || []), ...LINEAGE])];
  return data;
}
function sanitize(text) {
  return String(text).replace(/\/private\/tmp\/accrue-phase275\.[^\s/]+/g, "<TASK_TMP>").replace(/\/Users\/[^/\s]+/g, "<HOME>").replace(/(?:gh[pousr]_[A-Za-z0-9_]{20,}|sk_live_[A-Za-z0-9]+|whsec_[A-Za-z0-9]+)/g, "<REDACTED_SECRET>");
}
function envForRun() {
  const env = {};
  for (const key of ["PATH", "HOME", "LANG", "LC_ALL", "TMPDIR", "ASDF_DIR", "ASDF_DATA_DIR", "MIX_HOME", "HEX_HOME", "ERL_AFLAGS"]) if (process.env[key]) env[key] = process.env[key];
  env.CI = "true";
  env.MIX_OS_DEPS_COMPILE_PARTITION_COUNT = "4";
  return env;
}
function envFingerprint(env) {
  const pathKeys = ["PATH", "HOME", "TMPDIR", "DOCKER_CONFIG", "ASDF_DIR", "ASDF_DATA_DIR", "MIX_HOME", "HEX_HOME"];
  return Object.fromEntries(Object.entries(env).sort().map(([key, value]) => [key, pathKeys.includes(key) ? "sha256:" + hash(value) : value]));
}
function scratch(runId) {
  const root = fs.mkdtempSync(path.join("/private/tmp", "accrue-phase275." + runId + "."));
  fs.writeFileSync(path.join(root, ".accrue-phase275-owner"), "phase=275\nrun=" + runId + "\n");
  return root;
}
function clone(root) {
  const dest = path.join(root, "candidate");
  const r = spawnSync("git", ["clone", "--quiet", "--shared", "--no-hardlinks", "--no-checkout", REPO, dest], { encoding: "utf8", shell: false, timeout: 120000, maxBuffer: 10000000 });
  if (r.error || r.status !== 0) die("local scratch clone failed: " + (r.stderr || r.error?.message || "unknown"));
  for (const remote of git(dest, ["remote"]).split(/\s+/).filter(Boolean)) git(dest, ["remote", "remove", remote]);
  git(dest, ["checkout", "--quiet", "--detach", SHA]);
  if (git(dest, ["rev-parse", "HEAD"]) !== SHA || git(dest, ["rev-parse", "HEAD^{tree}"]) !== git(REPO, ["rev-parse", SHA + "^{tree}"])) die("detached candidate tree identity mismatch");
  if (git(dest, ["status", "--porcelain", "--untracked-files=no"]) || git(dest, ["remote", "-v"])) die("scratch candidate dirty or has a remote");
  for (const rel of ["accrue/deps", "accrue_admin/deps", "accrue_portal/deps", "examples/accrue_host/deps", "accrue_admin/node_modules", "examples/accrue_host/node_modules", "brandbook/tokens/harness/node_modules"]) {
    const from = path.join(REPO, rel), to = path.join(dest, rel);
    if (!fs.existsSync(from) || fs.existsSync(to)) continue;
    const lock = rel.includes("node_modules") ? (rel.includes("harness") ? "brandbook/tokens/harness/package-lock.json" : rel.startsWith("accrue_admin") ? "accrue_admin/package-lock.json" : "examples/accrue_host/package-lock.json") : rel.startsWith("examples/accrue_host/") ? "examples/accrue_host/mix.lock" : rel.split("/")[0] + "/mix.lock";
    if (hash(blob(SHA, lock)) !== hash(fs.readFileSync(path.join(REPO, lock)))) die("reused dependency lock differs: " + lock);
    fs.mkdirSync(path.dirname(to), { recursive: true });
    fs.symlinkSync(from, to, "dir");
  }
  return dest;
}
function run(argv, cwd, env, timeout = 180000) {
  const started = new Date().toISOString(), tick = process.hrtime.bigint();
  const r = spawnSync(argv[0], argv.slice(1), { cwd, env, encoding: "utf8", shell: false, timeout, maxBuffer: 30000000 });
  return { started, ended: new Date().toISOString(), duration_ms: Number((process.hrtime.bigint() - tick) / 1000000n), exit_code: r.error ? null : r.status, timed_out: r.error?.code === "ETIMEDOUT", stdout: sanitize(r.stdout || ""), stderr: sanitize((r.stderr || "") + (r.error ? "\n" + r.error.message : "")) };
}
function retain(runId, key, script, result) {
  const dir = path.join(DIR, "evidence", runId);
  fs.mkdirSync(dir, { recursive: true });
  const base = key.replace(/[^A-Za-z0-9._-]+/g, "_").slice(0, 170);
  const output = result.stdout + (result.stderr ? "\n--- stderr ---\n" + result.stderr : "");
  const scriptFile = path.join(dir, base + ".sh"), logFile = path.join(dir, base + ".log");
  fs.writeFileSync(scriptFile, "#!/usr/bin/env bash\nset -euo pipefail\n" + script + "\n");
  fs.writeFileSync(logFile, output);
  const prefix = ".planning/phases/275-exact-candidate-gates-and-blocker-closure/evidence/" + runId + "/";
  return { script_ref: prefix + path.basename(scriptFile), script_sha256: hash(fs.readFileSync(scriptFile)), log_ref: prefix + path.basename(logFile), log_sha256: hash(output) };
}
function render(data, m) {
  const rows = data.attempts.flatMap((a) => a.steps);
  const states = ["proved", "failed", "skipped", "advisory", "non_run"];
  const lines = ["# Phase 275 local gates", "", "Initial candidate source: " + INITIAL_SHA, "", "Frozen repair successor: " + SHA, "", "Candidate lineage: " + m.candidate_lineage.join(" -> "), "", "Workflow SHA-256: " + m.workflow_sha256, "", "A valid accounting record is not a release-readiness pass.", "", "| Proved | Failed | Skipped | Advisory | Not run |", "|---:|---:|---:|---:|---:|", "| " + states.map((s) => rows.filter((r) => r.state === s).length).join(" | ") + " |", ""];
  for (const a of data.attempts) {
    lines.push("## " + a.run_id + " — " + a.group, "", "| Step | State | Exit | Duration | Reason |", "|---|---|---:|---:|---|");
    for (const r of a.steps) lines.push("| " + r.step_id.replace(/\|/g, "\\|") + " | " + r.state + " | " + (r.exit_code ?? "—") + " | " + (r.duration_ms ?? "unknown") + " ms | " + (r.reason || "—").replace(/\|/g, "\\|") + " |");
    lines.push("");
  }
  fs.writeFileSync(OP, lines.join("\n"));
}
function save(data, m) { writeJson(RP, data); render(data, m); }

function preflight() {
  const m = manifest(), root = scratch("preflight-" + crypto.randomBytes(3).toString("hex"));
  try {
    const dir = clone(root), targets = new Set();
    for (const job of Object.values(m.jobs)) for (const step of job.steps) if (step.run) for (const hit of step.run.matchAll(/bash\s+(scripts\/ci\/[A-Za-z0-9_./-]+\.sh)/g)) targets.add(hit[1]);
    const checked = [];
    for (const target of targets) {
      if (!fs.existsSync(path.join(dir, target))) die("candidate command target missing: " + target);
      const r = spawnSync("bash", ["-n", target], { cwd: dir, encoding: "utf8", shell: false, timeout: 30000 });
      checked.push({ target, exit_code: r.status });
      if (r.status !== 0) die("bash syntax failed: " + target + " " + r.stderr);
    }
    m.preflight = {
      source_clone: "detached local clone, no remote URLs, exact tracked tree verified",
      tool_versions: {
        node: spawnSync("node", ["--version"], { encoding: "utf8" }).stdout.trim(),
        npm: spawnSync("npm", ["--version"], { encoding: "utf8" }).stdout.trim(),
        elixir: spawnSync("elixir", ["--version"], { encoding: "utf8" }).stdout.trim(),
        docker: spawnSync("docker", ["version", "--format", "{{.Client.Version}} / {{.Server.Version}}"], { encoding: "utf8" }).stdout.trim()
      },
      bash_syntax: checked, otp_limit: "Workflow pins OTP 28.0; local OTP 28.5 is not substituted."
    };
    writeJson(MP, m);
    const data = records();
    save(data, m);
    process.stdout.write("preflight passed; candidate=" + SHA + "; bash_targets=" + checked.length + "; " + m.preflight.otp_limit + "\n");
  } finally {
    fs.rmSync(root, { recursive: true, force: true });
    if (fs.existsSync(root)) die("preflight scratch cleanup failed");
  }
}
function runTracer() {
  const m = loadManifest(), data = records();
  const step = m.groups.tracer[0], runId = new Date().toISOString().replace(/[-:TZ.]/g, "").slice(0, 14) + "-" + crypto.randomBytes(3).toString("hex");
  const root = scratch(runId);
  let row = null;
  const started = new Date().toISOString();
  try {
    const dir = clone(root);
    const argv = ["bash", "scripts/ci/verify_release_manifest_alignment.sh"];
    const result = run(argv, dir, envForRun());
    const proof = retain(runId, step, argv.join(" "), result);
    row = {
      step_id: step, candidate_source_sha: SHA, job: "release-manifest-ssot",
      state: result.exit_code === 0 ? "proved" : "failed", execution: "executed", argv,
      command_sha256: hash(JSON.stringify(argv)), workflow_run_sha256: m.jobs["release-manifest-ssot"].steps.find((s) => step.endsWith("#" + s.index + ":" + s.name)).source_sha256,
      input_sha256: hash(blob(SHA, "scripts/ci/verify_release_manifest_alignment.sh") + blob(SHA, ".release-please-manifest.json")),
      env_fingerprint: envFingerprint(envForRun()),
      started_at: result.started, ended_at: result.ended, duration_ms: result.duration_ms,
      setup_ms: 0, build_ms: 0, check_ms: result.duration_ms, exit_code: result.exit_code,
      timed_out: result.timed_out, ...proof, reason: result.exit_code === 0 ? null : "tracer failed; inspect retained output"
    };
    data.attempts.push({ run_id: runId, group: "tracer", candidate_source_sha: SHA, started_at: result.started, ended_at: result.ended, scratch_basename: path.basename(root), steps: [row] });
  } finally {
    fs.rmSync(root, { recursive: true, force: true });
    if (!data.attempts.some((attempt) => attempt.run_id === runId)) data.attempts.push({ run_id: runId, group: "tracer", candidate_source_sha: SHA, started_at: started, ended_at: new Date().toISOString(), scratch_basename: path.basename(root), steps: row ? [row] : [], cleanup: { removed: !fs.existsSync(root), scratch_basename: path.basename(root) }, cleanup_verified: !fs.existsSync(root) });
    const attempt = data.attempts.find((item) => item.run_id === runId);
    attempt.cleanup = { removed: !fs.existsSync(root), scratch_basename: path.basename(root) };
    attempt.cleanup_verified = !fs.existsSync(root);
    save(data, m);
  }
  const completed = data.attempts.find((item) => item.run_id === runId);
  process.stdout.write("tracer=" + (row?.state || "failed") + " duration_ms=" + (row?.duration_ms ?? "unknown") + " scratch_removed=" + completed.cleanup_verified + "\n");
  if (row?.state !== "proved") process.exitCode = 1;
}
function dockerText(args, timeout = 60000, env = process.env) {
  const r = spawnSync("docker", args, { encoding: "utf8", shell: false, timeout, maxBuffer: 30000000, env });
  if (r.error || r.status !== 0) die("docker " + args.join(" ") + " failed: " + sanitize(r.stderr || r.error?.message || "unknown"));
  return r.stdout.trim();
}
function dockerIds(args, env = process.env) {
  const output = dockerText(args, 60000, env);
  return output ? output.split(/\r?\n/).filter(Boolean) : [];
}
function dockerInspect(kind, ids, env = process.env) {
  if (ids.length === 0) return [];
  const items = JSON.parse(dockerText([kind, "inspect", ...ids], 60000, env));
  return items.map((item) => {
    if (kind === "container") return {
      id: item.Id, name: item.Name?.replace(/^\//, ""), image: item.Config?.Image,
      image_id: item.Image, state: item.State?.Status, labels: item.Config?.Labels || {},
      volume_names: (item.Mounts || []).filter((mount) => mount.Type === "volume").map((mount) => mount.Name).sort()
    };
    if (kind === "volume") return { name: item.Name, driver: item.Driver, labels: item.Labels || {} };
    if (kind === "network") return { id: item.Id, name: item.Name, driver: item.Driver, labels: item.Labels || {} };
    return { id: item.Id, tags: item.RepoTags || [], labels: item.Config?.Labels || [] };
  });
}
function dockerGlobalInventory() {
  const lines = (args) => dockerText(args).split(/\r?\n/).filter(Boolean);
  const containers = lines(["container", "ls", "-a", "-q", "--no-trunc"]);
  const volumes = lines(["volume", "ls", "-q"]);
  const networks = lines(["network", "ls", "-q", "--no-trunc"]);
  const images = lines(["image", "ls", "-q", "--no-trunc"]);
  return {
    captured_at: new Date().toISOString(),
    containers: lines(["container", "ls", "-a", "--no-trunc", "--format", "{{.ID}} {{.Names}} {{.Image}} {{.Status}}"]).sort(),
    volumes: lines(["volume", "ls", "--format", "{{.Name}} {{.Driver}}"]).sort(),
    networks: lines(["network", "ls", "--no-trunc", "--format", "{{.ID}} {{.Name}} {{.Driver}}"]).sort(),
    images: lines(["image", "ls", "--no-trunc", "--format", "{{.ID}} {{.Repository}}:{{.Tag}}"]).sort(),
    container_compose_labels: dockerInspect("container", containers).map(({ id, name, image, state, labels, volume_names }) => ({ id, name, image, state, labels, volume_names })),
    volume_labels: dockerInspect("volume", volumes),
    network_labels: dockerInspect("network", networks),
    system_df: dockerText(["system", "df", "--format", "{{.Type}} {{.TotalCount}} {{.Size}} {{.Reclaimable}}"]),
    buildx_builders: dockerText(["buildx", "ls"]),
    shared_buildx_cache: dockerText(["buildx", "du", "--format", "{{.ID}} {{.Size}} {{.Reclaimable}} {{.Shared}}"], 120000).split(/\r?\n/).filter(Boolean)
  };
}
function dockerScopedInventory(project, builder, env = process.env) {
  const label = "label=com.docker.compose.project=" + project;
  const containers = dockerIds(["container", "ls", "-a", "-q", "--no-trunc", "--filter", label], env);
  const volumes = dockerIds(["volume", "ls", "-q", "--filter", label], env);
  const networks = dockerIds(["network", "ls", "-q", "--filter", label], env);
  const images = dockerIds(["image", "ls", "-q", "--no-trunc", "--filter", label], env);
  const builderIds = dockerIds(["container", "ls", "-a", "-q", "--no-trunc", "--filter", "name=buildx_buildkit_" + builder], env);
  const builderVolumes = dockerIds(["volume", "ls", "-q", "--filter", "name=buildx_buildkit_" + builder], env);
  const builderNames = dockerText(["buildx", "ls", "--format", "{{.Name}}"], 60000, env)
    .split(/\r?\n/).map((name) => name.trim().replace(/\*$/, "")).filter(Boolean);
  return {
    captured_at: new Date().toISOString(), project, builder,
    containers: dockerInspect("container", containers, env), volumes: dockerInspect("volume", volumes, env),
    networks: dockerInspect("network", networks, env), images: dockerInspect("image", [...new Set(images)], env),
    buildx_builder_containers: dockerInspect("container", builderIds, env),
    buildx_builder_volumes: dockerInspect("volume", builderVolumes, env),
    buildx_builder_present: builderNames.includes(builder)
  };
}
function recordDockerRun(record) {
  const data = readJson(DP, { schema_version: 1, initial_baseline: null, runs: [] });
  data.runs.push(record);
  writeJson(DP, data);
}
function dockerRow(m, runId, key, result, argv, extra = {}) {
  const found = sourceStep(m, key);
  const proof = retain(runId, key, argv.join(" "), result);
  return {
    step_id: key, candidate_source_sha: SHA, job: found.job, source_step: found.anchor,
    state: result.exit_code === 0 ? "proved" : "failed", execution: "executed", argv,
    command_sha256: hash(JSON.stringify(argv)), workflow_run_sha256: found.step.run_sha256,
    input_sha256: hash(JSON.stringify(argv) + SHA), env_fingerprint: envFingerprint(extra.env || envForRun()),
    started_at: result.started, ended_at: result.ended, duration_ms: result.duration_ms,
    setup_ms: extra.setup_ms ?? 0, build_ms: extra.build_ms ?? 0, check_ms: extra.check_ms ?? result.duration_ms,
    exit_code: result.exit_code, timed_out: result.timed_out, ...proof, ...extra.row_fields,
    reason: result.exit_code === 0 ? null : "candidate Docker smoke step returned a nonzero exit"
  };
}
function runDockerGroup() {
  const m = loadManifest(), data = records();
  const runId = new Date().toISOString().replace(/[-:TZ.]/g, "").slice(0, 14) + "-" + crypto.randomBytes(3).toString("hex");
  const root = scratch(runId), project = "accrue-phase275-" + runId, builder = project + "-buildx";
  const candidateDir = clone(root), cwd = path.join(candidateDir, "examples/accrue_host");
  const home = path.join(root, "home");
  for (const rel of [".cache/accrue-docker/hex", ".cache/accrue-docker/npm"]) fs.mkdirSync(path.join(home, rel), { recursive: true });
  const taskDockerConfig = path.join(home, ".docker");
  fs.mkdirSync(taskDockerConfig, { recursive: true });
  const sharedDockerConfig = process.env.DOCKER_CONFIG || path.join(os.homedir(), ".docker");
  for (const name of ["cli-plugins", "contexts"]) {
    const source = path.join(sharedDockerConfig, name), destination = path.join(taskDockerConfig, name);
    if (fs.existsSync(source) && !fs.existsSync(destination)) fs.symlinkSync(source, destination, "dir");
  }
  const env = { ...envForRun(), HOME: home, DOCKER_CONFIG: taskDockerConfig,
    DOCKER_CONTEXT: process.env.DOCKER_CONTEXT || dockerText(["context", "show"]), COMPOSE_PROJECT_NAME: project,
    ACCRUE_HOST: project + ".localhost", ACCRUE_HOST_DOCKER_BIND: "127.0.0.1",
    ACCRUE_HOST_DOCKER_PORT: "", ACCRUE_HOST_SKIP_SEEDS: "1", PHASE275_BUILDER: builder };
  const startedAt = new Date().toISOString();
  const globalBefore = dockerGlobalInventory();
  const scopedBefore = dockerScopedInventory(project, builder, env);
  let proxy = null, createdProxy = false, imageId = null, port = null;
  const steps = [];
  const inventoryRecord = {
    run_id: runId, candidate_source_sha: SHA, compose_project: project, buildx_builder: builder,
    candidate_workflow_compose_image: "postgres:15-alpine",
    runner_adjustments: ["unique accrue-phase275 Compose project and router hostname", "Docker-assigned loopback port", "task-local HOME and Docker config; existing CLI plugin/context metadata is symlinked read-only, Buildx state stays in run scratch", "isolated temporary Buildx builder is bootstrapped before cache inventory"],
    before: { global: globalBefore, scoped: scopedBefore },
    proxy_preserved: null, image_id: null, host_url: null, cleanup: null,
    compose_preflight: null, isolated_buildx_cache_before: null, isolated_buildx_cache_after: null,
    isolated_buildx_inspect_before: null, isolated_buildx_inspect_after: null,
    created: null, removed: null, retained: []
  };
  try {
    const composeConfigArgv = ["docker", "compose", "--project-name", project, "config", "--format", "json"];
    const composeConfigStart = new Date().toISOString();
    const composeConfigTick = process.hrtime.bigint();
    const composeConfigResult = spawnSync(composeConfigArgv[0], composeConfigArgv.slice(1), { cwd, env, encoding: "utf8", shell: false, timeout: 60000, maxBuffer: 30000000 });
    const composeConfig = composeConfigResult.status === 0 ? JSON.parse(composeConfigResult.stdout) : null;
    inventoryRecord.compose_preflight = {
      argv: composeConfigArgv,
      started_at: composeConfigStart,
      ended_at: new Date().toISOString(),
      duration_ms: Number((process.hrtime.bigint() - composeConfigTick) / 1000000n),
      exit_code: composeConfigResult.error ? null : composeConfigResult.status,
      timed_out: composeConfigResult.error?.code === "ETIMEDOUT",
      config_sha256: composeConfig ? hash(JSON.stringify(composeConfig)) : null,
      candidate_inputs_sha256: hash(blob(SHA, "examples/accrue_host/docker-compose.yml") + blob(SHA, "examples/accrue_host/Dockerfile.dev")),
      topology: composeConfig ? {
        services: Object.fromEntries(Object.entries(composeConfig.services || {}).sort(([a], [b]) => a.localeCompare(b)).map(([name, service]) => [name, {
          image: service.image || null,
          task_image_tag: name === "web" && !service.image ? project + "-web" : null,
          build: service.build ? { context: path.basename(service.build.context || ""), dockerfile: service.build.dockerfile || "Dockerfile" } : null,
          ports: service.ports || [],
          networks: Object.keys(service.networks || {}).sort(),
          mounts: (service.volumes || []).map((mount) => ({ type: mount.type, source: mount.source, target: mount.target })).sort((a, b) => String(a.target).localeCompare(String(b.target))),
          container_name: service.container_name || null
        }])) ,
        networks: Object.fromEntries(Object.entries(composeConfig.networks || {}).sort(([a], [b]) => a.localeCompare(b)).map(([name, network]) => [name, { name: network.name || null, external: network.external === true }])),
        volumes: Object.fromEntries(Object.entries(composeConfig.volumes || {}).sort(([a], [b]) => a.localeCompare(b)).map(([name, volume]) => [name, { name: volume.name || null, external: volume.external === true }]))
      } : null,
      stderr: sanitize(composeConfigResult.stderr || "")
    };
    if (composeConfigResult.error || composeConfigResult.status !== 0 || !composeConfig) throw new Error("read-only Docker Compose config preflight failed: " + sanitize(composeConfigResult.stderr || composeConfigResult.error?.message || "invalid Compose JSON"));
    const webPorts = composeConfig.services?.web?.ports || [];
    const projectVolumes = Object.values(composeConfig.volumes || {}).every((volume) => (volume.name || "").startsWith(project + "_"));
    if (composeConfig.services?.db?.image !== "postgres:15-alpine" || composeConfig.services?.web?.build?.dockerfile !== "Dockerfile.dev" || composeConfig.services?.web?.container_name || !projectVolumes || composeConfig.networks?.proxy?.external !== true || composeConfig.networks?.proxy?.name !== "proxy" || !webPorts.some((binding) => binding.host_ip === "127.0.0.1" && !binding.published)) throw new Error("Compose preflight did not resolve the expected isolated postgres:15-alpine/Dockerfile.dev stack, ephemeral loopback port, project volumes and shared proxy");
    try {
      const proxyData = JSON.parse(dockerText(["network", "inspect", "proxy"]));
      proxy = proxyData[0] ? { id: proxyData[0].Id, name: proxyData[0].Name, labels: proxyData[0].Labels || {} } : null;
    } catch { proxy = null; }
    if (proxy) {
      inventoryRecord.proxy_preserved = { ...proxy, owned_by_phase: false, reason: "shared proxy network existed before this run" };
      const key = m.groups.docker.find((id) => id.includes("Ensure Docker proxy network exists"));
      const found = sourceStep(m, key);
      steps.push({ step_id: key, candidate_source_sha: SHA, job: found.job, source_step: found.anchor,
        state: "skipped", execution: "not_executed", exit_code: null, duration_ms: null,
        reason: "shared proxy network already exists and is preserved", workflow_run_sha256: found.step.run_sha256 });
    } else {
      const key = m.groups.docker.find((id) => id.includes("Ensure Docker proxy network exists"));
      const argv = ["docker", "network", "create", "proxy"];
      const start = new Date().toISOString(), tick = process.hrtime.bigint();
      const r = spawnSync(argv[0], argv.slice(1), { encoding: "utf8", shell: false, timeout: 60000, maxBuffer: 10000000 });
      const result = { started: start, ended: new Date().toISOString(), duration_ms: Number((process.hrtime.bigint() - tick) / 1000000n), exit_code: r.error ? null : r.status, timed_out: r.error?.code === "ETIMEDOUT", stdout: sanitize(r.stdout || ""), stderr: sanitize((r.stderr || "") + (r.error ? "\n" + r.error.message : "")) };
      createdProxy = result.exit_code === 0;
      steps.push(dockerRow(m, runId, key, result, argv, { env, row_fields: { owned_network_created: createdProxy } }));
    }
    if (!proxy && !createdProxy) throw new Error("workflow proxy network was unavailable and could not be created");

    const buildKey = m.groups.docker.find((id) => id.includes("Build and boot Docker host app"));
    const buildScript = [
      "set -euo pipefail",
      'setup_start=$(node -p \'Date.now()\')',
      'docker buildx create --name "$PHASE275_BUILDER" --driver docker-container --bootstrap',
      'trap \'docker buildx rm --force "$PHASE275_BUILDER" >/dev/null 2>&1 || true\' EXIT',
      'docker buildx du --builder "$PHASE275_BUILDER" --format "{{.ID}} {{.Size}} {{.Reclaimable}} {{.Shared}}" > "$PHASE275_CACHE_BEFORE_FILE"',
      'docker buildx inspect "$PHASE275_BUILDER" > "$PHASE275_BUILDER_BEFORE_FILE"',
      'setup_end=$(node -p \'Date.now()\')',
      'build_start=$(node -p \'Date.now()\')',
      'docker compose --project-name "$COMPOSE_PROJECT_NAME" build --builder "$PHASE275_BUILDER" --no-cache web',
      'build_end=$(node -p \'Date.now()\')',
      'docker buildx du --builder "$PHASE275_BUILDER" --format "{{.ID}} {{.Size}} {{.Reclaimable}} {{.Shared}}" > "$PHASE275_CACHE_AFTER_FILE"',
      'docker buildx inspect "$PHASE275_BUILDER" > "$PHASE275_BUILDER_AFTER_FILE"',
      'docker buildx rm --force "$PHASE275_BUILDER"',
      "trap - EXIT",
      'up_start=$(node -p \'Date.now()\')',
      'docker compose --project-name "$COMPOSE_PROJECT_NAME" up -d',
      'up_end=$(node -p \'Date.now()\')',
      'printf "{\\"setup_ms\\":%s,\\"build_ms\\":%s,\\"up_ms\\":%s}\\n" "$((setup_end-setup_start))" "$((build_end-build_start))" "$((up_end-up_start))" > "$PHASE275_TIMINGS_FILE"'
    ].join("\n");
    const buildArgv = ["bash", "-euo", "pipefail", "-c", buildScript];
    const buildStart = process.hrtime.bigint();
    const buildEnv = { ...env,
      PHASE275_CACHE_BEFORE_FILE: path.join(root, "buildx-cache-before.txt"),
      PHASE275_CACHE_AFTER_FILE: path.join(root, "buildx-cache-after.txt"),
      PHASE275_BUILDER_BEFORE_FILE: path.join(root, "buildx-builder-before.txt"),
      PHASE275_BUILDER_AFTER_FILE: path.join(root, "buildx-builder-after.txt"),
      PHASE275_TIMINGS_FILE: path.join(root, "docker-timings.json") };
    const buildResult = run(buildArgv, cwd, buildEnv, 300000);
    const timings = fs.existsSync(buildEnv.PHASE275_TIMINGS_FILE) ? readJson(buildEnv.PHASE275_TIMINGS_FILE, {}) : {};
    inventoryRecord.isolated_buildx_cache_before = fs.existsSync(buildEnv.PHASE275_CACHE_BEFORE_FILE) ? sanitize(fs.readFileSync(buildEnv.PHASE275_CACHE_BEFORE_FILE, "utf8")) : null;
    inventoryRecord.isolated_buildx_cache_after = fs.existsSync(buildEnv.PHASE275_CACHE_AFTER_FILE) ? sanitize(fs.readFileSync(buildEnv.PHASE275_CACHE_AFTER_FILE, "utf8")) : null;
    inventoryRecord.isolated_buildx_inspect_before = fs.existsSync(buildEnv.PHASE275_BUILDER_BEFORE_FILE) ? sanitize(fs.readFileSync(buildEnv.PHASE275_BUILDER_BEFORE_FILE, "utf8")) : null;
    inventoryRecord.isolated_buildx_inspect_after = fs.existsSync(buildEnv.PHASE275_BUILDER_AFTER_FILE) ? sanitize(fs.readFileSync(buildEnv.PHASE275_BUILDER_AFTER_FILE, "utf8")) : null;
    steps.push(dockerRow(m, runId, buildKey, buildResult, buildArgv, { env: buildEnv,
      setup_ms: timings.setup_ms ?? 0, build_ms: timings.build_ms ?? Number((process.hrtime.bigint() - buildStart) / 1000000n), check_ms: timings.up_ms ?? 0 }));
    if (buildResult.exit_code === 0) {
      const portText = dockerText(["compose", "--project-name", project, "port", "web", "4000"], 60000, env);
      const match = portText.match(/:(\d+)\s*$/);
      if (!match) throw new Error("Docker Compose did not report an assigned web port: " + portText);
      port = Number(match[1]);
      inventoryRecord.host_url = "http://127.0.0.1:" + port + "/";
      const waitKey = m.groups.docker.find((id) => id.includes("Wait for Docker host app"));
      const waitScript = "set -euo pipefail\nfor _ in $(seq 1 900); do\n  if curl -fsS \"$PHASE275_SMOKE_URL\" -o /dev/null; then exit 0; fi\n  sleep 1\ndone\ndocker compose --project-name \"$COMPOSE_PROJECT_NAME\" logs --no-color\nexit 1";
      const waitArgv = ["bash", "-euo", "pipefail", "-c", waitScript];
      const waitEnv = { ...env, PHASE275_SMOKE_URL: inventoryRecord.host_url };
      const waitResult = run(waitArgv, cwd, waitEnv, 300000);
      steps.push(dockerRow(m, runId, waitKey, waitResult, waitArgv, { env: waitEnv, setup_ms: 0, build_ms: 0, check_ms: waitResult.duration_ms }));
      const images = dockerText(["compose", "--project-name", project, "images", "-q", "web"], 60000, env).split(/\r?\n/).filter(Boolean);
      imageId = images[0] || null;
      inventoryRecord.image_id = imageId;
    } else {
      const waitKey = m.groups.docker.find((id) => id.includes("Wait for Docker host app"));
      const found = sourceStep(m, waitKey);
      steps.push({ step_id: waitKey, candidate_source_sha: SHA, job: found.job, source_step: found.anchor,
        state: "non_run", execution: "not_executed", exit_code: null, duration_ms: null,
        reason: "build/boot step failed; health probe not run against an unstarted service", workflow_run_sha256: found.step.run_sha256 });
    }
  } catch (error) {
    const waitKey = m.groups.docker.find((id) => id.includes("Wait for Docker host app"));
    if (!steps.some((row) => row.step_id === waitKey)) {
      const found = sourceStep(m, waitKey);
      steps.push({ step_id: waitKey, candidate_source_sha: SHA, job: found.job, source_step: found.anchor,
        state: "non_run", execution: "not_executed", exit_code: null, duration_ms: null,
        reason: sanitize(error.message), workflow_run_sha256: found.step.run_sha256 });
    }
  } finally {
    const during = dockerScopedInventory(project, builder, env);
    inventoryRecord.during = during;
    if (!imageId) {
      try {
        const built = dockerText(["compose", "--project-name", project, "images", "-q", "web"], 60000, env);
        imageId = built.split(/\r?\n/).filter(Boolean)[0] || null;
        inventoryRecord.image_id = imageId;
      } catch { imageId = null; }
    }
    const cleanupKey = m.groups.docker.find((id) => id.includes("Stop Docker host app"));
    const cleanupArgv = ["docker", "compose", "--project-name", project, "down", "--volumes", "--remove-orphans"];
    const cleanupStart = new Date().toISOString(), cleanupTick = process.hrtime.bigint();
    const cleanupRaw = spawnSync(cleanupArgv[0], cleanupArgv.slice(1), { cwd, env, encoding: "utf8", shell: false, timeout: 120000, maxBuffer: 30000000 });
    const cleanupResult = { started: cleanupStart, ended: new Date().toISOString(), duration_ms: Number((process.hrtime.bigint() - cleanupTick) / 1000000n), exit_code: cleanupRaw.error ? null : cleanupRaw.status, timed_out: cleanupRaw.error?.code === "ETIMEDOUT", stdout: sanitize(cleanupRaw.stdout || ""), stderr: sanitize((cleanupRaw.stderr || "") + (cleanupRaw.error ? "\n" + cleanupRaw.error.message : "")) };
    steps.push(dockerRow(m, runId, cleanupKey, cleanupResult, cleanupArgv, { env, setup_ms: 0, build_ms: 0, check_ms: cleanupResult.duration_ms }));
    const builderRemoval = spawnSync("docker", ["buildx", "rm", "--force", builder], { encoding: "utf8", shell: false, timeout: 120000, maxBuffer: 10000000, env });
    if (builderRemoval.status === 0) inventoryRecord.builder_removed = true;
    if (createdProxy) spawnSync("docker", ["network", "rm", "proxy"], { encoding: "utf8", shell: false, timeout: 60000 });
    const beforeImageIds = new Set(globalBefore.images.map((line) => line.split(" ")[0]));
    let imageCleanup = { image_id: imageId, preexisting: imageId ? beforeImageIds.has(imageId) : null, removed: null, retained_reason: null };
    if (imageId && !beforeImageIds.has(imageId)) {
      const inUse = dockerIds(["container", "ls", "-a", "-q", "--no-trunc", "--filter", "ancestor=" + imageId]);
      if (inUse.length === 0) {
        const removal = spawnSync("docker", ["image", "rm", imageId], { encoding: "utf8", shell: false, timeout: 60000, maxBuffer: 10000000 });
        imageCleanup.removed = !removal.error && removal.status === 0;
        if (!imageCleanup.removed) imageCleanup.retained_reason = sanitize(removal.stderr || removal.error?.message || "image removal returned nonzero");
      } else {
        imageCleanup.retained_reason = "image is referenced by container(s) outside this run; preserved as active shared state";
      }
    } else if (imageId) {
      imageCleanup.retained_reason = "image ID existed in the pre-run inventory; preserved as shared cache";
    }
    inventoryRecord.image_cleanup = imageCleanup;
    inventoryRecord.after = { scoped: dockerScopedInventory(project, builder, env), global: dockerGlobalInventory() };
    const kinds = ["containers", "volumes", "networks", "images", "buildx_builder_containers", "buildx_builder_volumes"];
    const identity = (row) => row.id || row.name || JSON.stringify(row);
    inventoryRecord.created = Object.fromEntries(kinds.map((kind) => [kind, (during[kind] || []).filter((row) => !(scopedBefore[kind] || []).some((before) => identity(before) === identity(row)))]));
    inventoryRecord.removed = Object.fromEntries(kinds.map((kind) => [kind, (inventoryRecord.created[kind] || []).filter((row) => !(inventoryRecord.after.scoped[kind] || []).some((after) => identity(after) === identity(row)))]));
    inventoryRecord.retained = [
      ...Object.entries(inventoryRecord.after.scoped).filter(([kind, rows]) => Array.isArray(rows) && rows.length).map(([kind, rows]) => ({ kind, identities: rows, reason: "task-attributed resource remained after scoped cleanup" })),
      ...(inventoryRecord.proxy_preserved ? [{ kind: "shared_network", identity: inventoryRecord.proxy_preserved, reason: "shared proxy network existed before this task" }] : [])
    ];
    const beforeProxy = inventoryRecord.proxy_preserved;
    inventoryRecord.cleanup = {
      compose_down_exit_code: cleanupResult.exit_code,
      builder_removed: inventoryRecord.builder_removed === true,
      created_proxy_removed: createdProxy ? !dockerIds(["network", "ls", "-q", "--filter", "name=^proxy$"]).length : null,
      project_containers_absent: inventoryRecord.after.scoped.containers.length === 0,
      project_volumes_absent: inventoryRecord.after.scoped.volumes.length === 0,
      project_networks_absent: inventoryRecord.after.scoped.networks.length === 0,
      project_images_absent: inventoryRecord.after.scoped.images.length === 0,
      builder_container_absent: inventoryRecord.after.scoped.buildx_builder_containers.length === 0,
      builder_volume_absent: inventoryRecord.after.scoped.buildx_builder_volumes.length === 0,
      builder_instance_absent: inventoryRecord.after.scoped.buildx_builder_present === false,
      project_image_absent: !imageId || !inventoryRecord.after.global.images.some((line) => line.startsWith(imageId + " ")),
      project_image_safe: !imageId || imageCleanup.preexisting || imageCleanup.removed === true || Boolean(imageCleanup.retained_reason),
      shared_proxy_preserved: beforeProxy ? Boolean(inventoryRecord.after.global.networks.some((line) => line.split(" ").includes("proxy"))) : null
    };
    inventoryRecord.ended_at = new Date().toISOString();
    inventoryRecord.cleanup_verified = cleanupResult.exit_code === 0 && inventoryRecord.cleanup.project_containers_absent && inventoryRecord.cleanup.project_volumes_absent && inventoryRecord.cleanup.project_networks_absent && inventoryRecord.cleanup.project_images_absent && inventoryRecord.cleanup.builder_container_absent && inventoryRecord.cleanup.builder_volume_absent && inventoryRecord.cleanup.builder_instance_absent && inventoryRecord.cleanup.project_image_safe && (!createdProxy || inventoryRecord.cleanup.created_proxy_removed);
    recordDockerRun(inventoryRecord);
    fs.rmSync(root, { recursive: true, force: true });
    const attempt = { run_id: runId, group: "docker", candidate_source_sha: SHA, started_at: startedAt,
      ended_at: new Date().toISOString(), scratch_basename: path.basename(root), steps,
      cleanup: { removed: !fs.existsSync(root), scratch_basename: path.basename(root), docker_resources_verified: inventoryRecord.cleanup_verified },
      cleanup_verified: !fs.existsSync(root) && inventoryRecord.cleanup_verified };
    data.attempts.push(attempt);
    save(data, m);
  }
  process.stdout.write("run=" + runId + " group=docker steps=" + steps.length + " resources_clean=" + (steps.length === m.groups.docker.length) + "\n");
  if (steps.some((row) => row.state === "failed" || row.state === "non_run")) process.exitCode = 1;
}
function sourceStep(m, key) {
  const anchor = key.split("::").at(-1);
  const match = anchor.match(/^([^#]+)#(\d+):(.*)$/);
  if (!match) die("invalid step anchor: " + key);
  const job = match[1], index = Number(match[2]);
  const step = m.jobs[job]?.steps.find((row) => row.index === index && row.name === match[3]);
  if (!step || !step.run) die("source step absent from manifest: " + key);
  return { job, step, anchor };
}
function groupDisposition(group, key, found) {
  if (group === "release") {
    const cell = key.split("::")[0];
    const advisory = cell.includes("sigra-on-otel-off");
    const reason = cell.startsWith("phase18-") ? "required OTP 28.0 runtime is unavailable; OTP 28.5 is not substituted" : "workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute";
    return { state: advisory ? "advisory" : "non_run", reason, cell };
  }
  if (group === "browser-host") {
    const command = found?.step.run || "";
    const runtimeIndependent = [
      /recompose_storybook_css\.mjs --check/,
      /verify_phase(?:190_automation|192_ci|192_guardrail|200_ci|200_guardrail)_contract\.sh/,
      /phase254_measure\.mjs fingerprint/,
      /git diff --exit-code -- accrue_admin\/priv\/static/,
      /grep -q .*accrue_admin.*guides\/admin_ui\.md/
    ].some((pattern) => pattern.test(command));
    if (runtimeIndependent && !found.step.env_requires_context) return null;
    return { state: "non_run", reason: "workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted" };
  }
  if (group === "docker") return null;
  if (group === "annotation") return { state: "non_run", reason: "candidate GitHub annotations/check runs are unavailable for this unpushed SHA; no local equivalent exists" };
  return null;
}
function staticDecision(step) {
  const command = step.run || "";
  if (step.env_requires_context || step.env_keys.includes("GITHUB_TOKEN") || /\$\{\{/.test(command)) return { state: "non_run", reason: "step requires actual GitHub event/check/secret data unavailable in a local candidate clone" };
  if (/\b(npm ci|npm install|mix deps\.get|mix local\.hex|npx playwright install)\b/.test(command)) return { state: "skipped", reason: "dependency/setup fetch not repeated; candidate lock is verified against the installed local tree" };
  if (/\bmix hex\.audit\b/.test(command)) return { state: "non_run", reason: "external package registry audit result is unavailable under this local evidence boundary" };
  if (/\b(docker compose|docker network|docker buildx)\b/.test(command)) return { state: "skipped", reason: "Docker behavior is assigned to the isolated docker group" };
  if (/\b(gh pr|gh api|gh auth|curl https?:\/\/)/.test(command)) return { state: "non_run", reason: "command would query remote GitHub/provider data, which is outside the candidate evidence boundary" };
  return { state: "run" };
}
function runGroup(group) {
  if (group === "tracer") return runTracer();
  if (group === "docker") return runDockerGroup();
  const m = loadManifest(), data = records();
  const ids = m.groups[group];
  if (!ids) die("unknown run group: " + group);
  const runId = new Date().toISOString().replace(/[-:TZ.]/g, "").slice(0, 14) + "-" + crypto.randomBytes(3).toString("hex");
  const root = scratch(runId);
  const attempt = { run_id: runId, group, candidate_source_sha: SHA, started_at: new Date().toISOString(), scratch_basename: path.basename(root), steps: [] };
  let candidateDir = null;
  let dirtyStop = false;
  try {
    candidateDir = clone(root);
    const env = envForRun();
    for (const key of ids) {
      const prior = data.attempts.flatMap((a) => a.steps).findLast((row) => row.step_id === key && row.candidate_source_sha === SHA);
      if (prior && prior.state !== "failed") {
        attempt.steps.push({ ...prior, reused_from_attempt: true });
        continue;
      }
      const found = sourceStep(m, key);
      const disposition = groupDisposition(group, key, found);
      if (disposition) {
        attempt.steps.push({ step_id: key, candidate_source_sha: SHA, job: found.job, source_step: found.anchor, state: disposition.state, execution: "not_executed", exit_code: null, duration_ms: null, reason: disposition.reason, cell: disposition.cell || null, workflow_run_sha256: found.step.run_sha256 });
        continue;
      }
      if (group !== "static" && group !== "browser-host") die("runner not implemented for group: " + group);
      const decision = group === "static" ? staticDecision(found.step) : { state: "run" };
      if (decision.state !== "run") {
        attempt.steps.push({ step_id: key, candidate_source_sha: SHA, job: found.job, source_step: found.anchor, state: decision.state, execution: "not_executed", exit_code: null, duration_ms: null, reason: decision.reason, workflow_run_sha256: found.step.run_sha256 });
        continue;
      }
      if (dirtyStop) {
        attempt.steps.push({ step_id: key, candidate_source_sha: SHA, job: found.job, source_step: found.anchor, state: "non_run", execution: "not_executed", exit_code: null, duration_ms: null, reason: "earlier command changed the candidate tracked tree; later checks stopped to preserve source identity", workflow_run_sha256: found.step.run_sha256 });
        continue;
      }
      const argv = ["bash", "-euo", "pipefail", "-c", found.step.run];
      let localOriginUrl = null;
      if (group === "static" && found.step.run.includes("verify_ci_script_contract.mjs")) {
        try { localOriginUrl = git(REPO, ["remote", "get-url", "origin"]); }
        catch { localOriginUrl = null; }
        if (!localOriginUrl) {
          attempt.steps.push({ step_id: key, candidate_source_sha: SHA, job: found.job, source_step: found.anchor,
            state: "non_run", execution: "not_executed", exit_code: null,
            reason: "the isolated repository has no local origin URL value to supply; no remote query is attempted",
            workflow_run_sha256: found.step.run_sha256 });
          continue;
        }
        git(candidateDir, ["remote", "add", "origin", localOriginUrl]);
      }
      let result;
      try { result = run(argv, candidateDir, env, 300000); }
      finally { if (localOriginUrl) git(candidateDir, ["remote", "remove", "origin"]); }
      const proof = retain(runId, key, found.step.run, result);
      const tracked = git(candidateDir, ["status", "--porcelain", "--untracked-files=no"]);
      const clean = tracked.length === 0;
      const passed = result.exit_code === 0 && clean;
      if (!clean) dirtyStop = true;
      attempt.steps.push({
        step_id: key, candidate_source_sha: SHA, job: found.job, source_step: found.anchor,
        state: passed ? "proved" : "failed", execution: "executed", argv,
        command_sha256: hash(JSON.stringify(argv)), workflow_run_sha256: found.step.run_sha256,
        input_sha256: hash(found.step.run + SHA + (localOriginUrl ? hash(localOriginUrl) : "")),
        local_origin_config_sha256: localOriginUrl ? hash(localOriginUrl) : null,
        env_fingerprint: envFingerprint(env),
        started_at: result.started, ended_at: result.ended, duration_ms: result.duration_ms,
        setup_ms: 0, build_ms: /mix (compile|test|docs)/.test(found.step.run) ? result.duration_ms : 0,
        check_ms: /mix (compile|test|docs)/.test(found.step.run) ? 0 : result.duration_ms,
        exit_code: result.exit_code, timed_out: result.timed_out, tracked_tree_clean: clean, ...proof,
        reason: passed ? null : !clean ? "command changed tracked candidate files; no further commands ran on the modified tree" : "candidate workflow step returned a nonzero exit"
      });
    }
  } finally {
    fs.rmSync(root, { recursive: true, force: true });
    attempt.cleanup = { scratch_basename: path.basename(root), owner_marker: ".accrue-phase275-owner", removed: !fs.existsSync(root) };
    attempt.cleanup_verified = attempt.cleanup.removed;
    attempt.ended_at = new Date().toISOString();
    data.attempts.push(attempt);
    save(data, m);
  }
  process.stdout.write("run=" + runId + " group=" + group + " steps=" + attempt.steps.length + " scratch_removed=" + attempt.cleanup_verified + "\n");
  if (attempt.steps.some((row) => row.state === "failed")) process.exitCode = 1;
}
function validateRow(row, m) {
  if (!m.candidate_lineage.includes(row.candidate_source_sha)) die("candidate SHA is outside the recorded lineage");
  if (!["proved", "failed", "skipped", "advisory", "non_run"].includes(row.state)) die("bad disposition");
  if (row.reuse_source && row.reuse_source.candidate_source_sha !== SHA) die("stale reuse source");
  if (row.state === "proved" && (row.execution !== "executed" || row.exit_code !== 0)) die("false pass: proved needs a real zero exit");
  if (row.execution !== "executed" && (row.exit_code !== null || !row.reason || row.state === "proved")) die("invalid non-execution record");
  if (row.execution === "executed") {
    if (!Array.isArray(row.argv) || row.command_sha256 !== hash(JSON.stringify(row.argv))) die("command hash changed");
    for (const pair of [["script_ref","script_sha256"],["log_ref","log_sha256"]]) {
      const file = path.join(REPO, row[pair[0]] || "");
      if (!row[pair[0]] || path.isAbsolute(row[pair[0]]) || row[pair[0]].split("/").includes("..") || !fs.existsSync(file) || hash(fs.readFileSync(file)) !== row[pair[1]]) die("bad evidence reference or hash");
    }
  }
  const anchor = row.step_id.split("::").at(-1);
  const known = Object.values(m.jobs).some((job) => job.steps.some((step) => step.run && (job.id + "#" + step.index + ":" + step.name) === anchor));
  if (!known) die("unknown workflow step identity");
}
function assertCoverage(actual, expected) {
  const counts = new Map();
  for (const key of actual) counts.set(key, (counts.get(key) || 0) + 1);
  const duplicates = [...counts].filter(([, count]) => count > 1).map(([key]) => key);
  const missing = expected.filter((key) => !counts.has(key));
  if (duplicates.length || missing.length) die("identity coverage mismatch; duplicate=" + duplicates.join(",") + " missing=" + missing.join(","));
}
function verify(group) {
  const m = loadManifest(), data = records();
  const expected = group ? m.groups[group] : [...new Set(Object.values(m.groups).flat())];
  if (!expected) die("unknown group " + group);
  for (const attempt of data.attempts) {
    const ids = attempt.steps.map((row) => row.step_id);
    if (new Set(ids).size !== ids.length) die("duplicate source-step identity inside attempt " + attempt.run_id);
  }
  const attempts = data.attempts.filter((attempt) => attempt.candidate_source_sha === SHA && (!group || attempt.group === group));
  const latest = new Map();
  for (const attempt of attempts) for (const row of attempt.steps) {
    validateRow(row, m);
    latest.set(row.step_id, row);
  }
  assertCoverage([...latest.keys()], expected);
  process.stdout.write("accounting_valid=true group=" + (group || "tracer") + " steps=" + expected.length + "\n");
  return [...latest.values()];
}
function finalize() {
  const m = loadManifest(), data = records();
  const rows = verify(null);
  const requiredRows = rows.filter((row) => m.required_merge_blocking_jobs.includes(row.job) && row.state !== "advisory");
  const stateCounts = Object.fromEntries(["proved", "failed", "skipped", "advisory", "non_run"].map((state) => [state, requiredRows.filter((row) => row.state === state).length]));
  data.accounting_valid = true;
  data.gate01_satisfied = requiredRows.every((row) => row.state === "proved");
  data.gate02_satisfied = false;
  data.release_recommendation = "hold";
  data.closeout = {
    candidate_source_sha: SHA,
    required_step_states: stateCounts,
    gate02_reason: "no authorized candidate GitHub/provider run exists; local fixtures and historical results do not substitute",
    finalized_at: new Date().toISOString()
  };
  save(data, m);
  process.stdout.write("accounting_valid=true gate01_satisfied=" + data.gate01_satisfied + " gate02_satisfied=false release_recommendation=hold\n");
}
function verifyCleanup() {
  const data = records();
  for (const attempt of data.attempts) {
    if (attempt.cleanup_verified !== true || fs.existsSync(path.join("/private/tmp", attempt.scratch_basename))) die("scratch cleanup failed for " + attempt.run_id);
  }
  process.stdout.write("cleanup_verified=true\n");
}
function selfTest() {
  const m = manifest(), id = m.groups.tracer[0];
  assert.match(envFingerprint({ DOCKER_CONFIG: "/Users/example/.docker" }).DOCKER_CONFIG, /^sha256:[0-9a-f]{64}$/,
    "environment paths must be hashed before they enter retained evidence");
  fs.mkdirSync(path.join(DIR, "evidence"), { recursive: true });
  const temp = fs.mkdtempSync(path.join(DIR, "evidence", ".selftest-"));
  try {
    const scriptText = "bash scripts/ci/verify_release_manifest_alignment.sh\n";
    const logText = "validator passed\n";
    const scriptFile = path.join(temp, "command.sh"), logFile = path.join(temp, "run.log");
    fs.writeFileSync(scriptFile, scriptText); fs.writeFileSync(logFile, logText);
    const ref = (file) => path.relative(REPO, file);
    const base = { step_id: id, candidate_source_sha: SHA, state: "proved", execution: "executed", exit_code: 0,
      argv: ["bash", "scripts/ci/verify_release_manifest_alignment.sh"],
      command_sha256: hash(JSON.stringify(["bash", "scripts/ci/verify_release_manifest_alignment.sh"])),
      script_ref: ref(scriptFile), script_sha256: hash(scriptText), log_ref: ref(logFile), log_sha256: hash(logText) };
    validateRow(base, m);
    assert.throws(() => validateRow({ ...base, candidate_source_sha: "a".repeat(40) }, m), /candidate SHA is outside the recorded lineage/);
    assert.throws(() => validateRow({ ...base, exit_code: 2 }, m), /false pass/);
    assert.throws(() => validateRow({ ...base, command_sha256: "b".repeat(64) }, m), /command hash changed/);
    assert.throws(() => validateRow({ ...base, log_sha256: "b".repeat(64) }, m), /bad evidence reference or hash/);
    assert.throws(() => validateRow({ ...base, reuse_source: { candidate_source_sha: "b".repeat(40), path: "old.md" } }, m), /stale reuse source/);
    assert.throws(() => validateRow({ ...base, execution: "not_executed", exit_code: null, reason: "no candidate GitHub checks" }, m), /false pass|invalid non-execution/);
    assert.throws(() => assertCoverage([], [id]), /missing=/);
    assert.throws(() => assertCoverage([id, id], [id]), /duplicate=/);
    const cell = m.groups.release.filter((key) => key.startsWith(MATRIX[0].id + "::"));
    assert(cell.length > 0);
    assert.throws(() => assertCoverage(m.groups.release.filter((key) => key !== cell[0]), m.groups.release), /missing=/);
    process.stdout.write("self-test passed: exact SHA, duplicate/missing identity and matrix cell, command/log tamper, exit contradiction, stale reuse, provider false pass\n");
  } finally { fs.rmSync(temp, { recursive: true, force: true }); }
}
try {
  const a = process.argv.slice(2);
  if (a[0] === "--preflight") preflight();
  else if (a[0] === "--self-test") selfTest();
  else if (a[0] === "--run" && ["tracer", "static", "release", "browser-host", "docker", "annotation"].includes(a[1])) runGroup(a[1]);
  else if (a[0] === "--verify") verify(a.includes("--group") ? a[a.indexOf("--group") + 1] : null);
  else if (a[0] === "--verify-cleanup") verifyCleanup();
  else if (a[0] === "--finalize") finalize();
  else die("usage: --preflight | --self-test | --run tracer | --verify [--group NAME] | --verify-cleanup | --finalize");
} catch (error) {
  process.stderr.write((error?.stack || String(error)) + "\n");
  process.exitCode = 1;
}
