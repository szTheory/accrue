---
phase: 265-shared-ui-quality-and-owner-feedback-checkpoint
plan: "01"
subsystem: ui
tags: [phoenix-liveview, phoenix-storybook, playwright, billing, accessibility]
requires:
  - phase: 264
    provides: Invoice and Recent activity handoffs with scoped local returns
provides:
  - One responsive invoice detail action with preserved customer, copy-ID, owner scope, and filtered return
  - A balance-only invoice investigation prompt supported by the stored specimen
affects: [265-02, 265-03, 265-04]
actuals:
  tokens: 5151
  tasks: 2
  commits: 4
commits: 4
plan_head_before: f54a7ffcae52996ee14f32e9561c1b21de1fd481
plan_head_after: 950f0c83a2fd685a92de70521bb807db7533236f
tech-stack:
  added: []
  patterns:
    - Keep one accessible invoice identity link as the detail action across table and responsive card layouts.
    - Verify owner and query return context in mounted and browser checks while keeping Storybook actions inert.
key-files:
  created:
    - deferred-items.md
    - evidence/invoice-actions-before-39c184b0e008275f3d21dc0d288a625bf7b7/invoice-entry-390x844.png
    - evidence/invoice-actions-after-801621cd98381c6d762614a8fe8997039bde/invoice-entry-390x844.png
    - evidence/invoice-actions-after-801621cd98381c6d762614a8fe8997039bde/invoice-action-390x844.png
  modified:
    - accrue_admin/lib/accrue_admin/live/invoices_live.ex
    - accrue_admin/test/accrue_admin/live/invoices_live_test.exs
    - accrue_admin/e2e/admin-shared-quality-phase265.spec.js
    - storybook/flows/billing_records.story.exs
    - accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs
key-decisions:
  - "Consolidate the duplicate detail destination at the invoice row/action owner and retain the invoice-number link with an explicit accessible name."
  - "Ask only about the outstanding balance because the fixture has no stored original charge cause."
patterns-established:
  - "Use the retained invoice identity link as the single detail action while preserving separate customer navigation and copy-ID controls."
requirements-completed: [UIQ-12]
coverage:
  - id: D1
    description: The invoice queue exposes one visible, focusable, owner-scoped detail action and returns to the same filtered queue.
    requirement: UIQ-12
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/live/invoices_live_test.exs#filters invoice rows and renders stored identity, status, amount, and detail links"
        status: pass
      - kind: e2e
        ref: "playwright: accrue_admin/e2e/admin-shared-quality-phase265.spec.js#@phase265-invoice (390x844, 1280x900)"
        status: pass
    human_judgment: false
  - id: D2
    description: The ordinary invoice story asks the balance question supported by stored facts and does not claim an original cause.
    requirement: UIQ-12
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs#native invoice Storybook flow mounts the filtered exact invoice and local return"
        status: pass
      - kind: e2e
        ref: "playwright: accrue_admin/e2e/admin-shared-quality-phase265.spec.js#@phase265-invoice exact intro assertion"
        status: pass
    human_judgment: false
duration: 29 min 30 sec
completed: 2026-11-23
status: complete
---

# Phase 265 Plan 01: Shared UI quality and owner feedback checkpoint Summary

**Responsive invoice rows now have one accessible detail action, and the invoice story asks only about the balance the specimen supports.**

## Performance

- **Duration:** 29 min 30 sec, measured from the first immutable before capture to the final task commit.
- **Started:** 2026-11-23T12:54:07Z
- **Completed:** 2026-11-23T13:23:37Z
- **Tasks:** 2
- **Files modified:** 14, including five source/test files, eight immutable screenshots, and one deferred-finding note.
- **Actual token scale:** 20,604 textual diff characters ÷ 4 = 5,151; binary screenshot payloads are inventoried separately.

## Accomplishments

