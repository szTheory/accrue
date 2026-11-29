# Roadmap: Accrue

## Milestones

- ✅ **v1.47 ENT-10 Polish + Adopter-Proof Completeness** — Phases 154–158 (2026-05-31) — [archive](milestones/v1.47-ROADMAP.md)
- ✅ **v1.48 Release Readiness + Stable Core Posture** — Phases 159–162 (2026-06-01) — [archive](milestones/v1.48-ROADMAP.md)
- ✅ **v1.49 Realistic Demo App & Adoption Evidence** — Phases 163–166 (2026-06-02) — [archive](milestones/v1.49-ROADMAP.md)
- ✅ **v1.50 Admin UI Foundation** — Phases 167–173 (2026-06-02) — [archive](milestones/v1.50-ROADMAP.md)
- ✅ **v1.51 Admin UI: Depth Pass** — Phases 174–179 (2026-06-04) — [archive](milestones/v1.51-ROADMAP.md)
- ✅ **v1.52 Brand System** — Phases 180–186 (2026-06-14) — [archive](milestones/v1.52-ROADMAP.md)
- ✅ **v1.53 Admin UI Design-System Hardening** — Phases 187–192 (2026-06-20) — [archive](milestones/v1.53-ROADMAP.md)
- ✅ **v1.54 Admin UI Page-Level Streamlining & Storybook** — Phases 193–200 (2026-07-01) — [archive](milestones/v1.54-ROADMAP.md)
- ✅ **v1.55 OSS Quality Evaluation & Hardening Roadmap** — Phases 201–204 (2026-07-03) — [archive](milestones/v1.55-ROADMAP.md)
- ⏸️ **v1.56 Admin UI Ratchet: Automated Adversarial Design Evaluation** — Phases 205–208 (parked 2026-07-19) — [archive](milestones/v1.56-ROADMAP.md)
- ✅ **v1.57 Admin Operator Control Plane (SEED-004 M1)** — Phases 209–211 (2026-07-30) — [archive](milestones/v1.57-ROADMAP.md)
- ✅ **v1.58 lattice_stripe 2.x Bump & Stripe-Native Entitlements Sync** — Phases 212–214.2 (2026-07-31) — [archive](milestones/v1.58-ROADMAP.md)
- ✅ **v1.59 Account-Scoped Multi-Rail & Offline Entitlements** — Phases 215–222 (2026-08-05) — [archive](milestones/v1.59-ROADMAP.md)
- ⏸️ **v1.60 First-Adopter iOS Bridge & Proof** — Phases 223–224 verified; remaining scope deferred (2026-08-08) — [archive](milestones/v1.60-ROADMAP.md)
- ✅ **v1.61 CI Evidence & Critical-Path Hardening** — Phases 225–228 (2026-09-12) — [archive](milestones/v1.61-ROADMAP.md)
- ✅ **v1.62 Release Integration & Repository Hygiene** — Phases 229–232 (2026-09-18) — [archive](milestones/v1.62-ROADMAP.md)
- ✅ **v1.63 Admin and Portal UI Refinement** — Phases 233–239 (shipped 2026-10-09) — [archive](milestones/v1.63-ROADMAP.md)
- ✅ **v1.64 Admin Operator UI Cleanup** — Phases 240–243 (shipped 2026-10-10) — [archive](milestones/v1.64-ROADMAP.md)
- ✅ **v1.65 Accrue Admin Language & Consistency** — Phase 244 (completed 2026-10-11) — [archive](milestones/v1.65-ROADMAP.md)
- ✅ **v1.66 Admin Usability and Visual Consistency** — Phases 245–248 (completed 2026-10-12) — [archive](milestones/v1.66-ROADMAP.md)
- ✅ **v1.67 Integration & CI Green** — Phases 249–251 (shipped 2026-10-26, released 1.7.0) — [archive](milestones/v1.67-ROADMAP.md)
- ✅ **v1.68 UI Storybook Stress Testing** — Phases 252–254 (completed 2026-11-04) — [archive](milestones/v1.68-ROADMAP.md)
- ✅ **v1.69 Audience & Brand-Aligned Admin Experience** — Phases 255–258 (completed 2026-11-20; 18 phases, 101 plans) — [archive](milestones/v1.69-ROADMAP.md)
- ✅ **v1.70 Admin UI Quality Continuation** — Phases 259–261 (completed locally 2026-11-21) — [archive](milestones/v1.70-ROADMAP.md)
- ✅ **v1.71 Systematic Admin UI Quality** — Phases 262–265 (completed locally 2026-11-25) — [archive](milestones/v1.71-ROADMAP.md)
- 🚧 **v1.72 Admin Invoice Investigation and Storybook Reliability** — Phases 266–268 (approved 2026-11-25)

