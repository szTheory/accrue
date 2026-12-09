---
phase: 262-audit-events-record-handoff-and-filtered-return
plan: "01"
subsystem: ui
tags: [phoenix-liveview, scoped-path, audit-events, tdd]
requires: []
provides:
  - Filtered Audit Events return context on authorized Invoice and Payment Subject links
  - Event-detail billing links carry the validated return destination through retry and billing detail
  - Billing Subject leads Event related resources and duplicate Source/Actor webhook destinations are consolidated
affects: [Phase 262 Plan 02, Audit Events, Invoice and Payment detail return handling]
actuals:
  tokens: 9381
  tasks: 2
  commits: 4
plan_head_before: ba8e78db40975364c1429a9747159bcace5c2787
plan_head_after: 7951d6e2ba22f7a85b67af3cc0b844e73c5bfd70
tech-stack:
  added: []
  patterns:
    - Pass only ScopedPath-validated return destinations into related billing links
    - Configure the test-only Repo pool via an environment variable while preserving its default
key-files:
  created:
    - .planning/phases/262-audit-events-record-handoff-and-filtered-return/262-01-red-evidence.json
    - .planning/phases/262-audit-events-record-handoff-and-filtered-return/262-01-task2-red-evidence.json
  modified:
    - accrue_admin/config/test.exs
    - accrue_admin/lib/accrue_admin/live/events_live.ex
    - accrue_admin/lib/accrue_admin/live/event_live.ex
    - accrue_admin/lib/accrue_admin/scoped_path.ex
    - accrue_admin/test/accrue_admin/live/events_live_test.exs
    - accrue_admin/test/accrue_admin/live/event_live_test.exs
    - accrue_admin/test/accrue_admin/scoped_path_test.exs
key-decisions:
  - Reuse the existing return validator and owner reconstruction for both Event entry paths.
  - Compare resolved webhook destinations to remove duplicate links while retaining stored actor facts.
  - Keep UIQ-08 pending for Plan 262-02, which owns the required Storybook job.
patterns-established:
  - Event detail computes related links after return validation and reuses that destination on retry.
  - Invoice and Payment links have explicit task labels and appear before distinct evidence links.
requirements-completed: [UIQ-07]
coverage:
  - id: D1
    description: Collection Invoice and Payment Subject links preserve supported Events filters and current owner scope.
    requirement: UIQ-07
    verification:
      - kind: integration
        ref: accrue_admin/test/accrue_admin/live/events_live_test.exs#test invoice and payment Subject links round-trip through filtered Audit Events
        status: pass
    human_judgment: false
  - id: D2
    description: Event-detail Invoice and Payment links round-trip through billing detail using validated return context.
    requirement: UIQ-07
    verification:
      - kind: integration
        ref: MIX_TEST_PARTITION=262221122 ACCRUE_ADMIN_TEST_POOL_SIZE=1 MIX_ENV=test mix test test/accrue_admin/live/event_live_test.exs test/accrue_admin/live/invoice_live_test.exs test/accrue_admin/live/charge_live_test.exs test/accrue_admin/scoped_path_test.exs
        status: pass
    human_judgment: false
  - id: D3
    description: Related resources prioritize the billing Subject, retain distinct Source webhook evidence once, and omit missing billing records.
    verification:
      - kind: integration
        ref: accrue_admin/test/accrue_admin/live/event_live_test.exs#event invoice Subject is primary, removes duplicate webhook evidence, and preserves filtered return
        status: pass
    human_judgment: false
duration: 59min
completed: 2026-11-22
status: complete
---

# Phase 262 Plan 01: Filtered Audit Events billing returns Summary

**Invoice and Payment Subjects from Audit Events now preserve filtered return context across collection and Event-detail paths under the current owner scope.**

## Performance

- **Duration:** 59 min
- **Started:** 2026-11-22T14:52:13Z
- **Completed:** 2026-11-22T15:51:28Z
- **Tasks:** 2
- **Files modified:** 9

## Accomplishments

- Collection Invoice and Payment Subject actions preserve supported Audit Events criteria through the real billing detail and back. Visible actions are “View invoice” and “View payment”; ID copy labels retain their record kinds.
- Event detail validates its `return` input before building related links, passes only the validated path as `return_to`, and retains it after retry. The Invoice or Payment Subject leads the related list.
- A webhook Actor link is removed when it resolves to the same destination as Source webhook. Stored actor facts and the distinct Source webhook link remain visible. Missing or unauthorized related billing records remain non-linking.
- TestRepo pool size can be set through `ACCRUE_ADMIN_TEST_POOL_SIZE`; its default remains 10. Focused verification used pool size 1 against an isolated partition.

