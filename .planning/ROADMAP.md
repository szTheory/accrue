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
- ✅ **v1.63 Admin and Portal UI refinement** — Phases 233–239 (shipped 2026-10-09) — [archive](milestones/v1.63-ROADMAP.md)
- ✅ **v1.64 Admin Operator UI Cleanup** — Phases 240–243 (shipped 2026-10-10) — [archive](milestones/v1.64-ROADMAP.md)
- ✅ **v1.65 Accrue Admin Language & Consistency** — Phase 244 (completed 2026-10-11) — [archive](milestones/v1.65-ROADMAP.md)
- ✅ **v1.66 Admin Usability and Visual Consistency** — Phases 245–248 (completed 2026-10-12) — [archive](milestones/v1.66-ROADMAP.md)
- ✅ **v1.67 Integration & CI Green** — Phases 249–251 (shipped 2026-10-26, released 1.7.0) — [archive](milestones/v1.67-ROADMAP.md)
- ✅ **v1.68 UI Storybook Stress Testing** — Phases 252–254 (completed 2026-11-04) — [archive](milestones/v1.68-ROADMAP.md)
- 🚧 **v1.69 Audience & Brand-Aligned Admin Experience** — Phases 255–258, with urgent Phase 256.1 inserted after Phase 256 (approved 2026-11-04; insertion 2026-11-06)

## Planning Doctrine

Accrue remains in **stable-core / demand-driven expansion** posture. New feature milestones require a concrete adopter failure mode, correctness/security/data-loss risk, repeated support issue, operational failure, or explicit strategy change recorded in `PROJECT.md` or `STRATEGY.md`.

