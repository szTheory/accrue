#!/usr/bin/env node

import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import test from "node:test";
import { isMainModule } from "./main_module.mjs";

function fail(message) {
  throw new Error(message);
}

function frontmatter(source, file) {
  const match = source.match(/^---\n([\s\S]*?)\n---(?:\n|$)/);
  if (!match) fail(`${file}: missing YAML frontmatter`);
  return match[1];
}

function scalar(source, key) {
  const match = source.match(new RegExp(`^${key}:\\s*["']?([^\\n"']+)["']?\\s*$`, "m"));
  return match?.[1]?.trim();
}

function hasNonEmptyYamlField(source, key) {
  const lines = source.split(/\r?\n/);
  for (let index = 0; index < lines.length; index += 1) {
    const match = lines[index].match(/^(\s*)([A-Za-z_][A-Za-z0-9_-]*):\s*(.*)$/);
    if (!match || match[2] !== key) continue;

    const indent = match[1].length;
    const value = match[3].trim();
    if (value && !/^[>|][+-]?$/.test(value)) {
      const unquoted = value.replace(/^(?:"([^"]*)"|'([^']*)')$/, (_whole, doubleQuoted, singleQuoted) => doubleQuoted ?? singleQuoted);
      return unquoted.trim().length > 0;
    }
    if (!/^[>|][+-]?$/.test(value)) return false;

    for (const line of lines.slice(index + 1)) {
      if (!line.trim()) continue;
      const contentIndent = line.match(/^(\s*)\S/)?.[1].length ?? 0;
      if (contentIndent <= indent) break;
      return true;
    }
    return false;
  }
  return false;
}

function coverageBlock(metadata, file) {
  const lines = metadata.split("\n");
  const start = lines.findIndex((line) => line === "coverage:");
  if (start === -1) fail(`${file}: complete SUMMARY is missing coverage:`);

  const block = [];
  for (const line of lines.slice(start + 1)) {
    if (/^[A-Za-z0-9_-]+:/.test(line)) break;
    block.push(line);
  }
  return block.join("\n");
}

function coverageEntries(phaseDir) {
  return fs
    .readdirSync(phaseDir)
    .filter((file) => /-SUMMARY\.md$/.test(file))
    .sort()
    .flatMap((file) => {
      const source = fs.readFileSync(path.join(phaseDir, file), "utf8");
      const metadata = frontmatter(source, file);
      if (scalar(metadata, "status") !== "complete") {
        fail(`${file}: every in-scope SUMMARY must have status: complete`);
      }

      const coverage = coverageBlock(metadata, file);
      return coverage
        .split(/\n(?=  - id:)/)
        .filter((entry) => /- id:/.test(entry))
        .map((entry) => ({ file, entry }));
    });
}

function unquote(value) {
  const trimmed = value.trim();
  if (
    trimmed.length >= 2 &&
    ((trimmed.startsWith('"') && trimmed.endsWith('"')) ||
      (trimmed.startsWith("'") && trimmed.endsWith("'")))
  ) {
    return trimmed.slice(1, -1);
  }
  return trimmed;
}

function entryScalar(entry, key) {
  const match = entry.match(new RegExp(`^\\s+${key}:\\s*(.+)$`, "m"));
  return match ? unquote(match[1]) : undefined;
}

function entryRefs(entry) {
  return entry
    .split("\n")
    .filter((line) => /^\s+ref:\s*/.test(line))
    .map((line) => unquote(line.replace(/^\s+ref:\s*/, "")));
}

function archiveAwareVerificationRef(ref, phaseDir) {
  const normalizedDirectory = phaseDir.split(path.sep).join("/");
  const planningIndex = normalizedDirectory.lastIndexOf("/.planning/");
  if (planningIndex === -1) return ref;
  const root = normalizedDirectory.slice(0, planningIndex);
  return ref.replace(/\.planning\/phases\/(\d+-[a-z0-9]+(?:-[a-z0-9]+)*)/g, (original, phaseName) => {
    try {
      return path.relative(root, resolvePhaseDir(root, phaseName)).split(path.sep).join("/");
    } catch {
      return original;
    }
  });
}

function hasUnresolvedHumanVerification(verification) {
  if (/^\s*status:\s*human_needed\s*$/im.test(verification)) return true;
  const rationales = [...verification.matchAll(/^\s*why_human:\s*\S[^\n]*/gim)];
  if (rationales.length === 0) return false;

  // Preserve completed review evidence without mistaking its rationale for a
  // new checkpoint. Unknown formats and rationales outside this block fail closed.
  const metadata = frontmatter(verification, "VERIFICATION.md");
  const block = metadata.match(/^human_verification:[ \t]*\n((?:[ \t]+[^\n]*(?:\n|$)|\n)*)/m);
  if (!block) return true;
  const entries = block[1].split(/(?=^  - )/m);
  let completed = 0;
  for (const entry of entries) {
    const count = [...entry.matchAll(/^\s*why_human:\s*\S[^\n]*/gim)].length;
    const result = entryScalar(entry, "result") || "";
    const terminal = /^(?:pass(?:ed)?|accepted|resolved)$/i.test(result);
    const ownerReview = /^(?:pass(?:ed)?|accepted|resolved) by (?:the )?owner on \d{4}-\d{2}-\d{2}\b/i.test(result);
    if (terminal || ownerReview) completed += count;
  }
  return completed !== rationales.length;
}

function isBackendZeroHumanPlan(source) {
  if (!source.includes("automation_contract: backend-zero-human")) return false;
  return /^automation_contract:\s*backend-zero-human\s*$/m.test(frontmatter(source, "PLAN.md"));
}

export function validateBackendZeroHumanPlan(source, file = "PLAN.md") {
  if (!isBackendZeroHumanPlan(source)) return false;
  if (/type="tracer"/.test(source)) fail(`${file}: backend-zero-human plans cannot use tracer tasks`);
  if (/type="checkpoint:[^"]+"/.test(source)) fail(`${file}: backend-zero-human plans cannot use checkpoint tasks`);
  if (/<human-check>|why_human:|human_verification:/i.test(source)) fail(`${file}: backend-zero-human plan contains human verification`);
  const tasks = source.split(/(?=<task\s)/).slice(1);
  if (tasks.length === 0) fail(`${file}: backend-zero-human plan has no tasks`);
  for (const [index, task] of tasks.entries()) {
    if (!/<automated>\S[\s\S]*?<\/automated>/.test(task)) {
      fail(`${file}: task ${index + 1} is missing an automated verify command`);
    }
  }
  return true;
}

// SL-G (quick task 260917-l7v): started:/updated: used to be sourced from
// VERIFICATION.md's `verified:` field -- but VERIFICATION.md's own
// `covered_digest` covers this generated UAT artifact, so that was a
// DERIVES-then-COVERS cycle: every verifier run bumps `verified:`, which
// rewrites the UAT, which re-stales the digest, which requires another
// verifier run. Source the timestamps from the phase's own SUMMARY
// `completed:` dates instead -- those are written once when a plan finishes
// and do not change on a later verification re-run, so regenerating this
// artifact is a fixed point (see scripts/ci/verify_artifact_fixed_point.mjs).
// Completion dates use `completed:` or `completed_date:` at the frontmatter
// top level in some summaries and under `metrics:` in others. Match either
// spelling at any indentation rather than assuming one schema.
function anyIndentScalar(metadata, key) {
  const match = metadata.match(new RegExp(`^\\s*${key}:\\s*["']?([^\\n"']+)["']?\\s*$`, "m"));
  return match?.[1]?.trim();
}

function summaryTimestamps(phaseDir, entries) {
  const files = [...new Set(entries.map(({ file }) => file))].sort();
  const dates = files.map((file) => {
    const source = fs.readFileSync(path.join(phaseDir, file), "utf8");
    const metadata = frontmatter(source, file);
    const completed = anyIndentScalar(metadata, "completed") || anyIndentScalar(metadata, "completed_date");
    if (!completed) {
      fail(`${file}: completed date is required for deterministic UAT derivation (SUMMARY dates are outside VERIFICATION's covered set; verified: is not)`);
    }
    return completed;
  });
  dates.sort();
  return { started: dates[0], updated: dates[dates.length - 1] };
}

