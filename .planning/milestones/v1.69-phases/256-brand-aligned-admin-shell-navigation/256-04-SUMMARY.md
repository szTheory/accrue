---
phase: 256-brand-aligned-admin-shell-navigation
plan: "04"
subsystem: admin-ui
tags: [phoenix, branding, typography, assets, tailwind]

# Dependency graph
requires:
  - phase: 256-01
    provides: Opt-in Admin profile contract and compatibility policy.
  - phase: 256-03
    provides: Finite mounted profile-asset route and hash conventions.
provides:
  - Package-owned Public Sans, Besley, and IBM Plex Mono faces with their SIL OFL notices.
  - Hash-addressed mounted font delivery through the existing Admin asset inventory.
  - Profile-scoped interface, title, numeric, money, and identifier font roles.
affects: [admin-shell, typography, static-assets, package-inventory]

# Actuals (#2632), chars/4 over the realized plan diff.
actuals:
  tokens: 80194
  tasks: 3
  commits: 3
commits: 3
plan_head_before: 2efcbde9bd7d3ac7940b6bbab69553c1e413085
plan_head_after: ace0057abaa7a9e17632f3f8d1ff46dc652124f7

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Font faces use finite package descriptors, byte-derived hashes, and mount-relative URLs.
    - Typeface roles are scoped to html.accrue-admin[data-admin-profile="accrue"].

key-files:
  created:
    - accrue_admin/priv/static/fonts/PublicSans-normal-400-700.woff2
    - accrue_admin/priv/static/fonts/OFL-PublicSans.txt
    - accrue_admin/priv/static/fonts/Besley-normal-400-900.woff2
    - accrue_admin/priv/static/fonts/OFL-Besley.txt
    - accrue_admin/priv/static/fonts/IBMPlexMono-normal-400.woff2
    - accrue_admin/priv/static/fonts/OFL-IBMPlexMono.txt
  modified:
    - accrue_admin/lib/accrue_admin/assets.ex
    - accrue_admin/assets/css/app.css
    - accrue_admin/priv/static/accrue_admin.css
    - accrue_admin/test/accrue_admin/assets_test.exs
    - .planning/phases/256-brand-aligned-admin-shell-navigation/256-VALIDATION.md

key-decisions:
  - "Extend the existing finite mounted asset flow instead of adding a separate font-serving path."
  - "Keep the legacy Geist roles for hosts that do not opt into the profile and leave Portal-owned fonts unchanged."
  - "Ship only the required normal faces; use Besley at 600 and IBM Plex Mono at 400, retaining all OFL notices."

requirements-completed: [BRD-01, BRD-02]

coverage:
  - id: D1
    description: "All three supplied font faces and their notices are present byte-for-byte in the Admin package and font responses match their finite descriptors."
    requirement: BRD-01
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/assets_test.exs — mounted profile asset inventory, response bytes, MIME, hashes, and OFL notices"
        status: pass
    human_judgment: false
  - id: D2
    description: "The selected profile maps interface text to Public Sans, titles to Besley, and money, identifiers, and numeric roles to regular IBM Plex Mono."
    requirement: BRD-02
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/assets_test.exs — built CSS font declarations, content hashes, role variables, and retained notices"
        status: pass
      - kind: manual_procedural
        ref: "Served-browser family/weight loading and light/dark appearance, scheduled in Plan 256-06"
        status: unknown
    human_judgment: true
    rationale: "A real browser must confirm computed font families, loaded mounted responses, and rendered appearance."

# Metrics
duration: 12min
completed: 2026-11-04
status: complete
---

# Phase 256 Plan 04: Admin Typography Assets Summary

**The opted-in Admin profile now serves and uses the approved interface, title, and numeric typefaces while preserving host defaults and font licensing.**

## Performance

- **Duration:** 12 minutes
- **Started:** 2026-11-05T03:20:54Z
- **Completed:** 2026-11-05T03:33:18Z
- **Tasks:** 3
- **Files modified:** 11, including package assets and validation evidence

## Accomplishments

- Packaged the supplied Public Sans, Besley, and IBM Plex Mono normal WOFF2 faces with all three SIL Open Font License notices.
- Registered each face in the finite profile asset inventory. The mounted Admin routes return exact package bytes with `font/woff2`, immutable caching, and byte-derived hashes.
- Added profile-scoped CSS: Public Sans for interface text; Besley at weight 600 for titles and headings; IBM Plex Mono at weight 400 for money, IDs, code, and numeric metric roles. Existing tabular figures and semantic content remain intact.
- Kept the no-profile Geist defaults, existing compatibility routes, and Portal font ownership unchanged.
- Rebuilt the shipped CSS offline. The JavaScript output remained byte-identical at SHA-256 `0269482276a113f54be76d8ba7b17f023d1d391a03aae916ab086515392bb300`.

