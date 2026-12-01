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
- ✅ **v1.72 Admin Invoice Investigation and Storybook Reliability** — Phases 266–268 (completed locally 2026-11-29) — [archive](milestones/v1.72-ROADMAP.md)
- **v1.73 Admin UI Consistency** — Phases 269–272 (active)

## v1.73 Admin UI Consistency

Start from the existing Admin inventory. Make shared patterns consistent when they serve the same job, and record the reason for any variant. Use realistic Storybook examples at each phase. Preserve scope, permissions, and uncertainty in mounted Admin.

| Phase | Goal | Success criteria | Requirements |
|---|---|---|---|
| 269. Admin pattern inventory and Webhooks pilot | Find, inspect, and return from a failed delivery | Completed. [Shared patterns](phases/269-admin-pattern-inventory-and-webhook-replay/269-INVENTORY.md) · [Webhooks verification](phases/269-admin-pattern-inventory-and-webhook-replay/269-VERIFICATION.md) | CONS-01, CONS-02 |
| 270. Collection controls and results | Find and narrow billing records consistently | Share the layout for search, More filters, results counts, and collection states. Preserve controls that serve different jobs, with representative examples in Storybook. | CONS-03 |
| 271. Record details and actions | Identify a record and act with context | Align record navigation, summary cards, disclosures, and feedback. Verify the differences needed for payment, invoice, subscription, and webhook actions. | CONS-04 |
| 272. Storybook consistency review | Browse and compare the actual Admin UI | Verify ordinary, failure, and stress specimens at relevant sizes. Refresh the seeded Storybook for owner feedback before audit and archive. | CONS-05 |

**Scope:** Existing Accrue Admin tasks and Storybook. Start from the [current job inventory](milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-CATALOG.json) and the [failed-delivery recommendation](milestones/v1.72-phases/268-seeded-storybook-review-and-next-admin-priority/268-NEXT-JOB.md). New billing capabilities, CLI/API, and Portal work are outside this milestone.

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

<details>
<summary>✅ v1.71 Systematic Admin UI Quality — COMPLETED LOCALLY 2026-11-25</summary>

Audit Events preserves filtered billing handoffs. Payment shows the eligible refund entry and meaningful outcomes. Invoice and Recent activity compose their investigation and return paths. The seeded Storybook feedback led to verified invoice queue changes and the Event walkthrough now uses native reviewer styling.

[Audit](milestones/v1.71-MILESTONE-AUDIT.md) · [Requirements](milestones/v1.71-REQUIREMENTS.md) · [Phase records](milestones/v1.71-phases/)

</details>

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
| 1 | Review Webhooks failed delivery and replay. | Active in Phase 269. The composed walkthrough repeats control IDs across steps. |
| 2 | Continue through remaining Admin jobs, ranked by reproduced operator impact. | Phase 268 re-ranks Recovery, Webhooks, Connect, and coupons. A blocked decision, inaccessible action, shared regression, or new owner/adopter observation can reopen the affected job. Use the [realistic scenarios](notes/2026-11-21-admin-storybook-realistic-billing-scenarios.md) and [adversarial rubric](notes/2026-11-21-admin-storybook-adversarial-review.md). |
| 3 | Reassess remaining visual evidence limits and curated stories after selected jobs improve. | New evidence can change a design decision or verify a selected fix; no screenshot-count target. |
| 4 | Consider host-brand-aware Portal customer journeys. | Admin work has diminishing returns and a concrete adopter or host need authorizes a separate scope. |

Consider the [Needs attention queue seed](seeds/SEED-261121-td4-billing-operator-work-queue.md) when operators repeatedly miss actionable work across existing destinations. Consider the [agent-facing CLI seed](seeds/SEED-261125-113-agent-facing-cli-api.md) at a later kickoff after the owner calls diminishing returns on Admin work and concrete adopter or operational evidence supports it.

## Next

Align the collection toolbars and results using the [shared pattern inventory](phases/269-admin-pattern-inventory-and-webhook-replay/269-INVENTORY.md#collections).
