---
phase: 256-brand-aligned-admin-shell-navigation
plan: "01"
subsystem: ui
tags: [elixir, phoenix, liveview, admin-branding, portal-isolation]

# Dependency graph
requires:
  - phase: 255-audience-jobs-and-journey-priorities
    provides: Audience priorities and ordered Admin journeys for the brand-aligned shell work.
provides:
  - Opt-in Accrue Admin identity profile with key-presence-aware compatibility and normalized config handling.
  - Mounted Admin root profile identity marker and scoped runtime accent declarations.
  - Regression coverage proving existing fallback behavior and Portal host-brand isolation.
affects: [phase-256-plans-02-06, admin-shell, portal-branding]

# Actuals (#2632)
actuals:
  tokens: 5411
  tasks: 2
  commits: 4
commits: 4
plan_head_before: b252a4a874dfc602a5983c6b89b828ff0e9f320e
plan_head_after: 6b8523263139368b25e1fc3edb08132b82ff83e1

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Resolve profile values before legacy defaults and retain explicit-key provenance across validation.
    - Keep Admin identity in the Admin root while Portal presentation reads host branding only.

key-files:
  created:
    - accrue_portal/test/accrue_portal/admin_profile_isolation_test.exs
  modified:
    - accrue/lib/accrue/config.ex
    - accrue/test/accrue/config_branding_test.exs
    - accrue_admin/lib/accrue_admin/brand_plug.ex
    - accrue_admin/lib/accrue_admin/layouts.ex
    - accrue_admin/test/accrue_admin/live/dashboard_live_test.exs
    - accrue_admin/test/accrue_admin/theme_test.exs

key-decisions:
  - "The :accrue Admin profile remains explicitly opt-in; unset and empty configuration retain host-derived defaults."
  - "Profile identity and theme policy remain independent, and Portal identity remains host-owned."

patterns-established:
  - "Use key-presence provenance when profile values and legacy defaults share the same configuration shape."
  - "Verify the Admin profile at the mounted request/render seam and verify Portal isolation through its own package seams."

requirements-completed: [BRD-01, BRD-02]
coverage:
  - id: D1
    description: The opt-in Admin profile resolves through configuration, validation, BrandPlug, session, and mounted root rendering.
    requirement: BRD-01
    verification:
      - kind: integration
        ref: "cd accrue && mix test test/accrue/config_branding_test.exs && cd ../accrue_admin && mix test test/accrue_admin/live/dashboard_live_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: Unset, empty, legacy, profile override, theme, and Portal host-brand compatibility paths are executable regressions.
    requirement: BRD-02
    verification:
      - kind: integration
        ref: "cd accrue && mix test test/accrue/config_branding_test.exs"
        status: pass
      - kind: integration
        ref: "cd accrue_admin && mix test test/accrue_admin/theme_test.exs"
        status: pass
      - kind: integration
        ref: "cd accrue_portal && mix test test/accrue_portal/admin_profile_isolation_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: The visual contrast and font-loading result still needs rendered UI review in a later plan.
    verification: []
    human_judgment: true
    rationale: No static configuration or component test proves font loading or visual contrast in a rendered browser.

# Metrics
duration: 35min
completed: 2026-11-05
status: complete
---

# Phase 256 Plan 01: Brand-Aligned Admin Shell & Navigation Summary

**An explicit `:accrue` Admin profile now reaches the mounted Admin root while preserving host configuration and Portal branding.**

## Performance

- **Duration:** 35 minutes
- **Started:** 2026-11-05T00:55:21Z (Phase 256 execution marker in STATE.md)
- **Completed:** 2026-11-05T01:30:18Z
- **Tasks:** 2/2
- **Files modified:** 7 implementation and test files
- **Focused suite timings:** Task 1 ExUnit times were 0.03s (27 config tests) and 0.4s (6 Dashboard tests). Task 2 ExUnit times were 0.05s (32 config tests), 0.1s (15 theme tests), and 0.05s (1 Portal test). The phase validation command completed in 2.80s wall time with 32 config tests and 39 Admin tests passing.

## Accomplishments

- Added the closed, opt-in `:accrue` Admin profile and resolve its static identity before legacy defaults, while preserving explicit `nil`, empty-string, and other supplied keys through configuration validation.
- Passed profile and provenance metadata through Admin request/session rendering; the profile marker is emitted only for selected profiles, and runtime accent declarations are scoped under `html.accrue-admin`.
- Added mounted Admin acceptance and compatibility regressions, plus Portal tests proving the host name, logo, accent, secondary color, font, asset paths, and shared stylesheet stay host-owned when the Admin profile is selected.

## Task Commits

1. **Task 1: Resolve an opted-in profile into the mounted Recent Activity root**
   - `a71e84ee2` — failing profile-to-root acceptance tests (TDD RED)
   - `a4ff98b43` — corrected the profile normalization fixture and repeated RED evidence
   - `c6cb92efd` — resolved the opted-in Admin identity at the mounted root
2. **Task 2: Exercise both branding paths and Portal isolation** — `6b8523263`

The final planning metadata commit is recorded in the execution completion report.

## Files Created/Modified

- `accrue/lib/accrue/config.ex` — closed profile schema, explicit-key-aware resolution, and normalized key preservation.
- `accrue/test/accrue/config_branding_test.exs` — fallback, legacy, profile, provenance, validation, and normalization cases.
- `accrue_admin/lib/accrue_admin/brand_plug.ex` — passes profile and override provenance into the existing root brand assign.
- `accrue_admin/lib/accrue_admin/layouts.ex` — emits the selected profile marker and scopes runtime accent rules.
- `accrue_admin/test/accrue_admin/live/dashboard_live_test.exs` — verifies the profile at the authorized mounted request/LiveView seam.
- `accrue_admin/test/accrue_admin/theme_test.exs` — covers profile/theme independence, forced policies, root ordering, and escaped host identity.
- `accrue_portal/test/accrue_portal/admin_profile_isolation_test.exs` — verifies Portal session, rendered host brand, and shared asset bytes.

## Decisions Made

- Kept the profile additive and opt-in; `nil` and `[]` retain the host-derived fallback.
- Kept profile identity separate from system/light/dark theme policy and left Portal branding bound to the host `:branding` configuration.

## Deviations from Plan

None — the plan's implementation and test scope were followed. No Portal production code was changed.

## Issues Encountered

- The initial Task 1 fixture did not pass the existing required `repo` option, so it failed before testing profile behavior. The fixture was corrected in a separate test commit, then valid RED evidence was recorded for both target suites and the tracer was implemented.
- The first Portal regression draft referenced an Admin asset module that is not a dependency of the Portal package. The assertion was narrowed to Portal-owned asset paths and Admin-specific path prefixes, preserving the planned Portal-only test boundary.
- An empty logo override remains an empty string in resolved config to preserve key presence; the Admin plug renders it as no logo. The regression now asserts both behaviors at their respective seams.

## User Setup Required

None — no external service configuration is required.

## Next Phase Readiness

The configuration-to-mounted-root architecture proof and compatibility coverage are ready for the remaining Phase 256 plans. Rendered font loading and visual contrast remain human-review evidence for a later UI plan.

---
*Phase: 256-brand-aligned-admin-shell-navigation*
*Plan: 01*
*Completed: 2026-11-05*

## Self-Check: PASSED

- Summary file exists at the expected phase path.
- All four task commits are ancestors of the current HEAD.
