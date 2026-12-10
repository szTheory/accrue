---
phase: 267-invoice-detail-explanation-and-filtered-return
plan: "01"
requirements-completed: [UIQ-15, UIQ-16]
---

# Invoice detail and filtered return

The detail puts Amount remaining, Amount paid and Original amount due together. A manual due date survives an existing finalization date. The open Auto-charge invoice explains that the invoice record lacks a cause for the remaining balance. The tax-failure example shows the recorded blocker and recovery guidance. Payment dates depend on recorded activity and no dates are inferred from a paid total.

The partial-payment example renders the actual seeded INV-2026-0044 record, its $400 paid, $1,940 remaining and $2,340 originally due. Its local activity read returns an empty history. The ordinary walkthrough explicitly says activity was not loaded. Existing primary and overflow actions have the same eligibility in both render paths and remain disabled in the static preview. The seeded ordinary walkthrough returns to the Riverside Dental Open queue. The separate exact-search story remains available.

[Job review](267-JOB-REVIEW.md) · [Baseline](evidence/invoice-detail-before-1280x900-light.png) · [Reviewed result](evidence/invoice-detail-reviewed-1280x900-light.png)
