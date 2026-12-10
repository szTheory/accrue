---
phase: "273"
slug: "candidate-lineage-and-source-reconciliation"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-05"
---

# Phase 273 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Node.js built-in node:test |
| **Config file** | None — direct Node invocation |
| **Quick run command** | node scripts/ci/verify_candidate_lineage.mjs --check |
| **Full suite command** | node --test scripts/ci/verify_candidate_lineage.test.mjs |
| **Observed runtime** | 17.22 seconds for the focused suite after review fixes; pinned ledger under one second |

---

## Sampling Rate

- **After Task 1:** Run syntax preflight and the exact pinned-tree path/status and prior-CI evidence check.
- **After Task 2 and the plan wave:** Run node --test scripts/ci/verify_candidate_lineage.test.mjs and the ledger check for the pinned base and candidate.
- **Before $gsd-verify-work:** Both requirement checks must be green.
- **Max feedback latency:** 30 seconds for focused local checks.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 273-01-01 | 01 | 1 | CAND-01, CAND-02 | T-273-01, T-273-02, T-273-03, T-273-04 | Exact pinned-tree change tuples, substantiated provenance/dispositions and SHA-bound historical outcomes. | repository assertion | node scripts/ci/verify_candidate_lineage.mjs --check | ✅ | ✅ pass |
| 273-01-02 | 01 | 1 | CAND-01, CAND-02 | T-273-01, T-273-02, T-273-03, T-273-04 | Real Git parser fixtures and corrupt/clean ledger controls discriminate all six probe edges and reject evidence transfer. | focused unit/integration | node --test scripts/ci/verify_candidate_lineage.test.mjs | ✅ | ✅ pass |

---

## Wave 0 Requirements

- [x] scripts/ci/verify_candidate_lineage.mjs — pinned identity, complete tuples, provenance and historical evidence checks.
- [x] scripts/ci/verify_candidate_lineage.test.mjs — real Git path fixtures and corrupt/clean controls.
- [x] Disposable Git and ledger subjects were removed in finally blocks; cleanup assertions passed.

---

## Manual-Only Verifications

All phase claims are checkable from local Git objects and the recorded Phase 254 evidence. No live provider, public workflow, adopter judgment, or other manual-only outcome is required.

---

## Validation Sign-Off

- [x] All tasks have automated verification or Wave 0 dependencies.
- [x] Sampling continuity: no 3 consecutive tasks without automated verification.
- [x] Wave 0 covers all missing verifier and fixture references.
- [x] No watch-mode flags.
- [x] Focused feedback latency is under 30 seconds: review-fix suite 17.22 seconds; ledger under one second.
- [x] Nyquist sampling coverage is complete for both tasks and all six explicit edge truths.

**Evidence:** Current local run on 2026-12-05 after code review fixes. Both syntax checks, the focused Node suite, 26 ledger corruption controls, real CLI clean/invalid subjects, pinned ledger check and whitespace check passed. Completion summaries must match their source phase/quick-task identity and carry authoritative completion metadata; unrelated research and completed tasks fail. A disposable Git fixture proves later milestone-index bookkeeping leaves pinned proof valid while changed proof bytes/assertions fail. The canonical ledger and source references resolve in an archived-only layout; missing/ambiguous artifacts fail. All six task-owned fixture roots were removed. Invalid UTF-8 paths fail explicitly; no generation mode exists, so checks cannot publish partial success artifacts. Semantic provenance review remains separate from structural assertion coverage.

## Nyquist Audit — 2026-12-07

The Phase 273 plan, summary, UAT, verification report, and existing test suite were checked against both mapped requirements and the nine plan truths. Existing behavior tests cover exact tuple reconciliation, parser/path edge cases, immutable revisions, completion-provenance boundaries, SHA/run-ID precision, fail-closed CLI behavior, archived evidence resolution, cleanup, and every named ledger corruption control. No uncovered behavioral requirement was found, so no test was added.

On the pinned candidate checkout (`50b4cb311692796afd7cf7cd95e4c58071b7aed2`), the two mapped commands were rerun:

- `node scripts/ci/verify_candidate_lineage.mjs --check` — passed; 407 package changes, 9,415 repository changes, and 115 evidence groups matched the pinned base/candidate.
- `node --test scripts/ci/verify_candidate_lineage.test.mjs` — 45 passed, 0 failed, 0 skipped, in 12.1 seconds. The run included the existing `main_module` tests reached through the test module's dependency graph; those passed too.
- Cheap preflight: `node --check` for the implementation and test files, plus `git diff --check` for this validation artifact — passed.

All disposable Git and ledger fixtures assert cleanup in `finally`; the test run's cleanup assertion passed. No implementation or test file was changed. CAND-01 and CAND-02 remain covered by the existing behavioral suite and repository check; semantic source provenance continues to be distinguished from structural test coverage as documented above.
