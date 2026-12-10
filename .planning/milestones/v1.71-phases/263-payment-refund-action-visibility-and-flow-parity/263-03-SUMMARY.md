---
phase: 263-payment-refund-action-visibility-and-flow-parity
plan: "03"
subsystem: payments
tags: [phoenix-liveview, storybook, refunds, playwright, evidence]

# Dependency graph
requires:
  - phase: 263-01
    provides: Static refund entry and ordinary payment flow stages
  - phase: 263-02
    provides: Named unavailable and refund-outcome states
provides:
  - Browser-verified links through the composed Payment refund job and its named alternatives
  - Source-to-visible-action inventory for the selected refund flow
  - A dispatching story state without a second refund entry action
  - Immutable image index and completed validation record
affects: [phase-264, phase-265, payment-storybook, billing-records-catalog]

# Actuals (#2632)
actuals:
  tokens: 28522
  tasks: 2
  commits: 5

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Static payment previews use real plain anchors and never dispatch provider behavior.
    - In-flight money-action examples hide duplicate entry affordances while retaining the request status.

key-files:
  created:
    - .planning/phases/263-payment-refund-action-visibility-and-flow-parity/263-EVIDENCE.md
    - .planning/phases/263-payment-refund-action-visibility-and-flow-parity/evidence/index.json
    - .planning/phases/263-payment-refund-action-visibility-and-flow-parity/263-03-SUMMARY.md
  modified:
    - accrue_admin/lib/accrue_admin/live/charge_live.ex
    - accrue_admin/e2e/admin-billing-detail-phase25713.spec.js
    - .planning/milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-CATALOG.json
    - .planning/phases/263-payment-refund-action-visibility-and-flow-parity/263-VALIDATION.md

key-decisions:
  - "Keep the in-flight dispatching state free of a second Refund charge entry, even in the static story preview."
  - "Use the existing disposable Phase 252 test-lab identity for Storybook coverage fixture resets; a direct mix test invocation is not valid for that owner."
  - "Retain rejected/clipped screenshots with explicit limits instead of overwriting or promoting them as evidence."

patterns-established:
  - "Verify every disclosed alternative by clicking its actual static link and checking the rendered source state."
  - "Keep static route evidence separate from mounted Fake-backed authorization and provider-call safety evidence."

requirements-completed: [UIQ-09, UIQ-10]
coverage:
  - id: D1
    description: "The composed payment flow reaches its eligible Refund charge entry, named review and result, scoped return, and all selected outcome/eligibility branches."
    requirement: UIQ-09
    verification:
      - kind: e2e
        ref: "accrue_admin/e2e/admin-billing-detail-phase25713.spec.js#@phase263-refund follows the static entry to its named review and result"
        status: pass
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Unsupported, missing-evidence, Braintree-settling, zero-balance, pending, declined, uncertain, and dispatching states show source-backed action availability and decision copy."
    requirement: UIQ-09
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs"
        status: pass
      - kind: e2e
        ref: "accrue_admin/e2e/admin-billing-detail-phase25713.spec.js#@phase263-refund"
        status: pass
    human_judgment: false
  - id: D3
    description: "Mounted authorization, fresh target/balance checks, step-up, result classification, and Fake provider-call safety remain with ChargeLive."
    requirement: UIQ-10
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/live/charge_live_test.exs"
        status: pass
    human_judgment: false
  - id: D4
    description: "Selected catalog rows and image records reconcile with their source, route, scenario, viewport, theme, zoom, and byte hashes."
    requirement: UIQ-10
    verification:
      - kind: other
        ref: "263-VALIDATION.md#Final execution record"
        status: pass
    human_judgment: false

# Metrics
duration: "~69m resumed execution; earlier Plan 03 work was already in progress"
completed: 2026-11-22
status: complete
---

# Phase 263 Plan 03: Payment flow evidence and action audit

**The Payment refund flow now shows every selected branch accurately, with no duplicate refund entry while a request is submitting.**

## Performance

- **Duration:** About 69 minutes in the resumed execution context; exact start time was not retained.
- **Started:** Around 20:46 America/New_York on 2026-11-22, after Plan 02; exact start time was not retained.
- **Completed:** 2026-11-22.
- **Tasks:** 2.
- **Source/planning files:** 8 text artifacts, including this summary; 10 new evidence images were indexed.

## Accomplishments

- Extended the composed Billing Records Payment flow with actual links to pending, declined, unconfirmed, unsupported-processor, missing-evidence, zero-balance, and one-cent dispatch examples.
- Followed the actual anchors in a focused browser check. It verifies the ordinary entry → refund review → named result → scoped return path, every in-flow alternative, static event absence, narrow content, settled Accrue theme, and focusable action sizing.
- Fixed a real in-flight presentation defect: the `dispatching` specimen showed `Refund charge` while a refund was already submitting. The static preview now hides that second entry; the matched screenshots are in the evidence index.
- Updated the canonical Payment screen state dimensions and static preview control, and reconciled the runtime flow contract with its actual five stages.
- Wrote the source-to-visible-action audit, recorded duplicate-ID warnings for Phase 265, and indexed all 16 images with hashes and capture identity. Rejected captures remain identified as rejected.
- Confirmed the existing mounted ChargeLive owner covers authorization, fresh-step-up, revalidation, outcome handling, and Fake provider-call safety.

