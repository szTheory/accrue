---
phase: 254-recurring-quality-reviewed-fixes-and-curation
plan: "18"
subsystem: acceptance-and-ci
tags: [ci, browser-uat, reporter-capture, acceptance-evidence, cache]

requires:
  - phase: 254
    provides: Reviewed subscription fixes, coverage records, CI measurements and curation evidence
provides:
  - Final attempt-1 CI and Browser UAT measurements tied to the final source commit
  - Truthful machine-generated acceptance evidence for the seven Phase 254 requirements
  - A complete per-task verification map with executed green commands
affects: [phase-254-closeout]

requirements-completed: [CIQ-02, CIQ-03, CIQ-04, UXQ-02, UXQ-04, CURATE-01, CURATE-02]

coverage:
  - id: C1
    description: "The required owner runs the deterministic Admin guardrails, including the subscription, isolation, quality-record and fixed-point checks."
    requirement: CIQ-02
    verification:
      - kind: command
        ref: "Phase 252 retained gate passed 21/21; Phase 253 aggregate passed all 12 lanes with 151 accessibility cells; Phase 254 quality aggregate passed 5/5; final Admin owner run 41763455384 succeeded on attempt 1 at 48500df706abda8afbf760c49bf5fb0f18f00625."
        status: pass
    human_judgment: false
  - id: C2
    description: "The required Browser UAT and visual regression gate pass against the committed baseline identity and the reviewed subscription states."
    requirement: CIQ-03
    verification:
      - kind: command
        ref: "Browser UAT run 41763455382 succeeded on attempt 1 at 48500df706abda8afbf760c49bf5fb0f18f00625; the baseline-set and identity checks and Phase 211 visual gate passed, with all 32 Phase 254 visual cells retained."
        status: pass
    human_judgment: false
  - id: C3
    description: "Recurring quality cost is measured against the frozen allowances on the final source commit, with complete cell identity and timing evidence."
    requirement: CIQ-04
    verification:
      - kind: command
        ref: "The final attempt-1 CI budget check passed with 0 warnings: Browser UAT was 311 s below its 1144 s baseline and the normalized Admin guardrail measurement was 408.245 s below its 977 s baseline; all 32 visual cells (p90 878 ms) and 151 accessibility cells (p90 1888 ms) were retained."
        status: pass
    human_judgment: false
  - id: C4
    description: "Accessibility evidence covers the required subscription states and viewport/theme combinations with timing and content checks."
    requirement: UXQ-02
    verification:
      - kind: command
        ref: "Phase 254-11 edge tests and results bundles are bound into the generated acceptance record; the final Admin guardrails owner passed with the latest accessibility evidence and no dropped cells."
        status: pass
    human_judgment: false
  - id: C5
    description: "The reviewed visual corrections preserve the required design rubric, protected facts and baseline identity."
    requirement: UXQ-04
    verification:
      - kind: command
        ref: "The confirmed design review covers all seven rubric dimensions; native prohibition proof and the final visual identity gate passed; visual p90 was 878 ms across 32 retained cells, below the 1493.75 ms warning threshold."
        status: pass
    human_judgment: false
  - id: C6
    description: "The curation and selection records remain current, deterministic and consistent with the committed subscription story manifest."
    requirement: CURATE-01
    verification:
      - kind: command
        ref: "Subscription manifest fixed-point and regenerated guide comparison passed; the curation verifier, selection projection check and Phase 254 quality aggregate passed on source commit 48500df706abda8afbf760c49bf5fb0f18f00625."
        status: pass
    human_judgment: false
  - id: C7
    description: "The next-job and adopter guidance is grounded in recorded gaps, with synthetic demand kept distinct from measured evidence."
    requirement: CURATE-02
    verification:
      - kind: command
        ref: "Phase 254-16 and 254-17 evidence, the curation transparency checks and the acceptance generator all passed; all task rows are present in the 51-row Per-Task Verification Map."
        status: pass
      - kind: command
        ref: "node --test --test-reporter=tap scripts/ci/generate_phase254_acceptance.test.mjs (30/30): per-task command identities, pending-evidence validation and result references are enforced; missing evidence and the pending-summary fixtures are rejected correctly."
        status: pass
    human_judgment: false

human_judgment: false
completed: 2026-11-04
status: complete
duration: final measurement and acceptance closeout
---

# Phase 254 Plan 18: final measurement and executable acceptance

**The final required CI and Browser UAT owners passed on source head `48500df7`; all seven Phase 254 requirements have executed acceptance evidence, with the two known non-owner CI reds classified.**

## Accomplishments

