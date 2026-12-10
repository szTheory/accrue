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
- ✅ **v1.73 Admin UI Consistency** — Phases 269–272 (completed locally 2026-12-03) — [archive](milestones/v1.73-ROADMAP.md)
- ⚠ **v1.74 Release Readiness and Candidate Integration** — Phases 273–276 (audit refreshed 2026-12-10: 6/7 requirements satisfied; candidate `226d936d2` passes hosted gates; HOLD pending the GATE-01 coverage disposition) — [requirements](REQUIREMENTS.md) · [audit](v1.74-MILESTONE-AUDIT.md)

## Current Milestone: v1.74 Release Readiness and Candidate Integration

**Goal:** Prepare a reviewable release candidate containing all completed work since v1.7.0 — v1.68 through v1.73 plus the verified Event timestamp migration — and provide exact-source readiness evidence and a ship/hold recommendation.

**Scope:** The accepted v1.73 Admin baseline is included for release readiness, not reopened for UI work. The candidate includes the full completed post-1.7.0 source line and Event UTC correction. It covers `accrue`, `accrue_admin`, and `accrue_portal`. Public merge and Hex publication remain a separate release decision.

**Release context:** Published packages remain at 1.7.0. Public `main` held the v1.67 / 1.7.0 baseline until 2026-12-10, when PR #59 merged the candidate (`9e25c4049`). Draft [PR #58](https://github.com/szTheory/accrue/pull/58) is older Phase 254 evidence and explicitly not for merge. Its checks do not prove the full candidate. The Event timestamp migration fixes new writes after application; historical rows may retain timezone shifts because the original session timezone is unavailable. See the [verified quick-task record](quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md).

**Audit status (refreshed 2026-12-10):** 6/7 requirements satisfied, and phases 273, 274, and 276 passed. Candidate `226d936d2e078c78b0a1489c5e1c3682b326b372`, the final PR #59 head, passed every required hosted job. That covers CI 48585728747 and Browser UAT 48585728725, and Stripe test mode passed in dispatch run 48592419586. The read-only Release Please readiness dry-run passed: 1.7.0 → 1.8.0, with no truncation. PR #59 was merged to `main` as `9e25c4049`. GATE-01 stays partial on its coverage clause: six tests left default hosted execution. See the [milestone audit](v1.74-MILESTONE-AUDIT.md) and [hosted evidence](phases/275-exact-candidate-gates-and-blocker-closure/275-HOSTED-EXACT-SHA-EVIDENCE.md). The 2026-12-07 local audit figures are historical.

| Phase | Goal | Requirements | Depends on |
|---|---|---|---|
| 273. Candidate lineage and source reconciliation | Establish the exact source boundary for the complete candidate. | CAND-01, CAND-02 | — |
| 274. Linked packages and migration readiness | Align package release contracts and verify Event migration delivery. | PKG-01, MIG-01 | 273 |
| 275. Exact-candidate gates and blocker closure | Verify the candidate against release gates and close confirmed failures. | GATE-01, GATE-02 | 274 |
| 276. Release decision handoff | Deliver a source-linked ship/hold recommendation. | HAND-01 | 275 |

### Phase 273: Candidate lineage and source reconciliation

**Goal:** Make the full post-1.7.0 source candidate traceable to the published baseline and completed local milestones.

**Requirements:** CAND-01, CAND-02
**Depends on:** None

**Success criteria:**
1. A candidate base, exact head, package scope, and complete source-change inventory cover all completed work since v1.7.0 and the Event timestamp task.
2. Every package source change maps to completed phase or quick-task evidence, or receives an explicit disposition; no unrelated or unexplained source change remains.
3. PR #58 and earlier CI results remain bound to their tested SHA. If a new public branch or PR is needed for exact-head CI, identify the action before pushing.

**Status:** Complete — 1/1 plan executed, independent code review clean, and verification passed 9/9 on 2026-12-05. See the [verification report](phases/273-candidate-lineage-and-source-reconciliation/273-VERIFICATION.md) and [source inventory](phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.md).

### Phase 274: Linked packages and migration readiness

**Goal:** Prepare all three linked package release contracts and the Event migration path for the candidate.

**Requirements:** PKG-01, MIG-01
**Depends on:** Phase 273
**Status:** Passed (re-verified 2026-12-10). MIG-01 is verified. PKG-01 is verified by the read-only readiness dry-run on `main` at `9e25c4049`, whose tree is identical to candidate `226d936d2`: all three packages 1.7.0 → 1.8.0, with no truncation.

**Success criteria:**
1. The Release Please dry-run finds all three linked packages, a stable target version, and an untruncated commit window; package versions, manifest, dependencies, changelogs, release notes, and runbook agree with the current automation.
2. Candidate package artifacts contain the UTC migration and expected release metadata.
3. Host instructions and install evidence explain how to apply the migration, its effect on new writes, and the historical-row limitation.

