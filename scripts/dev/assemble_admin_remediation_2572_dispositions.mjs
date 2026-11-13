#!/usr/bin/env node

import { readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(SCRIPT_DIR, "../..");
const PHASE_DIR = ".planning/phases/257.2-admin-shared-pattern-remediation";
const CASES_PATH = path.join(PHASE_DIR, "257.2-CASES.json");
const EVIDENCE_PATH = path.join(PHASE_DIR, "257.2-EVIDENCE.json");
const OUTPUT_PATH = path.join(PHASE_DIR, "257.2-DISPOSITIONS.json");
const BEFORE_SLICES = ["baseline", "payment-baseline-debug", "invoice-baseline-debug", "subscription-baseline-debug"];
const AFTER_SLICES = ["payment", "invoice", "subscription", "payment-debug", "invoice-debug", "subscription-debug"];
const UNASSESSABLE_SUBSCRIPTION_STATES = new Set([
  "result_confirmed",
  "result_failed",
  "result_pending",
  "result_unconfirmed",
]);

function latestRows(evidence, mode, selectedIds) {
  const rows = new Map();
  const allowedSlices = mode === "before" ? BEFORE_SLICES : AFTER_SLICES;
  for (const run of evidence.runs || []) {
    if (run.mode !== mode || run.status !== "complete" || !allowedSlices.includes(run.capture_slice)) continue;
    for (const capture of run.captures || []) {
      if (!selectedIds.has(capture.canonical_case_id) || !["captured", "reused-from-preflight"].includes(capture.status)) continue;
      const previous = rows.get(capture.canonical_case_id);
      if (!previous || run.completed_at > previous.run.completed_at) {
        rows.set(capture.canonical_case_id, { run, capture });
      }
    }
  }
  return rows;
}

function screenshotIdentity(item) {
  return {
    run_id: item.run.run_id,
    screenshot_path: item.capture.capture.path,
    screenshot_sha256: item.capture.capture.sha256,
    container_css_px: item.capture.container_css_px,
    source_sha256: item.capture.source_sha256,
    evidence_authority: item.capture.evidence_authority,
  };
}

function main() {
  const cases = JSON.parse(readFileSync(path.join(ROOT, CASES_PATH), "utf8"));
  const evidence = JSON.parse(readFileSync(path.join(ROOT, EVIDENCE_PATH), "utf8"));
  const selected = new Map(cases.cases.map((row) => [row.canonical_case_id, row]));
  const ids = new Set(selected.keys());
  const before = latestRows(evidence, "before", ids);
  const after = latestRows(evidence, "after", ids);
  if (before.size !== 160 || after.size !== 160) throw new Error("Expected complete 160-row before and after capture sets.");

  const dispositions = [];
  for (const row of cases.cases) {
    const old = before.get(row.canonical_case_id);
    const current = after.get(row.canonical_case_id);
    if (!old || !current) throw new Error(`Missing before/after receipt for ${row.canonical_case_id}.`);
    const widthMismatch = old.capture.container_css_px !== current.capture.container_css_px;
    const baselineOmitsResult = row.entry_id === "screen.subscription.detail"
      && UNASSESSABLE_SUBSCRIPTION_STATES.has(row.state)
      && ["embedded-320", "embedded-321"].includes(row.width);
    if (!widthMismatch && !baselineOmitsResult) continue;

    if (baselineOmitsResult && widthMismatch) {
      throw new Error(`Unassessed historical baseline unexpectedly has a changed measured width: ${row.canonical_case_id}.`);
    }

    const reason = widthMismatch
      ? "before-and-after-measured-container-widths-differ"
      : "historical-before-image-omits-selected-result-region";
    dispositions.push({
      canonical_case_id: row.canonical_case_id,
      reason,
      claim: widthMismatch
        ? "This pair is not an exact-width visual comparison."
        : "The retained before image does not show the selected result region; no visual before/after judgment is assessed.",
      assessment: widthMismatch ? "not-exact-width-comparison" : "unassessed-before-image",
      evidence_authority: "static-phoenix-storybook",
      shared_identity: Object.fromEntries(
        ["route_path", "scenario", "viewport_css_px", "theme", "zoom", "brand_profile"]
          .map((key) => [key, row[key]]),
      ),
      before_capture: screenshotIdentity(old),
      after_capture: screenshotIdentity(current),
    });
  }

  const document = {
    schema_version: 1,
    artifact_kind: "phase-257.2-visual-evidence-dispositions",
    claim_limit: "A disposition records a measured-width mismatch or a baseline image that omits the selected result region; it does not establish visual equivalence.",
    dispositions,
  };
  writeFileSync(path.join(ROOT, OUTPUT_PATH), `${JSON.stringify(document, null, 2)}\n`);
  const widthMismatches = dispositions.filter((item) => item.assessment === "not-exact-width-comparison").length;
  const unassessed = dispositions.length - widthMismatches;
  console.log(`Wrote ${widthMismatches} measured-width and ${unassessed} unassessed-baseline dispositions to ${OUTPUT_PATH}.`);
}

main();
