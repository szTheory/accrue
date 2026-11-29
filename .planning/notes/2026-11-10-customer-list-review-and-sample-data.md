# Customer-list review, empty-state voice, and sample-data direction

The owner's screenshot feedback maps to `screen.customer.collection` (default and filtered-empty states), its shared DataTable, the Customer Billing Area/Flow, and the catalog's shared empty-state copy. The inventory in ROADMAP remains the prerequisite; this is one bounded follow-up, not a new broad layout phase.

Priorities for this pass:

1. Hide Owner type when only one or no type is available in the current scope. Keep mixed-type views useful and any active URL filter visible and removable. Derive available choices from the scope, not the current search, so typing does not make controls jump.
2. Put the customer count and Reset filters in one row directly above the table. Remove the extra reset row and repeated loaded/end summaries. Preserve load-more, loading, retry, and accessible count updates.
3. Apply the brandbook's plain Admin voice to shared no-results messages. A heading names what is absent; the body supplies a next step without repeating the resource or using implementation language. Keep first-use, filtered-empty, quiet queues, failures, and missing permissions distinct.
4. Use coherent fictional businesses and contacts for ordinary catalog scenarios, with plausible processor-style identifiers. Retain deterministic local fixture identities, scope/role boundaries, declared states, provider limitations, and any needed context in the Storybook workbench. Named edge cases use realistic long names, duplicated business labels, and plausible boundary amounts. Hostile test strings belong in automated checks. Existing Cadence research-team situations already provide a useful industry model; preserve their shared scenario contract.

The brandbook describes the voice as “A careful bookkeeper explaining what happened, in order, with receipts.” Admin copy sits at the plain end of its tone dial. `brandbook-v2/BRAND.md`, sections “Voice: the tone dial” and “Writing for support staff, customers and translators,” is the authority.

Normal sample stories should read like billing for a dental practice, a SaaS team, or a marketplace business—not a description of the test harness. Keep private UUIDs and fixture routing keys stable where they bind evidence; human-facing names, contacts, invoice references, and processor references should represent the scenario's business. All examples remain invented and local; plausible values are not live-provider evidence or adopter validation.

The [v1.70 closeout feedback](2026-11-21-admin-storybook-realistic-billing-scenarios.md) traces how stress records still reached the default Payments journey and records the follow-up check for the full rendered task.

## Delivered changes

- The customer list omits Owner type when the current scope offers no meaningful choice. Mixed types remain filterable, and active URL predicates remain visible and removable, including a type absent from current records.
- The count and Reset filters share one results row, with the reset action right-aligned. The extra form reset row and customer loaded/end summaries are removed. The count is an accessible status, and the DataTable opt-out retains load-more, loading and retry behavior when needed. Other DataTable users keep their existing summary default.
- The customer no-results state reads “No customers found.” and “Try a different search or reset the filters.” Shared filtered-empty messages for subscriptions, invoices, payments, connected accounts, events, webhook deliveries, coupons, promotion codes and recovery use shorter next-step copy. First-use, queue, failure and permission states remain distinct.
- Ordinary catalog records now use Riverside Dental and its billing contact, Harbor Market and Willow Home Services for connected-account examples, Cedar Practice Software for commercial scope, and Juniper Labs for recovery. Normal customer/subscription/invoice/payment/webhook/activity references use plausible stable processor-style values. The no-match contact search is `jamie@riverside-dental.example`. Named long-content, hostile, duplicate-label and boundary states retain their purpose. Private fixture UUIDs and routing keys remain stable; the shared Cadence research-team scenario contract is preserved.
- Added a portable [Threadline refresh handoff](2026-11-10-threadline-ui-refresh-handoff.md), [structured phase learnings](../phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-LEARNINGS.md), and conditional pointers in `AGENTS.md`, as the owner requested. The owner selected checked-in OpenGSD knowledge; MemPalace is not configured and no external memory capture is claimed.

## Verification

- The complete Admin package suite passed: **890 tests, 0 failures**, in 139.9 seconds. Its log is `/private/tmp/accrue-customer-polish-full-admin-final.log` (temporary, local).
- After that run, the final fixture-only no-match search replacement was verified across the full Storybook coverage module: **35 tests, 0 failures**, in 69.9 seconds. The authorized catalog export was refreshed; its ordinary no-export comparison then passed separately (1 test, 0 failures, 23.7 seconds).
- Asset build passed with the existing temporary npm cache. CSS recomposition passed after the final CSS build. The artifact verifier's negative self-tests passed; this is verifier validation, not a new full browser-matrix result.
- Focused behaviors cover scoped payment-method counts, hidden single-type filters, visible/removable active URL predicates, one reset action, accessible counts, and load-more without a repeated footer summary. The full suite also covers the accumulated shell, timeline, asset, route, copy and story changes.
- The before/after default screenshots in chat use the same wide Chrome view, route, scenario, Storybook light shell, System/dark Admin preview and zoom. The after view removes the redundant owner control, places count and reset together, moves the table closer, and displays the ordinary business fixture. The filtered-empty page was also inspected in the browser for the shorter message and single reset action.

## Test-harness findings resolved for this checkpoint

The first full-suite run began with permanent E2E preview seeds in the disposable test database. This caused a duplicate `ANNUAL15` code in unrelated coupon fixtures and duplicate connected-account row IDs in full LiveView tests. With the preview stopped, the existing reset boundary cleared only `accrue_admin_test`, verified by `current_database()`, before the passing full rerun. Three stale expectations were updated for the new lockup asset inventory, labeled timeline facts, and shortened page-state copy. These were not provider failures.

Per-run Playwright outputs remain available locally and are now ignored by Git like the other disposable browser outputs. The reviewed source, planning artifacts, brandbook and reusable knowledge are included in the requested local checkpoint.

## Remaining evidence limits

The catalog export now contains 83 entries, 341 source rows, 744 rendered sections, 185 rendered actions and 863 flow edges. Run36 and its six-dimension audit remain historical receipts for their producing source revision. Refreshing the catalog does not remeasure the old browser matrix, remove its 1,524 recorded finding rows, or prove comprehension. Affected audit/browser records need reconciliation before phase sign-off; the existing operator-comprehension check and visual/keyboard issue remain open. Phase 257 Plan 08 and Phase 258 remain stopped. This follow-up is a verified implementation checkpoint, not phase acceptance, an exhaustive migration of every historical fixture, or a new live-provider claim.
