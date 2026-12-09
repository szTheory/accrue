---
phase: 259-payment-refund-whole-flow-pilot
plan: "01"
status: complete
requirements-completed: [UIQ-01, UIQ-02, UIQ-03]
completed: "2026-11-21"
one-liner: "Elevated payment and refund facts, preserved filtered return, and surfaced the complete job in Storybook."
key-files:
  modified:
    - accrue_admin/lib/accrue_admin/live/charges_live.ex
    - accrue_admin/lib/accrue_admin/live/charge_live.ex
    - accrue_admin/test/accrue_admin/live/charges_live_test.exs
    - accrue_admin/test/accrue_admin/live/charge_live_test.exs
    - accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs
    - storybook/flows/billing_records.story.exs
---

# Phase 259 Plan 01 — Payment and refund investigation

The Payments collection now passes its supported filters and current owner scope into payment details. Returning restores the original collection query. The payment heading shows billed customer and owner, status, and exact charge amount and currency. Refund actions and outcomes appear ahead of secondary evidence. The review drawer shows exact requested and remaining money before the extended target description. The existing guards and result mapping remain the mounted authority.

Phoenix Storybook renders the canonical job from its production compositions. Reviewers can move among the six steps and open the existing alternate states. The preview identifies sample data and the supported limits of static controls.

## Verification

**Tasks:** 3

- An existing mounted collection test reproduced the lost filters before the fix and passed afterward. The final focused Mix run passed all 58 payment collection, payment detail, and Billing Records Storybook tests. Those tests cover exact target and minor units, step-up, dismissal, scope denial, revalidation, and local Fake results for confirmed, pending, declined and unconfirmed outcomes.
- At 1280×900 Light, the mounted refund action moved from 1,905px to 401px below the viewport top. Chromium restored the filtered list after canceling review, reached the Storybook refund step and pending variant, and verified narrow Dark reflow and the settled panel through Light, Dark and System reloads.
- The independent [source review](259-REVIEW.md) and [UI review](259-UI-REVIEW.md) found no blocking issues. The UI review retains mounted-result and narrow drawer image limits. The [evidence index](259-EVIDENCE.md) documents the claim boundaries.
- The catalog seed clears the disposable database. Seed it before the separate mounted payment fixture when both are needed. The first mounted baseline was recaptured with the original HEAD LiveView modules and the same surviving fixture as the updated renderer.

## Follow-up

Phase 260 has a current headless reproduction of the same return-context loss from an Invoice detail and from the customer links in both Invoices and Payments. The surrounding historical findings remain source-linked in the Phase 257.2 ledger.