## v1.72 — Admin Invoice Investigation and Storybook Reliability

**Status:** All three phases are verified. The owner feedback correction is complete. Milestone audit and archive are pending. Numbering continues from the [v1.71 archive](milestones/v1.71-ROADMAP.md).

**Goal:** Make the composed Event and Recent activity walkthroughs reliable to navigate, then review how invoice detail explains the remaining balance and collection state after opening an invoice from the filtered queue.

[Requirements](REQUIREMENTS.md) · [Kickoff, evidence, and priorities](notes/2026-11-21-admin-ui-quality-continuation.md#v172-kickoff-and-next-priorities)

## Phases

- [x] **Phase 266: Event and Recent activity walkthrough reliability** — Resolve controls and references within their intended Storybook step. (completed 2026-11-26)
- [x] **Phase 267: Invoice detail explanation and filtered return** — Review and improve the investigation of an invoice's balance and collection state where evidence warrants a change. (completed 2026-11-26)
- [x] **Phase 268: Seeded Storybook review and next Admin priority** — Review affected walkthroughs with the owner and rank the next job before audit and archive. (completed 2026-11-29)

<details>
<summary>✅ v1.69 Audience & Brand-Aligned Admin Experience — COMPLETED 2026-11-20</summary>

**Result:** 16/16 requirements, 17/18 phase verifications passed, five of five expected integration flows wired. The milestone audit is `tech_debt` because the owner accepted the specific Phase 257.13 visual-evidence gap and Nyquist coverage remains partial. Operator comprehension remains unmeasured.

| Phase | Plans | Disposition |
|---|---:|---|
| 255 — Audience Jobs & Journey Priorities | 1/1 | Verification passed |
| 256 — Brand-Aligned Admin Shell & Navigation | 6/6 | Verification passed |
| 256.1 — Comprehensive JTBD-Led Admin Inventory and Phoenix Storybook Map | 22/22 | Verification passed |
| 257 — Customer & Subscription Investigation Experience | 8/8 | Verification passed |
| 257.1 — Admin Scenario Design Review and Coverage | 12/12 | Verification passed |
| 257.2 — Admin Shared Pattern Remediation | 6/6 | Verification passed |
| 257.3 — Shared Filter and Toolbar Stability | 6/6 | Verification passed |
| 257.4 — Record Identity and Copy Affordances | 4/4 | Verification passed |
| 257.5 — Collection Summaries and Empty/Loading/Error States | 7/7 | Verification passed |
| 257.6 — Recovery Queue and Recorded-Outcome Truth | 5/5 | Verification passed |
| 257.7 — Activity, Actor, and Return Context | 4/4 | Verification passed |
| 257.8 — Webhook Failure and Replay Reachability | 2/2 | Verification passed |
| 257.9 — Connected-Account Readiness and Attention | 3/3 | Verification passed |
| 257.10 — Commercial Coupon and Promotion-Code Recovery | 3/3 | Verification passed |
| 257.11 — Coherent Customer-to-Subscription Investigation | 3/3 | Verification passed |
| 257.12 — Phoenix Storybook Specimens and Contract Documentation | 4/4 | Verification passed |
| 257.13 — Residual Billing Detail Evidence and Legibility | 4/4 | `gaps_found`; owner accepted 136/142 visual cases as unassessed |
| 258 — Audience-Led Demo and Developer Entry | 1/1 | Verification passed |

**Evidence boundary:** Six Phase 257.13 cases have exact current visual-region matches; 136 remain unassessed. No full visual equivalence, live-provider outcome, deployment, publication, remote CI run, or measured operator comprehension is claimed. See the [audit](milestones/v1.69-MILESTONE-AUDIT.md) and [state record](STATE.md).

</details>

<details>
<summary>✅ v1.70 Admin UI Quality Continuation — COMPLETED LOCALLY 2026-11-21</summary>

All six requirements and three phase verifications passed. The payment and refund pilot prioritizes billed facts and results, and related billing links restore filtered return. The final checkpoint ranks Audit Events subject-link return first for the next Admin scope.

[Audit](milestones/v1.70-MILESTONE-AUDIT.md) · [Requirements](milestones/v1.70-REQUIREMENTS.md) · [Phase records](milestones/v1.70-phases/)

</details>

## Phase Details

### Phase 266: Event and Recent activity walkthrough reliability

**Goal:** A reviewer can use the controls in either composed job and reach the intended step.
**Depends on**: None
**Requirements**: UIQ-14
**Success criteria**:

1. Both composed documents have unique IDs. Rendered labels, focus targets, disclosure references, and applicable control targets resolve exactly once within the intended specimen. Walkthrough links still reach their intended step anchors.
2. The retained step anchors, links and inert preview controls still serve the same walkthrough tasks. Relevant mounted IDs and verified scoped handoffs keep their behavior.
3. Reuse the Invoice and Payment precedent where it fits. Recheck the changed shared owners and affected consumers using a focused browser check and matching mounted evidence. [Tracked issue](todos/pending/2026-11-25-admin-storybook-event-activity-composed-ids.md)

### Phase 267: Invoice detail explanation and filtered return

**Goal:** A billing operator can trace what remains due and what Accrue knows about collection, then resume the same invoice queue.
**Depends on**: Phase 266
**Requirements**: UIQ-15, UIQ-16
**Success criteria**:

1. Review `flow.invoice-investigation` from the filtered queue through the matching detail and back. Identify the operator's question, visible evidence, retained controls, eligibility, and outcomes. Correct observed gaps in purpose, hierarchy, wording, or reachability and record what the review supports retaining.
2. The ordinary, partial-payment, and applicable failure or missing-evidence examples make balance, payment history, due date, and any relevant tax or ownership context legible. Explain missing cause data plainly and preserve the distinctions between an absent due date and an unavailable fact, and between unloaded activity and confirmed empty history.
3. The reviewed job keeps its authorized owner and supported query on return. Changed affordances and meaningful states are visible in the composed preview. Confirm the current fixture's return filter before reusing older browser assertions. Use existing scoped mounted coverage for unchanged claims and focused Fake-backed checks for affected behavior. [Phase 265 review](milestones/v1.71-phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-UI-REVIEW.md#next-supported-job)

### Phase 268: Seeded Storybook review and next Admin priority

**Goal:** Resolve in-scope feedback on the selected work and make the next Admin priority a decision supported by current evidence.
**Depends on**: Phase 267
**Requirements**: UIQ-17, UIQ-18
**Success criteria**:

1. Finish agent first-pass and independent review, plus affected automated checks. Refresh the stable seeded Phoenix Storybook in the background and verify the representative ordinary, failure, and stress examples. Share direct links with a short walkthrough before final audit and archive.
2. Link owner observations to the catalog, job, scenario, and owning source. Fix and recheck in-scope findings in one bounded pass unless a specific defect warrants reopening. Bring scope-changing feedback to the owner for a decision. Owner feedback informs design judgment. Operator comprehension remains unmeasured.
3. Re-rank Recovery and Webhooks alongside other open Admin work by operator impact, shared reach, evidence confidence, and cost. Record supported next work, deferred findings with reopening evidence, and a stop recommendation if remaining benefit no longer justifies the cost.

<details>
<summary>✅ v1.71 Systematic Admin UI Quality — COMPLETED LOCALLY 2026-11-25</summary>

Audit Events preserves filtered billing handoffs. Payment shows the eligible refund entry and meaningful outcomes. Invoice and Recent activity compose their investigation and return paths. The seeded Storybook feedback led to verified invoice queue changes and the Event walkthrough now uses native reviewer styling.

[Audit](milestones/v1.71-MILESTONE-AUDIT.md) · [Requirements](milestones/v1.71-REQUIREMENTS.md) · [Phase records](milestones/v1.71-phases/)

</details>

## Progress

| Phase | Plans Complete | Status | Completed |
|---|---|---|---|
| 266. Event and Recent activity walkthrough reliability | 1/1 | Complete    | 2026-11-26 |
| 267. Invoice detail explanation and filtered return | 1/1 | Complete    | 2026-11-26 |
| 268. Seeded Storybook review and next Admin priority | 1/1 | Complete    | 2026-11-29 |

## Planning Doctrine

Accrue remains in **stable-core / demand-driven expansion** posture. New feature milestones require a concrete adopter failure mode, correctness/security/data-loss risk, repeated support issue, operational failure, or explicit strategy change recorded in `PROJECT.md` or `STRATEGY.md`.

Historical friction-backlog anchors remain canonical in the [v1.17 inventory](research/v1.17-FRICTION-INVENTORY.md): [INT-10 / Phase 63](research/v1.17-FRICTION-INVENTORY.md#backlog--int-10-phase-63), [BIL-03 / Phase 64](research/v1.17-FRICTION-INVENTORY.md#backlog--bil-03-phase-64), and [ADM-12 / Phase 65](research/v1.17-FRICTION-INVENTORY.md#backlog--adm-12-phase-65).

Deferred StoreKit, Crosswake physical-device, and Admin UI ratchet work must be explicitly re-scoped by a future milestone before execution. Google Play remains backlogged in SEED-007 until Android is scheduled or a second adopter requires it.

## Separate Maintenance Candidate — GSD Quick

**HIGH:** `accrue_events.inserted_at` still depends on the Postgres session timezone. This is a separate, bounded correctness change for `$gsd-quick`; fixed Storybook clocks do not resolve it. Do not expand it into v1.71 or let UI work make it disappear from the roadmap. The remaining v1.67 future items stay recorded in [its requirements archive](milestones/v1.67-REQUIREMENTS.md#future-requirements).

## Rolling UI Roadmap

These are directional priorities, not approved future milestones. Refresh them at each milestone kickoff using current source, JTBD evidence, owner feedback, cost, and unresolved findings.

| Priority | Candidate horizon | Entry trigger |
|---|---|---|
| 1 | **v1.72 approved:** Event and Recent activity preview IDs, invoice detail explanation, and seeded review. | Phase 265 reproduced Event ID collisions and recorded Activity warnings. Invoice detail is the next review question after the invoice queue changes. |
| 2 | Continue through remaining Admin jobs, ranked by reproduced operator impact. | Phase 268 re-ranks Recovery, Webhooks, Connect, and coupons. A blocked decision, inaccessible action, shared regression, or new owner/adopter observation can reopen the affected job. Use the [realistic scenarios](notes/2026-11-21-admin-storybook-realistic-billing-scenarios.md) and [adversarial rubric](notes/2026-11-21-admin-storybook-adversarial-review.md). |
| 3 | Reassess remaining visual evidence limits and curated stories after selected jobs improve. | New evidence can change a design decision or verify a selected fix; no screenshot-count target. |
| 4 | Consider host-brand-aware Portal customer journeys. | Admin work has diminishing returns and a concrete adopter or host need authorizes a separate scope. |

Consider the [Needs attention queue seed](seeds/SEED-261121-td4-billing-operator-work-queue.md) when operators repeatedly miss actionable work across existing destinations. Consider the [agent-facing CLI seed](seeds/SEED-261125-113-agent-facing-cli-api.md) at a later kickoff after the owner calls diminishing returns on Admin work and concrete adopter or operational evidence supports it.

## Next

Run the v1.72 milestone audit and archive after the completed [Phase 268 owner checkpoint](phases/268-seeded-storybook-review-and-next-admin-priority/268-OWNER-REVIEW.md). The [next-job assessment](phases/268-seeded-storybook-review-and-next-admin-priority/268-NEXT-JOB.md) recommends Webhooks failed delivery and replay at the next approved kickoff. The [working priorities](notes/2026-11-21-admin-ui-quality-continuation.md#v172-kickoff-and-next-priorities) and [SEED-010](seeds/SEED-010-admin-ui-quality-continuation.md) carry forward.
