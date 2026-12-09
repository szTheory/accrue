---
phase: 265-shared-ui-quality-and-owner-feedback-checkpoint
plan: "04"
subsystem: ui
tags: [phoenix-liveview, phoenix-storybook, billing, invoice-collection, owner-feedback]
requires:
  - phase: 265-03
    provides: Stable seeded Storybook walkthrough, source-bound evidence ledger, and first-pass dispositions.
provides:
  - Owner feedback mapped to the invoice collection job, source, final captures, and affected checks.
  - A realistic invoice queue/search Storybook with useful columns, filters, scoped counts, and inert preview controls.
  - Reconciled UAT, validation, catalog, owner-intake, and evidence records with Phase 263 flags preserved.
affects: [v1.71-final-audit, invoice-investigation, invoice-detail-review, admin-storybook]
actuals:
  tokens: 515172
  tasks: 3
  commits: 1
commits: 1
plan_head_before: 613c52ba66b08ce586813e6ae1063e03010b2303
plan_head_after: 527db6688f9e0317cd1030d814f8dc580b24f740
tech-stack:
  added: []
  patterns:
    - Separate account-wide invoice totals from the current search/filter result count.
    - Show realistic collection-method alternatives and label inert Storybook controls as Preview only.
    - Keep queue identity customer-facing; reserve processor and tax/ownership diagnostics for invoice detail.
key-files:
  created:
    - .planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint/evidence/invoice-owner-feedback-20261125/final-check-results.json
    - .planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint/evidence/invoice-owner-feedback-20261125/final-browser-review.json
    - .planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-04-SUMMARY.md
  modified:
    - accrue_admin/lib/accrue_admin/live/invoices_live.ex
    - accrue_admin/lib/accrue_admin/components/data_table.ex
    - accrue_admin/lib/accrue_admin/queries/invoices.ex
    - accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex
    - accrue_admin/test/accrue_admin/live/invoices_live_test.exs
    - accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs
    - .planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-OWNER-REVIEW.md
    - .planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-EVIDENCE.json
    - .planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-FINDINGS.json
    - .planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-UAT.md
    - .planning/phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-VALIDATION.md
key-decisions:
  - "Keep Invoice, Status, Balance due, Due date, and Collection method in the queue; move processor ID and tax/ownership diagnostics to detail."
  - "Show account totals separately from matching rows, and use unified search plus status and collection-method filters."
  - "Use No due date for automatic collection and a real deadline for Send invoice; show paid-of-total detail only for a partially paid invoice."
  - "Keep Storybook preview controls visible but inert, with a Preview only marker; mounted tests cover live filter behavior."
  - "Treat the owner response as invoice-example preference feedback only; it does not establish operator comprehension or preference on other linked flows."
requirements-completed: [UIQ-12, UIQ-13]
coverage:
  - id: D1
    description: "The owner’s invoice collection observations are linked to the JTBD, source, saved captures, and bounded dispositions."
    requirement: UIQ-13
    verification:
      - kind: manual_procedural
        ref: "265-OWNER-REVIEW.md#owner-feedback-received-and-disposition — owner response dated 2026-11-25"
        status: pass
    human_judgment: true
    rationale: "Only the owner can provide preference feedback; automation cannot establish comprehension. The response covers the invoice collection examples and is not generalized to other linked flows."
  - id: D2
    description: "The seeded invoice collection supports record lookup with clear columns, realistic due-date/collection states, and truthful result counts."
    requirement: UIQ-12
    verification:
      - kind: integration
        ref: "final-check-results.json — Storybook/invoice checks: 31 tests, 0 failures"
        status: pass
      - kind: e2e
        ref: "final-browser-review.json — stable invoice queue, exact search, and Send invoice at 1768×1250, Dark, 100% zoom"
        status: pass
    human_judgment: false
  - id: D3
    description: "Mounted invoice search, status, collection filters, detail, and return behavior remain connected; Storybook controls do not dispatch."
    requirement: UIQ-12
    verification:
      - kind: integration
        ref: "final-check-results.json — mounted invoice list/detail: 54 tests, 0 failures"
        status: pass
      - kind: integration
        ref: "final-check-results.json — focused copy-export test: 1 test, 0 failures; generated JSON matched fixture"
        status: pass
    human_judgment: false
