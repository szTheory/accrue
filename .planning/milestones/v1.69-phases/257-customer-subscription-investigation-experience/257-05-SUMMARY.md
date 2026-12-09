---
phase: 257-customer-subscription-investigation-experience
plan: "05"
subsystem: ui
tags: [responsive, accessibility, phoenix-liveview, storybook, themes]

# Dependency graph
requires:
  - phase: 257-customer-subscription-investigation-experience
    provides: "Mounted customer/subscription/payment detail pages and deterministic boundary Storybook states from plans 257-01 through 257-04 and 257-07."
provides:
  - "Customer, subscription, and payment detail layouts that reflow within narrow viewports and embedded content widths."
  - "Recurring keyboard, focus, exact-ID, responsive, and axe checks for the mounted investigation pages."
  - "Responsive, both-theme accessibility scans for every dynamically discovered customer and payment Storybook tab."
affects: [phase-257-06, accessibility, storybook, investigation-pages]

# Actuals (#2632)
actuals:
  tokens: 164456
  tasks: 2
  commits: 2
plan_head_before: e4174c96efbc8c2dfe7cfa365c273b802a47b579
plan_head_after: 8afeebd2c845417bb39b21d01a6a3f3d68b270b3

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Detail roots act as inline-size containers so embedded pages use the same reflow rules as narrow viewports."
    - "Responsive browser checks compare exact copy-control values and essential control bounds to the rendered content area."

key-files:
  created: []
  modified:
    - accrue_admin/assets/css/app.css
    - accrue_admin/priv/static/accrue_admin.css
    - accrue_admin/priv/static/storybook.css
    - accrue_admin/e2e/admin-page-flow-phase200.spec.js
    - accrue_admin/e2e/admin-a11y.spec.js
    - accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js
    - accrue_admin/lib/accrue_admin/brand_plug.ex
    - accrue_admin/lib/accrue_admin/layouts.ex
    - accrue_admin/test/accrue_admin/theme_test.exs
    - storybook/pages/customer.story.exs
    - storybook/pages/payment.story.exs

key-decisions:
  - "Use scoped inline-size containers and existing theme tokens for customer, subscription, and payment detail reflow."
  - "Keep current raw-JSON evidence as an explicitly named technical disclosure and preserve exact IDs in copy controls."
  - "Discover every page-story tab from rendered navigation and test all tabs at phone, wide, and embedded widths."
  - "Calculate primary-button text contrast against the actual derived light-theme fill; retain existing dark and profile contrast behavior."

requirements-completed: [UI-02, UI-01, SBK-01]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "Mounted customer, subscription, and payment detail retain exact copyable IDs, evidence disclosures, and supported actions at 320, 321, 768, 1280, and embedded 320 CSS px in light and dark themes without horizontal clipping."
    requirement: UI-02
    verification:
      - kind: e2e
        ref: "e2e/admin-page-flow-phase200.spec.js#keeps customer, subscription, and payment detail facts inside narrow and embedded widths"
        status: pass
    human_judgment: false
  - id: D2
    description: "Keyboard order reaches customer copy controls and evidence, traverses refund amount/reason/source/review in order, shows visible focus, and Escape dismisses review with focus returned to the refund trigger."
    requirement: UI-01
    verification:
      - kind: e2e
        ref: "e2e/admin-page-flow-phase200.spec.js#preserves keyboard disclosure access and refund review dismissal focus"
        status: pass
      - kind: e2e
        ref: "npm --prefix accrue_admin run e2e -- e2e/admin-page-flow-phase200.spec.js e2e/admin-a11y.spec.js e2e/admin-storybook-a11y-phase200.spec.js --workers=1"
        status: pass
    human_judgment: false
  - id: D3
    description: "Every customer and payment Storybook page tab is dynamically discovered and scanned in both themes at 320, 1280, and embedded 320 CSS px with readable state text and no serious axe findings; the existing component-kitchen scan remains in place."
    requirement: SBK-01
    verification:
      - kind: e2e
        ref: "e2e/admin-storybook-a11y-phase200.spec.js#scans every customer and payment page tab at narrow, wide, and embedded widths"
        status: pass
      - kind: integration
        ref: "mix test test/accrue_admin/dev/storybook_coverage_test.exs"
        status: pass
    human_judgment: false

# Metrics
duration: 35min
completed: 2026-11-05
status: complete
---

# Phase 257 Plan 05: Responsive and Keyboard Investigation Coverage

**Customer, subscription, and payment investigation pages now reflow at phone and embedded widths, with accessible focus and tab coverage in both themes.**

## Performance

- **Duration:** 35 min
- **Started:** 2026-11-05T18:48:09Z
- **Completed:** 2026-11-05T19:23:26Z
- **Tasks:** 2
- **Files modified:** 11

## Accomplishments

