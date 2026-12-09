# Phase 257 — UI Review

## Current Gap-Closure Pilot Audit — 2026-11-10

**Audited:** 2026-11-10<br>
**Baseline:** Phase 257 Plan 08, Accrue brand book v2.1, and the 2026-11-10 owner acceptance revision; no `UI-SPEC.md` exists.<br>
**Scope:** Customer and subscription investigation pilot only. This is not a whole-Admin audit.<br>
**Screenshots:** Captured. Reused supplied headless captures: customer 1280 light/dark and 320 dark, subscription full-page, plus supplemental Storybook before/after disclosure crops. No new browser capture was taken.<br>
**Interaction captures:** off (workflow.ui_interaction_capture is false)

### Pillar Scores

| Pillar | Score | Key finding |
|--------|-------|-------------|
| 1. Copywriting | 2/4 | Customer scope/owner copy is direct, but the ordinary subscription render shows a raw price key, unavailable amount, and dates tied to a different as-of clock. |
| 2. Visuals | 2/4 | Customer hierarchy is clear; the subscription's long primary fact list precedes its supported actions and gives secondary facts similar weight. |
| 3. Color | 3/4 | Accrue-profile captures match the brand roles, but the audited LiveViews retain an unrendered blue default-brand fallback. |
| 4. Typography | 3/4 | Brand type roles are visible, but compact uppercase keys and dense detail rows make the subscription summary harder to scan. |
| 5. Spacing | 3/4 | Customer fields reflow cleanly and use spacing tokens; compact subscription rows accumulate before the action band. |
| 6. Experience Design | 3/4 | Source preserves scoped patch navigation, review/step-up and truthful loading/error states; this audit did not recapture interactions and final parent retests are still running. |

**Overall: 16/24**

### Top 3 Priority Fixes

1. **Make the ordinary subscription facts coherent and useful** — the reviewed detail shows `price_cadence_basic`, “Unavailable” MRR / “Charge amount unavailable,” and a Jan 20, 2026 renewal against a Nov 10, 2026 capture context — inject one as-of value for the fixture and rendered review, show the configured test-host plan name and locally supported recurring amount, and keep raw price/provider identifiers in secondary details. Do not imply provider confirmation where only local billing evidence exists.
2. **Bring the subscription answer and supported next step forward** — the summary currently places scope, customer/owner, IDs, lifecycle/provider status, amounts, plan, period, cancellation, renewal and quantity before the action band — retain the scope, exact target, lifecycle/current-period answer and one supported action in the first scan; move duplicate/provider and less-used facts into purposeful disclosures.
3. **Remove repeated status/detail weight from the primary scan** — the primary subscription summary repeats lifecycle and provider status and carries several compact rows before actions — keep the human-readable lifecycle answer prominent and move raw provider status/record details to the secondary section when they add no distinct operator decision.

### Detailed Findings

#### Pillar 1: Copywriting (2/4)

- **WARNING:** The customer view uses clear “Viewing scope” and “Billed owner” labels and states “Human identity unavailable” when no exact scoped organization name can be used ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:419), [owner_scope.ex](../../../accrue_admin/lib/accrue_admin/owner_scope.ex:67)). The ordinary subscription capture instead foregrounds the raw `price_cadence_basic` key and an unavailable recurring amount, so it does not provide the expected human-readable plan/billing answer. Map the test-host plan to its operator-facing label and show only a locally supported amount; preserve the raw key in provider details.
- **WARNING:** The capture shows a Jan 20, 2026 renewal while the review context is Nov 10, 2026. The scenario uses a fixed Jan 1 Accrue clock, so the seeded record can be active relative to that clock; the review capture and scenario as-of are mismatched. Use one injected as-of date across fixture, status, and screenshot so operators do not read the renewal as overdue.
- The customer screenshot presents the customer name/contact, viewing scope and billed-owner meaning before the technical disclosure. The exact owner record and signed-in Admin remain available under “Record details” ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:423)).

#### Pillar 2: Visuals (2/4)

- **WARNING:** The customer screen has a clear sequence: identity/scope/owner, billing overview, peer record tabs, selected records, then supporting disclosures. At 320 px the fields and peer tabs stack without clipping in the supplied image.
- **WARNING:** Subscription detail gives nearly every fact a row in the primary summary before “Subscription actions.” The source order is visible in [subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:285) and its row list in [subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:924). The full-page render confirms the action band follows scope, IDs, status, amount, plan, period and renewal details. Keep the primary answer and supported action earlier; place less useful facts lower or in a named disclosure.
- The customer and subscription screenshots preserve a clear page title, named section headings, status words, and visible disclosure affordances. The owner-unavailable / exact-owner-record distinction is supported by both source and supplemental owner-name captures.

