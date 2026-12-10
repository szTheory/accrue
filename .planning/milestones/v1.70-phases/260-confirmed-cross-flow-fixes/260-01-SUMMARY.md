---
phase: 260-confirmed-cross-flow-fixes
plan: "01"
status: complete
requirements-completed: [UIQ-04]
completed: "2026-11-21"
one-liner: "Restored filtered Invoices and Payments context through the related billing and customer details."
key-files:
  modified:
    - accrue_admin/lib/accrue_admin/scoped_path.ex
    - accrue_admin/lib/accrue_admin/live/invoices_live.ex
    - accrue_admin/lib/accrue_admin/live/charges_live.ex
    - accrue_admin/test/accrue_admin/live/invoices_live_test.exs
    - accrue_admin/test/accrue_admin/live/charges_live_test.exs
---

# Phase 260 Plan 01 — Collection return context

Invoices and Payments use the same `ScopedPath` builder for their list return query. Each collection supplies the filters it already encodes and its supported All view. Both table and card destinations receive that return origin. The narrow invoice card's separate action uses the same link. The existing detail validators apply the current owner scope and destination constraints.

The mounted regression failed before the fix for Invoice and Payment-to-customer return. The focused collection, detail and scope suite passed 157 tests afterward. Headless Chromium verified the three selected link journeys and restored the exact query. The two Invoice journeys reached identical pixels, so the final receipt reuses one PNG and records both routes individually.

**Tasks:** 2

[Disposition and evidence index](260-DISPOSITIONS.md) · [Before captures](evidence/before/manifest.json) · [After captures](evidence/after/manifest.json)
