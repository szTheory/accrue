---
phase: 257-customer-subscription-investigation-experience
plan: "04"
subsystem: ui
tags: [phoenix, liveview, subscription, storybook, manifest, copy]

# Dependency graph
requires:
  - phase: 257-customer-subscription-investigation-experience
    provides: "The existing unconfirmed subscription result and shared production page from plans 257-02 and 257-03."
provides:
  - "A result_unconfirmed subscription Storybook tab mapped to the existing production result message and scoped activity link."
  - "An exact ten-entry whole-page inventory and refreshed Phase 252/253 generated evidence."
affects: [subscription-investigation, storybook-manifests, phase-257-05, phase-257-06]

# Actuals (#2632)
actuals:
  tokens: 22704
  tasks: 2
  commits: 2

plan_head_before: efb8b92264691d41cc427f73343afc1242a39bc1
plan_head_after: 6e3cfd1cd7e5c8c5c19dacab03f6ad9e5cc52237

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Uncertain static stories reuse the production result assign and recovery path rather than introducing presentation-only result behavior."
    - "Compiled page IDs, caller-map keys, source digests, and generated curation data stay synchronized from their existing owners."

key-files:
  created: []
  modified:
    - accrue_admin/storybook/_support/subscription_page_scenarios.ex
    - storybook/pages/subscription.story.exs
    - accrue_admin/test/accrue_admin/dev/subscription_page_slice_test.exs
    - accrue_admin/storybook/_support/subscription_compositions_manifest.ex
    - accrue_admin/storybook/_support/subscription_manifest.ex
    - accrue_admin/test/accrue_admin/dev/subscription_compositions_manifest_test.exs
    - accrue_admin/test/accrue_admin/dev/subscription_manifest_test.exs
    - accrue_admin/e2e/phase253-cell-universe.js
    - storybook/phase252-manifest.json
    - accrue_admin/storybook/subscription-curation.json
    - guides/subscription-story-coverage.md

key-decisions:
  - "Represent outcome uncertainty with the existing :unconfirmed runtime message and scoped activity recovery."
  - "Keep the new page tab explicitly static and attribution-validated; its tests establish presentation behavior only."
  - "Regenerate current inventories and curation data from their existing owners while preserving the pinned historical baseline and kitchen evidence."

# Requirements are shared with plan 257-07; the tracker stays open until all owners finish.
requirements-completed: [SBK-01, COPY-01, UI-01]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "The unconfirmed subscription tab renders the existing production warning, announces it as a polite status, links to scoped activity, preserves the target, owner and return path, exposes no action control inside the result, and retains static attribution."
    requirement: SBK-01
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/dev/subscription_page_slice_test.exs#the compiled page story declares supported review and result snapshots"
        status: pass
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/dev/subscription_page_slice_test.exs#review, step-up, dispatch and results retain production copy and safe status semantics"
        status: pass
    human_judgment: false
  - id: D2
    description: "The exact compiled inventories include result_unconfirmed with current source digests and current-run transport provenance, while the historical curation baseline remains fixed."
    requirement: COPY-01
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/dev/subscription_compositions_manifest_test.exs#compiled whole-page story declares every direct production-rendered variation"
        status: pass
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/dev/subscription_manifest_test.exs#compiled subscription story discovers each real retained variation with stable routes and source digests"
        status: pass
      - kind: integration
        ref: "mix test test/accrue_admin/dev/subscription_collection_transport_test.exs"
        status: pass
    human_judgment: false

duration: 12min
completed: 2026-11-05
status: complete
---

# Phase 257 Plan 04: Subscription Outcome Uncertainty in Storybook

**The subscription Storybook now exposes the existing outcome-not-confirmed result with scoped activity recovery and a refreshed exact inventory.**

## Performance

- **Duration:** 12 min
- **Started:** 2026-11-05T18:08:34Z
- **Completed:** 2026-11-05T18:20:55Z
- **Tasks:** 2
- **Files modified:** 11

## Accomplishments

- Added `result_unconfirmed` as a whole-page story tab using `put_result(page, :unconfirmed)` and the existing `SubscriptionLive.action_result_message/1` owner.
- Verified the uncertain result status, exact production message, scoped activity target, owner scope, subscription target, return path, no-retry wording, and static-only attribution.
- Expanded the exact compiled page inventory to ten entries, refreshed both generated manifests and curation data, and added the state to the Phase 253 browser-cell universe.

## Task Commits

1. **Task 1: Expose the subscription outcome-not-confirmed branch in Storybook** — `dfa277bf6`
2. **Task 2: Regenerate exact subscription manifests after the story change** — `6e3cfd1cd`

## Verification

- `MIX_ENV=test mix run --no-start test/accrue_admin/dev/subscription_page_slice_test.exs` — 7 tests passed.
- `mix test test/accrue_admin/dev/subscription_collection_transport_test.exs` — 6 tests passed; wrote current-run transport provenance.
- `MIX_ENV=test mix run --no-start test/accrue_admin/dev/subscription_manifest_test.exs` — 29 tests passed.
- `MIX_ENV=test mix run --no-start test/accrue_admin/dev/subscription_compositions_manifest_test.exs` — 9 tests passed.
- `git diff --check` — clean.

The DB-free page test first failed because the new tab did not yet exist, then passed after the scenario and story updates. The refreshed manifest tests check exact identities and current digests. They do not establish adopter fit or live-provider outcomes.

## Deviations from Plan

The exact Phase 253 page-key list is also pinned in `SubscriptionManifest`; adding only the new key there was required for the caller-map reconciliation. Its current derived curation ledger and generated coverage guide were refreshed through their existing owners. The pinned historical baseline and kitchen evidence remain unchanged.

**Total deviations:** 1 supporting inventory update. **Impact:** required to keep current compiled output, caller-map expectations, and generated source digests consistent.

## Issues Encountered

The first `mix run --no-start` manifest-generation attempt stopped because Localize was not started, while fixture money formatting uses it. Starting Localize explicitly before calling the existing writers resolved the issue. An initial manifest-test run also identified the stale derived curation ledger and missing caller-map key; both were refreshed and the named owners passed.

## User Setup Required

None.

## Next Phase Readiness

Plan 257-07 is ready in the same wave. Requirements SBK-01, COPY-01 and UI-01 remain open until that plan finishes. Source-probe assumptions and descriptor-less prohibitions remain unresolved; static story evidence does not establish adopter or live-provider outcomes.

---
*Phase: 257-customer-subscription-investigation-experience*
*Completed: 2026-11-05*