## Task Commits

1. **Task 1 RED:** `f2e3b7020` — failing mounted collection-to-billing return test.
2. **Task 1 GREEN:** `cc180b688` — preserve filtered collection return and action labels.
3. **Task 2 RED:** `fee5438cc` — mounted Event-detail handoff, deduplication, denial, and retry assertions.
4. **Task 2 GREEN:** `7951d6e2b` — carry validated Event return context into authorized billing links.

## Files Created/Modified

- `accrue_admin/lib/accrue_admin/live/events_live.ex` — collection Subject actions carry canonical filters and current owner context.
- `accrue_admin/lib/accrue_admin/live/event_live.ex` — Event-detail related actions reuse validated return context, prioritize billing, and de-duplicate equivalent webhook links.
- `accrue_admin/lib/accrue_admin/scoped_path.ex` — shared Events return copy is “Return to Events”.
- `accrue_admin/test/accrue_admin/live/events_live_test.exs`, `accrue_admin/test/accrue_admin/live/event_live_test.exs`, and `accrue_admin/test/accrue_admin/scoped_path_test.exs` — mounted return, authorization, missing evidence, deduplication, and copy regressions.
- `accrue_admin/config/test.exs` — explicit test Repo pool-size override with the existing default preserved.
- [Task 1 RED evidence](./262-01-red-evidence.json) and [Task 2 RED evidence](./262-01-task2-red-evidence.json) — captured reports and semantic assessments accepted by the GSD RED classifier.

## Verification

- Both TDD RED records returned `RED_EVIDENCE_OK`. Task 2 RED executed 19 EventLive tests: the target retry test failed because its restored invoice link lacked `return_to`; two additional planned assertions exposed duplicate Actor/Source destinations and the missing payment action label. No unrelated tests failed.
- Task 1 focused mounted set passed: 38 tests, 0 failures.
- Task 2 focused EventLive, InvoiceLive, ChargeLive, and ScopedPath set passed: 110 tests, 0 failures.
- Final Plan 01 regression set across EventsLive, EventLive, InvoiceLive, ChargeLive, and ScopedPath passed: 130 tests, 0 failures.
- `mix format --check-formatted` on changed Elixir files and `git diff --check` passed.
- The task-created database `accrue_admin_test262221122` was dropped after verification; a follow-up database listing confirmed it was absent.
- No provider actions were dispatched.

## Decisions Made

- Only the canonical destination returned by `ScopedPath.return_destination/5` is propagated from Event detail. The current owner scope is reconstructed by the existing path builder and billing detail validators.
- The primary billing Subject remains first; a resolved Actor link is omitted only when its href is identical to the Source webhook href.
- UIQ-07 is complete based on mounted collection and Event-detail behavior. UIQ-08 remains pending because its realistic static Storybook job is Plan 262-02’s deliverable.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking issue] Made the test Repo pool size configurable for constrained local PostgreSQL capacity**

- **Found during:** Task 1 focused test setup.
- **Issue:** The shared PostgreSQL role was at a measured 90/100 connection limit, and the default ten-connection test pool prevented reliable focused runs.
- **Fix:** Added `ACCRUE_ADMIN_TEST_POOL_SIZE` for `AccrueAdmin.TestRepo.pool_size`; the default remains 10. Focused checks ran with pool size 1 and isolated `MIX_TEST_PARTITION` databases.
- **Files modified:** `accrue_admin/config/test.exs`.
- **Verification:** All final focused tests passed; the task-created partition was dropped and verified absent.
- **Committed in:** `cc180b688`.

The plan frontmatter includes both phase requirements. UIQ-08 is intentionally not marked complete here because the required Storybook job is assigned to Plan 262-02.

## Issues Encountered

- The first Task 2 GREEN assertions selected billing navigation breadcrumbs instead of the contextual “Return to Events” links. The tests were narrowed to the visible return label, then the same focused suite passed. No production change was needed for this selector correction.
- The first RED command wrapper used Zsh’s read-only `status` variable after the test run. The same focused run was repeated with a Bash-safe exit-code capture; its complete TAP report was classified successfully.

## User Setup Required

None.

## Next Phase Readiness

Plan 262-02 can now build the static Phoenix Storybook job on top of the mounted and authorization behavior proven here. UIQ-08 remains open until that specimen and its visible action path are verified.

---
*Phase: 262-audit-events-record-handoff-and-filtered-return*
*Completed: 2026-11-22*

## Self-Check: PASSED

- Summary and both RED evidence files exist.
- All four task commits are ancestors of the recorded plan head after execution.
- The plan commit ledger reports four task commits from the recorded starting head.
