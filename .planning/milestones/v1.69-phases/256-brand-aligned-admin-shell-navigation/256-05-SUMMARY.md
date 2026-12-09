---
phase: 256-brand-aligned-admin-shell-navigation
plan: "05"
subsystem: admin-ui
tags: [phoenix, branding, theme, accessibility, assets, tailwind]

# Dependency graph
requires:
  - phase: 256-01
    provides: Opt-in Admin brand profile contract and supplied-key provenance.
  - phase: 256-03
    provides: Mounted profile symbol inventory and theme-aware marks.
  - phase: 256-04
    provides: Package-owned profile fonts and type roles.
provides:
  - Scoped light, dark, and system-dark Admin palette with explicit accent precedence.
  - Deterministic foreground/action/status token-pair contrast checks.
  - Admin profile compatibility, source/package asset, license, and contrast guide.
affects: [admin-shell, branding, theme, typography, static-assets, portal-compatibility]

# Actuals (#2632); chars/4 over the realized plan diff, including the generated CSS bundle.
actuals:
  tokens: 87086.25
  tasks: 2
  commits: 3
commits: 3
plan_head_before: 9cba5f8f972a049c548416e9c5373f2159859061
plan_head_after: 3cb36211b869a6eb9fe8da680d8f1dddfa852cf4

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Profile-only action defaults come from root-scoped theme CSS; supplied host accent values retain runtime precedence.
    - Deterministic contrast checks calculate WCAG ratios from the authored semantic token pairs.

key-files:
  created:
    - accrue_admin/guides/admin-brand-profile.md
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-05-task1-red-evidence.json
  modified:
    - accrue_admin/assets/css/theme.css
    - accrue_admin/lib/accrue_admin/layouts.ex
    - accrue_admin/priv/static/accrue_admin.css
    - accrue_admin/test/accrue_admin/theme_test.exs
    - accrue_admin/test/accrue_admin/live/dashboard_live_test.exs
    - accrue_admin/guides/admin_ui.md
    - accrue/guides/branding.md
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-VALIDATION.md
    - .planning/phases/256-brand-aligned-admin-shell-navigation/deferred-items.md

key-decisions:
  - "Keep profile colors and type roles within html.accrue-admin[data-admin-profile=accrue]."
  - "Use validated supplied-key provenance for explicit accents; do not infer overrides by hex equality."
  - "Keep browser-composited contrast and appearance evidence in Plan 256-06."

patterns-established:
  - "Theme-aware profile defaults remain in CSS; inline runtime styles carry explicit host overrides only."
  - "Brandbook inputs are provenance; runtime clients load verified package-owned assets."

requirements-completed: [BRD-01, BRD-02]

coverage:
  - id: D1
    description: "The selected Admin root serves the approved theme palette with readable default actions and distinct status roles."
    requirement: BRD-02
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/theme_test.exs — mounted CSS scope, light/dark/system tokens, explicit accent, and core stylesheet bytes"
        status: pass
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/theme_test.exs — 14 foreground/action/status pairs per theme at the 4.5:1 normal-text threshold"
        status: pass
      - kind: manual_procedural
        ref: "Plan 256-06 served-browser/composited contrast and appearance check"
        status: unknown
    human_judgment: true
    rationale: "Authored token ratios do not prove contrast after browser compositing or confirm rendered appearance."
  - id: D2
    description: "Maintainers can follow the tested compatibility matrix, package asset inventory, notices, and contrast boundary."
    requirement: BRD-01
    verification:
      - kind: other
        ref: "Manual guide review against Config, ThemeTest, AssetsTest, Portal isolation, verified source/package digests, and resolving relative Markdown links"
        status: pass
    human_judgment: false

# Metrics
duration: 26min
completed: 2026-11-04
status: complete
---

# Phase 256 Plan 05: Brand-Aligned Admin Palette and Compatibility Summary

**The opted-in Admin shell now uses a scoped, theme-aware brand palette with tested token contrast and a package-accurate compatibility guide.**

## Performance

- **Duration:** About 26 minutes from the persisted RED test run; earlier plan setup preceded that evidence and was not timed.
- **Started:** 2026-11-05T03:45:28Z (first persisted RED run)
- **Completed:** 2026-11-05T04:11:13Z
- **Tasks:** 2
- **Files modified:** 11

## Accomplishments

- Mapped the approved light, dark, and system-dark colors into existing Admin semantic roles, scoped to the selected Admin root. Explicit dark and system-dark token maps match.
- Preserved legacy no-profile runtime accent behavior and made profile-only actions theme-aware. Explicit host accent and computed contrast continue to win based on the validated supplied-key provenance.
- Added deterministic tests for 14 foreground/action/status pairs per theme, exact mounted CSS scope, unchanged shared core stylesheet bytes, and explicit-accent precedence. The lowest checked pair is dark warning text at 4.57:1.
- Documented the tested fallback and override cases, Portal boundary, package paths and hashes, font roles, OFL notices, and token-only contrast evidence. All eight font/mark/license source and package pairs are byte-identical.
- Rebuilt the Admin CSS offline with only cached Tailwind 3.4.17 and esbuild 0.25.3. The generated JavaScript stayed byte-identical at SHA-256 `0269482276a113f54be76d8ba7b17f023d1d391a03aae916ab086515392bb300`.

## TDD Gate Compliance