duration: 52h 50m (includes owner checkpoint wait)
completed: 2026-11-25
status: complete
---

# Phase 265 Plan 04: Owner Feedback and Invoice Collection Summary

**The invoice list now centers the investigation job, with realistic seeded collection states, useful filters, clear result counts, and diagnostics kept on detail.**

## Performance

- **Duration:** 52h 50m, including the owner checkpoint interval.
- **Started:** 2026-11-23T21:09:01Z
- **Completed:** 2026-11-26T01:59:26Z (2026-11-25 in the project timezone).
- **Tasks:** 3.
- **Files modified:** 79 in the measured feedback/source/evidence commit; binary captures are inventoried separately.
- **Actual token scale:** 2,060,689 textual diff characters ÷ 4 = 515,172. This includes committed generated assets and source-binding snapshots; binary screenshots are excluded.

## Accomplishments

- Recorded the owner’s six grouped invoice-list observations against Screen `screen.invoice.collection` and Flow `flow.invoice-investigation`, including screenshot context, source owners, adjacent detail usage, and immutable final evidence.
- Reworked the queue around **Invoice, Status, Balance due, Due date, Collection method**. The customer-facing invoice number and customer identify each row; processor ID and tax/ownership facts remain on detail.
- Added realistic states for unpaid Auto-charge without a due date, Send invoice with a Dec 15, 2026 deadline, partial payment, a three-row open queue, and a one-result exact search. Account totals and matching-row counts now have distinct labels.
- Kept unified search for invoice number, customer name/email/ID, plus status and collection-method filters. The separate Customer ID field was removed as a duplicate, while existing customer-ID URL scopes remain supported.
- Replaced the invoice collection’s generic static-sample notice with **Preview only** controls that are visible but inert. Mounted LiveView checks cover the working filters and navigation.
- Updated the owner-feedback intake and catalog, corrected the adjacent Phase 264 evidence revision attribution without changing its screenshots, and kept all seven Phase 263 flags verbatim and unresolved.
- The final cross-phase regression pass caught a stale “Harbor Market” expectation in the expanded invoice queue test. The seeded invoice rows are for Riverside Dental, so the assertion now uses that actual customer; the selected Event, Payment, invoice, and return checks passed on rerun (31 tests, 0 failures).
- The final source review found three invoice-list defects: malformed customer IDs could crash the query, loading newer invoices left account totals stale, and search omitted processor customer IDs. Added focused LiveView regressions and closed all three with a scoped UUID predicate, an opt-in table reload notification for invoice totals, and the missing search predicate.

## Task Commits

1. **Task 1 — Stable seeded owner walkthrough preparation:** `2218e70eb` and `d879f691b` (completed before this continuation; safe handoff and evidence pinning).
2. **Task 2 — Owner review checkpoint:** the owner supplied invoice feedback in chat on 2026-11-25; the response is recorded in Task 3 artifacts.
3. **Task 3 — Bounded feedback implementation and evidence reconciliation:** `527db6688` (`fix`).

The measured continuation ledger starts at `613c52ba66b08ce586813e6ae1063e03010b2303` after the prior checkpoint preparation and final source review. It measures one new plan commit through `527db6688f9e0317cd1030d814f8dc580b24f740`; the separate GSD metadata commit follows this summary.

## Files Created/Modified

