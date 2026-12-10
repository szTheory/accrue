---
phase: 273-candidate-lineage-and-source-reconciliation
plan: "01"
subsystem: release
tags: [git, source-lineage, release-readiness, evidence]
requires:
  - phase: 272-storybook-consistency-review
    provides: Completed v1.73 source and accepted owner baseline
provides:
  - Complete pinned release-to-candidate source ledger and local verifier
  - Completed-work provenance, explicit path dispositions, and SHA-bound historical CI evidence
  - Real Git parser fixtures and discriminating full-ledger corruption controls
affects: [274, 275, 276]
tech-stack:
  added: []
  patterns: [NUL-delimited Git change tuples, immutable candidate identity, grouped content-bound proof references]
key-files:
  created:
    - scripts/ci/verify_candidate_lineage.mjs
    - scripts/ci/verify_candidate_lineage.test.mjs
    - .planning/phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.json
    - .planning/phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.md
  modified:
    - .planning/phases/273-candidate-lineage-and-source-reconciliation/273-VALIDATION.md
key-decisions:
  - Preserve the locked source snapshot independently of later planning commits; Phase 274 must identify its release metadata successor.
  - Explain eight production paths with actual-delta explicit dispositions rather than inventing literal phase mentions.
  - Retain previously tracked browser evidence as historical support excluded by the package allowlist.
requirements-completed: [CAND-01, CAND-02]
coverage:
  - id: D1
    description: Complete pinned source comparison reconciles every package and repository change with grouped completion evidence or an explicit disposition.
    requirement: CAND-01
    verification:
      - kind: integration
        ref: node scripts/ci/verify_candidate_lineage.mjs --check
        status: pass
      - kind: other
        ref: 273-SOURCE-INVENTORY.md#exact-coverage-and-dispositions — semantic source-delta and provenance review
        status: pass
    human_judgment: false
  - id: D2
    description: Old PR and workflow outcomes remain bound to their tested SHA and cannot verify this candidate.
    requirement: CAND-02
    verification:
      - kind: integration
        ref: node scripts/ci/verify_candidate_lineage.mjs --check
        status: pass
      - kind: unit
        ref: scripts/ci/verify_candidate_lineage.test.mjs#complete ledger rejects each meaningful corruption
        status: pass
    human_judgment: false
  - id: D3
    description: Real Git and CLI controls prove path fidelity, fail-closed input handling, pinned revisions, and cleanup.
    verification:
      - kind: integration
        ref: node --test scripts/ci/verify_candidate_lineage.test.mjs
        status: pass
    human_judgment: false
duration: 10 min
completed: 2026-12-05
status: complete
actuals:
  tokens: 1221668
  tasks: 2
  commits: 2
plan_head_before: b70bf9142902da84dd52578d0f4f7b15accd268e
plan_head_after: bc22a99c8764674ae7ace2081ab74eb9ef5c1873
---

# Phase 273 Plan 01: Candidate lineage and source reconciliation Summary

The full post-1.7.0 source snapshot is reconciled in an exact Git change ledger, with completed-work provenance and historical CI outcomes limited to their tested revision.

## Performance

- Started: 2026-12-05T18:27:09Z
- Completed: 2026-12-05T18:36:56Z
- Tasks: 2
- Deliverable files: 5
- Focused suite: 9.807 seconds; pinned ledger check: under one second.
- Actual diff estimate: 1,221,668 tokens on the plan's chars/4 scale, measured over the realized baseline-to-task-commit diff. This large value is the exhaustive 9,822-row ledger, not a model token count. The two task commits were measured from the persisted Git baseline.

## Accomplishments

- The canonical JSON preserves 407 package change tuples and 9,415 repository tuples from published base `20a3982c2b0fe834773efcd7be803d19981a2b26` to source snapshot `fba997d62ebda741350fe0c5cd8f7829bb1bbe4d`. All three package tags match the base. Eighty-six repository renames preserve both endpoints.
- The 115 source/completion proof groups cover 298 literal-path mappings and 109 explicit package dispositions. The ledger enumerates all six completed milestones and the Event UTC task, proves their completion commits are ancestors, and preserves their prior evidence limits.
- Historical PR #58 remains a draft at `48500df706abda8afbf760c49bf5fb0f18f00625`: overall CI run `41763455384` failed; Browser UAT run `41763455382` passed. Neither result is applicable to this candidate.
- Real Git fixtures, 23 full-ledger corruption controls, and clean/invalid real CLI subjects exercise every planned edge truth. Unsupported invalid UTF-8 paths are rejected explicitly. All owned fixtures and scratch output were removed.

## Task Commits

1. Task 1 — pinned source/evidence tracer: `02f80c5bb` (`feat`).
2. Task 2 — path fidelity and SHA evidence controls: `bc22a99c8` (`test`).

Task 1's end-to-end check passed again after its commit advanced the checkout. No unexpected deletions were present in either commit.