#### Pillar 3: Color (3/4)

- **PASS in the captured Accrue profile:** Light captures use the paper/panel neutrals; dark captures use the green dark surface and lighter panels. Selected navigation and the single visually primary action use the action role. “Active” includes both a word and status mark, so meaning is not color-only. These uses match the product color rules in BRAND.md.
- **WARNING:** The source retains blue/near-white `default_brand` fallback values (`#5D79F6`, `#FAFBFC`) in both audited LiveViews ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:1653), [subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:2687)). They are not visible in the supplied Accrue-profile captures; verify or replace that fallback in its own compatibility lane.
- No accent overuse or contrast failure is visible in the supplied captures.

#### Pillar 4: Typography (3/4)

- The customer title renders in the brand serif display style; body text, controls, uppercase field labels and record identifiers maintain distinct roles in the desktop and 320 px captures. This follows the Admin type hierarchy in BRAND.md.
- **WARNING:** Subscription detail uses the compact summary-list key/value roles (`--ax-type-xs` keys and `--ax-type-sm` values) across many primary rows ([app.css](../../../accrue_admin/assets/css/app.css:6870)). The roles are individually legible, but their density makes the primary scan feel uniform. Reduce the primary row count before changing the type scale.

#### Pillar 5: Spacing (3/4)

- Customer identity fields use token-based gaps and switch from one column to two at the container breakpoint; disclosure summaries retain a 44 px minimum target ([app.css](../../../accrue_admin/assets/css/app.css:6115)). The supplied 320 px image shows the expected stack and wrapping.
- **WARNING:** Subscription summary rows use compact spacing (`--ax-space-sm`) ([app.css](../../../accrue_admin/assets/css/app.css:6870)); repeated rows add a long run before the action band. Consolidate the primary facts and move supporting details to disclosures rather than increasing all row spacing.
- The audited markup contains no arbitrary pixel-spacing classes in these compositions. The screenshot evidence does not include a subscription narrow viewport; this finding is limited to the customer mobile render and subscription desktop render supplied.

#### Pillar 6: Experience Design (3/4)

- Customer peer tabs are Phoenix patch links with an active-page indicator, preserving same-view navigation semantics ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:464)). `OwnerScope.billed_organization_name/2` returns a host name only for exact organization owner/scope ID matches; all other cases use the unavailable-identity fallback ([owner_scope.ex](../../../accrue_admin/lib/accrue_admin/owner_scope.ex:67)).
- Supported subscription actions enter a review flow, disable confirmation while dispatching, revalidate actor/scope/target/fingerprint, and publish action results with a live status region ([subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:601), [subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:1775), [subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:423)). Customer activity and payload disclose loading and retryable error states with `aria-busy` ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:597)).
- **WARNING:** Interaction capture was off, so this audit makes no new claim about clicked states. The parent reports the prior focused mounted/parity/DB-free/browser checks passed (56/36/8/10); its final package and browser retests are still running and are not counted as passed here.

### Review Boundary

The owner explicitly replaced the manual comprehension gate with useful automated journey/state checks and independent expert review. Real operator/adopter comprehension remains **unmeasured and non-blocking**; these captures and this review do not claim otherwise. Payment was not newly rendered or scored. The conditional registry audit was not applicable because no UI-SPEC registry list exists.

### Files and Evidence Audited

- `.planning/phases/257-customer-subscription-investigation-experience/257-08-PLAN.md`
- `.planning/phases/257-customer-subscription-investigation-experience/257-PILOT-REPAIR.md`
- `.planning/notes/2026-11-10-automated-review-realistic-scenarios.md`
- `brandbook-v2/BRAND.md`
- `accrue_admin/lib/accrue_admin/live/customer_live.ex`
- `accrue_admin/lib/accrue_admin/live/subscription_live.ex`
- `accrue_admin/lib/accrue_admin/owner_scope.ex`
- `accrue_admin/assets/css/app.css`
- Supplied headless captures in `/private/tmp/accrue-257-realistic-*` (customer light/dark, 320 px dark, subscription, and supplemental Storybook before/after crops)

## Prior Review Record (historical; retained below)

The entries below preserve earlier scores, claims, and evidence as written. Their manual-comprehension requirement was superseded by the owner decision above. The 2026-11-05 numerical score remains historical and is not the current pilot score.

