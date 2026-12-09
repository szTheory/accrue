---
phase: 273-candidate-lineage-and-source-reconciliation
reviewed: 2026-12-07T15:36:49Z
depth: standard
files_reviewed: 2
files_reviewed_list:
  - scripts/ci/verify_candidate_lineage.mjs
  - scripts/ci/verify_candidate_lineage.test.mjs
findings:
  critical: 0
  warning: 0
  info: 0
  total: 0
  necessity: 0
status: clean
re_review:
  iteration: 2
  prior_findings: 3
  resolved: 3
  remaining: 0
  commits:
    - 87b675619
    - 3aa6e8219
    - 6201036c4
---

# Phase 273: Code Review Report — Current Re-review

**Reviewed:** 2026-12-07T15:36:49Z
**Depth:** standard
**Files reviewed:** 2
**Status:** clean

## Summary

This current re-review covers the `NODE_TEST_CONTEXT` entrypoint fix and its regression test. The explicit `--check` path now runs even when the variable is inherited, and the focused corruption test confirms a retargeted ledger exits nonzero. No current findings remain. Earlier review findings and their resolution history are retained below.

## Narrative Findings (AI reviewer)

The entrypoint evaluates CLI arguments before deciding whether a test-runner invocation should skip the CLI. The regression test launches an explicit check with `NODE_TEST_CONTEXT=1`, retargets the candidate SHA, and requires exit status 1 plus the checker failure message. The focused test passed; syntax checks for both reviewed files also passed.

## Resolved Finding From Previous Re-review

### CR-04 — resolved: test-runner environment silently bypassed the release check

**File:** `scripts/ci/verify_candidate_lineage.mjs:219-220`
**Resolution:** The CLI now parses `process.argv.slice(2)` before the test-context condition and only suppresses execution when test context is active and there are no arguments. The new test proves an explicit corrupted-ledger check does not get swallowed by inherited test context.
**Verification:** `node --check` for both changed files and `node --test --test-name-pattern='an explicit CLI check still rejects a retargeted ledger when NODE_TEST_CONTEXT is set' scripts/ci/verify_candidate_lineage.test.mjs` passed.

## Earlier Review Findings and Resolution

### CR-01 — resolved: Research could satisfy every completion reference

**Original classification:** BLOCKER  
**Original location:** `scripts/ci/verify_candidate_lineage.mjs:94` before fixes  
**Fix:** `87b675619`

The original check accepted a generic `## Summary` heading as completion and validated source/completion files independently. Replacing all 115 completion objects in memory with Phase 273 research and its correct digest returned success. Replacing them with the unrelated completed Event UTC task also passed.

The current `validateCompletion()` at `scripts/ci/verify_candidate_lineage.mjs:98` requires matching source phase/quick-task identity, a supported summary filename, frontmatter, and authoritative completion metadata. Phase summaries require the matching phase and numeric plan metadata; explicit incomplete status is rejected, while the established legacy nonempty `requirements-completed` convention is supported when status is absent. Quick tasks require `SUMMARY.md` with `status: complete`. Same-phase multi-plan relationships remain permitted.

Independent current controls confirmed that the clean full ledger passes and both original all-group substitutions fail with a completion-identity error. Source review confirmed that same-phase research cannot pass the summary-type check. The focused tests cover current groups, incomplete/empty metadata, research substitution, and unrelated completed-task substitution.

### WR-01 — resolved: Milestone completion would invalidate the pinned inventory

**Original classification:** WARNING  
**Original location:** `scripts/ci/verify_candidate_lineage.mjs:73` before fixes  
**Fix:** `3aa6e8219`

The v1.68 record previously hashed current `.planning/MILESTONES.md` in full. Normal milestone completion appends unrelated entries, which would invalidate that digest despite unchanged historical proof.

The record now names the exact pinned candidate revision. `checkEvidence()` at `scripts/ci/verify_candidate_lineage.mjs:76` validates the full revision and repository-relative path, requires a Git blob, then verifies its immutable bytes and assertion. This Git-object path does not traverse working-tree symlinks. The v1.68 work row additionally requires that exact candidate revision at line 176, so its historical authority cannot silently move with checkout bookkeeping.

Independent current controls accepted the pinned blob and rejected retargeting the row to the release base. Reviewed the focused disposable-Git control that adds later milestone bookkeeping, proves the historical blob still passes, and rejects altered digests, assertions, and revisions.

### WR-02 — resolved: Focused suite would fail after phase archiving

**Original classification:** WARNING  
**Original location:** `scripts/ci/verify_candidate_lineage.test.mjs:71` before fixes  
**Fix:** `6201036c4`

The tests previously read the active-only ledger path at import time and repeated direct path joins when checking canonical bytes and group sources. Normal phase archiving would cause ENOENT before the suite ran.

The CLI and tests now share `loadLedger()` at `scripts/ci/verify_candidate_lineage.mjs:73`. Test byte-preservation checks use the resolved ledger path, and group-source reads use `safeReference()`. The research-substitution helper also resolves its artifact, so that negative control remains runnable after archiving. Reviewed the archived-only fixture at `scripts/ci/verify_candidate_lineage.test.mjs:169`, including missing and ambiguous archive cases. No active-only direct ledger/evidence lookup remains in the focused suite.

## Prior Review Evidence and Limits

Reused the recorded passing focused suite and exact-ledger checks from the fix report; did not repeat the full suite. Independently ran targeted in-memory current controls: the complete clean ledger passed with 407 package and 9,415 repository records; all-group research substitution failed; all-group unrelated completed-task substitution failed; retargeted milestone-index revision failed; and the exact pinned milestone blob passed. Inspected all changed source and test paths for the three fixes and the immutable evidence row.

The CR-04 fix and regression test are present in the reviewed source. The clean pinned ledger check and full focused suite passed after the fix; no current review findings remain. Temporary Git and subject fixtures were removed by the suite. This report does not replace the required phase verification.

_Reviewer: the agent (gsd-code-reviewer)_