## Verification Evidence

The following commands passed in this execution:

```text
node --check scripts/ci/verify_candidate_lineage.mjs
node --check scripts/ci/verify_candidate_lineage.test.mjs
node --test scripts/ci/verify_candidate_lineage.test.mjs
node scripts/ci/verify_candidate_lineage.mjs --check
git diff --check
```

The final focused run reported 36 passing assertions/subtests, zero failures/skips/pending tests, and 9,806.579 ms elapsed. The ledger check reported 407 package tuples, 9,415 repository tuples and 115 groups for the pinned base/candidate. It passed again after deleting all scratch output.

Controls cover real empty/single/add/modify/delete/rename Git comparisons; a cross-package move; tabs/newlines/spaces/Unicode/leading dashes; zero-padded rename similarity; actual invalid UTF-8 Git tree bytes; canonical ordering; duplicate, missing and extra rows; wrong status/path/owner; missing, escaping, ambiguous, symlinked and digest-mismatched evidence; irrelevant literal mapping; unexplained disposition; fabricated last-touch commit; missing milestone; short/different SHA; numeric run ID; altered outcome; and old-result promotion. The CLI clean copy passes while corrupt/partial JSON fails with no PASS output or success artifact.

## Semantic Provenance Review

Literal-path proof establishes documented source ownership alongside a completed summary. Explicit dispositions describe the actual retained delta and verify a real touching ancestor commit. Eight production paths needed those explicit dispositions: invoice email footer layout; Disclosure, TaxOwnershipCard, Tooltip and WebhookEndpoint presentation; legacy Storybook redirects; stored Event labels; and centralized StepUp error copy. No source defect requiring application edits was identified.

The three lockfiles retain Ecto/LiveView/Plug resolutions; Admin/Portal also advance Ecto SQL. These exact local dependencies still require Phase 275 testing. Fifty-seven earlier tracked Admin `tmp` records are historical render evidence; the package allowlist excludes that directory. They were preserved as immutable prior evidence. Phase 274 independently verifies the actual package payload.

Structural assertions verify membership, content binding, ancestry and stated relevance. They do not claim that old tests verify every current source change, measure operator comprehension, or establish remote/provider readiness. Independent phase/code review still owns its semantic sanity pass.

## Decisions Made

Used the locked full SHAs, grouped content-bound evidence and separate repository partition. Checks are read-only; no generation mode was exposed. A future archive is supported by the existing phase resolver for the default ledger and whole-number evidence references. The installed resolver does not support decimal phase slugs, so already archived decimal-phase references are validated directly with the same repository-containment and digest checks.

## Deviations from Plan

None. The first parser preflight exposed Git's zero-padded rename score (`R077`); the parser was corrected before the tracer passed. The lockfile explanation was corrected during source inspection before final handoff. These were implementation corrections inside the planned work. No application source, dependency, recurring CI lane, remote ref or PR was changed.

## Cleanup

The test harness removed all four owned Git/subject roots in finally blocks and asserted absence. `/private/tmp/accrue-phase273-execution` held the one-time assembly scripts and logs; required results are recorded above, then the directory was removed and its absence verified. All task command sessions exited. The small per-plan Git baseline ledger remains as required execution evidence. User files, active/shared services and prior evidence were preserved.

## Issues Encountered

None remaining. The Git index required the reviewed sandbox escalation for each routine task commit. The existing STATE body had `Plan: —`, so the SDK could not advance its plan position; restoring explicit `Current Plan: 1` and `Total Plans in Phase: 1` let it recognize the last plan and ready-for-verification state. Existing long historical state content was preserved. No authentication or external action gate was needed.

## Next Phase Readiness

Phase 274 can reconcile linked versions, release metadata, changelogs and the Event UTC package/install path. It must name the exact successor commit after release metadata changes; Phase 275 must run against that immutable successor and preserve any external-evidence limits. Public merge and package publication remain separate release decisions.

## Self-Check: PASSED

All five deliverables exist; both task commits are ancestors of the current branch; syntax, focused suite, exact ledger and whitespace checks passed; cleanup was verified. CAND-01 and CAND-02 are ready for independent phase verification.

## Post-plan security follow-up — 2026-12-07

The stale-verification pass found that an inherited `NODE_TEST_CONTEXT` could suppress an explicit `--check` invocation. The CLI now honors every explicit argument, and a regression control runs both the clean ledger and a retargeted ledger with `NODE_TEST_CONTEXT=1`; the clean check prints PASS and the corrupted ledger exits 1 with FAIL. The fix is pinned in local commit `e1c1ca88e`.

After the fix, syntax checks and the pinned ledger check passed, and the focused suite passed 45 tests with zero failures or skips. Independent code review resolved CR-04, the security re-audit closed all six threats, and the refreshed phase verifier passed 9/9 must-haves. No remote or package publication action was taken.
