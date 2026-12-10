---
phase: 256-brand-aligned-admin-shell-navigation
plan: "03"
subsystem: admin-ui
tags: [phoenix, branding, assets, theme, tailwind]

# Dependency graph
requires:
  - phase: 256-01
    provides: Brand profile contract and approved Admin mark policy.
  - phase: 256-02
    provides: Mounted Admin shell brand session, including invoice badge behavior.
provides:
  - Exact package-owned copies of the approved 32 px light and dark symbols.
  - Finite mounted asset descriptors with byte-derived hashes and cache validators.
  - Profile-aware sidebar and favicon marks for light, dark, and system theme modes.
affects: [admin-shell, branding, theme, static-assets]

# Actuals (#2632), chars/4 over the realized plan diff.
actuals:
  tokens: 86024
  tasks: 2
  commits: 4
commits: 4
plan_head_before: eb95730f3e20dffcdc2aad3255ca200311deb0ae
plan_head_after: 8859d4912a0f0b8aaedffa6b99b9437812573978

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Finite compile-time asset descriptors generate mounted routes and hashed URLs.
    - Profile-specific marks are carried in the existing Router brand session map.
    - CSS and favicon media rules honor explicit themes and the system color scheme.

key-files:
  created:
    - accrue_admin/priv/static/brand/accrue-symbol-32-light.svg
    - accrue_admin/priv/static/brand/accrue-symbol-32-dark.svg
  modified:
    - accrue_admin/lib/accrue_admin/assets.ex
    - accrue_admin/lib/accrue_admin/router.ex
    - accrue_admin/lib/accrue_admin/components/sidebar.ex
    - accrue_admin/lib/accrue_admin/layouts.ex
    - accrue_admin/assets/css/app.css
    - accrue_admin/priv/static/accrue_admin.css
    - accrue_admin/test/accrue_admin/assets_test.exs
    - accrue_admin/test/accrue_admin/theme_test.exs

key-decisions:
  - "Serve only registered package-owned mark files through the mounted asset handler."
  - "Preserve a configured host logo before profile marks, with the legacy mark for unselected profiles."
  - "Use the existing theme state and prefers-color-scheme media handling for favicon selection."

requirements-completed: [BRD-01, BRD-02]

# Coverage metadata
coverage:
  - id: D1
    description: "Approved light and dark marks are served byte-for-byte through mounted, hashed package asset URLs."
    requirement: BRD-01
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/assets_test.exs — mounted profile asset inventory and response checks"
        status: pass
    human_judgment: false
  - id: D2
    description: "The selected Admin profile uses theme-matched sidebar and favicon marks while keeping host logo and legacy fallbacks."
    requirement: BRD-02
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/theme_test.exs — profile marks, theme modes, host override, and legacy fallback"
        status: pass
      - kind: manual_procedural
        ref: "Served-browser visual appearance and OS theme switching, scheduled in Plan 256-06"
        status: unknown
    human_judgment: true
    rationale: "Rendered symbol appearance and live OS theme changes require the served-browser check; ExUnit rendering cannot establish visual appearance."

# Metrics
duration: 35min
completed: 2026-11-04
status: complete
---

# Phase 256 Plan 03: Mounted Admin Profile Marks Summary

**The Admin shell now serves exact approved brand symbols and selects the sidebar and favicon marks across explicit and system theme modes.**

## Performance

- **Duration:** 35 minutes
- **Started:** 2026-11-05T02:36:33Z
- **Completed:** 2026-11-05T03:11:58Z
- **Tasks:** 2
- **Files modified:** 13, including execution evidence and validation tracking

## Accomplishments

- Copied the approved light and dark 32 px SVGs byte-for-byte into package-owned static assets and exposed them through finite, mount-aware, hash-addressed routes.
- Added profile mark selection for the sidebar and favicon while preserving host `logo_url` precedence and the legacy mark for unselected profiles.
- Rebuilt the shipped CSS offline with the exact cached Tailwind 3.4.17 and esbuild 0.25.3 tools; the generated JavaScript remained byte-identical.
- Updated `256-VALIDATION.md` with the automated results and the visual check deferred to Plan 256-06.

## Verification