### Phase 275: Exact-candidate gates and blocker closure

**Goal:** Prove the candidate against the required release checks and resolve confirmed blockers without reducing gate strength.

**Requirements:** GATE-01, GATE-02
**Depends on:** Phase 274
**Status:** Gaps found (re-verified 2026-12-10, 4/5). Every required hosted job passes on `226d936d2`. GATE-02 is verified through Stripe test mode via `workflow_dispatch`. GATE-01 is partial: coverage preservation for six reclassified tests is not evidenced.

**Success criteria:**
1. Required deterministic gates run against one exact candidate SHA; checks on old `main` and PR #58 do not substitute for candidate evidence.
2. Confirmed failures are fixed at their cause and retested. Provider checks follow the existing release trigger and policy; skipped or unavailable checks are recorded as limits, not passes.
3. The CI critical path is measured and any optimization is evidence-backed. If local Docker-backed checks run, record scoped resource inventory and cleanup using the [Docker lifecycle note](notes/2026-11-19-docker-resource-cleanup.md).

### Phase 276: Release decision handoff

**Goal:** Give the maintainer a source-linked basis for a ship/hold decision.

**Requirements:** HAND-01
**Depends on:** Phase 275
**Status:** Complete for HAND-01. The handoff was updated 2026-12-10 for candidate `226d936d2`. It recommends HOLD under the scope amendment until the GATE-01 coverage clause is resolved, and it lists the open publishing items.

**Success criteria:**
1. The handoff identifies the candidate SHA and included work, linked package versions, migration steps, verification evidence, provider limits, and measured CI critical path.
2. The ship/hold recommendation follows the existing release policy and identifies every remaining blocker.
3. Public merge and Hex publication remain outside this milestone and require a separate release decision.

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

The Event timestamp correction was completed and verified in a [separate Quick task](quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md). Existing hosts apply the migration to correct new writes. The remaining v1.67 future items stay recorded in [its requirements archive](milestones/v1.67-REQUIREMENTS.md#future-requirements).

## Rolling UI Roadmap

These are directional priorities, not approved future milestones. Refresh them at each milestone kickoff using current source, JTBD evidence, owner feedback, cost, and unresolved findings.

For the next Admin UI kickoff, reuse the [Journey review efficiency takeaways](notes/2026-12-03-fablebook-admin-review-efficiency.md). Consider the bounded Payment and refund comparison if repeated review corrections or evidence assembly still cost material time.

| Priority | Candidate horizon | Entry trigger |
|---|---|---|
| 1 | Keep the accepted Admin baseline stable. | v1.73 closed the failed replay review and composed control findings. Reopen a specific job on a reproduced blocker or adopter need. |
| 2 | Continue through remaining Admin jobs, ranked by reproduced operator impact. | Phase 268 re-ranks Recovery, Webhooks, Connect, and coupons. A blocked decision, inaccessible action, shared regression, or new owner/adopter observation can reopen the affected job. Use the [realistic scenarios](notes/2026-11-21-admin-storybook-realistic-billing-scenarios.md) and [adversarial rubric](notes/2026-11-21-admin-storybook-adversarial-review.md). |
| 3 | Reassess remaining visual evidence limits and curated stories after selected jobs improve. | New evidence can change a design decision or verify a selected fix; no screenshot-count target. |
| 4 | Consider host-brand-aware Portal customer journeys. | Admin work has diminishing returns and a concrete adopter or host need authorizes a separate scope. |

Consider the [Needs attention queue seed](seeds/SEED-261121-td4-billing-operator-work-queue.md) when operators repeatedly miss actionable work across existing destinations. Consider the [agent-facing CLI seed](seeds/SEED-261125-113-agent-facing-cli-api.md) at a later kickoff after the owner calls diminishing returns on Admin work and concrete adopter or operational evidence supports it.

## Next

**Owner disposition for v1.74.** Candidate `226d936d2` passes every required hosted gate and is merged to `main`. PKG-01 and GATE-02 are verified. One item keeps the [scope amendment](phases/275-exact-candidate-gates-and-blocker-closure/275-SCOPE-AMENDMENT.md)'s HOLD in place: GATE-01's coverage clause. Accept the six reclassified tests as limits, or run them on this SHA. Then refresh the [milestone audit](v1.74-MILESTONE-AUDIT.md).

Before the 1.8.0 release PR can open, two items need attention:

- Confirm the merge-commit CI and Browser UAT results on `main`; they were in progress when this was recorded.
- Investigate the failed Release Please workflow run 48600598335.

Publishing steps belong to the owner's decision in the [Phase 276 handoff](phases/276-release-decision-handoff/276-RELEASE-HANDOFF.md): merging the release PR, publishing to Hex, and running released-package consumer checks.