- `accrue_admin/lib/accrue_admin/live/invoices_live.ex`, `accrue_admin/lib/accrue_admin/queries/invoices.ex`, and `accrue_admin/lib/accrue_admin/components/data_table.ex` — queue columns, balances, scoped summaries, unified search, useful filters, and non-dispatching preview behavior.
- `accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex`, `storybook/pages/billing_records.story.exs`, and `storybook/flows/billing_records.story.exs` — seeded open queue, exact search, and manual-deadline examples.
- `accrue_admin/test/accrue_admin/live/invoices_live_test.exs` and `accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs` — mounted behavior and realistic/inert Storybook assertions.
- `265-OWNER-REVIEW.md`, `265-FINDINGS.json`, `265-EVIDENCE.json`, `265-VALIDATION.md`, and `265-UAT.md` — actual response, source-bound evidence, and reconciled acceptance claims.
- `../../notes/2026-11-11-admin-ui-owner-feedback.md` — durable invoice feedback intake and the ranked invoice-detail follow-up.

## Checks Run

- Storybook/invoice focused checks: 31 tests, 0 failures.
- Mounted invoice list/detail checks: 54 tests, 0 failures.
- Focused copy-export check: 1 test, 0 failures; generated JSON matched the checked-in fixture byte for byte.
- Read-only stable-browser review passed for the queue, exact-search, and Send invoice deadline routes at Dark, 1768×1250, 100% zoom. The queue displayed 3 rows and count 3; exact search displayed 1 result while account totals remained Open 3 / Paid 1 / Uncollectible 0.
- The pre-review evidence check, Storybook CSS composition, formatter check, JSON parsing, and `git diff --check` passed. That earlier ledger contained 57 captures, 23 checks, 14 reused artifacts, 11 current Phase 264 images, and 17 findings.
- The final invoice LiveView and shared DataTable regression suites passed 64 tests with 0 failures. A fresh standard review of the four changed invoice source/test files is clean; the evidence ledger now verifies 57 captures, 26 checks, 14 reused artifacts, 11 current Phase 264 images, and 17 findings.

## Issues and Evidence Limits

- A combined 72-test invoice list/detail/copy invocation timed out in the copy-export test during nested Mix compilation. The focused copy-export rerun passed. A second combined attempt stalled during test execution and was stopped; no failing assertion remained in the focused checks.
- Owner preference feedback is specific to the invoice collection, exact search, and deadline alternatives. No preference claim is made for the other linked jobs. The evidence does not establish operator comprehension, production authorization, or live-provider outcomes.
- The accepted 136-case historical visual gap remains unassessed. All seven Phase 263 flags remain unresolved exactly as recorded.
- Historical Storybook screenshots remain bound to immutable pre-fix source snapshots. The final fixes change query handling and refresh behavior, with no visual renderer or CSS change.
- No dependencies, CI, Docker resources, provider actions, or production database changes were involved.

## Next Supported Job

After the separate v1.71 audit/archive, review the **invoice detail explanation step** (`screen.invoice.detail` within `flow.invoice-investigation`). This is a follow-up opportunity rather than a claimed defect: the queue now leaves processor identity and tax/ownership details to invoice detail. Reopen that job only if the detail story fails to connect its balance, payment history, deadline, or tax/ownership evidence to the investigation task.

## Deviations from Plan

None. The owner feedback was bounded to the invoice collection and adjacent detail job. The final 265-EVIDENCE record was also corrected to bind the supplemental code review to the final review artifact and source tree after the evidence checker caught a stale review hash.

## Next Phase Readiness

Plan 265-04 is complete. The owner checkpoint and bounded invoice follow-up are recorded; the v1.71 milestone audit/archive has not started. After clearing context, run `$gsd-autonomous` without `--to` for that separate lifecycle step. Do not request the invoice feedback again. The other linked-flow preference states and the seven Phase 263 flags remain explicitly unresolved/unmeasured.

---
*Phase: 265-shared-ui-quality-and-owner-feedback-checkpoint*
*Completed: 2026-11-25*

## Self-Check: PASSED

- The summary, final check receipt, and stable-browser receipt exist at the expected paths.
- Task commit `527db6688` is an ancestor of the current HEAD.