export function renderAutomatedUat(phaseDir) {
  const entries = coverageEntries(phaseDir);
  if (entries.length === 0) fail(`${phaseDir}: no executable coverage to generate UAT`);

  const verificationFile = fs
    .readdirSync(phaseDir)
    .find((file) => /-VERIFICATION\.md$/.test(file));
  if (!verificationFile) fail(`${phaseDir}: missing VERIFICATION artifact`);
  const verification = fs.readFileSync(path.join(phaseDir, verificationFile), "utf8");
  const verificationMetadata = frontmatter(verification, verificationFile);
  if (scalar(verificationMetadata, "status") !== "passed") {
    fail(`${verificationFile}: status must be passed before automated UAT generation`);
  }
  if (scalar(verificationMetadata, "behavior_unverified") !== "0") {
    fail(`${verificationFile}: behavior_unverified must be 0 before automated UAT generation`);
  }
  const { started, updated } = summaryTimestamps(phaseDir, entries);
  const phase = path.basename(phaseDir).match(/^(\d+(?:\.\d+)?)/)?.[1];
  if (!phase) fail(`${phaseDir}: cannot derive phase number`);

  const tests = entries.map(({ file, entry }, index) => {
    const id = entryScalar(entry, "id") || `coverage-${index + 1}`;
    const description = entryScalar(entry, "description") || `${file} ${id}`;
    const refs = entryRefs(entry).map((ref) => archiveAwareVerificationRef(ref, phaseDir));
    if (refs.length === 0) fail(`${file} coverage ${id}: missing verification ref`);
    const statuses = [...entry.matchAll(/\n\s+status:\s*([^\s#]+)/g)].map(
      (match) => match[1]
    );
    const result = statuses.length > 0 && statuses.every((status) => status === "pass")
      ? "pass"
      : "issue";
    return `### ${index + 1}. ${description}\nsource: automated\nverification: ${refs.join(" | ")}\nresult: [${result}]`;
  });

  return `---\nstatus: complete\nphase: ${phase}\nsource: executable-summary-coverage\nstarted: ${started}\nupdated: ${updated}\n---\n\n# Phase ${phase} Automated UAT\n\nEvery acceptance item below is produced from committed executable coverage. No post-hoc human verification is required.\n\n## Tests\n\n${tests.join("\n\n")}\n\n## Summary\n\ntotal: ${tests.length}\npassed: ${tests.filter((test) => /result: \[pass\]/.test(test)).length}\nissues: ${tests.filter((test) => /result: \[issue\]/.test(test)).length}\npending: 0\nskipped: 0\nblocked: 0\n`;
}

export function generateAutomatedUat(phaseDir) {
  const output = renderAutomatedUat(phaseDir);
  const phase = path.basename(phaseDir).match(/^(\d+(?:\.\d+)?)/)?.[1];
  const destination = path.join(phaseDir, `${phase}-UAT.md`);
  fs.writeFileSync(destination, output);
  return destination;
}

// -- recorded historical deviations (A3) --------------------------------------
//
// v1.66 phases (245-248) predate adoption of the executable-UAT contract and
// were archived with honest human-judgment / coverage-less / UAT-less evidence.
// Editing those archived files would falsify their covered_digest fingerprints,
// so each measured deviation is recorded here instead. An entry names exactly one
// artifact and pins its sha256: byte drift, a stale entry (no longer observed),
// an active-phase path, or an unlisted offender all fail. No ranges, no globs.
export const DEVIATION_KINDS = Object.freeze([
  "human_judgment_true",
  "coverage_verification_incomplete",
  "coverage_missing",
  "manual_verification",
  "summary_frontmatter_missing",
  "manual_uat",
  "mixed_uat",
  "historical_uat",
  "legacy_uat_format",
  "verification_status_gaps_found",
  "verification_behavior_unverified_missing",
  "uat_missing"
]);

function deviationKey(kind, relPath, id) {
  return `${kind}\u0000${relPath}\u0000${id ?? ""}`;
}

function loadDeviations(list) {
  const seen = new Set();
  for (const entry of list) {
    if (!DEVIATION_KINDS.includes(entry.kind)) fail(`recorded deviation: unknown kind ${JSON.stringify(entry.kind)}`);
    if (typeof entry.path !== "string" || !entry.path.startsWith(".planning/milestones/") || entry.path.split("/").includes("..")) {
      fail(`recorded deviation ${entry.path}: only archived paths under .planning/milestones/ are admitted`);
    }
    if (!/^[0-9a-f]{64}$/.test(entry.sha256 ?? "")) fail(`recorded deviation ${entry.path}: sha256 pin is required`);
    if (typeof entry.reason !== "string" || entry.reason.trim() === "") fail(`recorded deviation ${entry.path}: a reason is required`);
    if (["human_judgment_true", "coverage_verification_incomplete"].includes(entry.kind) && !entry.id) {
      fail(`recorded deviation ${entry.path}: ${entry.kind} needs an entry id`);
    }
    const key = deviationKey(entry.kind, entry.path, entry.id);
    if (seen.has(key)) fail(`recorded deviation ${entry.path}: duplicate entry`);
    seen.add(key);
  }
  return list;
}

const OWNER_CAUSE =
  "owner: Accrue maintainer; cause: v1.66 phases predate adoption of the executable-UAT contract and editing the archived file would falsify the archived v3 covered_digest; release impact: none, acceptance is recorded in the sha-pinned VERIFICATION";

// Phase 255 is an archived audience/journey research artifact. Its summary
// explicitly records completed manual source-meaning review; the inline
// checks cover structure only. Keep those judgments human instead of rewriting
// the record as if automation established them.
const PHASE255_MANUAL_REVIEW =
  "Archived audience and journey research records completed manual source-meaning review; automated checks cover structure only and must not be presented as evidence for those judgments.";
const PHASE255_MANUAL_UAT =
  "Archived Phase255 UAT records manual source review; its exact pinned content is checked for completed results and evidence but is excluded from automated UAT counts.";
const PHASE255_MANUAL_VERIFICATION =
  "Archived Phase255 verification retains six human-only checks; the paired exact-pinned UAT records six passing manual reviews, counted separately from automated evidence.";

// Phase 256's early plan summaries explicitly defer rendered visual judgments
// to plan 256-06. That later served-browser review is recorded in the Phase 256
// rendered evidence; keep the original summaries immutable and retain the
// human-only classification instead of rewriting history as automation.
const PHASE256_RENDERED_REVIEW =
  "Archived Phase 256 plan records the rendered judgment as human-only and pending a later browser review. Plan 256-06 subsequently records served font loading, theme/mark selection, composited contrast, screenshots, and the final visual review in 256-RENDERED-EVIDENCE.md and 256-UI-REVIEW.md. Preserve the archived human judgment and exact bytes; these later records are not reclassified as automated evidence.";
const PHASE256_HISTORICAL_UAT =
  "Archived Phase 256 UAT predates the generated executable-UAT format and mixes automated-check references, repository review, and owner-reported outcomes. Its exact test entries retain expected results and evidence; preserve their mixed historical provenance and exclude the entire legacy artifact from generated automated UAT counts.";

const PHASE257_OWNER_WAIVER =
  "The owner explicitly replaced manual comprehension with useful automated checks and independent expert review. Real support/billing adopter comprehension remains unmeasured and non-blocking; preserve this exact archived human-only row without claiming it passed.";
const PHASE257_HISTORICAL_UAT =
  "Archived Phase 257 UAT records six implementation/expert checks as passed and the real-operator comprehension observation as explicitly skipped under the owner's 2026-11-10 decision. Preserve the skip and its reason/evidence; it is not a pass and adopter comprehension remains unmeasured. Later phase verification closes the revised automated/expert contract without claiming the waived human outcome.";
const PHASE257_LEGACY_COVERAGE =
  "This archived plan summary predates the executable coverage block. Keep its exact report and the phase-level verification/UAT artifacts as their own evidence; this pin records missing row-level coverage and does not manufacture an automated pass.";
const PHASE258_261_LEGACY_COVERAGE =
  "This archived v1.70 plan summary predates the executable coverage block. Preserve its exact report and phase-level verification; this pin records that no row-level machine-checkable coverage was authored and does not manufacture an automated pass.";
const PHASE265_LEGACY_COVERAGE =
  "Archived Phase 265 Plan 03 retains its plan result and owner-feedback checkpoint evidence in the phase reports, but has no executable coverage block. Preserve the exact summary and do not infer a row-level automated pass.";
const LEGACY_UAT_FORMAT =
  "This archived UAT uses a table/heading format that predates the numbered executable-UAT contract. Preserve the exact artifact and its stated scope; this exception means the current parser did not count its rows as generated automated tests.";
const MISSING_ARCHIVED_UAT =
  "The archived phase has no UAT artifact at this exact verification revision. Preserve the missing-artifact fact and separately recorded phase verification; this exception does not create or count a UAT pass.";
const PHASE272_OWNER_CHECKPOINT =
  "Phase 272's numbered UAT entry is a prose owner-acceptance checkpoint linked to the detailed review record, not a generated executable UAT row. Preserve the exact manual outcome and evidence links, count the artifact as legacy, and do not count it as an automated pass.";
const ACCEPTED_PHASE25713_GAP =
  "Phase 257.13's verification remains gaps_found: six of 142 visual cases have exact matches and 136 remain unassessed. The owner accepted this limit on 2026-11-20 to proceed to Phase 258; preserve it as an accepted gap, never as a pass or evidence that the cases were reviewed.";
const MISSING_BEHAVIOR_UNVERIFIED_FIELD =
  "This archived verification predates the behavior_unverified metadata field. Its exact absence is preserved as unknown; do not infer behavior_unverified: 0 or use this waiver as a phase-quality pass.";
const PHASE265_OWNER_FEEDBACK =
  "This archived row records the owner's invoice-collection preference feedback and its source-linked disposition in 265-OWNER-REVIEW.md. Keep the human origin and scope explicit; automated checks do not establish comprehension or generalize this response to other flows.";
const PHASE2561_SAMPLE_FAILURE =
  "Archived Phase 256.1-13 explicitly records that the authorized admin-review browser lane refused fixture seeding, no specimen rendered, and truth 19 remains open/unassessed. Preserve the failed sample result and its non-pass status; this exact exception is not evidence that the acceptance criterion passed.";
const PHASE2561_LIMITED_SAMPLE =
  "Archived Phase 256.1-15 records a limited sample where all three required compositions were clipped before the relevant content; the saved-image gate did not pass and truth 19 remains open. The plan intentionally stopped before the full matrix, so its summary has no passing coverage rows. Preserve that non-pass disposition rather than manufacture coverage.";
const PHASE2561_LAUNCHER_STOP =
  "Archived Phase 256.1-16 records the sole authorized sample launcher failing before any Playwright artifact or image existed; no retry or matrix run was authorized and truth 19 remains open. Preserve this stop as incomplete evidence, not as a passing coverage result.";
const PHASE2561_PLAN17 =
  "Archived Phase 256.1-17 records one bounded sample whose structural region check failed before pixel review; no retry or full matrix followed, and truth 19 remains open. Preserve the documented terminal failure without inventing a pass row.";
const PHASE2561_PLAN18 =
  "Archived Phase 256.1-18 records focused source fixes passing but the sole authorized sample stopping before capture because the output root was absent; no retry or full matrix followed, and truth 19 remains open. Preserve the documented terminal failure without inventing a pass row.";
const PHASE2561_PLAN19 =
  "Archived Phase 256.1-19 records the one authorized full matrix as incomplete: 14 runner failures, 818 open findings, incomplete receipt, and failed order-sensitive reconciliation. The report leaves truth 19 open and explicitly prohibits retry; preserve that non-pass result.";
const PHASE2561_PLAN22 =
  "Archived Phase 256.1-22 has no executable coverage block, but its completed report documents the retained-run offline reconciliation, 20 passing tests, and existing verifiers passing. Keep that source evidence in its report; this exception only preserves the legacy summary schema and does not manufacture row-level coverage.";
const PHASE2561_HISTORICAL_UAT =
  "The archived Phase 256.1 UAT was generated on 2026-11-10 from the then-current Plans 01–12. Plans 13–22 were added afterward with their outcomes documented separately; this unchanged UAT cannot be regenerated from the current summaries because several later attempts intentionally remain failed, halted, or coverage-less. Preserve the exact old UAT as historical, exclude its rows from current generated-UAT counts, and rely on the phase's later verification artifact for its explicit 19/19 result rather than claiming this file covers later work.";

export const RECORDED_DEVIATIONS = Object.freeze(loadDeviations([
  { kind: "human_judgment_true", path: ".planning/milestones/v1.66-phases/245-rendered-baseline-and-realistic-preview/245-02-SUMMARY.md", id: "D2", sha256: "dddb49a4a0577aa1145db1cd249029ce9cfbd05194f79f2be29a9aa880efc961", reason: OWNER_CAUSE },
  { kind: "uat_missing", path: ".planning/milestones/v1.66-phases/245-rendered-baseline-and-realistic-preview/245-VERIFICATION.md", sha256: "3b7300392f21c98cca582c3528d76962d28e9b46619e622932db982e59207ba8", reason: OWNER_CAUSE },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.66-phases/246-collection-controls-and-search/246-04-SUMMARY.md", id: "D3", sha256: "734794940a0ef51524889825c275c2b2fc2264e9d97e6e5b986113c2652c5cee", reason: OWNER_CAUSE },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.66-phases/246-collection-controls-and-search/246-05-SUMMARY.md", id: "D2", sha256: "47cdb63e93113532fa892b091be8d23abc8847d529c28774ff99f37b836b1972", reason: OWNER_CAUSE },
  { kind: "summary_frontmatter_missing", path: ".planning/milestones/v1.66-phases/246-collection-controls-and-search/246-IDENTITY-GAP-SUMMARY.md", sha256: "6339556b227a392b1a30e2a1f9d4ec69d05319c9eec506c89c481baa221240d0", reason: OWNER_CAUSE },
  { kind: "uat_missing", path: ".planning/milestones/v1.66-phases/246-collection-controls-and-search/246-VERIFICATION.md", sha256: "17429373516100dee91cc7b0957a8b084da28268ae386286b12b6cb977b8e46a", reason: OWNER_CAUSE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.66-phases/247-evidence-true-details-and-analytics/247-02-SUMMARY.md", sha256: "c30821ddaeed103ab3906a0bcc366d55a98afd91c0479e14ab03e9051bb0e7e9", reason: OWNER_CAUSE },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.66-phases/247-evidence-true-details-and-analytics/247-03-SUMMARY.md", id: "D1", sha256: "bf483b29ec91dde4d6e7b20ffbd8e68b287a51fe277e82353f2829169ae9c948", reason: OWNER_CAUSE },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.66-phases/247-evidence-true-details-and-analytics/247-03-SUMMARY.md", id: "D2", sha256: "bf483b29ec91dde4d6e7b20ffbd8e68b287a51fe277e82353f2829169ae9c948", reason: OWNER_CAUSE },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.66-phases/247-evidence-true-details-and-analytics/247-03-SUMMARY.md", id: "D3", sha256: "bf483b29ec91dde4d6e7b20ffbd8e68b287a51fe277e82353f2829169ae9c948", reason: OWNER_CAUSE },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.66-phases/247-evidence-true-details-and-analytics/247-04-SUMMARY.md", id: "D1", sha256: "86bc14f3a3b3e9cfce9bf3374e032e45c607a72d04bf805912c7be30f69e471b", reason: OWNER_CAUSE },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.66-phases/247-evidence-true-details-and-analytics/247-04-SUMMARY.md", id: "D2", sha256: "86bc14f3a3b3e9cfce9bf3374e032e45c607a72d04bf805912c7be30f69e471b", reason: OWNER_CAUSE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.66-phases/247-evidence-true-details-and-analytics/247-05-SUMMARY.md", sha256: "ca10904c319cfb650e24f15c033f7a687100d50815cf51c4515cfdbf66cffe5a", reason: OWNER_CAUSE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.66-phases/247-evidence-true-details-and-analytics/247-06-SUMMARY.md", sha256: "9b52e1bc918fa2ee61b020316c82bfa088d0fcb02fe945ae3e820533c7fe8f17", reason: OWNER_CAUSE },
  { kind: "uat_missing", path: ".planning/milestones/v1.66-phases/247-evidence-true-details-and-analytics/247-VERIFICATION.md", sha256: "f926cfc5ead1e9782bbe1f2935c46f88b2d94596a0b4df49dedd358529416de7", reason: OWNER_CAUSE },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.66-phases/248-reproducible-scenarios-and-integrated-proof/248-01-SUMMARY.md", id: "D2", sha256: "0862ddfe59dfabac316028cf2e5aa0fe840815f5b33007bf35313bd61ffcd10b", reason: OWNER_CAUSE },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.66-phases/248-reproducible-scenarios-and-integrated-proof/248-02-SUMMARY.md", id: "D2", sha256: "1b5762ba1f9f90b786ef886141b33e0a64e4cfe96d70fec6dcf6d522c4beaaf2", reason: OWNER_CAUSE },
  { kind: "uat_missing", path: ".planning/milestones/v1.66-phases/248-reproducible-scenarios-and-integrated-proof/248-VERIFICATION.md", sha256: "9c6132b2b7c67fe36d41dcb0194c83705b4fa1bfb99aa05f404bddf80723c3de", reason: OWNER_CAUSE },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.69-phases/255-audience-jobs-journey-priorities/255-01-SUMMARY.md", id: "D1", sha256: "83663031ebfca7f679fe9e659595daf4b83b4387e2eb372ece978ce2a41e6e8e", reason: PHASE255_MANUAL_REVIEW },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.69-phases/255-audience-jobs-journey-priorities/255-01-SUMMARY.md", id: "D2", sha256: "83663031ebfca7f679fe9e659595daf4b83b4387e2eb372ece978ce2a41e6e8e", reason: PHASE255_MANUAL_REVIEW },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.69-phases/255-audience-jobs-journey-priorities/255-01-SUMMARY.md", id: "D3", sha256: "83663031ebfca7f679fe9e659595daf4b83b4387e2eb372ece978ce2a41e6e8e", reason: PHASE255_MANUAL_REVIEW },
  { kind: "manual_uat", path: ".planning/milestones/v1.69-phases/255-audience-jobs-journey-priorities/255-UAT.md", sha256: "c4d481b8205c83e765aa8438a27a7605110edd0cc407c4834763223c4bfcaf98", reason: PHASE255_MANUAL_UAT },
  { kind: "manual_verification", path: ".planning/milestones/v1.69-phases/255-audience-jobs-journey-priorities/255-VERIFICATION.md", sha256: "47edd04191b9b15a9387720c1e72aeb3afea406b799a9b4ff7108fdbc7c1cd64", reason: PHASE255_MANUAL_VERIFICATION },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.69-phases/256-brand-aligned-admin-shell-navigation/256-01-SUMMARY.md", id: "D3", sha256: "107cf1b00e92e460082e3b8ef9aa5b14861f7a11be0cf3406eec82b5b661077a", reason: PHASE256_RENDERED_REVIEW },
  { kind: "coverage_verification_incomplete", path: ".planning/milestones/v1.69-phases/256-brand-aligned-admin-shell-navigation/256-01-SUMMARY.md", id: "D3", sha256: "107cf1b00e92e460082e3b8ef9aa5b14861f7a11be0cf3406eec82b5b661077a", reason: PHASE256_RENDERED_REVIEW },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.69-phases/256-brand-aligned-admin-shell-navigation/256-03-SUMMARY.md", id: "D2", sha256: "28b604ac41bf7c8bd88945b4199a457b354e285269e1bd35acdb460616c89ba7", reason: PHASE256_RENDERED_REVIEW },
  { kind: "coverage_verification_incomplete", path: ".planning/milestones/v1.69-phases/256-brand-aligned-admin-shell-navigation/256-03-SUMMARY.md", id: "D2", sha256: "28b604ac41bf7c8bd88945b4199a457b354e285269e1bd35acdb460616c89ba7", reason: PHASE256_RENDERED_REVIEW },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.69-phases/256-brand-aligned-admin-shell-navigation/256-04-SUMMARY.md", id: "D2", sha256: "581d775651fa9a2637251e889690979792ea196c0b6965de05b840ff5da6e0e4", reason: PHASE256_RENDERED_REVIEW },
  { kind: "coverage_verification_incomplete", path: ".planning/milestones/v1.69-phases/256-brand-aligned-admin-shell-navigation/256-04-SUMMARY.md", id: "D2", sha256: "581d775651fa9a2637251e889690979792ea196c0b6965de05b840ff5da6e0e4", reason: PHASE256_RENDERED_REVIEW },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.69-phases/256-brand-aligned-admin-shell-navigation/256-05-SUMMARY.md", id: "D1", sha256: "7cfe993e1c7494c1d9d247770a589d5b07356ee075aa6bc6e334d86ccb9dc90e", reason: PHASE256_RENDERED_REVIEW },
  { kind: "coverage_verification_incomplete", path: ".planning/milestones/v1.69-phases/256-brand-aligned-admin-shell-navigation/256-05-SUMMARY.md", id: "D1", sha256: "7cfe993e1c7494c1d9d247770a589d5b07356ee075aa6bc6e334d86ccb9dc90e", reason: PHASE256_RENDERED_REVIEW },
  { kind: "historical_uat", path: ".planning/milestones/v1.69-phases/256-brand-aligned-admin-shell-navigation/256-UAT.md", sha256: "008e4e0635e3a14f92e8225286c7b87b64539bd7729c1f07c3180008aab06016", reason: PHASE256_HISTORICAL_UAT },
  { kind: "coverage_verification_incomplete", path: ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-13-SUMMARY.md", id: "D2", sha256: "c9a7d96ba84d169b93e6ff88fa6b4f81aced74a65c9f61d9ab3d40a4db32a17a", reason: PHASE2561_SAMPLE_FAILURE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-15-SUMMARY.md", sha256: "2a5d76d85b69f05a5f11bd87409bfe5ed8650af8eb2986ccfb9345b498897943", reason: PHASE2561_LIMITED_SAMPLE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-16-SUMMARY.md", sha256: "d737758d29463a34db052cad68359d4b2c2388b0220ad808553c75f60ba4cdb3", reason: PHASE2561_LAUNCHER_STOP },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-17-SUMMARY.md", sha256: "58bee14ed4ae5c70a16a1bc053e98addc2f63ec2a857f5c024cbe1cb8ae3107b", reason: PHASE2561_PLAN17 },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-18-SUMMARY.md", sha256: "8af4b98a5e423cdee9158f4a0703d2532da15cb6bf447831f5a89451179f771b", reason: PHASE2561_PLAN18 },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-19-SUMMARY.md", sha256: "c40c2dc6fcfdd11737e828450ecb892acfb5e405ca972375a27150583412d609", reason: PHASE2561_PLAN19 },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-22-SUMMARY.md", sha256: "6d56b2dff0ac931960baef0c17e403d4a471f1f187d9871564872a6ed6f96b48", reason: PHASE2561_PLAN22 },
  { kind: "historical_uat", path: ".planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UAT.md", sha256: "07ee57637b6c932e20957a43ea2c33d46ad8d55afb20648ecc7194c5e27d4e75", reason: PHASE2561_HISTORICAL_UAT },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.69-phases/257-customer-subscription-investigation-experience/257-01-SUMMARY.md", id: "D5", sha256: "c245b0888af7902aca8dc8fb013d2a81ed4ba8a1378875e57f9736452a5fc54d", reason: PHASE257_OWNER_WAIVER },
  { kind: "coverage_verification_incomplete", path: ".planning/milestones/v1.69-phases/257-customer-subscription-investigation-experience/257-01-SUMMARY.md", id: "D5", sha256: "c245b0888af7902aca8dc8fb013d2a81ed4ba8a1378875e57f9736452a5fc54d", reason: PHASE257_OWNER_WAIVER },
  { kind: "historical_uat", path: ".planning/milestones/v1.69-phases/257-customer-subscription-investigation-experience/257-UAT.md", sha256: "dd4d4a28374946ff1c7f7700c5f054837925c3972ffc0db2222a3968b58fde1d", reason: PHASE257_HISTORICAL_UAT },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.1-admin-scenario-design-review-and-coverage/257.1-01-SUMMARY.md", sha256: "7986fe435be5b3509c9348590c442317ac33e5cb17ee48704d639404de6410b9", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.1-admin-scenario-design-review-and-coverage/257.1-02-SUMMARY.md", sha256: "4e7c18277df15b2c2648090037d3877be2e24fe086e1d12434e144b73c7926ae", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.2-admin-shared-pattern-remediation/257.2-01-SUMMARY.md", sha256: "e834c0cef7f42513d56401d64f451a42c484fb4ffc1b6ad1e2f4de3b0339d3b9", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.2-admin-shared-pattern-remediation/257.2-02-SUMMARY.md", sha256: "2f5c8620ce48b0f41220b0961d4c4e73ffddd89f26530248084c185cbab4cd96", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.2-admin-shared-pattern-remediation/257.2-03-SUMMARY.md", sha256: "316f546bafa594ac2893fa9047e1b36d5aae181aa06e6520dca128cfd417c0ea", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.2-admin-shared-pattern-remediation/257.2-04-SUMMARY.md", sha256: "2757e33d6d81c039f517bbc9c099d488a168d426f406d4ffb603b7834619eaae", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.2-admin-shared-pattern-remediation/257.2-05-SUMMARY.md", sha256: "8a0b7f39658394d03d4a28fde0a65319774ae25cec2fc7780985d9572f93e74f", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.2-admin-shared-pattern-remediation/257.2-06-SUMMARY.md", sha256: "0852685dcb51498918f8a636f8a8c833a6ecc4e50045be9265a8b77428aee08c", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.4-record-identity-and-copy-affordances/257.4-04-SUMMARY.md", sha256: "cb0555866125d6d2f21d506a7caa800c478948b761544b2255d50ea7a556017a", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.6-recovery-queue-and-recorded-outcome-truth/257.6-05-SUMMARY.md", sha256: "92e0f33cc8454b277dff558e0b915c996216407054c64d5e8faf06a6f35e2408", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/257.12-phoenix-storybook-specimens-and-contract-documentation/257.12-04-SUMMARY.md", sha256: "a1a92fc683276cb1f3038dd479da51cb043d26841adc884918d106c0cf9b1987", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "legacy_uat_format", path: ".planning/milestones/v1.69-phases/257.2-admin-shared-pattern-remediation/257.2-UAT.md", sha256: "ce44eb8c4f7998d8ccfe7a124ceed3eb29205a5cad445f6582b203f345a40088", reason: LEGACY_UAT_FORMAT },
  { kind: "legacy_uat_format", path: ".planning/milestones/v1.69-phases/257.3-shared-filter-and-toolbar-stability/257.3-UAT.md", sha256: "19b51bda30fd7e19f4543ca3625d3bbc890735f841e218db0566663a1af1146f", reason: LEGACY_UAT_FORMAT },
  { kind: "legacy_uat_format", path: ".planning/milestones/v1.69-phases/257.4-record-identity-and-copy-affordances/257.4-UAT.md", sha256: "fe0f1f23d8e9cae0874da6c8b7940bbd783be338031da0b82f811a87982eb3b9", reason: LEGACY_UAT_FORMAT },
  { kind: "legacy_uat_format", path: ".planning/milestones/v1.69-phases/257.5-collection-summaries-and-empty-loading-error-states/257.5-UAT.md", sha256: "0f28f841eb9de90f8b4789fadd4f2236ba440b7d9fd6b4d6982eb48c165c28f2", reason: LEGACY_UAT_FORMAT },
  { kind: "legacy_uat_format", path: ".planning/milestones/v1.69-phases/257.6-recovery-queue-and-recorded-outcome-truth/257.6-UAT.md", sha256: "67369dd64773260aaf02ab93f05d3b23227f34e1ef92bd38253c601cbf387db8", reason: LEGACY_UAT_FORMAT },
  { kind: "legacy_uat_format", path: ".planning/milestones/v1.69-phases/257.7-activity-actor-and-return-context/257.7-UAT.md", sha256: "25eef90a976edaeb7ccc441100babfaa1faa8a02455e0e2eb8f443b763135777", reason: LEGACY_UAT_FORMAT },
  { kind: "legacy_uat_format", path: ".planning/milestones/v1.69-phases/257.8-webhook-failure-and-replay-reachability/257.8-UAT.md", sha256: "3c356f83a6779b6456430d2ab83b8b6c4e6c5c421cfdf9a1cdfbb560165f3063", reason: LEGACY_UAT_FORMAT },
  { kind: "legacy_uat_format", path: ".planning/milestones/v1.69-phases/257.9-connected-account-readiness-and-attention/257.9-UAT.md", sha256: "032c9e3130831c0e7705ef61176210eabeef165268b6e008607ec2cb32a1d9f7", reason: LEGACY_UAT_FORMAT },
  { kind: "uat_missing", path: ".planning/milestones/v1.69-phases/257.1-admin-scenario-design-review-and-coverage/257.1-VERIFICATION.md", sha256: "c9347fa5eac5f89cb5a4929adddcc661a38e45cb8e34f40960607ae9cee645a5", reason: MISSING_ARCHIVED_UAT },
  { kind: "uat_missing", path: ".planning/milestones/v1.69-phases/257.10-commercial-coupon-and-promotion-code-recovery/257.10-VERIFICATION.md", sha256: "69cd3f34e2895c9b9a9d0413b0408b75df501c06381be75468872e57bab0a6a9", reason: MISSING_ARCHIVED_UAT },
  { kind: "uat_missing", path: ".planning/milestones/v1.69-phases/257.11-coherent-customer-to-subscription-investigation/257.11-VERIFICATION.md", sha256: "b65158e0eeb9ae6d3b93803857ff30cd4fd777c517dab36a44dfc52970f1f32b", reason: MISSING_ARCHIVED_UAT },
  { kind: "uat_missing", path: ".planning/milestones/v1.69-phases/257.12-phoenix-storybook-specimens-and-contract-documentation/257.12-VERIFICATION.md", sha256: "018bc8ac170d037e8f0db9a5279c5def4f00bdc7b6e229659f572a743d529743", reason: MISSING_ARCHIVED_UAT },
  { kind: "uat_missing", path: ".planning/milestones/v1.69-phases/257.13-residual-billing-detail-evidence-and-legibility/257.13-VERIFICATION.md", sha256: "acba0c995cdc67f11e0ce89dd742992884aabd20002e40400e4ef9bc4a74d1a8", reason: ACCEPTED_PHASE25713_GAP },
  { kind: "verification_status_gaps_found", path: ".planning/milestones/v1.69-phases/257.13-residual-billing-detail-evidence-and-legibility/257.13-VERIFICATION.md", sha256: "acba0c995cdc67f11e0ce89dd742992884aabd20002e40400e4ef9bc4a74d1a8", reason: ACCEPTED_PHASE25713_GAP },
  { kind: "coverage_missing", path: ".planning/milestones/v1.69-phases/258-audience-led-demo-developer-entry/258-01-SUMMARY.md", sha256: "cfb359d9c0b63cee947c379ebfbe085f781cdaccfde6db7b76441f21d38c8012", reason: PHASE257_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.70-phases/259-payment-refund-whole-flow-pilot/259-01-SUMMARY.md", sha256: "cf22a01838b3a63cbbce3f8c9d22c97283e802019d3d16379c0deb1275569e50", reason: PHASE258_261_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.70-phases/260-confirmed-cross-flow-fixes/260-01-SUMMARY.md", sha256: "e1a6dd583acc9c5e7527469e3ea82a46129bff6c09022b572a7549adfb471b07", reason: PHASE258_261_LEGACY_COVERAGE },
  { kind: "coverage_missing", path: ".planning/milestones/v1.70-phases/261-diminishing-returns-checkpoint/261-01-SUMMARY.md", sha256: "006300a4f6d68d765f05a2cc1c0a878c266759d82063c3c9ee765e4f6bc87489", reason: PHASE258_261_LEGACY_COVERAGE },
  { kind: "uat_missing", path: ".planning/milestones/v1.69-phases/258-audience-led-demo-developer-entry/258-VERIFICATION.md", sha256: "9e54b0ab241265ebf4d0d35b43d9aa46513de436181baafdee4c4b2c1d43e151", reason: MISSING_ARCHIVED_UAT },
  { kind: "uat_missing", path: ".planning/milestones/v1.70-phases/259-payment-refund-whole-flow-pilot/259-VERIFICATION.md", sha256: "b5b4ea9fc6d136580e8262e0daba1a55aa0e31777528474cc074f0767b95fae0", reason: MISSING_ARCHIVED_UAT },
  { kind: "verification_behavior_unverified_missing", path: ".planning/milestones/v1.70-phases/259-payment-refund-whole-flow-pilot/259-VERIFICATION.md", sha256: "b5b4ea9fc6d136580e8262e0daba1a55aa0e31777528474cc074f0767b95fae0", reason: MISSING_BEHAVIOR_UNVERIFIED_FIELD },
  { kind: "uat_missing", path: ".planning/milestones/v1.70-phases/260-confirmed-cross-flow-fixes/260-VERIFICATION.md", sha256: "19c293940a73354a400eed3b008bd45895e7c8c38188f0d00105bb0f4106fbf9", reason: MISSING_ARCHIVED_UAT },
  { kind: "verification_behavior_unverified_missing", path: ".planning/milestones/v1.70-phases/260-confirmed-cross-flow-fixes/260-VERIFICATION.md", sha256: "19c293940a73354a400eed3b008bd45895e7c8c38188f0d00105bb0f4106fbf9", reason: MISSING_BEHAVIOR_UNVERIFIED_FIELD },
  { kind: "uat_missing", path: ".planning/milestones/v1.70-phases/261-diminishing-returns-checkpoint/261-VERIFICATION.md", sha256: "f8d8f840def7ae7b50486d9c571e32de04d19df9c58bc65ea36592dafb9c99c7", reason: MISSING_ARCHIVED_UAT },
  { kind: "verification_behavior_unverified_missing", path: ".planning/milestones/v1.70-phases/261-diminishing-returns-checkpoint/261-VERIFICATION.md", sha256: "f8d8f840def7ae7b50486d9c571e32de04d19df9c58bc65ea36592dafb9c99c7", reason: MISSING_BEHAVIOR_UNVERIFIED_FIELD },
  { kind: "uat_missing", path: ".planning/milestones/v1.71-phases/262-audit-events-record-handoff-and-filtered-return/262-VERIFICATION.md", sha256: "c4ff3dab65dbb4608c4bb337617749132b209d16accecbd020bd1fb12e919d2c", reason: MISSING_ARCHIVED_UAT },
  { kind: "uat_missing", path: ".planning/milestones/v1.71-phases/263-payment-refund-action-visibility-and-flow-parity/263-VERIFICATION.md", sha256: "8f7f2164a87141431ca61f233215ed1cb7eaa90648acbeebcdce1f17a90096bc", reason: MISSING_ARCHIVED_UAT },
  { kind: "uat_missing", path: ".planning/milestones/v1.71-phases/264-invoice-and-recent-activity-handoffs/264-VERIFICATION.md", sha256: "0d2ba4f38b2b8103d4282921ff7fc7ac8adf5859f515977b78fe59c98b5a9cd9", reason: MISSING_ARCHIVED_UAT },
  { kind: "coverage_missing", path: ".planning/milestones/v1.71-phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-03-SUMMARY.md", sha256: "b52e4e0796ce81f2242a274f5f103756824cf57c4b8b5738a6119be8adce59f3", reason: PHASE265_LEGACY_COVERAGE },
  { kind: "legacy_uat_format", path: ".planning/milestones/v1.71-phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-UAT.md", sha256: "449a13764de5dd6338470091e74e27ef6bad75b4593c12920b4c3490f25b913e", reason: LEGACY_UAT_FORMAT },
  { kind: "human_judgment_true", path: ".planning/milestones/v1.71-phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-04-SUMMARY.md", id: "D1", sha256: "fc4b69d30b6b13f41f96b2ac1bf2a4690a46a015bad8795d07f05a904931c345", reason: PHASE265_OWNER_FEEDBACK },
  { kind: "uat_missing", path: ".planning/milestones/v1.72-phases/266-event-and-recent-activity-walkthrough-reliability/266-VERIFICATION.md", sha256: "49243c92182e07aecebec3e2a33c6090ff7dd249ca6f36bc053cd49e56f78728", reason: MISSING_ARCHIVED_UAT },
  { kind: "verification_behavior_unverified_missing", path: ".planning/milestones/v1.72-phases/266-event-and-recent-activity-walkthrough-reliability/266-VERIFICATION.md", sha256: "49243c92182e07aecebec3e2a33c6090ff7dd249ca6f36bc053cd49e56f78728", reason: MISSING_BEHAVIOR_UNVERIFIED_FIELD },
  { kind: "uat_missing", path: ".planning/milestones/v1.72-phases/267-invoice-detail-explanation-and-filtered-return/267-VERIFICATION.md", sha256: "83cc274a2651243b5e57a19106b5893728d4d965e09db2a7a845d88ab5c8a08e", reason: MISSING_ARCHIVED_UAT },
  { kind: "verification_behavior_unverified_missing", path: ".planning/milestones/v1.72-phases/267-invoice-detail-explanation-and-filtered-return/267-VERIFICATION.md", sha256: "83cc274a2651243b5e57a19106b5893728d4d965e09db2a7a845d88ab5c8a08e", reason: MISSING_BEHAVIOR_UNVERIFIED_FIELD },
  { kind: "uat_missing", path: ".planning/milestones/v1.72-phases/268-seeded-storybook-review-and-next-admin-priority/268-VERIFICATION.md", sha256: "3bdb4820b8cab5e0aa1493953d3093b46b8ce7c269471811e83c60c343a4fa53", reason: MISSING_ARCHIVED_UAT },
  { kind: "verification_behavior_unverified_missing", path: ".planning/milestones/v1.72-phases/268-seeded-storybook-review-and-next-admin-priority/268-VERIFICATION.md", sha256: "3bdb4820b8cab5e0aa1493953d3093b46b8ce7c269471811e83c60c343a4fa53", reason: MISSING_BEHAVIOR_UNVERIFIED_FIELD },
  { kind: "uat_missing", path: ".planning/milestones/v1.73-phases/269-admin-pattern-inventory-and-webhook-replay/269-VERIFICATION.md", sha256: "c60974f01b3a3e0695ab6e0248b16bdda75e8d62e543e1e39b47569afcc0559b", reason: MISSING_ARCHIVED_UAT },
  { kind: "verification_behavior_unverified_missing", path: ".planning/milestones/v1.73-phases/269-admin-pattern-inventory-and-webhook-replay/269-VERIFICATION.md", sha256: "c60974f01b3a3e0695ab6e0248b16bdda75e8d62e543e1e39b47569afcc0559b", reason: MISSING_BEHAVIOR_UNVERIFIED_FIELD },
  { kind: "uat_missing", path: ".planning/milestones/v1.73-phases/270-collection-controls-and-results/270-VERIFICATION.md", sha256: "b04d47024dad73920e8776bddc13029bf8c56a9b682a1c8c3c1b6c3173738b0a", reason: MISSING_ARCHIVED_UAT },
  { kind: "verification_behavior_unverified_missing", path: ".planning/milestones/v1.73-phases/270-collection-controls-and-results/270-VERIFICATION.md", sha256: "b04d47024dad73920e8776bddc13029bf8c56a9b682a1c8c3c1b6c3173738b0a", reason: MISSING_BEHAVIOR_UNVERIFIED_FIELD },
  { kind: "uat_missing", path: ".planning/milestones/v1.73-phases/271-record-details-and-actions/271-VERIFICATION.md", sha256: "89b96902a4e3f4576a0640bbb0364c64833cdada807d07cd688c9c73949f5df1", reason: MISSING_ARCHIVED_UAT },
  { kind: "verification_behavior_unverified_missing", path: ".planning/milestones/v1.73-phases/271-record-details-and-actions/271-VERIFICATION.md", sha256: "89b96902a4e3f4576a0640bbb0364c64833cdada807d07cd688c9c73949f5df1", reason: MISSING_BEHAVIOR_UNVERIFIED_FIELD },
  { kind: "legacy_uat_format", path: ".planning/milestones/v1.73-phases/272-storybook-consistency-review/272-UAT.md", sha256: "178dde2c2111a4cdf1e091bea15b72855f40f9cc33806da268218296b5ed8786", reason: PHASE272_OWNER_CHECKPOINT },
  { kind: "verification_behavior_unverified_missing", path: ".planning/milestones/v1.73-phases/272-storybook-consistency-review/272-VERIFICATION.md", sha256: "6c6cd4fc095aaece208831e96b4e0dd43d37f621d42522d37ce514a06a21ba3a", reason: MISSING_BEHAVIOR_UNVERIFIED_FIELD }
]));

