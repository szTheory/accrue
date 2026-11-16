#!/usr/bin/env node

import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const defaultRepoRoot = path.resolve(scriptDir, "../..");
const phaseRelative = ".planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook";
const bundleRelative = `${phaseRelative}/evidence/2026-11-16-plan13`;

export function resolveBundleCatalogPath(_repositoryRoot, _bundleDir) {
  return null;
}

if (process.env.NODE_TEST_CONTEXT) {
  test("accepts the exact canonical Plan 13 catalog destination", () => {
    const repositoryRoot = fs.mkdtempSync(path.join(os.tmpdir(), "plan13-test-"));
    try {
      const evidenceRoot = path.join(repositoryRoot, phaseRelative, "evidence");
      fs.mkdirSync(evidenceRoot, { recursive: true });
      const bundleDir = path.join(repositoryRoot, bundleRelative);
      fs.mkdirSync(bundleDir);
      const resolved = resolveBundleCatalogPath(repositoryRoot, bundleRelative);
      assert.equal(
        resolved === null ? null : path.relative(repositoryRoot, resolved),
        path.join(bundleRelative, "256.1-CATALOG.json"),
      );
    } finally {
      fs.rmSync(repositoryRoot, { recursive: true, force: true });
    }
  });

  test("rejects traversal, sibling-prefix paths, wrong filenames, and symlink escapes", () => {
    const repositoryRoot = fs.mkdtempSync(path.join(os.tmpdir(), "plan13-test-"));
    try {
      const evidenceRoot = path.join(repositoryRoot, phaseRelative, "evidence");
      fs.mkdirSync(evidenceRoot, { recursive: true });
      for (const invalid of [
        `${phaseRelative}/evidence/../256.1-CATALOG.json`,
        `${phaseRelative}/evidence-evil/2026-11-16-plan13`,
        `${phaseRelative}/evidence/2026-11-16-plan13/other.json`,
      ]) {
        assert.throws(() => resolveBundleCatalogPath(repositoryRoot, invalid));
      }
      const outside = fs.mkdtempSync(path.join(os.tmpdir(), "plan13-outside-"));
      try {
        fs.symlinkSync(outside, path.join(evidenceRoot, "2026-11-16-plan13"), "dir");
        assert.throws(() => resolveBundleCatalogPath(repositoryRoot, bundleRelative));
      } finally {
        fs.rmSync(outside, { recursive: true, force: true });
      }
    } finally {
      fs.rmSync(repositoryRoot, { recursive: true, force: true });
    }
  });
}

if (!process.env.NODE_TEST_CONTEXT) {
  process.stderr.write("Plan 13 reconciler implementation is not available yet.\n");
  process.exitCode = 1;
}