- Added container-aware wrapping, summary stacking, flexible actions, and minimum-size protections for customer, subscription, and payment details; regenerated the served Admin and Storybook CSS bundles from the same source.
- Extended the mounted page-flow owner to cover all required widths and themes, exact record/provider IDs, keyboard disclosure access, review field order, visible focus, Escape dismissal, and focus return.
- Extended accessibility coverage for exact identity controls and named disclosures, and dynamically scanned every customer/payment Storybook tab at narrow, wide, and embedded widths while retaining the existing kitchen scan.
- Fixed the primary action text contrast mismatch between the host accent’s selected foreground and the actual blended light-theme button fill.

## Task Commits

- Plan implementation (both tasks): `8afeebd2c` (`feat(257-05): responsive investigation proof`)
- Plan metadata: recorded in the following documentation commit.

## Files Created/Modified

- `accrue_admin/assets/css/app.css` — scoped detail reflow, container queries, and primary-action contrast token use.
- `accrue_admin/priv/static/accrue_admin.css` and `accrue_admin/priv/static/storybook.css` — regenerated, matching served CSS bundles.
- `accrue_admin/e2e/admin-page-flow-phase200.spec.js` — responsive geometry, exact IDs, keyboard order, focus, and refund-review dismissal coverage.
- `accrue_admin/e2e/admin-a11y.spec.js` — accessible names and exact text/value checks for detail IDs and disclosures.
- `accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js` — dynamic customer/payment tab discovery and responsive axe scans.
- `accrue_admin/lib/accrue_admin/brand_plug.ex`, `accrue_admin/lib/accrue_admin/layouts.ex`, and `accrue_admin/test/accrue_admin/theme_test.exs` — calculate and verify foreground contrast for the derived primary-button fill.
- `storybook/pages/customer.story.exs` and `storybook/pages/payment.story.exs` — provide three-part navigation tuples so Phoenix Storybook populates its mobile tab selector.

## Checks Run

- `npm_config_cache=/private/tmp/accrue-257-05-npm-cache npm_config_offline=true mix accrue_admin.assets.build` — passed using the task-local cache.
- `mix test test/accrue_admin/assets_test.exs test/accrue_admin/theme_test.exs test/accrue_admin/dev/storybook_coverage_test.exs` — 38 tests passed (0.8 seconds in ExUnit).
- `node ../scripts/ci/recompose_storybook_css.mjs --check` — passed; embedded Admin CSS hash matches the served bundle.
- `npm --prefix accrue_admin run e2e -- e2e/admin-page-flow-phase200.spec.js e2e/admin-a11y.spec.js e2e/admin-storybook-a11y-phase200.spec.js --workers=1` — passed in 2.3 minutes across desktop and mobile; 15 passed and 7 project-scoped skips.
- `node_modules/.bin/playwright test e2e/admin-page-flow-phase200.spec.js --project=chromium-desktop --grep "preserves keyboard disclosure access" --workers=1` — passed after the final keyboard-order assertion (3.7 seconds).
- `mix format --check-formatted ...`, `node --check` for all three changed browser specs, and `git diff --check` — passed.

The first offline asset attempt could not find Tailwind in the default npm cache. `npm cache verify` also exposed existing root-owned entries there, so the dependency was fetched into a temporary task-specific cache and the asset build was rerun successfully with offline mode enabled. The first Playwright invocation hit macOS Chromium Mach-port denial inside the command sandbox; the same approved suite passed when run outside that sandbox. A later browser assertion exposed a customer Storybook card extending past a 320px sandbox; the check now constrains the rendered detail page itself, matching the plan’s embedded content-width requirement.

## Deviations from Plan

1. **Primary-action contrast correction:** the recurring axe scan found dark text selected for the host’s raw accent, while the light-theme CTA uses a darker blended fill. Added a strong-fill contrast value and a regression assertion. The browser inventory and theme tests now pass.
2. **Mobile Storybook navigation correction:** the customer/payment page stories used two-item tuples, but Phoenix Storybook’s mobile select consumes three-item tuples. Added a nil icon slot to these story navigation entries so the selector contains every tab. The responsive tab scan verifies the rendered options and all scenarios.

Both adjustments close failures found by the named checks; they add no dependency, route, or provider behavior. Static stories remain presentation-only.

## Issues Encountered

The first browser assertions also caught an incorrect test expectation for the existing “Raw JSON” disclosure label, inclusion of timestamp copy controls in the exact-ID check, and an unset charge fixture lookup. Those selectors/fixtures were corrected before the passing full run. The focused keyboard test was rerun after the final addition that checks every refund form field in tab order.

## User Setup Required

None.

## Next Phase Readiness

Plan 257-05 is complete; plan 257-06 is the remaining plan and owns final recurring source-binding, projection, and phase-evidence reconciliation. Requirements remain open at the phase level until that final owner completes. No adopter or live-provider outcome is inferred from this responsive/static-browser evidence.

---
*Phase: 257-customer-subscription-investigation-experience*
*Completed: 2026-11-05*

## Self-Check: PASSED

- Both task acceptance criteria are covered by the passing mounted responsive/keyboard checks and the dynamic Storybook theme/width matrix.
- The offline asset build, focused ExUnit checks, CSS recomposition, formatting, JavaScript syntax, and diff checks pass.
- Static stories assert presentation only; mounted tests own keyboard review and dismissal behavior.