function repoRootOf(phaseDir) {
  const marker = `${path.sep}.planning${path.sep}`;
  const index = phaseDir.indexOf(marker);
  return index === -1 ? undefined : phaseDir.slice(0, index);
}

function makeWaiver(phaseDir, deviations) {
  const root = repoRootOf(phaseDir);
  const observed = new Set();
  const byKey = new Map(deviations.map((entry) => [deviationKey(entry.kind, entry.path, entry.id), entry]));
  function waive(kind, absPath, id) {
    if (!root) return false;
    const rel = path.relative(root, absPath).split(path.sep).join("/");
    const entry = byKey.get(deviationKey(kind, rel, id));
    if (!entry) return false;
    const actual = crypto.createHash("sha256").update(fs.readFileSync(absPath)).digest("hex");
    if (actual !== entry.sha256) fail(`${rel}: recorded deviation sha256 mismatch (pinned ${entry.sha256}, found ${actual})`);
    observed.add(deviationKey(kind, rel, id));
    return true;
  }
  function assertNoStale() {
    if (!root) return;
    const prefix = phaseDir + path.sep;
    for (const entry of deviations) {
      if (!path.resolve(root, entry.path).startsWith(prefix)) continue;
      if (!observed.has(deviationKey(entry.kind, entry.path, entry.id))) {
        fail(`${entry.path}: stale recorded deviation ${entry.kind}${entry.id ? ` ${entry.id}` : ""} is no longer observed; remove it`);
      }
    }
  }
  return { waive, assertNoStale };
}