- Removed the duplicate invoice detail destination from the responsive card while preserving the invoice-number link, separate customer destination, copy-ID control, owner scope, and filtered return.
- Replaced the unsupported “why” prompt with `Review the outstanding balance on INV-2026-0042.` The $125.00 due/remaining amount, $0.00 paid amount, missing due date, zero line items, and unknown original cause remain unchanged.
- Added mounted and browser regressions, then saved immutable 390×844 and 1280×900 evidence for the invoice entry and retained action.

## Task Commits

1. **Task 1 RED:** `0f8013cb4` — add failing invoice action regression.
2. **Task 1 GREEN:** `3f2a2b37d` — consolidate invoice detail action.
3. **Task 2 RED:** `58c3eeafc` — assert truthful invoice investigation intro.
4. **Task 2 GREEN:** `950f0c83a` — state balance-only invoice story goal.

The measured plan range is `f54a7ffcae52996ee14f32e9561c1b21de1fd481` through `950f0c83a2fd685a92de70521bb807db7533236f`: four task commits.

## Files Created/Modified

- `accrue_admin/lib/accrue_admin/live/invoices_live.ex` — uses the invoice identity destination as the single detail action.
- `accrue_admin/test/accrue_admin/live/invoices_live_test.exs` — asserts one invoice destination, separate customer navigation, copy-ID, and scoped return.
- `accrue_admin/e2e/admin-shared-quality-phase265.spec.js` — checks exact action naming, visibility, focus, detail, return, and invoice intro in both viewports.
- `storybook/flows/billing_records.story.exs` — uses the balance-only ordinary invoice prompt.
- `accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs` — adds the exact prompt assertion with both Phase 265 and Phase 264 tags.
- `deferred-items.md` — records one pre-existing duplicate global-search controller warning for Plan 265-03 to verify.

## Decisions Made

- The invoice-number link remains the sole invoice detail action and uses the accessible name `View invoice {invoice number}`.
- The story does not imply why the invoice has a balance because the fixture stores no original charge cause.

## Deviations from Plan

- Added `deferred-items.md` under the execution scope rule after the focused composition test emitted a duplicate `global-search-controller` ID warning. No unrelated source changes were made.

## Issues Encountered

- Initial RED selectors matched nested headers and produced invalid test failures. They were narrowed to the flow’s top-level header paragraph; both the browser RED and mounted exact-copy RED then failed on the intended assertion.
- The final focused composition run emitted a `global-search-controller` duplicate-ID warning. It did not fail the selected test and is recorded for verification in Plan 265-03.

## TDD Gate Compliance

- **Task 1:** The Playwright target failed because the 390×844 invoice card showed both the invoice-number and “View invoice” destinations. `gsd-tools check tdd-red-evidence` returned `RED_EVIDENCE_OK`; the GREEN mounted suite passed 19 tests and the focused browser tracer passed at 390×844 and 1280×900.
- **Task 2:** The captured JUnit target failed because the old paragraph asked why the $125.00 balance remained. Expected: `Review the outstanding balance on INV-2026-0042.` Actual: the Riverside Dental “asks why” paragraph. The classifier returned `RED_EVIDENCE_OK`; the mounted exact-copy assertion and browser tracer passed after the copy update.
- Ignored machine evidence is in `.gsd/tdd-evidence/265-01/red.json` and `.gsd/tdd-evidence/265-01/task2-red.json`; the expected/actual findings above are the durable record.

## Capture Evidence

All captures use `/billing/dev/storybook/flows/billing_records?tab=invoice_journey`, the `flow.invoice-investigation::journey / invoice-entry` scenario, light theme, and 100% zoom. The mobile entry pair demonstrates the duplicate action’s removal; desktop pixels are identical because the duplicate appeared only in the responsive card. The focused action capture centers the retained link inside the 390×844 viewport. The entry screenshots scroll to the row and do not serve as evidence for the intro paragraph; exact intro text is verified by the mounted and browser assertions.

