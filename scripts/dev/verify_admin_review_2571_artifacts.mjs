import assert from "node:assert/strict";
import { test } from "node:test";
import path from "node:path";

function phaseCatalogExportAllowed(_requested, _cwd) {
  return false;
}

if (process.env.NODE_TEST_CONTEXT) {
  test("phase 257.1 catalog export is allowlisted without changing the historical target", () => {
    const cwd = path.resolve("accrue_admin");
    const requested = "../.planning/phases/257.1-admin-scenario-design-review-and-coverage/257.1-CATALOG.json";

    assert.equal(phaseCatalogExportAllowed(requested, cwd), true);
  });
}
