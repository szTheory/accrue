---
phase: 257-customer-subscription-investigation-experience
verified: 2026-11-21T01:55:20Z
status: passed
score: 15/15 must-haves verified
covered_files:
  - .planning/phases/257-customer-subscription-investigation-experience/257-01-PLAN.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-01-SUMMARY.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-02-PLAN.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-02-SUMMARY.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-03-PLAN.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-03-SUMMARY.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-04-PLAN.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-04-SUMMARY.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-05-PLAN.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-05-SUMMARY.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-06-PLAN.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-06-SUMMARY.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-07-PLAN.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-07-SUMMARY.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-08-PLAN.md
  - .planning/phases/257-customer-subscription-investigation-experience/257-08-SUMMARY.md
  - .planning/phases/257.6-recovery-queue-and-recorded-outcome-truth/257.6-EVIDENCE.json
  - .planning/phases/257.6-recovery-queue-and-recorded-outcome-truth/257.6-verify-closeout.mjs
  - .planning/phases/257.6-recovery-queue-and-recorded-outcome-truth/run-receipts/admin-full-refresh-2026-11-21.log
  - .planning/phases/257.9-connected-account-readiness-and-attention/257.9-verify-evidence.mjs
  - .planning/phases/257.9-connected-account-readiness-and-attention/evidence/admin-full-current-source-reuse.json
  - .planning/phases/257.9-connected-account-readiness-and-attention/evidence/admin-full-current-source-reuse.log
  - .planning/phases/257.11-coherent-customer-to-subscription-investigation/257.11-VERIFICATION.md
  - accrue_admin/priv/static/accrue_admin.css
  - accrue_admin/priv/static/storybook.css
  - accrue_admin/storybook/_support/customer_page_scenarios.ex
  - accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs
  - accrue_admin/test/accrue_admin/live/customer_live_test.exs
  - accrue_admin/test/accrue_admin/live/subscription_journey_test.exs
  - accrue_admin/test/accrue_admin/scoped_path_test.exs
  - storybook/flows/customer_billing.story.exs
  - storybook/pages/payment.story.exs
  - storybook/pages/subscription.story.exs
covered_digest: "v4:sha256:a14d310766a79373f3579b94df5820ec683738da25669e63b486cd6087e77f4b"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: 13
  total: 13
  not_honored: []
re_verification:
  previous_status: passed
  previous_score: 15/15
  gaps_closed: []
  gaps_remaining: []
  regressions: []
advisory: []
---

# Phase 257: Customer & Subscription Investigation Experience Verification Report

**Phase Goal:** Admin support/billing staff and engineers can investigate a customer or subscription and take the supported next step through the redesigned, truthful interface.
**Verified:** 2026-11-21T01:55:20Z
**Status:** passed
**Re-verification:** Yes — current-source refresh after the prior 15/15 pass; no carried gaps.

## Goal Achievement

### Observable Truths

