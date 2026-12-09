---
phase: 257-customer-subscription-investigation-experience
plan: "01"
subsystem: ui
tags: [phoenix, liveview, customer-support, storybook, scoped-navigation]

# Dependency graph
requires: []
provides:
  - "A reusable production customer investigation page rendered by CustomerLive and Storybook."
  - "A deterministic, attributed customer Storybook fixture with no Repo or provider calls."
  - "Mounted evidence for exact customer-to-peer navigation, the existing subscription action flow, and safe returns."
affects: [customer-investigation, subscription-investigation, billing-support]

# Actuals (#2632)
actuals:
  tokens: 8327
  tasks: 2
  commits: 2

plan_head_before: fd652b481eca72956db9d834fd5f4b1042dc1370
plan_head_after: 933a27c14c6c94dbce82feacd96ebb5c57146a48
commits: 2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Storybook renders the same public page function used by the routed LiveView."
    - "Customer peer links preserve validated return context and rebuild URLs under the active OwnerScope."
    - "Static support facts use a strict allowlist and explicit attribution, separate from mounted effects."

key-files:
  created:
    - accrue_admin/storybook/_support/customer_page_scenarios.ex
    - storybook/pages/customer.story.exs
  modified:
    - accrue_admin/lib/accrue_admin/live/customer_live.ex
    - accrue_admin/test/accrue_admin/live/subscription_journey_test.exs
    - accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs
    - accrue_admin/test/accrue_admin/live/customer_live_test.exs
    - accrue_admin/test/accrue_admin/scoped_path_test.exs

key-decisions:
  - "Keep the existing ScopedPath return allowlist; list-origin peer links use its validated destination, while direct detail links preserve the selected customer tab."
  - "Display active authorization scope, signed-in Admin, billed owner, local customer ID, and processor customer ID as separate facts."
  - "Keep tax and entitlement evidence explicitly unavailable in the deterministic story fixture instead of inventing customer outcomes."

requirements-completed: ["JRN-02", "UI-01", "SBK-01", "COPY-01"]

coverage:
  - id: D1
    description: "The customer Storybook page renders the same production composition as CustomerLive.render/1 using deterministic static facts."
    requirement: SBK-01
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs#customer page story renders the production customer composition with bounded static facts"
        status: pass
    human_judgment: false
  - id: D2
    description: "An operator can follow the mounted customer-first subscription path through review, step-up, one scripted provider effect, result, and filtered-list return."
    requirement: JRN-02
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/live/subscription_journey_test.exs#customer-first investigation returns through the exact customer and filtered list"
        status: pass
    human_judgment: false
  - id: D3
    description: "Subscription, invoice, and payment links select exact records under the active organization and return to the validated customer tab or filtered customer list."
    requirement: JRN-02
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/live/customer_live_test.exs#single peer links select the exact scoped record and return to the filtered customer list"
        status: pass
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/scoped_path_test.exs#customer peer return keeps only the matching tab and reapplies current owner"
        status: pass
    human_judgment: false
  - id: D4
    description: "Empty peer collections preserve the customer and active scope; equal labels with equal timestamps preserve distinct IDs and incumbent ordering."
    requirement: UI-01
    verification:
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/live/customer_live_test.exs#empty peer collections keep the scoped customer and selected tab"
        status: pass
      - kind: integration
        ref: "accrue_admin/test/accrue_admin/live/customer_live_test.exs#equal-label peer rows retain exact IDs and incumbent timestamp then ID order"
        status: pass
    human_judgment: false
  - id: D5
    description: "The customer-first hierarchy is suitable for real support and billing investigation workflows."
    requirement: JRN-02
    verification: []
    human_judgment: true
    rationale: "Automated checks establish the rendered facts and navigation behavior, but no adopter observation or support workflow evidence was gathered."

# Metrics
duration: 25min
completed: 2026-11-05
status: complete
---

# Phase 257 Plan 01: Customer-First Investigation Summary

**CustomerLive now renders a shared customer-first investigation page with deterministic Storybook coverage and scoped peer navigation.**

## Performance

- **Duration:** 25 min
- **Started:** 2026-11-05T16:43:37Z
- **Completed:** 2026-11-05T17:08:39Z
- **Tasks:** 2
- **Files modified:** 7

## Accomplishments

- Extracted `CustomerLive.customer_page/1` and made the routed render and customer Storybook use the same production markup.
- Added a deterministic, strictly attributed Storybook scenario that does not query the Repo or call a provider.
- Proved the mounted customer-to-subscription action and return flow, plus exact subscription, invoice, and payment links under organization scope.
- Added empty-state, duplicate-label ordering, and hostile return-context tests while retaining the existing `ScopedPath` allowlist.

## Task Commits

Each task was committed atomically:

1. **Task 1: Share and prove one real customer-to-subscription investigation** - `1deb0671d` (feat)
2. **Task 2: Retain scoped peer records and safe explicit return in adversarial navigation** - `933a27c14` (test)

**Plan metadata:** recorded in this summary.

## Files Created/Modified

- `accrue_admin/lib/accrue_admin/live/customer_live.ex` - Shared customer composition, distinct identity and scope facts, actor attribution, and safe peer return paths.
- `accrue_admin/storybook/_support/customer_page_scenarios.ex` - Deterministic static customer facts with strict attribution validation.
- `storybook/pages/customer.story.exs` - Canonical customer Storybook page backed by the production renderer.
- `accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs` - Story and routed renderer equality coverage.
- `accrue_admin/test/accrue_admin/live/subscription_journey_test.exs` - Mounted customer-first action and filtered-list return proof.
- `accrue_admin/test/accrue_admin/live/customer_live_test.exs` - Empty, single, duplicate-label, exact-link, and selected-tab return coverage.
- `accrue_admin/test/accrue_admin/scoped_path_test.exs` - Hostile customer return fields are discarded and current organization scope is reapplied.

## Decisions Made

- Preserved the current return allowlist. List-origin peer links use the validated list path; direct customer detail entry returns to its selected customer tab.
- Kept active authorization scope, current Admin, billed owner, local customer record ID, and processor customer ID visibly distinct.
- Left unsupported tax and entitlement claims explicitly unavailable in static fixture data.

## Deviations from Plan

None. No route, schema, capability, provider action, or authorization-policy changes were introduced.

## Issues Encountered

- The existing customer fixture helper performed a Repo lookup. The Storybook scenario now builds its ownership row from the already available subscription and customer facts, keeping the fixture provider- and Repo-free.
- The customer-detail return allowlist intentionally drops nested return parameters. List-origin navigation now carries the already validated list destination directly to peer records; the allowlist itself remains unchanged.
- Adversarial tests exposed a stale ordering assertion that searched for the old generic “Owner” label. It now checks the distinct scope, current Admin, and billed-owner facts in their rendered order.

## User Setup Required

None - no external service configuration is required.

## Next Phase Readiness

- Plan 257-01 is complete and its mounted/static evidence is ready for the next dependency wave.
- Automated checks prove UI composition and navigation behavior. They do not establish adopter preference or live-provider outcomes; the customer-first workflow fit remains a human judgment item.

---
*Phase: 257-customer-subscription-investigation-experience*
*Completed: 2026-11-05*