| Capture | Viewport | SHA-256 |
| --- | --- | --- |
| [Before entry](evidence/invoice-actions-before-39c184b0e008275f3d21dc0d288a625bf7b7/invoice-entry-1280x900.png) | 1280×900 | `9b8d2c58b6064febf9242fc2809d8bbfd8a64620111d833226dfb63271cf7d11` |
| [Before entry](evidence/invoice-actions-before-39c184b0e008275f3d21dc0d288a625bf7b7/invoice-entry-390x844.png) | 390×844 | `46eef1faf32eec8834f61eaa7dfebc57abc13d81ba5b510b63ae42fcc1651621` |
| [Task 1 after entry](evidence/invoice-actions-after-2f00a428cda2bd9668d9aa39595b0a7a389d/invoice-entry-1280x900.png) | 1280×900 | `9b8d2c58b6064febf9242fc2809d8bbfd8a64620111d833226dfb63271cf7d11` |
| [Task 1 after entry](evidence/invoice-actions-after-2f00a428cda2bd9668d9aa39595b0a7a389d/invoice-entry-390x844.png) | 390×844 | `87cce3f50503104bc21773ed86201e6148bc893eda6936abe52e932f8276a73a` |
| [Task 1 focused action](evidence/invoice-actions-after-9b311901fd82ccbdf60ed7b31cff39fa080e/invoice-action-390x844.png) | 390×844 | `96a4ed09110f65c34d462a39b203246ab0b8c5a14023ed767eb04289e4ed31ad` |
| [Final after entry](evidence/invoice-actions-after-801621cd98381c6d762614a8fe8997039bde/invoice-entry-1280x900.png) | 1280×900 | `9b8d2c58b6064febf9242fc2809d8bbfd8a64620111d833226dfb63271cf7d11` |
| [Final after entry](evidence/invoice-actions-after-801621cd98381c6d762614a8fe8997039bde/invoice-entry-390x844.png) | 390×844 | `87cce3f50503104bc21773ed86201e6148bc893eda6936abe52e932f8276a73a` |
| [Final focused action](evidence/invoice-actions-after-801621cd98381c6d762614a8fe8997039bde/invoice-action-390x844.png) | 390×844 | `96a4ed09110f65c34d462a39b203246ab0b8c5a14023ed767eb04289e4ed31ad` |

## Checks Run

- The Node syntax check passed for `accrue_admin/e2e/admin-shared-quality-phase265.spec.js`.
- Playwright discovery listed exactly one `@phase265-invoice` test — passed.
- `mix format --check-formatted` for the invoice renderer, mounted tests, story, and composition test — passed.
- `git diff --check` — passed.
- The mounted invoice test file `accrue_admin/test/accrue_admin/live/invoices_live_test.exs` passed: 19 tests, 0 failures.
- Focused composition command with `--only phase264_handoff` — 4 tests, 0 failures.
- Focused Phase 265 browser tracer — 1 test passed, covering 390×844 and 1280×900, owner/query return, customer link, copy-ID, balance detail, and exact prompt.
- No CI, Docker, dependency install, provider action, or live external operation was needed.

## Deferred Issues

The duplicate shared search-controller warning and its uncertainty are described in [deferred-items.md](./deferred-items.md). Plan 265-03 should verify the actual Storybook composition and disposition it at the shared owner only if reproduced there.

## User Setup Required

None.

## Next Phase Readiness

Plan 265-01 is complete. Plan 265-02 may proceed; Plan 265-03 should inspect the deferred shared-shell warning during its source-backed review. The promised owner Storybook checkpoint and final milestone audit/archive remain later phase-level gates and were not started here.

---
*Phase: 265-shared-ui-quality-and-owner-feedback-checkpoint*
*Completed: 2026-11-23*
## Self-Check: PASSED

- Summary file exists at the planned path.
- All four task commits are ancestors of the current HEAD.