Historical friction-backlog anchors remain canonical in the [v1.17 inventory](research/v1.17-FRICTION-INVENTORY.md): [INT-10 / Phase 63](research/v1.17-FRICTION-INVENTORY.md#backlog--int-10-phase-63), [BIL-03 / Phase 64](research/v1.17-FRICTION-INVENTORY.md#backlog--bil-03-phase-64), and [ADM-12 / Phase 65](research/v1.17-FRICTION-INVENTORY.md#backlog--adm-12-phase-65).

Deferred StoreKit, Crosswake physical-device, and Admin UI ratchet work must be explicitly re-scoped by a future milestone before execution. Google Play remains backlogged in SEED-007 until Android is scheduled or a second adopter requires it.

## Current Position

v1.69 has 16 requirements and 18 roadmap phases. Phases 255, 256, 256.1, 257, 257.1, 257.2, 257.3, and 257.4 are complete. Inventory/audit completion does not by itself close retained UI findings or establish design quality. The owner approved bounded follow-up phases 257.5–257.13 from the reviewed findings; Phase 258 remains downstream until required remediation is complete or a specific deferral consequence is explicitly accepted. See the [approved program](notes/2026-11-10-admin-design-review-program-proposal.md) and the [257.2 owner-approved assignment ledger](phases/257.2-admin-shared-pattern-remediation/257.2-FOLLOWUPS.md).

## v1.69 — Audience & Brand-Aligned Admin Experience

**Milestone goal:** Define evidence-backed audience jobs and build a comprehensive JTBD-led Phoenix Storybook map of every Admin surface and flow; use it to guide the `brandbook-v2` Admin experience while preserving host contracts.

**Scope:** Admin-first. Map developer/evaluator, Admin-user and Portal-customer jobs; label unsupported persona claims as hypotheses. Inventory every Admin area, section/subsection/group, reusable pattern, screen, state and end-to-end flow in Phoenix Storybook before further UI hierarchy polish. Audit components, pages and flows against JTBD, domain language, owner/authorization context, accessibility and `brandbook-v2`; then close the Phase 257 investigation gap, systematically review and remediate the existing Admin catalog, and align the demo/developer entry path. Portal journeys are mapped, with host-owned account policy and branding retained; Portal screen redesign is deferred. The current `:admin_branding` fallback and override behavior is the compatibility baseline. The brandbook version does not imply an Accrue package major release.

**Planning sources:** [approved requirements](REQUIREMENTS.md), [current project direction](PROJECT.md#current-milestone-v169-audience--brand-aligned-admin-experience), and the [Nov 4 brand, language and UI note](notes/2026-11-04-brand-language-ui-direction.md). SEED-004 contributes bounded information-hierarchy principles; SEED-009 contributes the production-shared composition and realistic-state method established by v1.68. The July v1.57 research is historical background; its old palette, typography and page-specific prescriptions do not override the new direction. Broad ecosystem research was explicitly skipped.

## Phases

- [x] **Phase 255: Audience Jobs & Journey Priorities** — Establish the evidence and ordered journeys that determine the bounded Admin redesign. (completed 2026-11-04)
- [x] **Phase 256: Brand-Aligned Admin Shell & Navigation** — Make priority work discoverable in the new visual system while retaining branding compatibility. (completed 2026-11-05)
- [x] **Phase 256.1: Comprehensive JTBD-Led Admin Inventory and Phoenix Storybook Map (INSERTED)** (completed 2026-11-10)
- [x] **Phase 257: Customer & Subscription Investigation Experience** — Deliver the redesigned investigation journey, precise copy and production-shared Storybook situations. (completed 2026-11-10)
- [x] **Phase 257.1: Admin Scenario Design Review and Coverage (INSERTED)** — Review every existing Admin job and applicable state against a concrete design contract. (completed 2026-11-12)
- [x] **Phase 257.2: Admin Shared Pattern Remediation (INSERTED)** — Repair repeated issues selected from the scenario review ledger; split remaining flow work into bounded phases. (completed 2026-11-13)
- [x] **Phase 257.3: Shared filter and toolbar stability** — Preserve useful filters, focus, ordering, and primary actions across collection jobs. (completed 2026-11-14)
- [x] **Phase 257.4: Record identity and copy affordances** — Make record/customer/owner identities, destinations, and copy feedback clear. (completed 2026-11-15)
- [x] **Phase 257.5: Collection summaries and empty/loading/error states** — Make counts, empty states, loading, retry, and completion summaries truthful. (completed 2026-11-15)
- [x] **Phase 257.6: Recovery queue and recorded-outcome truth** — Separate current retry work from recorded recovery outcomes and reporting. (completed 2026-11-17)
- [x] **Phase 257.7: Activity, actor, and return context** — Clarify event/actor context and distinguish Recent activity from Audit Events. (completed 2026-11-17)
- [x] **Phase 257.8: Webhook failure and replay reachability** — Make supported delivery recovery and replay outcomes reachable. (completed 2026-11-18)
- [x] **Phase 257.9: Connected-account readiness and attention** — Clarify account readiness, attention, filters, and detail recovery. (completed 2026-11-18)
- [x] **Phase 257.10: Commercial coupon and promotion-code recovery** — Clarify commercial identities, validity, results, and recovery states. (completed 2026-11-18)
- [x] **Phase 257.11: Coherent customer-to-subscription investigation** — Connect representative customer search results to subscription investigation. (completed 2026-11-18)
- [x] **Phase 257.12: Phoenix Storybook specimens and contract documentation** — Map inventoried JTBD Areas and Screens to useful, realistic specimens or explicit gaps. (completed 2026-11-19)
- [ ] **Phase 257.13: Residual billing detail evidence and legibility** — Improve remaining billing detail realism, hierarchy, spacing, contrast, and actions.
- [ ] **Phase 258: Audience-Led Demo & Developer Entry** — Align the demo identity, product pitch and first-hour path with the audience and implemented experience.

## Phase Details

### Phase 255: Audience Jobs & Journey Priorities

**Goal**: Maintainers can choose the Admin investigation work to redesign from a source-linked understanding of developers, Admin staff and Portal customers.
**Depends on**: Nothing (first phase of v1.69; builds on the archived v1.68 evidence)
**Requirements**: AUD-01, JRN-03
**Success Criteria** (what must be TRUE):
  1. A maintainer can compare audience and job statements for developers/evaluators, Admin engineers/support/billing staff, and Portal customers/billing managers, with a source, confidence and explicit unknowns for each material claim. Demonstration billing states and inferred personas are distinguishable from validated adopter evidence.
  2. A maintainer can follow ordered developer/evaluator and Admin investigation maps that name entry points, goals, actors, billed entities, relevant states, decisions, supported actions, outcomes, recovery and return destinations. These maps provide design inputs for later phases without claiming that the redesigned journeys are already delivered.
  3. A maintainer can inspect personal and organization Portal journey maps with separate human and billable identities and explicit host-owned account selection, fresh authorization and branding. Mapping these journeys requires no Portal behavior or presentation change.
  4. A maintainer can trace the selected customer/subscription investigation, its answer order and its bounded content priorities to the available evidence, with missing evidence and later validation triggers visible.
**Plans**: 1/1 plans complete

Plans:
- [x] 255-01-PLAN.md — Source-linked audience jobs, four ordered journeys, and bounded Admin answer priorities.

### Phase 256: Brand-Aligned Admin Shell & Navigation

**Goal**: Admin users can find priority investigation work in a job-based shell that supports the new Accrue identity while hosts retain their existing branding behavior.
**Depends on**: Phase 255
**Requirements**: IA-01, BRD-01, BRD-02
**Success Criteria** (what must be TRUE):
  1. An Admin user can enter the selected investigation through navigation and content hierarchy derived from the approved job map; existing route, deep-link and scope behavior remains valid.
  2. A maintainer can explicitly configure the Accrue identity through the supported Admin branding hooks and see `brandbook-v2` typography, palette and marks in the actual served shell and representative entry composition.
  3. An adopter can retain the current unset-configuration fallback and explicit name/logo/accent/theme overrides, while the customer Portal continues to use host-owned branding. The documented compatibility cases agree with runtime behavior.
  4. A maintainer can consume the shipped Admin assets without missing fonts, stale copied assets or lost license notices; the asset inventory, package contents and representative light/dark rendering agree with the approved profile and contrast rules.
**Plans**: 6/6 plans complete

Plans:
**Wave 1**
- [x] 256-01-PLAN.md — Add the opt-in Admin profile and preserve host compatibility through the mounted root.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 256-02-PLAN.md — Reorder the existing Customer billing navigation while preserving route and scope behavior.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 256-03-PLAN.md — Package and render the selected Admin sidebar and favicon marks.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 256-04-PLAN.md — Package the approved Public Sans, Besley, and IBM Plex Mono faces with notices.

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 256-05-PLAN.md — Apply the scoped light/dark profile palette and document compatibility.

**Wave 6** *(blocked on Wave 5 completion)*
- [x] 256-06-PLAN.md — Verify the served shell, package archive, and final compatibility evidence.
**UI hint**: yes

### Phase 256.1: Comprehensive JTBD-Led Admin Inventory and Phoenix Storybook Map (INSERTED)

**Goal:** Maintainers can navigate a complete JTBD-led catalog of every Admin surface and flow in Phoenix Storybook, with the Phase 257 hierarchy gap ready for evidence-based closure.
**Depends on:** Phase 256
**Requirements:** SBK-02
**Success Criteria** (what must be TRUE):
  1. Every Admin navigation area, route/screen, section/subsection/group, reusable pattern, and material user flow is inventoried and reconciled against the live navigation/route sources so omissions are visible.
  2. Each catalog entry maps to the relevant audience, job/persona, ordered workflow, user-facing domain language, ownership/authorization context, and evidence/confidence/unknowns; host owner, billed customer, current Admin and event actor remain distinct.
  3. Phoenix Storybook presents a discoverable Primitive → Pattern → Area → Screen → Flow hierarchy with production-shared examples and realistic applicable loading, empty, permission, failure, success, unknown/stale-evidence, boundary and long-content states.
  4. Individual primitives/patterns, full screens and end-to-end flows have traceable audits for job fit, answer-first information hierarchy, operator-understandable ownership, domain language, accessibility and `brandbook-v2`; findings are prioritized without inventing adopter evidence.
  5. The Phase 257 issue G-257-1 is assessed against this inventory, and an evidence-bounded gap-closure plan is ready in Phase 257 before Phase 258 begins; no isolated layout or fixture change is treated as a resolution.
**Plans:** 12/12 plans complete; current automated verification and UAT passed

Plans:
**Wave 1**
- [x] 256.1-01-PLAN.md — Prove the subscription catalog path and native hierarchy.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 256.1-02-PLAN.md — Customer and subscription investigation.
- [x] 256.1-03-PLAN.md — Payment and invoice investigation.
- [x] 256.1-04-PLAN.md — Coupons and promotion codes.
- [x] 256.1-05-PLAN.md — Connected account operations.
- [x] 256.1-06-PLAN.md — Events and webhook delivery investigation.
- [x] 256.1-07-PLAN.md — Recovery analytics and campaigns.
- [x] 256.1-08-PLAN.md — Recent activity and development tools.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 256.1-09-PLAN.md — Close complete source, section and flow parity.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 256.1-10-PLAN.md — Verify every catalog story through the existing browser lane.

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 256.1-11-PLAN.md — Audit primitives, patterns, screens and whole jobs.

**Wave 6** *(blocked on Wave 5 completion)*
- [x] 256.1-12-PLAN.md — Prepare Phase 257 closure and finish the phase evidence.

**Cross-cutting constraints:** <!-- gsd:generated -->
- Catalog and evidence records preserve source identity, distinct actor/owner roles and claim-specific proof limits.
- Applicable state examples preserve real production output, source-bound ownership meaning and explicit evidence limits.

**UI hint**: yes

### Phase 257: Customer & Subscription Investigation Experience

**Goal**: Admin support/billing staff and engineers can investigate a customer or subscription and take the supported next step through the redesigned, truthful interface.
**Depends on**: Phase 256.1 for gap closure (the original implementation was delivered before the insertion)
**Requirements**: JRN-02, UI-01, UI-02, SBK-01, COPY-01
**Success Criteria** (what must be TRUE):
  1. An Admin user can move from the selected list to customer/subscription detail, inspect the information needed for the job, review a supported action, understand its result and return with the relevant context intact; actor, billed entity, exact target and evidence remain explicit.
  2. The mounted journey retains current authorization, scope, provider capability, applicable step-up and fresh-target checks. Dismissing review sends no action, and uncertain or failed outcomes offer truthful supported recovery without implying completion.
  3. Admin labels, statuses, action consequences and recovery copy follow the approved brand voice through the existing copy owners, while exact provider states, uncertainty, legal/replay meaning and technical investigation evidence remain available and accurate.
  4. An Admin user can read essential identity, amounts, state and actions at 320 CSS px and representative wider/container widths in both themes, navigate by keyboard with visible focus and meaningful names, and use the redesigned compositions without losing essential content or actions.
  5. A maintainer can inspect the redesigned production-shared compositions in Phoenix Storybook across realistic empty, failure, boundary and long-content situations. Static and mounted proof lanes remain explicit; the existing recurring acceptance owners cover the changed compositions and preserve the independent kitchen and guarded scenario/lab boundaries.
**Plans**: 8/8 plans complete; independent automated/expert verification passed under the owner-revised contract; real operator comprehension remains unmeasured/non-blocking

Plans:
**Wave 1**
- [x] 257-01-PLAN.md — Prove customer-first investigation through a shared production page.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 257-02-PLAN.md — Make subscription facts, review and outcomes exact and answer-first.
- [x] 257-03-PLAN.md — Expose payment evidence while preserving refund checks and recovery.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 257-04-PLAN.md — Complete realistic shared story states and exact compiled inventories.
- [x] 257-07-PLAN.md — Complete customer/payment boundary stories with realistic empty, failure, evidence, review/result and long-content states.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 257-05-PLAN.md — Preserve 320px reflow, themes, keyboard, focus and recurring browser coverage.

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 257-06-PLAN.md — Reconcile recurring source bindings, projections and phase evidence.

**Gap closure**
- [x] 257-08-PLAN.md — Customer/subscription investigation repair; [realistic scenarios and automated/expert acceptance verified](phases/257-customer-subscription-investigation-experience/257-REALISTIC-DATA-EVIDENCE.md), independent source and rendered reviews complete. The owner waived manual observation; comprehension remains unmeasured. Broader review/remediation is approved as 257.1/257.2; neither has started.

**Cross-cutting constraints:** <!-- gsd:generated -->
- FLAGGED ASSUMPTION SBK-01/boundary (probe unresolved): display fixtures must exercise 320 and adjacent widths, existing zero/full/one-minor-unit money boundaries and missing/stale evidence without inventing new domain thresholds.
- FLAGGED ASSUMPTION SBK-01/precision (probe unresolved): use existing integer-minor-unit MoneyFormatter semantics and fixed clocks; static stories introduce no rounding, overflow or freshness policy.


**UI hint**: yes

### Phase 257.1: Admin Scenario Design Review and Coverage (INSERTED)

**Goal:** Maintainers can inspect a source-bound design review of every existing Admin area, screen, reusable pattern and material flow across applicable happy, error and boundary states, and choose remediation by task consequence and shared-source reach.
**Requirements**: DES-01
**Depends on:** Phase 257
**Success Criteria**:
  1. Reconcile all catalog entries, material flow transitions and applicable states; missing cases and source-backed exclusions remain visible.
  2. A review ledger links each scenario to its audience/job, trigger, question, supported next action, content purpose, ownership context, source/fixture identity and matched viewport/theme/zoom captures. Visual equivalence must be justified, not silently counted as reviewed.
  3. Assess hierarchy/grid, domain language, cognitive burden, interaction/recovery and brandbook fit against the whole task. Independent expert review can fail a technically passing design; it does not claim real operator comprehension.
  4. Group findings by shared source and task consequence, prioritize blockers and repeated issues, and define bounded remediation batches plus explicit remaining findings.
**Plans:** 12/12 plans complete — independently checked; execution follows the source-bound review contract

Plans:
**Wave 1**
- [x] 257.1-01-PLAN.md — Prove one whole-task review and the source-bound evidence pipeline.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 257.1-02-PLAN.md — Review customer and subscription investigations.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 257.1-03-PLAN.md — Review invoice and payment jobs.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 257.1-04-PLAN.md — Review payment recovery.

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 257.1-05-PLAN.md — Review events and webhook delivery.

**Wave 6** *(blocked on Wave 5 completion)*
- [x] 257.1-06-PLAN.md — Review connected accounts.

**Wave 7** *(blocked on Wave 6 completion)*
- [x] 257.1-07-PLAN.md — Review coupons and promotion codes.

**Wave 8** *(blocked on Wave 7 completion)*
- [x] 257.1-08-PLAN.md — Review recent activity and development surfaces.

**Wave 9** *(blocked on Wave 8 completion)*
- [x] 257.1-09-PLAN.md — Review shared controls and foundations.

**Wave 10** *(blocked on Wave 9 completion)*
- [x] 257.1-10-PLAN.md — Review shared evidence components.

**Wave 11** *(blocked on Wave 10 completion)*
- [x] 257.1-11-PLAN.md — Review shared composition patterns.

**Wave 12** *(blocked on Wave 11 completion)*
- [x] 257.1-12-PLAN.md — Independently reconcile coverage and prioritize bounded remediation.

**Cross-cutting constraints:** <!-- gsd:generated -->
- Independent experts assess the rendered whole task and supporting patterns, with content-specific evidence and honest static/mounted limits.
- Every observed problem has task consequence, shared source, severity, reach and an explicit disposition for later remediation.

**UI hint:** yes

### Phase 257.2: Admin Shared Pattern Remediation (INSERTED)

**Goal:** Admin users receive coherent, purposeful shared patterns across existing flows, with review findings repaired and verified across affected consumers before demo work begins.
**Requirements**: DES-02
**Depends on:** Phase 257.1
**Success Criteria**:
  1. Select a bounded shared-pattern batch from the reviewed ledger before implementation. Record affected jobs/states, exclusions and acceptance criteria; split additional flow work into subsequent decimal phases before execution if needed.
  2. Repair selected hierarchy, language, disclosure, navigation, action/result and recovery issues through shared production sources while retaining exact evidence, authorization, supported behavior and host branding compatibility.
  3. Show matched before/after evidence, independently review the rendered complete tasks, and remeasure affected states/themes/widths and interactions with focused checks. Technical proof and actual operator/adopter evidence remain separate.
  4. Reconcile every finding: repaired and reverified, explicitly non-applicable/equivalent, or assigned to a bounded follow-up phase before 258. No known task blocker or unreviewed material flow is silently accepted; any genuine scope deferral records its consequence and required owner decision.
**Plans:** 6/6 plans complete — owner-selected bounded remediation batch; all residual findings and owner feedback have approved follow-up assignments.

Plans:
**Wave 1**
- [x] 257.2-01-PLAN.md — Trace refund outcome truth and establish the source-bound case baseline.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 257.2-02-PLAN.md — Repair invoice action review and fresh challenge context.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 257.2-03-PLAN.md — Repair immediate subscription cancellation context and outcomes.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 257.2-04-PLAN.md — Validate evidence and run mounted, expert, and security review.

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 257.2-05-PLAN.md — Reconcile findings and propose bounded follow-up assignments.

**Wave 6** *(blocked on Wave 5 completion)*
- [x] 257.2-06-PLAN.md — Resolve the follow-up owner decision and close observable acceptance.

**Cross-cutting constraints:** <!-- gsd:generated -->
- Missing target or required evidence is labeled unavailable and blocks confirmation; no blank form or zero-result claim substitutes for it.
- Step-up wait and dispatch are distinct; dispatch shows action-specific feedback and disables repeat confirmation.
- Rejection and unconfirmed outcome remain separate states with truthful next steps and no automatic retry.
- Missing decision-critical target, amount, status, or scope is identified and action remains unavailable until valid current data exists.
- Action/result IDs and evidence remain identifiable at existing narrow viewport/container widths without clipping or page-level horizontal scrolling.
- Long action labels and review controls wrap or disclose without hiding target, consequence, or control.
- Long record/source-event IDs and result explanations wrap or disclose without losing identity or supported next steps.

**UI hint:** yes

### Phase 257.3: Shared filter and toolbar stability (INSERTED)

**Goal:** Admin operators can move across existing collection jobs without losing useful filter state, focus, responsive ordering, or access to primary actions.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.2
**Success Criteria**:
  1. Supported filter, preset, and query state survives navigation, reset, and browser history.
  2. Primary and secondary controls remain stable and usable at existing narrow widths and keyboard focus states.
  3. Exact affected shared consumers and owner reproductions are rechecked without expanding the visual matrix.
**Plans:** 6/6 plans complete and verified; Plan 06 is ready in serialized wave 6.

Plans:
**Wave 1**
- [x] 257.3-01-PLAN.md — Prove the Customer same-result filter/reset path, shared search history, scoped return and stable geometry.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 257.3-02-PLAN.md — Stabilize Subscription primary/secondary controls, presets and URL history.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 257.3-03-PLAN.md — Apply the shared toolbar contract to Connect and Webhooks while preserving readiness, authorization and replay meaning.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 257.3-04-PLAN.md — Apply search history behavior to Invoice and Payment without changing their filters.

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 257.3-05-PLAN.md — Apply consistent search history behavior to Coupon, Promotion code and Event collections.

**Wave 6** *(blocked on Wave 5 completion)*
- [x] 257.3-06-PLAN.md — Reconcile source assignments and close observable acceptance with independent review.

### Phase 257.4: Record identity and copy affordances (INSERTED)

**Goal:** Admin operators can distinguish customer, owner, processor, and local record identities, reach the intended detail, and copy identifiers with truthful feedback.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.3
**Success Criteria**:
  1. Supported filter, preset, and query state survives navigation, reset, and browser history across affected consumers.
  2. Primary and secondary controls remain stable and usable at existing narrow widths and keyboard focus states.
  3. Customer, owner, processor, and local record identities have readable labels and clear destinations, with truthful copy success and denied/unavailable feedback.
  4. Exact affected shared consumers and owner reproductions are rechecked without expanding the visual matrix.
**Plans:** 4/4 plans complete

Plans:
**Wave 1**
- [x] 257.4-01-PLAN.md — Prove the Webhook identity, truthful copy/recovery and scoped detail-return tracer.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 257.4-02-PLAN.md — Clarify customer/subscription identities, distinct destinations and billed-owner context.
- [x] 257.4-03-PLAN.md — Resolve the exact invoice embedded, payment duplicate-row and connected-account long-identity findings.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 257.4-04-PLAN.md — Reconcile the 32 canonical cases and owner feedback, independently review the job and close observable acceptance.

### Phase 257.5: Collection summaries and empty/loading/error states (INSERTED)

**Goal:** Admin operators can tell whether a collection has results, is loading, is empty for a meaningful reason, or needs recovery.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.3, 257.4
**Success Criteria**:
  1. Populated lists show one truthful results summary; loading collections do not announce zero results.
  2. First-use, quiet, filtered-empty, error, retry, and missing-access states are purposeful and distinct.
  3. Pagination, invoice naming, attention counts, and screen-reader announcements match the actual list job.
  4. Adjacent consumers of shared collection summaries and state rendering are rechecked.
**Plans:** 7/7 plans complete across 3 waves.

Plans:
**Wave 1**
- [x] 257.5-01-PLAN.md — Prove the subscription collection summary and shared loading/empty/error state contract.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 257.5-02-PLAN.md — Resolve invoice navigation naming and attention badge purpose.
- [x] 257.5-03-PLAN.md — Apply truthful summary semantics across invoices, payments, and customers.
- [x] 257.5-04-PLAN.md — Align Event and Webhook collection summaries while preserving operational behavior.
- [x] 257.5-05-PLAN.md — Clarify coupon and Promotion Code summaries and detail states.
- [x] 257.5-06-PLAN.md — Clarify Connect summaries and denied-access ownership.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 257.5-07-PLAN.md — Reconcile exact cases, collect useful current evidence, and close observable acceptance.

### Phase 257.6: Recovery queue and recorded-outcome truth (INSERTED)

**Goal:** Recovery operators can distinguish the current retryable queue from recorded campaign outcomes and understand the reporting window and uncertain amounts.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.3, 257.5
**Success Criteria**:
  1. Live retryable work is separate from recorded outcomes, and unknown values remain distinct from zero.
  2. Reporting window and UTC boundaries are visible, with supported annual MRR conversion defined.
  3. Meaningful empty/error/retry states and the complete recovery job are reviewed.
**Plans:** 5/5 plans complete

Plans:
**Wave 1**
- [x] 257.6-01-PLAN.md — Prove the queue-first recovery job, reporting split, and scoped campaign return.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 257.6-02-PLAN.md — Make global and organization MRR aggregates require complete evidence.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 257.6-03-PLAN.md — Preserve supported terminal MRR and record missing source evidence as unavailable.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 257.6-04-PLAN.md — Add coherent recovery states and reconcile bounded evidence.

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 257.6-05-PLAN.md — Independently review the recovery job and close observable acceptance.

### Phase 257.7: Activity, actor, and return context (INSERTED)

**Goal:** Admin operators can identify what happened, to which record, by whom and when, and return to the correct scoped task.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.4, 257.5
**Success Criteria**:
  1. Event, record, actor, time, link purpose, activity result visibility, and scoped return paths are clear.
  2. Recent activity and Audit Events have distinct recognizable navigation cues while preserving their destinations and jobs.
  3. Affected activity and event navigation consumers in the shared shell are rechecked.
**Plans:** 4/4 plans complete

Plans:
**Wave 1**
- [x] 257.7-01-PLAN.md — Prove scoped activity-to-event return and a coherent actor/feed pilot.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 257.7-02-PLAN.md — Distinguish Recent activity and Audit Events navigation and preserve both return jobs.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 257.7-03-PLAN.md — Make useful activity states reviewable and verify truthful history failures.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 257.7-04-PLAN.md — Recheck shared consumers and close source-bound observable acceptance.

### Phase 257.8: Webhook failure and replay reachability (INSERTED)

**Goal:** Admin operators can reach the supported recovery path for failed webhook deliveries and distinguish replay review, queueing, failure, and completion.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.3, 257.4, 257.5
**Success Criteria**:
  1. Reachable review states show exact event/delivery identity and the supported recovery action.
  2. Replay remains authorized and distinct from queued, failed, or completed outcomes.
  3. Clipboard and narrow/long-ID behavior use source-backed current evidence.
**Plans:** 2/2 plans complete across 2 serialized waves

Plans:
- [x] 257.8-01-PLAN.md — Clarify exact delivery identity and prove the mounted review, guard, cancellation and scoped-return pilot.
- [x] 257.8-02-PLAN.md — Expose the production-shared recovery story and close bounded source-backed evidence with independent review.

### Phase 257.9: Connected-account readiness and attention (INSERTED)

**Goal:** Admin operators can assess connected-account readiness, authorization, and attention, then reach the correct scoped detail recovery path.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.3, 257.5
**Success Criteria**:
  1. Readiness, authorization, and attention meanings remain distinct and source-supported.
  2. Filters, summaries, empty/error states, and account identity remain useful and stable.
  3. Owner screenshot viewport/zoom limits are retained; unmeasured geometry is not inferred.
**Plans:** 3/3 plans complete across 3 serialized waves

Plans:
**Wave 1**
- [x] 257.9-01-PLAN.md — Separate stored readiness and local authorization, prove the mounted scoped investigation pilot, and independently accept its rendered job.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 257.9-02-PLAN.md — After pilot acceptance, verify queue/filter/read-recovery boundaries and preserve truthful production-backed scenarios with explicit visual limits.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 257.9-03-PLAN.md — After production/scenario expansion, review useful rendered boundaries and close bounded source-linked evidence.

### Phase 257.10: Commercial coupon and promotion-code recovery (INSERTED)

**Goal:** Admin operators can identify coupons and promotion codes, understand their validity and results, and recover from missing evidence or errors.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.3, 257.4, 257.5
**Success Criteria**:
  1. Coupon and promotion-code identities and parent/detail destinations remain distinct.
  2. Validity, missing-evidence, loading, error, and query-result states are truthful.
  3. Redundant count/completion noise is removed while real result and pagination behavior is preserved.
**Plans:** 3/3 plans complete across 3 waves

Plans:
- [x] 257.10-01-PLAN.md — Prove the ordinary coupon review, stored validity and scoped recovery.
- [x] 257.10-02-PLAN.md — Clarify promotion-code identity, the optional parent and redemption facts.
- [x] 257.10-03-PLAN.md — Verify collection retry, matching results and real pagination, then record the review.

### Phase 257.11: Coherent customer-to-subscription investigation (INSERTED)

**Goal:** Admin operators can move from a matching customer search to coherent subscription facts, action/result context, and a scoped return.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.2, 257.3, 257.4
**Success Criteria**:
  1. One coherent customer identity connects lookup, detail, subscription facts, action/result, and scoped return.
  2. Ordinary Find one and Long text customer stories return meaningful query-matching fixture rows and are verified from a fresh served source.
  3. Ordinary business examples remain representative of the named job; stress cases stay separate.
  4. The full customer-to-subscription task and affected customer collection/detail consumers are rechecked.
**Plans:** Not planned yet

Plans:
- [x] 257.11-01-PLAN.md
- [x] 257.11-02-PLAN.md
- [x] 257.11-03-PLAN.md
- [ ] TBD (run $gsd-plan-phase 257.11 to break down)

### Phase 257.12: Phoenix Storybook specimens and contract documentation (INSERTED)

**Goal:** Maintainers can review every inventoried JTBD Area and Screen through useful production-shared Phoenix Storybook compositions or explicit source-backed gaps, using realistic task-relative examples.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.3
**Success Criteria**:
  1. Each inventoried Area and Screen links audience/job, domain language, ownership/authorization context, useful states, and production-shared source; its disposition identifies a useful story, missing useful story, or explicit source-backed gap.
  2. The Commercial area route is verified from a fresh Storybook server, distinguishing stale served bundles from missing checked-in source.
  3. Business names, amounts, statuses, provider-shaped identifiers, and scenarios fit the job; scenario keys are not shown as domain data.
  4. Overlays and interactions use Phoenix Storybook-supported page/component/live-component/container composition while preserving workbench navigation and return behavior.
  5. Existing useful Screen stories are retained and only job-relevant states are added; no placeholder or Cartesian capture matrix is created.
**Plans:** 4/4 plans complete

Plans:
- [x] 257.12-01-PLAN.md — Verify the fresh Commercial task and shared caption contract
- [x] 257.12-02-PLAN.md — Review payment specimens, fixture identity, and native return
- [x] 257.12-03-PLAN.md — Review Connect owner display and the account detail link
- [x] 257.12-04-PLAN.md — Publish the canonical specimen and finding map and verify phase acceptance

### Phase 257.13: Residual billing detail evidence and legibility (INSERTED)

**Goal:** Billing operators can inspect remaining payment and invoice details through realistic examples, coherent hierarchy, legible evidence, and useful actions.
**Planning authority:** Owner-approved Phase 257.2 follow-up assignment supporting DES-02.
**Depends on:** Phase 257.2, 257.3, 257.4
**Success Criteria**:
  1. Payment scenarios use realistic, task-relevant provider and internal identifiers and distinguish customer/owner names from technical IDs.
  2. Payment identity, amount/status, fee/refund evidence, related records, stored provider evidence, and primary next action have coherent reading order, brand-aligned spacing, typography, and contrast.
  3. Every consumer of shared detail/related-resource presentation is scanned and all affected in-scope consumers are fixed.
  4. Activity and Raw JSON affordances work in their story context or are presented as truthful static samples without dead controls.
  5. Zero-refundable and fully-refunded scenarios do not open refund confirmation; awaiting-step-up remains intentional, scoped, and returnable.
  6. Confirmed-result, missing-evidence, zero-refund, step-up, and refund states are rechecked on a fresh rendered route.
**Plans:** 1/4 plans executed

Plans:
**Wave 1**
- [x] 257.13-01-PLAN.md — Trace the payment investigation and preserve provider and refund state boundaries.

**Wave 2** *(blocked on Wave 1 completion)*
- [ ] 257.13-02-PLAN.md — Make payment results and shared related-resource evidence legible.

**Wave 3** *(blocked on Wave 2 completion)*
- [ ] 257.13-03-PLAN.md — Clarify invoice reconciliation and verify real narrow-layout behavior.

**Wave 4** *(blocked on Wave 3 completion)*
- [ ] 257.13-04-PLAN.md — Fresh-render the assigned states and reconcile verified evidence.

### Phase 258: Audience-Led Demo & Developer Entry

**Goal**: Developers and evaluators can understand Accrue's value, recognize the demo's task-tracking domain and follow an accurate path to their first supported billing result.
**Depends on**: Phase 257.2 and Phases 257.3, 257.4, 257.5, 257.6, 257.7, 257.8, 257.9, 257.10, 257.11, 257.12, and 257.13; required residual remediation must finish or receive explicit owner acceptance of a specific deferral consequence before this phase begins.
**Requirements**: JRN-01, COPY-02, DEMO-01
**Success Criteria** (what must be TRUE):
  1. A developer/evaluator can identify the audience-specific value, supported capabilities, host responsibilities and next step from the product pitch and onboarding entry points, with trust and support claims traceable to current evidence.
  2. A developer can follow the documented first-hour path from package installation and host-owned configuration through the first supported billing/webhook proof and the correct Admin/Portal entry, using the actual public APIs and provider capability boundaries.
  3. An evaluator sees one selected, plain project/task-tracking name consistently across demo navigation, visible examples and documentation. The name reflects the demo's domain; technical fixture identifiers need not be renamed unless user-visible behavior requires it.
  4. The demo and onboarding material describe the implemented Admin experience and preserve the Portal's host identity, while distinguishing deterministic demonstration evidence from live-provider outcomes and preserving accurate technical terms.
**Plans**: TBD
**UI hint**: yes

## Progress

**Execution order:** 255 → 256 → 256.1 → 257 → 257.1 → 257.2 → approved follow-up phases 257.3–257.13 → 258. Phase 257's original implementation predates the inserted catalog phase; its unresolved UAT gap remains open until inventory-led gap closure completes. Each phase has one owning completion mapping for its requirements; preparatory design inputs do not claim delivery of later user journeys.

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 255. Audience Jobs & Journey Priorities | 1/1 | Complete    | 2026-11-04 |
| 256. Brand-Aligned Admin Shell & Navigation | 6/6 | Complete    | 2026-11-05 |
| 256.1 Comprehensive JTBD-Led Admin Inventory and Phoenix Storybook Map | 12/12 | Complete    | 2026-11-10 |
| 257. Customer & Subscription Investigation Experience | 8/8 | Complete    | 2026-11-10 |
| 257.1 Admin Scenario Design Review and Coverage | 12/12 | Complete    | 2026-11-12 |
| 257.2 Admin Shared Pattern Remediation | 6/6 | Complete    | 2026-11-13 |
| 257.3 Shared filter and toolbar stability | 6/6 | Complete    | 2026-11-14 |
| 257.4 Record identity and copy affordances | 4/4 | Complete    | 2026-11-15 |
| 257.5 Collection summaries and empty/loading/error states | 7/7 | Complete    | 2026-11-15 |
| 257.6 Recovery queue and recorded-outcome truth | 5/5 | Complete    | 2026-11-17 |
| 257.7 Activity, actor, and return context | 4/4 | Complete    | 2026-11-17 |
| 257.8 Webhook failure and replay reachability | 2/2 | Complete    | 2026-11-18 |
| 257.9 Connected-account readiness and attention | 3/3 | Complete    | 2026-11-18 |
| 257.10 Commercial coupon and promotion-code recovery | 3/3 | Complete    | 2026-11-18 |
| 257.11 Coherent customer-to-subscription investigation | 3/3 | Complete    | 2026-11-18 |
| 257.12 Phoenix Storybook specimens and contract documentation | 4/4 | Complete    | 2026-11-19 |
| 257.13 Residual billing detail evidence and legibility | 1/4 | In Progress | — |
| 258. Audience-Led Demo & Developer Entry | 0/TBD | Not started | — |

**Coverage:** 16/16 active requirements map to exactly one phase; no active requirement is deferred or duplicated.

**Cross-phase delivery boundaries:** Preserve behavior, accessibility, authorization, data correctness, exact evidence and existing public API/configuration semantics. Use the current production-backed Storybook and mounted acceptance owners; revise presentation assertions only for the deliberately changed interface. Keep new billing rooms, core diagnosis capabilities, Portal redesign, Fablebook replacement, default-branding changes, package SemVer decisions and a repository-hygiene campaign outside v1.69. Keep brand source files and pre-existing unrelated workspace edits/untracked captures intact. A named new defect or product decision may reopen planning; routine implementation choices remain within the approved scope.

## Completed Phases

<details>
<summary>✅ v1.68 UI Storybook Stress Testing (Phases 252–254) — COMPLETED 2026-11-04</summary>

- [x] Phase 252: Production-backed Subscription Stories — 10/10 plans; independently verified and executable UAT passed.
- [x] Phase 253: Real Groups and a Whole Subscription Job — 6/6 plans; fresh aggregate passed 12 lanes and all 151 browser cells; independent verification and executable UAT passed.
- [x] Phase 254: Recurring Quality, Reviewed Fixes and Curation — 18/18 plans; independent verification and executable UAT passed.

**Result:** Production-backed compositions, validated shared scenarios, a guarded mounted subscription journey, source-bound recurring accessibility/visual evidence, measured quality cost and explicit coverage curation. Full phase detail and evidence are in the [v1.68 archive](milestones/v1.68-ROADMAP.md).

</details>

## Remaining Correctness Candidate

**HIGH:** `accrue_events.inserted_at` still depends on the Postgres session timezone. A migration or application-side timestamp correction remains separate; fixed Storybook clocks do not resolve it. The remaining v1.67 future items stay recorded in [its requirements archive](milestones/v1.67-REQUIREMENTS.md#future-requirements).

## Next

The Phase 257 investigation pilot, Phase 257.1 source-bound design review, and Phase 257.2 selected shared-pattern batch are implemented and verified within their stated evidence limits. Real support/billing operator comprehension remains unmeasured and nonblocking under the owner-revised acceptance. The owner approved Phases 257.3–257.13 in order with recorded dependencies and bounded acceptance criteria; plan 257.3 next. Phase 257.12 owns systematic Phoenix Storybook Area/Screen specimens and job-relative scenario realism. Phase 258 stays downstream of required remediation. Preserve valid technical evidence within its source/scenario scope; inventory coverage and audits with open findings do not establish design acceptance.