The five roadmap success criteria were retained as the contract. Plan-specific truths from plans 01–08 are merged into the corresponding criteria below; source-probe boundary cases remain limited to the exact cases their tests cover.

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | Staff can move from the selected list to the exact customer/subscription, inspect the task-relevant billing answer, see a supported next step and its result, and return with allowed context. Scope, billed customer/owner, current Admin, actor and exact records stay distinguishable. | ✓ VERIFIED | `CustomerLive` and `SubscriptionLive` render real scoped query results; customer peer links use `ScopedPath` and patch the same LiveView. Mounted journey and browser history tests cover exact IDs, review, result and return. The named browser test for ordinary Northstar data passes. |
| 2 | Existing authorization, scope, capability, step-up and fresh-target checks still govern actions; dismissal is inert, and pending/failed/unconfirmed outcomes offer truthful scoped recovery without an automatic retry. | ✓ VERIFIED | Source trace in `subscription_live.ex` and `charge_live.ex` re-resolves scope/actor/target and checks capability, review fingerprint and step-up before dispatch. The new named spot-check exercised inert cancellation review across detail/return/reopen; the recorded final Admin receipt includes mounted target, step-up, uncertainty and recovery owners. |
| 3 | Copy preserves approved labels and lifecycle meanings while keeping provider state, uncertainty, source, timestamps, legal/replay meaning and exact investigation evidence accurate. | ✓ VERIFIED | Copy owners distinguish confirmed, pending, failed and unconfirmed outcomes. Missing evidence remains unavailable; local/provider identities and stored/provider-created times are separate. The matching-scope owner-name and unknown-fallback contracts are tested. |
| 4 | Essential content/actions remain usable at 320 CSS px, wider/container widths, both themes, and keyboard focus order with meaningful names. | ✓ VERIFIED | Current final browser log has the customer/subscription/payment responsive matrix and Accrue profile theme checks passing. The recorded owner run reports 320/321/768/1280 and embedded 320, light/dark, keyboard, focus and axe coverage. Final customer and subscription captures were inspected; the older 16/24 audit score is historical and not reused as a current score. |
| 5 | Maintainers can inspect production-shared Storybook states for empty, failure, boundary and long content; static presentation stays separate from mounted authority/effects, with exact inventories and lab boundaries retained. | ✓ VERIFIED | Customer/payment/subscription stories call the production renderers with strict fixture attribution. Story coverage and current source-bound manifests enumerate the supported states. Existing acceptance owners retain the component kitchen and guarded lab boundaries. Static stories do not claim dispatch or provider completion. |
| 6 | Equal customer labels and timestamps retain exact record IDs and incumbent ordering; empty peer sets preserve the customer, scope and selected tab. | ✓ VERIFIED | `customer_live_test.exs` asserts exact IDs, ordering and the scoped empty state; peer navigation is a LiveView patch and browser back/forward test. |
| 7 | Subscription lifecycle/action states remain distinct, and the summary shows recurring amount only when the projection supports it. | ✓ VERIFIED | The renderer keeps scope, customer, owner, lifecycle, current period and renewal in the primary answer. `mrr_summary/1` truthfully renders “Unavailable”; raw price and unavailable-MRR diagnostics stay secondary. No invoice or entitlement mapping is used to infer MRR/provider plan name, as required by the retained projection boundary. |
| 8 | Payment amounts and refund reviews remain currency/minor-unit qualified and bound to the exact fresh provider/customer/owner target. | ✓ VERIFIED | `ChargeLive` reads scoped charge/refund records and revalidates processor identity, provider ID, customer/owner, status, amount, currency and refundable balance before dispatch. Existing refund mutation/timeout owners are present in the final package receipt. |
| 9 | Customer, payment and subscription Storybook states preserve exact IDs, explicit unknowns, safe escaping, money boundaries and static-only attribution. | ✓ VERIFIED | Production-shared scenario adapters use allowlists and tests compare scenario renders to production markup, reject bad attribution, retain exact IDs, and cover missing/stale evidence, zero/full/one-minor-unit money cases, unconfirmed results and long Unicode text. |
| 10 | Responsive/focus checks and recurring source bindings cover the changed compositions without clipping, hidden required checks or crossing the component-kitchen/guarded-lab boundary. | ✓ VERIFIED | Recorded current Plan 08 package/browser receipts and source-bound contract tests pass. Four mobile-project skips in the focused browser log are the declared once-only desktop checks; those same checks pass in the desktop project. |
| 11 | Missing IDs, names or evidence stay unknown instead of substituting a customer, Admin, local ID or unsupported provider fact. | ✓ VERIFIED | `OwnerScope.billed_organization_name/2` requires exact Organization owner type and active organization ID plus a nonblank host name; otherwise renderers show the unavailable identity fallback and retain exact owner records as secondary evidence. Tests cover global and mismatched scope. |
| 12 | Money/time fixtures preserve existing integer-minor-unit and fixed-clock behavior without creating new rounding, freshness or domain thresholds. | ✓ VERIFIED | The ordinary fixture accepts an injected `as_of`; its test checks the period and renewal date. Existing money boundary tests and static scenario contracts keep currency qualification and minor-unit semantics. |
| 13 | Exact IDs remain unchanged while long/untrusted Unicode labels render as text and wrap. | ✓ VERIFIED | Existing charge/story coverage asserts byte-for-byte copied IDs, escaped tag-like text and long-content rendering; the final browser suite includes narrow/container geometry. |
| 14 | The seed/reset path presents a coherent fictional business scenario and applies one test-host entitlement map at startup and reset. | ✓ VERIFIED | `seed_customer_investigation!/1` creates Northstar Research, a reserved `.example` billing contact, Fake card 4242, invoice NSR-1042, and Cadence subscription facts. Startup and reset share `entitlements_config/0`; fixture tests check the mapped Cadence plan and no unmapped prices. |
| 15 | The revised owner contract accepts automated journey/state checks and independent expert review while leaving real operator/adopter comprehension explicitly unmeasured and non-blocking. | ✓ VERIFIED | The dated owner decision, current UAT, independent realistic-data review, and UI finding-closure section all state that the manual observation was skipped by owner direction—not passed. Three material pilot findings are closed; this does not claim whole-Admin design acceptance. |

