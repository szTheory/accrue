---
phase: 256-brand-aligned-admin-shell-navigation
plan: "02"
subsystem: ui
tags: [phoenix-liveview, navigation, exunit, organization-scope]
commits: 7
plan_head_before: 0614f9a58805472b165ba993db5b1f6174ea9fcb
plan_head_after: 2e556c698d9f0738454757136b96773a8f68d00a

# Dependency graph
requires:
  - phase: 256-01
    provides: Admin shell profile and mount compatibility patterns
  - phase: 255-audience-jobs-journey-priorities
    provides: Owner-approved Admin investigation priorities and their research limits
provides:
  - Customer billing links in the approved investigation order
  - Root and mounted route, organization-scope, active-state, and positive/zero invoice badge regressions
affects: [256-03, 256-04, 256-05, 256-06, admin-navigation]

# Actuals measured as chars/4 over the changed source/test diff and TDD evidence records.
actuals:
  tokens: 6999
  tasks: 2
  commits: 7

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Keep existing navigation destination suffixes and organization query handling while changing presentation order.
    - Normalize root mount prefixes before composing route suffixes.

key-files:
  created:
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-02-task1-red-evidence.json
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-02-task2-red-evidence.json
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-02-badge-gap-red-evidence.json
    - .planning/phases/256-brand-aligned-admin-shell-navigation/deferred-items.md
  modified:
    - accrue_admin/lib/accrue_admin/nav.ex
    - accrue_admin/lib/accrue_admin/components/sidebar.ex
    - accrue_admin/lib/accrue_admin/live/dashboard_live.ex
    - accrue_admin/test/accrue_admin/nav_test.exs
    - accrue_admin/test/accrue_admin/live/dashboard_live_test.exs
    - accrue_admin/test/accrue_admin/router_test.exs
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-VALIDATION.md

key-decisions:
  - "Apply the owner-approved questioned-charge destination order while retaining the explicit caveat that it is not measured adopter frequency."
  - "Pass the existing scope-aware NavBadgeHook counts from DashboardLive to AppShell and verify positive and zero invoice badges through the mounted organization home."

patterns-established:
  - "Keep destination routes and org scope independent from navigation group labels and order."
  - "Root-mounted navigation paths must not add a second slash when appending an existing route suffix."

requirements-completed: [IA-01]

coverage:
  - id: D1
    description: "Customer billing navigation follows the approved order while preserving destinations, mounts, organization scope, and active-link behavior."
    requirement: IA-01
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/nav_test.exs, router_test.exs, live/dashboard_live_test.exs"
        status: pass
      - kind: unit
        ref: "Phase 256 quick run: Core branding and Admin nav/theme/assets/router/dashboard suites"
        status: pass
    human_judgment: false

# Metrics
duration: 51min
completed: 2026-11-05
status: complete
---

# Phase 256 Plan 02: Customer Billing Navigation Summary

**Customer billing destinations now follow the approved investigation order, with route, scope, and active-state compatibility covered by mounted and unit tests.**

## Performance

- **Duration:** 51 min
- **Started:** 2026-11-05T01:39:02Z
- **Completed:** 2026-11-05T02:30:30Z
- **Tasks:** 2
- **Files modified:** 6 source/test files

## Accomplishments

- Reordered the Customer billing group to Customers, Subscriptions, Invoices queue, Payments, then Recent activity; retained all other static groups and existing destination suffixes.
- Preserved `/billing` mount paths, encoded organization query values, root activity exact matching, detail-page parent activation, and existing `/charges` redirects.
- Passed the existing organization-scoped attention counts into the mounted Recent Activity shell; positive open invoices render the accessible warning badge and zero scoped invoices render no badge.

## Task Commits

