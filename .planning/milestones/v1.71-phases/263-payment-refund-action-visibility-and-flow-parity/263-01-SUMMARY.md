---
phase: 263-payment-refund-action-visibility-and-flow-parity
plan: "01"
subsystem: payments
tags: [phoenix-liveview, storybook, refunds, playwright]

# Dependency graph
requires: []
provides:
  - An eligibility-gated static Refund charge entry and named review/result links for the standalone Payment story.
  - Flow-local refund entry and result navigation through the existing Billing Records composition.
affects: [263-02, 263-03, payment-storybook]

# Actuals (#2632)
actuals:
  tokens: 9520
  tasks: 2
  commits: 2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Static money-action previews use ordinary named-route anchors; mounted handlers retain ownership of refund dispatch.
    - Composed Payment stages use local fragments while standalone Payment stories use the catalog story-link helper.

key-files:
  created:
    - .planning/phases/263-payment-refund-action-visibility-and-flow-parity/evidence/payment-journey-before.png
  modified:
    - accrue_admin/lib/accrue_admin/live/charge_live.ex
    - accrue_admin/storybook/_support/payment_page_scenarios.ex
    - accrue_admin/storybook/_support/admin_catalog_story.ex
    - accrue_admin/e2e/admin-billing-detail-phase25713.spec.js
    - accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs
    - accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs

key-decisions:
  - "Use plain href navigation for static preview links so the Product specimens remain event-free; the composed flow overrides only the two links with local stage fragments."
  - "Keep Refund charge and refund-result availability behind the existing source eligibility rules, and keep real confirmation in the mounted owner."
  - "Treat the 1280x900 viewport positioned on payment-review as the matched baseline because the Storybook nested scroll panel makes the browser fullPage overview omit flow content."

patterns-established:
  - "Static payment detail specimens have no LiveView events; the existing payment-list data_table_filter event remains allowed in the composed flow."

requirements-completed: [UIQ-09, UIQ-10]
coverage:
  - id: D1
    description: "The ordinary standalone Payment specimen presents an accessible, eligible Refund charge entry that opens the static review and named result route."
    requirement: UIQ-09
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs#payment page story uses the production payment composition with bounded static facts"
        status: pass
      - kind: e2e
        ref: "accrue_admin/e2e/admin-billing-detail-phase25713.spec.js#@phase263-refund follows the static entry to its named review and result"
        status: pass
    human_judgment: false
  - id: D2
    description: "The composed payment flow links its actual entry, review, result, and return stages with consistent Riverside Dental refund facts and no static refund dispatch events."
    requirement: UIQ-10
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs#native payment storybook flow mounts with one connected catalog marker"
        status: pass
    human_judgment: false

# Metrics
duration: "~20m resumed execution; earlier work was already in progress"
completed: 2026-11-22
status: complete
---

# Phase 263 Plan 01: Refund entry and flow navigation summary

**Payment Storybook now exposes the eligible refund entry and links through static review/result states without dispatching refund actions.**

## Performance

- **Duration:** About 20 minutes in this resumed execution context; the initial plan work predated this context.
- **Started:** Before this context; the exact start time was not retained.
- **Completed:** 2026-11-22
- **Tasks:** 2
- **Files modified:** 9 tracked text files and 6 immutable screenshots.

## Accomplishments

- Added the production-backed `Refund charge` anchor to the eligible static Payment action slot. The preview note is associated with the anchor, keyboard navigation reaches it, and the target meets the 44px minimum.
- Replaced simulated `psb-set-tab` preview actions with ordinary links to the catalog-resolved review and result stories. The static payment detail remains free of LiveView events; the real mounted Confirm refund path and its server handlers remain the owner of confirmation and dispatch.
- Connected the composed payment-review entry to `#refund-review` and static review navigation to `#refund-result`, preserving the existing five-stage flow and ordinary `$126.40` payment / `$31.60` refund facts.
- Added static, LiveView, and browser checks for named destinations, identity, inertness, stage IDs, keyboard reachability, focus, and target size.
- Preserved the pre-change flow captures. The canonical before image is the exact copy of the payment-review viewport capture, SHA-256 `cd51a3f7aecd1af2a3b9c3373153529089faea92a076a5d265a92070d4536907`, from source revision `8fa573b462927832e357ee1523fdfb5b4f14f5c0`, route `/billing/dev/storybook/flows/billing_records?tab=payment_journey`, scenario `payment_journey`, viewport `1280x900`, light theme, 100% zoom, Accrue profile. Its capture shows the baseline payment-review composition without the Refund charge entry. The neighboring viewport captures retain the refund-review, result, and return stages with separate hashes.

## Task Commits

1. **Task 1: Follow the eligible standalone Refund charge entry through static review to its named result** — `32628b03a` (`feat(263-01): add static payment refund navigation`)
2. **Task 2: Traverse the composed payment job from its entry to review, result and return** — `90f987a43` (`feat(263-01): connect refund journey stages`)

**Plan metadata:** recorded in the follow-up docs commit.

## Files Created/Modified