**Score:** 15/15 truths verified (0 present, behavior-unverified).

### Re-verification Disposition

The original pre-closure report was `human_needed` at 14/14 because it included the operator-comprehension observation and a visual review handoff. G-257-1’s implementation issues were repaired, the owner replaced that manual acceptance gate with bounded automated and expert checks, and the UAT records the observation as skipped, not passed. Real operator/adopter comprehension remains unmeasured. It is non-blocking for this phase under that explicit decision. This current-source refresh follows the prior 15/15 pass and has no carried gaps.

The Plan 02 recurring-amount wording is satisfied within the retained projection limit: the UI exposes the amount as unavailable, keeps the price/evidence diagnostics secondary, and invents no provider plan name or MRR. This is an explicit truthful data boundary, not an implemented recurring-revenue projection.

### Narrow revalidation — 2026-11-12

The shared `storybook_coverage_test.exs` changed after the previous verification to add source-bound catalog checks and a fixture-reset guard that requires and compares the isolated database, role and server address before reset. The current isolated test-file run passed 38 tests with zero failures (`/private/tmp/accrue-2571-close-coverage.log`). All 11 production/fixture source hashes in `257-REALISTIC-DATA-EVIDENCE.json` still match, and its five recorded logs still contain their success markers. The prior Admin and browser receipts are reused; no product renderer changed, and this refresh does not close any product finding or claim live-provider behavior.

### Advisory (New Scope, Unevidenced)

No new-scope concerns were found in the bounded re-verification. The broader Admin inventory and remediation are tracked by later phases; this report does not claim whole-Admin quality.

| # | Finding | Category | Why Advisory |
|---|---|---|---|
| — | None | — | — |

### Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `accrue_admin/lib/accrue_admin/live/customer_live.ex` | Scoped customer detail and production-shared composition | ✓ VERIFIED | Substantive LiveView; exact customer/peer queries, answer-first renderer, patch tabs and scoped return links. |
| `accrue_admin/lib/accrue_admin/live/subscription_live.ex` | Subscription summary, supported action review and result flow | ✓ VERIFIED | Substantive LiveView; production composition, current-state/capability checks, reauthorization, target fingerprint, step-up and truthful result/recovery. |
| `accrue_admin/lib/accrue_admin/live/charge_live.ex` | Payment evidence and exact refund review | ✓ VERIFIED | Substantive LiveView; scoped charge/refund queries and fresh target/authority checks. |
| `accrue_admin/lib/accrue_admin/owner_scope.ex` | Safe billed-organization identity source | ✓ VERIFIED | Host name is returned only for an exact matching authorized Organization scope and nonblank name. |
| `accrue_admin/storybook/_support/*_page_scenarios.ex`, `storybook/pages/{customer,subscription,payment}.story.exs` | Deterministic production-shared stories with bounded attribution | ✓ VERIFIED | Whole-page renderers are reused; current coverage tests compare markup and enforce static-only proof boundaries. |
| `accrue_admin/test/support/e2e_fixtures.ex`, `e2e_server.ex`, `e2e_plug.ex` | Isolated ordinary scenario, stable startup/reset policy | ✓ VERIFIED | Fictional Northstar/Cadence data and shared test-host config; no live provider or host identity lookup. |
| Responsive source/assets and existing browser owners | Current narrow/container, theme, keyboard and focus coverage | ✓ VERIFIED | Served bundles and source tests remain wired; recorded browser run passes required desktop checks and skips their declared mobile duplicates. |
| `257-REALISTIC-DATA-EVIDENCE.json`, `257-REALISTIC-DATA-REVIEW.md`, `257-UI-REVIEW.md` | Exact run scope and post-fix review boundaries | ✓ VERIFIED | All 11 source hashes in the JSON match the current files; review reports no remaining finding in its inspected scope. |

### Key Link Verification

The automated key-link query could not parse prose labels in plan `from` fields as repository paths. I traced these links in source and tests:

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `CustomerLive.render/1` | `CustomerLive.customer_page/1` | Shared production renderer | ✓ WIRED | Routed page calls the same function used by `storybook/pages/customer.story.exs`; mounted and story parity tests exist. |
| Customer peer record tabs | Exact subscription/invoice/payment detail and return | `ScopedPath`, active `OwnerScope`, `patch` | ✓ WIRED | Exact record IDs and filtered return context are covered by LiveView and browser history tests. |
| `SubscriptionLive.render/1` | `subscription_area/1`, `Copy.Subscription`, existing provider operation | Rendered answer/action/result path | ✓ WIRED | Confirm flow re-resolves scope and actor, reloads the target, rechecks capability/input/fingerprint and step-up before dispatch. |
| `ChargeLive.render/1` | `ChargeLive.payment_page/1` and refund operation | Shared production page and fresh revalidation | ✓ WIRED | Stories use the page renderer; refund review revalidates the exact current charge and authority before dispatch. |
| Scenario adapters | Customer/subscription/payment story tabs | Strict allowlist and deterministic static facts | ✓ WIRED | Coverage tests reject invalid attribution and prevent stories from implying mounted/provider effects. |
| E2E server startup | E2E fixture reset | Shared `Fixtures.entitlements_config/0` | ✓ WIRED | Source uses the same test-only map; fixture contract checks the expected resolved plan after reset. |
| Admin CSS source | Served Admin and Storybook styles | Existing asset build and deterministic recomposition | ✓ WIRED | Recorded asset/theme tests and Storybook CSS check pass; no new asset pipeline was added. |
| Responsive browser evidence | Operator comprehension claim | Owner revision and independent review | ✓ RESOLVED BY SCOPE | Layout/theme/keyboard are objectively checked; the real operator observation is explicitly waived and remains unmeasured, not represented as a pass. |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|---|---|---|---|---|
| Customer detail | Customer, owner, peer rows, billing summary | Scoped `Customers.detail`/peer queries and stored billing records | Yes | ✓ FLOWING |
| Subscription detail | Subscription, customer, lifecycle, period and activity | Scoped `Subscriptions.detail`, stored subscription items and scoped events | Yes | ✓ FLOWING |
| Payment detail | Charge, customer, refunds and evidence | Scoped `Charges.detail` and stored refund/event records | Yes | ✓ FLOWING |
| Billed owner display | Human-readable owner name | Host-supplied active organization name, only after exact scope/owner match | Conditional | ✓ FLOWING / otherwise explicit unknown |
| Storybook scenarios | Rendered story facts | Fixed validated synthetic scenarios | No external data by design | ✓ ATTRIBUTED — presentation only |