## Asset Digests and Role Inventory

The copied package files matched their supplied sources byte-for-byte:

| File | Source and package SHA-256 |
| --- | --- |
| `PublicSans-normal-400-700.woff2` | `c1b6da516e0062e9c2f341b3a51dd2d621d946da72f06c6cfe05fd9d2dd8622d` |
| `OFL-PublicSans.txt` | `157a9e77f7580246e97c769490e2e977ae94399f9d30f4556015c41fe8c28bac` |
| `Besley-normal-400-900.woff2` | `f6acafeade510fcd949a828d210b8b917350030eb039e64b20e8c8a7580ed1b1` |
| `OFL-Besley.txt` | `e8d81ba3b06080b764626d4385f319344e102ddf2c08bb4209412ac22d695f69` |
| `IBMPlexMono-normal-400.woff2` | `c36f509c0a8f9f85f29cb44bc8701d8a9e0b14c499e77a884f789ead7093a7ac` |
| `OFL-IBMPlexMono.txt` | `7e6b2818edbd8f6a01ae80641cc8f16a51080d08fb4e532be3a0b6f74adb07da` |

| Typeface | Shipped face range | Selected-profile role | URL hash |
| --- | --- | --- | --- |
| Public Sans | Normal 400–700 | Interface text and controls | `45ac3f4b61c187a0e3d9e6ba1198df6a` |
| Besley | Normal 400–900 | Titles and headings at 600 | `1bfcd48a3387bd13ad0ccc0ee1ef3407` |
| IBM Plex Mono | Normal 400 | Money, IDs, code, and numeric roles at 400 | `814fe1615d4dbc7bbd92d26a6bda0905` |

The unused Besley italic and IBM Plex Mono 500 faces were intentionally excluded from the minimum package inventory.

## Verification

- Task 1 asset/theme tests: 25 tests, 0 failures.
- Task 2 asset/theme/dashboard tests: 33 tests, 0 failures.
- Task 3 asset/theme tests: 25 tests, 0 failures.
- Final phase quick checks: Core branding 32 tests and Admin navigation/theme/assets/router/dashboard 52 tests, all with 0 failures.
- All copied face and notice digests matched `brandbook-v2`. The built CSS contains the expected profile URLs and 400-weight numeric role; route integration tests verify exact served bytes and MIME.
- Each offline asset build reused the exact cached Tailwind 3.4.17 and esbuild 0.25.3 binaries. An invocation-scoped fail-closed `npx` shim bypassed the unavailable npm cache metadata lookup; it allowed only those two pinned package/version calls and made no network request. A build invocation completed in about 5 seconds including Mix startup.
- The final built CSS SHA-256 is `5c32967400efd7d8cc3d7bba7a3143305a1cef088f8c1a22a1c358d183b88aff`.

## Task Commits

1. `776a3d955` — package Public Sans for the Admin profile.
2. `d87c1f24c` — apply Besley to Admin titles.
3. `ace0057ab` — apply IBM Plex Mono to Admin numeric roles.

## Deviations from Plan

**Rule 3 — Reused exact cached build executables when offline npm metadata lookup failed.** The plan permits only existing pinned tools and prohibits fetching a suspicious package without human verification. Both exact versions were already extracted locally, so a temporary fail-closed shim invoked those binaries under `npm_config_offline=true`. No package fetch, install, version change, or dependency edit occurred.

## Issues Encountered

There are no unresolved implementation issues. Actual served-browser font loading, computed weights, and light/dark rendering remain scheduled for Plan 256-06.

## Next Plan Readiness

All three required typefaces and notices are packaged and served. Plan 256-05 can apply the complete profile palette and update compatibility documentation; Plan 256-06 remains responsible for real-browser loading and visual evidence.

---
*Phase: 256-brand-aligned-admin-shell-navigation*
*Completed: 2026-11-04*

## Self-Check: PASSED

- Summary, six packaged face/notice files, and validation evidence are present.
- All three task commits are ancestors of the current plan head.
- Evaluation scope resolves all three task commits with no missing or out-of-plan files.
