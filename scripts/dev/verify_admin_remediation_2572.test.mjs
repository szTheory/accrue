import assert from "node:assert/strict";
import { copyFileSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { createHash } from "node:crypto";
import os from "node:os";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import { test } from "node:test";

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(SCRIPT_DIR, "../..");
const PHASE_REL = ".planning/phases/257.2-admin-shared-pattern-remediation";
const CASES_REL = `${PHASE_REL}/257.2-CASES.json`;
const EVIDENCE_REL = `${PHASE_REL}/257.2-EVIDENCE.json`;
const DISPOSITIONS_REL = `${PHASE_REL}/257.2-DISPOSITIONS.json`;
const REMEDIATION_REL = ".planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-REMEDIATION.json";
const VERIFIER = path.join(SCRIPT_DIR, "verify_admin_remediation_2572.mjs");

function latestRows(evidence, mode) {
  const rows = new Map();
  for (const run of evidence.runs) {
    const allowedSlice = mode === "before"
      ? ["baseline", "payment-baseline-debug", "invoice-baseline-debug", "subscription-baseline-debug"].includes(run.capture_slice)
      : ["payment", "invoice", "subscription", "payment-debug", "invoice-debug", "subscription-debug"].includes(run.capture_slice);
    if (run.mode !== mode || run.status !== "complete" || !allowedSlice) continue;
    for (const capture of run.captures || []) {
      if (!(["captured", "reused-from-preflight"].includes(capture.status))) continue;
      const previous = rows.get(capture.canonical_case_id);
      if (!previous || run.completed_at > previous.run.completed_at) rows.set(capture.canonical_case_id, { run, capture });
    }
  }
  return rows;
}

function copyBoundFile(sourceRoot, targetRoot, relativePath) {
  const source = path.resolve(sourceRoot, relativePath);
  assert.ok(source.startsWith(`${sourceRoot}${path.sep}`), `source path must stay inside source root: ${relativePath}`);
  assert.ok(existsSync(source), `required source binding exists: ${relativePath}`);
  const target = path.resolve(targetRoot, relativePath);
  mkdirSync(path.dirname(target), { recursive: true });
  copyFileSync(source, target);
}

function createBindingCopy({ includeSourceReconciliation = false } = {}) {
  const tempRoot = mkdtempSync(path.join(os.tmpdir(), "phase2572-evidence-"));
  const cases = JSON.parse(readFileSync(path.join(ROOT, CASES_REL), "utf8"));
  const evidence = JSON.parse(readFileSync(path.join(ROOT, EVIDENCE_REL), "utf8"));
  const phaseDir = path.resolve(ROOT, PHASE_REL);

  copyBoundFile(ROOT, tempRoot, CASES_REL);
  copyBoundFile(ROOT, tempRoot, EVIDENCE_REL);
  copyBoundFile(ROOT, tempRoot, DISPOSITIONS_REL);
  copyBoundFile(ROOT, tempRoot, REMEDIATION_REL);
  copyBoundFile(ROOT, tempRoot, `${PHASE_REL}/${cases.aggregate_source.path}`);
  for (const source of Object.values(cases.immutable_source_ledgers)) {
    copyBoundFile(ROOT, tempRoot, `.planning/phases/257.1-admin-scenario-design-review-and-coverage/${source.path}`);
  }

  const before = latestRows(evidence, "before");
  const after = latestRows(evidence, "after");
  const ids = cases.cases.map((row) => row.canonical_case_id);
  assert.equal(new Set(ids).size, 160, "binding fixture must start with the complete selected case set");

  for (const id of ids) {
    assert.ok(before.has(id), `before capture exists for ${id}`);
    assert.ok(after.has(id), `after capture exists for ${id}`);
    for (const item of [before.get(id), after.get(id)]) {
      const capturePath = path.relative(ROOT, path.resolve(phaseDir, item.capture.capture.path));
      copyBoundFile(ROOT, tempRoot, capturePath);
    }
    const record = cases.cases.find((row) => row.canonical_case_id === id);
    const sourceLedgerRoot = `.planning/phases/257.1-admin-scenario-design-review-and-coverage/${record.source_artifact}`;
    copyBoundFile(ROOT, tempRoot, sourceLedgerRoot);
  }
  const sourceSnapshotReference = evidence.historical_source_snapshot;
  assert.ok(sourceSnapshotReference, "capture-time source snapshot reference is bound in the evidence ledger");
  copyBoundFile(ROOT, tempRoot, `${PHASE_REL}/${sourceSnapshotReference.path}`);
  const sourceSnapshotManifest = JSON.parse(readFileSync(path.join(ROOT, PHASE_REL, sourceSnapshotReference.path), "utf8"));
  for (const entry of sourceSnapshotManifest.files) {
    copyBoundFile(ROOT, tempRoot, `${PHASE_REL}/${entry.snapshot_path}`);
  }

  if (includeSourceReconciliation) {
    const dispositions = JSON.parse(readFileSync(path.join(ROOT, DISPOSITIONS_REL), "utf8"));
    const sourceRoot = ".planning/phases/257.1-admin-scenario-design-review-and-coverage";
    for (const ledger of new Set(dispositions.source_findings.map((row) => row.source_ledger_path))) {
      copyBoundFile(ROOT, tempRoot, `${sourceRoot}/${ledger}`);
    }
    for (const relativePath of [
      `${PHASE_REL}/257.2-EXPERT-REVIEW.md`,
      `${PHASE_REL}/257.2-FOLLOWUPS.md`,
      dispositions.source_reconciliation.owner_feedback_note_path,
      dispositions.source_reconciliation.owner_feedback_index_path,
      dispositions.source_reconciliation.specimen_case_source_path,
    ]) copyBoundFile(ROOT, tempRoot, relativePath);

    const followupText = readFileSync(path.join(ROOT, `${PHASE_REL}/257.2-FOLLOWUPS.md`), "utf8");
    const followups = JSON.parse(followupText.split("<!-- phase-257.2-followups-json:start -->")[1].split("<!-- phase-257.2-followups-json:end -->")[0]);
    for (const relativePath of [followups.owner_scope_addenda.provenance.note_path, followups.owner_scope_addenda.provenance.index_path]) {
      copyBoundFile(ROOT, tempRoot, relativePath);
    }
    for (const relativePath of new Set(followups.owner_scope_addenda.entries.flatMap((entry) => entry.source_paths))) {
      copyBoundFile(ROOT, tempRoot, relativePath);
    }
    for (const image of new Set(followups.owner_scope_addenda.entries.flatMap((entry) => (entry.evidence_refs || []).map((ref) => ref.file)))) {
      copyBoundFile(ROOT, tempRoot, `${path.dirname(followups.owner_scope_addenda.provenance.index_path)}/${image}`);
    }

    const source = JSON.parse(readFileSync(path.join(ROOT, REMEDIATION_REL), "utf8"));
    for (const image of new Set(source.owner_feedback.flatMap((row) => (row.owner_image_refs || []).map((ref) => ref.file)))) {
      copyBoundFile(ROOT, tempRoot, `${path.dirname(dispositions.source_reconciliation.owner_feedback_index_path)}/${image}`);
    }
  }

  return { tempRoot, before, after, cases, evidence };
}

test("phase evidence verifier checks a full clean source/image binding copy and rejects corrupt receipts", async (t) => {
  const fixture = createBindingCopy();
  const { tempRoot, cases, evidence, before, after } = fixture;
  const originalCases = readFileSync(path.join(tempRoot, CASES_REL));
  const originalEvidence = readFileSync(path.join(tempRoot, EVIDENCE_REL));
  const command = (expectation) => {
    const result = spawnSync(process.execPath, [
      VERIFIER,
      "--root", tempRoot,
      "--cases", CASES_REL,
      "--evidence", EVIDENCE_REL,
      "--dispositions", DISPOSITIONS_REL,
    ], { encoding: "utf8", maxBuffer: 16 * 1024 * 1024 });
    if (expectation) {
      assert.notEqual(result.status, 0, "corrupt binding must fail through the real CLI");
      assert.match(`${result.stdout}${result.stderr}`, expectation);
    } else {
      assert.equal(result.status, 0, `${result.stdout}\n${result.stderr}`);
      assert.match(result.stdout, /160 selected cases.*before.*after/i);
    }
    return result;
  };

  t.after(() => rmSync(tempRoot, { recursive: true, force: true }));
  await t.test("accepts the complete clean copy", () => command());

  await t.test("rejects a missing selected source case", () => {
    const value = JSON.parse(originalCases.toString("utf8"));
    value.cases.pop();
    writeFileSync(path.join(tempRoot, CASES_REL), JSON.stringify(value, null, 2));
    command(/expected 160 selected cases/i);
    writeFileSync(path.join(tempRoot, CASES_REL), originalCases);
  });

  await t.test("rejects a source-to-rendered identity mismatch", () => {
    const value = JSON.parse(originalEvidence.toString("utf8"));
    const item = after.get(cases.cases[0].canonical_case_id);
    const row = value.runs.find((run) => run.run_id === item.run.run_id).captures.find((capture) => capture.canonical_case_id === item.capture.canonical_case_id);
    row.route_path = "/billing/subscriptions/sub_1";
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), JSON.stringify(value, null, 2));
    command(/route_path.*differs|does not point to Phoenix Storybook/i);
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), originalEvidence);
  });

  await t.test("rejects a theme qualification mismatch", () => {
    const value = JSON.parse(originalEvidence.toString("utf8"));
    const item = after.get(cases.cases[0].canonical_case_id);
    const row = value.runs.find((run) => run.run_id === item.run.run_id).captures.find((capture) => capture.canonical_case_id === item.capture.canonical_case_id);
    row.theme = row.theme === "dark" ? "light" : "dark";
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), JSON.stringify(value, null, 2));
    command(/theme differs/i);
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), originalEvidence);
  });

  await t.test("rejects a header-only state receipt", () => {
    const value = JSON.parse(originalEvidence.toString("utf8"));
    const item = after.get(cases.cases[0].canonical_case_id);
    const row = value.runs.find((run) => run.run_id === item.run.run_id).captures.find((capture) => capture.canonical_case_id === item.capture.canonical_case_id);
    row.visible_region_text = "Void invoice action is ready to review";
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), JSON.stringify(value, null, 2));
    command(/visible region omits required/i);
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), originalEvidence);
  });

  await t.test("rejects a false screenshot hash", () => {
    const value = JSON.parse(originalEvidence.toString("utf8"));
    const item = after.get(cases.cases[0].canonical_case_id);
    const row = value.runs.find((run) => run.run_id === item.run.run_id).captures.find((capture) => capture.canonical_case_id === item.capture.canonical_case_id);
    row.capture.sha256 = "0".repeat(64);
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), JSON.stringify(value, null, 2));
    command(/capture SHA-256 differs/i);
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), originalEvidence);
  });

  await t.test("rejects a constrained capture whose measured width drifts from its requested container", () => {
    const constrained = cases.cases.find((row) => row.requested_container_css_px !== null);
    assert.ok(constrained, "selected source includes a constrained container case");
    const item = after.get(constrained.canonical_case_id);
    const value = JSON.parse(originalEvidence.toString("utf8"));
    const row = value.runs.find((run) => run.run_id === item.run.run_id).captures.find((capture) => capture.canonical_case_id === item.capture.canonical_case_id);
    row.container_css_px += 1;
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), JSON.stringify(value, null, 2));
    command(/constrained container differs/i);
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), originalEvidence);
  });

  await t.test("rejects a disposition that reports a false measured container width", () => {
    const value = JSON.parse(readFileSync(path.join(tempRoot, DISPOSITIONS_REL), "utf8"));
    const disposition = value.dispositions.find((item) => item.assessment === "not-exact-width-comparison");
    assert.ok(disposition, "selected viewport pairs include measured width mismatches");
    disposition.after_capture.container_css_px += 1;
    writeFileSync(path.join(tempRoot, DISPOSITIONS_REL), JSON.stringify(value, null, 2));
    command(/after disposition measured container width differs/i);
    copyBoundFile(ROOT, tempRoot, DISPOSITIONS_REL);
  });

  await t.test("rejects a missing mismatched-pair disposition", () => {
    const value = JSON.parse(readFileSync(path.join(tempRoot, DISPOSITIONS_REL), "utf8"));
    const index = value.dispositions.findIndex((item) => item.assessment === "not-exact-width-comparison");
    assert.notEqual(index, -1, "a measured width mismatch disposition exists");
    value.dispositions.splice(index, 1);
    writeFileSync(path.join(tempRoot, DISPOSITIONS_REL), JSON.stringify(value, null, 2));
    command(/visual evidence disposition count differs/i);
    copyBoundFile(ROOT, tempRoot, DISPOSITIONS_REL);
  });

  await t.test("rejects a missing unassessed historical result baseline disposition", () => {
    const value = JSON.parse(readFileSync(path.join(tempRoot, DISPOSITIONS_REL), "utf8"));
    const index = value.dispositions.findIndex((item) => item.assessment === "unassessed-before-image");
    assert.notEqual(index, -1, "an unassessed historical result disposition exists");
    value.dispositions.splice(index, 1);
    writeFileSync(path.join(tempRoot, DISPOSITIONS_REL), JSON.stringify(value, null, 2));
    command(/visual evidence disposition count differs/i);
    copyBoundFile(ROOT, tempRoot, DISPOSITIONS_REL);
  });

  await t.test("rejects relabeling an unassessed historical result baseline as assessed", () => {
    const value = JSON.parse(readFileSync(path.join(tempRoot, DISPOSITIONS_REL), "utf8"));
    const disposition = value.dispositions.find((item) => item.assessment === "unassessed-before-image");
    assert.ok(disposition, "an unassessed historical result disposition exists");
    disposition.claim = "The before and after images are visually equivalent.";
    writeFileSync(path.join(tempRoot, DISPOSITIONS_REL), JSON.stringify(value, null, 2));
    command(/disposition claim differs/i);
    copyBoundFile(ROOT, tempRoot, DISPOSITIONS_REL);
  });

  await t.test("rejects a corrupted capture-time source snapshot", () => {
    const item = after.get(cases.cases[0].canonical_case_id);
    const bound = item.capture.source_paths[0].path;
    const snapshotManifest = JSON.parse(readFileSync(path.join(tempRoot, PHASE_REL, evidence.historical_source_snapshot.path), "utf8"));
    const snapshot = snapshotManifest.files.find((entry) => entry.source_path === bound);
    assert.ok(snapshot, `capture-time snapshot exists for ${bound}`);
    const filePath = path.join(tempRoot, PHASE_REL, snapshot.snapshot_path);
    const original = readFileSync(filePath);
    const corrupted = Buffer.from(original);
    corrupted[corrupted.length - 1] ^= 1;
    writeFileSync(filePath, corrupted);
    try {
      command(/historical source snapshot SHA-256.*differs/i);
    } finally {
      writeFileSync(filePath, original);
    }
  });

  await t.test("rejects relabeling a static Storybook receipt as mounted evidence", () => {
    const value = JSON.parse(originalEvidence.toString("utf8"));
    const item = after.get(cases.cases[0].canonical_case_id);
    const row = value.runs.find((run) => run.run_id === item.run.run_id).captures.find((capture) => capture.canonical_case_id === item.capture.canonical_case_id);
    row.evidence_authority = "mounted";
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), JSON.stringify(value, null, 2));
    command(/static Storybook capture cannot claim mounted authority/i);
    writeFileSync(path.join(tempRoot, EVIDENCE_REL), originalEvidence);
  });

  await t.test("rejects reuse of one image path for distinct case identities even when pixels happen to match", () => {
    const grouped = new Map();
    for (const [id, item] of after) {
      const hash = item.capture.capture.sha256;
      if (grouped.has(hash)) {
        const [firstId, first] = grouped.get(hash);
        if (firstId !== id && first.run.run_id === item.run.run_id && first.capture.capture.path !== item.capture.capture.path) {
          const value = JSON.parse(originalEvidence.toString("utf8"));
          const run = value.runs.find((candidate) => candidate.run_id === item.run.run_id);
          const row = run.captures.find((capture) => capture.canonical_case_id === id);
          row.capture.path = first.capture.capture.path;
          writeFileSync(path.join(tempRoot, EVIDENCE_REL), JSON.stringify(value, null, 2));
          command(/reuses the same screenshot path/i);
          writeFileSync(path.join(tempRoot, EVIDENCE_REL), originalEvidence);
          return;
        }
      } else {
        grouped.set(hash, [id, item]);
      }
    }
    assert.fail("full source-bound evidence copy must contain two equal-pixel adjacent-width cases for the path-alias negative control");
  });
});

