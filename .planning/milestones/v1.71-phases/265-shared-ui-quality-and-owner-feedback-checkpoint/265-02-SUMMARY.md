---
phase: 265-shared-ui-quality-and-owner-feedback-checkpoint
plan: "02"
subsystem: ui
tags: [phoenix-liveview, phoenix-storybook, playwright, payments, accessibility]
requires:
  - phase: 265-01
    provides: Invoice and Recent activity handoffs, plus the completed first-pass billing-record browser spec
provides:
  - Optional shared-shell ID suffixes with unchanged empty-suffix mounted IDs
  - Unique, reference-safe IDs across the composed Payment investigation specimens
  - Browser evidence that all four existing Refund preview links stay inert and scoped
affects: [265-03, 265-04, payment-storybook, shared-admin-shell]
actuals:
  tokens: 8900
  tasks: 2
  commits: 4
commits: 4
plan_head_before: 5e9231ce4aefbad8b8900005161a9b3b1346ef55
plan_head_after: ac65a54c116ee76fb5ff60d4e7d276ae8ef998bf
tech-stack:
  added: []
  patterns:
    - Derive repeated specimen IDs from the existing payment_dom_suffix; retain mounted defaults when it is empty.
    - Check IDs and local references across the complete composed document, then verify product-flow identity remains stable on reload.
key-files:
  created: []
  modified:
    - accrue_admin/lib/accrue_admin/components/app_shell.ex
    - accrue_admin/lib/accrue_admin/components/global_search.ex
    - accrue_admin/lib/accrue_admin/components/sidebar.ex
    - accrue_admin/lib/accrue_admin/components/topbar.ex
    - accrue_admin/lib/accrue_admin/live/charge_live.ex
    - accrue_admin/lib/accrue_admin/live/charges_live.ex
    - accrue_admin/storybook/_support/admin_catalog_story.ex
    - accrue_admin/test/accrue_admin/components/app_shell_test.exs
    - accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs
    - accrue_admin/e2e/admin-shared-quality-phase265.spec.js
key-decisions:
  - "Use the existing deterministic payment_dom_suffix for both payment detail and collection specimens; keep unsuffixed mounted IDs byte-compatible."
  - "Apply the suffix to Payments table/filter and row-copy IDs because the fail-first full-document test found those collisions too."
  - "Treat Phoenix Storybook wrapper IDs as runtime-generated; compare stable IDs inside the composed Payment flow while checking uniqueness across the full page."
patterns-established:
  - "Optional shell namespace: derive colliding shell IDs and references from one suffix, with the empty suffix preserving existing consumers."
  - "Static Payment action evidence: verify every rendered preview link and its target, while ensuring none carries a LiveView dispatch attribute."
requirements-completed: [UIQ-12]
coverage:
  - id: D1
    description: Two shared shells can coexist with unique local references while default mounted IDs remain unchanged.
    requirement: UIQ-12
    verification:
      - kind: unit
        ref: "mix test test/accrue_admin/components/app_shell_test.exs test/accrue_admin/components/navigation_components_test.exs — 40 tests passed"
        status: pass
    human_judgment: false
  - id: D2
    description: The composed Payment journey keeps IDs unique and stable, resolves local references, and preserves four inert Refund preview links.
    requirement: UIQ-12
    verification:
      - kind: integration
        ref: "mix test test/accrue_admin/dev/billing_records_storybook_live_test.exs — 7 tests passed"
        status: pass
      - kind: e2e
        ref: "e2e/admin-shared-quality-phase265.spec.js @phase265-payment — 1 test passed"
        status: pass
    human_judgment: false
duration: 27min
completed: 2026-11-23
status: complete
---

# Phase 265 Plan 02: Payment Shell ID Namespace and Composed Actions Summary

**Payment shells, collection controls, copy badges, and detail timestamps now keep step-local IDs while mounted defaults and static Refund behavior remain intact.**

## Performance

- **Duration:** 27 minutes
- **Started:** 2026-11-23T13:58:00Z (first plan task commit)
- **Completed:** 2026-11-23T14:24:29Z
- **Tasks:** 2
- **Files modified:** 10

## Accomplishments

- Added deterministic optional ID suffixes to the shared shell, topbar, sidebar, focus fallback, and their matching local references; empty defaults preserve mounted IDs.
- Applied the existing `payment_dom_suffix` across every Payment journey shell, the collection table and filter controls, row copy badges, and repeated detail timestamps.
- Added full-document uniqueness/reference checks and a browser test for reload stability, same-specimen navigation/disclosure, customer/payment return, and the four inert Refund links.

## Task Commits

Each task was committed atomically; TDD RED and implementation evidence are separate commits:

1. **Task 1 RED: two-shell namespace assertions** — `57dc19da0` (`test`)
2. **Task 1 implementation: shared shell ID namespace** — `e0fcdf893` (`feat`)
3. **Task 2 RED: whole Payment document reference audit** — `f3d05ccc0` (`test`)
4. **Task 2 implementation: composed Payment IDs and browser checks** — `ac65a54c1` (`fix`)

