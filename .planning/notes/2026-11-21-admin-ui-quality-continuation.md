# v1.70 Admin UI Quality Continuation: kickoff and rolling roadmap

**Recorded:** 2026-11-21  
**Status:** Owner-approved milestone completed locally on 2026-11-21. See the [milestone audit](../milestones/v1.70-MILESTONE-AUDIT.md).

**Approval:** The owner selected the recommended Admin UI quality milestone and asked that this roadmap and its takeaways carry into the next milestone kickoff.

## Why this milestone exists

v1.69 completed its accepted requirements and established a source-linked inventory of Admin jobs, flows, reusable patterns, and meaningful states. That is substantial progress, but it does not mean the Admin UI is finished. Phase 257.13 has only six exact visual-region matches among 142 assigned cases; 136 remain visually unassessed. The phase report also says the complete payment journey has source review only and no saved whole-flow screenshot. A catalog, successful integration audit, or selected after-state expert review cannot establish that every job is coherent or visually complete.

The reference capture below is a 1280×900, Light-theme Phoenix Storybook render of `questioned_payment`, produced 2026-11-19 from source revision `067126072abcbc9aa152675b66af0b7e62163635`. It is synthetic presentation evidence, not a fresh live-app render, mounted refund behavior, provider outcome, or usability study. Its route and source hashes are in the adjacent [capture manifest](../milestones/v1.69-phases/257.12-phoenix-storybook-specimens-and-contract-documentation/evidence/payment-after-task1-ad7c1e2d540e837f33715305b1300c17cdf0/manifest.json).

![Questioned-payment Storybook detail at 1280×900, Light theme](../milestones/v1.69-phases/257.12-phoenix-storybook-specimens-and-contract-documentation/evidence/payment-after-task1-ad7c1e2d540e837f33715305b1300c17cdf0/questioned-payment.png)

## Approved v1.70 scope

**Goal:** Improve existing Admin UI jobs until no high-impact, source-backed improvement remains worth the cost, beginning with a coherent payment investigation/refund job and continuing through confirmed shared issues.

1. **Phase 259 — Payment/refund whole-flow pilot.** Start from the owner-selected support job: explain a questioned charge. Trace the real entry and return path, payment facts and uncertainty, and the existing guarded refund path when the record supports it. Make the whole job available in production-backed stories and verify mounted actions, authority, target, amount/currency, result, and return behavior where those effects exist. Agents perform the first-pass design review, fix confirmed pilot defects, and show matched before/after evidence.
2. **Phase 260 — Confirmed cross-flow fixes.** Reopen only current findings supported by the JTBD catalog, source, prior owner feedback, or the Phase 259 pilot. Group recurring findings by shared source, map every affected consumer, fix at the owning tier, and remeasure affected rows. Give every other finding an explicit retain, close, or defer disposition.
3. **Phase 261 — Diminishing-returns checkpoint.** Rank unresolved issues by task impact, recurrence, source confidence, and fix cost. Close or explicitly disposition high-impact findings, retain known evidence limits as limits, and recommend the next highest-value job or a change of focus. A milestone ending is not evidence that the UI is done.

**Boundaries:** Existing Admin behavior and presentation only. No new billing capability, new Admin room, Portal redesign, rebrand, Fablebook migration, broad dependency work, new visual-critic framework, live-provider action, or blanket replay of the 136 unassessed cases. A case is expanded only when it can answer a concrete review question or verify an affected fix. Keep authorization, provider capability, monetary meaning, identity, and uncertainty truthful. Keep ordinary and adversarial scenarios distinct.

**Separate correctness work:** `accrue_events.inserted_at` remains a high-priority, independent correctness fix suitable for `$gsd-quick`. Do not make this narrow timestamp fix a milestone or bundle it into UI acceptance; do not let the UI milestone silently erase it.

## Working role and review contract

The agent is the first-pass UI reviewer and implementation partner: start from the JTBD map, inspect whole jobs before primitives, identify basic hierarchy/copy/interaction defects without relying on the owner to find them, fix at the lowest shared owner, and check adjacent consumers. Show before/after screenshots as work progresses using the same route, scenario, viewport, theme, and zoom; label image limits and source identity. Deterministic checks establish layout, state, keyboard behavior, accessibility, authorization, and action outcomes only within their evidence. Expert review is not operator comprehension. The owner can steer priority and taste, but is not the primary defect detector. Do not re-request the previously waived manual comprehension gate.