test("phase verifier enforces complete source reconciliation and exact follow-up sets through the real CLI", async (t) => {
  const fixture = createBindingCopy({ includeSourceReconciliation: true });
  const { tempRoot } = fixture;
  try {
    const dispositionFile = path.join(tempRoot, DISPOSITIONS_REL);
    const followupsFile = path.join(tempRoot, `${PHASE_REL}/257.2-FOLLOWUPS.md`);
    const originalDispositions = readFileSync(dispositionFile);
    const originalFollowups = readFileSync(followupsFile);
    const writeFollowups = (text) => {
      const content = Buffer.isBuffer(text) ? text.toString("utf8") : String(text);
      writeFileSync(followupsFile, content);
      const manifest = JSON.parse(content.split("<!-- phase-257.2-followups-json:start -->")[1].split("<!-- phase-257.2-followups-json:end -->")[0]);
      const dispositions = JSON.parse(originalDispositions.toString("utf8"));
      dispositions.owner_decision = manifest.owner_decision;
      dispositions.owner_decision_manifest_sha256 = createHash("sha256").update(content).digest("hex");
      writeFileSync(dispositionFile, JSON.stringify(dispositions, null, 2));
    };
    const runCli = () => spawnSync(process.execPath, [
      VERIFIER,
      "--root", tempRoot,
      "--cases", CASES_REL,
      "--evidence", EVIDENCE_REL,
      "--dispositions", DISPOSITIONS_REL,
      "--followups", `${PHASE_REL}/257.2-FOLLOWUPS.md`,
      "--allow-proposed-followups",
    ], { encoding: "utf8", maxBuffer: 16 * 1024 * 1024 });
    const runAssignedCli = () => spawnSync(process.execPath, [
      VERIFIER,
      "--root", tempRoot,
      "--cases", CASES_REL,
      "--evidence", EVIDENCE_REL,
      "--dispositions", DISPOSITIONS_REL,
      "--followups", `${PHASE_REL}/257.2-FOLLOWUPS.md`,
      "--require-assigned-followups",
    ], { encoding: "utf8", maxBuffer: 16 * 1024 * 1024 });
    const reject = (label, mutation, expectation, file = dispositionFile, original = originalDispositions) => {
      const value = JSON.parse(original.toString("utf8"));
      mutation(value);
      writeFileSync(file, JSON.stringify(value, null, 2));
      try {
        const result = runCli();
        assert.notEqual(result.status, 0, `${label} must fail through the real CLI`);
        assert.match(`${result.stdout}${result.stderr}`, expectation, label);
      } finally {
        writeFileSync(file, original);
      }
    };

    t.after(() => rmSync(tempRoot, { recursive: true, force: true }));
    await t.test("accepts the clean complete reconciliation", () => {
      const result = runCli();
      assert.equal(result.status, 0, `${result.stdout}\n${result.stderr}`);
      assert.match(result.stdout, /267 canonical findings.*16 historical owner observations/i);
    });
    await t.test("accepts all bounded follow-ups only with the complete recorded owner decision", () => {
      const result = runAssignedCli();
      assert.equal(result.status, 0, `${result.stdout}\n${result.stderr}`);
      assert.match(result.stdout, /242 assigned across 11 owner-approved follow-up slots/i);
    });
    await t.test("rejects an incomplete approved phase list", () => {
      const source = originalFollowups.toString("utf8");
      const start = "<!-- phase-257.2-followups-json:start -->";
      const end = "<!-- phase-257.2-followups-json:end -->";
      const manifest = JSON.parse(source.slice(source.indexOf(start) + start.length, source.indexOf(end)));
      manifest.owner_decision.approved_proposal_ids.pop();
      const text = `${source.slice(0, source.indexOf(start) + start.length)}\n${JSON.stringify(manifest, null, 2)}\n${source.slice(source.indexOf(end))}`;
      writeFollowups(text);
      try {
        const result = runAssignedCli();
        assert.notEqual(result.status, 0, "an incomplete owner-approved phase list must fail");
        assert.match(`${result.stdout}${result.stderr}`, /owner-approved follow-up slot IDs differs/i);
      } finally {
        writeFollowups(originalFollowups);
      }
    });
    await t.test("rejects an addendum with an unbound screenshot digest", () => {
      const source = originalFollowups.toString("utf8");
      const start = "<!-- phase-257.2-followups-json:start -->";
      const end = "<!-- phase-257.2-followups-json:end -->";
      const manifest = JSON.parse(source.slice(source.indexOf(start) + start.length, source.indexOf(end)));
      manifest.owner_scope_addenda.entries[0].evidence_refs = [{ file: "owner-feedback-1.png", sha256: "0".repeat(64) }];
      const text = `${source.slice(0, source.indexOf(start) + start.length)}\n${JSON.stringify(manifest, null, 2)}\n${source.slice(source.indexOf(end))}`;
      writeFollowups(text);
      try {
        const result = runAssignedCli();
        assert.notEqual(result.status, 0, "an unbound screenshot digest must fail");
        assert.match(`${result.stdout}${result.stderr}`, /indexed screenshot SHA-256 differs/i);
      } finally {
        writeFollowups(originalFollowups);
      }
    });
    await t.test("rejects an omitted canonical finding", () => reject(
      "missing finding", (value) => { value.source_findings.pop(); }, /source finding dispositions count differs.*expected 267/i,
    ));
    await t.test("rejects a missing F16 owner observation", () => reject(
      "missing F16", (value) => { value.owner_feedback_dispositions = value.owner_feedback_dispositions.filter((row) => row.ref !== "F16"); }, /owner feedback disposition count differs.*expected 16/i,
    ));
    await t.test("rejects a cross-batch finding merge", () => reject(
      "cross-batch merge", (value) => { value.source_findings[0].batch = "billing-records"; }, /customer-subscription::CS-01 batch differs/i,
    ));
    await t.test("rejects an unsupported repaired status", () => reject(
      "unsupported repaired status", (value) => {
        const row = value.source_findings.find((item) => item.terminal_status === "follow-up-assigned");
        row.terminal_status = "repaired";
        row.followup_proposal_id = null;
      }, /cannot be marked repaired because its complete source case set is not in the selected 160/i,
    ));
    await t.test("rejects hash-only equivalent evidence", () => reject(
      "hash-only equivalence", (value) => {
        const row = value.source_findings.find((item) => item.terminal_status === "source-backed-equivalent");
        row.equivalence_evidence.rationale = "The evidence screenshots have matching hashes, so this finding is equivalent.";
      }, /cannot claim equivalence from matching image hashes alone/i,
    ));
    await t.test("rejects a follow-up slot with a withdrawn approval", () => {
      const manifest = JSON.parse(originalFollowups.toString("utf8").split("<!-- phase-257.2-followups-json:start -->")[1].split("<!-- phase-257.2-followups-json:end -->")[0]);
      manifest.proposals[0].decision_status = "PROPOSED—NOT OWNER-APPROVED";
      const text = `${originalFollowups.toString("utf8").split("<!-- phase-257.2-followups-json:start -->")[0]}<!-- phase-257.2-followups-json:start -->\n${JSON.stringify(manifest, null, 2)}\n<!-- phase-257.2-followups-json:end -->${originalFollowups.toString("utf8").split("<!-- phase-257.2-followups-json:end -->")[1]}`;
      writeFollowups(text);
      try {
        const result = runCli();
        assert.notEqual(result.status, 0, "a proposed-as-approved slot must fail through the real CLI");
        assert.match(`${result.stdout}${result.stderr}`, /257\.3 lacks owner approval/i);
      } finally {
        writeFollowups(originalFollowups);
      }
    });
    await t.test("rejects a proposal with a cross-batch case omission", () => {
      const source = originalFollowups.toString("utf8");
      const start = "<!-- phase-257.2-followups-json:start -->";
      const end = "<!-- phase-257.2-followups-json:end -->";
      const manifest = JSON.parse(source.slice(source.indexOf(start) + start.length, source.indexOf(end)));
      manifest.proposals[0].case_ids.pop();
      const text = `${source.slice(0, source.indexOf(start) + start.length)}\n${JSON.stringify(manifest, null, 2)}\n${source.slice(source.indexOf(end))}`;
      writeFollowups(text);
      try {
        const result = runCli();
        assert.notEqual(result.status, 0, "an incomplete proposal case set must fail through the real CLI");
        assert.match(`${result.stdout}${result.stderr}`, /257\.3 affected case ID set differs/i);
      } finally {
        writeFollowups(originalFollowups);
      }
    });
  } finally {
    rmSync(fixture.tempRoot, { recursive: true, force: true });
  }
});
