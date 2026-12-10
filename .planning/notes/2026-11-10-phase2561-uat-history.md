# Historical Phase 256.1 UAT before scope reconciliation

This snapshot preserves the prior manual UAT, including actual owner feedback. It is historical context, not an active request for another response. The [reconciliation record](2026-11-10-phase2561-automated-verification.md) explains the approved inventory/audit acceptance boundary. Measured defects remain findings; actual operator comprehension remains unmeasured and G-257-1 remains open in Phase 257. The canonical phase UAT was generated from verified executable SUMMARY coverage after current checks passed.

---

---
status: testing
phase: 256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook
source:
  - 256.1-VERIFICATION.md
started: 2026-11-07T22:46:03Z
updated: 2026-11-10T22:20:35Z
---

## Current Test

number: 1
name: Maintainer navigation and comprehension
expected: |
  A maintainer can find the customer/subscription investigation across the Area, Screen, and Flow entries and explain the primary answer, the distinct billed customer, billed owner, current Admin, and event actor roles, the supported next step, and how to return with context. Static stories are understood as examples, not proof of live authorization or provider outcomes.
awaiting: user response
review_url: http://127.0.0.1:4017/__e2e__/login?to=/billing/dev/storybook/flows/customer_billing
fixture_scope: MIX_ENV=test, TestRepo, and Fake processor fixtures only

## Tests

### 1. Maintainer navigation and comprehension

expected: Open the seeded Flow at the review URL, then navigate to its matching Area and Screen entries. Find the relevant story and explain the primary answer, the distinct owner/actor roles, the supported next step, and the return path. Recognize that story fixtures do not prove live authorization or provider outcomes.
result: [pending]

### 2. Visual usability of the retained browser findings

expected: Inspect representative compact and wide Storybook views against the retained findings. Decide whether the five-tier navigation and stories remain usable for maintainer tasks, and identify any layout or keyboard issue that blocks the task. The final run records 1,524 layout/keyboard finding rows; they remain open until fixed and remeasured.
  evidence: [Customer Billing Flow capture](../../../accrue_admin/test-results/admin-catalog-phase256.1-plan10-run36/customer-billing-flow-light.png) shows the simplified preview and brandbook v2. The full matrix covers 2,970 rows and records 1,524 layout/keyboard findings. [Connected Accounts review-state capture](../../../accrue_admin/test-results/admin-catalog-phase256.1-plan10-run36/connected-accounts-flow-review-state.png) shows the story's static fee-review drawer. On 2026-11-10, a wide visual review confirmed that Customer Billing now leads with four direct Screen links and one Flow link, with the detailed source map collapsed; the Activity Development preview now labels Invoice ID and Actor separately and displays the missing actor as Unknown. The retained matrix still has 1,524 layout/keyboard findings; the shared detail header fails at 320/321 CSS px in both themes. These captures are visual evidence for the two focused updates, not proof that the wider catalog is usable at compact widths.
result: [issue] Reviewer heuristic: the immediate navigation and event-row hierarchy are clearer, but compact-width and keyboard findings remain open. Do not call the catalog fully usable.

Follow-up evidence (2026-11-10): the interrupted customer-list and Storybook header work was recovered and verified. The normal customer lookup is the default, boundary examples remain separate, filter counts replace duplicate customer pills/totals, and the native Storybook header now wraps scenarios below its title without reaching into preview headings. The focused customer/catalog/asset checks passed, and the wide view was freshly checked in Chrome. See [session recovery and evidence](../../notes/2026-11-10-storybook-session-recovery.md). This does not remeasure or close the retained compact-width/keyboard findings, and Test 1 remains pending.

### 3. Plan 01 product prohibitions

expected: Review Plan 01's three unresolved prohibitions and record a disposition for each: keep evidence claims bounded; keep billed customer, billed owner, current Admin, and event actor distinct; do not claim G-257-1 is closed in Phase 256.1.
result: [pass] Reviewer disposition recorded at the owner's direction on 2026-11-10. (1) Keep static and synthetic evidence bounded; do not claim mounted authorization, provider completion, or measured comprehension. (2) Preserve billed customer, billed owner, current Admin, and event actor as separate roles; the catalog types and current examples do so, and the activity fixture shows Actor: Unknown. (3) Keep G-257-1 failed and Phase 257 Plan 08 unexecuted until the gap is implemented and reviewed with an actual operator. This is a review of project constraints, not adopter-comprehension evidence.

## Summary

total: 3
passed: 1
issues: 1
pending: 1
skipped: 0
blocked: 0

## Reply format

Test 3's reviewer disposition keeps evidence claims bounded, billed customer/owner/Admin/event actor distinct, and G-257-1 open in Phase 257. Test 2 is recorded as an issue because the measured compact-width and keyboard findings remain unresolved. Test 1 still requires a support/billing operator's task-comprehension evidence; neither the reviewer nor automated tests can provide it. The 1,524 measured layout/keyboard findings remain open.

## Gaps

User observation on 2026-11-08: the Flow opened with a full-screen step-up dialog and poor contrast. The static action/step-up examples now render inline, the dark theme selector applies to the actual Storybook sandbox, and the Flow opens directly on the customer screen without a duplicate step banner. The Storybook wrapper and synthetic Admin preview now use the brandbook v2 lockup, palette, and fonts; host defaults remain unchanged. Run31 confirms the review page renders without an overlay after the disposable E2E login. The ordinary mounted Admin URL still requires its identity challenge. The user has not yet reviewed the repaired page; compact-width usability and maintainer comprehension remain pending.

User observation on 2026-11-09: `/dev/storybook/flows/connected_accounts` returned HTTP 500 because this Admin Storybook is mounted at `/billing`. A development-only compatibility redirect now sends the root-relative URL to `/billing/dev/storybook/flows/connected_accounts`; the link resolves successfully. Generated Storybook sidebar links also retain `/billing`.

Owner screenshot feedback on 2026-11-09 adds visual findings on the Recovery and Customer Billing flows: uneven metric and explanation spacing; compressed Recovery table columns; inconsistent timestamp alignment; competing selected/hover navigation states; and crowded or duplicated subscription-detail content. The owner requested that these be mapped to the existing catalog and grouped into bounded GSD work, rather than fixed as unrelated one-off screenshot changes. On 2026-11-10, two focused fixes were made during phase execution: the Customer Billing Area now presents Screen and Flow destinations before its detailed map, and activity metadata gives record ID and actor separate labels. Focused regression tests passed and the updated pages were visually inspected at a wide viewport. These changes do not resolve the other screenshot findings, the 1,524 retained layout/keyboard findings, or operator comprehension.

Phase 256.1's 12 implementation plans are complete. Its current UAT has one recorded visual issue, one reviewer disposition, and one remaining operator-comprehension check. G-257-1 stays failed in Phase 257 until that phase's implementation and operator review are complete.

## Owner-review checkpoint — 2026-11-10

The customer list now hides redundant owner-type choices, groups its count and Reset filters together, and omits completed-list footer summaries. Shared no-results copy is shorter, and ordinary catalog fixtures use representative fictional businesses and processor-style references. The full Admin suite passed, followed by fresh catalog checks for the last fixture-only change. Representative default and filtered-empty views were checked in Chrome. See [results, source changes and evidence limits](../../notes/2026-11-10-customer-list-review-and-sample-data.md). Tests 1 and 2 keep their existing dispositions; this checkpoint does not close operator comprehension or remeasure the retained full browser matrix.