- `accrue_admin/lib/accrue_admin/live/charge_live.ex` — eligibility-gated static entry and named static review/result navigation beside the unchanged mounted refund controls.
- `accrue_admin/lib/accrue_admin/copy.ex` — preview-only explanation and result-navigation label.
- `accrue_admin/storybook/_support/payment_page_scenarios.ex` — deterministic named review/result URLs.
- `accrue_admin/storybook/_support/admin_catalog_story.ex` — flow-local entry and result fragments.
- `accrue_admin/e2e/admin-billing-detail-phase25713.spec.js` — keyboard and browser traversal for the static entry, review, and result.
- `accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs` — static destination, label, and event assertions.
- `accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs` — standalone href and composed-flow facts, event, and stage assertions.
- `storybook/groups/payments/refund_review.story.exs` — adjacent review story uses the named result example.
- `.planning/phases/263-payment-refund-action-visibility-and-flow-parity/evidence/` — immutable baseline screenshots and canonical viewport copy.

## Decisions Made

- Static preview links are plain routes so review navigation cannot invoke LiveView business handlers. In the composed flow, the same production renderer receives local stage fragments.
- Existing payment eligibility rules apply to both the static entry and mounted control. The mounted confirmation, step-up, fresh-target check, and dispatch handlers were retained.
- The flow's payment-list search/filter remains an existing workbench interaction; the embedded payment-detail specimens are checked for an empty event set.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Guarded the static review href before boolean composition.**
- **Found during:** Task 1 browser traversal.
- **Issue:** The optional Storybook href is a string, so using it directly with strict `and` raised `BadBooleanError` during connected renders.
- **Fix:** Check the href with `is_binary/1` before evaluating remaining boolean conditions.
- **Files modified:** `accrue_admin/lib/accrue_admin/live/charge_live.ex`.
- **Verification:** Focused LiveView regression and final Phase 263 browser traversal passed.
- **Committed in:** `32628b03a`.

**2. [Rule 1 - Correctness] Kept static review navigation out of LiveView event dispatch.**
- **Found during:** Task 1 static-state assertions.
- **Issue:** Simulated `psb-set-tab` handlers appeared in the static Payment specimen, including states without a refund entry, contrary to the event-free preview contract.
- **Fix:** Use the catalog URL directly for standalone stories and local fragment URLs in the composed flow; retain any workbench filtering event outside the payment-detail specimen.
- **Files modified:** `charge_live.ex`, Payment story adapters, composed-flow adapters, tests, and focused E2E.
- **Verification:** Four focused ExUnit tests passed; the focused Playwright test followed the link through review/result and passed.
- **Committed in:** `32628b03a`, `90f987a43`.

**3. [Rule 2 - Evidence] Used a truthful viewport capture for the baseline.**
- **Found during:** Task 1 evidence inspection.
- **Issue:** The initial browser fullPage image covered the Storybook workbench viewport but did not include the lower nested flow content, so it could not prove the payment-review composition.
- **Fix:** Retained that image as a workbench overview and copied the immutable screenshot positioned on the actual `payment-review` stage to the canonical baseline path. The Plan 01 and Plan 03 evidence instructions now describe this nested-scroll limit.
- **Verification:** Inspected the saved 1280x900 image and confirmed the ordinary customer, payment, and invoice facts are visible; its SHA-256 matches the original region capture.
- **Committed in:** `32628b03a`.

---

**Total deviations:** 3 auto-fixed (2 correctness issues, 1 evidence representation correction).
**Impact on plan:** Kept the approved feature scope and proof strength; links are now truly inert, and the saved baseline is identified at its actual visible region.

## Issues Encountered

- Early focused checks found a whitespace-sensitive label assertion and later exposed the LiveView event in the static link path; the assertion was normalized and the link implementation changed to a plain anchor.
- The first composed event assertion also included the existing payment-list filter form. It now explicitly allows only `data_table_filter` across that composition while requiring event-free Payment detail specimens. A broad all-DOM ID uniqueness check was narrowed to the five required stage IDs because the composition intentionally embeds repeated production screens with unrelated generated IDs.
- The targeted ExUnit fixtures emit large SQL debug output; subsequent runs redirected logs and reported only failures and summaries. This reduced output, not test coverage.
- `STATE.md` had no numeric plan position, so GSD's advance-plan writer failed closed. I inserted its disk-derived `Current Plan: 2` / `Total Plans in Phase: 3` recovery values and updated the roadmap count and session record.
- No CI/CD job was launched and Docker was not used, so CI iteration-cost review and task-scoped Docker cleanup were not applicable to this plan. All required checks ran locally through the project's disposable Admin test lane.

## User Setup Required

None.

## Next Phase Readiness

Plan 01 is complete and Plan 02 can add the source-true unavailable state, distinct outcome examples, and runtime catalog coverage. Plan 03 will extend the composed-flow paths, capture the matched after image, and finish evidence indexing. No user action is needed at this point.

## Self-Check: PASSED

- The static Payment story and adjacent shared refund-review story passed their focused coverage checks.
- The composed flow passed its focused LiveView acceptance check; it preserves the five stage IDs and ordinary payment/refund context.
- The browser `@phase263-refund` selection found exactly one test and passed after following the native links through the named review and successful result.
- `git diff --check`, `node --check`, and scoped `mix format --check-formatted` passed.
- Each task has a commit; no external services, provider action, CI job, or Docker resource was used.

---
*Phase: 263-payment-refund-action-visibility-and-flow-parity*
*Completed: 2026-11-22*
