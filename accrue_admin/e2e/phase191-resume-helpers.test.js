const assert = require("node:assert/strict");
const { createHash } = require("node:crypto");
const { mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const test = require("node:test");

const { validatePhase191ResumeInterruption } = require("./phase191-page-flow-helpers.js");

const runId = "resume-run-01";
const inputSha256 = "1".repeat(64);
const captureId = "subscription-collection-before";
const interruptedAt = "2026-11-12T15:13:03.123Z";

function sha256(bytes) {
  return createHash("sha256").update(bytes).digest("hex");
}

function interruptionFor(captureHash) {
  return {
    schema_version: 1,
    status: "interrupted",
    run_id: runId,
    input_sha256: inputSha256,
    retained_capture_ids: [captureId],
    retained_capture_sha256: [{ id: captureId, sha256: captureHash }],
    interruption_point: "after filtered subscription collection capture, before detail navigation",
    interrupted_at: interruptedAt,
  };
}

test("valid retained interruption and progress ID/hash sets can resume", () => {
  const captureHash = "a".repeat(64);
  assert.equal(validatePhase191ResumeInterruption(interruptionFor(captureHash), [{
    id: captureId,
    path: "captures/01-subscription-collection-before.png",
    sha256: captureHash,
    input_sha256: inputSha256,
  }], { runId, inputSha256 }), true);
});

test("replacing both a retained image and its progress hash still fails the interruption hash binding", () => {
  const temporary = mkdtempSync(path.join(os.tmpdir(), "phase191-resume-"));
  const imagePath = path.join(temporary, "replacement.png");
  const replacementBytes = Buffer.from("replacement image bytes with a consistent new progress hash");
  writeFileSync(imagePath, replacementBytes);
  const progressHash = sha256(readFileSync(imagePath));
  const progressRow = {
    id: captureId,
    path: "captures/replacement.png",
    sha256: progressHash,
    input_sha256: inputSha256,
  };

  try {
    assert.equal(sha256(readFileSync(imagePath)), progressRow.sha256);
    assert.notEqual(progressRow.sha256, "a".repeat(64));
    assert.throws(
      () => validatePhase191ResumeInterruption(interruptionFor("a".repeat(64)), [progressRow], { runId, inputSha256 }),
      /ID\/hash set differs from retained interruption hashes/
    );
  } finally {
    rmSync(temporary, { recursive: true, force: true });
  }
});

test("resume rejects a non-interrupted or malformed interruption record", () => {
  const valid = interruptionFor("a".repeat(64));
  const progress = [{
    id: captureId,
    path: "captures/01-subscription-collection-before.png",
    sha256: "a".repeat(64),
    input_sha256: inputSha256,
  }];

  assert.throws(
    () => validatePhase191ResumeInterruption({ ...valid, status: "complete" }, progress, { runId, inputSha256 }),
    /schema or status is invalid/
  );
  assert.throws(
    () => validatePhase191ResumeInterruption({ ...valid, schema_version: 2 }, progress, { runId, inputSha256 }),
    /schema or status is invalid/
  );
});
