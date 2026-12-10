---
phase: 270-collection-controls-and-results
verified: 2026-12-03
status: passed
score: 3/3 must-haves verified
covered_files:
  - .planning/milestones/v1.73-phases/270-collection-controls-and-results/270-01-PLAN.md
  - .planning/milestones/v1.73-phases/270-collection-controls-and-results/270-01-SUMMARY.md
  - accrue_admin/lib/accrue_admin/components/data_table.ex
  - accrue_admin/lib/accrue_admin/components/filter_chip_bar.ex
  - accrue_admin/lib/accrue_admin/copy.ex
  - accrue_admin/lib/accrue_admin/live/charges_live.ex
  - accrue_admin/lib/accrue_admin/live/connect_accounts_live.ex
  - accrue_admin/lib/accrue_admin/live/coupons_live.ex
  - accrue_admin/lib/accrue_admin/live/customers_live.ex
  - accrue_admin/lib/accrue_admin/live/events_live.ex
  - accrue_admin/lib/accrue_admin/live/invoices_live.ex
  - accrue_admin/lib/accrue_admin/live/promotion_codes_live.ex
  - accrue_admin/lib/accrue_admin/live/subscriptions_live.ex
  - accrue_admin/lib/accrue_admin/live/webhooks_live.ex
  - accrue_admin/priv/static/storybook.css
  - accrue_admin/priv/static/storybook.js
  - accrue_admin/storybook/_support/subscription_collection.ex
  - accrue_admin/test/accrue_admin/dev/subscription_collection_transport_test.exs
  - accrue_admin/test/accrue_admin/live/charges_live_test.exs
  - accrue_admin/test/accrue_admin/live/connect_accounts_live_test.exs
  - accrue_admin/test/accrue_admin/live/coupons_live_test.exs
  - accrue_admin/test/accrue_admin/live/customers_live_test.exs
  - accrue_admin/test/accrue_admin/live/events_live_test.exs
  - accrue_admin/test/accrue_admin/live/invoices_live_test.exs
  - accrue_admin/test/accrue_admin/live/promotion_codes_live_test.exs
  - accrue_admin/test/accrue_admin/live/subscriptions_live_test.exs
  - accrue_admin/test/accrue_admin/live/webhooks_live_test.exs
  - storybook/groups/collection_controls.story.exs
  - storybook/groups/subscriptions_collection.story.exs
  - storybook/pages/audit_events/overview.story.exs
  - storybook/pages/connect/overview.story.exs
  - storybook/pages/coupons/overview.story.exs
  - storybook/pages/customers/overview.story.exs
  - storybook/pages/invoices/overview.story.exs
  - storybook/pages/payments/overview.story.exs
  - storybook/pages/promotion_codes/overview.story.exs
  - storybook/pages/subscriptions/overview.story.exs
  - storybook/pages/webhooks/overview.story.exs
covered_digest: "v4:sha256:ac7007ff528c2566511abbf17ff7c10c2f381ace159f2946e908731dd233c86a"
---

# Collection controls verification

| Acceptance | Evidence |
|---|---|
| Shared controls and ordinary results | Source comparison found all nine list renderers call the shared filter toolbar. Headless Chromium loaded every seeded overview at 1440 and 390 CSS px, found visible rows and exactly one visible results count on each, and found no stat strip. The screen-specific controls and defaults are recorded in the [inventory](../269-admin-pattern-inventory-and-webhook-replay/269-INVENTORY.md#collections). |
| Meaningful collection states | Chromium inspected the connected Subscriptions examples at both widths. First-use empty, filtered-empty, loading, and unavailable each rendered their own content. A partial pagination failure preserved the loaded row. Retrying restored the next row and cleared the error. |
| Scoped counts and filters | The isolated Admin collection and subscription transport test run passed 171 tests. The suite covers the affected list queries, representative count and filter conditions, and scoped results. The Storybook CSS composition check passed before browser review. |

The browser observations cover the selected widths and seeded scenarios. Mounted results come from the isolated Admin test lane. The Phase 272 owner checkpoint remains open.

## Requirements

| Requirement | Plan | Status | Evidence |
|---|---|---|---|
| CONS-03 | 270-01 | Satisfied | The collection checks above cover shared controls, scoped results, and representative recovery states. |
