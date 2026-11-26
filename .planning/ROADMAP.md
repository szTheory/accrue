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
- 🚧 **v1.71 Systematic Admin UI Quality** — Phases 262–265 (approved 2026-11-21)

## v1.71 — Systematic Admin UI Quality

**Status:** Approved; Phases 262–264 complete; Phase 265 planned execution and the owner feedback checkpoint are complete, with final phase verification pending. Numbering continues from the authoritative v1.70 Phase 261 archive.

## Phases

- [x] **Phase 262: Audit Events record handoff and filtered return** — Inspect a billing record and resume the same authorized, filtered Audit Events list. (completed 2026-11-22)
- [x] **Phase 263: Payment/refund action visibility and flow parity** — Make the actual refund entry, review, and truthful outcomes reviewable through a safe Storybook path. (completed 2026-11-22)
- [x] **Phase 264: Invoice and Recent activity handoffs** — Complete one realistic investigation handoff with clear identity, language, recovery, and return context. (completed 2026-11-23)
- [x] **Phase 265: Shared UI quality and owner feedback checkpoint** — Planned work and invoice feedback iteration complete; final phase verification remains before milestone audit/archive. (completed 2026-11-25)

**Milestone goal:** Improve selected existing Admin operator jobs through adversarial Phoenix Storybook slices, then carry the proven method and remaining priorities into future milestones. The existing catalog is the map; story counts and passing render checks do not establish job quality or visible action coverage.

