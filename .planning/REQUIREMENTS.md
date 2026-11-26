# Requirements: Accrue

**Defined:** 2026-11-21

**Milestone:** v1.71 — Systematic Admin UI Quality

**Core Value:** A Phoenix developer can install Accrue and its companion admin UI and launch a real SaaS with subscription billing on day one, without avoidable integration or release risk.

## v1.71 Requirements

### Audit Events to billing record

- [x] **UIQ-07**: An Admin operator can follow a supported Audit Events subject link to its billing record and return to the same filtered event list within the current authorized owner scope.
- [x] **UIQ-08**: The selected Audit Events Storybook job shows a realistic billing-related event, its actual retained billing-record path, and the return context. Competing or duplicate destinations are removed/consolidated or given a source-backed reason to remain; static stories are not treated as mounted authorization proof.

### Payment/refund action and outcomes

- [x] **UIQ-09**: In an eligible Payment Storybook scenario, the actual **Refund charge** entry affordance is visibly present and reachable; in applicable ineligible scenarios, its absence or disabled state has a clear reason. Static review remains inert and cannot dispatch a provider action.
- [x] **UIQ-10**: The selected Payment/refund Storybook job exposes the consequential review and outcome states through a coherent entry path, including pending/unknown or failure conditions where applicable. Mounted evidence continues to verify authorization, fresh target validation, and actual interaction.

### Invoice/activity and shared quality

- [x] **UIQ-11**: An Admin operator can complete realistic invoice and Recent activity handoffs with clear record identity, plain domain language, useful failure or missing-evidence branches, and return to the relevant task context.
- [x] **UIQ-12**: Confirmed findings in the selected slices are fixed at their lowest useful shared source; adjacent consumers are rechecked. Other source-backed findings receive an explicit remove, consolidate, reshape, retain-with-reason, or named-deferral disposition.

### Owner feedback and closeout

- [x] **UIQ-13**: Before final audit/archive, the owner receives a refreshed stable Phoenix Storybook review with direct links and guidance on what to inspect. Walkthrough controls are visually distinct from the embedded Admin product, and feedback is linked to the catalog job/state/source; in-scope findings are fixed and rechecked, while scope-changing findings are returned for a decision.

## Out of Scope

| Feature | Reason |
|---|---|
| New billing capability, Admin room, assignment queue, or shared refund-approval workflow | This milestone improves existing supported jobs; new operator capabilities need separate evidence and scope. |
| Portal redesign or new brand/profile | No concrete Portal job is selected. |
| Blanket redesign or recapture of all 83 catalog entries or the 136 accepted historical visual gaps | The catalog is the map; prioritize bounded jobs and expand captures only when they answer a decision or verify a fix. |
| Live-provider refund dispatch from Storybook | Keep the preview non-dispatching; verify real behavior through the existing mounted Fake-backed test paths. |
| Paid critique framework, Storybook migration, or broad UI/test dependency | Existing Phoenix Storybook, LiveView tests, and local browser checks provide the needed evidence. Keep the dependency tree small. |
| Operator-comprehension study or claim | The owner’s final design-feedback session is included; it does not establish operator comprehension. |
| `accrue_events.inserted_at` timezone fix | Separate bounded correctness task for `$gsd-quick`. |

## Future Requirements

- Continue through remaining Admin areas and flows using the JTBD catalog until supported work reaches diminishing returns; select each next slice from current task impact and evidence.
- Consider a billing work queue only when repeated, actionable operator work is established from source or adopter evidence.
- Consider Portal work only with a concrete host/adopter job and separate scope.

## Traceability

| Requirement | Phase | Status |
|---|---:|---|
| UIQ-07 | Phase 262 | Complete |
| UIQ-08 | Phase 262 | Complete |
| UIQ-09 | Phase 263 | Complete; seven plan flags carried forward unresolved by owner validation |
| UIQ-10 | Phase 263 | Complete; seven plan flags carried forward unresolved by owner validation |
| UIQ-11 | Phase 264 | Complete |
| UIQ-12 | Phase 265 | Complete |
| UIQ-13 | Phase 265 | Complete |

**Coverage:** 7 requirements; each is assigned to exactly one approved v1.71 phase. Phases and observable success criteria are recorded in [the roadmap](ROADMAP.md).
