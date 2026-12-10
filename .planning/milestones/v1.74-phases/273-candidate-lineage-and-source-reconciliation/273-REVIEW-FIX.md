---
phase: 273-candidate-lineage-and-source-reconciliation
fixed_at: 2026-12-05T18:48:22Z
review_path: .planning/phases/273-candidate-lineage-and-source-reconciliation/273-REVIEW.md
iteration: 1
findings_in_scope: 3
fixed: 3
skipped: 0
status: all_fixed
---

# Phase 273: Code Review Fix Report

All three findings were fixed in separate commits. No application source or external service was changed.

## Fixed Issues

### CR-01: Non-completion research can satisfy every completion reference

**Files modified:** `scripts/ci/verify_candidate_lineage.mjs`, `scripts/ci/verify_candidate_lineage.test.mjs`  
**Commit:** `87b675619`  
**Status:** fixed: requires human verification — completion-eligibility logic; independent review should confirm the supported historical metadata conventions.

The verifier now requires a supported plan/quick-task summary, binds its source phase or quick-task identity, and checks phase/plan frontmatter plus authoritative completion metadata. A generic heading cannot establish completion. Same-phase multi-plan references remain valid. All 115 current groups, including the Event UTC quick task, pass the clean control; changed pending/empty completion metadata fails. Full-ledger substitutions with Phase 273 research and the unrelated completed Event quick task both fail.

### WR-01: Normal milestone completion invalidates the pinned inventory

**Files modified:** `scripts/ci/verify_candidate_lineage.mjs`, `scripts/ci/verify_candidate_lineage.test.mjs`, `273-SOURCE-INVENTORY.json`  
**Commit:** `3aa6e8219`  
**Status:** fixed: requires human verification — historical evidence-binding logic; automated Git controls cover the reported regression.

The v1.68 milestone-index reference now includes the pinned candidate revision. Its digest and assertion are checked against that immutable Git blob, with the ledger requiring the exact candidate tree for this record. A disposable Git repository demonstrates that committing unrelated later milestone bookkeeping leaves the historical proof valid, while altered digests, assertions, or retargeted bytes fail. This does not refresh the digest after unrelated bookkeeping.

### WR-02: Focused suite fails after normal phase archiving

**Files modified:** `scripts/ci/verify_candidate_lineage.mjs`, `scripts/ci/verify_candidate_lineage.test.mjs`, `273-SOURCE-INVENTORY.md`, `273-VALIDATION.md`  
**Commit:** `6201036c4`  
**Status:** fixed: requires human verification — archive-resolution logic; automated archived-only controls cover the reported regression.

The CLI and tests share the archive-aware canonical loader. Canonical byte-preservation controls use the resolved ledger path, and group-source reads use the same contained evidence resolver. An archived-only fixture loads both the canonical ledger and a source artifact. Removing the artifact or creating multiple archive matches fails explicitly. The inventory and validation contract record the review-fix evidence.

## Verification and Cleanup

Verification ran in the main checkout because `workflow.use_worktrees=false`; no worktree or temporary branch was created. Both JavaScript syntax checks and the scoped whitespace check passed before the focused runs. The final focused suite passed all 42 assertions/subtests in 17.218 seconds, including 26 full-ledger corruption controls. The exact pinned ledger check passed and still reports 407 package tuples, 9,415 repository tuples and 115 proof groups. It passed again after all fix commits and cleanup.

Tests ran through background command sessions with output in `/private/tmp/accrue-phase273-review-fixes`. The harness asserts removal of all six owned fixture roots. Required evidence is recorded here and in VALIDATION; the scratch log directory was then removed and its absence verified. Every owned command session exited. No source changes remain uncommitted; REVIEW and this report are intentionally left for the orchestrator's evidence commit and independent re-review.

No findings were skipped. Independent review and phase verification remain the next gates; the logic-verification status above is a review flag, not a request for the owner to repeat automated checks.