### Behavioral Spot-Checks

| Behavior | Command / receipt | Result | Status |
|---|---|---|---|
| A staged cancellation remains inert when leaving, returning and reopening detail | `MIX_TEST_PARTITION=2570911 mix test test/accrue_admin/live/subscription_live_test.exs:692` | 1 named test, 0 failures; Fake call count and subscription/event state stay unchanged | ✓ PASS |
| Full Admin package and regression suite | `.planning/phases/257.9-connected-account-readiness-and-attention/evidence/admin-full-current-source-reuse.json` and its hashed log; reused from Phase 257.6 | ExUnit output reports `1,020 tests, 0 failures` in 55.8s. The current 492-file package digest recomputes to `3376333bc4573c8a1080d1b937762b5da17cb7135a4c57b36b21ec7400244039`, matching the receipt. The outer zsh capture wrapper reported its documented readonly-`status` error after ExUnit completed; output and evidence hashes match. | ✓ PASS (recorded; current-source bound) |
| Guarded catalog owner | Existing log `/private/tmp/accrue-257-audit-final-catalog.log` (not rerun) | `36 tests, 0 failures`; full Admin run also includes the ordinary catalog comparison | ✓ PASS (recorded) |
| DB-free page slice | Existing log `/private/tmp/accrue-257-audit-final-slice.log` (not rerun) | `8 tests, 0 failures` | ✓ PASS (recorded) |
| Focused headless browser owner | Existing log `/private/tmp/accrue-257-audit-final-browser.log` (not rerun) | `10 passed`; 4 mobile-project skips are once-only desktop checks that pass in the desktop project | ✓ PASS (recorded) |
| Representative ordinary scenario capture | Existing `/private/tmp/accrue-257-realistic-capture.log` (not rerun) | Named Northstar customer/owner, scoped subscription, light/dark/wide/narrow capture; no billing action | ✓ PASS (recorded) |

The current source files in `257-REALISTIC-DATA-EVIDENCE.json` all pass hash comparison. The broader catalog/pixel receipts remain historical and are not presented as freshly rerun. No live-provider result is claimed.

### Test Quality Audit

| Test file | Linked requirement | Disabled tests | Oracle and assertion review | Verdict |
|---|---|---|---|---|
| `accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs` | SBK-01 | No skip/pending markers found; the current full suite includes this exact file hash (`a0bf6e2f07e8fe2b556416a2853ee5cf7b031aeaa2ca8be575a4b5c16dfcd0d9`). | Assertions compare production renderers with named scenarios and check exact IDs, explicit unknowns, escaping, and static-only attribution. File writes are confined to immutable-export/path-safety cases and are not used as a renderer-output oracle. | PASS |
| `accrue_admin/test/accrue_admin/live/customer_live_test.exs`, `subscription_journey_test.exs`, `scoped_path_test.exs` | JRN-02, UI-01 | No skip/pending markers found. | Existing mounted assertions check exact customer/subscription IDs, owner/scope, action/result, and scoped return across multiple steps. | PASS |

The current 1,020-test ExUnit receipt includes the Storybook coverage file. This audit reused that exact-source receipt; no tests were rerun.

### Changed-source reconciliation — 2026-11-21

The two paths flagged for freshness were inspected against the current tree. The current `storybook_coverage_test.exs` SHA-256 is `a0bf6e2f07e8fe2b556416a2853ee5cf7b031aeaa2ca8be575a4b5c16dfcd0d9`; it matches both `HEAD` and the exact source hash in the 1,020-test receipt. The current compiled Admin CSS SHA-256 is `c8e0ecf52d115f7ed09b8961f945c6775cbadb971f178c9b41298208539a0d9e`; the 492-file package digest binds this changed working-tree file. Its two additions are present in `assets/css/app.css`: wrapping for webhook-delivery card links, and a 9rem scroll offset for identified detail sections. Neither changes the customer/subscription renderer, its data/action path, or its responsive breakpoints; the webhook rule belongs to a separate flow, and no Phase 257 acceptance claim depends on it.