**Measured plan commits:** 4 (`5e9231ce4aefbad8b8900005161a9b3b1346ef55`..`ac65a54c116ee76fb5ff60d4e7d276ae8ef998bf`).

## Files Created/Modified

- `accrue_admin/lib/accrue_admin/components/app_shell.ex`, `topbar.ex`, `sidebar.ex`, and `global_search.ex` — namespace only colliding shell IDs and target references.
- `accrue_admin/lib/accrue_admin/live/charge_live.ex` and `charges_live.ex` — carry the existing suffix through the payment detail and collection renderers.
- `accrue_admin/storybook/_support/admin_catalog_story.ex` — use the existing step ID suffix for collection specimens.
- `accrue_admin/test/accrue_admin/components/app_shell_test.exs` and `accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs` — assert unsuffixed compatibility and whole-document ID/reference integrity.
- `accrue_admin/e2e/admin-shared-quality-phase265.spec.js` — exercise the Payment journey in Chromium.

## Decisions Made

- Reused the established per-step `payment_dom_suffix` and kept the unsuffixed production contract unchanged.
- Kept the Payment return specimen scoped to what it displays: customer and original payment. The ordinary `$31.60` outcome is checked in the refund-result specimen.
- Kept Phase 263 flags unresolved; this plan adds only the Phase 265 namespace and preview evidence.

## Deviations from Plan

### Scoped source addition

**1. [Rule 1 - Bug] Namespace repeated Payment collection IDs**
- **Found during:** Task 2, full-document RED test.
- **Issue:** The composed Payment document repeated the list/table ID, filter control IDs, and row copy-badge IDs, in addition to the planned shell and timestamp collisions.
- **Fix:** Threaded the existing suffix through `ChargesLive`'s table/filter IDs and payment identity badges. Empty suffix leaves mounted IDs unchanged.
- **Files modified:** `accrue_admin/lib/accrue_admin/live/charges_live.ex`.
- **Verification:** Full billing Storybook test file passed (7/7); Payment browser check confirmed page-wide unique IDs and stable flow IDs after reload.
- **Committed in:** `ac65a54c1`.

**Total deviations:** 1 scoped correctness fix. **Impact:** The addition is required by the plan's full-document uniqueness contract and adds no new capability or dependency.

## TDD Gate Compliance

- **Task 1 RED:** The two-shell test reported duplicate shell, status, main, time, search, navigation, and sidebar-group IDs. Task 1 GREEN passed 40 component/navigation tests.
- **Task 2 RED:** The valid full-file TAP report ran all seven tests: six passed and the Payment journey target alone failed on 36 duplicate IDs across shell, list/filter, copy-badge, and timestamp identifiers. Evidence is retained under the ignored `.gsd/tdd-evidence/265-02/` directory.
- **Task 2 GREEN:** The full billing Storybook test file passed 7/7; the focused Chromium Payment journey passed 1/1. Empty `href="#"` placeholders are excluded from fragment-target assertions; nonempty local fragments and all label/ARIA/focus references remain checked.
- **Reporter note:** The repository TAP formatter counted ExUnit exclusions as failures for `--only phase265_shared`; GREEN therefore used the unfiltered seven-test file run, which reports exclusions and failures truthfully.

## Issues Encountered

- The browser initially revealed four Refund-related links across three Payment specimens. The final test asserts all four exact step/target pairs and confirms none has a LiveView dispatch attribute; it also separately checks the `payment-review` entry and `refund-review` result handoffs.
- Phoenix Storybook changes its outer LiveView-generated ID on reload. The test keeps the page-wide uniqueness check and compares reload-stable IDs inside the five-step Payment product flow, leaving the wrapper behavior unchanged.
- The static return collection shows the original payment and customer, not the refund outcome. The refund amount remains asserted in the dedicated result specimen.

## Checks Run

- `mix format --check-formatted` passed for the changed Elixir implementation and test files.
- The Node syntax check passed for `accrue_admin/e2e/admin-shared-quality-phase265.spec.js`; Playwright test discovery and `git diff --check` passed.
- Focused shell component/navigation lane: 40 tests passed.
- Full billing Storybook test file: 7 tests passed, 0 failures.
- Isolated Chromium `@phase265-payment` lane: 1 test passed.
- No CI, Docker, dependency installation, or Phase 263 verification was required by this plan.

## Next Phase Readiness

Plan 265-02 is complete and its dependency artifacts are committed. Wave 3 (265-03) can proceed sequentially. No owner action is needed for this plan; the owner Storybook checkpoint remains in Plan 265-04.

## Self-Check: PASSED

- SUMMARY file exists at the required phase path.
- All four measured task commits are ancestors of HEAD.

---
*Phase: 265-shared-ui-quality-and-owner-feedback-checkpoint*
*Completed: 2026-11-23*