- **RED:** `256-05-task1-red-evidence.json` records the uniquely named mounted-CSS test failing on the absent profile selector. The classifier returned `RED_EVIDENCE_OK`; 22 tests ran, 19 passed, and the three expected profile assertions failed after successful setup.
- **GREEN:** Commit `98fd1ff04` adds the palette, provenance-based runtime accent behavior, and integration assertions. The focused build/theme/assets/dashboard suite passed with 36 tests and no failures.
- **REFACTOR:** No separate refactor was needed. The test and source changes were formatted and the complete task suite passed.

## Task Commits

1. **Task 1 RED:** `65f041bbb` — cover profile palette and action precedence.
2. **Task 1 GREEN:** `98fd1ff04` — apply scoped Admin profile palette.
3. **Task 2:** `3cb36211b` — document profile compatibility and assets.

## Verification

- Offline asset build succeeded. A temporary fail-closed `npx` shim accepted only the two exact cached package/version calls and executed the verified local binaries; no package fetch, install, version update, or project dependency change occurred.
- Task 1 verification passed: Admin theme, assets, and dashboard tests — 36 tests, 0 failures.
- Task 2 verification passed: Core branding — 32 tests; Admin theme/assets — 28 tests; Portal profile isolation — 1 test; all with 0 failures.
- Phase quick validation passed: Core branding — 32 tests; Admin nav/theme/assets/router/dashboard — 55 tests; 0 failures.
- The guide's eight source/package SHA-256 pairs, five mounted mark/font hashes, and the Admin CSS route hash `a4ac68a262620e61fad2f55d01ed2f75` were checked against the package files. Relative Markdown links resolve.
- The CSS token tests and guide report source-token calculations only. Served-browser appearance and composited contrast remain for Plan 256-06.

## Files Created and Modified

- `accrue_admin/assets/css/theme.css` — opt-in light, dark, system-dark, action, and status semantic mappings.
- `accrue_admin/lib/accrue_admin/layouts.ex` — profile default versus explicit host accent runtime declarations.
- `accrue_admin/priv/static/accrue_admin.css` — rebuilt package stylesheet.
- `accrue_admin/test/accrue_admin/theme_test.exs` — mounted CSS, scope, provenance, and deterministic contrast coverage.
- `accrue_admin/test/accrue_admin/live/dashboard_live_test.exs` — profile-only defaults and explicit accent expectations.
- `accrue_admin/guides/admin_ui.md`, `accrue/guides/branding.md`, and `accrue_admin/guides/admin-brand-profile.md` — profile contract and compatibility/asset guidance.
- `.planning/phases/256-brand-aligned-admin-shell-navigation/256-05-task1-red-evidence.json` — machine-classified RED report.
- `.planning/phases/256-brand-aligned-admin-shell-navigation/256-VALIDATION.md` — plan test and quick-check outcomes.
- `.planning/phases/256-brand-aligned-admin-shell-navigation/deferred-items.md` — pre-existing UI detector advisory for a shared easing token.

## Decisions Made

- Scoped all profile token overrides under the selected Admin root; the shared core brand stylesheet remains byte-identical for Portal consumers.
- Used the existing supplied-key provenance flag to preserve explicit accents without comparing color strings.
- Kept statuses readable through both distinct colors and visible text labels.
- Reserved actual composited browser contrast, font loading, and rendered appearance checks for Plan 256-06.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Test behavior correction] Updated assertions for minified CSS and theme-aware profile defaults**

- **Found during:** Task 1, focused integration verification.
- **Issue:** Tailwind normalizes served hex literals to lowercase, and the existing mounted Dashboard regression expected a profile-only accent to be emitted inline even though this task moves the default into theme-aware CSS.
- **Fix:** Normalize the served CSS assertion and update the Dashboard expectation to assert no profile-default inline accent while retaining the explicit host-accent assertion.
- **Files modified:** `accrue_admin/test/accrue_admin/theme_test.exs`, `accrue_admin/test/accrue_admin/live/dashboard_live_test.exs`.
- **Verification:** Focused Task 1 suite passed with 36 tests and 0 failures.
- **Committed in:** `98fd1ff04`.

**Total deviations:** 1 auto-fixed test-behavior mismatch. The implementation and scope remained as planned.

## Deferred Issues

The detector reported a pre-existing advisory on the shared `--ax-ease-emphasis` overshoot token at `accrue_admin/assets/css/theme.css:70`. The token was not changed in this palette task; it is recorded for a future motion-system review in `deferred-items.md`.

## Known Stubs

None found in files changed by this plan.

## Threat Flags

None. This plan changed scoped CSS tokens and existing validated style declarations; it introduced no network endpoints, auth paths, file access patterns, or schema changes.

## User Setup Required

None. Browser-based appearance and composited contrast evidence belongs to Plan 256-06.

## Next Phase Readiness

Plan 256-05 is ready for integration. Plan 256-06 remains responsible for confirming rendered colors and fonts, actual composited contrast, mark loading, and Portal behavior in a usable browser.

---
*Phase: 256-brand-aligned-admin-shell-navigation*
*Completed: 2026-11-04*

## Self-Check: PASSED

- Summary, profile guide, and RED evidence files exist.
- All three task commits are ancestors of the recorded plan head.
- TDD RED evidence classifier returns `RED_EVIDENCE_OK`; task commit count is measured as 3 from the persisted plan ledger.
- The complete task diff passes `git diff --check`.