`257-VALIDATION.md` and `257-UAT.md` record the responsive owner passing at 320/321/768/1280 CSS px plus embedded 320 px, in both themes; action and Storybook acceptance are recorded as automated passes. The operator-comprehension row remains explicitly **skipped by owner direction**, not passed. Real operator/adopter comprehension remains unmeasured and non-blocking.

The later Phase 257.11 verification retains the exact customer-to-subscription journey, scope, action/result, return, and focused browser evidence. Its 1,016-test suite count and the older 898-test count above have been superseded by the current-source-bound 1,020-test receipt; the broad suite and browser matrix were not rerun for this refresh. Phase 257.2's verification covers later refund/cancellation safeguards. Phase 257 security still records all 24 threats closed. The older `257-REVIEW.md` is a 2026-11-05 snapshot; its initial provider-ID warning is superseded by the Plan 08 nil-provider-ID fallback repair and current mounted/story checks recorded in Phase 257 validation and UAT.

Scope limit: Phase 257.13 remains `gaps_found`; its expanded billing-detail visual inventory has 136 of 142 cases unassessed, and the owner accepted that specific evidence limit to proceed to Phase 258. Its independent review found no remaining in-scope source defect. This refreshed Phase 257 report does not claim those added cases, whole-Admin design acceptance, or live-provider behavior as verified. No broad suite or browser matrix was rerun for this source-freshness refresh.

### Decision Coverage

All 13 trackable decisions in `257-CONTEXT.md` are honored by shipped artifacts. The gate is non-blocking and found no unhonored decisions.

### Probe Execution

No executable phase-declared or conventional `scripts/*/tests/probe-*.sh` path was found. “Probe unresolved” in these plans labels bounded assumptions; it does not identify a runnable probe. No probe result is claimed.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| JRN-02 | 01, 02, 03, 06, 08 | Customer/subscription investigation through supported result and scoped return | ✓ SATISFIED | Mounted journey, exact owner/target checks, inert review test and browser peer-history proof. |
| UI-01 | 01–08 | Task-clear hierarchy without changing authority, meaning or return | ✓ SATISFIED | Current mounted renderers/action paths, ordinary fixture, source review and closed UI findings. |
| UI-02 | 05, 06, 08 | Narrow/wide, both themes, keyboard/focus | ✓ SATISFIED | Current recorded browser matrix and source-bound responsive/accessibility owners. |
| SBK-01 | 01, 03–08 | Production-shared realistic states with static/mounted separation | ✓ SATISFIED | Scenario adapters, exact current page states/manifests and current coverage tests. |
| COPY-01 | 01–08 | Brand voice with accurate status, uncertainty and exact evidence | ✓ SATISFIED | Copy owners, result-state assertions, unknown fallbacks and expert review. |

No additional requirement mapped to Phase 257 is orphaned in `REQUIREMENTS.md`.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| — | — | None found in the reopened implementation paths | — | Scoped scan found no debt markers, placeholders or empty implementations. |

### Human Verification Required

None for the revised Phase 257 acceptance contract. The real operator/adopter comprehension observation remains **unmeasured and skipped by explicit owner direction**, not passed synthetically. The bounded visual finding closure and independent source/code review are recorded; this is not whole-Admin design acceptance.

### Gaps Summary

No blocking implementation or test gap remains for Phase 257. The subscription MRR/provider-plan projection remains unavailable and is presented as such; the phase adds no unsupported projection. Broader Admin job breadth and shared-pattern remediation remain in the approved 257.1/257.2 scope, not as deferred Phase 257 defects.

---

_Verified: 2026-11-21T01:55:20Z_
_Verifier: the agent (gsd-verifier)_