**Latest rendered pilot review:** [Customer pilot repair and independent review](257-PILOT-REPAIR.md) supersedes the historical flat customer hierarchy below. Material nullable-link and tax-wording findings were fixed and rereviewed. No new numerical score or whole-Admin acceptance is claimed; operator comprehension remains pending.

**2026-11-10 brand/theme correction:** The owner's light/dark screenshots exposed a saved-dark AppShell overriding the selected brand profile. The shared inheritance fix and missing Admin type/shape/title-line roles are now verified in both mounted and Storybook rendering. Saved-preference regressions pass on desktop/mobile; the final light/dark captures, exact automated results and source-bound catalog timeout recovery are in the [correction evidence](../../notes/2026-11-10-admin-brand-theme-correction.md). The historical scores below are not rescored or promoted to a globally clean UI; measured catalog findings and the separate operator-comprehension gap remain open.

**Audited:** 2026-11-05  
**Baseline:** Abstract six-pillar standards; no `UI-SPEC.md` found.  
**Screenshots:** Not captured. `http://localhost:8080` answered, but desktop, mobile, and tablet Playwright captures all failed.  
**Interaction captures:** off (workflow.ui_interaction_capture is false)

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | Payment summary facts lack visible labels even though the detail list supplies them. |
| 2. Visuals | 2/4 | Customer identity facts repeat, and the selected billing records follow open secondary content. |
| 3. Color | 3/4 | Semantic tokens are used, but the 60/30/10 balance could not be verified without captures. |
| 4. Typography | 2/4 | Detail styles mix five explicit weights, including 950, alongside several size roles. |
| 5. Spacing | 3/4 | Layout mostly uses spacing tokens, with subscale literals and a fragile payment-page selector. |
| 6. Experience Design | 3/4 | Action and empty/error states are covered; lazy activity and payload loads lack progress feedback. |

**Overall: 16/24**

---

## Top 3 Priority Fixes

1. **Label the payment summary facts** — operators see a bare currency amount and customer name in the primary card — add visible “Charge amount” and “Billed customer” labels at the hero level.
2. **Put the selected customer records first** — the subscription, invoice, or payment list comes after an open payment-method section, while owner and processor ID are repeated in the summary list — move the selected record set directly below the peer tabs, remove duplicate summary rows, and leave payment methods collapsed initially.
3. **Show progress while lazy detail loads** — activity and raw payload requests keep the initial prompt until the LiveView event returns — expose an in-flight status (including `aria-busy`) for customer and payment activity/payload sections.

---

## Detailed Findings

### Pillar 1: Copywriting (3/4)

- **WARNING:** The payment hero renders the formatted amount and customer label as bare spans without labels ([charge_live.ex](../../../accrue_admin/lib/accrue_admin/live/charge_live.ex:241)). The summary list below correctly names charge amount and billed customer, but the primary card should make those facts self-describing.
- **WARNING:** Customer hero facts render `locale` and `timezone` as lowercase unlabeled text ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:334)); later summary rows repeat them under “Locale / timezone” ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:593)). Use one labeled instance.
- Action copy does a good job distinguishing confirmed, pending, failed, and unconfirmed outcomes, including the no-automatic-retry instruction ([copy/subscription.ex](../../../accrue_admin/lib/accrue_admin/copy/subscription.ex:14)). Empty and unavailable states are also present in the customer and payment compositions.

### Pillar 2: Visuals (2/4)

- **WARNING:** The customer card already shows active scope, current Admin, billed owner, customer/provider IDs, locale, and timezone ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:308)). The following summary list repeats owner, processor ID, and locale/timezone ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:353)). This adds visual noise to the first scan.
- **WARNING:** The selected customer record list is below the payment-method disclosure, which is open by default, and the access/tax sections ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:355), [customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:435)). That order makes the primary customer-to-record path harder to find.
- The shared summary card provides a clear title/status/facts structure, and named native disclosures preserve a path to technical evidence. Visual hierarchy is weakened by the duplicated and reordered customer content above.

### Pillar 3: Color (3/4)

- **WARNING:** Color balance and the 60/30/10 distribution could not be assessed because all three screenshots failed. Findings here are code-derived.
- The audited renderers use semantic component classes rather than inline color values. The shared stylesheet has two distinct hardcoded color literals (`#94a6f8`, `#f4f7fa`); status surfaces otherwise use semantic status tokens, for example warning and success tokens in the summary styles ([app.css](../../../accrue_admin/assets/css/app.css:5903)). No evidence of accent overuse was established from code alone.

### Pillar 4: Typography (2/4)

