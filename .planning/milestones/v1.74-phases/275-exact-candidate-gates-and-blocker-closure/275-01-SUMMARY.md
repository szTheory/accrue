---
phase: 275-exact-candidate-gates-and-blocker-closure
plan: "01"
subsystem: release-verification
tags: [candidate-sha, ci, release-gates, phase-254]
requires:
  - phase: 274
    provides: Frozen candidate and linked-package/migration evidence
provides:
  - Exact-candidate local gate accounting for the full required workflow cohort
  - Focused archived Phase 254 acceptance-path repair and refreshed generated digests
affects: [phase-276-release-decision-handoff]
actuals:
  tokens: 2655
  tasks: 3
  commits: 1
tech-stack:
  added: []
  patterns:
    - Source changes freeze a successor and invalidate previous candidate results
key-files:
  created:
    - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs
    - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-GATE-MANIFEST.json
    - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-LOCAL-GATES.json
  modified:
    - scripts/ci/generate_phase254_acceptance.mjs
    - scripts/ci/generate_phase254_acceptance.test.mjs
requirements-completed: []
coverage:
  - id: D1
    description: Candidate gate evidence is fully accounted and tied to one source SHA; accounting is not a readiness pass.
    verification:
      - kind: other
        ref: "275-gates.mjs --verify (candidate 50b4cb311692796afd7cf7cd95e4c58071b7aed2)"
        status: pass
    human_judgment: false
  - id: D2
    description: Required gate failures and unavailable coverage remain explicit and keep the release on hold.
    verification:
      - kind: other
        ref: "275-VERIFICATION.md#Goal-achievement"
        status: pass
    human_judgment: false
duration: "Final cohort 13m08.333s; phase work spans earlier candidate attempts"
completed: 2026-12-07
status: complete
---

# Phase 275 Plan 01: Candidate local gates — Summary

The source-bound local cohort is complete on candidate `50b4cb311692796afd7cf7cd95e4c58071b7aed2` and recommends HOLD. The final candidate includes the executable-UAT contract repair, which preserves manual evidence and declared no-UAT phases without counting either as automated passes.

## Accomplishments

- Recorded and verified all six candidate groups on `50b4cb311692796afd7cf7cd95e4c58071b7aed2`; final accounting is valid with 66 proved, 0 failed, 6 skipped, and 181 non-run required-step rows.
- Repaired the Phase 254 acceptance generator to resolve archived phase evidence and refreshed the two generated selector digest files. Focused acceptance, selector, module, and projection checks pass.
- Repaired the executable-UAT contract to accept valid YAML block-scalar evidence, preserve pinned manual/historical evidence as separate counts, and validate plans that explicitly generate no UAT. Restored the original archived Phase 256 summary record and included the generated Phase 273 UAT artifact.
- Preserved compatibility limits and external gaps for Phase 276. GATE-01 and GATE-02 remain incomplete.

## Source repair

The final candidate is commit `50b4cb311692796afd7cf7cd95e4c58071b7aed2`. Its repair lineage and exact-candidate rerun are recorded in [the repair notes](./275-REPAIR-NOTES.md); per-command output is in [the local gate record](./275-LOCAL-GATES.md) and its evidence directory.

## Remaining blockers

There are no failed rows in the final local cohort. The historical Phase 256 rendered-review evidence remains human evidence and is counted separately; the accepted Phase 257.13 visual-evidence limit remains explicitly unassessed, not a visual pass. Six setup rows were skipped and 181 required rows did not run because the pinned OTP/browser/host or candidate-bound hosted/provider environment was unavailable. GitHub and provider evidence is unavailable while the candidate remains unpushed.

## Next phase readiness

Phase 276 can make the source-linked HOLD handoff. No local result should be represented as a release pass, and no public action was taken.