export function validatePhaseDirectory(phaseDir, deviations = RECORDED_DEVIATIONS) {
  loadDeviations(deviations);
  const { waive, assertNoStale } = makeWaiver(phaseDir, deviations);
  const files = fs.readdirSync(phaseDir).sort();
  const plansDeclareNoUat = phasePlansDeclareNoUat(phaseDir);
  const uatFile = files.find((file) => /-UAT\.md$/.test(file));
  if (uatFile && plansDeclareNoUat) fail(uatFile + ": a plan declares generated_uat_artifacts: none");
  const summaries = files.filter((file) => /-SUMMARY\.md$/.test(file));
  if (summaries.length === 0) fail(`${phaseDir}: no SUMMARY files found`);

  for (const file of summaries) {
    const summaryPath = path.join(phaseDir, file);
    const source = fs.readFileSync(summaryPath, "utf8");
    let metadata;
    try {
      metadata = frontmatter(source, file);
    } catch (error) {
      if (waive("summary_frontmatter_missing", summaryPath)) continue;
      throw error;
    }
    if (scalar(metadata, "status") !== "complete") continue;

    let entries = [];
    let coverage;
    try {
      coverage = coverageBlock(metadata, file);
      entries = coverage.split(/\n(?=  - id:)/).filter((entry) => /- id:/.test(entry));
    } catch (error) {
      if (waive("coverage_missing", summaryPath)) continue;
      throw error;
    }
    if (entries.length === 0) {
      if (waive("coverage_missing", summaryPath)) continue;
      fail(`${file}: coverage has no executable entries`);
    }

    for (const entry of entries) {
      const id = entry.match(/- id:\s*([^\n]+)/)?.[1]?.trim() || "unknown";
      if (!/\n\s+human_judgment:\s*false\s*(?:\n|$)/.test(`\n${entry}`)) {
        if (!waive("human_judgment_true", summaryPath, id)) fail(`${file} coverage ${id}: human_judgment must be false`);
      }
      if (!/\n\s+ref:\s*["']?\S/.test(`\n${entry}`)) {
        if (!waive("coverage_verification_incomplete", summaryPath, id)) fail(`${file} coverage ${id}: missing verification ref`);
      }
      const statuses = [...entry.matchAll(/\n\s+status:\s*([^\s#]+)/g)].map((match) => match[1]);
      if (statuses.length === 0) {
        if (!waive("coverage_verification_incomplete", summaryPath, id)) fail(`${file} coverage ${id}: missing verification status`);
      }
      if (statuses.some((status) => status !== "pass")) {
        if (plansDeclareNoUat) {
          if (statuses.some((status) => !["pass", "fail", "unknown"].includes(status))) {
            fail(`${file} coverage ${id}: no-UAT verification statuses must be pass, fail, or unknown`);
          }
        } else if (!waive("coverage_verification_incomplete", summaryPath, id)) {
          fail(`${file} coverage ${id}: every verification status must be pass`);
        }
      }
    }
  }

  const verificationFile = files.find((file) => /-VERIFICATION\.md$/.test(file));
  let uatTests = 0;
  let manualUatTests = 0;
  let historicalUatTests = 0;
  let legacyUatArtifacts = 0;
  let missingUatArtifacts = 0;
  let manualVerificationTests = 0;
  let acceptedGapVerifications = 0;
  let incompleteVerificationMetadata = 0;
  let manualUat = false;
  if (!uatFile) {
    // Only a recorded, sha-pinned deviation pinned to this phase's VERIFICATION may waive the UAT.
    const waived = plansDeclareNoUat || (verificationFile && waive("uat_missing", path.join(phaseDir, verificationFile)));
    if (!waived) fail(`${phaseDir}: missing automated UAT artifact`);
    // A plan-level `generated_uat_artifacts: none` is an intentional contract
    // disposition, not a missing artifact. Keep the count for exact historical
    // deviations so the CLI still exposes those evidence gaps.
    if (!plansDeclareNoUat) missingUatArtifacts = 1;
  } else {
    const uatPath = path.join(phaseDir, uatFile);
    const uat = fs.readFileSync(uatPath, "utf8");
    const uatMetadata = frontmatter(uat, uatFile);
    const recordedManualUat = !/^source:\s*automated\s*$/m.test(uat) && waive("manual_uat", uatPath);
    const recordedMixedUat = !recordedManualUat && waive("mixed_uat", uatPath);
    manualUat = recordedManualUat || recordedMixedUat;
    const historicalUat = !manualUat && waive("historical_uat", uatPath);
    const legacyUatFormat = !manualUat && !historicalUat && waive("legacy_uat_format", uatPath);
    if (scalar(uatMetadata, "status") !== "complete") fail(`${uatFile}: status must be complete`);
    if (/result:\s*\[(pending|blocked|skipped|issue)\]/i.test(uat)) {
      fail(`${uatFile}: unresolved UAT result`);
    }

    const tests = uat.split(/\n(?=### \d+\.)/).slice(1);
    if (tests.length === 0 && !legacyUatFormat) fail(`${uatFile}: no UAT tests found`);
    for (const test of tests) {
      if (legacyUatFormat) continue;
      const name = test.match(/^###\s+([^\n]+)/)?.[1] || "unknown";
      if (historicalUat) {
        const result = test.match(/^result:\s*(.+)$/m)?.[1]?.trim();
        if (result === "pass" || result === "skipped") {
          if (!hasNonEmptyYamlField(test, "expected")) fail(uatFile + " " + name + ": historical UAT expected outcome is required");
          if (!hasNonEmptyYamlField(test, "evidence")) fail(uatFile + " " + name + ": historical UAT evidence is required");
          if (result === "skipped" && !hasNonEmptyYamlField(test, "reason")) fail(uatFile + " " + name + ": skipped historical UAT needs a reason");
        } else if (result === "[pass]") {
          if (!/^source:\s*automated\s*$/m.test(test)) fail(`${uatFile} ${name}: generated historical UAT source is required`);
          if (!/^verification:\s*\S.+$/m.test(test)) fail(`${uatFile} ${name}: generated historical UAT verification is required`);
        } else {
          fail(`${uatFile} ${name}: historical UAT result must be pass, skipped, or [pass]`);
        }
      } else if (manualUat) {
        if (!recordedMixedUat && /^source:\s*automated\s*$/m.test(test)) fail(`${uatFile} ${name}: manual UAT must not claim automated evidence`);
        if (!/^expected:\s*\S.+$/m.test(test)) fail(`${uatFile} ${name}: manual UAT expected outcome is required`);
        if (!/^result:\s*pass\s*$/m.test(test)) fail(`${uatFile} ${name}: manual UAT result must be pass`);
        if (!/^evidence:\s*\S.+$/m.test(test)) fail(`${uatFile} ${name}: manual UAT evidence is required`);
      } else {
        if (!/^source:\s*automated\s*$/m.test(test)) fail(`${uatFile} ${name}: source must be automated`);
        if (!/^result:\s*\[pass\]\s*$/m.test(test)) fail(`${uatFile} ${name}: result must be [pass]`);
        if (!/^verification:\s*\S.+$/m.test(test)) fail(`${uatFile} ${name}: verification evidence is required`);
      }
    }

    if (manualUat) {
      manualUatTests = tests.length;
    } else if (historicalUat) {
      historicalUatTests = tests.length;
    } else if (legacyUatFormat) {
      legacyUatArtifacts = 1;
    } else {
      const expectedUat = renderAutomatedUat(phaseDir);
      if (uat !== expectedUat) {
        fail(`${uatFile}: content does not exactly match executable SUMMARY coverage; regenerate with --write`);
      }
      uatTests = tests.length;
    }
  }

  if (!verificationFile) fail(`${phaseDir}: missing VERIFICATION artifact`);
  const verificationPath = path.join(phaseDir, verificationFile);
  const verification = fs.readFileSync(verificationPath, "utf8");
  const verificationMetadata = frontmatter(verification, verificationFile);
  const verificationStatus = scalar(verificationMetadata, "status");
  if (verificationStatus !== "passed") {
    if (verificationStatus === "gaps_found" && plansDeclareNoUat) {
      // A release-evidence phase may intentionally omit generated UAT while
      // retaining a truthful phase-level gap report. That report is valid
      // accounting; it does not make the phase or its release gate pass.
    } else if (verificationStatus === "gaps_found" && waive("verification_status_gaps_found", verificationPath)) {
      acceptedGapVerifications = 1;
    } else {
      fail(`${verificationFile}: status must be passed`);
    }
  }
  const behaviorUnverified = scalar(verificationMetadata, "behavior_unverified");
  if (behaviorUnverified !== "0") {
    if (behaviorUnverified === undefined && waive("verification_behavior_unverified_missing", verificationPath)) {
      incompleteVerificationMetadata = 1;
    } else {
      fail(`${verificationFile}: behavior_unverified must be 0`);
    }
  }
  if (hasUnresolvedHumanVerification(verification)) {
    if (!waive("manual_verification", verificationPath)) {
      fail(`${verificationFile}: human verification language remains`);
    }
    const manualItems = [...verification.matchAll(/^\s*why_human:\s*\S[^\n]*/gim)].length;
    if (!manualUat || manualItems === 0 || manualUatTests !== manualItems) {
      fail(`${verificationFile}: pinned manual verification requires a matching manual UAT result/evidence for every human check`);
    }
    manualVerificationTests = manualItems;
  }

  assertNoStale();
  return { summaries: summaries.length, uatTests, manualUatTests, historicalUatTests, legacyUatArtifacts, missingUatArtifacts, manualVerificationTests, acceptedGapVerifications, incompleteVerificationMetadata };
}

function phaseAutomationState(phaseDir) {
  const files = fs.readdirSync(phaseDir).sort();
  const plans = files.filter((file) => /-PLAN\.md$/.test(file));
  const optedPlans = plans.filter((file) => validateBackendZeroHumanPlan(fs.readFileSync(path.join(phaseDir, file), "utf8"), file));
  if (optedPlans.length === 0) return { opted: false };
  const summaries = files.filter((file) => /-SUMMARY\.md$/.test(file));
  const verificationFile = files.find((file) => /-VERIFICATION\.md$/.test(file));
  const complete = plans.length > 0 && summaries.length === plans.length && Boolean(verificationFile);
  if (complete) {
    const verification = fs.readFileSync(path.join(phaseDir, verificationFile), "utf8");
    const phaseNumber = phaseNumberFromDirectory(phaseDir);
    if (phaseNumber >= 228 && /^#{1,6}\s+.*human verification/im.test(verification)) {
      fail(`${verificationFile}: backend-zero-human verification must not contain a human-verification section`);
    }
  }
  return { opted: true, complete, plans: plans.length, optedPlans: optedPlans.length };
}

function resolvePhaseDir(root, phase) {
  const matches = phaseDirectoriesSince(root, 0)
    .filter((directory) => {
      const name = path.basename(directory);
      return name === phase || name.startsWith(`${phase}-`);
    })
    .filter((directory) => fs.readdirSync(directory).some((file) => /-SUMMARY\.md$/.test(file)));
  const activeRoot = path.join(root, ".planning", "phases") + path.sep;
  const active = matches.filter((directory) => directory.startsWith(activeRoot));
  if (active.length === 1) return active[0];
  if (active.length > 1) fail(`phase ${phase}: expected one active directory, found ${active.length}`);
  if (matches.length !== 1) fail(`phase ${phase}: expected one active or archived directory, found ${matches.length}`);
  return matches[0];
}

function phaseNumberFromDirectory(directory) {
  const match = path.basename(directory).match(/^(\d+(?:\.\d+)?)(?:-|$)/);
  return match ? Number(match[1]) : undefined;
}

function phaseDirectoriesSince(root, since) {
  const directories = [];
  const activeRoot = path.join(root, ".planning", "phases");
  if (fs.existsSync(activeRoot)) {
    for (const entry of fs.readdirSync(activeRoot, { withFileTypes: true })) {
      if (entry.isDirectory()) directories.push(path.join(activeRoot, entry.name));
    }
  }

  const milestonesRoot = path.join(root, ".planning", "milestones");
  if (fs.existsSync(milestonesRoot)) {
    for (const collection of fs.readdirSync(milestonesRoot, { withFileTypes: true })) {
      if (!collection.isDirectory() || !/-phases$/.test(collection.name)) continue;
      const collectionPath = path.join(milestonesRoot, collection.name);
      for (const entry of fs.readdirSync(collectionPath, { withFileTypes: true })) {
        if (entry.isDirectory()) directories.push(path.join(collectionPath, entry.name));
      }
    }
  }

  return directories
    .filter((directory) => {
      const phase = phaseNumberFromDirectory(directory);
      return phase !== undefined && phase >= since;
    })
    .sort((left, right) => phaseNumberFromDirectory(left) - phaseNumberFromDirectory(right));
}

function validateAllSince(root, since, write) {
  const phaseDirs = phaseDirectoriesSince(root, since).filter((directory) =>
    fs.readdirSync(directory).some((file) => /-SUMMARY\.md$/.test(file))
  );
  if (phaseDirs.length === 0) fail(`no executed phase directories found at or after ${since}`);

  let summaries = 0;
  let uatTests = 0;
  let manualUatTests = 0;
  let historicalUatTests = 0;
  let legacyUatArtifacts = 0;
  let missingUatArtifacts = 0;
  let manualVerificationTests = 0;
  let acceptedGapVerifications = 0;
  let incompleteVerificationMetadata = 0;
  for (const phaseDir of phaseDirs) {
    if (write && !hasRecordedManualUat(phaseDir)) generateAutomatedUat(phaseDir);
    const result = validatePhaseDirectory(phaseDir);
    summaries += result.summaries;
    uatTests += result.uatTests;
    manualUatTests += result.manualUatTests;
    historicalUatTests += result.historicalUatTests;
    legacyUatArtifacts += result.legacyUatArtifacts;
    missingUatArtifacts += result.missingUatArtifacts;
    manualVerificationTests += result.manualVerificationTests;
    acceptedGapVerifications += result.acceptedGapVerifications;
    incompleteVerificationMetadata += result.incompleteVerificationMetadata;
  }
  return { phases: phaseDirs.length, summaries, uatTests, manualUatTests, historicalUatTests, legacyUatArtifacts, missingUatArtifacts, manualVerificationTests, acceptedGapVerifications, incompleteVerificationMetadata };
}

function hasRecordedManualUat(phaseDir, deviations = RECORDED_DEVIATIONS) {
  if (phasePlansDeclareNoUat(phaseDir)) return true;
  const root = repoRootOf(phaseDir);
  if (!root) return false;
  const phaseNumber = path.basename(phaseDir).match(/^\d+(?:\.\d+)?/);
  if (!phaseNumber) return false;
  const uatPath = `${path.relative(root, phaseDir).split(path.sep).join("/")}/${phaseNumber[0]}-UAT.md`;
  const verificationPath = `${path.relative(root, phaseDir).split(path.sep).join("/")}/${phaseNumber[0]}-VERIFICATION.md`;
  return deviations.some((entry) => {
    if (["manual_uat", "mixed_uat", "historical_uat", "legacy_uat_format"].includes(entry.kind) && entry.path === uatPath) return true;
    return entry.kind === "uat_missing" && entry.path === verificationPath;
  });
}

function validateAllOptedIn(root, write) {
  const phaseDirs = phaseDirectoriesSince(root, 0);
  let optedPhases = 0;
  let completedPhases = 0;
  let summaries = 0;
  let uatTests = 0;
  let manualUatTests = 0;
  let historicalUatTests = 0;
  let legacyUatArtifacts = 0;
  let missingUatArtifacts = 0;
  let manualVerificationTests = 0;
  let acceptedGapVerifications = 0;
  let incompleteVerificationMetadata = 0;
  for (const phaseDir of phaseDirs) {
    const state = phaseAutomationState(phaseDir);
    if (!state.opted) continue;
    optedPhases += 1;
    if (phaseNumberFromDirectory(phaseDir) < 228) continue;
    if (!state.complete) continue;
    if (write && !hasRecordedManualUat(phaseDir)) generateAutomatedUat(phaseDir);
    const result = validatePhaseDirectory(phaseDir);
    completedPhases += 1;
    summaries += result.summaries;
    uatTests += result.uatTests;
    manualUatTests += result.manualUatTests;
    historicalUatTests += result.historicalUatTests;
    legacyUatArtifacts += result.legacyUatArtifacts;
    missingUatArtifacts += result.missingUatArtifacts;
    manualVerificationTests += result.manualVerificationTests;
    acceptedGapVerifications += result.acceptedGapVerifications;
    incompleteVerificationMetadata += result.incompleteVerificationMetadata;
  }
  if (optedPhases === 0) fail("no backend-zero-human phases found");
  return { optedPhases, completedPhases, summaries, uatTests, manualUatTests, historicalUatTests, legacyUatArtifacts, missingUatArtifacts, manualVerificationTests, acceptedGapVerifications, incompleteVerificationMetadata };
}

function phasePlansDeclareNoUat(phaseDir) {
  const plans = fs.readdirSync(phaseDir).filter((file) => /-PLAN\.md$/.test(file));
  return plans.length > 0 && plans.every((file) => {
    const source = fs.readFileSync(path.join(phaseDir, file), "utf8");
    return scalar(frontmatter(source, file), "generated_uat_artifacts") === "none";
  });
}

function currentPhase(root) {
  const state = fs.readFileSync(path.join(root, ".planning", "STATE.md"), "utf8");
  const phase = scalar(frontmatter(state, ".planning/STATE.md"), "current_phase");
  if (!phase) fail(".planning/STATE.md: current_phase is missing");
  return phase;
}

function verifyCompletedReviewState() {
  const temporaryRoot = fs.mkdtempSync(path.join(fs.realpathSync(os.tmpdir()), "executable-uat-review-state-"));
  const phaseDir = path.join(temporaryRoot, "253-review-state-fixture");
  fs.mkdirSync(phaseDir);
  const report = (items, status = "passed") => `---\nstatus: ${status}\nbehavior_unverified: 0\nhuman_verification:\n${items}\n---\n`;
  const item = (result) => `  - test: Inspect current screenshots\n    why_human: Visual judgment requires a reviewer\n${result === null ? "" : `    result: ${JSON.stringify(result)}\n`}`;
  try {
    fs.writeFileSync(path.join(phaseDir, "253-01-SUMMARY.md"), "---\nstatus: complete\ncompleted: 2026-11-04\ncoverage:\n  - id: D1\n    description: Fixture behavior\n    verification:\n      - kind: unit\n        ref: example.test.mjs#fixture\n        status: pass\n    human_judgment: false\n---\n");
    const verificationPath = path.join(phaseDir, "253-VERIFICATION.md");
    const closed = item("Accepted by the owner on 2026-11-04; warnings remain documented follow-ups.");
    fs.writeFileSync(verificationPath, report(closed));
    generateAutomatedUat(phaseDir);
    assert.doesNotThrow(() => validatePhaseDirectory(phaseDir, []));
    for (const result of [null, "pending", "deferred", "not accepted", "accepted pending more review", "accepted?"]) {
      fs.writeFileSync(verificationPath, report(item(result)));
      assert.throws(() => validatePhaseDirectory(phaseDir, []), /human verification language remains/);
    }
    fs.writeFileSync(verificationPath, report(closed + item("pending")));
    assert.throws(() => validatePhaseDirectory(phaseDir, []), /human verification language remains/);
    fs.writeFileSync(verificationPath, report(closed, "human_needed"));
    assert.throws(() => validatePhaseDirectory(phaseDir, []), /status must be passed/);
    fs.writeFileSync(verificationPath, report(closed) + "\nwhy_human: Unclassified external evidence\n");
    assert.throws(() => validatePhaseDirectory(phaseDir, []), /human verification language remains/);
  } finally {
    fs.rmSync(temporaryRoot, { recursive: true, force: true });
  }
}

function selfTest() {
  const temp = fs.mkdtempSync(path.join(os.tmpdir(), "accrue-executable-uat-"));
  const phaseTemp = path.join(temp, "218-test");
  try {
    fs.mkdirSync(phaseTemp);
    const summary = `---\nstatus: complete\ncompleted: 2026-08-03\ncoverage:\n  - id: D1\n    verification:\n      - kind: integration\n        ref: "mix test"\n        status: pass\n    human_judgment: false\n---\n`;
    const verification = `---\nstatus: passed\nbehavior_unverified: 0\nverified: 2026-08-03T00:00:00Z\n---\n`;
    fs.writeFileSync(path.join(phaseTemp, "218-01-SUMMARY.md"), summary);
    fs.writeFileSync(path.join(phaseTemp, "218-VERIFICATION.md"), verification);
    generateAutomatedUat(phaseTemp);
    validatePhaseDirectory(phaseTemp);

    fs.writeFileSync(
      path.join(phaseTemp, "218-VERIFICATION.md"),
      `${verification}\n### Human Verification Required\n\nNone. No human verification required.\n`
    );
    validatePhaseDirectory(phaseTemp);

    fs.writeFileSync(
      path.join(phaseTemp, "218-VERIFICATION.md"),
      `${verification}\nwhy_human: visual approval remains\n`
    );
    let rejected = false;
    try {
      validatePhaseDirectory(phaseTemp);
    } catch (error) {
      rejected = /human verification language remains/.test(error.message);
    }
    if (!rejected) fail("self-test: unresolved human verification was not rejected");

    fs.writeFileSync(path.join(phaseTemp, "218-VERIFICATION.md"), verification);

    const uatFile = path.join(phaseTemp, "218-UAT.md");
    const uat = fs.readFileSync(uatFile, "utf8");
    fs.writeFileSync(uatFile, uat.replace("[pass]", "[pending]"));
    rejected = false;
    try {
      validatePhaseDirectory(phaseTemp);
    } catch (error) {
      rejected = /unresolved UAT result/.test(error.message);
    }
    if (!rejected) fail("self-test: pending UAT was not rejected");

    generateAutomatedUat(phaseTemp);
    const generated = fs.readFileSync(uatFile, "utf8");
    fs.writeFileSync(uatFile, generated.replace("verification: mix test", "verification: echo fake"));
    rejected = false;
    try {
      validatePhaseDirectory(phaseTemp);
    } catch (error) {
      rejected = /does not exactly match executable SUMMARY coverage/.test(error.message);
    }
    if (!rejected) fail("self-test: hand-authored UAT evidence was not rejected");

    generateAutomatedUat(phaseTemp);
    fs.writeFileSync(
      path.join(phaseTemp, "218-02-SUMMARY.md"),
      summary.replace("status: complete", "status: incomplete")
    );
    rejected = false;
    try {
      validatePhaseDirectory(phaseTemp);
    } catch (error) {
      rejected = /every in-scope SUMMARY must have status: complete/.test(error.message);
    }
    if (!rejected) fail("self-test: incomplete SUMMARY was not rejected");

    fs.rmSync(path.join(phaseTemp, "218-02-SUMMARY.md"));
    fs.writeFileSync(
      path.join(phaseTemp, "218-01-SUMMARY.md"),
      summary.replace("completed: 2026-08-03\n", "")
    );
    rejected = false;
    try {
      generateAutomatedUat(phaseTemp);
    } catch (error) {
      rejected = /completed date is required/.test(error.message);
    }
    if (!rejected) fail("self-test: missing SUMMARY completed date was not rejected");
    fs.writeFileSync(path.join(phaseTemp, "218-01-SUMMARY.md"), summary);

    // SL-G: regenerating the UAT is a byte-level no-op -- started:/updated:
    // come from the SUMMARY's own completed: date, which does not change when
    // VERIFICATION.md is re-verified (bumping a later verified: value must
    // not perturb the UAT this generates).
    generateAutomatedUat(phaseTemp);
    const beforeRewrite = fs.readFileSync(uatFile, "utf8");
    fs.writeFileSync(
      path.join(phaseTemp, "218-VERIFICATION.md"),
      verification.replace("verified: 2026-08-03T00:00:00Z", "verified: 2026-08-04T12:00:00Z")
    );
    generateAutomatedUat(phaseTemp);
    const afterRewrite = fs.readFileSync(uatFile, "utf8");
    assert.equal(afterRewrite, beforeRewrite, "self-test: re-verifying (bumping verified:) must not change the generated UAT");
    fs.writeFileSync(path.join(phaseTemp, "218-VERIFICATION.md"), verification);

    const automatedPlan = `---\nautomation_contract: backend-zero-human\n---\n<tasks>\n<task type="auto"><verify><automated>mix test</automated></verify></task>\n</tasks>\n`;
    assert.equal(validateBackendZeroHumanPlan(automatedPlan), true);
    for (const [mutation, pattern] of [
      [automatedPlan.replace('type="auto"', 'type="checkpoint:human-verify"'), /checkpoint tasks/],
      [automatedPlan.replace('type="auto"', 'type="tracer"'), /tracer tasks/],
      [automatedPlan.replace("<automated>mix test</automated>", "<human-check>approve</human-check>"), /human verification/],
      [automatedPlan.replace("<automated>mix test</automated>", "<manual>approve</manual>"), /automated verify/],
    ]) {
      assert.throws(() => validateBackendZeroHumanPlan(mutation), pattern);
    }

    const activePlaceholder = path.join(temp, ".planning", "phases", "228-test");
    const archivedPhase = path.join(temp, ".planning", "milestones", "v9.99-phases", "228-test");
    fs.mkdirSync(activePlaceholder, { recursive: true });
    fs.mkdirSync(archivedPhase, { recursive: true });
    fs.writeFileSync(path.join(archivedPhase, "228-01-SUMMARY.md"), summary);
    assert.equal(resolvePhaseDir(temp, "228"), archivedPhase, "an empty active placeholder must not hide archived phase evidence");

    // A3: recorded, sha256-pinned deviations for archived phases.
    const sha = (file) => crypto.createHash("sha256").update(fs.readFileSync(file)).digest("hex");
    const devRoot = path.join(temp, "dev");
    const devPhase = path.join(devRoot, ".planning", "milestones", "v9.99-phases", "250-dev");
    const devRel = (name) => `.planning/milestones/v9.99-phases/250-dev/${name}`;
    const judged = summary.replace("human_judgment: false", "human_judgment: true");
    const writeDev = (summaryText, withUat) => {
      fs.rmSync(devPhase, { recursive: true, force: true });
      fs.mkdirSync(devPhase, { recursive: true });
      fs.writeFileSync(path.join(devPhase, "250-01-SUMMARY.md"), summaryText);
      fs.writeFileSync(path.join(devPhase, "250-VERIFICATION.md"), verification);
      if (withUat) generateAutomatedUat(devPhase);
    };
    const entry = (kind, name, extra = {}) => ({ kind, path: devRel(name), sha256: sha(path.join(devPhase, name)), reason: "owner: test; cause: fixture; release impact: none", ...extra });
    const expectFail = (label, pattern, run) => {
      let message = "";
      try { run(); } catch (error) { message = error.message; }
      if (!pattern.test(message)) fail(`self-test: ${label} was not rejected (got: ${message || "no error"})`);
    };

    writeDev(judged, true);
    const listedJudged = [entry("human_judgment_true", "250-01-SUMMARY.md", { id: "D1" })];
    expectFail("unlisted human_judgment: true", /human_judgment must be false/, () => validatePhaseDirectory(devPhase, []));
    // positive control: the exact listed deviation is honored
    assert.doesNotThrow(() => validatePhaseDirectory(devPhase, listedJudged));
    // a different entry id is not covered by the D1 entry
    expectFail("wrong entry id", /human_judgment must be false/, () => validatePhaseDirectory(devPhase, [entry("human_judgment_true", "250-01-SUMMARY.md", { id: "D9" })]));

    // An archived coverage row can retain a missing or explicitly unknown
    // verification only through a row-specific, exact-byte-pinned deviation.
    const incomplete = summary.replace(
      /    verification:\n[\s\S]*?    human_judgment: false/,
      "    verification:\n      - kind: manual_procedural\n        status: unknown\n    human_judgment: true"
    );
    writeDev(incomplete, false);
    const fixtureUat = [
      "---", "status: complete", "phase: 250-dev", "---", "",
      "## Tests", "", "### 1. Archived manual review",
      "expected: The source review is recorded.", "result: pass",
      "evidence: The exact row is retained as a human review.", ""
    ].join("\n");
    fs.writeFileSync(path.join(devPhase, "250-UAT.md"), fixtureUat);
    const incompleteCoverage = [
      entry("human_judgment_true", "250-01-SUMMARY.md", { id: "D1" }),
      entry("coverage_verification_incomplete", "250-01-SUMMARY.md", { id: "D1" }),
      entry("manual_uat", "250-UAT.md")
    ];
    expectFail("unlisted incomplete coverage verification", /missing verification ref/, () => validatePhaseDirectory(devPhase, [incompleteCoverage[0]]));
    assert.deepEqual(validatePhaseDirectory(devPhase, incompleteCoverage), { summaries: 1, uatTests: 0, manualUatTests: 1, historicalUatTests: 0, legacyUatArtifacts: 0, missingUatArtifacts: 0, manualVerificationTests: 0, acceptedGapVerifications: 0, incompleteVerificationMetadata: 0 });
    fs.writeFileSync(path.join(devPhase, "250-01-SUMMARY.md"), `${incomplete}\n<!-- drift -->\n`);
    expectFail("incomplete coverage verification sha256 byte drift", /sha256 mismatch/, () => validatePhaseDirectory(devPhase, incompleteCoverage));
    writeDev(judged, true);
    const staleCoverage = [entry("human_judgment_true", "250-01-SUMMARY.md", { id: "D1" }), incompleteCoverage[1]];
    expectFail("stale incomplete coverage verification entry", /stale recorded deviation/, () => validatePhaseDirectory(devPhase, staleCoverage));

    // uat_missing listed: honored, VERIFICATION checks still run
    writeDev(summary, false);
    const listedUat = [entry("uat_missing", "250-VERIFICATION.md")];
    expectFail("unlisted uat_missing", /missing automated UAT artifact/, () => validatePhaseDirectory(devPhase, []));
    assert.deepEqual(validatePhaseDirectory(devPhase, listedUat), { summaries: 1, uatTests: 0, manualUatTests: 0, historicalUatTests: 0, legacyUatArtifacts: 0, missingUatArtifacts: 1, manualVerificationTests: 0, acceptedGapVerifications: 0, incompleteVerificationMetadata: 0 });

    // A manual archived UAT stays manual and is admitted only by its exact
    // hash-pinned artifact entry; it is excluded from automated test totals.
    writeDev(judged, false);
    const manualUat = [
      "---", "status: complete", "phase: 250-dev", "---", "",
      "# Phase 250 Manual UAT", "", "## Tests", "",
      "### 1. Manual source review", "expected: Source meaning and unknowns were checked.",
      "result: pass", "evidence: The reviewer traced each claim to its cited source.", ""
    ].join("\n");
    fs.writeFileSync(path.join(devPhase, "250-UAT.md"), manualUat);
    const manualVerification = [
      "---", "status: passed", "behavior_unverified: 0", "human_verification:",
      "  - test: Manual source review", "    why_human: Source meaning requires human judgment.", "---", ""
    ].join("\n");
    fs.writeFileSync(path.join(devPhase, "250-VERIFICATION.md"), manualVerification);
    const listedManualUat = [
      entry("human_judgment_true", "250-01-SUMMARY.md", { id: "D1" }),
      entry("manual_uat", "250-UAT.md"),
      entry("manual_verification", "250-VERIFICATION.md")
    ];
    assert.equal(hasRecordedManualUat(devPhase, listedManualUat), true);
    expectFail("unlisted manual UAT", /source must be automated/, () => validatePhaseDirectory(devPhase, [listedManualUat[0]]));
    expectFail("unlisted manual verification", /human verification language remains/, () => validatePhaseDirectory(devPhase, listedManualUat.slice(0, 2)));
    assert.deepEqual(validatePhaseDirectory(devPhase, listedManualUat), { summaries: 1, uatTests: 0, manualUatTests: 1, historicalUatTests: 0, legacyUatArtifacts: 0, missingUatArtifacts: 0, manualVerificationTests: 1, acceptedGapVerifications: 0, incompleteVerificationMetadata: 0 });
    fs.writeFileSync(path.join(devPhase, "250-UAT.md"), `${manualUat}<!-- drift -->\n`);
    expectFail("manual UAT sha256 byte drift", /sha256 mismatch/, () => validatePhaseDirectory(devPhase, listedManualUat));

    writeDev(judged, true);
    expectFail("stale manual UAT entry", /stale recorded deviation/, () => validatePhaseDirectory(devPhase, listedManualUat));

    // A pre-contract UAT may mix test-level automated sources with human
    // completion records. Admit only the exact pinned artifact and count it
    // outside generated automated UAT totals.
    writeDev(judged, false);
    const mixedUat = [
      "---", "status: complete", "phase: 250-dev", "---", "",
      "## Tests", "", "### 1. Historical combined check",
      "source: automated", "expected: The check and review are recorded.",
      "result: pass", "evidence: The archived entry retains its test and review reference.", ""
    ].join("\n");
    fs.writeFileSync(path.join(devPhase, "250-UAT.md"), mixedUat);
    const listedMixedUat = [
      entry("human_judgment_true", "250-01-SUMMARY.md", { id: "D1" }),
      entry("mixed_uat", "250-UAT.md")
    ];
    expectFail("unlisted mixed historical UAT", /result must be \[pass\]/, () => validatePhaseDirectory(devPhase, [listedMixedUat[0]]));
    assert.deepEqual(validatePhaseDirectory(devPhase, listedMixedUat), { summaries: 1, uatTests: 0, manualUatTests: 1, historicalUatTests: 0, legacyUatArtifacts: 0, missingUatArtifacts: 0, manualVerificationTests: 0, acceptedGapVerifications: 0, incompleteVerificationMetadata: 0 });

    // A once-valid generated UAT can become historical when later archived
    // attempts make exact regeneration impossible. Its byte-pinned rows remain
    // schema-checked and are counted separately from current and manual UAT.
    writeDev(judged, false);
    const historicalUat = [
      "---", "status: complete", "phase: 250-dev", "source: executable-summary-coverage", "---", "",
      "## Tests", "", "### 1. 250-01-SUMMARY.md D1",
      "source: automated", "verification: mix test", "result: [pass]", ""
    ].join("\n");
    fs.writeFileSync(path.join(devPhase, "250-UAT.md"), historicalUat);
    const listedHistoricalUat = [
      entry("human_judgment_true", "250-01-SUMMARY.md", { id: "D1" }),
      entry("historical_uat", "250-UAT.md")
    ];
    expectFail("unlisted historical UAT", /content does not exactly match/, () => validatePhaseDirectory(devPhase, [listedHistoricalUat[0]]));
    assert.deepEqual(validatePhaseDirectory(devPhase, listedHistoricalUat), { summaries: 1, uatTests: 0, manualUatTests: 0, historicalUatTests: 1, legacyUatArtifacts: 0, missingUatArtifacts: 0, manualVerificationTests: 0, acceptedGapVerifications: 0, incompleteVerificationMetadata: 0 });
    fs.writeFileSync(path.join(devPhase, "250-UAT.md"), `${historicalUat}\n<!-- drift -->\n`);
    expectFail("historical UAT sha256 byte drift", /sha256 mismatch/, () => validatePhaseDirectory(devPhase, listedHistoricalUat));

    writeDev(judged, false);
    const skippedHistoricalUat = [
      "---", "status: complete", "phase: 250-dev", "source: archived-owner-review", "---", "",
      "## Tests", "", "### 1. Owner observation", "expected: A real operator would describe the task path.",
      "result: skipped", "reason: The owner waived this observation; comprehension remains unmeasured.",
      "evidence: >", "  The waiver is recorded in the linked project decision.", ""
    ].join("\n");
    fs.writeFileSync(path.join(devPhase, "250-UAT.md"), skippedHistoricalUat);
    const listedSkippedHistoricalUat = [
      entry("human_judgment_true", "250-01-SUMMARY.md", { id: "D1" }),
      entry("historical_uat", "250-UAT.md")
    ];
    expectFail("unlisted historical skipped UAT", /source must be automated/, () => validatePhaseDirectory(devPhase, [listedSkippedHistoricalUat[0]]));
    assert.deepEqual(validatePhaseDirectory(devPhase, listedSkippedHistoricalUat), { summaries: 1, uatTests: 0, manualUatTests: 0, historicalUatTests: 1, legacyUatArtifacts: 0, missingUatArtifacts: 0, manualVerificationTests: 0, acceptedGapVerifications: 0, incompleteVerificationMetadata: 0 });
    const emptyEvidenceBlock = skippedHistoricalUat.replace("  The waiver is recorded in the linked project decision.\n", "");
    assert.equal(hasNonEmptyYamlField(emptyEvidenceBlock, "evidence"), false, "empty historical UAT evidence block");

    writeDev(summary, false);
    const tableUat = [
      "---", "status: complete", "phase: 250-dev", "---", "",
      "# Archived acceptance table", "", "### 1. Owner checkpoint",
      "The owner reviewed the representative scenario and accepted the result.",
      "", "| Check | Result |", "|---|---|", "| Review | PASS |", ""
    ].join("\n");
    fs.writeFileSync(path.join(devPhase, "250-UAT.md"), tableUat);
    const listedLegacyUat = [entry("legacy_uat_format", "250-UAT.md")];
    expectFail("unlisted legacy UAT format", /source must be automated/, () => validatePhaseDirectory(devPhase, []));
    assert.equal(hasRecordedManualUat(devPhase, listedLegacyUat), true);
    assert.deepEqual(validatePhaseDirectory(devPhase, listedLegacyUat), { summaries: 1, uatTests: 0, manualUatTests: 0, historicalUatTests: 0, legacyUatArtifacts: 1, missingUatArtifacts: 0, manualVerificationTests: 0, acceptedGapVerifications: 0, incompleteVerificationMetadata: 0 });
    fs.writeFileSync(path.join(devPhase, "250-UAT.md"), `${tableUat}\n<!-- drift -->\n`);
    expectFail("legacy UAT format sha256 byte drift", /sha256 mismatch/, () => validatePhaseDirectory(devPhase, listedLegacyUat));

    fs.unlinkSync(path.join(devPhase, "250-UAT.md"));
    writeDev(summary.replace("status: pass", "status: unknown"), false);
    fs.writeFileSync(path.join(devPhase, "250-01-PLAN.md"), "---\nstatus: complete\ngenerated_uat_artifacts: none\n---\n");
    assert.equal(hasRecordedManualUat(devPhase, []), true);
    assert.doesNotThrow(() => validatePhaseDirectory(devPhase, []));
    assert.deepEqual(noUatEvidenceDisposition([devPhase]), { declaredNoUatPhases: 1, nonPassingCoverageRows: 1, gapsFoundVerificationReports: 0 });
    fs.writeFileSync(path.join(devPhase, "250-UAT.md"), tableUat);
    expectFail("UAT contradicting explicit no-UAT plan", /declares generated_uat_artifacts: none/, () => validatePhaseDirectory(devPhase, []));
    fs.unlinkSync(path.join(devPhase, "250-UAT.md"));

    // sha mismatch (byte drift) fails
    writeDev(summary, false);
    fs.writeFileSync(path.join(devPhase, "250-VERIFICATION.md"), `${verification}\n<!-- drift -->\n`);
    expectFail("sha256 byte drift", /sha256 mismatch/, () => validatePhaseDirectory(devPhase, listedUat));
    // waiver does not skip the VERIFICATION checks
    const humanNeeded = verification.replace("status: passed", "status: human_needed");
    fs.writeFileSync(path.join(devPhase, "250-VERIFICATION.md"), humanNeeded);
    expectFail("uat_missing waiver hiding a human_needed VERIFICATION", /status must be passed/, () => validatePhaseDirectory(devPhase, [entry("uat_missing", "250-VERIFICATION.md")]));
    // stale: a UAT now exists, so the uat_missing entry is no longer observed
    writeDev(summary, true);
    expectFail("stale uat_missing entry", /stale recorded deviation/, () => validatePhaseDirectory(devPhase, [entry("uat_missing", "250-VERIFICATION.md")]));
    // stale: flipped to false
    writeDev(summary, true);
    expectFail("stale human_judgment_true entry", /stale recorded deviation/, () => validatePhaseDirectory(devPhase, [entry("human_judgment_true", "250-01-SUMMARY.md", { id: "D1" })]));
    // coverage_missing / summary_frontmatter_missing are honored only when listed
    writeDev("---\nstatus: complete\ncompleted: 2026-08-03\n---\n", false);
    expectFail("unlisted coverage_missing", /missing coverage/, () => validatePhaseDirectory(devPhase, []));
    writeDev("no frontmatter here\n", false);
    expectFail("unlisted summary_frontmatter_missing", /missing YAML frontmatter/, () => validatePhaseDirectory(devPhase, []));

    // load-time rejections
    const base = { kind: "uat_missing", path: devRel("250-VERIFICATION.md"), sha256: "a".repeat(64), reason: "r" };
    expectFail("active-phase path", /only archived paths/, () => loadDeviations([{ ...base, path: ".planning/phases/250-dev/250-VERIFICATION.md" }])); // archive-sweep-exempt: synthetic negative-control path, not a live read
    expectFail("path traversal", /only archived paths/, () => loadDeviations([{ ...base, path: ".planning/milestones/../phases/x" }]));
    expectFail("empty reason", /a reason is required/, () => loadDeviations([{ ...base, reason: " " }]));
    expectFail("unknown kind", /unknown kind/, () => loadDeviations([{ ...base, kind: "everything" }]));
    expectFail("incomplete coverage deviation without id", /needs an entry id/, () => loadDeviations([{ ...base, kind: "coverage_verification_incomplete" }]));
    expectFail("missing sha256 pin", /sha256 pin is required/, () => loadDeviations([{ ...base, sha256: "" }]));
    expectFail("human_judgment_true without id", /needs an entry id/, () => loadDeviations([{ ...base, kind: "human_judgment_true" }]));
    expectFail("duplicate entry", /duplicate entry/, () => loadDeviations([base, base]));
    // the committed list is itself valid and fully archived
    assert.ok(RECORDED_DEVIATIONS.length > 0 && RECORDED_DEVIATIONS.every((e) => e.path.startsWith(".planning/milestones/")));
  } finally {
    fs.rmSync(temp, { recursive: true, force: true });
  }
  verifyCompletedReviewState();
  console.log("executable UAT contract self-test: PASS");
}

function main() {
  const args = process.argv.slice(2);
  if (args.includes("--self-test")) return selfTest();

  const phaseIndex = args.indexOf("--phase");
  const allSinceIndex = args.indexOf("--all-since");
  const allOptedIn = args.includes("--all-opted-in");
  const write = args.includes("--write");
  const root = process.env.ROOT_DIR || process.cwd();
  if (allOptedIn) {
    const result = validateAllOptedIn(root, write);
    console.log(
      `executable UAT contract: PASS (${result.optedPhases} opted-in phases, ${result.completedPhases} complete, ${result.summaries} summaries, ${result.uatTests} automated UAT tests, ${result.manualUatTests} manual UAT checks, ${result.historicalUatTests} historical UAT checks, ${result.manualVerificationTests} manual verification items)`
    );
    printEvidenceDispositions(result, phaseDirectoriesSince(root, 0));
    return;
  }
  if (allSinceIndex !== -1) {
    const since = Number(args[allSinceIndex + 1]);
    if (!Number.isFinite(since)) fail("--all-since requires a numeric phase");
    const result = validateAllSince(root, since, write);
    console.log(
      `executable UAT contract: PASS (${result.phases} phases since ${since}, ${result.summaries} summaries, ${result.uatTests} automated UAT tests, ${result.manualUatTests} manual UAT checks, ${result.historicalUatTests} historical UAT checks, ${result.manualVerificationTests} manual verification items)`
    );
    printEvidenceDispositions(result, phaseDirectoriesSince(root, since).filter((directory) =>
      fs.readdirSync(directory).some((file) => /-SUMMARY\.md$/.test(file))
    ));
    return;
  }
  const phase = phaseIndex === -1 ? currentPhase(root) : args[phaseIndex + 1];
  if (!phase) fail("--phase requires a value");

  const phaseDir = resolvePhaseDir(root, phase);
  if (write && !hasRecordedManualUat(phaseDir)) generateAutomatedUat(phaseDir);
  const result = validatePhaseDirectory(phaseDir);
  console.log(
    `executable UAT contract: PASS (phase ${phase}, ${result.summaries} summaries, ${result.uatTests} automated UAT tests, ${result.manualUatTests} manual UAT checks, ${result.historicalUatTests} historical UAT checks, ${result.manualVerificationTests} manual verification items)`
  );
  printEvidenceDispositions(result, [phaseDir]);
}

function noUatEvidenceDisposition(phaseDirs) {
  let declaredNoUatPhases = 0;
  let nonPassingCoverageRows = 0;
  let gapsFoundVerificationReports = 0;
  for (const phaseDir of phaseDirs) {
    if ((phaseNumberFromDirectory(phaseDir) ?? 0) < 228) continue;
    if (!phasePlansDeclareNoUat(phaseDir)) continue;
    declaredNoUatPhases += 1;
    const verificationFile = fs.readdirSync(phaseDir).find((file) => /-VERIFICATION\.md$/.test(file));
    if (verificationFile) {
      const verification = frontmatter(fs.readFileSync(path.join(phaseDir, verificationFile), "utf8"), verificationFile);
      if (scalar(verification, "status") === "gaps_found") gapsFoundVerificationReports += 1;
    }
    const files = fs.readdirSync(phaseDir).filter((file) => /-SUMMARY\.md$/.test(file));
    for (const file of files) {
      const metadata = frontmatter(fs.readFileSync(path.join(phaseDir, file), "utf8"), file);
      if (scalar(metadata, "status") !== "complete") continue;
      const coverage = coverageBlock(metadata, file);
      const entries = coverage.split(/\n(?=  - id:)/).filter((entry) => /- id:/.test(entry));
      for (const entry of entries) {
        const statuses = [...entry.matchAll(/\n\s+status:\s*([^\s#]+)/g)].map((match) => match[1]);
        if (statuses.some((status) => status !== "pass")) nonPassingCoverageRows += 1;
      }
    }
  }
  return { declaredNoUatPhases, nonPassingCoverageRows, gapsFoundVerificationReports };
}

function printEvidenceDispositions(result, phaseDirs = []) {
  console.log("Evidence dispositions separate from automated passes: " + JSON.stringify({
    legacyUatArtifacts: result.legacyUatArtifacts,
    missingUatArtifacts: result.missingUatArtifacts,
    acceptedVerificationGaps: result.acceptedGapVerifications,
    unknownVerificationMetadata: result.incompleteVerificationMetadata,
    ...noUatEvidenceDisposition(phaseDirs)
  }));
}

let invokedAsEntrypoint = false;
try {
  invokedAsEntrypoint = isMainModule(import.meta.url);
} catch {
  invokedAsEntrypoint = false;
}
if (invokedAsEntrypoint && process.env.NODE_TEST_CONTEXT) {
  test("executable UAT contract self-test runs clean", () => selfTest());
  test("UAT summary timestamps accept nested completed_date metadata", () => {
    const temporaryRoot = fs.mkdtempSync(path.join(fs.realpathSync(os.tmpdir()), "executable-uat-summary-date-"));
    const phaseDir = path.join(temporaryRoot, "253-summary-date-fixture");
    fs.mkdirSync(phaseDir, { recursive: true });
    try {
      fs.writeFileSync(path.join(phaseDir, "253-01-SUMMARY.md"), "---\nstatus: complete\nmetrics:\n  completed_date: 2026-10-27\ncoverage:\n  - id: D1\n    description: A fixture deliverable\n    verification:\n      - kind: unit\n        ref: example.test.mjs#fixture\n        status: pass\n    human_judgment: false\n---\n");
      fs.writeFileSync(path.join(phaseDir, "253-VERIFICATION.md"), "---\nstatus: passed\nbehavior_unverified: 0\n---\n");
      const rendered = renderAutomatedUat(phaseDir);
      assert.match(rendered, /started: 2026-10-27/);
      assert.match(rendered, /updated: 2026-10-27/);
    } finally {
      fs.rmSync(temporaryRoot, { recursive: true, force: true });
    }
  });
} else if (invokedAsEntrypoint) {
  try {
    main();
  } catch (error) {
    console.error(`executable UAT contract: FAIL: ${error.message}`);
    process.exitCode = 1;
  }
}
