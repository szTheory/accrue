# Requirements: Accrue

**Defined:** 2026-11-25

**Milestone:** v1.72 — Admin Invoice Investigation and Storybook Reliability

**Core value:** A Phoenix developer can install Accrue and its companion Admin UI and launch a real SaaS with subscription billing on day one, without avoidable integration or release risk.

## v1.72 Requirements

### Storybook walkthroughs

- [x] **UIQ-14**: A reviewer can navigate the composed Event and Recent activity walkthroughs and use their retained focus, label, and disclosure controls within the intended step. Both documents have unique IDs, and their existing step anchors, inert preview controls, and mounted Admin ID contracts are preserved.

### Invoice investigation

- [x] **UIQ-15**: An Admin operator can read the remaining balance and collection state on invoice detail, using recorded payment, due-date, and applicable tax or ownership facts. Ordinary, partial-payment, and missing-evidence examples distinguish supported explanations from unknown collection facts and distinguish an unloaded activity history from a confirmed empty history.
- [x] **UIQ-16**: An Admin operator can open the matching invoice from the filtered queue, inspect applicable evidence through the retained controls, and return to the same authorized owner and query. Any changed affordance has Storybook reachability evidence and mounted evidence for its affected behavior.

### Review and next priority

- [x] **UIQ-17**: Before milestone audit and archive, the owner receives the refreshed stable seeded Phoenix Storybook after the first-pass checks, with direct links to the ordinary investigation and meaningful failure and stress examples. Feedback is recorded against the catalog, state, and source. In-scope changes are rechecked, and changes to scope return to the owner for a decision.
- [x] **UIQ-18**: The owner receives a ranked next Admin job or a diminishing-returns recommendation based on observed task impact, affected consumers, confidence, and fix cost. Remaining findings carry a disposition and specific evidence that could reopen them.

## Future Requirements

- Rank Recovery and Webhooks against Connect, coupons, and other Admin jobs using a reproduced blocked decision, inaccessible action, or new owner or adopter evidence.
- Consider the [billing work queue](seeds/SEED-261121-td4-billing-operator-work-queue.md) when repeated actionable work is established. Consider the [agent-facing CLI](seeds/SEED-261125-113-agent-facing-cli-api.md) after the owner calls diminishing returns on Admin work and concrete adopter or operational evidence supports it.
- Consider Portal work when a concrete host or adopter job supports separate scope.

## Out of Scope

| Feature or evidence | Reason |
|---|---|
| New billing actions, provider parity, Admin rooms, work queue, CLI/API, or Portal redesign | This milestone covers existing investigation and review paths. |
| Release work, live-provider actions, and a reopened refund polish pass | Existing billing and Refund evidence boundaries carry forward. Any regression is evaluated against the affected change. |
| Broad recapture, tool migration, or operator-comprehension study | The existing inventory guides bounded checks. Owner feedback supports design decisions. Operator comprehension remains unmeasured. |
| `accrue_events.inserted_at` timezone fix | Separate bounded correctness task for `$gsd-quick`. |

## Traceability

| Requirement | Phase | Status |
|---|---:|---|
| UIQ-14 | Phase 266 | Complete |
| UIQ-15 | Phase 267 | Complete |
| UIQ-16 | Phase 267 | Complete |
| UIQ-17 | Phase 268 | Complete |
| UIQ-18 | Phase 268 | Complete |

All five requirements map to one phase each in the [roadmap](ROADMAP.md#v172--admin-invoice-investigation-and-storybook-reliability).