## Task Commits

1. **Task 1: Follow real static links and inspect the rendered job** — `60b16f855`, `18901b567`, `a0e64c4a7`, `27d713b8c`.
2. **Task 2: Reconcile catalog, whole-job evidence, and validation** — documentation commit included with this summary.

Earlier Plan 03 commits added branch checks and scrolled viewport captures; `27d713b8c` fixes the in-flight duplicate entry discovered by the final adversarial state pass.

## Files Created/Modified

- `storybook/flows/billing_records.story.exs` — links to the named source-backed alternatives.
- `accrue_admin/e2e/admin-billing-detail-phase25713.spec.js` — follows actual flow links, asserts action visibility by state, and captures immutable evidence.
- `accrue_admin/lib/accrue_admin/live/charge_live.ex` — hides the static Refund charge entry while the dispatching example is in flight.
- `256.1-CATALOG.json` — records the unsupported state, runtime screen dimensions, static preview link, and actual five-step flow contract.
- `263-EVIDENCE.md`, `263-VALIDATION.md`, `.planning/phases/263-payment-refund-action-visibility-and-flow-parity/evidence/index.json` — source audit, test evidence, and image provenance.
- `.planning/phases/263-payment-refund-action-visibility-and-flow-parity/evidence/` — ordinary, unsupported, dispatching, and scrolled flow captures; rejected crops remain marked.

## Decisions Made

- A static story link navigates only to another static specimen. Mounted confirmation, step-up, and dispatch remain server-owned.
- An in-flight refund has no second static refund entry. The action assertion is in the browser regression, with the captured before/after pair documenting the visible change.
- The full Storybook coverage owner must run with the Phase 252 disposable database identity. Direct invocation is refused before fixture reset and does not count as test evidence.

## Deviations from Plan

### Auto-fixed issues

**1. The dispatching state displayed a duplicate refund entry.**

- **Found during:** Plan 03 Task 1's click-through of all state alternatives.
- **Issue:** The one-cent request visibly said “Submitting” while the Payment header still exposed “Refund charge.”
- **Fix:** Suppressed the static entry anchor when `refund_dispatching?` is true and added a state-specific browser assertion.
- **Verification:** The final `@phase263-refund` browser run passed all alternatives and captured the matched before/after frames.
- **Committed in:** `27d713b8c`.

**2. The direct final ExUnit command lacked the owner fixture identity.**

- **Issue:** `Phase252FixtureResetGuard` invalidated 54 Storybook coverage cases before fixture reset because the direct invocation did not provide database/role/address identity.
- **Fix:** Reran the same three owner files in a fresh `phase252_lab.mjs exec --lane admin-test` partition.
- **Verification:** 113 tests, 0 failures, 42.56 seconds wall; the wrapper removed its database and port afterward.

**3. One whole-page capture was a clipped/nested-scroll crop.**

- **Fix:** Kept the capture immutable but marked it rejected, then recorded the same-route 1280×900 viewport with all decision content visible.

---

**Total deviations:** 3 auto-fixed (1 UI correctness issue, 1 test identity adjustment, 1 evidence correction).
**Impact on plan:** The fixes kept source behavior, verification identity, and screenshot claims accurate; scope stayed within the selected refund flow.

## Issues Encountered

- The composed Storybook LiveView test emits duplicate DOM-ID warnings because the flow embeds multiple AppShell instances and repeats the payment collection at entry and return. The impact and reopening criteria are recorded in `263-EVIDENCE.md`; Phase 265 owns the shared shell/collection review.
- The dispatching overview element crop omitted the heading/action band. It remains indexed as rejected; the accepted viewport image and browser assertion support the action-visibility claim.
- No CI job, provider, `act`, or Docker service was used.

## User Setup Required

None.

## Post-execution review update — 2026-11-23

- The first independent UI re-review found the field labels and payment/refund amounts still outside `263-UI-SPEC.md`. A red-first browser assertion reproduced the 14px label; the fix aligned labels to 11px/600 and Payment, refund-history, review, and outcome amounts to 14px/400 IBM Plex Mono with tabular numerals.
- The scoped browser case passed after the CSS-only change (10.5 seconds test / 14.7 seconds total). The three-owner ExUnit suite had already passed 113 tests with 0 failures; it was not repeated because this follow-up changed no Elixir behavior.
- Six append-only captures were added and re-reviewed. All 34 evidence-index records pass byte-hash, pixel-dimension, and identity checks. The updated independent UI score is 23/24; duplicate IDs in the composed flow remain deferred to Phase 265.
- The owner validated carrying the five descriptor-less prohibitions and two unclassified edge probes forward as unresolved. `263-VERIFICATION.md` records status `passed` after that validation while preserving every plan flag; the decision does not claim those underlying items were resolved.
- Typography source and generated CSS were committed as `2651e007158db857007aa97b7f12d4f6aa0a6e5a`. No CI workflow, provider call, or Docker command ran. A shell-quoting error did open bare `act`'s initial prompt; it exited before a workflow was selected.

## Next Phase Readiness

Phase 263 is complete. Continue autonomously with Phase 264, then Phase 265. Phase 265 retains the owner Storybook review checkpoint before the final unbounded autonomous audit/archive run.

---
*Phase: 263-payment-refund-action-visibility-and-flow-parity*
*Completed: 2026-11-22*