- Fixed reporter capture and ExUnit startup handling, repaired the acceptance generator's pending path so it validates all available phase evidence before returning pending, and made directory-path verification normalize a trailing slash while still rejecting traversal.
- Reused the CI release-gate third-party build cache in Browser UAT, pruned first-party outputs before compiling, and bound the cache reader to the exact runtime, configuration and lock identity. The final run restored the cache in 2 s and compiled in 101 s, compared with 165 s on the prior owner run. Browser tests took 635 s, compared with 932 s previously. This is a promising improvement from one current sample; runner variance remains possible, so browser concurrency stays at one worker.
- Recorded final attempt-1 runs on `48500df706abda8afbf760c49bf5fb0f18f00625`: CI run `41763455384` and Browser UAT run `41763455382`. Both required owner jobs succeeded with `phase_owned_ok: true`.
- Browser UAT took 833 s, 311 s below its 1144 s baseline and within the 180 s allowance. All 32 visual cells passed; median was 554.5 ms and p90 was 878 ms, below its 1493.75 ms warning threshold. The normalized Admin guardrail measurement was 568.755 s against a 977 s baseline, 408.245 s below it and within the 180 s allowance. All 151 accessibility timings were retained; median was 879 ms and p90 was 1888 ms.
- Both Browser UAT cache entries hit with no misses. Browser tests had 239 passes, 43 expected skips, zero unexpected failures and zero flaky tests. The visual gate passed all 32 selected cells. No worker-count change is supported by one run, so concurrency remains unchanged.
- Classified the only two overall CI reds: SL-G matches accepted environmental known red `KR-254-06` (the main-run baseline also reports zero discovered artifacts); the parked ratchet failure is pre-existing on main run `40387584954`. Neither owner job had a red. The 254-18-02 owner checkpoint was not required; deviations `DEV-254-56` and `DEV-254-57` record final triage and the accessibility-cell budget.
- The acceptance generator validates all seven requirements and all 51 task rows. Each task has a unique result anchor in the validation record, bound to its task ID, planned-command hash, status and supporting evidence; generic plan-level or sibling-task anchors cannot mark it green. Pending mode now validates all available evidence before it reports the final summary as pending.

## Verification

- The focused acceptance generator suite passed 30/30 tests, including rejection of generic plan-level and sibling-task result references, exact command identity, missing evidence and invalid pending-state inputs.
- On source head `48500df7`, the Phase 252 retained gate passed 21/21; the Phase 253 aggregate passed all 12 lanes and retained 151 accessibility cells; the Phase 254 quality aggregate passed 5/5.
- The final Browser Playwright report recorded 239 passed, 43 expected skips, zero unexpected failures and zero flaky tests; the visual gate passed all 32 selected cells.
- The final CI budget step passed with zero warnings: the normalized owner timing was 568.755 s against the 1221.25 s warning threshold and 2397.5 s ceiling. Browser UAT used the exact shared cache (2 hits, 0 misses) and stayed within its duration allowance.
- Historical regression coverage passed: 11 Node test files and the Phase 252/253 ExUnit lanes, including the isolated Admin lane (148 tests) and host lane (4 tests). An initial combined ExUnit invocation used the wrong startup and database modes and produced setup-related failures; the corrected lane-specific invocation passed.
- `node scripts/ci/verify_ci_efficiency_contract.mjs --repo .` passed for the Browser cache contract.
- The final digest fixed-point checks passed without changing tracked digest artifacts.
- `node scripts/ci/verify_phase230_archive_invariants.mjs --repo .` passed, scanning 178 files and 68 path literals.
- `writeValidationMap` reports 51/51 green tasks, no pending task rows, and `nyquist_compliant: true` / `wave_0_complete: true`.

## Final reds and closeout

- The final attempt-1 owner jobs are green on source head `48500df706abda8afbf760c49bf5fb0f18f00625`. The overall CI run retains two classified non-owner reds: environmental SL-G (accepted as `KR-254-06`) and the parked Admin UI ratchet failure verified as pre-existing on main run `40387584954`. Neither owner failed, and no CI reruns were made.
- The user accepted the current treatments for deferred DR-254-06 (activity heading weight/accent), DR-254-07 (audit caption), and DR-254-08 (22px disclosure affordance) for this phase. These remain polish follow-ups; the screen is not described as fully polished. No implementation files changed, so the measured source head and owner results remain current.
- The configured six-pillar UI review scored 14/24. Fresh local screenshots could not be captured because Playwright could not read the npm cache; the reviewer inspected committed UAT images and the passing final CI results. No new CI or Browser UAT run was requested.
- `node scripts/ci/verify_phase230_archive_invariants.mjs --repo .` passed (178 files, 68 path literals). The first independent verification report is stale because this disposition was added after it ran. The GSD execute-phase resume must refresh the report before generating automated UAT. No Phase 255 work has started.
- Next: rerun the independent verifier on the measured source and accepted disposition, generate `254-UAT.md`, pass the executable UAT and archive checks, then close Phase 254.