**Requirements:** [v1.71 requirement set](REQUIREMENTS.md) (`UIQ-07`–`UIQ-13`; each mapped once). [Approved scope and upstream research synthesis](notes/2026-11-21-admin-ui-quality-continuation.md) · [Canonical catalog vocabulary](notes/2026-11-21-admin-ui-quality-continuation.md#canonical-admin-ui-catalog-vocabulary).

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

### Phase 262: Audit Events record handoff and filtered return

**Goal**: An Admin operator can inspect a supported billing subject from Audit Events and resume the same filtered investigation without changing the authorized owner scope.
**Depends on**: Nothing (first phase of v1.71)
**Requirements**: UIQ-07, UIQ-08
**Success Criteria** (what must be TRUE):
1. An operator can follow each retained collection Subject or Event-detail billing path to its supported record and return to the same event criteria; the selected paths have clear, task-serving labels.
2. Invalid, foreign, unavailable, or unauthorized destinations do not replace the current authorized owner scope or imply access to a record the operator cannot inspect.
3. A realistic billing-related event makes the actual retained entry action, billing record, and return context visible in the composed Storybook job; competing or duplicate destinations are consolidated or have a clear reason to remain.
4. Mounted navigation/authorization evidence is distinct from the static Storybook review, so a successful render is not presented as proof of the server interaction.
**Plans**: 3/3 plans complete
**UI hint**: yes

Plans:
- [x] 262-03-PLAN.md

**Wave 1**
- [x] 262-01-PLAN.md — Preserve filtered return through both authorized billing Subject paths.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 262-02-PLAN.md — Show the coherent invoice event job, safe alternatives, and source-linked review evidence.

### Phase 263: Payment/refund action visibility and flow parity

**Goal**: A reviewer can start at the real refund affordance and inspect the existing guarded refund job and truthful outcomes in Storybook without dispatching a provider action.
**Depends on**: Phase 262
**Requirements**: UIQ-09, UIQ-10
**Success Criteria** (what must be TRUE):
1. An eligible Payment Storybook scenario visibly exposes the actual **Refund charge** entry affordance and leads coherently to the review example; applicable ineligible scenarios make absence or disabled state understandable.
2. The selected job exposes consequential review and outcome branches, including confirmed, pending/unknown, or failure states where applicable, with consistent payment identity, amount/currency, and next step.
3. Storybook action affordances remain inert with respect to billing dispatch; mounted evidence establishes the actual interaction, authorization, and fresh-target validation at their existing owners.
4. The whole-job review reconciles source actions against visible and reachable controls and outcomes, so a catalog row or direct-link state cannot hide a missing entry step.
**Plans**: 3/3 plans complete
- [x] 263-01-PLAN.md
- [x] 263-02-PLAN.md
- [x] 263-03-PLAN.md
**UI hint**: yes

### Phase 264: Invoice and Recent activity handoffs

**Goal**: An Admin operator can complete realistic invoice and Recent activity investigation handoffs and recover or return with the task context intact.
**Depends on**: Phase 263
**Requirements**: UIQ-11
**Success Criteria** (what must be TRUE):
1. One realistic ordinary invoice job and one Recent activity job lead through their supported handoffs to the relevant record and back to task context, with recognizable identity and visible actions at every retained step.
2. Plain domain language, decisive facts, reading order, and related links serve each operator question in the complete composition; affected patterns remain usable at selected meaningful narrow/theme states.
3. Each selected job has a useful failure or missing-evidence branch that explains what is known and offers a supported next step without inventing certainty or an outcome.
**Plans**: 2/2 plans complete
**UI hint**: yes

Plans:
**Wave 1**
- [x] 264-01-PLAN.md — Follow Recent activity through its exact Event and Invoice, with an inert unavailable-read alternative.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 264-02-PLAN.md — Complete the invoice job and recovery states, then verify and disposition both composed jobs.

### Phase 265: Shared UI quality and owner feedback checkpoint

**Goal**: The selected Admin jobs present a coherent shared interface, and the owner can review and refine the finished Storybook work before final milestone audit/archive.
**Depends on**: Phase 264
**Requirements**: UIQ-12, UIQ-13
**Success Criteria** (what must be TRUE):
1. Confirmed repeated defects in the selected slices are corrected at their lowest useful shared owner, and adjacent consumers remain consistent after the change.
2. Every other source-backed finding has a clear remove, consolidate, reshape, retain-with-reason, or named-deferral disposition with its operator consequence and reopening evidence.
3. After the agent's first-pass review and checks, the owner receives the refreshed stable Storybook, direct links, and a short walkthrough of the ordinary job, meaningful failure, and dedicated stress cases; walkthrough controls remain visually distinct from the embedded Admin product, and feedback is linked to the catalog job/state/source.
4. In-scope owner corrections are fixed and rechecked before archive; scope-changing feedback receives an owner decision, and the remaining findings rank the next job without treating v1.71 completion as proof the whole Admin UI is finished.
**Plans**:
**Wave 1**
- [x] 265-01-PLAN.md — Invoice action and truthful balance question

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 265-02-PLAN.md — Payment shell ID namespace and composed actions

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 265-03-PLAN.md — Shared UI repairs, flow handoffs, and evidence dispositions

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 265-04-PLAN.md — Stable Storybook owner checkpoint and bounded feedback

**Cross-cutting constraints:** <!-- gsd:generated -->
- Repeated source repair and recheck remains stable and does not duplicate actions or IDs.
- Shared-file changes are dependency-ordered, do not race, and interruption leaves committed, tested tasks reviewable.

**UI hint**: yes

## Progress

| Phase | Plans Complete | Status | Completed |
|---|---|---|---|
| 262. Audit Events record handoff and filtered return | 3/3 | Complete    | 2026-11-22 |
| 263. Payment/refund action visibility and flow parity | 3/3 | Complete    | 2026-11-22 |
| 264. Invoice and Recent activity handoffs | 2/2 | Complete    | 2026-11-23 |
| 265. Shared UI quality and owner feedback checkpoint | 4/4 | Complete    | 2026-11-25 |

## Milestone Review Contract

Use the [comprehensive JTBD-led Admin catalog](milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-CATALOG.json) and [owner-feedback intake](notes/2026-11-11-admin-ui-owner-feedback.md). For each selected flow, derive real production actions, conditions, transitions, outcomes, and return paths; then verify the actual controls and decision-relevant content are visible and reachable in the right Storybook scenarios. Challenge task purpose, domain language, hierarchy/layout, cognitive burden, interaction, and shared reuse. Judge whether a control should be removed, consolidated, or reshaped instead of preserving existing UI by default.

Keep ordinary business data separate from named stress cases. Use source-applicable success, failure, pending/unknown, missing-evidence, eligibility/authorization, and boundary states. Check the whole job before its patterns and primitives. Reuse valid mounted evidence and run cheap syntax, fixture, and scoped consistency checks before long processes; remeasure changed consumers and use matched before/after images when a render can answer a design question. Any Docker-backed execution includes task-scoped cleanup and post-run inventory under the [Docker lifecycle note](notes/2026-11-19-docker-resource-cleanup.md).

**Owner checkpoint:** The owner received the refreshed Storybook links and supplied invoice-collection feedback on 2026-11-25. The bounded changes and evidence are recorded in [the Phase 265 owner review](phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-OWNER-REVIEW.md); UIQ-13 is complete. Feedback is specific to the invoice examples and does not establish operator comprehension or preference on the other linked flows. After clearing context, run `$gsd-autonomous` without `--to` for final phase verification and milestone audit/archive; do not repeat the invoice checkpoint.

**Boundaries:** Existing Admin jobs only. No new billing capability, Admin room/queue, Portal redesign, rebrand, Storybook migration, critique framework, or new UI/test dependency. Do not automatically replay the 136 accepted unassessed historical cases. Keep static story, mounted behavior, live-provider, and operator evidence claims distinct. Preserve the four retained historical working folders (200, 233, 240, 246); skip the unsafe unscoped kickoff `phases.clear` described in the [integrity note](notes/2026-11-21-admin-ui-quality-continuation.md#gsd-kickoff-integrity-note--21-november-2026).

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
| 1 | Deliver the approved Audit Events, refund-entry, invoice/activity, and shared-quality slices in v1.71. | Phases 262–265 select current source-backed task gaps and use adversarial action/state review rather than catalogue counts. |
| 2 | Continue through remaining Admin jobs; sequence Recovery, Webhooks, Connect, and coupons by reproduced operator impact. | Phase 265 ranks remaining findings. A specific blocked decision, clipped control, shared regression, or new owner/adopter observation can reopen the owning job. Start from the [Payment and refund feedback](notes/2026-11-21-admin-storybook-realistic-billing-scenarios.md) and [adversarial rubric](notes/2026-11-21-admin-storybook-adversarial-review.md). |
| 3 | Reassess remaining visual evidence limits and curated stories after selected jobs improve. | New evidence can change a design decision or verify a selected fix; no screenshot-count target. |
| 4 | Consider host-brand-aware Portal customer journeys. | Admin work has diminishing returns and a concrete adopter or host need authorizes a separate scope. |

Consider the [Needs attention queue seed](seeds/SEED-261121-td4-billing-operator-work-queue.md) when reviewing Admin priorities. Re-rank it if operators repeatedly miss actionable work across existing destinations. Keep the [agent-facing CLI seed](seeds/SEED-261125-113-agent-facing-cli-api.md) for a later kickoff after the owner judges the Admin/operator UI to be in a good spot or at diminishing returns; it needs concrete adopter or operational evidence and does not change v1.71 scope.

## Next

v1.71 is approved; Phases 262–264 are complete and Phase 265 planned execution is complete, pending final phase verification. The owner invoice review and bounded fixes are recorded in the [Phase 265 owner review](phases/265-shared-ui-quality-and-owner-feedback-checkpoint/265-OWNER-REVIEW.md). After clearing context, use `$gsd-autonomous` without `--to` for final verification and audit/archive. Phase 263's five plan prohibitions and two edge probes remain unresolved carry-forward flags per the owner's validation; do not treat that validation as resolving their underlying claims. Phase 264's three UI review findings and invoice-cause wording limit were Phase 265 inputs. The kickoff follows the [Phase 261 recommendation](milestones/v1.70-phases/261-diminishing-returns-checkpoint/261-NEXT-JOB.md), [source-backed synthesis](notes/2026-11-21-admin-ui-quality-continuation.md), and [SEED-010](seeds/SEED-010-admin-ui-quality-continuation.md).