- Asset tests: 5 tests, 0 failures.
- Theme and asset tests after the CSS rebuild: 24 tests, 0 failures.
- Phase quick checks: Core branding 32 tests, 0 failures; Admin navigation/theme/assets/router/dashboard 51 tests, 0 failures.
- Offline asset build completed in 3 seconds. The built CSS contains the profile-scoped selectors; JavaScript SHA-256 remained `0269482276a113f54be76d8ba7b17f023d1d391a03aae916ab086515392bb300` before and after.
- Both TDD red-evidence checks passed before their implementation commits.

## Task Commits

1. **Task 1 RED:** `130a163af` — add mounted profile mark regression evidence.
2. **Task 1 GREEN:** `174e8ad49` — serve mounted profile symbol assets.
3. **Task 2 RED:** `d20b09ad7` — add themed profile mark regression evidence.
4. **Task 2 GREEN:** `8859d4912` — render themed profile marks in the Admin shell.

## Files Created/Modified

- `accrue_admin/lib/accrue_admin/assets.ex` — finite mark inventory, bytes, hashes, and mounted paths.
- `accrue_admin/lib/accrue_admin/router.ex` — registered mark routes and selected-profile session paths.
- `accrue_admin/lib/accrue_admin/components/sidebar.ex` and `layouts.ex` — profile mark rendering and theme-aware favicon links.
- `accrue_admin/assets/css/app.css` and `accrue_admin/priv/static/accrue_admin.css` — profile-scoped mark styles and rebuilt output.
- `accrue_admin/priv/static/brand/accrue-symbol-32-light.svg` and `accrue_admin/priv/static/brand/accrue-symbol-32-dark.svg` — exact approved source bytes.
- `accrue_admin/test/accrue_admin/assets_test.exs` and `theme_test.exs` — mounted delivery, theme selection, overrides, and fallback coverage.
- `.planning/phases/256-brand-aligned-admin-shell-navigation/256-VALIDATION.md` — plan execution results and verification evidence.

## Decisions Made

- Kept profile marks in the existing finite package asset and Router session flow.
- Preserved configured host logos and the no-profile legacy mark.
- Matched favicon behavior to the current effective theme and the browser's system color preference.

## Deviations from Plan

### Auto-fixed Issues

**1. Rule 3 — Offline asset build could not resolve npm cache metadata**

- **Found during:** Task 2.
- **Issue:** The existing Mix task invokes `npx --yes package@version`; offline npm could not resolve package metadata even though both exact pinned executables were already extracted in the local npm cache.
- **Fix:** Used a temporary, fail-closed `npx` shim that accepted only `tailwindcss@3.4.17` and `esbuild@0.25.3`, then executed the verified cached binaries. Removed the exact temporary directory after the successful build. No fetch, install, version change, or project dependency edit occurred.
- **Files modified:** `accrue_admin/priv/static/accrue_admin.css` (the planned generated output).
- **Verification:** `npm_config_offline=true mix accrue_admin.assets.build` succeeded; focused suites and phase quick checks passed.
- **Committed in:** `8859d4912`.

**2. Rule 1 — Profile rendering guards and assertion targeting**

- **Found during:** Task 2.
- **Issue:** Initial render coverage exposed strict boolean checks on optional string paths, and one assertion targeted a script selector rather than the favicon links.
- **Fix:** Guarded optional profile paths with `is_binary/1` and asserted the favicon link identifiers directly.
- **Files modified:** `accrue_admin/lib/accrue_admin/components/sidebar.ex`, `accrue_admin/lib/accrue_admin/layouts.ex`, `accrue_admin/test/accrue_admin/theme_test.exs`.
- **Verification:** Theme and asset suites passed with 24 tests and no failures; phase quick checks passed.
- **Committed in:** `8859d4912`.

**Total deviations:** 2 auto-fixed issues (one Rule 3 execution blocker and one Rule 1 behavior/test correction).
**Impact on plan:** The planned output and scope were retained; offline tool reuse added no dependency or network access.

## Issues Encountered

No unresolved implementation issues. The served-browser visual appearance and OS theme switch remain scheduled for Plan 256-06 as specified by the plan.

## User Setup Required

None.

## Next Phase Readiness

Mounted delivery and automated rendering checks are complete. Plan 256-06 should verify the actual symbol appearance and live system-theme switching in the served browser.

---
*Phase: 256-brand-aligned-admin-shell-navigation*
*Completed: 2026-11-04*

## Self-Check: PASSED

- Summary, implementation artifacts, and validation record are present.
- All four task commits are ancestors of the current plan head.
