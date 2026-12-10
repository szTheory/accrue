---
phase: 257-customer-subscription-investigation-experience
plan: "02"
subsystem: ui
tags: [phoenix, liveview, subscription, copy, scoped-navigation]

# Dependency graph
requires:
  - phase: 257-customer-subscription-investigation-experience
    provides: "Shared customer-first investigation page and validated peer navigation from plan 257-01."
provides:
  - "Answer-first subscription identity, ownership, recurring amount and stored evidence."
  - "Object-owned, distinct confirmed, pending, failed and unconfirmed action-result messages."
  - "Mounted subscription action evidence for inert dismissals, pending results, uncertain timeouts and scoped recovery."
affects: [subscription-investigation, customer-investigation, billing-support]

# Actuals (#2632)
actuals:
  tokens: 7187
  tasks: 2
  commits: 5

plan_head_before: c3923e609d5f6a64a3d786f62bb5d80b53e4ec9a
plan_head_after: 1f521280b4b6d080bdfbb670fc58ddf16c3bd9b3

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Subscription facts lead with scope, billed identity and exact local/provider identifiers before lifecycle detail."
    - "Copy.Subscription owns all four provider action result states; SubscriptionLive retains its public delegating wrapper."
    - "Customer-origin peer links preserve the selected tab without nesting a default return destination."

key-files:
  created: []
  modified:
    - accrue_admin/lib/accrue_admin/live/subscription_live.ex
    - accrue_admin/lib/accrue_admin/copy/subscription.ex
    - accrue_admin/lib/accrue_admin/live/customer_live.ex
    - accrue_admin/test/accrue_admin/components/subscription_area_test.exs
    - accrue_admin/test/accrue_admin/dev/subscription_page_slice_test.exs
    - accrue_admin/test/accrue_admin/dev/subscription_story_slice_test.exs
    - accrue_admin/test/accrue_admin/dev/subscription_action_copy_test.exs
    - accrue_admin/test/accrue_admin/live/subscription_journey_test.exs

key-decisions:
  - "Keep exact provider state and local-recorded/provider-created times separate; unavailable evidence remains explicit."
  - "Route every action outcome through the subscription copy owner while preserving the callable LiveView wrapper."
  - "Keep a timeout unconfirmed, link to activity for the exact subscription and active scope, and block another action until reconciliation."

requirements-completed: [JRN-02, UI-01, COPY-01]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "The subscription summary identifies authorization scope, billed customer and owner, exact subscription, recurring amount, stored provider status and evidence before secondary detail."
    requirement: UI-01
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/components/subscription_area_test.exs#answer-first facts distinguish scope, billed owner, subscription amount and stored evidence"
        status: pass
      - kind: other
        ref: "MIX_ENV=test mix run --no-start test/accrue_admin/dev/subscription_page_slice_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Confirmed, pending, failed and unconfirmed outcomes use distinct subscription copy; pending and uncertain states link to scoped activity, and timeout cannot dispatch a second action."
    requirement: COPY-01
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/dev/subscription_action_copy_test.exs#phase 257 result copy distinguishes confirmed, pending, failed and unconfirmed actions"
        status: pass
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/live/subscription_journey_test.exs#provider-required action remains pending with its scoped activity link"
        status: pass
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/live/subscription_journey_test.exs#provider timeout stays unconfirmed and scoped activity is the only recovery path"
        status: pass
    human_judgment: false
  - id: D3
    description: "Review dismissal, step-up dismissal, refreshed target and actor/scope checks retain the existing authority sequence and prevent unintended provider effects."
    requirement: JRN-02
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/live/subscription_journey_test.exs#scoped list to reviewed cancellation returns with filters after two inert dismissals"
        status: pass
      - kind: integration
        ref: "mix test test/accrue_admin/live/subscription_live_test.exs"
        status: pass
    human_judgment: false

# Metrics
duration: 24min
completed: 2026-11-05
status: complete
---

# Phase 257 Plan 02: Subscription Identity, Evidence and Outcomes