1. **Task 1: Add failing tests for Customer billing order** - `56489c15c` (test)
2. **Task 1: Reorder Customer billing navigation** - `c5156187b` (feat)
3. **Task 2: Cover root mount destination compatibility** - `3dc80e109` (test)
4. **Task 2: Normalize navigation hrefs for root mount** - `0e24e8cf0` (fix)
5. **Earlier plan metadata** - `f44028ddd` (docs)
6. **Task 1 follow-up: Add failing mounted invoice badge regression** - `1f6dc79a9` (test)
7. **Task 1 follow-up: Pass attention counts to Recent Activity shell** - `2e556c698` (feat)

## Files Created/Modified

- `accrue_admin/lib/accrue_admin/nav.ex` - approved link order and root-mount path normalization.
- `accrue_admin/lib/accrue_admin/components/sidebar.ex` - invoice badge semantics use the Customer billing group key.
- `accrue_admin/lib/accrue_admin/live/dashboard_live.ex` - passes scope-aware invoice attention counts to AppShell.
- `accrue_admin/test/accrue_admin/nav_test.exs` - ordering, routes, scopes, active states, groups, and badge regression coverage.
- `accrue_admin/test/accrue_admin/live/dashboard_live_test.exs` - mounted shell order, active state, organization scope, and positive/zero badge coverage.
- `accrue_admin/test/accrue_admin/router_test.exs` - root route registration and retained redirect coverage.
- `256-VALIDATION.md` - recorded passing plan and phase quick checks with measured runtimes.
- `deferred-items.md` - scopes badge pass-throughs for other AppShell callers outside this plan's acceptance.
- The three `256-02-*-red-evidence.json` files - durable TDD RED evidence.

## Decisions Made

- The questioned-charge order is owner-approved direction from Phase 255, not a claim about measured adopter frequency or proof of adopter needs.
- Existing attention counts are rendered on the Recent Activity mount; other AppShell callers remain outside this plan's acceptance scope.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Normalize route composition for a root mount**
- **Found during:** Task 2
- **Issue:** Root-mounted navigation generated doubled-slash paths such as `//customers`.
- **Fix:** Normalize the mount prefix when composing existing route suffixes.
- **Files modified:** `accrue_admin/lib/accrue_admin/nav.ex`
- **Verification:** The root and `/billing` route inventory tests pass, including organization query encoding.
- **Committed in:** `0e24e8cf0`

### Scoped Follow-Up

Some other LiveViews still call `AppShell.app_shell` without `nav_attention_counts` and use its empty-map default. Plan 256-02 closes the required Recent Activity mount acceptance with scoped positive/zero badge tests and leaves those other call sites unchanged. `deferred-items.md` records this wider page-wide pass-through as a separate, non-acceptance follow-up.

**Total deviations:** 1 auto-fixed; 1 wider pass-through follow-up documented outside this plan's acceptance.
**Impact on plan:** Root mount compatibility and the mounted invoice badge acceptance are verified. No package or dependency changes were needed.

## Verification

- Task 1 focused suite after gap closure: 20 tests, 0 failures (0.5 seconds).
- Task 2 focused suite after gap closure: 27 tests, 0 failures (0.7 seconds).
- Phase quick run after gap closure: Core branding 32 tests and Admin nav/theme/assets/router/dashboard 46 tests, all passing in under 2 seconds combined.
- Mounted badge RED evidence records the expected missing `.ax-badge`, passed `tdd-red-evidence` classification, and was followed by the passing implementation test.
- No stubs or placeholder code were found in the changed source/test files.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 256-02 is complete and the phase can proceed to its asset and typography plans. The mounted Recent Activity invoice badge acceptance is covered. Some other LiveViews still rely on AppShell's empty-map default; that broader page-wide pass-through is recorded as outside this plan's acceptance. The phase visual/browser sign-off remains pending under the existing validation strategy.

---
*Phase: 256-brand-aligned-admin-shell-navigation*
*Completed: 2026-11-05*

## Self-Check: PASSED

- Summary file exists.
- All six task commits and the earlier metadata commit are ancestors of the current plan HEAD.
- The measured plan commit count is 7, matching `commits` and `actuals.commits`.
- `plan_head_before` and `plan_head_after` match the persisted ledger and the measured plan HEAD at summary write time.