- **WARNING:** The shared detail stylesheet uses several size roles: `2xl` for the summary title, `sm` for hero facts and values, `xs` for summary keys, and `lg` for section titles ([app.css](../../../accrue_admin/assets/css/app.css:5861), [app.css](../../../accrue_admin/assets/css/app.css:6549), [app.css](../../../accrue_admin/assets/css/app.css:6649)). These roles are token-backed.
- **WARNING:** Detail-region rules include five explicit weights—600, 800, 850, 900, and 950. In the audited subscription page, the activity audit heading is weight 950 while the summary title and normal section headings use 600 ([app.css](../../../accrue_admin/assets/css/app.css:5861), [app.css](../../../accrue_admin/assets/css/app.css:6664)). Reduce the number of visible weights or map them to a smaller set of named roles.

### Pillar 5: Spacing (3/4)

- **WARNING:** Main summary rows use the shared spacing scale, including `--ax-space-md` padding and `--ax-space-sm`/`--ax-space-md` gaps ([app.css](../../../accrue_admin/assets/css/app.css:6522)). However, the shared stylesheet contains 150 literal spacing declarations alongside 380 spacing-token references; detail rules include micro-values such as `0.03125rem`, `0.3125rem`, and `0.375rem` ([app.css](../../../accrue_admin/assets/css/app.css:5894), [app.css](../../../accrue_admin/assets/css/app.css:6614)). Consolidate these exceptions where they do not serve a measured alignment need.
- **WARNING:** Payment reflow styles select the page with `:has(> section[aria-label="Charge details"])` ([app.css](../../../accrue_admin/assets/css/app.css:7777)). A copy or accessibility-label change can silently remove its container and stacking rules. Add a stable payment-detail class and target it directly.
- The detail pages use container queries to stack rows at narrow widths ([app.css](../../../accrue_admin/assets/css/app.css:7813)); this is a sound responsive foundation. Screenshots were unavailable, so rendered spacing at the required widths was not visually checked here.

### Pillar 6: Experience Design (3/4)

- **WARNING:** Customer and payment activity/payload sections use `phx-click` lazy loading, but the unloaded branch only says “Open this section to load…” and exposes no pending state or `aria-busy` marker ([customer_live.ex](../../../accrue_admin/lib/accrue_admin/live/customer_live.ex:480), [charge_live.ex](../../../accrue_admin/lib/accrue_admin/live/charge_live.ex:340)). Add progress feedback for the interval before the event returns.
- The action result uses `role="status"` and `aria-live="polite"` ([subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:411)); action confirmation has disabled and `phx-disable-with` states ([subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:588)). Empty records, unavailable evidence, error messaging, and exact-ID copy controls are present.
- Interaction capture was off by configuration. No interaction state is claimed from this audit; these findings are code-derived. Phase evidence records prior mounted keyboard, focus, and responsive checks, but this review did not replay them.

---

## Files Audited

- `accrue_admin/lib/accrue_admin/live/customer_live.ex`
- `accrue_admin/lib/accrue_admin/live/subscription_live.ex`
- `accrue_admin/lib/accrue_admin/live/charge_live.ex`
- `accrue_admin/lib/accrue_admin/copy.ex`
- `accrue_admin/lib/accrue_admin/copy/subscription.ex`
- `accrue_admin/lib/accrue_admin/components/detail.ex`
- `accrue_admin/lib/accrue_admin/components/id_badge.ex`
- `accrue_admin/lib/accrue_admin/components/overlay.ex`
- `accrue_admin/lib/accrue_admin/components/timestamp.ex`
- `accrue_admin/lib/accrue_admin/components/timeline.ex`
- `accrue_admin/assets/css/app.css`
- `accrue_admin/storybook/_support/customer_page_scenarios.ex`
- `accrue_admin/storybook/_support/payment_page_scenarios.ex`
- `accrue_admin/storybook/_support/subscription_page_scenarios.ex`
- `storybook/pages/customer.story.exs`
- `storybook/pages/payment.story.exs`
- `storybook/pages/subscription.story.exs`

## Audit Follow-up — 2026-11-05

The three priority findings above were addressed after the audit:

