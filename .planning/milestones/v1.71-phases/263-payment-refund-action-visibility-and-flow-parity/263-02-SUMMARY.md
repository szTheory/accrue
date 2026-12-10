---
phase: 263-payment-refund-action-visibility-and-flow-parity
plan: "02"
subsystem: payments
tags: [phoenix-liveview, storybook, refunds, admin-catalog]

# Dependency graph
requires: []
provides:
  - A source-rejected unsupported processor Payment scenario with a visible cause and no refund entry.
  - Distinct pending, confirmed, declined, and unconfirmed refund guidance across Payment specimens.
  - Named Payment and Billing Records selectors backed by aligned runtime catalog states.
  - A catalog contract that separates static preview navigation from mounted LiveView actions.
affects: [263-03, payment-storybook, billing-records-catalog]

# Actuals (#2632)
actuals:
  tokens: 5344
  tasks: 2
  commits: 2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - The refund action gate and its unsupported-processor explanation share the same supported-processor predicate.
    - Static preview anchors are cataloged separately from mounted LiveView event controls.

key-files:
  created: []
  modified:
    - accrue_admin/lib/accrue_admin/live/charge_live.ex
    - accrue_admin/lib/accrue_admin/copy.ex
    - accrue_admin/storybook/_support/payment_page_scenarios.ex
    - accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex
    - accrue_admin/lib/accrue_admin/dev/admin_catalog/billing_records.ex
    - storybook/pages/payment.story.exs
    - storybook/pages/billing_records.story.exs
    - accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs
    - accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs

key-decisions:
  - "Keep the stable result_failed scenario key while naming its visible state Refund declined; mounted failed responses remain Not confirmed."
  - "Record the static Refund charge anchor as preview navigation while supported_controls continues to identify mounted event handlers."
  - "Place the unsupported-processor reason in the Refunds section and reuse the exact predicate that hides the action."

patterns-established:
  - "Availability copy: explain a source-rejected processor beside refund history without introducing a second action gate."
  - "Catalog controls: static story links and executable mounted handlers have separate metadata and evidence."

requirements-completed: [UIQ-09, UIQ-10]
coverage:
  - id: D1
    description: "The unsupported processor specimen renders the ordinary Payment composition with its exact unavailable reason and no refund preview action."
    requirement: UIQ-09
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs#unsupported processor payment specimen explains why refund is unavailable"
        status: pass
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs#payment refund selectors render unavailable and distinct outcome states"
        status: pass
    human_judgment: false
  - id: D2
    description: "Payment specimens keep balance eligibility and confirmed, pending, declined, and unconfirmed next steps distinct."
    requirement: UIQ-10
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs#payment page story uses the production payment composition with bounded static facts"
        status: pass
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs#static payment outcomes follow fees, precede history and link to payment activity"
        status: pass
    human_judgment: false
  - id: D3
    description: "Payment and Billing Records selectors reach the unsupported, pending, declined, and unconfirmed pages using accurate visible labels."
    requirement: UIQ-09
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs#payment refund selectors render unavailable and distinct outcome states"
        status: pass
      - kind: integration
        ref: "cd accrue_admin && mix test test/accrue_admin/dev/billing_records_storybook_live_test.exs"
        status: pass
    human_judgment: false
  - id: D4
    description: "The runtime catalog distinguishes the static review link from mounted refund events and records the source-rejected processor state."
    requirement: UIQ-10
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs#payment investigation catalog preserves refund states, legacy routes and return context"
        status: pass
    human_judgment: false

# Metrics
duration: 17min
completed: 2026-11-22
status: complete
---

# Phase 263 Plan 02: Refund availability and outcome states summary

**Payment stories now explain unavailable refunds and distinguish confirmed, pending, declined, and unconfirmed outcomes across both selectors.**

## Performance

- **Duration:** About 17 minutes in the resumed execution context.
- **Started:** 2026-11-22 around 20:29 America/New_York.
- **Completed:** 2026-11-22 around 20:46 America/New_York.
- **Tasks:** 2.
- **Files modified:** 9.

## Accomplishments

- Added a full Payment specimen using the same unsupported processor and provider ID as the mounted rejection fixture. It shows the exact reason refunds are unavailable, while missing provider metadata and Braintree settling retain the existing eligible entry.
- Expanded shared decline guidance to include amount/reason review and contacting the processor before another attempt. Pending still does not claim settlement, and unconfirmed still directs activity review and prohibits automatic retry.
- Added the unsupported scenario and accurate “Refund declined” labels to the Payment and Billing Records selectors. The runtime catalog records visible preview navigation separately from mounted event handlers.
- Added route assertions for all four result branches, source eligibility, event-free static rendering, the cause-specific unavailable copy, and the generic exhausted-balance case caused by a pending refund.

## Task Commits

1. **Task 1: Render source-true unavailable entry and outcome explanations through the shared Payment renderer** — `93f5109ea` (`feat(263-02): explain unavailable refund states`)
2. **Task 2: Expose the unavailable branch and distinct outcomes in the real page selectors and catalog** — `024831a6d` (`feat(263-02): expose refund states in selectors`)

**Plan metadata:** recorded in the completion commit.

## Files Created/Modified

- `accrue_admin/lib/accrue_admin/live/charge_live.ex` — renders the unsupported-processor reason beside refunds and reuses the eligibility predicate.
- `accrue_admin/lib/accrue_admin/copy.ex` — adds the precise processor-unavailable message and complete decline next steps.
- `accrue_admin/storybook/_support/payment_page_scenarios.ex` — adds the source-true unsupported processor fixture.
- `accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex` — exposes the scenario to the Billing Records catalog adapter.
- `accrue_admin/lib/accrue_admin/dev/admin_catalog/billing_records.ex` — publishes the unsupported state and separates static preview controls from mounted handlers.
- `storybook/pages/payment.story.exs` and `storybook/pages/billing_records.story.exs` — expose the named state and accurate decline labels.
- `accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs` — verifies eligibility, cause-specific copy, outcome next steps, and catalog controls.
- `accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs` — verifies both selectors render their named states without product events.

## Decisions Made

- Kept `result_failed` as the stable state key but labeled its definitive processor decline “Refund declined.” Unexpected mounted `failed` remains an unconfirmed outcome.
- Kept the static preview anchor outside `supported_controls`, which continues to represent mounted LiveView events.
- Placed unsupported-processor copy within refund history so it explains the missing action without asserting a balance problem.

## Deviations from Plan

None. The existing source eligibility gate and mounted action ownership remain unchanged.

## Issues Encountered

The first full static coverage run completed 66 tests with one failure caused by surrounding whitespace in the rendered generic exhausted-balance message. The assertion now trims rendered text; the affected production-composition test passed on focused rerun. The other 65 tests had passed in the original run, so the full suite was not repeated. This followed the repository’s focused-retest rule and avoided another 67-second run without new coverage. No CI or Docker path was part of this plan.

## User Setup Required

None.

## Next Phase Readiness

Plan 03 can now link to the named unsupported, pending, declined, and unconfirmed destinations. The full composed-flow browser assertions and matched after captures remain for that plan.

---
*Phase: 263-payment-refund-action-visibility-and-flow-parity*
*Completed: 2026-11-22*
