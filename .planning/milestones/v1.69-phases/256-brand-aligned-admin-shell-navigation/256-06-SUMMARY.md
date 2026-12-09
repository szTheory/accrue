---
phase: 256-brand-aligned-admin-shell-navigation
plan: "06"
subsystem: admin-ui
tags: [phoenix, playwright, branding, assets, hex-package]

# Dependency graph
requires:
  - phase: 256-05
    provides: Accrue Admin profile palette, typography roles, and finite package asset inventory
provides:
  - Test-only E2E profile selection with default-compatible startup and fail-closed input validation
  - Served light, dark, and system-dark browser acceptance with measured contrast, font, mark, and navigation evidence
  - Opt-in Hex archive assertions for exact selected assets and license notices
  - Updated package guide, rendered evidence, and validation record
affects: [admin-theme, admin-navigation, package-validation, phase-256]

# Actuals (#2632)
actuals:
  tokens: 92454
  tasks: 2
  commits: 4
plan_head_before: e7f1f7d6f0cefd7594156d88bc377a07371ffc3d
plan_head_after: fe7a46672697a1355e70fde2078c10504d40f339

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Test-only environment profile selector applied before endpoint startup
    - Opt-in Hex archive inspection using Erlang tar extraction and exact byte digests

key-files:
  created:
    - accrue_admin/e2e/admin-brand-profile-phase256.spec.js
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-RENDERED-EVIDENCE.md
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-06-task1-red-evidence.json
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-06-task2-red-evidence.json
  modified:
    - accrue_admin/test/support/e2e_server.ex
    - accrue_admin/test/accrue_admin/e2e_brand_profile_test.exs
    - accrue_admin/test/accrue_admin/assets_test.exs
    - accrue_admin/assets/css/app.css
    - accrue_admin/priv/static/accrue_admin.css
    - accrue_admin/guides/admin-brand-profile.md
    - accrue_admin/test/accrue_admin/components/app_shell_test.exs
    - accrue_admin/test/accrue_admin/components/navigation_components_test.exs
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-VALIDATION.md
    - .planning/phases/256-brand-aligned-admin-shell-navigation/deferred-items.md

key-decisions:
  - "Use the already installed Google Chrome through a temporary Playwright config because the cached Chromium shim could not launch in the sandbox; no browser or package downloads were made."
  - "Use a solid body canvas throughout the opted-in profile so browser contrast measurements use the selected palette base in every theme."
  - "Build the Hex archive with ACCRUE_ADMIN_HEX_RELEASE=1, the existing mix.exs switch for replacing the local Core path dependency with its release constraint."

patterns-established:
  - "The E2E profile selector accepts only unset/empty or the explicit accrue profile and retains existing startup guards."
  - "Archive verification opens the exact Mix app/version package and compares shipped resources to the reviewed inventory."

requirements-completed: [IA-01, BRD-01, BRD-02]
coverage:
  - id: D1
    description: "The mounted Accrue profile is served and verified in light, explicit dark, and system-dark modes with readable navigation, loaded type roles, correct marks, and measured contrast."
    requirement: BRD-02
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/e2e_brand_profile_test.exs"
        status: pass
      - kind: e2e
        ref: "accrue_admin/e2e/admin-brand-profile-phase256.spec.js; screenshots and measurements in 256-RENDERED-EVIDENCE.md"
        status: pass
    human_judgment: false
  - id: D2
    description: "The built Admin archive contains both profile marks, all three WOFF2 faces, their three OFL notices, and current CSS bytes."
    requirement: BRD-01
    verification:
      - kind: integration
        ref: "PHASE256_VERIFY_PACKAGE=1 mix test test/accrue_admin/assets_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "Approved navigation order and Portal host-brand isolation remain intact."
    requirement: IA-01
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/components/app_shell_test.exs and navigation_components_test.exs; full Admin suite"
        status: pass
      - kind: integration
        ref: "accrue_portal/test/accrue_portal/admin_profile_isolation_test.exs"
        status: pass
    human_judgment: false

# Metrics
duration: 253min
completed: 2026-11-05
status: complete
---

# Phase 256 Plan 06: Brand-Aligned Admin Shell Navigation Summary

**Served Accrue Admin identity now has measured three-theme browser evidence and an exact built-package asset check.**

## Performance

- **Duration:** 253 minutes from the plan ledger start
- **Started:** 2026-11-05T04:19:33Z
- **Completed:** 2026-11-05
- **Tasks:** 2
- **Files modified:** 14 plan files

## Accomplishments

