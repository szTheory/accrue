---
phase: 267-invoice-detail-explanation-and-filtered-return
verified: 2026-11-29
status: passed
score: 3/3 must-haves verified
covered_files:
  - .planning/milestones/v1.72-phases/267-invoice-detail-explanation-and-filtered-return/267-01-PLAN.md
  - .planning/milestones/v1.72-phases/267-invoice-detail-explanation-and-filtered-return/267-01-SUMMARY.md
  - .planning/milestones/v1.72-phases/267-invoice-detail-explanation-and-filtered-return/evidence/invoice-detail-after-1280x900-light.json
  - .planning/milestones/v1.72-phases/267-invoice-detail-explanation-and-filtered-return/evidence/invoice-detail-after-1280x900-light.png
  - .planning/milestones/v1.72-phases/267-invoice-detail-explanation-and-filtered-return/evidence/invoice-detail-before-1280x900-light.json
  - .planning/milestones/v1.72-phases/267-invoice-detail-explanation-and-filtered-return/evidence/invoice-detail-before-1280x900-light.png
  - .planning/milestones/v1.72-phases/267-invoice-detail-explanation-and-filtered-return/evidence/invoice-detail-reviewed-1280x900-light.json
  - .planning/milestones/v1.72-phases/267-invoice-detail-explanation-and-filtered-return/evidence/invoice-detail-reviewed-1280x900-light.png
  - .planning/milestones/v1.72-phases/268-seeded-storybook-review-and-next-admin-priority/evidence/invoice-detail-hierarchy-20261129/invoice-detail-after-1440x1000-dark.png
  - .planning/milestones/v1.72-phases/268-seeded-storybook-review-and-next-admin-priority/evidence/invoice-detail-hierarchy-20261129/invoice-detail-before-1440x1000-dark.png
  - .planning/milestones/v1.72-phases/268-seeded-storybook-review-and-next-admin-priority/evidence/invoice-detail-hierarchy-20261129/manifest.json
  - .planning/milestones/v1.72-phases/268-seeded-storybook-review-and-next-admin-priority/evidence/owner-invoice-20261129/manifest.json
  - accrue_admin/assets/css/app.css
  - accrue_admin/e2e/admin-billing-detail-phase25713.spec.js
  - accrue_admin/e2e/admin-handoffs-phase264.spec.js
  - accrue_admin/e2e/admin-invoice-investigation-phase267.spec.js
  - accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js
  - accrue_admin/lib/accrue_admin/components/dropdown_menu.ex
  - accrue_admin/lib/accrue_admin/copy/invoice.ex
  - accrue_admin/lib/accrue_admin/dev/admin_catalog/billing_records.ex
  - accrue_admin/lib/accrue_admin/live/invoice_live.ex
  - accrue_admin/lib/accrue_admin/live/invoices_live.ex
  - accrue_admin/priv/static/accrue_admin.css
  - accrue_admin/priv/static/storybook.css
  - accrue_admin/storybook/_support/admin_catalog_billing_records_scenarios.ex
  - accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs
  - accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs
  - accrue_admin/test/accrue_admin/live/invoice_live_test.exs
  - accrue_admin/test/support/admin_catalog_test_fixtures.ex
  - storybook/flows/billing_records.story.exs
  - storybook/pages/billing_records.story.exs
covered_digest: "v4:sha256:5bafd84dfd5b63e2bf081df56f912858f362abf9d6af00fcf0b68738919f619f"
---

# Verification

| Acceptance | Evidence |
|---|---|
| Explain the recorded balance and collection facts | The focused Chromium check failed at the original summary order and passed after the changes. It confirms balance-first order, Auto-charge without a due date, unknown collection cause, separate partial-payment amounts and date, missing due date, and visible tax recovery. The stress record remains escaped and within the narrow specimen. |
| Distinguish uncertainty from an empty history and retain controls | Chromium exercised keyboard disclosure and both inert primary and overflow controls. The partial record's source-scoped read returns no events, and the default preview says the history was not loaded. Mounted Invoice/Invoices and adjacent Payment suites confirm unchanged actions, lazy reads and authorization. |
| Open the right record and restore scope/filter | Chromium opens exact INV-2026-0042 and returns to the current three-result queue with org and status=open recorded in both source URLs. The existing mounted and static evidence covers supported queries and scope rejection. The earlier handoff test uses this same current seeded filter and still passes. |

The matched screenshots show the ordinary invoice summary at 1280×900 Light, 100% zoom. The before and final capture metadata identify the same route and region. Chromium dispositions below the visible capture use the DOM and interaction checks. Individual partial-payment dates, provider state and operator comprehension remain unmeasured.

## Recheck after owner feedback

Phase 268 updated the invoice queue badge, detail wording and fixture. The refreshed isolated Chromium handoff and invoice checks passed. The final mounted Invoice, Invoices and affected Storybook suites passed. The earlier images retain their original source identity. The current queue has its own matched before and after captures. [Owner feedback and verification](../268-seeded-storybook-review-and-next-admin-priority/268-OWNER-REVIEW.md)

The subsequent copy-only correction removed the generic Storybook description and clarified the invoice instructions. The refreshed seeded invoice and payment routes returned successfully. The invoice scenario and return link remain present.

### Individual invoice hierarchy recheck

The follow-up grouped the balance and collection facts, made line items and tax recovery visible, and moved supporting records into visible disclosures. Focused Chromium and mounted evidence passed against the revised layout. Later copy and layout captures preserve their own immutable source identities. [Current verification and comparison](../268-seeded-storybook-review-and-next-admin-priority/268-OWNER-REVIEW.md#individual-invoice-hierarchy-follow-up)