For each review slice: state the user's task and first question; map each visible block to that task or secondary investigation; inspect ordinary data before stress data; verify actual controls and success/pending/failure/return states; distinguish observation from interpretation; link each finding to catalog row, source, affected consumers, consequence, and disposition. One bounded assessment, correction batch, and confirmation is the default unless a named defect justifies reopening.

## Current UI state and evidence limits

- v1.69 completed 16/16 requirements across Phases 255–258. Its milestone audit is `tech_debt`: 17/18 phase verifications passed, and the owner accepted the specific 257.13 visual-evidence gap to proceed. Five of five expected integration flows are source-linked; this does not prove visual equivalence or operator comprehension.
- The JTBD-led Admin inventory and scenario review remain the canonical breadth map. Use it to select work; do not restart broad discovery or convert old overlapping finding rows into a count of current unique defects.
- The v1.69 payment specimens show a production-owned detail composition and possible refund content, but the whole payment investigation/refund job has no saved whole-flow visual proof. Current screenshots are archived evidence from identified sources, not a live app session. Recheck live preview availability at Phase 259 kickoff and keep Storybook, mounted, provider, and human evidence separate.
- The 136 unassessed cases have exact sources and reopening conditions in the accepted disposition ledger. Do not silently relabel them as passed, reopen the accepted limit without new evidence, or generate a broad placeholder matrix to burn down a count.
- The 2026-11-11 owner-feedback map remains useful as intake, not proof that any issue is still present. Check each observation against its Phase 257.2 disposition and current source before including it in Phase 260. The scope includes adjacent consumers when a shared defect is reconfirmed.
- Broad discovery is not repeated: existing v1.68 UI quality research, v1.69 JTBD inventory, owner feedback, and scenario review are sufficient to plan this bounded continuation. Research only a named gap if new evidence changes scope, order, safety, or acceptance.

## Prioritized rolling roadmap

Versions beyond v1.70 are directional. At each milestone boundary, show the proposed next goal and priority order, refresh the JTBD evidence, and update the roadmap before opening that milestone. Carry forward this note and seed so the owner does not have to reconstruct the plan.

| Priority | Candidate horizon | Focus and reason | Entry trigger / decision rule |
|---|---|---|---|
| 1 | **v1.70 — complete** | Payment investigation and existing refund flow, then current confirmed cross-flow issues and a genuine stop/continue decision. | Approved by the owner on 2026-11-21. |
| 2 | **Next Admin job after v1.70** | Select from the catalog and current findings. First inspect recovery decisions and webhook delivery/replay for unresolved high-impact issues because they combine uncertain evidence with guarded actions; then invoice/payment handoffs, activity context, Connect, and commercial controls as evidence warrants. | Re-rank at Phase 261 from concrete unresolved task blockers, shared-source recurrence, owner feedback, and fix cost. Do not assume any old finding remains open. |
| 3 | **Remaining Admin jobs and responsive/theme gaps** | Continue whole-job coverage across all catalogued areas, validating only useful scenarios and the rows affected by selected fixes. Keep the 257.13 visual limits visible. | Proceed while the catalog or new feedback contains actionable, high-impact Admin issues; stop broad capture when added evidence no longer changes a decision. |
| 4 | **Portal jobs** | Consider personal and organization customer flows only after Admin work reaches diminishing returns and a specific host/adopter need supports it. Preserve host-owned identity, branding, account context, and authorization. | Separate milestone only after current host contracts and the concrete customer job are verified. |
| 5 | **Further platform or feature work** | Maintain stable-core posture; new capability needs an adopter failure, correctness/security risk, repeated support issue, operational failure, or explicit strategy change. | Scope separately; UI quality does not authorize capability expansion. |

The ordering after v1.70 is a priority proposal, not a claim about user frequency; Phase 255 records that adopter frequency and comprehension are unmeasured. A specific high-impact defect can reorder the candidates.

## Phase 261 recommendation for the next kickoff

Start with the bounded Audit Events investigation from filtered events to a related billing record and back. Current source carries context for the primary Event link and omits it for related billing subjects. Confirm the operator consequence with one mounted example and enumerate the affected destinations before editing. Recovery and Webhooks retain their existing verification and take priority if a new source-backed task blocker appears. [Ranked disposition and reopening criteria](../milestones/v1.70-phases/261-diminishing-returns-checkpoint/261-NEXT-JOB.md)

Carry forward the existing first-pass review role, historical visual evidence limit and separate timestamp quick task. The milestone audit confirms the approved v1.70 delivery. A new kickoff selects any further scope.

