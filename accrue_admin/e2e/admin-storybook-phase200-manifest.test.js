const assert = require("node:assert/strict");
const { mkdtempSync, rmSync } = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const test = require("node:test");

const { loadPhase2571BatchManifest } = require("./phase200-storybook-helpers.js");

test("the pilot selector can start before the batch manifest exists", () => {
  const temporary = mkdtempSync(path.join(os.tmpdir(), "phase2571-pilot-manifest-"));
  const manifestPath = path.join(temporary, "257.1-BATCHES.json");

  try {
    assert.equal(loadPhase2571BatchManifest(true, "pilot", manifestPath), null);
  } finally {
    rmSync(temporary, { recursive: true, force: true });
  }
});

test("a non-pilot review selector still requires its batch manifest", () => {
  const temporary = mkdtempSync(path.join(os.tmpdir(), "phase2571-batch-manifest-"));
  const manifestPath = path.join(temporary, "257.1-BATCHES.json");

  try {
    assert.throws(
      () => loadPhase2571BatchManifest(true, "customer-subscription", manifestPath),
      { code: "ENOENT" }
    );
  } finally {
    rmSync(temporary, { recursive: true, force: true });
  }
});
