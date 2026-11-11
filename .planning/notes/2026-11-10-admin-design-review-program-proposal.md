# Approved OpenGSD Admin design-review program

**Status:** Owner approved “Extend v1.69 before Phase 258 (recommended)” on 2026-11-10. Phase 257.1 now has independently checked plans; Phase 257.2 awaits review findings. Phase 257 is complete under the revised automated/expert acceptance contract; the owner explicitly removed its manual-comprehension gate. Phase 258 remains downstream.
**Source:** The owner's 2026-11-10 customer screenshots and [verbatim direction](2026-11-10-systematic-admin-design-review-owner-direction.md).
**Builds on:** Phase 255 jobs, the existing Phase 256.1 catalog/audit, [systematic review method](2026-11-09-admin-storybook-systematic-review.md), [learnings](../phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-LEARNINGS.md), and `brandbook-v2/BRAND.md`.

## Problem and lesson

The new branding is accepted visually. The assembled customer investigation still fails the owner’s design review. Layout, language and interaction must be judged as an operator's complete task, rather than accepted because components render or a catalog audit contains entries.

The catalog already maps 83 entries and 2,970 declared entry/state/theme/width cases. The existing customer audit explicitly records a flat information inventory. The failure is not lack of enumeration: implementation and acceptance did not turn that diagnosis into a cohesive, reviewed task model. Passing reflow, palette, keyboard and axe checks did not make the hierarchy clear. A source-linked assessment that records an open defect is not its remediation.

The owner must not be the primary detector of basic layout, copy and interaction defects. Agents must review ordinary and exceptional scenarios themselves, identify problems across shared patterns, and bring bounded, coherent repairs to owner/operator review. Expert design judgment remains distinct from measured operator comprehension or adopter research.

## Intake: one customer-investigation repair, not unrelated patches

Route: `/billing/customers/5754c5a7-39ef-4ed5-a904-698260155999?tab=subscriptions`. Context: mounted local Fake-provider scenario, branded light mode. The two header screenshots and subsequent tabs/row/disclosure screenshots are evidence for the same job. Desktop browser zoom was not measured; preserve that unknown. Future before/after captures must pin route/scenario, CSS viewport, theme and zoom.

| Observation | Catalog and shared source | Task consequence | Pilot acceptance |
| --- | --- | --- | --- |
| Facts wrap into uneven inline fragments; name, scope, operator identity, owner UUID, locale and record IDs compete | `screen.customer.detail`, `pattern.group.detail-header-metadata-actions`; `CustomerLive.customer_page/1`, `Detail.summary_card/1`, `.ax-summary-facts` | The operator cannot identify the reading order or distinguish billing identity from technical/session metadata | Intentional aligned groups; clear customer identity and essential billing context; secondary facts remain accessible with exact IDs and honest unknowns |
| Peer tabs perform document navigation | `pattern.group.tabs-subviews`, customer Screen and investigation Flow; plain anchors in `customer_page/1`, existing `handle_params/3` | In-page selection reloads the interface and disrupts continuity | Same-LiveView patch navigation, selected URL state, Back/Forward, preserved scope/filter/return context; prove no document request/remount |
| `status active · active · false · false · false` | Customer subscription peer rows; `predicate_summary/1` | Internal predicates leak into operator copy; the duplicated status and booleans have no explained meaning | One readable lifecycle answer; only meaningful exceptional conditions add context, based on existing supported state/evidence; exact provider state remains available |
| “Payment methods”, “Access and entitlements”, “Tax and ownership” resemble unexplained headings | Customer sections and disclosure pattern; existing `<details>` summaries | The user cannot tell what they can open, what is inside, or how it helps the task | Each section earns a job-specific purpose and discoverable interaction, or moves out of the primary path; verify open/closed, empty, unavailable and keyboard states |
| Related billing shortcuts duplicate nearby record tabs and links without a clear distinct purpose | `screen.customer.detail`, `area.customer-billing`, `flow.customer-subscription-investigation`; RelatedResources | Extra navigation competes with the current task and adds noise | One clear navigation model; retain useful destinations/context without unexplained duplication |

Intake source confirmation (before repair): `predicate_summary/1` removed only `nil`, and peer links were plain anchors despite an existing `handle_params/3`. The current pilot removes that formatter and uses LiveView patch links. These were observed defects, not operator-psychology claims.

## Approved sequence within v1.69

Keep the work in the current Audience & Brand-Aligned Admin Experience milestone, ahead of the demo/developer entry phase. The owner explicitly approved expanding review and remediation beyond the priority investigation within v1.69. The roadmap now includes 257.1 and 257.2; further flow phases will be selected from reviewed findings before execution.

| Stage | Work and boundary | Concrete exit |
| --- | --- | --- |
| Current Phase 257 gap-closure pilot | Replan the complete customer → subscription investigation using the review contract below. Repair all intake rows as one composition/interaction batch, retaining authorization, evidence, action and return semantics. The earlier Plan 08 human checkpoint cannot be treated as the only remaining work. | Coherent whole-flow before/after evidence; affected mounted/static states checked; no known pilot task blocker presented as ready; automated/expert acceptance per the owner’s revised contract; actual operator comprehension remains unmeasured/non-blocking |
| Phase 257.1: Scenario design review and coverage | Apply the proven review method to every existing Admin area, screen, reusable pattern and material flow, with applicable normal, loading, empty, permission, error, pending/uncertain, recovery, boundary and long-content states. Reconcile missing cases and source-backed exclusions. | Complete review ledger and visual evidence index; every applicable case has a real review or explicit justified visual-equivalence reference; findings grouped by shared source, consequence and reach; prioritized bounded batches |
| Phase 257.2: Shared-pattern remediation | Fix the highest-impact repeated issues first: detail hierarchy/metadata, peer records, disclosure, action/result/recovery, navigation and domain copy. Select scope from the ledger; split before execution if too large. | Each selected finding repaired and affected rows remeasured/reviewed across its consumers; no weakening of behavioral/accessibility gates; explicit remaining findings |
| Additional bounded flow phases, selected from review | Cover remaining existing jobs in customer/subscription/payment/invoice work, recovery, events/webhooks, connected accounts, commercial controls and development surfaces. Exact phase count/order follows impact and dependency evidence, not screenshot order or one unbounded “polish everything” plan. | Declared flow/state scope completed per phase, with outcomes and unresolved evidence plainly recorded |
| Existing Phase 258 | Align demo/developer entry with the resulting implemented experience | Starts only after preceding approved gates; not silently started by this proposal |

