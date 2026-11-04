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

## Planning Doctrine

Accrue remains in **stable-core / demand-driven expansion** posture. New feature milestones require a concrete adopter failure mode, correctness/security/data-loss risk, repeated support issue, operational failure, or explicit strategy change recorded in `PROJECT.md` or `STRATEGY.md`.

Historical friction-backlog anchors remain canonical in the [v1.17 inventory](research/v1.17-FRICTION-INVENTORY.md): [INT-10 / Phase 63](research/v1.17-FRICTION-INVENTORY.md#backlog--int-10-phase-63), [BIL-03 / Phase 64](research/v1.17-FRICTION-INVENTORY.md#backlog--bil-03-phase-64), and [ADM-12 / Phase 65](research/v1.17-FRICTION-INVENTORY.md#backlog--adm-12-phase-65).

Deferred StoreKit, Crosswake physical-device, and Admin UI ratchet work must be explicitly re-scoped by a future milestone before execution. Google Play remains backlogged in SEED-007 until Android is scheduled or a second adopter requires it.

## Current Position

v1.68 is complete and archived: all 22 requirements, 34 plans and 73 tasks across Phases 252–254 are complete. All phase verifications passed; executable UAT passed 124/124, 24/24 and 70/70 by phase. See the [milestone record](MILESTONES.md), [requirements archive](milestones/v1.68-REQUIREMENTS.md), and [phase archive](milestones/v1.68-phases/).

No v1.68 milestone audit was produced. The closeout artifact scan found no new open items and recorded 12 earlier acknowledgements as carried-forward overrides. Phase 252's 19/24 UI review and four presentation findings, plus three Phase 254 polish findings, are deferred to the next UI redesign direction; they are not blocking behavior, accessibility, security or data-correctness findings.

The next planning direction is to map audience jobs, personas, flows and content hierarchy, then coordinate the new brand, domain language, UI and documentation. See the durable [brand, language and UI direction note](notes/2026-11-04-brand-language-ui-direction.md). This is not an opened milestone; use `$gsd-new-milestone` to define scope and fresh requirements.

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

No next milestone is open. Start `$gsd-new-milestone` when ready to scope the brand, language and UX work from the owner direction note.
