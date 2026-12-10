---
gsd_state_version: "1.0"
milestone: v1.74
milestone_name: Release Readiness and Candidate Integration
status: Awaiting next milestone
stopped_at: v1.74 archived 2026-12-10 after 1.8.0 was published; no next milestone chosen
last_updated: "2026-12-10T21:57:38.693Z"
last_activity: 2026-12-10
last_activity_desc: Milestone v1.74 completed and archived
state_head: decd205100dab1040d17a2fd9d1a7fcb1482b82b
progress:
  total_phases: 4
  completed_phases: 4
  total_plans: 5
  completed_plans: 5
  percent: 100
current_phase: 276
current_phase_name: Release decision handoff
---

# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-12-10)

**Core value:** A Phoenix developer can install Accrue and its companion admin UI and launch a real SaaS with subscription billing on day one, without avoidable integration or release risk.
**Current focus:** None. v1.74 is archived and `accrue`, `accrue_admin` and `accrue_portal` 1.8.0 are published. No next milestone is chosen; the repository is at rest. Dormant seeds carry the open follow-ups.
**Cross-project knowledge:** [Scrypath handoff verification](notes/2026-11-18-scrypath-handoff-verification.md) records the locally verified UI, Storybook, and dependency lessons; its confirmed token-parity and dependency findings are tracked in the pending todos below.

**Latest completed milestone:** v1.74 Release Readiness and Candidate Integration is archived with a `tech_debt` override closeout (2026-12-10). GATE-01 is passed with known limits: six tests outside default hosted CI were accepted as limits by the maintainer and were not run. [Audit](milestones/v1.74-MILESTONE-AUDIT.md) · [Roadmap](milestones/v1.74-ROADMAP.md) · [Requirements](milestones/v1.74-REQUIREMENTS.md) · [Release outcome](milestones/v1.74-phases/276-release-decision-handoff/276-RELEASE-OUTCOME.md)
**Previous milestone:** v1.69 Audience & Brand-Aligned Admin Experience is archived locally with a `tech_debt` override closeout. The audit records 16/16 requirements, 17/18 phase verifications, 5/5 integration seams, and 5/5 end-to-end flows. See [the v1.69 milestone audit](milestones/v1.69-MILESTONE-AUDIT.md).
**Previous milestone:** v1.73 Admin UI Consistency passed its audit and is archived locally. [Audit](milestones/v1.73-MILESTONE-AUDIT.md) · [Roadmap](milestones/v1.73-ROADMAP.md) · [Requirements](milestones/v1.73-REQUIREMENTS.md)
**Previous milestone:** v1.72 Admin Invoice Investigation and Storybook Reliability passed its audit and is archived locally. [Audit](milestones/v1.72-MILESTONE-AUDIT.md)
**Previous milestone:** v1.71 Systematic Admin UI Quality is archived locally. [Audit](milestones/v1.71-MILESTONE-AUDIT.md)
**Previous Admin milestone:** v1.70 Admin UI Quality Continuation is archived locally. [Milestone audit](milestones/v1.70-MILESTONE-AUDIT.md)
**Accepted evidence limit:** Phase 257.13 remains `gaps_found`: six of 142 assigned visual cases have exact current visual-region matches and 136 remain unassessed. The owner accepted this limit on 2026-11-20. Operator comprehension remains unmeasured and nonblocking under the approved automated-check and independent-review contract.
**Delivery boundary:** Local implementation, verification and milestone archive. The mounted browser and refund checks used isolated test data and the Fake processor.
**Next action:** None scheduled. No next milestone is chosen and Admin and operator UI work stays deferred. Reopen through `/gsd-new-milestone` only when scope is chosen. Open follow-ups live in two dormant seeds: [SEED-261210-wpy](seeds/SEED-261210-wpy-periodic-run-of-six-candidate-tests.md) (periodic run of the six tests default hosted CI skips) and [SEED-261209-ci1](seeds/SEED-261209-ci1-ci-fail-fast-and-feedback-latency.md) (CI fail-fast, with a note on three unrelated flakes seen on `main`). Release history for 1.8.0 is in the [release outcome](milestones/v1.74-phases/276-release-decision-handoff/276-RELEASE-OUTCOME.md); the 2026-12-09 `dbb8fad9` failure history is in the archived Phase 275 [failure record](milestones/v1.74-phases/275-exact-candidate-gates-and-blocker-closure/275-DBB8-HOSTED-FAILURES.md).

[Pre-kickoff worktree checkpoint and wider verification findings](notes/2026-11-21-pre-milestone-worktree-checkpoint.md)

## Historical archive directories

Five historical working directories remain under `.planning/phases` (200, 233, 240, 246, and 256.1), each with an existing archive under its original milestone. The v1.71 cleanup archived only Phases 262–265.

