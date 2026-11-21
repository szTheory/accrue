# Requirements: Accrue

**Defined:** 2026-11-21  
**Milestone:** v1.70 — Admin UI Quality Continuation  
**Core Value:** A Phoenix developer can install Accrue + its companion admin UI, and launch a real SaaS with subscription billing on day one, without avoidable integration or release risk.

## v1.70 Requirements

### Whole payment investigation and refund job

- [x] **UIQ-01**: An Admin operator can investigate a questioned payment from its supported entry point, identify the billed customer and owner, understand the local/provider status and available evidence, and know what is confirmed, pending, missing, or unknown without invented certainty.
- [x] **UIQ-02**: Where the existing charge is eligible and the current actor is authorized, an Admin operator can review and submit a refund for the exact payment and amount/currency, receive a truthful confirmed/pending/failed/unknown outcome, and return to the prior task context; dismissal or an unsupported state does not imply a refund occurred.
- [x] **UIQ-03**: The complete payment investigation/refund job is reviewed as a coherent production-owned composition, with static story evidence separated from mounted authority/action proof; applicable success, uncertainty, ineligible, narrow-layout, and theme states are represented with source-bound evidence and explicit limits.

### Confirmed cross-flow corrections

- [x] **UIQ-04**: Confirmed repeated Admin UI defects selected from the JTBD catalog, current source, prior owner-feedback map, or Phase 259 are fixed at their lowest shared owner; every affected catalog consumer is rechecked, and unrelated or resolved historical findings retain explicit dispositions instead of being reopened by count.

### Continue-or-stop decision

- [x] **UIQ-05**: The milestone closes with a prioritized disposition of high-impact Admin findings and visual-evidence gaps, a cost/impact-based recommendation to continue UI work or change focus, and a linked next-job roadmap. Ending v1.70 does not itself imply that Admin UI quality work is complete.
- [x] **UIQ-06**: The next-milestone kickoff can retrieve the approved working role, review contract, v1.69 evidence limits, prioritized candidate jobs, and separate timezone quick-task through a linked planning note and future-trigger seed.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Fixing `accrue_events.inserted_at` timezone behavior | Separate bounded correctness change; retain as a GSD quick task instead of expanding this UI milestone. |
| New billing capability, new Admin room, or broad domain redesign | The milestone improves existing supported Admin jobs only. |
| Portal screen redesign | Requires a concrete host/adopter job and separate host-brand-aware scope after Admin diminishing returns. |
| Automatic visual pass for all 136 unassessed Phase 257.13 cases | The owner accepted that evidence limit; expand only where evidence changes a decision or validates a selected fix. |
| Manual operator-comprehension checkpoint | The owner previously waived this as a blocking gate. Keep comprehension unmeasured unless real adopter evidence is independently obtained. |
| New brand, evaluator framework, broad dependency migration, Fablebook transition | No current evidence requires these changes. |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| UIQ-01 | Phase 259 | Complete |
| UIQ-02 | Phase 259 | Complete |
| UIQ-03 | Phase 259 | Complete |
| UIQ-04 | Phase 260 | Complete |
| UIQ-05 | Phase 261 | Complete |
| UIQ-06 | Phase 261 | Complete |

**Coverage:** 6 requirements; all mapped to one v1.70 phase.