## Proposed v1.71 Audit Events and billing-record handoffs

1. **Preserve filtered return from Audit Events.** Reproduce opening a related billing record from a filtered Audit Events list and returning to the same list. Trace and cover the related destinations that support the return.
2. **Review one invoice and activity handoff end to end.** Start with the ordinary case and carry forward the Payment and refund lessons about scan order, visible search criteria, contextual related links, and clear disclosure controls. Use Logistify if its annual invoice makes the billing period or handoff clearer. Confirm one useful failure or missing-evidence case, then check each affected piece both alone and in the full job.
3. **Record verification and invite Storybook feedback at closeout.** Bring the stable preview up with representative data and share the main job and the relevant pattern examples. Use feedback to rank the next job. Recovery and Webhooks move ahead when a reproduced blocker makes that work more consequential. Shopadelic remains the first marketplace scenario when Connect is selected.

If the mounted investigation finds one isolated return fix without a coherent second phase, use a GSD quick task for that fix. Otherwise take this proposed milestone through the normal owner scope review before opening it for autonomous execution. The separate timestamp correctness task retains its own scope. [Owner feedback, approved scenario directions, and review guidance](2026-11-21-admin-storybook-realistic-billing-scenarios.md)

## Candidate next job for operator triage

During Payments review the owner asked what support staff should see at the start of the day and whether open refund reviews belong in a shared queue. The job is to find work an operator can act on now, open the right record, and return to the next item without redoing the search. Today Recent activity is a history of changes. Payment recovery and Webhooks already have scoped destinations and attention counts. Refund review's **Awaiting confirmation** is a draft in the current drawer, and a processor-pending refund can simply be waiting on the processor. A customer request that another operator can pick up would need a durable intake record and a defined handling policy. [Recent activity](../../accrue_admin/lib/accrue_admin/live/dashboard_live.ex) · [Admin navigation](../../accrue_admin/lib/accrue_admin/nav.ex) · [Refund review lifecycle](../../accrue_admin/lib/accrue_admin/live/charge_live.ex)

At a future kickoff, validate two recurring actionable items from sources already in Accrue, such as a recovery decision and a webhook delivery needing investigation. Start with a scoped **Needs attention** section on the existing landing page. Each row should give the affected record, the reason it needs attention, its age and one useful next action. Open the existing record and restore the filtered queue on return. Keep recorded outcomes in Recent activity. Consider a dedicated queue destination if operators need to manage enough assignments, deadlines, or item types to justify it. A cross-operator refund approval workflow needs its own scope covering request intake, authorization, resolution, and the existing refund action guards. [Zendesk's examples of ticket views for triage, assigned work and pending approvals](https://support.zendesk.com/hc/en-us/articles/4408829483930-Accessing-your-views-of-tickets)

## Payments follow-up disposition

The owner called diminishing returns on further Payments polish after this follow-up. v1.70 remains archived. Carry forward the [owner decisions and shared-source reproduction map](2026-11-21-admin-storybook-realistic-billing-scenarios.md#closeout-of-the-payments-follow-up) and the [agent-led review playbook](2026-11-21-admin-storybook-adversarial-review.md). Reopen Payments on a reproduced problem, shared regression, or new operator evidence. The next kickoff can consider Audit Events separately.

## Source trail

- [v1.69 audit](../milestones/v1.69-MILESTONE-AUDIT.md), [roadmap archive](../milestones/v1.69-ROADMAP.md), and [accepted requirements](../milestones/v1.69-REQUIREMENTS.md).
- [Comprehensive JTBD-led Admin catalog](../milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-CATALOG.json), [whole-Admin review](../milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UI-REVIEW.md), and [learnings](../milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-LEARNINGS.md). SEED-004 contributes delivered hierarchy/clarity guardrails only; its diagnosis/new-room proposals remain out of scope.
- [2026-11-11 owner feedback and reproduction map](2026-11-11-admin-ui-owner-feedback.md), [approved scenario design-review program](2026-11-10-admin-design-review-program-proposal.md), [v1.69 payment/detail specimen evidence](../milestones/v1.69-phases/257.12-phoenix-storybook-specimens-and-contract-documentation/), and [Phase 257.13 dispositions and limits](../milestones/v1.69-phases/257.13-residual-billing-detail-evidence-and-legibility/).
- [v1.68 UI quality research and prior rolling proposal](../research/ui-quality-engine/MILESTONE-PROPOSAL.md); use it as historical direction, not a fresh requirement to rebuild its finished phases.