**Subscription detail now leads with exact customer and subscription facts, and action results clearly distinguish confirmed changes from pending, failed and uncertain outcomes.**

## Performance

- **Duration:** 24 min
- **Started:** 2026-11-05T17:14:07Z
- **Completed:** 2026-11-05T17:37:52Z
- **Tasks:** 2
- **Files modified:** 8

## Accomplishments

- Reordered the shared subscription composition around active authorization scope, billed customer and owner, local/provider IDs, exact stored provider state, qualified recurring amount and source-specific timestamps.
- Added subscription-owned messages for confirmed, pending, failed and unconfirmed actions while keeping `SubscriptionLive.action_result_message/1` callable.
- Proved review dismissals are inert, provider-required actions stay pending, and a timeout leads to exact scoped activity without another provider dispatch.
- Fixed customer-origin subscription links so the selected customer tab is preserved without adding a nested default return path.

## Task Commits

1. **Task 1: Order subscription identity, money and evidence before secondary detail** — `c3c9c2ddb`
2. **Task 2: Keep supported reviews and every outcome truthful** — `613553672`

**Follow-up commits:** customer return regression `115627b21`; pending-copy contract `2e8a56809`; mounted provider-pending coverage `1f521280b`.

## Verification

- `MIX_ENV=test mix run --no-start test/accrue_admin/components/subscription_area_test.exs` — 11 tests passed.
- `MIX_ENV=test mix run --no-start test/accrue_admin/dev/subscription_page_slice_test.exs` — 7 tests passed; Repo stayed stopped.
- `MIX_ENV=test mix run --no-start test/accrue_admin/dev/subscription_story_slice_test.exs` — 5 tests passed; Repo stayed stopped.
- `mix test test/accrue_admin/live/subscription_journey_test.exs test/accrue_admin/dev/subscription_action_copy_test.exs` — 11 tests passed.
- `mix test test/accrue_admin/live/subscription_live_test.exs` — 45 tests passed.
- `mix test test/accrue_admin/live/subscription_live_test.exs:223` — customer-origin return contract passed.
- `mix test test/accrue_admin/live/customer_live_test.exs:228 test/accrue_admin/live/customer_live_test.exs:480` — 2 tests passed.
- `git diff --check` — clean.

The database-free Storybook slice must run through `MIX_ENV=test mix run --no-start`; a normal `mix test` starts the Repo and intentionally fails that lane's no-Repo guard.

## Deviations from Plan

### Auto-fixed issues

1. Updating the production summary order made the existing DB-free subscription Storybook contract stale. Its expected labels/order were updated in the task 1 commit, preserving its static proof.
2. Running the complete subscription LiveView suite exposed a customer-origin link with a nested default `return_to`. `CustomerLive` now builds a tab-only fallback for direct customer detail while list-origin links continue to use the validated list destination. The focused navigation owners and the full subscription suite pass after the fix.
3. Moving pending wording into `Copy.Subscription` changed the phrase asserted by the static page slice; that assertion now checks the revised pending state.
4. Added a mounted test for the supported provider-required-action result so pending behavior is covered through the actual LiveView action path.

**Total deviations:** 3 correctness/contract fixes and 1 additional mounted coverage case. **Impact:** no routes, schemas, provider operations, authorization policy or dependencies changed.

## Issues Encountered

- The initial full subscription run found one failing customer-tab return assertion and 44 passing tests. After correcting the nested return path, the same 45-test owner passed.
- The first focused pending-result test used a menu item that the current page does not expose for plan changes. Dispatching the existing `open_action_drawer` event for that supported action exercised the intended flow and passed without changing product behavior.

## User Setup Required

None — no external service configuration is required.

## Next Phase Readiness

Plan 257-02 is complete. Plan 257-03 can proceed in wave 2 with its separate charge/payment owners. The customer-first workflow's suitability for real support and billing staff remains a human judgment item from plan 257-01; repository tests do not establish adopter fit or live-provider outcomes.

---
*Phase: 257-customer-subscription-investigation-experience*
*Completed: 2026-11-05*