- Added a closed E2E-only profile selector. An unsupported value fails before endpoint startup; absent or empty selection retains host branding and existing E2E isolation guards.
- Added a focused served Playwright check at `/billing`. Installed Google Chrome verified light, explicit dark, and system-dark modes, the 11 navigation links and six groups, active state, theme persistence, marks and favicons, loaded Public Sans/Besley/IBM Plex Mono roles, status text, focus/hover, asset MIME, and exact response SHA-256 values.
- Fixed the measured dark body contrast defect. The legacy body gradient had been composited behind muted text; the profile now uses its selected palette base as a solid body canvas in all themes. All measured text pairs passed 4.5:1 normal-text or 3:1 large-text thresholds.
- Added exact SHA-256, WOFF2 magic, license, CSS font URL, root-mount, and opt-in built Hex archive assertions. The current 1.7.0 archive contains the reviewed package bytes and notices.
- Updated the package guide with actual served contrast results and the final CSS fingerprint. Captures, exact browser command, package evidence, and compatibility results are in [RENDERED-EVIDENCE.md](./256-RENDERED-EVIDENCE.md).

## Task Commits

1. **Task 1 RED: reject unsupported E2E profile** — `18cc98f` (test)
2. **Task 1 GREEN: verify the served Accrue profile** — `e5bfd49` (feat)
3. **Task 2 RED: add exact package inventory assertion** — `66e5c01` (test)
4. **Task 2 GREEN: align navigation assertions and record results** — `fe7a466` (test)

## TDD Gate Compliance

- **Task 1 RED:** The unsupported-profile selector test failed on the intended startup guard assertion; `256-06-task1-red-evidence.json` was classified `RED_EVIDENCE_OK`. **GREEN:** the focused ExUnit file passed 5 tests, and the actual served browser check passed in installed Chrome.
- **Task 2 RED:** The opt-in archive test failed because the current `accrue_admin-1.7.0.tar` did not yet exist; its complete TAP report was classified `RED_EVIDENCE_OK`. **GREEN:** `ACCRUE_ADMIN_HEX_RELEASE=1 mix hex.build` created the archive and the package inventory test passed 9 tests. No separate refactor was needed.

## Verification Results

- Served Playwright: **1 passed**; browser test 1.7 seconds, overall command 9.0 seconds. Actual light, dark, and system-dark screenshots were reviewed and are linked from rendered evidence. All required profile resource responses were HTTP 200 with expected MIME and digests.
- Package archive: **9 tests, 0 failures**; archive rebuilt after the guide update. The package guide SHA-256 matched the working-tree guide.
- Full Admin at Plan 256-06 completion: **814 tests, 0 failures** in 13.2 seconds after correcting two stale `Billing` assertions to Plan 256-02's approved `Customer billing` label.
- Portal isolation: **1 test, 0 failures** in 0.05 seconds.
- Initial full Core run: **2,090 tests, 15 failures**. Package-doc mutation tests first surfaced an unannotated brand font binding, then the final full rerun exposed an unannotated drawer-close glyph declaration before reaching fixture-specific assertions. Both now carry explicit `ax-type-exception` annotations. The package-doc verifier passed and its 46-test suite passed; the final full Core run completed **2,091 tests, 0 failures, 11 excluded** in 69.8 seconds.

## Files Created/Modified

- `accrue_admin/e2e/admin-brand-profile-phase256.spec.js` — served multi-theme browser acceptance and rendered evidence capture.
- `accrue_admin/test/support/e2e_server.ex` and `e2e_brand_profile_test.exs` — test-only profile selection and validation.
- `accrue_admin/test/accrue_admin/assets_test.exs` — exact inventory, mounted route, and archive checks.
- `accrue_admin/assets/css/app.css` and `accrue_admin/priv/static/accrue_admin.css` — profile-scoped solid body canvas for actual contrast.
- `accrue_admin/guides/admin-brand-profile.md` — browser contrast table and final CSS fingerprint.
- `.planning/phases/256-brand-aligned-admin-shell-navigation/256-RENDERED-EVIDENCE.md`, `256-VALIDATION.md`, and `deferred-items.md` — browser/package observations, suite results, and the unrelated Core verifier issue.
- `app_shell_test.exs` and `navigation_components_test.exs` — stale navigation label expectations corrected.

## Decisions Made

- Reused the installed Google Chrome app with a temporary config because the cached Playwright Chromium shim could not launch in the sandbox. The temporary config only selected the executable; no repository configuration or browser installation changed.
- Removed body gradients only within the opted-in Accrue Admin profile so measured text backgrounds equal the selected palette base.
- Required opaque accent overrides for the selected Accrue Admin profile after owner review; shared and no-profile legacy branding retain alpha-color compatibility.
- Used the existing `ACCRUE_ADMIN_HEX_RELEASE=1` project switch to build the package without changing dependencies or downloading packages.
- The user accepted the brandbook-based visual review and approved the recommendation to reject alpha-channel accent overrides only for the selected `:accrue` Admin profile.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Corrected the profile body backdrop after rendered contrast measurement**
- **Found during:** Task 1
- **Issue:** The legacy body gradients caused actual dark muted-copy contrast to fall below threshold even though the palette tokens passed their deterministic tests.
- **Fix:** Apply the palette base as a solid body background only inside the selected Accrue profile in all themes; assert the served body has no background image.
- **Files modified:** `accrue_admin/assets/css/app.css`, `accrue_admin/priv/static/accrue_admin.css`, `accrue_admin/e2e/admin-brand-profile-phase256.spec.js`
- **Verification:** Served Playwright passed with all measured ratios above thresholds.
- **Committed in:** `e5bfd49`

