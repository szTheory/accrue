---
phase: 260-confirmed-cross-flow-fixes
verified: "2026-11-21T14:29:31.983Z"
status: passed
score: 3/3
covered_files:
  - .planning/milestones/v1.70-phases/260-confirmed-cross-flow-fixes/260-01-PLAN.md
  - .planning/milestones/v1.70-phases/260-confirmed-cross-flow-fixes/260-01-SUMMARY.md
  - .planning/milestones/v1.70-phases/260-confirmed-cross-flow-fixes/260-DISPOSITIONS.md
  - .planning/milestones/v1.70-phases/260-confirmed-cross-flow-fixes/evidence/after/manifest.json
  - .planning/milestones/v1.70-phases/260-confirmed-cross-flow-fixes/evidence/before/manifest.json
  - accrue_admin/lib/accrue_admin/live/charges_live.ex
  - accrue_admin/lib/accrue_admin/live/customer_live.ex
  - accrue_admin/lib/accrue_admin/live/invoice_live.ex
  - accrue_admin/lib/accrue_admin/live/invoices_live.ex
  - accrue_admin/lib/accrue_admin/scoped_path.ex
  - accrue_admin/test/accrue_admin/live/charges_live_test.exs
  - accrue_admin/test/accrue_admin/live/invoices_live_test.exs
  - accrue_admin/test/accrue_admin/scoped_path_test.exs
covered_digest: "v4:sha256:052c3410df084aed5f87b294d3abbedaff871f0dc619416612e224a3dd215a70"
---

# Phase 260 — Verification

| UIQ-04 check | Verdict | Evidence |
|---|---|---|
| Confirm a repeated current defect | Verified | Three mounted before routes lost active invoice or payment search context. The focused mounted tests failed on the missing return destination. |
| Fix the shared owner and recheck affected consumers | Verified | Invoices and Payments share the encoded collection return builder. Existing detail handlers validate the origin. All 157 focused tests passed after the change, including Invoice's narrow card action and the Phase 259 scoped Payment detail return. The three browser journeys restored the original queries. |
| Disposition adjacent and historical findings | Verified | The disposition table retains all 16 original observations, their current owners and critical reopening conditions. Audit Events subject-link return is retained as a separate possible next job. |

The independent [source review](260-REVIEW.md) found no issues. [UI review](260-UI-REVIEW.md) · [Dispositions and evidence](260-DISPOSITIONS.md)

The final milestone retest covered this phase and the related payment Storybook flow together. All 160 focused tests passed.