| Finding | Follow-up change | Verification |
|---------|------------------|--------------|
| Payment facts need visible labels | Payment hero facts now read “Charge amount” and “Billed customer”. | Charge LiveView owner and final Phase 252/253 acceptance. |
| Customer scan repeats facts and hides selected records below secondary content | Customer subscription/invoice/payment records now follow the peer tabs; owner, processor ID, and locale/timezone duplicates were removed from the summary list; payment methods start collapsed. | Customer LiveView ordering/duplicate assertions and final Phase 252/253 acceptance. |
| Lazy activity/payload reads need progress and failure feedback | Customer and payment activity/payload sections expose `aria-busy`, announced loading/error states, and remain open on error. Per-request refs reject stale completions; refreshes clear cached evidence. | Customer, charge, and entitlements owners passed 72 tests; final Phase 252/253 acceptance and Core/Admin/Portal compatibility passed. |

The **16/24** score remains the original code-derived audit score; it was not recalculated after these changes. The audit screenshots remain unavailable, and this follow-up does not claim a fresh visual capture or adopter preference. The three minor recommendations in the detailed findings remain observations outside the priority remediation set.

## Customer/Subscription Gap Follow-up — 2026-11-10

Plan 08 implements the bounded customer/subscription hierarchy repair. The customer screen now places the billing overview before peer record tabs; the subscription screen keeps scope, billed customer/owner, lifecycle and provider status, current-period answer, and available actions in the primary area, with provider and record facts under a closed disclosure. Both pages preserve exact owner type and ID and state that host human identity is unavailable. No CSS source adjustment was needed after browser measurement.

The required automated checks passed: mounted and page-slice contracts (33 mounted tests, 8 DB-free tests), production/story parity (36 tests), asset/theme owners (32 tests), deterministic Storybook CSS composition, and the serial browser suite (18 passed, 10 expected skips, 0 failures in 14.2 minutes). The browser suite includes the component kitchen axe surface. Its detail matrix covered 320, 321, 768, 1280, and embedded 320 CSS px in both light and dark themes; keyboard focus, disclosures, and responsive overflow passed. The Storybook matrix took 12.1 minutes of the 14.2-minute browser run. The existing desktop-only cases are skipped in the mobile project, and the empty ratchet guard table is skipped by design. The offline build completed from the shared source, while generated Admin CSS/JS remained byte-identical to tracked output; Storybook CSS recomposition also matched its embedded Admin bundle.

The before screenshot was shown inline during execution but is not available as a file. The after capture is `/private/tmp/accrue-257-08-customer-after.png`: `/billing/dev/storybook/pages/customer?tab=launch`, customer launch scenario, 1280×900 CSS px, System theme under dark system emulation, 100% browser zoom. This capture records presentation only. The earlier **16/24** six-pillar score remains historical, and neither browser evidence nor this screenshot establishes post-fix operator comprehension.

The required post-fix review remains open until a support/billing operator can explain the billed owner and identity limitation, exact target, status, supported next step, and return context. The isolated fake-provider review page and direct instructions are in `257-UAT-RUNBOOK.md`.

## Finding Closure — 2026-11-10

This is a bounded closure check of the subscription findings above, using the supplied final desktop first-scan and 320 px captures. It does not assign a new score. The earlier **16/24 is historical and predates these fixes**; real operator/adopter comprehension remains unmeasured and non-blocking.

| Earlier finding | Closure evidence |
|---|---|
| Fixture dates looked stale against the review date | **Closed.** The current-period row shows Nov 1–Nov 30, 2026 and renewal Nov 30, 2026, consistent with the injected Nov 10 as-of date. |
| Subscription action followed a long primary fact list | **Closed.** The desktop first scan and 320 px view show the lifecycle badge in the title card, five primary rows (scope, billed customer, billed owner, current period, renewal), and the action band before the closed Billing and record details disclosure. |
| Provider/local diagnostics competed with the task answer | **Closed for hierarchy.** Exact provider status, local ID, plan/price, quantity, unavailable MRR and setup diagnostics remain secondary. No provider plan name or recurring amount was inferred from an invoice amount or entitlement mapping. |
| Blue default-brand fallback was treated as a color warning | **Not a defect in this scope.** The unset-brand fallback is an intentional, separately tested compatibility path; it is not the explicit Accrue-profile capture reviewed here. |

**Remaining data limit:** `mrr_summary/1` still returns “Unavailable.” The screenshots correctly keep this and the exact `price_cadence_basic` diagnostic secondary. Neither the invoice amount nor entitlement-plan mapping proves subscription MRR or a provider plan name; showing those would require a supported projection or lookup.

**Verification reported by the parent, not rerun for this closure:** 898 full Admin tests, 36 catalog checks, 8 database-free checks, and 10 final browser checks passed. Reported browser coverage includes future-renewal assertion, reset-derived access, first-desktop-scan action placement, exact review dismissal/return in both projects, themes, reflow, and state accessibility. No manual adopter pass is claimed.