No Portal redesign, new billing feature/room, host identity lookup, Fablebook migration, dependency, branding-default change or live-provider test is implied.

## Review contract for every scenario

Start with the whole job, then inspect the component/pattern, area and screen layers that support it. A primitive can be polished while its enclosing task remains incoherent.

For each scenario, record:

1. **User and trigger:** whose existing job this is, why they arrived, the active owner/authorization context, and whether the audience need is evidenced or a hypothesis.
2. **Question and decision:** what the user must understand first and what decision or supported next action becomes possible. If this cannot be stated, the screen is not ready to design.
3. **Content purpose:** map every visible block to that decision, the next step, or deliberately secondary investigation evidence. Remove or disclose unjustified repetition and metadata while preserving exact necessary evidence.
4. **Composition:** identify primary/secondary groups, alignment grid, typography, spacing rhythm, density and responsive order. Judge the rendered result with ordinary business data before named stress cases.
5. **Language and cognition:** use the user's domain nouns and meaningful states; inspect recognition versus recall, choice load, consistency, feedback and error prevention. These are reviewer heuristics with rationale, not claims of measured psychology. Raw booleans and predicate dumps fail this review.
6. **Interaction and outcome:** verify the actual control model, discoverability, keyboard/focus, URL/history and return behavior. Distinguish patching, navigation, disclosure and action. Review success, pending, failure, recovery and no-action/dismissal separately.
7. **Authority and evidence:** keep billed customer, billed owner, current Admin and event actor distinct. Preserve freshness/uncertainty, exact targets, eligibility and supported provider semantics. A static screenshot proves none of the mounted effects.
8. **Verdict:** record the specific observed problem, why it impedes the job, shared source, severity/reach, proposed remedy and verification owner. “Looks good”, generic scores and a field-presence checklist are insufficient. A reviewer may reject the composition even when all automated checks pass.

## Coverage and evidence ledger

Reuse catalog identity and existing state/flow-edge maps. Each row needs catalog ID, job step, scenario, state/precondition, route, renderer/source revision, fixture identity, viewport/container, theme, zoom, capture reference, content-purpose assessment, interaction proof, finding links and current disposition. Include screenshots of the actual production preview, with enough surrounding context to judge hierarchy; crop details only as supplemental evidence.

Review both breadth and depth: every declared area and material flow, all applicable happy/error/boundary states, and the controls/sections that make them work. Do not claim all interactions were tested because endpoint screenshots exist. New missing states remain visible until implemented or excluded with a source-backed reason.

Keep case statuses explicit: unreviewed; reviewed with findings; repair planned; repaired and reverified; justified non-applicable/equivalent; deferred with concrete consequence and owner decision where required; operator evidence pending. Preserve the source and scope of each judgment. Do not count repeated case rows as unique defects.

An independent review pass must inspect the rendered task against the contract before presenting it as ready to the owner. It must be able to fail the implementation for hierarchy, purpose or copy, even when it passes technical checks. Do not label an agent's review as real operator validation.

## Bounded execution and completion gates

- Pick the next batch by task blockage, recurrence and shared-source reach. Record affected jobs/states and explicit exclusions before implementation. Existing owner screenshots become test cases and pattern-level findings, not an endless queue of isolated CSS patches.
- Use discuss → UI contract → plan/check → implement/review → focused verification → phase acceptance. Persist the review rubric, ledger and chosen batch in the phase artifacts so execution cannot skip the qualitative gate.
- Preserve the new brand. Show matched before/after images while working; repair known defects before asking an operator to review the flow again. Keep ordinary examples representative and stress cases separately named.
- Start headless/background, use the smallest reliable observable checks, and reuse evidence only when source/asset/scenario identities match. Verify affected rows after a shared change. A full multi-thousand-case scan is not the default for each local iteration; preserve its coverage requirements at the appropriate batch gate and retain partial evidence rather than restarting completed work blindly.
- Full acceptance requires complete declared coverage, repaired task blockers, reasoned dispositions for remaining issues, maintained behavior/accessibility/authorization, and only genuinely human-only questions left for operators. A screenshot count, a green build or an audit with open findings is not acceptance of the design.

## Current decision and next action

The current pilot implements and verifies the header grid/secondary metadata, same-view peer tabs/history, readable subscription states, purposeful disclosures and removal of duplicate navigation. Independent findings about nullable link labels and tax wording are repaired. See the [pilot ledger and evidence](../phases/257-customer-subscription-investigation-experience/257-PILOT-REPAIR.md). Current observable acceptance is covered by automated/expert evidence; the owner explicitly waived the manual observation as a gate. This is not broad Admin design acceptance or measured operator research.

The owner selected the recommended v1.69 extension. Phase insertion is recorded through the GSD phase workflow. The revised pilot is independently verified and complete. Phase 257.1 context, UI contract and plans are now independently checked; proceed with the bounded review execution. Do not request the waived manual observation again. Do not fabricate completed plans or advance the pending checkpoint. No further scope confirmation is needed for this approved program.