**2. [Rule 1 - Test maintenance] Updated two stale assertions to the approved Customer billing label**
- **Found during:** Task 2 full Admin suite
- **Issue:** Existing tests expected “Billing” although Plan 256-02 changed the approved heading to “Customer billing.”
- **Fix:** Updated only the expectations in the two affected component tests.
- **Files modified:** `accrue_admin/test/accrue_admin/components/app_shell_test.exs`, `accrue_admin/test/accrue_admin/components/navigation_components_test.exs`
- **Verification:** Full Admin suite passed 814 tests with 0 failures.
- **Committed in:** `fe7a466`

**Total deviations:** 2 auto-fixed. The archive build used the existing release-mode environment switch, and the local installed Chrome executable was used instead of downloading a browser. These adjustments added no dependencies or production routes.

## Issues Encountered

- Plain `mix hex.build` refused the local Core path dependency as a package dependency. The existing `ACCRUE_ADMIN_HEX_RELEASE=1` path builds with the release constraint and succeeded without fetching packages.
- The initial full Core suite exposed 15 package-doc verifier failures on the phase's raw brand font declarations. Review follow-up added explicit type-role exception comments; the verifier and full Core suite now pass.
- The initial Admin full-suite run exposed two stale navigation label expectations; they were fixed and the suite then passed.

## User Setup Required

None.

## Next Phase Readiness

Plan 256-06's rendered browser and package inventory acceptance is complete. The user accepted the saved brandbook-aligned captures and chose opaque-only overrides for the selected Admin profile. Shared and no-profile legacy branding retain alpha-color acceptance. Focused and full suites, package verification, and the UAT record all pass; phase review and goal-verification gates are being refreshed for this follow-up.

---
*Phase: 256-brand-aligned-admin-shell-navigation*
*Completed: 2026-11-05*

## Self-Check: PASSED

- Summary, rendered evidence, both RED evidence records, validation record, deferred item, and browser spec exist.
- The current package archive exists at `accrue_admin/accrue_admin-1.7.0.tar`.
- All four Task 256-06 commits are ancestors of the current HEAD.

## Post-plan security follow-up — 2026-11-05

- The final retroactive STRIDE audit found a host-wide failed/dead webhook
  count in the organization-scoped Developer navigation badge. The scoped
  branch now delegates to the existing ownership-filtered webhook count.
- Added a mounted regression that seeds one same-organization and one foreign
  dead webhook; the badge reports only the same-organization event. It failed
  before the fix and passed afterward.
- The Dashboard LiveView tests passed 9/9, the full Admin suite passed 817/817,
  the Phase 255 journey regression passed 1/1, and package inventory passed
  9/9 after rebuilding the archive (checksum
  `5020912a7fffc9eec1739db1386571afe6007cb98c2e2285b581f59a769790b5`).
- The security auditor rechecked the fix and confirmed 15/15 threats closed,
  with no blocking or non-blocking open threats.
- The final six-pillar UI audit scored 24/24. After its mobile findings were
  fixed, the served Chrome check passed with the drawer heading visible,
  accessible expanded/control state, focus entry/restoration, Escape close,
  focus transfer to destination content after nav selection, and 8 px topbar
  inset. The full Admin suite passed 817 tests with 0 failures.
- Rebuilt the final package with the updated CSS, JS, and brand guide. The
  mounted CSS route is `css-33786889fe2047df9fc3636de809d73e`; archive checksum
  is `1d7538c161476e30e5bc9bc664652648554dde421d0c1360f29259910da8c628`.
  Package inventory passed 9 tests and Portal profile isolation passed 1 test.

## Post-plan UI-review follow-up — 2026-11-05

- Resolved all five findings from `256-UI-REVIEW.md`: the Accrue dashboard
  breadcrumb now matches “Customer billing” while the no-profile fallback
  remains “Billing”; the group heading stays on one line beside its count; the
  group heading weight is 600; and selected-profile sidebar links use the 8 px
  spacing token.
- Added served-browser assertions for those rendered details and for the
  390 × 844 menu-closed/open states. The document remains 390 px wide, and the
  open drawer measures 288 px. Both mobile screenshots are linked from
  `256-RENDERED-EVIDENCE.md`.
- Rebuilt the package CSS with the pinned local Tailwind 3.4.17 and esbuild
  0.25.3 binaries. The exact package archive check passed 9 tests, the full
  Admin suite passed 814 tests, and the latest served Chrome check passed.
- Updated `256-UI-REVIEW.md` with finding resolutions while retaining its
  original 20/24 score as the score of the initial audit.