v1.71 continued at Phase 262 from the authoritative v1.70 archive. The installed GSD init query's v1.67 completion/archive pointer is stale. The kickoff used GSD's scoped milestone state writer and skipped the stock unscoped `phases.clear` to preserve those four folders; no global GSD installation change is required for planning. [Integrity note](notes/2026-11-21-admin-ui-quality-continuation.md#gsd-kickoff-integrity-note-21-november-2026)

v1.72 continued at Phase 266 from the v1.71 archive and moved only Phases 266–268 at close.

v1.73 moved only Phases 269–272 into its archive. The retained historical phase directories remain in their original paths.

v1.74 moved only Phases 273–276 into its archive (`milestones/v1.74-phases/`); the retained historical phase directories remain in their original paths. It continued at Phase 273 from the authoritative v1.73 roadmap and state; the installed GSD init query's v1.72 completion/archive pointer was stale. The kickoff skipped unscoped `phases.clear`, preserving all five historical directories.

## Deferred Verification

The owner accepted the specific visual-evidence deferral on 2026-11-20 to unblock Phase 258. Phase 257.13 remains `gaps_found`; 136 of 142 assigned visual cases are unassessed. Resume closure only if new evidence or a concrete defect warrants it.

| Phase | State | Resume |
|-------|-------|--------|
| 257.13 | verification_deferred_gaps | $gsd-plan-phase 257.13 --gaps |

## Current Position

Phase: Milestone v1.74 complete
Plan: —
Status: Awaiting next milestone (none chosen)
Last activity: 2026-12-10 — Milestone v1.74 completed and archived; 1.8.0 published
Progress: [██████████] 100%

## Performance Metrics

**Velocity:**

- Total plans completed: 274
- Average duration: —
- Total execution time: —

**By Phase:**

| Phase | Plans | Total | Avg/Plan |
|-------|-------|-------|----------|
| 229. Repository Truth & Recovery Safety | 0 | — | — |
| 230. Reviewable History Integration | 0 | — | — |
| 231. Exact-SHA Release Gate Proof | 0 | — | — |
| 232. Bounded Hygiene & Release Handoff | 0 | — | — |
| 229 | 20 | - | - |
| 230 | 7 | - | - |
| 232 | 11 | - | - |
| 233 | 7 | - | - |
| 234 | 8 | - | - |
| 235 | 6 | - | - |
| 236 | 6 | - | - |
| 237 | 8 | - | - |
| 238 | 5 | - | - |
| 239 | 5 | - | - |
| 240 | 6 | - | - |
| 241 | 8 | - | - |
| 242 | 7 | - | - |
| 243 | 3 | - | - |
| 244 | 4 | - | - |
| 245 | 3 | - | - |
| 246 | 6 | - | - |
| 247 | 8 | - | - |
| 248 | 2 | - | - |
| 252 | 10 | - | - |
| 253 | 6 | - | - |
| 254 | 18 | - | - |
| 255 | 1 | - | - |
| 256 | 6 | - | - |
| 256.1 | 12 | - | - |
| 257 | 8 | - | - |
| 257.1 | 12 | - | - |
| 257.2 | 6 | - | - |
| 257.3 | 6 | - | - |
| 257.4 | 4 | - | - |
| 257.5 | 7 | - | - |
| 257.6 | 5 | - | - |
| 257.7 | 4 | - | - |
| 257.8 | 2 | - | - |
| 257.9 | 3 | - | - |
| 257.10 | 3 | - | - |
| 257.11 | 3 | - | - |
| 257.12 | 4 | - | - |
| 258 | 1 | - | - |
| 259 | 1 | - | - |
| 260 | 1 | - | - |
| 261 | 1 | - | - |
| 262 | 3 | - | - |
| 263 | 3 | - | - |
| 264 | 2 | - | - |
| 265 | 4 | - | - |
| 266 | 1 | - | - |
| 267 | 1 | - | - |
| 268 | 2 | - | - |
| 270 | 1 | - | - |
| 271 | 1 | - | - |
| 272 | 1 | - | - |
| 273 | 1 | - | - |
**Per-Plan Metrics:**

| Plan | Duration | Tasks | Files |
|------|----------|-------|-------|
| Phase 229 P01 | 10min | 2 tasks | 6 files |
| Phase 229 P02 | 15min | 2 tasks | 2 files |
| Phase 229-repository-truth-recovery-safety P03 | 16min | 2 tasks | 3 files |
| Phase 229 P04 | 35min | 2 tasks | 7 files |
| Phase 229 P05 | 20m | 2 tasks | 1 files |
| Phase 229 P06 | 13m | 2 tasks | 1 files |
| Phase 229 P08 | 9min | 2 tasks | 3 files |
| Phase 229 P07 | 20m | 2 tasks | 2 files |
| Phase 229 P09 | 40min | 2 tasks | 3 files |
| Phase 229 P10 | 10 min | 2 tasks | 1 files |
| Phase 229 P11 | 10 min | 2 tasks | 2 files |
| Phase 229 P12 | 7min | 2 tasks | 1 files |
| Phase 229 P13 | 11min | 2 tasks | 2 files |
| Phase 229 P14 | 15min | 2 tasks | 5 files |
| Phase 229 P15 | 11min | 2 tasks | 3 files |
| Phase 229 P16 | 10min | 2 tasks | 1 files |
| Phase 230 P01 | ~50min | 3 tasks | 4 files |
| Phase 230 P02 | ~2h | 2 tasks | 7 files |
| Phase 230 P03 | ~90 min | 3 tasks | 5 files |
| Phase 230 P05 | 40 min | 3 tasks | 7 files |
| Phase 230 P04 | ~110 min | 3 tasks | 5 files |
| Phase 230 P06 | ~4h | 3 tasks | 13 files |
| Phase 230 P07 | ~65 min | 3 tasks | 6 files |
| Phase 231 P01 | 55min | 2 tasks | 2 files |
| Phase 231 P02 | 70min | 3 tasks | 3 files |
| Phase 231 P04 | 70min | 3 tasks | 5 files |
| Phase 231 P03 | 3h05min | 3 tasks | 5 files |
| Phase 231 P05 | 70min | 2 tasks | 3 files |
| Phase 231 P06 | ~90min | 3 tasks | 3 files |
| Phase 232 P02 | 95min | 3 tasks | 24 files |
| Phase 232 P03 | ~80min | 3 tasks | 22 files |
| Phase 232 P04 | ~40min | 3 tasks | 4 files |
| Phase 232 P05 | ~45min | 3 tasks | 5 files |
| Phase 232 P06 | ~35min | 3 tasks | 3 files |
| Phase 232 P08 | ~140min | 3 tasks | 8 files |
| Phase 232-bounded-hygiene-release-handoff P09 | ~25min | 3 tasks | 2 files |
| Phase 232 P10 | 3h20min | 3 tasks | 7 files |
| Phase 233 P04 | 25min | 3 tasks | 7 files |
| Phase 233 P01 | 26min | 2 tasks | 11 files |
| Phase 233 P06 | 19min | 2 tasks | 5 files |
| Phase 233 P02 | 26min | 2 tasks | 17 files |
| Phase 233 P03 | 13min | 2 tasks | 15 files |
| Phase 233 P07 | 17min | 2 tasks | 13 files |
| Phase 233 P05 | 26min | 2 tasks | 19 files |
| Phase 233 P05 | 59min | 2 tasks | 26 files |
| Phase 234 P01 | 12m | 2 tasks | 12 files |
| Phase 234 P02 | 7min | 2 tasks | 4 files |
| Phase 234 P07 | 7min | 2 tasks | 13 files |
| Phase 234 P03 | 15min | 2 tasks | 13 files |
| Phase 234 P04 | 6min | 2 tasks | 2 files |
| Phase 234 P05 | 15min | 2 tasks | 3 files |
| Phase 234 P06 | 24min | 2 tasks | 10 files |
| Phase 234 P08 | 21min | 3 tasks | 21 files |
| Phase 235 P01 | 20 min | 2 tasks | 3 files |
| Phase 235 P02 | 12min | 3 tasks | 10 files |
| Phase 235 P03 | 10min | 2 tasks | 7 files |
| Phase 235 P04 | 17 | 2 tasks | 7 files |
| Phase 235 P05 | 13 minutes | 2 tasks | 6 files |
| Phase 235 P06 | 60min | 2 tasks | 6 files |
| Phase 236 P01 | 12 min | 2 tasks | 4 files |
| Phase 236 P02 | 15min | 2 tasks | 11 files |
| Phase 236 P04 | 9 min | 2 tasks | 6 files |
| Phase 236 P04 | 12 min | 2 tasks | 8 files |
| Phase 236 P03 | 18min | 2 tasks | 10 files |
| Phase 236 P06 | 42min | 3 tasks | 6 files |
| Phase 237 P01 | 3min | 2 tasks | 1 files |
| Phase 237 P02 | 4min | 2 tasks | 2 files |
| Phase 237 P03 | 5min | 2 tasks | 1 files |
| Phase 237 P04 | 6 min | 2 tasks | 5 files |
| Phase 237 P06 | 12min | 2 tasks | 4 files |
| Phase 237 P07 | 11min | 2 tasks | 9 files |
| Phase 237 P05 | 9m | 2 tasks | 2 files |
| Phase 237 P08 | 16min | 2 tasks | 10 files |
| Phase 238 P01 | 7min | 2 tasks | 5 files |
| Phase 238 P02 | 12min | 3 tasks | 8 files |
| Phase 238 P03 | 5min | 2 tasks | 5 files |
| Phase 238 P04 | 8min | 2 tasks | 4 files |
| Phase 238 P5 | 11min | 3 tasks | 6 files |
| Phase 239 P1 | 6min | 2 tasks | 4 files |
| Phase 239 P02 | 4min | 2 tasks | 4 files |
| Phase 239 P03 | 2 min | 2 tasks | 2 files |
| Phase 239 P04 | 1 min | 2 tasks | 3 files |
| Phase 239 P05 | 6 min | 2 tasks | 9 files |
| Phase 240 P01 | 18m | 3 tasks | 10 files |
| Phase 240 P03 | 9min | 3 tasks | 7 files |
| Phase 240 P04 | 12 | 2 tasks | 11 files |
| Phase 240 P05 | 61 | 2 tasks | 23 files |
| Phase 240 P06 | 15 min | 2 tasks | 12 files |
| Phase 241 P01 | 4 min | 2 tasks | 3 files |
| Phase 241 P02 | 5 min | 2 tasks | 4 files |
| Phase 241 P03 | 5 min | 2 tasks | 6 files |
| Phase 241 P04 | 5 min | 2 tasks | 4 files |
| Phase 241 P05 | 8 min | 2 tasks | 6 files |
| Phase 241 P06 | 9min | 2 tasks | 4 files |
| Phase 241 P07 | 66 min | 2 tasks | 3 files |
| Phase 242 P01 | 8min | 2 tasks | 7 files |
| Phase 242 P05 | 4min | 2 tasks | 4 files |
| Phase 242 P02 | 8min | 2 tasks | 6 files |
| Phase 242 P03 | 13m | 3 tasks | 12 files |
| Phase 242 P04 | 8 min | 2 tasks | 6 files |
| Phase 242 P06 | 5min | 2 tasks | 11 files |
| Phase 242 P07 | 19min | 3 tasks | 9 files |
| Phase 241 P08 | 9min | 2 tasks | 3 files |
| Phase 243 P02 | 173min | 3 tasks | 17 files |
| Phase 243 P01 | 144min | 2 tasks | 17 files |
| Phase 243 P03 | 10min | 2 tasks | 4 files |
| Phase 244 P01 | 12min | 2 tasks | 11 files |
| Phase 244 P02 | 29min | 2 tasks | 16 files |
| Phase 244 P03 | 45min | 2 tasks | 8 files |
| Phase 244 P04 | 25m | 2 tasks | 5 files |
| Phase 246 P01 | 19m | 2 tasks | 10 files |
| Phase 246 P02 | 18m | 3 tasks | 16 files |
| Phase 246 P03 | 53min | 2 tasks | 15 files |
| Phase 246 P04 | 56min | 3 tasks | 23 files |
| Phase 246 P05 | 73min | 2 tasks | 45 files |
| Phase 247 P01 | 10min | 2 tasks | 12 files |
| Phase 247 P02 | 5min | 2 tasks | 12 files |
| Phase 247 P03 | 14min | 3 tasks | 16 files |
| Phase 247 P08 | 5min | 2 tasks | 12 files |
| Phase 247 P04 | 15 min | 2 tasks | 9 files |
| Phase 247 P05 | 16min | 3 tasks | 22 files |
| Phase 247 P06 | 12min | 2 tasks | 6 files |
| Phase 247 P07 | continuation; start unavailable | 2 tasks | 31 files |
| Phase 248 P01 | 45min | 2 tasks | 17 files |
| Phase 248 P02 | 7min | 2 tasks | 4 files |
| Phase 249 P05 | 60min | 3 tasks | 7 files |
| Phase 249 P07 | 25m | 2 tasks | 2 files |
| Phase 249 P08 | 60min | 2 tasks | 4 files |
| Phase 249 P09 | 1h | 2 tasks | 8 files |
| Phase 249 P12 | 35min | 2 tasks | 4 files |
| Phase 249 P13 | 40m | 2 tasks | 1 files |
| Phase 249 P17 | 30min | 2 tasks | 6 files |
| Phase 250 P03 | 5h | 2 tasks | 40 files |
| Phase 250 P04 | ~2h | 2 tasks | 17 files |
| Phase 250 P05 | ~1h | 2 tasks | 7 files |
| Phase 250 P06 | inline | 3 tasks | 1 files |
| Phase 250 P07 | ~1h | 2 tasks | 8 files |
| Phase 251 P02 | 15min | 3 tasks | 7 files |
| Phase 251 P03 | 25min | 2 tasks | 7 files |
| Phase 251 P04 | ~70min | 3 tasks | 4 files |
| Phase 251 P05 | ~65min | 3 tasks | 11 files |
| Phase 251 P06 | 50min | 3 tasks | 5 files |
| Phase 252 P01 | 15min | 2 tasks | 9 files |
| Phase 252 P2 | 16min | 2 tasks | 8 files |
| Phase 252 P03 | 43min | 2 tasks | 14 files |
| Phase 252 P04 | 25min | 2 tasks | 11 files |
| Phase 252 P05 | 15min | 2 tasks | 8 files |
| Phase 252 P06 | 80min | 2 tasks | 15 files |
| Phase 252 P7 | 35min | 2 tasks | 7 files |
| Phase 252 P08 | 82min | 3 tasks | 18 files |
| Phase 252 P09 | 17min | 2 tasks | 10 files |
| Phase 252 P10 | 56min | 3 tasks | 13 files |
| Phase 253 P01 | 25min | 2 tasks | 10 files |
| Phase 253 P02 | 33m | 2 tasks | 6 files |
| Phase 253 P03 | 23m | 2 tasks | 8 files |
| Phase 253 P04 | 22m | 2 tasks | 3 files |
| Phase 253 P05 | 96min | 3 tasks | 20 files |
| Phase 253 P06 | 1h 44m | 3 tasks | 17 files |
| Phase 254 P01 | 26 min | 3 tasks | 8 files |
| Phase 254 P02 | 14 min | 3 tasks | 9 files |
| Phase 254 P03 | 9h | 3 tasks | 14 files |
| Phase 254 P04 | 40min | 3 tasks | 12 files |
| Phase 254 P05 | 4h | 3 tasks | 15 files |
| Phase 254 P06 | 3h | 3 tasks | 13 files |
| Phase 254 P07 | 3h | 3 tasks | 14 files |
| Phase 254 P08 | 25min | 2 tasks | 11 files |
| Phase 254 P09 | 3 h | 3 tasks | 15 files |
| Phase 254 P10 | 2h | 2 tasks | 8 files |
| Phase 254 P11 | 1h 20m | 3 tasks | 7 files |
| Phase 254 P12 | 5h | 2 tasks | 21 files |
| Phase 254 P13 | 30min | 3 tasks | 15 files |
| Phase 254 P14 | 2h10m | 3 tasks | 14 files |
| Phase 254 P15 | about 5 days across sessions | 3 tasks | 77 files |
| Phase 255 P01 | 24min | 3 tasks | 1 files |
| Phase 256 P01 | 35m | 2 tasks | 7 files |
| Phase 256 P02 | 51min | 2 tasks | 6 files |
| Phase 256 P03 | 35min | 2 tasks | 13 files |
| Phase 256 P04 | 12min | 3 tasks | 11 files |
| Phase 256 P05 | 26min | 2 tasks | 11 files |
| Phase 256 P06 | 253min | 2 tasks | 14 files |
| Phase 257 P01 | 25min | 2 tasks | 7 files |
| Phase 257 P02 | 24min | 2 tasks | 8 files |
| Phase 257 P03 | 22min | 2 tasks | 6 files |
| Phase 257 P04 | 12min | 2 tasks | 11 files |
| Phase 257 P07 | 5min | 2 tasks | 5 files |
| Phase 257 P05 | 35min | 2 tasks | 11 files |
| Phase 257 P06 | 269min | 3 tasks | 28 files |
| Phase 256.1 P01 | 38min | 2 tasks | 11 files |
| Phase 256.1 P02 | 46m | 2 tasks | 7 files |
| Phase 256.1 P03 | 44min | 2 tasks | 7 files |
| Phase 256.1 P04 | 46m | 2 tasks | 7 files |
| Phase 256.1 P05 | 8h45m | 2 tasks | 7 files |
| Phase 256.1 P06 | 70m | 2 tasks | 7 files |
| Phase 256.1 P07 | 36min | 2 tasks | 9 files |
| Phase 256.1 P08 | 41min | 2 tasks | 7 files |
| Phase 256.1 P09 | 512min | 2 tasks | 15 files |
| Phase 257.3 P01 | 1h 35m | 2 tasks | 8 files |
| Phase 257.3 P02 | 2h 50m | 2 tasks | 10 files |
| Phase 257.3 P03 | 1h 13m | 2 tasks | 7 files |
| Phase 257.3 P04 | 22m | 2 tasks | 4 files |
| Phase 257.3 P05 | 17m | 3 tasks | 6 files |
| Phase 257.4 P01 | 448min | 2 tasks | 20 files |
| Phase 257.4 P02 | 51min | 2 tasks | 49 files |
| Phase 257.4 P3 | 75min | 3 tasks | 37 files |
| Phase 257.4 P04 | 36min | 2 tasks | 9 files |
| Phase 257.5 P01 | 72min | 3 tasks | 21 files |
| Phase 257.5 P02 | 50m | 2 tasks | 10 files |
| Phase 257.5 P03 | 35m | 3 tasks | 27 files |
| Phase 257.5 P04 | 25min | 2 tasks | 4 files |
| Phase 257.5 P05 | 35m | 3 tasks | 8 files |
| Phase 257.5 P06 | 38m | 2 tasks | 6 files |
| Phase 257.6 P01 | 39min | 2 tasks | 8 files |
| Phase 257.6 P02 | 18min | 2 tasks | 7 files |
| Phase 257.6 P03 | 21min | 2 tasks | 6 files |
| Phase 257.6 P04 | 70min | 2 tasks | 28 files |
| Phase 257.7 P257.7-01 | 68m | 3 tasks | 13 files |
| Phase 257.7 P02 | 34m | 2 tasks | 10 files |
| Phase 257.7 P03 | 28m | 2 tasks | 7 files |
| Phase 257.7 P04 | 75m | 3 tasks | 15 files |
| Phase 257.8 P01 | 89min | 3 tasks | 6 files |
| Phase 257.8 P02 | 149min | 3 tasks | 12 files |
| Phase 257.9 P01 | 146min | 3 tasks | 54 files |
| Phase 257.9 P02 | 50m | 2 tasks | 6 files |
| Phase 257.9 P03 | 115min | 2 tasks | 23 files |
| Phase 257.10 P01 | 57m | 3 tasks | 42 files |
| Phase 257.10 P02 | 96min | 3 tasks | 64 files |
| Phase 257.10 P03 | 75min | 2 tasks | 23 files |
| Phase 257.11 P01 | 25m | 2 tasks | 5 files |
| Phase 257.11 P02 | 45 minutes | 3 tasks | 37 files |
| Phase 257.12 P01 | unmeasured (resumed execution; initial timestamp unavailable) | 2 tasks | 10 files |
| Phase 257.12 P02 | unmeasured | 2 tasks | 5 files |
| Phase 257.12 P03 | 55m | 2 tasks | 13 files |
| Phase 257.12 P4 | 61m | 2 tasks | 6 files |
| Phase 257.13 P01 | 31min | 3 tasks | 5 files |
| Phase 257.13 P02 | 36min | 2 tasks | 8 files |
| Phase 257.13 P03 | 62min | 3 tasks | 17 files |
| Phase 262 P01 | 59min | 2 tasks | 9 files |
| Phase 262 P02 | 73min | 2 tasks | 34 files |
| Phase 262 P03 | 30min | 2 tasks | 6 files |
| Phase 263 P01 | 20min | 2 tasks | 9 files |
| Phase 263 P02 | 17min | 2 tasks | 9 files |
| Phase 264 P01 | 48min | 2 tasks | 30 files |
| Phase 264 P02 | 136min | 2 tasks | 115 files |
| Phase 265 P01 | 29m 30s | 2 tasks | 14 files |
| Phase 265 P02 | 27min | 2 tasks | 10 files |
| Phase 265 P04 | 52h 50m | 3 tasks | 79 files |
| Phase 273 P01 | 10 min | 2 tasks | 5 files |
| Phase 274 P01 | 59min | 3 tasks | 11 files |
| Phase 274 P01 | 60min | 3 tasks | 11 files |

## Accumulated Context

### Decisions

- [Phase 273]: Keep the source comparison anchored at shared base `20a3982c2b0fe834773efcd7be803d19981a2b26` and immutable candidate `fba997d62ebda741350fe0c5cd8f7829bb1bbe4d`; Phase 274 must pin the release-metadata successor.
- [Phase 273]: Keep PR #58 CI outcomes bound to tested SHA `48500df706abda8afbf760c49bf5fb0f18f00625`; do not use them as candidate evidence.
- [Phase 273]: Preserve exact Git change tuples, separate package and repository paths, and group source provenance without hiding explicit dispositions.

- [v1.71 kickoff]: Apply the approved Primitive → Pattern → Area → Screen → Flow vocabulary and adversarial source-to-visible-action review; improve complete jobs and fix repeated findings at shared owners. Existing UI may be removed, consolidated, or reshaped when supported by the job.
- [v1.71 closeout]: Run GSD Autonomous through Phase 265 with `--to 265` to keep final audit/archive separate. Phase 265 owns the stable Storybook walkthrough and source-linked feedback iteration; leave that requirement open until satisfied, then run lifecycle without `--to`. Owner feedback does not establish operator comprehension.

- [Phase 254]: Reuse the identity-bound third-party build cache in Browser UAT and prune first-party outputs before compilation; keep concurrency at one worker pending repeated timing evidence. The observed compile and browser-test improvements come from one comparison. The owner accepted three UI polish findings as follow-ups for a later scoped pass.

- [Work done outside GSD]: Commits 3d7d949d..b4a7eeac (11 commits, 2026-10-12 to 2026-10-19) were owner-feedback work done outside any GSD phase. Receipts are the five `admin-owner-feedback` notes in `.planning/notes/` (2026-10-11, -12, -13, -14, -18). No plan, summary, verification or phase verdict is claimed. Recorded in MILESTONES.md.
- [Phase 248]: Keep ordinary preview unchanged; isolate held-out 4102 SQL-sandbox scenarios and guard exact five-ID teardown, including partial-seed failure.
- [Phase 248]: Treat captures as representative evidence at their recorded revision; preserve original audits and disclose current interaction/surface limits.
- [Phase 248]: Account for every canonical owner topic and finding through executed owner checks and justified dispositions.

- [Phase 242]: Preserve successful search groups on failed-group retry while retaining current query/generation/owner checks; semantic regressions and all 44 hook controls recur in the existing browser CI job.
- [Phase 242]: Catalog ownership follows the incumbent global schema; exact parent/child identity and current admin/session context are proved without invented tenant filtering.
- [Phase 242]: Phase acceptance is complete with zero human UAT; Phase 243 owns reviewed Linux goldens and stable Fake preview. Inspect regression capture destinations before invoking owners that write historical evidence.

- v1.62 is release integration and repository hygiene only; no product capability is in scope.
- Published history and the v1.61 tag remain immutable: no force-push, tag movement, destructive cleanup, required-check weakening, merge to `main`, Release Please merge, or package publication.
- Phase order is repository truth/safety → integration candidate → exact-SHA gate proof → bounded hygiene and release handoff.
- Cleanup must be evidence-backed and stops when only subjective nits remain.
- [Phase 229]: Freeze every refs/** row before creating Phase 229 preservation refs, then verify both named refs and bundle membership.
- [Phase 229]: Persist only allowlisted, relative typed artifact evidence; external recovery locations and content remain private.
- [Phase 229]: Phase 229 monitor permits only repository-bound list, inspect, and bounded watch reads.
- [Phase 229]: Legacy branch selection is resolved to a full SHA before watch polling, while explicit SHA bypasses selection.
- [Phase 229]: Actions success remains provider_proof non_run absent independent provider evidence.
- [Phase 229]: Remote facts use repository-bound GET provenance and explicit unavailable records.
- [Phase 229]: Collection re-resolves preservation refs before live remote observation.
- [Phase 229]: Phase 229 inventory permits only exact-path before/after-hash evidence for the two GSD workflow metadata refreshes.
- [Phase 229]: Phase 229 commits explicit unavailable remote observations rather than cached or local substitutes.
- [Phase 229]: [Phase 229]: Recovery capsules use physical destination validation and exclusive atomic publication before final bundle revalidation.
- [Phase 229]: [Phase 229]: Recovery manifests store restore argv arrays, never shell command text.
- [Phase 229]: Remote main is singleton evidence while plural GitHub categories retain deterministic full-SHA arrays.
- [Phase 229]: Recovery manifest repository identity is checked before dependent collection.
- [Phase 229]: Compatibility watcher defaults are fixed to szTheory/accrue, main, CI, 900-second timeout, and 10-second polling.
- [Phase 229]: Explicit full SHA selection takes precedence over branch resolution.
- [Phase 229]: Phase 229 acceptance is fully executable — 58 automated UAT tests, zero human-verification checkpoints — and its seven hermetic suites are merge-blocking in the `docs-contracts-shift-left` CI job.
- [Phase 229]: Strict verification of the *published* capsule stays OUT of CI by design: it is point-in-time and fails on any planning-doc update, so it has no recurring value there. The behavior it guards is covered by fixture and real-chain tests that need no capsule.
- [Phase 229]: The executable-UAT contract gate is wired as `--all-since 229`, not `--all-since 218`, because phases 219-228 carry pre-existing missing-`coverage:` debt. The gate ratchets forward rather than widening and going red.
- [Phase 229]: Completed success exits 0 and completed non-success conclusions render repository/SHA evidence before exiting 69.
- [Phase 229]: Strict recovery reconciles the anchored private manifest, actual bundle heads, encoded preservation refs, committed recovery rows, and canonical non-preservation refs as exact maps. — No asserted boolean or non-empty array can substitute for independent authority checks.
- [Phase 229]: Rendered recovery derives POSIX-quoted fetch and update-ref commands from verified original ref/object pairs while the bundle path remains runtime-only. — The immutable legacy private restore string is untrusted and is never executed.
- [Phase 229]: Final capture keeps the original recovery capsule immutable and adds one restrictive private attestation. — Append-only evidence avoids weakening or replacing the anchored recovery authority.
- [Phase 229]: Strict recovery permits only the active execution branch to advance after freezing. — Phase task commits must advance that branch while every frozen original object remains recoverable and every non-active ref remains exact.
- [Phase 229]: Compare complete sorted NUL-delimited artifact triples immediately before PASS. — One exact map comparison detects add, remove, rename, type, and digest drift while new outputs remain cleanup-owned.
- [Phase 229]: Hash symlink link text only from a non-dereferenced Buffer. — Raw fs.readlinkSync buffer bytes preserve invalid UTF-8 and newline evidence without target access or decode/re-encode loss.
- [Phase 229]: Plural remote evidence is available only after an explicit short terminal page; full pages at page or item bounds fail as overflow. — This prevents silent truncation while keeping remote collection bounded.
- [Phase 229]: Plural facts retain their complete ordered producing GET sequence while remote main keeps its singleton request. — Category-specific provenance must remain independently verifiable without widening the read-only API surface.
- [Phase 229]: Use performance.now() for one monotonic watch deadline and pass a remaining-budget function through every read boundary.
- [Phase 229]: Validate viewed run ID, SHA, and requested workflow before reading jobs or returning a conclusion.
- [Phase 229]: The active branch is the only allowed frozen-ref continuity exception, and its canonical object must equal the independently resolved live symbolic ref object.
- [Phase 229]: Canonical worktrees and ship windows are exact multisets read independently by the verifier from Git porcelain and bounded WINDOWS.md parsing.
- [Phase 229]: Plural remote provenance is an exact contiguous page sequence whose SHA count proves a short terminal page when evidence is available.
- [Phase 229]: Privacy rejection covers POSIX, Windows, UNC, drive-relative, file-URI, C0, and DEL forms while dedicated normalized repository-relative artifact paths remain valid.
- [Phase 229]: The final handoff accepts only a fixed allowlisted child chain and never caller-supplied commands.
- [Phase 229]: Protected capsule, untracked-path, ref/tag, and worktree identities are encoded from raw bytes and exact-compared around the full final chain.
- [Phase 229]: The sole permitted external delta is the pre-named absent attestation created exclusively after pre-attestation invariant checks pass.
- [Phase 229]: Remote availability is a literal boolean discriminator; observed SHA values and unavailable reasons are mutually exclusive exact schemas.
- [Phase 229]: Plural remote provenance renders every producing request in order with one stable category-independent separator.
- [Phase 229]: Captured-at authority binds one active full symbolic ref and commit to the sanitized primary-worktree identity and captured active row.
- [Phase 229]: Preservation refs enter the rollback ledger only after atomic absent-old-value creation and are compare-deleted only while their expected objects remain exact.
- [Phase 229]: Bundle, artifact, manifest, and public-record preparation completes before preservation refs and capsule outputs are published.
- [Phase 229]: Concurrently changed preservation refs are retained and reported instead of being deleted during rollback.
- [Phase 230]: Phase-parameterized the preservation ref namespace and generalized the ancestry-carve-out into a typed owned/remote_tracking/preservation ref partition backed by a bounded declared-additions ledger (230-REF-EXCEPTIONS.json). — Closes D-25's out-of-repo preservation gap and makes strict ref verification satisfiable in a repo whose upstream is a release bot, without waiving the checks it documents.
- [Phase 230]: Built the reviewable v1.62 integration candidate (refs/heads/integration/v1.62-candidate) via pure git plumbing, proving all five D-05 ancestry gates live and a scratch-clone-executed rollback revert, without pushing or moving the v1.61 tag. — Plan 230-02 (tracer)
- [Phase 230]: [Phase 230]: Recomputed the hazard universe from live merge-parent SHAs inside the collector -- three co-touched files proved convergent-identical by blob equality, config.ex classified disjoint-hunk (proved by both survivor markers present), mix.exs classified dependency-lock-drift (non_run, owned by Plan 230-05), entitlements.md classified doc-rewrite; every D-21 lane recorded as an explicit non_run row owned by Phase 231. — D-14/D-15/D-20/D-21: never transcribe the hazard universe, unknown class is a hard failure, and a 231-owned check absent from Phase 230's scope must be an evidenced non_run row, not a silent omission.
- [Phase 230]: 230-05: Config's mix_env regression exercises validate_at_boot!/0, not validate!/1 (the latter never invokes maybe_validate_boot_setup!/1 where the seam is actually exercised). — A first draft using validate!/1 passed even when the Accrue.Env.mix_env/0 seam was reverted to current/0 -- a false negative caught before committing.
- [Phase 230]: 230-04: superseded_by is the no-equivalent sentinel for every wholesale-excluded row; excluded-rejected vs excluded-superseded classification is a live path-filter recomputation, never a hardcoded SHA list. — D-07's exclusion is proven at tree/requirement level, not commit-for-commit; D-15's never-transcribe discipline extends to disposition classification.
- [Phase 230]: 230-04: bulkPatchIdFrequency pipes git log -p | git patch-id through temp-file descriptors, not spawnSync string buffers, to avoid ENOBUFS on the candidate's ~350MB diff history. — Node spawnSync input/stdout string buffers hit an OS pipe limit well before any maxBuffer ceiling on a ~500-commit history.
- [Phase 230]: 230-06: The real archive-path sweep found and fixed three genuine pre-existing F-01-class regressions (Phase 208/224 evidence paths with no archive-aware fallback anywhere in the corpus). — The plan's own acceptance criteria required the sweep to pass clean against the real repository, not just fixtures; narrowing scope to dodge real findings would have defeated D-22's purpose.
- [Phase 230]: 230-06: scope.* in 230-INTEGRATION-DISPOSITION.json is measured against the candidate branch's live tip, not the pinned merge-commit candidate.object; candidate.object/parents/tree/ancestry stay pinned for D-05/D-06 identity. — The code-only review branch is built from the live tip per the plan's own git-diff-quiet acceptance criterion, and Plan 230-05's declared post_merge_commits are real source changes a reviewer needs counted; measuring scope against the stale pinned object made --require-scope --review-ref permanently unsatisfiable.
- [Phase 230]: 230-07: Closed PR #44 unmerged with NO public comment (maintainer-authorized privacy deviation from D-10's cite-superseding default); the disposition ledger's enumeration was extended with an honest close-unmerged-no-comment value rather than forcing the old cite-superseding literal onto an action that posted no citation.
- [Phase 230]: 230-07: Minted the final Phase-230 capsule under a distinct --preservation-phase 230.7 (not the bare 230 Plan 230-01's safety capsule already claimed) to avoid a preservation-ref collision on a second same-phase mint; rollback point re-proved by execution in a fresh scratch clone and its capsule field updated with the final digests.
- [Phase 231]: [Phase 231]: Re-cut integration/v1.62-candidate from current milestone HEAD (85aed062 merge / f524f2a6 tip), superseding bab50d92; collectRecutGates compares live git facts against RECORD-supplied expectations (never the same live value it just derived), which is what makes the D-05 "second merge point" and stale-revert-expectation failure modes detectable at all.
- [Phase 231]: 231-02: Fourth collect/render/verify triad (window dispositions) joins 1:1 by row id to WINDOWS.md via a single assertSameMap call since ledger status and record disposition share the same fixed/waived vocabulary. — D-26/D-30: the missing/extra/changed triple falls out of one exact-map comparison rather than a separate mapping layer.
- [Phase 231]: GATE-02 dispatch of ci.yml at the exact candidate SHA proved a genuine CI failure (docs-contracts-shift-left, the release-gate matrix, Phase 18 Stripe Tax gate, Admin UI ratchet guardrails); the evidence is recorded honestly (workflow_dispatch event class, closed provider_state enum), and Phase 232 is blocked on real fixes, not on a fabricated pass.
- [Phase 231]: [Phase 231]: 231-03 GATE-01 cohort proof executed the declared 13-job merge-blocking cohort in a fresh cache-free scratch clone at the candidate ref's live tip (f524f2a6), never the bare merge-commit SHA -- so GATE-01 and GATE-02 prove the identical SHA.
- [Phase 231]: [Phase 231]: 231-03 recorded an honest discrepancy on the release-gate row rather than suppressing it: this local GATE-01 proof passed every required matrix cell it exercised (Floor/Primary/Primary+OpenTelemetry), while GATE-02's real GitHub dispatch reported failures in non-advisory release-gate cells on GitHub-hosted runners -- both results stand as independent evidence, neither overrides the other.
- [Phase 231]: Row 3 (deviation, phase 215) waived rather than fixed: the Swift capability-report reducer it named was deleted by Phase 223-04's package-facade redesign, not merely edited; the equivalent safety property is independently verified enforced today by scripts/ci/verify_ios_offline_client.sh's jq assertion against the checked-in capability-report.json. — D-22 requires escalation, not a silent fixed close, when a deviation's original change is absent at the candidate SHA rather than present-and-intact; waiving with a verified-equivalent-mechanism rationale is the honest disposition.
- [Phase 231]: Row 10 (unrun-verify, phase 227) waived rather than fixed: GATE-02 recorded exactly one real workflow_dispatch observation and it concluded failure, not a qualifying success, so Phase 227's three-success bounded critical-path comparison still cannot run -- the original data-gap blocker reproduces in substance even though a dispatch now executes. — Per D-22, a gate that now executes but does not produce the specific outcome the row required (a qualifying success, not merely any real outcome) closes as waived, never silently rolled forward as fixed.
- [Phase 231]: Re-cut integration/v1.62-candidate verifiers permanently merge-blocking; every Phase 231 evidence artifact discoverable and reproducible from scripts/ci/README.md; fresh 231-REPOSITORY-INVENTORY.json capsule minted last, after all window-status and STATE.md/ROADMAP.md edits settled. — D-32/D-28: new verifiers must be merge-blocking and documented before the phase closes; D-28 requires the capsule to be minted only after planning docs settle or it invalidates itself on the next GSD step.
- [Phase 232]: Re-derived the 232-02 guard-migration census live; found 4 IN-01 no-guard files (not 1) and all 8 idiom-2 files vacuous (not 3); expanded Task 2's same-commit guard+test work within declared scope accordingly. — D-15 no-transcription rule: plan-authored file lists rot between planning and execution.
- [Phase 232]: Task 1's own real-repository acceptance criterion (--require-guard-coverage --require-non-vacuity --require-cohort-floor exits 0 against the real cohort) forced migrating 12 more guard-less scripts/ci/*.mjs files within Task 1 -- the ones 232-02 explicitly deferred as out of its own scope -- rather than leaving Task 1's own gate unsatisfied until a later plan. — D-15 no-transcription / Rule 3 blocking-issue: the plan's own acceptance criteria are the authority, and the real-repo invocation genuinely could not pass with 15 files still ungated.
- [Phase 232]: Spawning or dynamically importing a now-guard-migrated scripts/ci/*.mjs file must delete (not blank with an empty string) any inherited NODE_TEST_CONTEXT from the child's env -- node:test's recursion guard treats mere key presence as "already inside a test run" and silently skips the nested invocation, turning a deliberately-bad CLI negative control's expected non-zero exit into a false 0. — Found via Task 1 fixture failures and confirmed via a full 382-file cohort node --test sweep; documented in scripts/ci/README.md's Module-boundary guard convention section for future guard migrations.
- [Phase 232]: [Phase 232]: 232-04: bucketOf() is a total (disposition, state) pair map keyed by a NUL-separated pairKey(), failing closed by row id and both values on any unmapped pair -- replacing the fall-through if-chain whose unreachability was previously recorded only in a comment (D-13).
- [Phase 232]: [Phase 232]: 232-04: a cartesian-product reachability test derives legal (disposition, state) pairs by calling validateWindowRow directly (never a hand-listed table), asserting the derived set non-empty and that reached buckets exactly equal declared buckets, proving both directions of the mapping in one assertion (D-14).
- [Phase 232]: [Phase 232]: 232-04: [Gotcha] a literal null-escape written into an Edit-tool old_string/new_string parameter decodes to the actual NUL codepoint, not the six-character source text -- silently turning a text file into a git-perceived binary file; fix with a byte-level direct file replacement instead of retrying the Edit tool.
- [Phase 232]: [Phase 232]: 232-05: Targeted the readiness dry run at integration/v1.62-candidate, not main -- main is already fully released at 1.5.1 with zero pending commits today, so testing against it would produce a vacuous empty plan and make every count-based REL-05 assertion unsatisfiable; the candidate carries the real unreleased commits and reproduced 232-CONTEXT.md's D-35/D-36 measurements exactly (14 bullets, 1.6.0 lockstep, updates: 7).
- [Phase 232]: [Phase 232]: 232-06: Placed the Parked-lane expiry trigger (D-26) in the BLOCKING admin-ui-ratchet-selftests job, not the parked job, because GitHub Actions job-level continue-on-error absorbs the whole job's conclusion regardless of any step's own setting -- there is no per-step override, matching the plan's own documented fallback.
- [Phase 232]: [Phase 232]: 232-06: Ship-window row 11 uses kind unmet-truth (not unrun-verify/deviation) -- the ratchet lane's truth (a frozen, zero-open-findings ledger) is currently false, matching D-21's mandate that this lane's honest state is failed, never non_run/skipped/advisory.
- [Phase 232]: Maintainer decision at 232-08's checkpoint: rewrite .tool-versions to match integration/v1.62-candidate byte-for-byte (nodejs 22.14.0 / elixir 1.19.5-otp-28 / erlang 28.5), joined into the cleanup findings range as finding 8. — Local .tool-versions diverged from the candidate branch in two dimensions (erlang patch version AND a missing nodejs pin entirely); every scripts/ci/*.mjs gate is a Node script and ci.yml pins Node 22, while the local shell runs Node 24 -- local and CI gate runs were on different Node majors.
- [Phase 232-bounded-hygiene-release-handoff]: Re-cut integration/v1.62-candidate at a new SHA (c1397fe9, merge 3f42158d), proved lossless by a newly generalized --require-union-hunks check (447 inspected, 7 co-touched, 0 drifted). Maintainer checkpoint decision: since updating the published branch required a non-fast-forward (force-push, prohibited), pushed the re-cut to a NEW branch integration/v1.62-candidate-recut instead, leaving integration/v1.62-candidate untouched. — Option A (move the published branch) required a force-push the plan itself prohibits -- an internal plan contradiction for a fresh-supersession re-cut where the old tip is not an ancestor of the new tip. Option B resolves it without relaxing any prohibition; 232-10/232-11 must target integration/v1.62-candidate-recut, not integration/v1.62-candidate.
- [Phase 232]: Both real regressions found (docs-contracts-shift-left human_judgment violations, release-gate stale test fixture) fixed and verified on the milestone line but NOT pushed to the frozen candidate-recut ref -- recorded waived at the frozen SHA with the fix commit cited as evidence
- [Phase 233]: Shared semantic roles preserve package token ownership, separate Admin/Portal shells, and host branding; current served assets and bounded visual behavior have executable proof.
- [Phase 233]: Optional host adapters separate actor from billable and freshly authorize exact Customer/provider/target identity on HTTP, LiveView events, and reconnect; signed pins locate context and never grant authority.
- [Phase 233]: Personal reads preserve the sole existing Customer; both checkout transports require the configured processor before token issuance or mutation. Dynamic processor routing remains out of scope.
- [Phase 233]: Invalid selection and revoked membership deny without provisioning or fallback; blocked LiveViews preserve host hooks before user-only authentication, and mutations retain the human actor without Admin privilege bleed.
- [Phase 233]: Fake and Braintree browser proof run in separate processes with test-only configuration; both lanes run in CI and local full verification. Inherited UI refinements are deferred to owning route phases.
- [Phase 234]: Return URLs preserve only allowlisted mounted list state; the current server scope owns authorization and organization context.
- [Phase 234]: Signed subscription cursors must still reference a row within the active owner scope and filter.
- [Phase 234]: Home shows bounded scoped audit activity instead of unsupported global aggregates.
- [Phase 234]: Global search is a bounded async preview with explicit partial failure and stale-result invalidation.
- [Phase 234]: Related customer detail returns are validated against the exact customer on the loaded owner-scoped record.
- [Phase 234]: Invalid related customer origins fall back to the current detail type list; accepted returns use the current mount and owner scope.
- [Phase 234]: Lifecycle remains exact when ancillary billing observations are unavailable; schedules, collection behavior, and history are distinct facts.
- [Phase 234]: Preserved the record-aware ScopedPath return behavior approved in Plan 234-07.
- [Phase 234]: Lifecycle-aware eligibility distinguishes paused collection from scheduled-cancellation resume.
- [Phase 234]: Reviewed actions re-read the host actor, owner scope, local target, items, and material consequence facts before dispatch.
- [Phase 234]: Keep operation identity stable per staged intent and ephemeral across reconnects; reconnect requires a fresh scoped read and review.
- [Phase 234]: Classify provider outcomes only by available evidence; uncertain outcomes block blind retry and use owner-scoped reads.
- [Phase 234]: Plan 234-06 kept the existing Playwright CI lane because unrestricted discovery already executes both host specs.
- [Phase 234]: Plan 234-06 preserved prior served evidence by writing final captures to a plan-specific directory.
- [Phase 234]: Plan 234-06 kept global-search production code unchanged; host SQL sandbox ownership does not reach async search workers.
- [Phase 234]: Keep SQL Sandbox as the default test mode and turn it off only in the dedicated real-query browser lane.
- [Phase 234]: Use the existing merge-blocking Playwright job and its isolated Postgres service because search correctness has recurring value.
- [Phase 234]: Keep the Phase 234-06 screenshot artifact immutable; verify current served asset equality, accessibility, computed style, and layout directly.
- [Phase 234]: Skip confirmation-only UAT when all testable acceptance claims have passing automated evidence.
- [Phase 235]: Preserve the existing checkout POST contract and use fetch so uncertain responses remain visible without replay.
- [Phase 235]: Treat a nonce and browser navigation as non-authoritative; the deterministic server case asserts context denial.
- [Phase 235]: Per-pricing-return UUID creates a fresh idempotency namespace while concurrent resumes converge on one persisted session.
- [Phase 235]: Organization checkout resumes through the freshly authorized shared-billing route.
- [Phase 235]: Incomplete or mismatched trusted terms block payment; no unsupported numeric charge cap was introduced.
- [Phase 235]: POST and LiveView atomically claim an open, unexpired persisted session before provider work; only known rejection releases the claim.
- [Phase 235]: Use one strict LocalSession.actionable?/2 expiry predicate and revalidate the selected promotion on the actual POST form.
- [Phase 235]: Generic provider errors and local completion failures remain uncertain and cannot be replayed automatically.
- [Phase 235]: Hosted return query parameters cannot establish payment completion; the host fetches and validates the Stripe session before mirroring it.
- [Phase 235]: Same-session reconciliation takes a transaction advisory lock before projection to guarantee a single local subscription under concurrent returns.
- [Phase 235]: Playwright uses a 320 CSS-pixel viewport to exercise the effective layout width of a 1280px display at 400% browser zoom; CSS document zoom did not model browser zoom or responsive media queries correctly.
- [Phase 235]: Explicit trusted zero-price POST eligibility requires all existing trusted context, offer, terms, and authorization checks; missing, negative, mismatched, and replayed terms remain rejected. — Plan 235-05 aligned the actual POST with visible checkout eligibility without treating an absent amount as zero or weakening existing validation.
- [Phase 235]: Expired checkout recovery uses the already validated safe recovery URL and leaves payment submission unavailable; hostile cancellation URLs fall back to billing. — Plan 235-05 closes the UI recovery gap while preserving the expired session's non-payment state and safe navigation boundary.
- [Phase 235]: Default to shift-left verification: automate stable acceptance with focused tests, integration/E2E/smoke/seam checks, and CI when recurring value exists; target zero human UAT and hand off only irreducible human judgment or external/live-provider evidence, with the reason recorded. Do not reopen a verified closure absent new evidence. — The user explicitly asked GSD to automate verification wherever feasible, minimize human UAT, make recurring checks part of CI, and record closure so the workflow does not churn on already-automated coverage.
- [Cross-cutting workflow, reaffirmed 2026-11-04]: During active or completed CI and release/CD work, inspect measured critical-path time, duplicated setup, dependency work, polling/waits, and cache/artifact reuse; preserve all coverage and gate strength, and apply only evidence-backed efficiency improvements. Prefer existing measured-good artifacts/caches and before/after timing; do not add concurrency, caches, or dependencies without evidence. See [shift-left verification and CI/CD efficiency](notes/2026-11-04-shift-left-verification-and-ci-efficiency.md). Do not repeat completed UAT absent new evidence or regression.
- [Phase 235]: Braintree returns locate, but do not prove, payment; display completion only after a current authorized Customer and exact completed LocalSession match.
- [Phase 235]: Keep Stripe cs_ validation and fetched paid-session reconciliation authoritative.
- [Phase 235]: Use explicitly fixture-backed LocalSession evidence for the deterministic Braintree browser return; do not claim live-provider success.
- [Phase 236]: Invoice reads return explicit success or unavailable outcomes; the existing 20-record cap is disclosed as a recent-list limit. — Customers need to distinguish an empty invoice history from a failed read, and the UI must avoid promising complete history or document retention.
- [Phase 236]: Render payment-method actions only when the configured processor supports them and the selected owner grants the exact action. — The UI should not advertise a mutation that the current provider or fresh owner policy will reject; the POST repeats exact-target authorization.
- [Phase 236]: A default card with another saved card cannot be removed until a replacement becomes default. — The existing billing deletion guard requires a replacement in this state, so the page should explain the next action before a doomed POST.
- [Phase 236]: Braintree Hosted Fields are offered only to Braintree and deterministic Fake contexts. — The Portal's secure-field hook issues Braintree client tokens and nonce values; other providers need their own secure entry adapter before this route is available.
- [Phase 236]: Card reads render explicit successful, unavailable, or unsupported outcomes. — A failed database read or unsupported provider must not be represented as a successfully empty saved-card list.
- [Phase 236]: Explicit Braintree declines become card errors; unrelated provider failures remain uncertain. — The processor response is authoritative that it declined this card, while generic errors do not prove whether the operation completed.
- [Phase 236]: External checkout success URLs must match the configured HTTPS portal origin; validated local paths remain supported. — A stored return URL that escapes to an unapproved host creates an open redirect; matching host and effective port keeps navigation within the configured origin.
- [Phase 236]: Recovery links use the same allowed destination policy as success redirects. — Both destinations come from persisted checkout return data and otherwise could navigate customers to an unapproved external host.
- [Phase 236]: Phase 236: Gate subscription actions on observed lifecycle and provider capabilities, and freshly authorize the exact target at mutation time.
- [Phase 236]: Braintree mock evidence covers application style handoff and deterministic lifecycle, not live-provider iframe rendering.
- [Phase 236]: Refresh Hosted Fields through teardown/create when effective Portal theme colors change.
- [Phase 237]: Use fixed UTC invoice fixtures and characterize current scoped list behavior before adding presentation expectations in plan 04.
- [Phase 237]: Wave 0 characterizes existing fixture and action contracts; plans 05 and 06 own new behavior assertions.
- [Phase 237]: Overdue requires stored open status and a known due date strictly before Accrue.Clock.utc_now().
- [Phase 237]: Invoice money uses the shared MoneyFormatter; missing or unsupported evidence never defaults to USD.
- [Phase 237]: Refund review binds to provider charge identity, exact integer amount/currency/status, and refundable balance; dispatch reauthorizes scope and reloads current charge facts after step-up.
- [Phase 237]: Deterministic charge/refund outcomes are verified in automated LiveView and package tests; ADM-05 remains pending until its other plans complete.
- [Phase 237]: Recovery amounts remain evidence-based; current subscription state is distinct from historical failures; async reads and validated return links retain authorized owner/window scope.
- [Phase 237]: Invoice actions re-resolve the actor and owner scope, reload the same invoice, and compare the exact reviewed action and money facts before each dispatch boundary.
- [Phase 237]: Success messages use fresh scoped invoice evidence; requires-action remains incomplete, CardError is definitive, and other processor errors remain unconfirmed with no automatic retry.
- [Phase 237]: Use the existing blocking host Playwright job for recurring served browser verification.
- [Phase 237]: Keep payment review browser coverage read-only; cancel before confirmation or dispatch.
- [Phase 237]: Use Accrue.Clock for recovery window bounds and deterministic campaign timestamps.
- [Phase 238]: Queue acceptance is reported separately from downstream processing.
- [Phase 238]: Replay intent is consumed before step-up and every queue call rechecks scoped eligibility.
- [Phase 238]: Only DBConnection.ConnectionError is converted to an unavailable state; backend exception details are never rendered.
- [Phase 238]: A later-page retry keeps loaded rows and retries the failed cursor with the current filter and owner scope.
- [Phase 238]: Read failures remain distinct from inaccessible or missing records.
- [Phase 238]: Coupons and promotion codes are global platform projections; active organization context is preserved in navigation without implying tenant ownership.
- [Phase 238]: Expected coupon and promotion-code detail read failures render generic unavailable states and retry only local reads.
- [Phase 238]: Treat raw provider snapshot fields in Account.data as Stripe evidence; missing fields are unavailable rather than inferred from false database defaults.
- [Phase 238]: Keep platform fee override in its separate local Account.data key and preserve it alongside provider facts.
- [Phase 238]: Phase 238-05 keeps host browser fixtures deterministic and reserves read failures and mixed replay outcomes for the Admin ExUnit seam; the existing unrestricted Playwright shard needs no CI selection change.
- [Phase 239]: Package mount routes are derived from Admin/Portal route helpers and exact-compared against ordered evidence-ledger rows.
- [Phase 239]: Current-render screenshots are inspectable evidence; deterministic route, identity, viewport and no-write assertions gate the Playwright smoke.
- [Phase 239]: Shared-billing selected-customer coverage remains in the existing Phase 233 context journey because selecting context requires the state-changing flow.
- [Phase 239]: Checked-in CI definitions are recorded separately from remote CI results, which were unobserved.
- [Phase 239]: Added mounted byte-parity checks only for concrete Portal asset and Admin font response gaps.
- [Phase 239]: Compared the complete generated copy export in a temporary path without modifying the checked-in fixture.
- [Phase 239]: Kept ComponentRegistry as the sole component inventory; recorded provenance and intentional exceptions without a duplicate allowlist.
- [Phase 239]: Retained existing owners for all eight INT-04 state families; no additional assertion or adopter-document correction was warranted.
- [Phase 239]: Keep preview walkthrough guarantees scoped to the authenticated read-only browser journey; report gaps and provider/remote evidence boundaries explicitly.
- [Phase 239]: Keep Plan 04 and its original transparency prohibition unchanged; record the maintainer's accepted replacement scope additively and enforce its durable wording contract.
- [Phase 239]: Keep optional feedback off-app and outside routine UAT; automate only host overflow and read-only reload claims that recur.
- [Phase 239]: Report remote CI and live-provider outcomes as unobserved.
- [Phase 240]: Invoice review exposes invoice, customer, and owner identity with exact currency while preserving existing authorization, step-up, eligibility, and duplicate protections.
- [Phase 240]: Set the owning shared detail action selector to 44px and use the existing 2px dense spacing token; retain the 1px structural rule.
- [Phase 240]: Initial subscription geometry cross-check preserved dense layout; later named lifecycle spacing/type defects were corrected. Global invoice-queue composition/destinations remain a concrete Phase 241 consumer finding.
- [Phase 240]: Scoped shared 44px action target sizing to coarse pointers; fine-pointer dense geometry is preserved.
- [Phase 240]: Actual browser zoom remains unverified because the headless host provides only pinch/visual scaling; CSS enlargement and spacing checks remain separately recorded.
- [Phase 240]: Keep stored theme preference and computed OS appearance as separate assertions; host-forced appearance wins.
- [Phase 240]: Keep FocusTrap production behavior unchanged; supply browser focus APIs in its Node harness.
- [Phase 240]: Browser online is only transport recovery; billing controls remain locked until LiveView reports reconnected.
- [Phase 240]: Observe billing controls at document scope across overlay replacement and preserve each control's original disabled state.
- [Phase 240]: Use Phase 239 route authority and live ComponentRegistry APIs rather than adding a second route or component registry.
- [Phase 240]: Keep first-fresh performance values diagnostic only and keep future behavior guarded by existing owner tests.
- [Phase 240]: Preserve the 100ms TrustSmoke budget and original 222ms observation; final full host gate passed after repairing archive/test contracts. No open Phase 240 host failure remains.
- [Phase 241]: Customer invoice links use customer_id and status=open; no subscription-only filter or count is implied.
- [Phase 241]: The broader invoice destination names the current global or selected-organization scope.
- [Phase 241]: Return labels and paths come from one validated destination pair; caller labels and owner values are ignored.
- [Phase 241]: Invoice return origins retain supported decoder filters and drop unsupported sort and cursor state.
- [Phase 241]: Return labels and hrefs for payment, customer, and subscription detail come from the same ScopedPath validated destination.
- [Phase 241]: Customer detail return origins must match the loaded customer, and the current owner is rebuilt by ScopedPath.
- [Phase 241]: Existing billing mutation, fresh-scope, and stale-review checks remain in their current route owners.
- [Phase 241]: Campaign detail accepts only a validated Recovery origin and falls back to current-scope Recovery for direct or unsupported origins.
- [Phase 241]: Recovery window context describes the originating dashboard query; the campaign historical timeline remains unfiltered.
- [Phase 241]: Subscription reviews show exact target/customer/owner/state and keep unsupported money or preview unavailable.
- [Phase 241]: Review dismissal uses Back to subscription and remains separate from the subscription action.
- [Phase 241]: Refund reviews use integer minor units and show the exact reviewed amount, currency, and remaining balance.
- [Phase 241]: Payment-method confirmation reloads the customer and method under a freshly resolved actor and owner scope.
- [Phase 241]: Billing-review dismissal is distinct from the domain action and clears staged intent.
- [Phase 241]: Build package assets before browsers and retain the byte-identical checked-in CSS/JS outputs.
- [Phase 241]: Use a 7-day Recovery selection to prove scoped campaign return-window preservation.
- [Phase 241]: Keep Admin /admin and customer Portal /billing browser evidence separate.
- [Phase 241]: Validated returns travel as one path and truthful label derived from supported decoded filters under the current owner. — Prevents stale, foreign or malformed origins from redirecting callers or retaining labels for a filter the destination did not consume.
- [Phase 241]: Action reviews use exact current target and material facts; uncertainty offers a supported investigation path and suppresses blind retries. — Fresh dispatch checks and actual provider callback counters preserve money, scope, step-up and zero-dispatch dismissal guarantees.
- [Phase 241]: Complete each phase only after canonical automated UAT generation and the existing project-wide CI contract pass. — Phase 241 reconciled legacy serialization without changing verdicts; preserve resolved-gap history and reuse computed-style/text-stress/browser owners instead of required human UAT.
- [Phase 242]: Each return family validates through its query decoder and encoder before rebuilding under current owner scope.
- [Phase 242]: Event related links require an owner-scoped exact identity match.
- [Phase 242]: Global search keeps native result links and describes one active link through an input-associated status node.
- [Phase 242]: Search selection persists by exact item identity only within the same query and owner context; otherwise it falls back to the first current item or none.
- [Phase 242]: Bulk replay binds to unique reviewed delivery identities and records exact observed outcomes.
- [Phase 242]: Single delivery replay uses validated contextual return and distinguishes accepted enqueue from processing.
- [Phase 242]: Keep the incumbent global Coupon and PromotionCode schemas; these schemas have no owner fields, so avoid claiming tenant-filtered catalog membership.
- [Phase 242]: Preserve exact coupon foreign-key identity for promotion-code links, and label nullable catalog limits and unrepresented restriction facts as not recorded.
- [Phase 242]: Connect account detail returns preserve only validated list context under the current owner scope.
- [Phase 242]: Stored Stripe observations remain separate from local fee policy and carry no invented report timestamp.
- [Phase 242]: Fee saves recheck reviewed local account/default state, retain StepUp and optimistic locking, and make identical policy submissions no-ops.
- [Phase 242]: Build Home's current route through ScopedPath and the resolved owner scope so shell navigation matches scoped destinations.
- [Phase 242]: Render invoice collection methods through shared Copy labels; unknown enum values remain Unknown.
- [Phase 242]: Use incumbent package and host browser owners and preserve their existing recurring CI ownership.
- [Phase 242]: Measure source, package output, host-compiled output and served browser resources separately.
- [Phase 241]: Billing invoice, subscription, and dunning action groups use the existing --ax-space-xs 4px spacing token.
- [Phase 241]: Assert that mounted targets exist before checking every target's geometry. Preserve the complete test/reporter chronology and capture budget; a reporter change does not reset the verification budget.
- [Phase 243]: Keep verifier proof on isolated Compose, database, listener, and per-run build identities; compare exact invoice/audit/dispatch state.
- [Phase 243]: Selected the seeded invoice list and open action-review composition in light and dark themes.
- [Phase 243]: Published reviewed Linux evidence only to the authorized gsd/phase-243-linux-evidence validation ref.
- [Phase 243]: Direct Playwright proof is restricted to its exact private per-run server PID; the documented verifier retains preview custody while using separate proof databases and build outputs.
- [Phase 243]: Hash actual browser response bodies independently from package, compiled, and direct HTTP responses.
- [Phase 243]: Keep the existing Phase 240 route and component registry as the sole inventory authority.
- [Phase 243]: Leave the logo source unchanged after the current mounted host screenshot showed a working wordmark.
- [Phase 244]: Use explicit labels only for producer-confirmed event keys; keep unknown values neutral and exact evidence in scoped detail.
- [Phase 244]: Use ISO 8601 for event timestamps so seconds, fractional precision, and UTC offset remain visible.
- [Phase 244]: Validate served admin assets by comparing their bytes with package and compiled outputs.
- [Phase 244]: Keep raw event keys and filters exact while using BillingEvent copy for operator-facing labels.
- [Phase 244]: Keep webhook delivery status, attempt history, and derived ledger events as separate facts.
- [Phase 244]: Preserve the operator's native disclosure state through LiveView patches using the existing details/summary interaction.
- [Phase 244]: Preserved Copy.Locked literals and incumbent mutation, step-up, read, and audit paths; wording now follows observed job and state facts.
- [Phase 244]: Kept mounted read-outage state explicitly unobserved; focused LiveView tests verify the read-only retry handler.
- [Phase 244]: Bulk replay links only to the existing freshly authorized selected-row read; no extra query or retry mutation was added.
- [Phase 244]: Adversarial browser values are positional fixture data and use existing schema-supported text fields.
- [Phase 246]: Invoice view selection is navigation, while only active constraints render as removable chips.
- [Phase 246]: Clearing all invoice statuses selects the All view; reset preserves the chosen view and owner scope.
- [Phase 246]: Keep subscription status OR predicates and normalize selections to a stable bounded URL order.
- [Phase 246]: Keep exact customer, coupon, and webhook relationships separate from broad q search.
- [Phase 246]: Preserve custom Connect account types as editable values instead of imposing a fixed enum.
- [Phase 246]: Keep CommandPalette.activeIndex as the single source for pointer highlight, ARIA selection, and Enter navigation.
- [Phase 246]: Use the existing SQL Sandbox fixture lane for deterministic exceptional states and the guarded ordinary Fake preview for realistic search.
- [Phase 246]: Remove only allowlisted Phase 191 Fake stress fixtures during ordinary preview normalization; preserve ordinary showcase and linked billing data.
- [Phase 246]: Use shared identity cells with exact copy actions and keep responsive cards from repeating their default title field.
- [Phase 246]: Keep Phase 247 status, fee, and time semantics unchanged in the remaining shared-table consumers.
- [Phase 247]: Webhook received_at renders in explicit UTC before browser Intl formatting shows the resolved IANA timezone.
- [Phase 247]: Timestamp copy preserves the original ISO string independently from the formatted display.
- [Phase 247]: Admin timestamps share a persistent Local/UTC preference with UTC fallback when browser storage cannot be read.
- [Phase 247]: Clipboard success follows resolved writes; failed timestamp copies show the exact UTC ISO value in a selectable fallback.
- [Phase 247]: Use Timestamp.timestamp/1 for visible instants while preserving Date fields and UTC query boundaries.
- [Phase 247]: Keep audit prose intact and expose exact copy through adjacent timestamp controls.
- [Phase 247]: Visible DateTime values use the shared Timestamp component while date-only text, filter serialization, and UTC analytics bounds remain unchanged.
- [Phase 247]: Repeated timestamp controls use distinct IDs across responsive and summary/timeline surfaces.
- [Phase 247]: Missing billing plan and fee details stay explicitly unavailable; existing authorization and action flows remain unchanged.
- [Phase 247]: Preserve Dunning formulas, owner scope, and UTC boundaries while changing recovery presentation.
- [Phase 247]: Pair recovered and exhausted values per currency; actual zero remains distinct from missing or unsupported amounts.
- [Phase 247]: Separate historical coverage from the selected UTC window and name the cutoff-semantics help destination.
- [Phase 247]: Use dedicated Phase247 Playwright configs because the referenced Phase246 config excludes Phase247 tests.
- [Phase 247]: Independent verification passed 31/31 after race, negative-state and populated payload/history checks closed the initial gaps.
- [Phase 248]: Keep ordinary evidence on the existing Phase 245 host; use the guarded 4102 test database for exceptional scenarios.
- [Phase 248]: Bind each inspected viewport capture to exact routes, current source files, served CSS/JS bytes, and image digests.
- [Phase 248]: Owner topic and accepted finding keys and owners come from Phase 245 canonical JSON blocks; shared findings remain represented once and linked to their owning topic.
- [Phase 248]: Treat each Phase 248 capture as current only for the route and state it directly shows; retain Phase 245-247 receipts as historical at their recorded source revisions.
- [Phase 250]: 250-03: PR 49 head b9c98b20 green except the Phase 211 pixel gate (to 250-04); 8 root-cause fixes, 5 of 6 pushes
- [Phase 250]: 250-04: Phase 211 baselines re-minted only from Linux dispatch run 40232864961 after D4 classification (10 intentional owner-feedback receipts, 2 unchanged, 0 regressions); PR #49 GREEN at 5ad01dee
- [Phase 250]: 250-05: commit E is the Phase 250 pre-merge close (SUMMARY 05, VERIFICATION 2/3 with SC1 and SC2, LAND-01 Complete; LAND-02/03 Pending until 250-07). The first close 7b1b5862 was red on a SIGPIPE race in verify_release_contract.sh, fixed at source in 5561a9a9; the 30-site pipe-to-grep-q sweep and the SL-D printf/echo exemption are deferred. The body-only commit H names E as the PR #49 evidence head; the merge waits on an explicit maintainer yes (250-06)
- [Phase 250]: 250-06: maintainer chose merge-close-pr ("i like squash merge but whatever works i authorize u", then "yes"). PR #49 merged with --merge --match-head-commit 17a608cc as M 3dd5f874 (two parents, 993/993 pre-merge SHAs reachable); first main push run GREEN vs 35374333981 with the Stripe parity/reconciliation pair and the parked ratchet lane recorded, not claimed. Local main backup ref refs/backup/main-pre-250-merge = 1cc8322e
- [Phase 250]: 250-07: LAND-02/03 Complete only after the merge evidence; VERIFICATION 3/3 re-minted over seven SUMMARYs; close commits squash-merged to main from docs/250-close (maintainer prefers squash for follow-up PRs; PR #49 itself stayed a merge commit for LAND-03). D2 HIGH v1.68 deferral (accrue_events.inserted_at session-timezone dependence) carried forward
- [Phase 251]: RLS-02 publication authorized 2026-10-26: "follow ur recs. i authorize release we want to release early and often at any natural stopping point that is release worthy"
- [Phase 251]: Standing policy (from the same 2026-10-26 authorization): release at every release-worthy stopping point. Publish only from an aligned release PR whose exact head is green, with `main` green; never weaken a release gate to get there
- [Phase 251]: Main freeze (A6): from the removal of the stale `autorelease: pending` label on merged PR #50 until the 1.7.0 release PR merges, no other merge to `main`
- [Phase 251]: Partial publish: if any publish step fails partway (for example one package published and another not), stop and report; do not improvise a yank or retire
- [Phase 251]: Release Please automation never force-writes the release branch; stale/empty release PR remedy is close + delete remote branch + dispatch (251-02)
- [Phase 251]: Release PR wedge check is its own job (needs release, !cancelled()) that no publish/proof job needs; it is red until merged PR #50's autorelease: pending label is removed (251-02)
- [Phase 251]: SC1 is decided by verify_release_changelog_curated.sh, scoped to each package's ## [manifest version] section; versions below 1.7.0 are grandfathered; hyphen-suffixed phase scopes and raw commit links count as raw lines
- [Phase 251]: 251-04: PR #50 stale autorelease: pending label removed (not relabelled tagged) after dry-run proof; main frozen at FREEZE_SHA 6e285bff until release PR #55 merges
- [Phase 251]: 251-05: release PR #55 aligned to head A 2d3a4c62 by fast-forward push (curated 1.7.0 CHANGELOGs, release-notes stories, 1.7.0 pins); A is GREEN by the exact-head helper; D2 Known issues bullet ships with the UTC-session workaround, verified against the column default
- [Phase 251]: 1.7.0 merged via fail-closed gate (merge commit 20a3982c) and published to Hex for all three packages; classifier-skipped live Stripe jobs at M recorded, not claimed
- [Phase 251]: v1.68 follow-up: 250-ci-head-status push mode should read the provider-proof classifier should_run=false
- [Phase 251]: 251-07: RLS-01/02 Complete only at the close after the 251-06 publication evidence; VERIFICATION 3/3 re-minted over seven SUMMARYs; close bookkeeping squash-merged to main from docs/251-close; v1.67 milestone completion is a separate step (tags local, archive-invariant sweep immediately after)
- [Phase 252]: The static Storybook variation delegates to the production-owned subscription area and makes no claims about mounted authorization, action dispatch, provider success, or persistence.
- [Phase 252]: Contextual summary actions use Copy.action_hidden_context as the full aria-label and hide its duplicate span from the accessibility tree.
- [Phase 252]: EDGE-SCEN-01-unclassified remains unresolved; this plan proves deterministic fetch, adapter consumption, and DB-free/package separation.
- [Phase 252]: Incomplete historical projections remain valid where the domain permits them and render production-owned unavailable values and ordered caveats.
- [Phase 252]: The launcher derives target databases from fresh numeric partitions and refuses existing targets or mismatched local resources before mutation.
- [Phase 252]: Review and reset lanes stay on distinct databases, ports, and processes; Playwright never reuses an existing endpoint.
- [Phase 252]: The host-heldout lane retains its fixed port and guard contract.
- [Phase 252]: The host seed accepts only explicitly selected ordinary launch or growing-team facts after lane and disposable database checks.
- [Phase 252]: Held-out facts use independent stable identities, and cleanup locks and verifies the fixture customer owner before deleting.
- [Phase 252]: Build caller coverage from compiled declarations, checked production source markers, current routes, and ComponentRegistry contracts so missing links fail closed.
- [Phase 252]: Keep static-render reachability separate from browser DOM proof and mounted Admin or Portal behavior; record broader gaps for their owning plans.
- [Phase 252]: Reuse the application existing LiveView hook implementations in Storybook iframe.
- [Phase 252]: Static story evidence establishes content and presentation only; it does not claim mounted authorization, provider completion, or persistence.
- [Phase 252]: Left-align and border-box the action menu to keep it within the narrow Storybook preview.
- [Phase 252]: Use the existing admin and portal Hex release switches only for actual package metadata generation.
- [Phase 252]: Canonicalize the temporary root for isolated Mix builds on macOS.
- [Phase 252]: Run the full owner serially with unique numeric partitions and isolated Mix build outputs so every mutable lane belongs to this run.
- [Phase 252]: Treat static browser cells, mounted authorization, persisted state, and reset isolation as separate evidence claims.
- [Phase 252]: Keep four unclassified assumptions and two descriptor-less prohibitions visibly unresolved while reporting their concrete behavior coverage separately.
- [Phase 252]: Upload structured result bundles and per-run browser JSON; keep raw command logs out of CI artifacts.
- [Phase 252]: Keep claims finite and lexical over enumerated public surfaces; do not represent the checker as universal semantic or customer research validation.
- [Phase 252]: Use the same assertion functions for current repository subjects and injected fixtures; injection changes content only.
- [Phase 252]: Keep the browser-generated held-out clone distinct from CadenceSubscriptionFacts.held_out!/1 and manifest fixtures.
- [Phase 252]: Keep the original prohibition statements and historical reasons; modify only their authorized metadata and append remediation notes.
- [Phase 252]: Require each resolved prohibition resolution to name its exact bounded target path.
- [Phase 252]: Bound the transparency checks to finite public attribution and contradiction-control surfaces.
- [Phase 253]: Keep production query, owner scope, filter patches, and route lifecycle in SubscriptionsLive; share only the rendered collection composition.
- [Phase 253]: Use PhoenixStorybook 1.2's connected LiveComponent story transport to mount the actual DataTable and preserve its child event target.
- [Phase 253]: Keep the existing truthful Amount unavailable display because the production list has a processor price ID but no numeric price source.
- [Phase 253]: Keep production Amount unavailable wherever the source provides only a processor price ID and no numeric amount.
- [Phase 253]: Isolate each Storybook variation in its own iframe to avoid duplicate LiveView-generated DOM IDs while retaining the connected production DataTable.
- [Phase 253]: Leave SubscriptionsLive production code unchanged because mounted route assertions confirmed the existing scope and cursor behavior.
- [Phase 253]: Keep route scope, authorization, event handlers, and lazy reads in SubscriptionLive while sharing only the page composition.
- [Phase 253]: Use validated Cadence facts, production copy, and scoped links for static review/result snapshots without dispatch claims.
- [Phase 253]: Keep collection transport evidence focused on its unique one-row component and validate page story entries separately.
- [Phase 253]: Reused the real list/detail routes, existing Auth adapter seam, Processor.Fake, TestRepo and event ledger for execution evidence.
- [Phase 253]: Only an authenticated, authorized active organization from session scope may be used to preserve the initial missing-detail denial path.
- [Phase 253]: Keep the page-boundary fixture one-row limit in the deterministic story adapter and preserve Behaviour.paginate cursor generation.
- [Phase 253]: Select whole-page Storybook scenarios through supported tabs and use only a story wrapper for nested LiveComponents and the overlay target.
- [Phase 253]: Refresh Phase252 source digests through the existing manifest writer without changing its compiled cases.
- [Phase 253]: Keep unavailable amounts truthful and retain presentation-only and synthetic-stress labels.
- [Phase 253]: Keep both current and four historical unclassified assumptions unresolved; acceptance verifies their preservation instead of inferring runtime resolution.
- [Phase 253]: Promote the two Phase 05 prohibition descriptors only after native projection proves current and clean passes and two independent content violations fail.
- [Phase 253]: Keep presentation evidence separate from mounted dispatch, persistence, and provider-completion claims.
- [Phase 254]: 254-01: missing Playwright durations parse as null so committed Phase 252/253 fixtures keep parsing; the measurement harness requires finite durations itself.
- [Phase 254]: 254-01: local cold/warm/focused samples are informs_only; freeze eligibility requires an ubuntu image, a clean tree and the full D-21 protocol. DEV-254-01 (D-24 attribution, 415 s local vs 300 s target, compile 262 s) stays open until 254-09-03.
- [Phase 254]: 254-02: guard test registration requires argv.length <= 2 so argument-bearing CLI spawns under node --test keep the CLI path
- [Phase 254]: 254-02: default Playwright projects share one LAUNCHER_OWNED_AND_VISUAL_SPECS ignore list; spec ownership enforced by phase254_project_ownership.test.mjs
- [Phase 254]: 254-03: owner chose fix-in-phase for KR-254-01..05 (incl. CI-only RFC 1918 lab server address) and accept-known-red for the SL-G/UAT-contract reds until 254-18
- [Phase 254]: 254-03: overlay popover shell is role=dialog; Phase 200 guardrails job runs OTP 28.1; Phase 253 aggregate produces the transport proof before the manifest lane
- [Phase 254]: 254-04: the ledger carries an additive current block so registry and kitchen rules are data-driven; AMD-254-01 derives the pinned Phase 252 counts from the ledger (15/12/3 stays the frozen-baseline positive control)
- [Phase 254]: 254-04: duplicate evidence is the subject and survivor fact/expected blocks cross-checked against the frozen manifest at source_commit, not a boolean flag
- [Phase 254]: 254-05: the project a reconcile step depends on holds only the composition cells because Playwright runs a dependency project in full; story and review specs live in phase252-owned-stories
- [Phase 254]: 254-05: unowned loads of the composition specs register no tests; the aggregate's exact 151-cell-plus-reconcile inventory keeps real runs fail-closed
- [Phase 254]: 254-06: populated retired (CUR-254-06) as a commit-anchored duplicate of active; reference scans use per-record contexts proven at the origin commit
- [Phase 254]: 254-06: provider_pruned merged (CUR-254-07) on a declared mechanical shape (story state, group labels, item kinds); item count and description text are not part of the shape
- [Phase 254]: [254-07] Selection projection is built from the compositions module's public discovery functions, not write!/1, because write!/1 needs the gitignored run-time transport proof; depends_on precision stays group level (D-09), shared sources that are also global roots broaden to full
- [Phase 254]: [254-07] Selector adds fail-closed rules beyond D-10: empty diff, invalid base/head and unreachable head broaden to full; the projection is hard-stale on any source_digests, Phase 252 manifest or curation ledger change, so those regenerations must end with project --write (R3)
- [Phase 254]: 254-08: report invariants live in a CommonJS module (accrue_admin/e2e/phase254-selection-invariants.js) shared by the selector and the Playwright lane, because Playwright's loader cannot require() the ES-module selector
- [Phase 254]: 254-08: in affected mode an assertion binding with no selected case kind is skipped; full mode is strict, and an affected result cannot be validated without its selection (acceptance evidence stays a full sweep)
- [Phase 254]: 254-09: critical-path delta is the owner job's end offset minus the main workflow wall (queue excluded); the owner job's own added time is frozen as owner_job_added_s
- [Phase 254]: 254-09: D-24 shard rule tripped (serial per-cell p90 x cells 156.9 s vs 60 s, isolation green) so composition cells run on 3 bounded workers; remaining focused-check gap (84.4 s vs 60 s) accepted in DEV-254-07
- [Phase 254]: 254-09: Phase 252 and 253 aggregates share one admin test build via PHASE254_SHARED_BUILD_ID (validated hex id); isolated production and host builds are not shared
- [Phase 254]: 254-10: storybook.css is composed deterministically (header, PhoenixStorybook CSS, brand.css, accrue_admin.css bundle, byte-preserved dark shim tail) and CI fails when it drifts; the design review record opens at stage assessment with DR-254-01..09 (DR-254-06..09 deferred under D-36)
- [Phase 254]: 254-11: probe findings share the a11y register with axe findings (probe-<name> rule ids, exact stable targets); journey checkpoints use cell ids journey::D-29::<checkpoint> and are decided by admin-interactions.spec.js
- [Phase 254]: 254-11: 30 routed-defect entries (axe, probes and the journey) are fixed and deleted by 254-12; 8 composition cells are inside the D-36 16-cell bound and 102 outside, journey entries inside
- [Phase 254]: Red evidence is derived only from a parsed Playwright or ExUnit report (assertion errors with parsable Expected and Received values); --check-red re-parses the report and the spec sha256 binds the evidence to the spec (254-12)
- [Phase 254]: Routed accessibility defects are fixed at their lowest owning tier (token scope, component markup, focus hook, page CSS) and their register entries deleted, so the zero-match rule and the strict D-29 journey prove each fix (254-12)
- [Phase 254]: The delayed focus return in focus_trap.js runs only when focus is lost, and content of a closed details is never a focus target (254-12)
- [Phase 254]: 254-13: the correction batch tests run in the Phase 253 aggregate as two appended lanes (phase254-action-copy db-free ExUnit, phase254-design-browser with a playwright-titles reporter and source-bound per-key counts), because the composition browser lane validates an exact cell universe and rejects any extra spec.
- [Phase 254]: 254-13: design review record stands at stage corrected with fix_commit 88cd27cdc (last correction commit); DR-254-08 re-dispositioned and stays deferred because no accessibility defect was routed on summary.ax-detail-section-head.
- [Phase 254]: 254-14: A4 story routes render on the legacy server (sourcing.a4 story-routes); mounted cases capture elements (drawer panel, dunning disclosure) to keep seed-time dates out of the frame with an empty mask allowlist
- [Phase 255]: Use the plan-selected phase-local artifact path as the reversible home for the audience and journey inputs.
- [Phase 255]: Keep owner direction, repository behavior, synthetic scenarios, inference, and adopter research separate; no adopter research was found in the reviewed source set.
- [Phase 255]: Keep Portal identity, account selection, authorization policy, and branding host-owned, and make no Portal runtime or presentation change.
- [Phase 256]: The :accrue Admin profile remains explicitly opt-in; unset and empty configuration retain host-derived defaults.
- [Phase 256]: Profile identity and theme policy remain independent, and Portal identity remains host-owned.
- [Phase 256]: Apply the owner-approved questioned-charge navigation order without describing it as measured adopter frequency.
- [Phase 256]: Pass scope-aware NavBadgeHook counts through DashboardLive and verify positive/zero invoice badges in the mounted Recent Activity shell.
- [Phase 256]: Serve only registered package-owned mark files through the mounted asset handler.
- [Phase 256]: Preserve a configured host logo before profile marks, with the legacy mark for unselected profiles.
- [Phase 256]: Use existing theme state and prefers-color-scheme media handling for favicon selection.
- [Phase 256]: Extend the finite mounted asset flow for fonts and preserve no-profile Geist plus Portal font ownership.
- [Phase 256]: Use only the required normal face files and retain every matching SIL OFL notice.
- [Phase 256]: Use Besley 600 for titles and IBM Plex Mono 400 for money, IDs, and numeric roles.
- [Phase 256]: Keep profile colors and type roles within html.accrue-admin[data-admin-profile=accrue].
- [Phase 256]: Use supplied-key provenance for explicit accents; do not infer overrides by comparing color strings.
- [Phase 256]: Keep browser-composited contrast and rendered appearance evidence in Plan 256-06.
- [Phase 256]: Serve the E2E profile only through the explicit test environment selector, so host branding remains the default.
- [Phase 256]: Use a profile-scoped solid body canvas in all themes to measure text against the selected palette base.
- [Phase 256]: Build the package with ACCRUE_ADMIN_HEX_RELEASE=1 to replace the local Core path dependency without downloads.
- [Phase 257]: Preserve the ScopedPath return allowlist and pass validated list context to peer records — This retains allowed filters without expanding authorization policy.
- [Phase 257]: Display active scope, current Admin, billed owner, local customer ID, and processor customer ID separately — These facts describe different identities and authorization roles.
- [Phase 257]: Keep tax and entitlement facts unavailable in deterministic story data when source evidence is absent — Static examples should not imply unsupported customer outcomes.
- [Phase 257]: Keep exact stored provider status and provider-created versus Accrue-recorded times separate; show unavailable evidence explicitly.
- [Phase 257]: Route four action result states through Copy.Subscription while preserving SubscriptionLive.action_result_message/1.
- [Phase 257]: Direct customer detail peer returns preserve the selected tab without nesting the default customer-list path.
- [Phase 257]: Use the production payment renderer for the static story, and bind refund continuation to the reviewed provider/customer/owner identity. — Static page reuse keeps the story aligned with the routed composition while preserving its explicit non-mounted proof boundary. Provider IDs and billed ownership may change after review, so current actor/scope and exact target identity must be checked again before dispatch.
- [Phase 257]: Represent the unconfirmed subscription state through the existing runtime result owner. — Mapping the static snapshot to put_result(:unconfirmed) preserves the production result message and scoped activity recovery without adding a new action result policy.
- [Phase 257]: Keep the new subscription result story explicitly static and attribution-validated. — The story exercises SubscriptionLive.subscription_page/1, while its attribution and verification preserve the boundary that static facts do not prove mounted authorization, dispatch, provider completion, or adopter fit.
- [Phase 257]: Refresh exact inventories from compiled stories and current-run transport evidence while preserving frozen curation history. — The exact whole-page key list and generated source digests must match current compiled output; the pinned frozen baseline and kitchen evidence remain unchanged as derived curation data is regenerated.
- [Phase 257]: Use scoped inline-size containers and existing theme tokens for customer, subscription, and payment detail reflow. — Inline-size containment lets the production detail layouts adapt to both phone viewports and embedded content widths without changing the shared shell.
- [Phase 257]: Keep raw JSON evidence as an explicitly named technical disclosure and preserve exact IDs in copy controls. — Support staff can read structured evidence without presenting it as user-facing diagnosis, and exact provider/customer identifiers remain available for investigation.
- [Phase 257]: Discover every customer and payment page-story tab from rendered navigation and test at phone, wide, and embedded widths in both themes. — Dynamic discovery keeps responsive accessibility coverage aligned with the actual Storybook composition and retains the existing kitchen scan.
- [Phase 257]: Calculate primary-button text contrast against the actual derived light-theme fill while retaining dark and profile contrast behavior. — The rendered CTA uses a blended fill that differs from the host accent, so contrast must be computed from the effective color.
- [Phase 257]: Bind production renderers, their shared copy/components, scenarios and page stories into both Phase 253 consumers and the Phase 252 story owner.
- [Phase 257]: Use the canonical archive resolver for historical Phase 252/253 inputs so recurring verification remains valid after milestone archival.
- [Phase 257]: Restamp only the generated manifest digest after the current case universe changed; preserve existing thresholds, limits and frozen history.
- [Phase 257]: Keep all nine source-probe assumptions and four descriptor-less intent constraints explicitly unresolved.
- [Phase 256.1]: AdminCatalog adds JTBD and evidence crosswalks while ComponentRegistry remains the owner of primitive and group records.
- [Phase 256.1]: Phoenix Storybook 1.2 requires *.index.exs entry points; preserve the planned index.exs modules and connect them through recognized symlinks.
- [Phase 256.1]: Static story evidence keeps billed customer, billed owner, current Admin, and event actor distinct; comprehension and adopter preference remain unmeasured.
- [Phase 256.1]: Keep customer billing entries as a fragment of the canonical shared catalog; dispatch through explicit story references.
- [Phase 256.1]: Represent unsupported states and internal events with source-backed reasons; catalog visible controls separately.
- [Phase 256.1]: Kept invoice and payment examples tied to existing renderers instead of duplicating screen markup or simulating mounted actions.
- [Phase 256.1]: Mapped the legacy charges list and detail routes to their exact payment destinations.
- [Phase 256.1]: Normalized only ChargeLive's generated source-event DOM ID in the shared-render equality assertion.
- [Phase 256.1]: Keep coupon and promotion-code identities distinct and describe only fields and controls supported by their production LiveViews.
- [Phase 256.1]: Use TestRepo fixtures and direct render functions for static stories; do not mount LiveViews or trigger mutations or provider sessions.
- [Phase 256.1]: Preserve unknown owner identity and static evidence limits instead of inferring authority or adopter comprehension.
- [Phase 256.1]: Keep connected-account scenarios static and source-bounded; do not mount authenticated LiveViews, submit actions, or contact providers.
- [Phase 256.1]: Keep account identity, billed customer, owner reference, current Admin, and event actor distinct; unknown host identity stays unknown.
- [Phase 256.1]: Use resolved catalog entries in the all-fragment render sweep to avoid repeating full catalog discovery for each state.
- [Phase 256.1]: Render each state through existing production templates with deterministic assigns; do not mount routes or submit replay actions.
- [Phase 256.1]: Keep the shared ownership map to its four canonical identity roles; represent the processor delivery target separately in the webhook flow contract.
- [Phase 256.1]: Treat queue acceptance, unavailable reads, stored local status, and provider processing as distinct evidence states.
- [Phase 256.1]: Render recovery state stories through the existing LiveView templates using deterministic assigns; do not mount routes or contact providers.
- [Phase 256.1]: Keep aggregate outcomes, the current retry queue, and a subscription timeline as distinct evidence with separate denominators and meanings.
- [Phase 256.1]: Keep host scope and identity roles distinct; static stories do not assert authorization, live provider status, or operator comprehension.
- [Phase 256.1]: Keep reusable component and group facts in ComponentRegistry; the activity area links to those records.
- [Phase 256.1]: Use only synthetic, non-recipient and non-customer examples, and invoke existing production render functions without mounting routes or submitting actions.
- [Phase 256.1]: Keep Storybook navigation state IDs static so story validation does not depend on the full catalog being compiled first.
- [Phase 256.1]: Use Phoenix Storybook's five recognized `.index.exs` paths; preserve existing Area, Screen, and Flow symlinks and story paths.
- [Phase 256.1]: Keep ordinary ExUnit runs read-only and allow snapshot writes only to the phase CATALOG.json artifact.
- [Phase 256.1]: Compare Area DOM IDs and data-catalog-section identities against source-backed anchors and records.
- [Phase 257.3]: Customer filters replace history only for a single q change target; deliberate criteria and Reset push. — This keeps transient typing out of Back history while preserving explicit filter states, and query context remains separate from server authorization scope.
- [Phase 257.3]: Derive filter-history intent before removing `_target`, CSRF and `_unused_*` transport metadata; public URL context never replaces server-side owner authorization.
- [Phase 257.3]: Keep Coupon and PromotionCode as global catalog projections; do not treat organization query context as tenant ownership.
- [Phase 257.4]: Keep the existing Clipboard hook and showToast API; one toast remains the sole live result announcement.
- [Phase 257.4]: Use a native plain button and button-associated readonly textarea so exact multiline values remain reachable without moving focus.
- [Phase 257.4]: Keep normal LiveView detail navigation and validate only the local return path with ScopedPath.
- [Phase 257.4]: Use Customer record when a subscription row lacks name/email; never treat a raw customer ID as a human name.
- [Phase 257.4]: Use Processor subscription ID for the projected processor value and Subscription record ID for the local fallback because the projection does not identify a provider.
- [Phase 257.4]: Keep the subscription as the primary detail destination, provide Customer details separately, and use existing ScopedPath return construction.
- [Phase 257.4]: Preserve billed owner, billing customer, owner record, and Current Admin as separate source-backed identities.
- [Phase 257.4]: Use neutral human-facing invoice and account labels; show exact source-labelled IDs as separate copyable evidence.
- [Phase 257.4]: Keep payment and customer detail destinations distinct and preserve existing scoped routes and action targets.
- [Phase 257.4]: Capture one representative case per source family; preserve every other canonical case as explicitly unassessed.
- [Phase 257.4]: Keep the Connect account ID secondary to a neutral heading and preserve its separate owner, type, stored status, and action targets.
- [Phase 257.4]: The owner-waived manual-comprehension gate stays waived; comprehension remains unmeasured.
- [Phase 257.4]: Keep historical capture-time source hashes immutable; record later source changes separately and bound claims to their visual impact.
- [Phase 257.4]: Close only observable and independently reviewed claims; retain the waived operator-comprehension gate and unobserved provider, adopter, and OS clipboard outcomes as unmeasured.
- [Phase 257.4]: Assign F10 raw plan-key wrapping to Phase 257.11 and the contradictory one-row Webhook summary to Phase 257.5 with exact reopening evidence.
- [Phase 257.5]: Keep visible_count as the raw loaded integer and add nullable result_count only for resolved populated rows.
- [Phase 257.5]: When the at-risk queue has an active search or secondary filter, show filtered-empty copy instead of queue-empty copy.
- [Phase 257.5]: Let the subscriptions caller pass collection-specific initial read-error title and body into DataTable.
- [Phase 257.5]: Wait for the main LiveView mount and verify collection controls before capturing full-shell pilot evidence.
- [Phase 257.5]: Removed only the invoice navigation badge because the draft/open count does not describe the open/uncollectible default queue.
- [Phase 257.5]: Used the delegated Invoices label while preserving the route, owner scope, status lens, and other attention indicators.
- [Phase 257.5]: Keep raw visible_count compatibility; invoice and payment summaries consume nullable result_count only for resolved rows.
- [Phase 257.5]: Keep the existing customer summary row and render its numerical count only when result_count has resolved.
- [Phase 257.5]: Keep Failed payments selected for an empty queue and omit the numeric result count.
- [Phase 257.5]: Use status.result_count for resolved Event and Webhook summaries; keep raw visible_count out of unresolved and empty states.
- [Phase 257.5]: Preserve Webhook queue, selection, copy, owner-scope, return, and replay guards; Phase 257.8 owns broader replay reachability.
- [Phase 257.5]: Keep catalog aggregate queries global and label their visible scope as catalog totals.
- [Phase 257.5]: Describe promotion-code expiry using the existing nonpast predicate without a new soon-window.
- [Phase 257.5]: Use a neutral Parent coupon heading while keeping the actual coupon link conditional on a loaded projection.
- [Phase 257.5]: Label compact redemptions and retain the lower boundary facts.
- [Phase 257.5]: Keep Connect scope predicates and aggregates unchanged; label stored account context separately and source result counts from resolved DataTable state.
- [Phase 257.5]: Preserve the Router/AuthHook/OwnerScope pre-render halt and redirect for missing Admin access; do not add a generic collection permission panel.
- [Phase 257.5]: Leave recovery outcome meaning with Phase 257.6 and Connect readiness/status meaning with Phase 257.9.
- [Phase 257.5]: DES-02 was already complete; leave the already-dirty REQUIREMENTS.md untouched.
- [Phase 257.6]: The 7/30/90-day selector scopes recorded outcomes only; the current retry queue stays owner-scoped and independent.
- [Phase 257.6]: Exact bounds are visible as ISO UTC timestamps so the displayed values cannot silently localize under the page’s time-display preference.
- [Phase 257.6]: The campaign detail route remains unchanged; its validated return preserves owner and selected window.
- [Phase 257.6]: Only supported JSON integers within the prior int32 range count as measured MRR evidence.
- [Phase 257.6]: Apply organization scope and time windows before calculating group completeness, preserving global delegation and response shape.
- [Phase 257.6]: Store unavailable MRR as nil for empty or unsupported canonical evidence while retaining explicit zero and existing interval arithmetic.
- [Phase 257.6]: Keep the terminal event writers, lifecycle transitions, schema, adapter, API, and historical rows unchanged.
- [Phase 257.6]: Use local Braintree structs to prove the existing writer path; make no live provider or payload claim.
- [Phase 257.6]: Add quiet_queue as a production-shared situation linked to its existing source finding without adding or renaming canonical case IDs.
- [Phase 257.6]: Capture current queue and recorded outcomes separately when the full content does not fit in one viewport.
- [Phase 257.6]: Keep assigned cases visually unassessed until Plan 05 performs the independent review.
- [Phase 257.7]: Rebuild return destinations from the active owner scope and accept only the exact mounted dashboard root; reject other origins to the existing Audit Events fallback.
- [Phase 257.7]: Render unknown actor evidence explicitly and keep event type or color from implying a provider result or causal sequence.
- [Phase 257.7]: Use a useful matched mounted pilot for automated and independent expert evidence; preserve the manual operator-comprehension waiver.
- [Phase 257.7]: Use existing :clock and :events glyphs to distinguish Recent activity and Audit Events without changing routes or group ownership.
- [Phase 257.7]: Render unsupported or missing actor types as Unknown actor while preserving known source labels and exact IDs.
- [Phase 257.7]: Derive event return copy from the validated destination and keep filter, scope, and authorization boundaries unchanged.
- [Phase 257.7]: DES-02 remains support-only; its already-complete requirement status does not change.
- [Phase 257.7]: Reuse one existing AuditDelivery event across activity flow steps and validate the scoped Recent activity return with ScopedPath.
- [Phase 257.7]: Cover history partial-read retries with event-shaped DataTable controls; keep absent full-screen visuals explicitly unassessed.
- [Phase 257.7]: Keep operator comprehension unmeasured under the owner waiver; static stories and tests remain observable evidence only.
- [Phase 257.7]: Preserve exact Phase 257.7 19/257/159 counts separately from Phase 257.6 45/518/350.
- [Phase 257.7]: Accept only the two exact canonical visual cases; keep the mounted event-detail capture supplemental.
- [Phase 257.7]: Keep F12 viewport/zoom unknown, full-screen partial-history visuals unassessed, comprehension/adopter fit unmeasured, and provider outcomes unclaimed.
- [Phase 257.7]: Leave DES-02 support-only and already complete under Phase 257.2; do not change REQUIREMENTS.md.
- [Phase 257.8]: Reuse the unchanged IdBadge and clipboard hook; display processor event and local delivery IDs as separate labeled values.
- [Phase 257.8]: Preserve scoped reread, validated return, fresh step-up, eligibility, and claim-time owner checks without changing replay production code.
- [Phase 257.8]: Use separate narrow identity and recovery screenshots and bind acceptance to current source, receipt, image, and reviewer hashes.
- [Phase 257.9]: Stored readiness uses only recorded snapshot fields; absent fields stay Unknown and local deauthorization remains separate.
- [Phase 257.9]: The mounted pilot preserves session-resolved global scope and the validated filtered return path; no provider outcome is inferred.
- [Phase 257.9]: DES-02 is supporting authority for this pilot; this plan does not independently complete it.
- [Phase 257.9]: Needs attention remains the exact local predicate; All accounts is a separate lens with neutral copy.
- [Phase 257.9]: Connect failure recovery uses existing DataTable copy options and a test-only runtime Repo forwarder; no production failure seam was added.
- [Phase 257.9]: Storybook stress fixtures use a named owner scope while stable fixture identities remain unchanged.
- [Phase 257.9]: Compare S2 at the same route, scenario, viewport, theme, zoom, and DPR; retain the missing historical product-width measurement as a limit.
- [Phase 257.9]: Only visibly captured content supports visual claims; initial-error, Unknown-snapshot, and local-deauthorization remain visually unassessed.
- [Phase 257.9]: Preserve the Storybook owner routing key and assign a separate human-facing label and resting detail-link review to Phase 257.12 with exact reopening evidence.
- [Phase 257.9]: DES-02 is supporting authority and Plan 03 does not independently close the milestone requirement.
- [Phase 257.10]: Keep stored coupon validity distinct from current provider applicability.
- [Phase 257.10]: Use explicit missing-field provenance to distinguish unknown coupon terms from known absence.
- [Phase 257.10]: Require separate expert acceptance of source-matched pilot evidence before promotion-code expansion.
- [Phase 257.10]: Require joined coupon ID to equal the promotion code foreign key before rendering a coupon destination.
- [Phase 257.10]: Keep missing code, parent, expiry, count, and limit evidence distinct from known absence.
- [Phase 257.10]: Use a full compact viewport capture after moving the Storybook scroll wrapper below the sticky toolbar.
- [Phase 257.10]: Keep collection-specific unavailable copy at each DataTable consumer while preserving shared table retry behavior.
- [Phase 257.10]: Reuse the shared exact-cursor contract and add one >25-row Coupon seam fixture rather than duplicate it for promotion codes.
- [Phase 257.10]: Keep unpictured initial-error and partial-page states explicitly visually unassessed; automated recovery and independent review do not substitute for those images.
- [Phase 257.11]: Reuse the existing Riverside Dental customer and subscription identities; keep duplicate-label and hostile records in their named edge states.
- [Phase 257.11]: Keep the production predicates and authorization unchanged because the fresh-source browser baseline already passed.
- [Phase 257.11]: Use one trusted, owner-scoped Riverside fixture projection for the investigation and native queue return. — This keeps the customer, subscription, and static return on the exact same owner and filter scope.
- [Phase 257.11]: Keep action, step-up, dispatch, and outcome panels static and tied to the same subscription identity. — Storybook previews are illustrative only; mounted Fake-provider checks cover guarded local behavior.
- [Phase 257.11]: Show truthful plan and amount unavailability before the labeled exact price reference; do not infer plan details from the ID. — A raw processor ID does not establish the friendly plan name or amount.
- [Phase 257.11]: Preserve the original flow baseline images and correct their fixture-provenance claims rather than overwrite them. — Historical evidence remains immutable; provenance mismatches stay visible.
- [Phase 257.11]: Keep eight unrelated Storybook copy assertion failures visible for the owning specimen/contract phase. — The mismatches concern other catalog flows and belong to Phase 257.12.
- [Phase 257.12]: Keep the effective-Light theme reset and mark visibility in the Storybook-only preview stylesheet.
- [Phase 257.12]: Pass static coupon-preview behavior only from Storybook adapters; mounted routes keep interactive defaults.
- [Phase 257.12]: Assert the compact caption where compact_preview is enabled and preserve each older flow’s substantive route checks.
- [Phase 257.12]: Use stable, provider-shaped fictional IDs for ordinary payment/refund examples while preserving local associations, stored facts, and stress fixtures.
- [Phase 257.12]: Opt Storybook into a static payment presentation; keep mounted ChargeLive interactive by default.
- [Phase 257.12]: Hand off missing-evidence UUID fallback and payment hierarchy to Phase 257.13 with immutable captures.
- [Phase 257.12]: Display the organization name only when connected-account owner type and stable owner ID match; otherwise retain the honest local reference.
- [Phase 257.12]: Keep the mounted Connect style nonce-authorized and scope the Storybook rule to its preview sandbox; leave shared CSS out of this change.
- [Phase 257.12]: Assert the synthetic Storybook organization href without opening it; verify detail and return on the seeded global mounted route.
- [Phase 257.12]: Generate the specimen and finding crosswalk from canonical sources and derive exact case sets; keep source-backed gaps explicitly open.
- [Phase 257.12]: Keep the Plan 02 static-preview guard; update its stale source-contract assertion without weakening hidden and aria-hidden checks.
- [Phase 257.13]: Keep the canonical Riverside payment fixture and add Braintree as an internal capability variation without expanding public story navigation.
- [Phase 257.13]: Use the existing refundable-minor calculation for a positive-balance guard while preserving currency precision and current authorization checks.
- [Phase 257.13]: Keep payment_page/1 mounted by default and explicitly mark Storybook catalog detail fixtures static.
- [Phase 257.13]: Payment results follow the investigation order; static previews navigate to already-rendered Activity evidence.
- [Phase 257.13]: RelatedResources owns accessible decorative icon semantics and theme-token focus treatment while caller hrefs remain scoped.
- [Phase 257.13]: Build and commit Plan 02 CSS in isolation; keep the combined Webhook source and output diff unstaged.
- [Phase 257.13]: Preserve ConnectionState.ensurePageFocus; record the actual main-to-breadcrumb first Tab and reverse keyboard path to the skip link.
- [Phase 257.13]: Keep embedded width/refund CSS unchanged until Plan 04 measures the registered Storybook invoice specimen on a fresh route.
- [Phase 262]: Event detail reuses ScopedPath.return_destination and the current owner scope for billing return context.
- [Phase 262]: Invoice and Payment lead related resources; duplicate Source and Actor webhook destinations are consolidated while actor facts remain visible.
- [Phase 262]: UIQ-08 is complete from the visible canonical Storybook job and source-linked evidence; Phase 265 still owns the promised owner feedback checkpoint.
- [Phase 262]: Keep the paid invoice as the primary billing path and do not invent a source webhook.
- [Phase 262]: Use local Storybook targets while preserving production href metadata.
- [Phase 262]: Treat historical generic screenshots as unmatched context for the canonical invoice.paid scenario.
- [Phase 262]: Keep mounted authorization, static composition, and visual geometry as separate evidence claims.
- [Phase 262]: Static Invoice events links use exact subject_type and subject_id criteria matching production.
- [Phase 262]: The actor-ID decoy is isolated with transaction rollback because the event ledger rejects deletes.
- [Phase 262]: Phase 262 remains in verification pending independent gap re-verification.
- [Phase 263]: Use direct Storybook route links for static refund previews. — This keeps static product specimens free of LiveView business events while routing reviewers to named review and result states; the composed flow uses local fragments.
- [Phase 263]: Keep mounted refund confirmation and dispatch in the existing ChargeLive owner. — Storybook remains preview-only; existing eligibility and server-side step-up and fresh-target guards continue to own real money movement.
- [Phase 263]: Use actual viewport-region screenshots when Storybook content is inside nested scrolling. — The browser fullPage output covered the workbench viewport but omitted lower flow content, so it cannot prove a below-fold specimen or state.
- [Phase 263]: Keep stable result_failed key while labeling the visible state Refund declined; mounted failed remains Not confirmed. — The static provider-decline specimen and unexpected stored mounted failure have different meanings and next steps.
- [Phase 263]: Catalog the static Refund charge anchor separately from mounted event controls. — The preview link is visible navigation and does not invoke refund handlers or provider dispatch.
- [Phase 263]: Use one processor-support predicate for refund entry availability and its unsupported-processor explanation. — This keeps visible unavailability consistent with the source action gate while missing evidence remains eligible.
- [Phase 264]: Activity links preserve the exact invoice, owner-scoped source context, and local static return.
- [Phase 264]: The Event unavailable specimen uses production failure rendering with an inert retry and visible local return.
- [Phase 264]: Preserve the filtered invoice queue and active owner in production source URLs while keeping Storybook preview links local.
- [Phase 264]: Defer the two mobile-visible duplicate invoice actions to Phase 265 with source-linked reopening evidence.
- [Phase 264]: Independent verification passed; UIQ-11 is complete. Preserve all seven Phase 263 carry-forward flags as unresolved.
- [Phase 264 review]: Carry narrow failure-heading clipping, the narrow Event-title size mismatch, duplicate mobile invoice links, and the invoice-cause wording limit into Phase 265 for source-linked disposition.
- [Phase 265]: Consolidate the duplicate invoice detail destination at the row/action owner and retain the invoice-number link with an explicit accessible name.
- [Phase 265]: Keep the ordinary invoice story balance-only because the specimen stores no original charge cause.
- [Phase 265]: Reuse the existing deterministic payment_dom_suffix for collection and detail specimens; preserve unsuffixed mounted IDs.
- [Phase 265]: Apply the suffix to payment table/filter and row-copy IDs because the full-document RED test exposed those collisions.
- [Phase 265]: Compare reload-stable IDs within the product flow; Phoenix Storybook wrapper IDs are runtime-generated.
- [Phase 265]: Keep the invoice queue focused on invoice/customer identity, status, balance due, due date, and collection method; move processor ID and tax/ownership diagnostics to detail.
- [Phase 265]: Separate account-wide invoice totals from matching-row counts and use unified search plus status and collection-method filters.
- [Phase 265]: Use No due date for automatic collection and a real deadline for Send invoice; show paid-of-total detail only for partial payment.
- [Phase 265]: Show realistic Storybook controls as Preview only and keep them inert; mounted checks cover working filters.
- [Phase 265]: Treat the owner response as preference feedback on invoice examples only; do not infer operator comprehension or preference on other flows.
- [Phase 273]: Preserve the pinned source snapshot independently of planning commits; Phase 274 must name the release-metadata successor.
- [Phase 274]: Keep package versions at 1.7.0; do not guess a target version without candidate-specific Release Please output.
- [Phase 274]: Treat exact-candidate remote readiness as unavailable and leave PKG-01 partial.
- [Phase 274]: Use actual Hex archive bytes for package and host migration evidence; a local path dependency does not establish registry resolution.
- [Phase 274]: Describe the UTC migration as a default correction for new writes; historical non-UTC values may remain shifted.

### Pending Todos

- [2026-11-11] [ui] Clarify Admin navigation counts and invoice naming — [todo file](.planning/todos/pending/2026-11-11-clarify-admin-navigation-counts-and-invoice-naming.md)
- [2026-11-11] [ui] Recompose Recent activity hierarchy — [todo file](.planning/todos/pending/2026-11-11-recompose-recent-activity-hierarchy.md)
- [2026-11-11] [ui] Recompose recovery controls funnel and empty states — [todo file](.planning/todos/pending/2026-11-11-recompose-recovery-controls-funnel-and-empty-states.md)
- [2026-11-11] [ui] Standardize collection summaries and empty states — [todo file](.planning/todos/pending/2026-11-11-standardize-collection-summaries-and-empty-states.md)
- [2026-11-11] [ui] Unify Admin filters and stabilize layout — [todo file](.planning/todos/pending/2026-11-11-unify-admin-filters-and-stabilize-layout.md)
- [2026-11-11] [ui] Unify record identity hierarchy and copy feedback — [todo file](.planning/todos/pending/2026-11-11-unify-record-identity-hierarchy-and-copy-feedback.md)
- [2026-11-16] [testing] Add route-target reconciliation coverage — [todo file](.planning/todos/pending/2026-11-15-add-route-target-reconciliation-coverage.md)
- [2026-11-15] [testing] Keep Phase 257.2 evidence-consumer tests valid after later invoice-source changes — [todo file](.planning/todos/pending/2026-11-15-refresh-phase2572-historical-source-binding-consumer.md)
- [2026-11-15] [planning] Resume whole-number phase numbering — [todo file](.planning/todos/pending/2026-11-15-resume-whole-number-phase-numbering.md)
- [2026-11-18] [testing] Add Admin brand v2 token parity — [todo file](.planning/todos/pending/2026-11-18-add-admin-brand-v2-token-parity.md)
- [2026-11-18] [security] Update advisory-affected Hex dependencies — [todo file](.planning/todos/pending/2026-11-18-update-advisory-affected-hex-dependencies.md)

### Deferred / Dormant

- **SEED-008 — `mailglass ~> 1.0` caps every downstream consumer at 1.x** (planted 2026-09-15, Phase 230).
  `accrue/mix.exs:68` pins `{:mailglass, "~> 1.0"}` while Hex has mailglass 2.5.0, so no host
  depending on Accrue can reach 2.x. NOT a one-line bump: 118 call sites across `accrue/lib` and
  `accrue_admin/lib` (`use Mailglass.Mailable`, `Mailglass.Message`, `Mailglass.Renderer`).
  "Stays capped, documented" is a legitimate outcome; the README half is cheap and standalone.
  See `.planning/seeds/SEED-008-mailglass-downstream-major-cap.md`.

- **Pre-existing, out of scope for Phase 230:** `.github/workflows/ci.yml:611` matches phase 190's
  PRE-ARCHIVE path (`.planning/phases/190-…`) inside a `grep -Eq` against a changed-files listing.
  Phase 190 is archived, so that alternation branch no longer matches anything and the relevance
  gate has quietly stopped firing for phase-190 evidence changes. Annotated
  `archive-sweep-exempt:` (it is a content match, not a path read) but the staleness itself is
  unfixed and belongs to whoever owns that gate. Recorded in `230-REVIEW.md` as an observation.

### Blockers/Concerns

- **Phase 263 carry-forward:** Five plan prohibitions and two unclassified edge probes remain unresolved. The owner accepted carrying them forward as flagged; this does not assert behavioral resolution. Preserve the flags and evidence limit while continuing Phases 264–265.

- **Phase 257.3 nonblocking UI findings:** Clarify the Webhooks queue status wording in Phase 257.8 and correct the Connect Status column in Phase 257.9. The full-pane focus outline remains a visual warning; the edited filters retain visible keyboard focus. No operator-comprehension result is claimed.

- **Workflow metadata follow-up:** The broader executable-UAT contract flags unchanged Phase 255 document-review coverage as human judgment. Phase 256.1's scoped contract and canonical completion pass. Preserve the completed Phase 255 review; reconcile metadata separately instead of repeating UAT. See the current reconciliation note.

- **Phase 254:** No phase blocker remains. Three UI polish follow-ups are deferred by owner disposition; two non-owner CI reds were classified. The independent HIGH event-session-timezone correctness candidate remains unresolved and outside v1.68 scope.

- **Archived v1.65:** Phase 244 has no remaining verification blockers; milestone audit passed and archival is complete. Preserve revision-specific evidence and distinguish local acceptance from remote delivery.
- **Resolved by v1.62:** the `main`/v1.61 divergence, the stale local `main` ref, the four unpublished audit-closure commits, and the unavailable live-CI monitor. All are reconciled into the integration candidate with committed evidence.
- **Historical v1.62 candidate:** the frozen candidate SHA is red on `docs-contracts-shift-left`, `release-gate` (Floor, Primary, Primary+OpenTelemetry), and `phase18-tax-gate`. Fixes exist on the milestone line but were deliberately not force-pushed into the frozen ref. Release requires re-gating at the new head.
- **Archived v1.62 validation debt:** Nyquist validation is partial — 229 genuine PARTIAL, 230 MISSING, 231/232 `draft`.
- Phase 243 Plan 01 and EVR-03 are complete: the twelve reviewed Linux baselines passed the complete-set guard and Phase 211 pixel comparison in GitHub Actions run 38083267168.
- Phase243 Plans02/03 are complete: full-wrapper and later mounted custody/asset/preview checks passed at their recorded revisions with authoritative state preserved. Default-volume fingerprint reconciliation matched the original procedure; final independent verification and ordered UAT passed.

### Quick Tasks Completed

| # | Description | Date | Commit | Status | Directory |
|---|-------------|------|--------|--------|-----------|
| 260915-dpd | Fix eager Mix.env/0 evaluation in Accrue auth modules that crashes OTP releases at boot | 2026-09-15 | 5653216c | — | [260915-dpd-fix-eager-mix-env-0-evaluation-in-accrue](./quick/260915-dpd-fix-eager-mix-env-0-evaluation-in-accrue/) |
| 260916-gda | Close phase-231 loose ends: STATE.md standing sections, gap-closure TAP harness, 229-UAT regen, CR-01 window-disposition invariant, WR-01 expected-repository validation, REQUIREMENTS.md gate wording | 2026-09-16 | f5b6d390 | — | [260916-gda-close-phase-231-loose-ends-state-md-stan](./quick/260916-gda-close-phase-231-loose-ends-state-md-stan/) |
| 260916-hl9 | Resolve the sibling dependency-operator contradiction between CLAUDE.md and the code, and make it machine-enforced | 2026-09-16 | 9f309871 | — | [260916-hl9-resolve-the-sibling-dependency-operator-](./quick/260916-hl9-resolve-the-sibling-dependency-operator-/) |
| 260917-l7v | Shift left seven phase-232 session failure modes into merge-blocking CI guards (SL-A through SL-G) | 2026-09-17 | b42c64a5 | — | [260917-l7v-shift-left-phase-232-session-lessons-int](./quick/260917-l7v-shift-left-phase-232-session-lessons-int/) |
| 260918-rpt | Fix release-PR title generation (grouped ${version} with no root package) that made release 1.6.0 tag nothing while reporting success; add a merge-blocking round-trip guard | 2026-09-18 | 11cf1e02 | — | [260918-rpt-fix-release-pr-title-generation](./quick/260918-rpt-fix-release-pr-title-generation/) |
| 260918-e8m | Correct v1.62 ROADMAP doc-truth drift before archive: two Phase 231 success criteria claimed green gates the candidate SHA never earned, plus a stale 16/20 plan count | 2026-09-18 | 62c5c6a0 | — | [260918-e8m-correct-v1-62-roadmap-doc-truth-drift-be](./quick/260918-e8m-correct-v1-62-roadmap-doc-truth-drift-be/) |
| 260918-hnk | Close v1.62 audit tech-debt item #2: the candidate SHA's merge-blocking gates are green at the shipped head, so record the resolution with its evidence | 2026-09-18 | 27a0e42c | — | [260918-hnk-close-v1-62-audit-tech-debt-item-2-candi](./quick/260918-hnk-close-v1-62-audit-tech-debt-item-2-candi/) |
| 261008-cb9 | Repair two warnings that make the required Admin CI test command fail with --warnings-as-errors: keep all handle_event/3 clauses contiguous by moving prepare_staged_action/2 below them, and rename the unused view test binding to _view. Run the Admin package CI test command and record the change as a quick task. Keep Phase 235 artifacts and checkout source untouched. | 2026-10-08 | 795114d9 | — | [261008-cb9-repair-two-warnings-that-make-the-requir](./quick/261008-cb9-repair-two-warnings-that-make-the-requir/) |
| 261008-cjc | Repair Playwright CI: automate the existing test-only step-up code in the webhook replay journey and make Phase 234 saved post-layout evidence read-only by default | 2026-10-08 | 519ef895 | Verified | [261008-cjc-repair-playwright-ci-automate-the-existi](./quick/261008-cjc-repair-playwright-ci-automate-the-existi/) |
| 261008-ffy | Repair Phase 235 regression gaps; isolate Braintree tests, restore processor-neutral facade docs, and add focused CI proof | 2026-10-08 | 42c28c17 | Verified | [261008-ffy-repair-phase-235-regression-gaps-by-isol](./quick/261008-ffy-repair-phase-235-regression-gaps-by-isol/) |
| 261008-lbv | Repair Phase 236 Hosted Fields security gaps: retry stale asynchronous setup after LiveView updates and guarantee readable malformed-token styles with automated browser coverage | 2026-10-08 | adcdbbfa | complete | [261008-lbv-fix-phase-236-security-audit-gaps-retry-](./quick/261008-lbv-fix-phase-236-security-audit-gaps-retry-/) |
| 261024-pla | Route archive-unaware phase 245/248 verifier literals through phase_evidence_path so the archive sweep passes | 2026-10-24 | 193a8a8e | — | [261024-pla-route-archive-unaware-phase-245-248-veri](./quick/261024-pla-route-archive-unaware-phase-245-248-veri/) |
| 261025-vdn | CI/CD efficiency PR #52: pruned third-party `_build` cache, PR-only cancellation, deps partition count, per-job timeouts, SHA-pinned setup-beam, release-gate docs dedupe, SL-D builtin-producer ban (CI 37.9m/151 runner-min -> 21.1m/88 warm) | 2026-10-26 | 671f02d8 | — | [261025-vdn-ci-cd-efficiency-pr](./quick/261025-vdn-ci-cd-efficiency-pr/) |
| 261129-pvb | Explain and link each Storybook flow step | 2026-11-29 | f717a88bf | Verified | [261129-pvb-explain-and-link-each-storybook-flow-ste](./quick/261129-pvb-explain-and-link-each-storybook-flow-ste/) |
| 261129-qg1 | Polish Admin walkthroughs and subscription detail | 2026-11-29 | d22c8ac7f | Verified | [261129-qg1-name-storybook-steps-for-the-operator-ta](./quick/261129-qg1-name-storybook-steps-for-the-operator-ta/) |
| 261129-s02 | Remove Component coverage from the Storybook sidebar | 2026-11-29 | 46dd3e0d5 | Verified | [261129-s02-remove-the-component-registry-from-story](./quick/261129-s02-remove-the-component-registry-from-story/) |
| 261129-s4q | Improve the Recent activity overview hierarchy | 2026-11-29 | ed58e70a1 | Verified | [261129-s4q-make-recent-activity-easier-to-scan-in-t](./quick/261129-s4q-make-recent-activity-easier-to-scan-in-t/) |
| 261130-cfc | Name the Storybook Accrue Admin | 2026-11-30 | c47760715 | Verified | [261130-cfc-name-the-storybook-accrue-admin](./quick/261130-cfc-name-the-storybook-accrue-admin/) |
| 261130-d9f | Make Storybook Area indexes plain and unify Flow walkthroughs | 2026-11-30 | f0c87d3e2 | Verified | [261130-d9f-make-storybook-area-indexes-plain-and-na](./quick/261130-d9f-make-storybook-area-indexes-plain-and-na/) |
| 261130-dyl | Keep Storybook preview search below the workbench header | 2026-11-30 | dc6bd0726 | Verified | [261130-dyl-keep-storybook-preview-search-below-the-](./quick/261130-dyl-keep-storybook-preview-search-below-the-/) |
| 261130-e45 | Refine Audit Events filters and catalog their controls | 2026-11-30 | c824f8ec1 | Verified | [261130-e45-refine-audit-events-filters-and-show-the](./quick/261130-e45-refine-audit-events-filters-and-show-the/) |
| 261130-ekm | Fix the Filter Field Storybook specimen width | 2026-11-30 | f518c1d83 | Verified | [261130-ekm-fix-the-filter-field-storybook-specimen-](./quick/261130-ekm-fix-the-filter-field-storybook-specimen-/) |
| 261130-f4j | Standardize Phoenix Storybook primitive previews and code samples | 2026-11-30 | a37f12556 | Verified | [261130-f4j-standardize-phoenix-storybook-primitive-](./quick/261130-f4j-standardize-phoenix-storybook-primitive-/) |
| 261130-ffy | Show clipboard feedback inside the Copyable ID preview | 2026-11-30 | af8000366 | Verified | [261130-ffy-show-clipboard-feedback-inside-the-copya](./quick/261130-ffy-show-clipboard-feedback-inside-the-copya/) |
| 261130-ft9 | Show production Page Headers and move actions below the description | 2026-11-30 | 80aa39c08 | Verified | [261130-ft9-reuse-the-live-subscriptions-description](./quick/261130-ft9-reuse-the-live-subscriptions-description/) |
| 261130-g1l | Keep the Page Header gallery production-backed | 2026-11-30 | 9def87b41 | Verified | [261130-g1l-remove-the-invented-subscriptions-action](./quick/261130-g1l-remove-the-invented-subscriptions-action/) |
| 261130-g50 | Remove redundant descriptions from Admin screen headers | 2026-11-30 | 2b856cd4a | Verified | [261130-g50-remove-redundant-descriptions-from-admin](./quick/261130-g50-remove-redundant-descriptions-from-admin/) |
| 261130-gjq | Label and compact the sidebar display preferences | 2026-11-30 | b0fb5157b | Verified | [261130-gjq-label-and-compact-the-sidebar-display-pr](./quick/261130-gjq-label-and-compact-the-sidebar-display-pr/) |
| 261130-go3 | Add flat icon segments for sidebar display preferences | 2026-11-30 | 9d25098d2 | Verified | [261130-go3-add-icon-labels-and-segment-the-sidebar-](./quick/261130-go3-add-icon-labels-and-segment-the-sidebar-/) |
| 261130-gv8 | Shorten global search and show connection status as a toast | 2026-11-30 | 72f2b505d | Verified | [261130-gv8-shorten-global-search-and-show-connectio](./quick/261130-gv8-shorten-global-search-and-show-connectio/) |
| 261130-h0y | Add Active organization variant to the Sidebar story | 2026-11-30 | f60e66802 | Verified | [261130-h0y-add-active-organization-variant-to-the-s](./quick/261130-h0y-add-active-organization-variant-to-the-s/) |
| 261130-h4w | Simplify main screen headers, order Storybook, and catalog display preferences | 2026-11-30 | c40181d0d | Verified | [261130-h4w-simplify-main-screen-headers-and-order-s](./quick/261130-h4w-simplify-main-screen-headers-and-order-s/) |
| 261130-hfu | Clarify subscription details and organize Storybook screens and areas | 2026-11-30 | 98f4128a2 | Verified | [261130-hfu-bring-subscription-status-and-actions-ab](./quick/261130-hfu-bring-subscription-status-and-actions-ab/) |
| 261130-hpo | Make Admin Areas easy to browse and link to focused screens | 2026-11-30 | 2c570ef10 | Verified | [261130-hpo-make-admin-areas-easy-to-browse-and-link](./quick/261130-hpo-make-admin-areas-easy-to-browse-and-link/) |
| 261130-sua | Align the Storybook taxonomy and put sections under screens | 2026-11-30 | 6897a6946 | Verified | [261130-sua-align-the-storybook-taxonomy-and-put-sec](./quick/261130-sua-align-the-storybook-taxonomy-and-put-sec/) |
| 261130-t53 | Catalog payment detail sections and remove the domain directory | 2026-11-30 | d90ec83b5 | Verified | [261130-t53-catalog-payment-detail-sections-and-remo](./quick/261130-t53-catalog-payment-detail-sections-and-remo/) |
| 261130-tbc | Use the same ID label on payment overview states | 2026-11-30 | 5a8ba3a94 | Verified | [261130-tbc-use-the-same-id-label-on-payment-overvie](./quick/261130-tbc-use-the-same-id-label-on-payment-overvie/) |
| 261130-tgu | Refine Admin payment history and Storybook screens | 2026-11-30 | 1dcd1095f | Verified | [261130-tgu-clarify-payment-refund-history-and-activ](./quick/261130-tgu-clarify-payment-refund-history-and-activ/) |
| 261130-uga | Align Admin collection title and filter spacing | 2026-11-30 | 95545a31f | Verified | [261130-uga-unify-title-to-filter-spacing-across-adm](./quick/261130-uga-unify-title-to-filter-spacing-across-adm/) |
| 261130-ukz | Refine Customers and shared detail and collection layouts | 2026-11-30 | 775d29734 | Verified | [261130-ukz-polish-customers-filters-and-copyable-id](./quick/261130-ukz-polish-customers-filters-and-copyable-id/) |
| 261203-ggm | Fix Event timestamp timezone dependence | 2026-12-03 | 913596e44 | Verified | [261203-ggm-fix-event-timestamp-timezone-dependence](./quick/261203-ggm-fix-event-timestamp-timezone-dependence/) |

### Roadmap Evolution

- Phase 256.1 inserted after Phase 256: Move the comprehensive JTBD-led Admin inventory into v1.69 before Phase 257 gap closure and Phase 258; treat it as the prerequisite for further Admin UI polish. (URGENT)
- Phase 257.1 inserted after Phase 257: Owner approved systematic scenario design review across the full Admin catalog within v1.69 before Phase 258; Phase 257 pilot subsequently completed under owner-revised automated/expert acceptance. (URGENT)
- Phase 257.2 inserted after Phase 257.1: Repair shared patterns selected from the scenario review ledger; further bounded flow phases follow findings before Phase 258. (URGENT)
- Phase 257.4 inserted after Phase 257.3: Record identity and copy affordances (URGENT)
- Phase 257.5 inserted after Phase 257.4: Collection summaries and empty/loading/error states (URGENT)
- Phase 257.6 inserted after Phase 257.5: Recovery queue and recorded-outcome truth (URGENT)
- Phase 257.7 inserted after Phase 257.6: Activity, actor, and return context (URGENT)
- Phase 257.8 inserted after Phase 257.7: Webhook failure and replay reachability (URGENT)
- Phase 257.9 inserted after Phase 257.8: Connected-account readiness and attention (URGENT)
- Phase 257.10 inserted after Phase 257.9: Commercial coupon and promotion-code recovery (URGENT)
- Phase 257.11 inserted after Phase 257.10: Coherent customer-to-subscription investigation (URGENT)
- Phase 257.12 inserted after Phase 257.11: Phoenix Storybook specimens and contract documentation (URGENT)
- Phase 257.13 inserted after Phase 257.12: Residual billing detail evidence and legibility (URGENT)
- Phase 257.3 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.4 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.5 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.6 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.7 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.8 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.9 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.10 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.11 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.12 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.13 edited: Recorded the owner-approved scope, acceptance criteria, and dependencies from Phase 257.2 FOLLOWUPS.
- Phase 257.2 edited: Recorded owner-decision closeout and approved all residual finding assignments.
- Phase 258 edited: Made the Phase 258 barrier explicit: required work from owner-approved Phases 257.3–257.13 must finish or receive specific owner deferral acceptance.
- Phase 258 edited: Enumerated every approved prerequisite phase ID in the Phase 258 dependency barrier.

## Deferred Items

Items acknowledged and deferred at milestone close, most recent first:

| Category | Item | Status | Deferred At | Milestone |
|---|---|---|---|---|
| verification_gaps | 275/275-VERIFICATION.md | gaps_found; GATE-01 accepted as a known limit (six tests outside default hosted CI, not run) | 2026-12-10 | v1.74 |
| seeds | SEED-261209-ci1 | dormant | 2026-12-10 | v1.74 |
| deferred_items | 275/deferred-items.md: Hosted exact-SHA disposition (GATE-01 coverage clause, Phase 200 critical path) | acknowledged | 2026-12-10 | v1.74 |
| deferred_items | 275/deferred-items.md: Current candidate disposition (local 50b4cb31 cohort, historical) | acknowledged | 2026-12-10 | v1.74 |
| deferred_items | 274/deferred-items.md: trailing whitespace in Phase 273/274 planning Markdown | acknowledged | 2026-12-10 | v1.74 |
| seeds | SEED-261121-td4 | dormant until repeated actionable work is established | 2026-11-29 | v1.72 |
| seeds | SEED-261125-113 | dormant until the Admin work and adopter criteria are met | 2026-11-29 | v1.72 |
| todos | 2026-11-11-recompose-recent-activity-hierarchy.md | (presence-only) | 2026-11-20 | v1.69 |
| todos | 2026-11-15-add-route-target-reconciliation-coverage.md | (presence-only) | 2026-11-20 | v1.69 |
| todos | 2026-11-15-resume-whole-number-phase-numbering.md | (presence-only) | 2026-11-20 | v1.69 |
| todos | 2026-11-18-add-admin-brand-v2-token-parity.md | (presence-only) | 2026-11-20 | v1.69 |
| verification_gaps | 257.13/257.13-VERIFICATION.md | gaps_found; 136/142 visual cases unassessed | 2026-11-20 | v1.69 |
| deferred_items | 256/deferred-items.md: package-doc verifier annotation issue | acknowledged; resolved record | 2026-11-20 | v1.69 |
| deferred_items | 256/deferred-items.md: selected-profile accent opacity boundary | acknowledged; approved compatibility boundary | 2026-11-20 | v1.69 |
| deferred_items | 257.1/deferred-items.md: existing unused `resource` compiler warning | acknowledged | 2026-11-20 | v1.69 |
| deferred_items | 257.11/deferred-items.md: existing compiler, exchange-rate, and Playwright warnings | acknowledged | 2026-11-20 | v1.69 |
| deferred_items | 257.4/deferred-items.md: existing Storybook asset-path and TestRepo build notices | acknowledged | 2026-11-20 | v1.69 |
| deferred_items | 257.5/deferred-items.md: existing format and unused-variable warnings | acknowledged | 2026-11-20 | v1.69 |
| deferred_items | 257.7/deferred-items.md: existing unused-variable warnings in source and test | acknowledged | 2026-11-20 | v1.69 |
| deferred_items | 257.9/deferred-items.md: existing unused `resource` compiler warning | acknowledged | 2026-11-20 | v1.69 |
| deferred_items | 252/deferred-items.md: Deferred Items  - The guarded host integration run still prints the existing ExMoney warning that automatic exchange-rate service startup is deprecated. It originates from the test runtime, is already tracked in `.planning/REQUIREMENTS.md` under preserved prior backlog, and is outside 252-04's source and acceptance scope. | acknowledged | 2026-11-04 | v1.68 |
| requirement | `accrue_events.inserted_at` session-timezone dependence, found by Phase 250 research | resolved by [Quick task 261203-ggm](quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md) for new writes after migration | 2026-12-03 | v1.67 |
| deferred_items | 240/deferred-items.md: Admin asset build reports unavailable development Storybook CSS/JS asset paths while completing the package build successfully | acknowledged | 2026-10-10 | v1.64 |
| deferred_items | 240/deferred-items.md: ExMoney reports deprecated automatic exchange-rate service startup during the Admin ExUnit suite | acknowledged | 2026-10-10 | v1.64 |
| requirement | HOST-01..03 | Deferred at v1.60 override closeout | — | v1.60 |
| requirement | READY-01..02 | Deferred at v1.60 override closeout | — | v1.60 |
| seed | SEED-008-mailglass-downstream-major-cap | dormant — acknowledged and deferred at v1.62 override closeout | 2026-09-18 | v1.62 |
| UI refinement | Phase 233 inherited Portal spacing/type/theme targets and narrow Admin density | Follow up in Phases 235/236 and 234/237; see 233-UI-DISPOSITION.md | — | — |
| archived metadata | Extra executable-UAT probe starting at Phase 218 lacks a deterministic completion date | Outside configured CI scope; current CI self-test, opted-in scan, and all-since-229 checks pass | — | — |
| seeds | SEED-008 | dormant | 2026-10-09 | v1.63 |
| verification_gaps | 239/239-VERIFICATION-INITIAL.md | gaps_found | 2026-10-09 | v1.63 |
| verification_gaps | v1.32/099-VERIFICATION.md | gaps_found | 2026-10-09 | v1.63 |
| deferred_items | 235/deferred-items.md: Deferred Items — Phase 235 Plan 01 — `accrue_admin/lib/accrue_admin/live/subscription_live.ex:172` emits an existing compiler warning because `handle_event/3` clauses are not grouped. This is unrelated to the mounted checkout hook and browser spec. — The host test application emits an existing `ex_money` warning about automatically starting the exchange rate service. This is unrelated to the mounted checkout hook and browser spec. | acknowledged | 2026-10-09 | v1.63 |

### v1.66 closeout acknowledgements

| Category | Item | Date | Milestone |
|---|---|---|---|
| deferred_items | Phase 246/deferred-items.md: `side-tab`: thick left border using warning token — line 3819 — Existing warning-state treatment, outside changed selectors. | 2026-10-12 | v1.66 |
| deferred_items | Phase 246/deferred-items.md: `side-tab`: thick left border using danger token — line 5032 — Existing danger-state treatment, outside changed selectors. | 2026-10-12 | v1.66 |
| deferred_items | Phase 246/deferred-items.md: `side-tab`: thick left border using strong border token — line 5252 — Existing card decoration, outside changed selectors. | 2026-10-12 | v1.66 |
| deferred_items | Phase 246/deferred-items.md: `overused-font`: Geist — line 7 — Existing project-wide typeface; a typography change requires separate design review. | 2026-10-12 | v1.66 |
| deferred_items | Phase 246/deferred-items.md: `overused-font`: Geist Mono — line 14 — Existing project-wide mono typeface; a typography change requires separate design review. | 2026-10-12 | v1.66 |

## Post-v1.48 Pause Rule

After v1.48, broad feature milestones remain closed by default unless reopened by concrete adopter failure, correctness/security/data-loss risk, repeated support issue, operational failure, or explicit strategy change.

v1.55 OSS Quality Evaluation & Hardening Roadmap shipped on 2026-07-03 as maintenance / release-readiness / support-contract hardening under stable core. It was audit-only and produced evidence-backed software quality, CI/CD, and DB schema-contract artifacts plus a ranked implementation roadmap; it did not change product behavior, public APIs, DB defaults, CI required-check topology, release automation, or runtime UI.

v1.58 lattice_stripe 2.x Bump & Stripe-Native Entitlements Sync opened 2026-07-30 as **maintenance / dependency currency plus closing a prior explicitly-deferred capability** (SEED-005's trigger fired 2026-07-29 when lattice_stripe `2.0.0` published with entitlements support, unblocking Phase 127's deferred optional Stripe-native sync). Not broad feature scope: stays inside the already-shipped entitlements feature, keeps the local plan→feature map canonical as the sole grant gate (D-01/D-11), and keeps `scripts/ci/verify_entitlement_sync_isolation.sh` green throughout.

Active v1.59 clears the reopen rule through a concrete adopter requirement and explicit strategy change. B2C Alpha needs coherent Stripe/Apple account access plus extended offline use; the reusable signal is recorded without adopter identity or PII in `.planning/research/MULTI-RAIL-OFFLINE-ENTITLEMENTS.md`.

### Historical Research Assets

- **v1.17 Friction Inventory (FRG-01):** `.planning/research/v1.17-FRICTION-INVENTORY.md`
- **v1.17 North Star:** `.planning/research/v1.17-north-star.md` — stop rules S1–S5.
- **v1.47 Research:** `.planning/research/SUMMARY.md`
- **v1.51 Admin UI Depth Design:** `.planning/research/v1.51-admin-ui-depth-design.md` (prior design source carried forward for v1.53/v1.54)
- **v1.52 Brand System Design:** `.planning/research/v1.52-brand-system-design.md`
- **v1.54 Research (archived source):** `.planning/research/SUMMARY.md` (page-level streamlining + Storybook synthesis of FEATURES.md, ARCHITECTURE.md, PITFALLS.md, v1.54-storybook-and-forward-only-qa.md)

## Session Continuity

Last session: 2026-12-10T17:20:00.000Z
Stopped at: v1.74 hosted exact-SHA evidence recorded for 226d936d2; HOLD pending the GATE-01 coverage disposition
Resume file: None

229-20 outcome (commits 024eaeca, ddd9a137, c6677152):

- Strict verification PASSES at all three points: capture commit A, after committing the canonical pair (B), and after committing the summary (C). The A-to-B-to-C ancestry property holds on the real repository, not just in fixtures.
- The recovery capsule is byte, type, owner and digest immutable across the run. Exactly one addition: phase229-final-capture-attestation-round3.json, mode 0600, uid 501, schema v2.
- The published inventory is live_remote (remote facts obtained under terminal proof), captured at 024eaeca. Committed recovery digests still match their anchors.
- All seven gates green; phase229_gap_closure is now 21/21.

Two blockers surfaced ONLY against the real capsule; both are fixed and covered:

1. assertStrictRecovery required the frozen manifest refs to EQUAL the freshly captured refs. A real capsule is minted once and then immutable, so at capture time the manifest had frozen the active ref 127 commits in the past -- meaning no real capsule could ever verify, contradicting 229-20's own must-have. Replaced with assertCapturedRefContinuity: exact for every frozen ref except the active one, which must instead prove the frozen object is still reachable from the captured commit. NOTE the class of blindness here: the generated fixtures mint the capsule and capture the inventory at the SAME commit, so no fixture-only test could see this. The new regression advances the active ref past the freeze first, and its negative uses a same-tree root commit so only the ancestry check can reject it.
2. The recovery bundle was mode 0644 against a verifier requiring 0600 or stricter -- the capsule predated its own access-control rule. Tightened to 0600 with maintainer approval; bytes, digest, type and owner unchanged. Recorded as a deliberate exception to the mode-immutability criterion.

Still open for a maintainer decision:

- The canonical inventory faithfully records two pre-existing refs whose names embed a downstream adopter's product name. They exist locally AND on the public origin, predate this plan, and the same names are already in the previously committed inventory, so the recapture added no new exposure. Renaming them is remote mutation (outside D-10) and would invalidate the frozen manifest.
- Branch fix/release-boot-env-resolver now carries the adopter boot fix as four commits off main (env resolver, auth boot path, format, docs), cherry-picked out of the 453-commit milestone branch and verified there: env 5/5, auth 6/6, mix format clean. Not pushed. The GSD quick-task planning doc was deliberately left behind on the milestone branch.

RESOLVED 2026-09-15 (was "229-VERIFICATION.md is STALE"): re-verified via /gsd-verify-work 229.
The report now reads `status: passed`, `behavior_unverified: 0`, 7/7 must-haves, with a #4155
covered-input fingerprint over all 52 inputs. 229-UAT.md was generated from SUMMARY coverage:
58 tests, 58 automated, 0 human. 229-SECURITY.md's three remaining open threats (T-229-12,
T-229-14, T-229-G14-03) were one stale register entry — the audit doc commit is an ancestor of
the renderer fix — and were re-verified closed adversarially (61/61, threats_open: 0).

Resume file: None

### Phase 229 evidence: two ordering constraints learned the hard way

The published inventory asserts COMPLETE ref truth and pins planning-authority
digests. Two consequences, both hit and both verified after 229-20 sealed:

1. Creating ANY new ref (branch or tag) makes strict verification fail with
   `extra=[<ref>]`. A standalone branch created after capture broke it
   immediately; deleting the branch restored it. Do not create refs while this
   inventory is the active evidence -- recapture afterwards instead. Note a
   recapture CANNOT rescue this either: the new ref is absent from the frozen
   manifest, so the manifest comparison would fail with extra=[<ref>] too.

2. `.planning/STATE.md` is a pinned planning authority (planning.state is its
   sha256; MILESTONES.md and WINDOWS.md likewise). Editing it after capture
   fails with `planning.state differs from independent .planning/STATE.md
   authority`. Verified directly: restoring STATE.md to its c6677152 content
   makes strict verification PASS again. Only `.planning/milestone.lock` and
   `.planning/state.json` are permitted to move.

So strict re-verification of a published inventory is a point-in-time check,
valid until the next planning-doc update -- which is every GSD step, including
the `/gsd-verify-work 229` that should run next. That is inherent to pinning
planning digests, not a defect. The evidence's durable guarantee is that it
verified at publication (capture commit A, canonical commit B, summary commit C)
and stays bound by the round-3 attestation. Any future recapture must be the
LAST action after planning docs settle.

### Adopter boot fix: PR #44 closed unmerged (corrected 2026-09-15, Plan 230-07)

**Correction (D-10):** the prior text below described PR #44's four commits as
"cherry-picked from the milestone branch" -- that described *intent*, not the
pushed branch. Measured truth, re-verified live immediately before Plan
230-07 Task 2 acted: `git merge-base --is-ancestor main 3f8338cd` -> YES and
`main...3f8338cd` -> `0 4`. **The PR's pushed head was local `main` plus 4
commits** -- so merging it would have permanently published all 80 of the
abandoned, excluded Phase-226 commits onto `main` (see `230-DISPOSITIONS.json`
for the full excluded-commit ledger). It was never a clean 4-commit branch off
`main`.

The four useful commits (`2de4389b`, `9eae363a`, `173607d9`, `5653216c`:
canonical `Accrue.Env` seam, the six auth call sites, format, and release
docs) are already on `integration/v1.62-candidate` as exact patch-id matches,
re-verified live at close time -- nothing was lost by closing. `mix format
--check-formatted` was clean on the branch; zero adopter PII in the diff or
PR body (it says "a downstream host app").

The fifth commit (afddc87c, the GSD quick-task planning doc) conflicts on
`.planning/` and is deliberately left on the milestone branch (and is carried
unchanged on the candidate, recorded `carried-on-candidate` in the ledger).

**Outcome:** PR #44 is now **closed, unmerged** (state `closed`, `mergedAt`
null). Per the Plan 230-07 checkpoint resolution, the maintainer authorized
closing **without posting any PR comment** -- a deliberate deviation from the
D-10 default (which called for a public superseding-SHA comment) -- to avoid
any possibility of leaking identifiers in public GitHub content. Zero
comments exist on the PR (verified). The superseding-SHA evidence instead
lives only in the committed `230-DISPOSITIONS.json`/`.md` ledger, never in a
public PR comment. `origin/main` was re-measured unchanged at `d30fc25d`
both before and after the close. The remote branch `fix/release-boot-env-resolver`
still exists (its removal is Phase 232's HYG-01, not this plan's).

KNOWN AND ACCEPTED: this branch plus its remote-tracking ref are two refs that
did not exist at Phase 229's capture, so strict verification of the published
229 inventory still reports `extra=[...]` for both. Maintainer-authorized
fail-forward, carried over unchanged by this correction. It was already a
point-in-time check (see constraint 2 above) and the next recapture must
happen after these settle.

### Phase 230 outcome: reviewable integration candidate built, PR #44 closed

`integration/v1.62-candidate` (single `--no-ff` merge commit
`4d45002cafb3846810b84ff1afd84e7418476c50`, live tip
`bab50d92be2695b12d5853e7d578e600376e73d0` after two declared post-merge
commits) reconciles remote `main` (`d30fc25d`) with the full v1.61 lineage and
the four post-archive closure commits, without rewriting published history or
moving the `v1.61` tag. Recomputed scope: 337 files changed (223
`.planning/`-only, 114 source), 527 commits (265 `.planning/`-only). The
excluded-commit ledger records exactly 80 abandoned local-`main` commits (27
`excluded-rejected`, 53 `excluded-superseded`), each with a tree- and
requirement-level supersession proof, plus one `carried-on-candidate` row
(`afddc87c`) and one `published_elsewhere` row (`5da8e6b8`). The
declared-additions ref-exceptions ledger (`230-REF-EXCEPTIONS.json`) carries
`row_count: 8`. PR #44 is closed unmerged per the section above.

**D-34 handoff to Phase 232:** the canonical worktree inventory's `dirty`
boolean is currently pinned `true`. Phase 232 fully cleaning the tree will
flip that boolean `true` -> `false`, which **will fail strict re-verification**
of any capsule/inventory minted against the current `dirty: true` state. This
is an expected, known transition, not a defect -- Phase 232 must recapture
after the tree goes clean, not before.

### Adopter-named refs: closed (2026-09-18)

`fix/adopter-app-1.5.1` named one of the maintainer's own downstream apps, not a
third-party client. The branch is deleted from origin; the only residue is the
head-ref name recorded on merged PR #41 (immutable GitHub metadata) and
planning-doc text. Nothing reached `accrue/lib`, `accrue_admin`, the guides, or
any published package. Closed -- no decision pending, no remediation warranted.

## Operator Next Steps



- Start the next milestone with $gsd-new-milestone
