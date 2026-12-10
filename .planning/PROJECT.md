# Accrue

## What This Is

Accrue is an open-source Elixir/Phoenix payments and billing library, inspired by Pay (Rails) and Laravel Cashier but built idiomatically for the Elixir/Ecto/Plug/Phoenix ecosystem. It gives Phoenix SaaS developers a batteries-included "jumpstart" for everything a real SaaS business needs on day one — subscriptions, checkout, invoices, coupons, emails, PDFs, webhooks, admin UI, telemetry — without the migration pain and design regrets earlier libraries accumulated.

Tagline: *"Billing state, modeled clearly."*

## Core Value

**A Phoenix developer can install Accrue + its companion admin UI, and launch a real SaaS with subscription billing on day one** — complete, production-grade, with idiomatic Elixir DX, strong domain modeling, tamper-evident audit ledger, great observability, and zero breaking-change pain for at least the first major version. Everything else is in service of that.

## Development Posture

**stable-core / demand-driven expansion.** As of **2026-05-31**, Accrue is considered **done enough for its declared scope**: the canonical SaaS billing loop is complete, the dual-provider gateway subscription core is bounded and documented, and the remaining work is release readiness, maintenance, support-contract hardening, or explicitly justified strategic expansion.

**Verification posture — shift left by default:** Target zero human verification or manual UAT for every phase. Convert each testable acceptance claim into the cheapest high-fidelity executable check: unit/property tests for local rules; integration/contract tests for package and persistence seams; browser E2E for served user journeys; smoke checks for deployment seams with recurring value. Put deterministic checks that protect recurring behavior in merge-blocking CI; avoid duplicate or flaky gates when a check has no recurring value. Generate and retain automated UAT evidence, but do not ask the maintainer to confirm outcomes already established by passing evidence. Hand off only genuine product decisions, unavailable credentials/bootstrap, irreversible external actions, or subjective judgment that cannot reasonably be represented by a repeatable check. For visual/UI claims, prefer stable screenshot comparisons plus accessibility, focus, responsive-layout, and computed-style assertions; document any irreducible human-only boundary once so it is not rediscovered every phase.

Default future milestone posture:
- Prefer **release-readiness, maintenance, documentation truth, verifier hardening, and adopter-proof closure** over new product surface.
- Do **not** start broad feature milestones because a deferred idea exists. Require a concrete adopter failure mode, correctness/security risk, repeated support issue, or explicit strategy change.
- Treat polish as backlog unless it removes a real onboarding, operational, verifier, or support-contract failure mode.
- For small, stable behavior, prefer a concise local implementation over another dependency when it is easy to own. Add a dependency when its concrete correctness or maintenance benefit justifies its transitive security and upkeep cost.
- Keep Stripe / Braintree / Fake support **capability-explicit**. Any processor-surface change must update behavior, support matrix, docs, examples/verifiers, and release notes together.
- Preserve the architectural boundary: `accrue` owns billing domain and public facades; `accrue_admin` owns operator UI; `accrue_portal` owns customer self-serve UI; host apps own Repo, migrations, Oban supervision, auth, session, runtime secrets, and app-domain membership policy.
- For Docker-backed phase and milestone work, plan and verify task-scoped cleanup using the [Docker resource lifecycle note](notes/2026-11-19-docker-resource-cleanup.md); keep shared services and persistent or unattributed data intact.

### Post-v1.48 pause rule

After v1.48, broad feature milestones remain closed by default unless reopened by concrete adopter failure, correctness/security/data-loss risk, repeated support issue, operational failure, or explicit strategy change.

A historical anchor, dormant seed, or deferred idea never opens milestone scope by itself; any reopen decision must be recorded in `.planning/PROJECT.md` or a future strategy artifact before `.planning/ROADMAP.md` or `.planning/STATE.md` changes.

v1.49 **Realistic Demo App & Adoption Evidence** shipped on **2026-06-02**. The checked-in host now has rich PingPal-style demo data, Docker-first local evaluation, deterministic Playwright E2E coverage, CI Docker smoke, mandatory periodic live-Stripe parity, and a Start Here documentation path for adopters.

## Current State

**Previous milestone: v1.69 — Audience & Brand-Aligned Admin Experience, completed and archived locally 2026-11-20.** It delivered 16 verified requirements across 18 phases, 101 plans, and 101 summaries. Seventeen phase reports passed; Phase 257.13 retains an owner-accepted bounded visual-evidence gap: six of 142 assigned cases have exact current visual-region matches and 136 remain unassessed. Operator comprehension, live-provider outcomes, remote CI, deployment, and publication are not claimed. The source-bound integration audit found all five intended flows wired with no cross-phase blocker. See the [v1.69 archive](milestones/v1.69-ROADMAP.md), [audit](milestones/v1.69-MILESTONE-AUDIT.md), [requirements](milestones/v1.69-REQUIREMENTS.md), and [phase records](milestones/v1.69-phases/).

**Latest completed milestone:** v1.74 Release Readiness and Candidate Integration closed on 2026-12-10 with a `tech_debt` override closeout. `accrue`, `accrue_admin` and `accrue_portal` 1.8.0 are published on Hex (release merge `493baa5de`; tags `accrue-v1.8.0`, `accrue_admin-v1.8.0`, `accrue_portal-v1.8.0`). GATE-01 is passed with known limits: six tests outside default hosted CI were accepted as limits by the maintainer and were not run. [Audit](milestones/v1.74-MILESTONE-AUDIT.md) · [Roadmap](milestones/v1.74-ROADMAP.md) · [Release outcome](milestones/v1.74-phases/276-release-decision-handoff/276-RELEASE-OUTCOME.md)

**Previous milestone:** v1.73 Admin UI Consistency was verified and archived locally on 2026-12-03. It aligned collection controls, record summaries, and guarded action feedback, then verified the composed Storybook and resolved the owner's refund result feedback. [Audit](milestones/v1.73-MILESTONE-AUDIT.md) · [Roadmap](milestones/v1.73-ROADMAP.md)

**Previous milestone:** v1.72 Admin Invoice Investigation and Storybook Reliability restored composed walkthrough controls and reorganized invoice detail around the balance, collection terms, and line items. [Audit](milestones/v1.72-MILESTONE-AUDIT.md)

**Current milestone:** None. No next milestone is chosen and the repository is in a resting state; Admin and operator UI work stays deferred until the owner reopens it. Open follow-ups are dormant seeds: [SEED-261210-wpy](seeds/SEED-261210-wpy-periodic-run-of-six-candidate-tests.md) (periodic run of the six tests default hosted CI skips) and [SEED-261209-ci1](seeds/SEED-261209-ci1-ci-fail-fast-and-feedback-latency.md). Reopen through `/gsd-new-milestone`. [Rolling roadmap](ROADMAP.md#rolling-ui-roadmap)

## Completed Milestone: v1.74 Release Readiness and Candidate Integration (**closed 2026-12-10, 1.8.0 published**)

**Goal:** Prepare a reviewable release candidate containing all completed work since v1.7.0 — v1.68 through v1.73 plus the verified Event timestamp migration — and provide exact-source readiness evidence and a ship/hold recommendation.

**Target features:**
- A source-bound candidate inventory reconciled with the published baseline, public refs, completed milestones, and the existing draft CI evidence.
- Release metadata, changelogs, package contracts, migration instructions, and historical timestamp limits checked across `accrue`, `accrue_admin`, and `accrue_portal`.
- Required exact-candidate release evidence, confirmed blocker resolution, and a ship/hold handoff with its evidence limits.

**Boundaries:** No new billing capability or Admin UI redesign. The milestone prepares release readiness; public merge and package publication remain a separate release decision.

**Authority:** The owner selected the full post-1.7.0 candidate scope at the v1.74 kickoff on 2026-12-03.

**Outcome:** Candidate `226d936d2` passed every required hosted job and merged to `main` as `9e25c4049`. A read-only Release Please readiness dry-run planned 1.7.0 to 1.8.0 for all three packages. 1.8.0 of `accrue`, `accrue_admin` and `accrue_portal` was published on 2026-12-10 after the release PR was aligned on its branch (README pins, curated changelogs, release-notes stories, re-minted Phase 276 `covered_digest`). Draft PR [#58](https://github.com/szTheory/accrue/pull/58) was not touched and was never evidence for this candidate.

**Known limit:** GATE-01 is passed with known limits, not proven for six tests. Four lineage tests skip on filtered history (`47c5344d2`) and two catalog evidence-capture tests are opt-in (`eb1de432a`). They were not run on the candidate. The maintainer accepted this on 2026-12-10 ("Accept as limits and archive"); acceptance is not a test result. See [requirements](milestones/v1.74-REQUIREMENTS.md) and [audit](milestones/v1.74-MILESTONE-AUDIT.md).

**Previous milestone: v1.68 — UI Storybook Stress Testing, completed 2026-11-04.** All 22 requirements remain complete across Phases 252–254 (34 plans). See the [v1.68 archive](milestones/v1.68-ROADMAP.md), [requirements](milestones/v1.68-REQUIREMENTS.md), and [phase evidence](milestones/v1.68-phases/).

**Previous milestone: v1.67 — Integration & CI Green, shipped 2026-10-26, released as 1.7.0.** All 12 requirements are Complete across Phases 249–251 (32 plans). What it delivered:
- The never-CI'd v1.63–v1.66 line (993 commits) landed on `main` through PR #49, a merge commit, green on its exact head. Every red was fixed at its source.
- CI is roughly twice as fast. A PR run went from about 38m to about 20m via a third-party `_build` cache, PR-only concurrency, docs dedupe and timeouts, and setup-beam is now SHA-pinned (#52, #53).
- The release-please workflow no longer empties the release PR when `main` moves, and a wedge check now catches a merged PR still labelled `autorelease: pending` (#54).
- 1.7.0 of `accrue`, `accrue_admin` and `accrue_portal` is on Hex with docs, published from the curated, exact-head-green release PR #55. The release notes are adopter-readable and include a known-issue note for the `accrue_events.inserted_at` session timezone.

**Release policy (maintainer, 2026-10-26):** "release early and often at any natural stopping point that is release worthy". Publishing is gated by an aligned, exact-head-green release PR and a fail-closed pre-merge gate.

**Evidence limits:** Two live-Stripe jobs are skipped by the provider-proof path classifier on doc-only pushes. They are recorded, not claimed. No milestone audit was run for v1.67; requirement evidence comes from the per-phase VERIFICATION files, all `passed`. Milestone tags stay local. See [roadmap archive](milestones/v1.67-ROADMAP.md), [requirements](milestones/v1.67-REQUIREMENTS.md) and [phase records](milestones/v1.67-phases/).

## Completed Milestone: v1.72 Admin Invoice Investigation and Storybook Reliability

**Goal:** Help a billing operator explain what remains due on an invoice from the facts Accrue has recorded, and make the composed Event and Recent activity Storybook walkthroughs reliable to navigate and inspect.

**Target features:** Step-local control references in the existing Event and Recent activity walkthroughs, a source-backed invoice queue → detail → filtered return review with corrections where findings warrant them, and a seeded Storybook feedback checkpoint before audit and archive.

**Authority:** The owner approved the v1.72 goal and Phases 266–268 on 2026-11-25, with parallel review limited to milestone direction, scope, and verification efficiency. OpenGSD owns subsequent phase discussion, planning, execution, and verification.

**Scope and evidence:** Existing Admin jobs and Phoenix Storybook, using the current JTBD inventory and v1.71 closeout evidence. Preserve the owner-scoped return path, static preview safety, and mounted behavior. Review the invoice explanation before choosing changes and preserve uncertainty where the record does not establish a reason. The work queue, CLI/API, Portal work, and new billing capabilities require separate scope. See the [archived roadmap](milestones/v1.72-ROADMAP.md), [requirements](milestones/v1.72-REQUIREMENTS.md), and [working priorities](notes/2026-11-21-admin-ui-quality-continuation.md#v172-kickoff-and-next-priorities).

**Follow-up:** The failed webhook delivery review opens v1.73. [Ranking](milestones/v1.72-phases/268-seeded-storybook-review-and-next-admin-priority/268-NEXT-JOB.md)

## Completed Milestone: v1.71 Systematic Admin UI Quality

**Goal:** Improve selected Admin operator jobs through adversarial Phoenix Storybook slices: make real actions and decision-relevant states visible, correct job misunderstandings and domain language, improve hierarchy/layout, and make shared UI patterns more coherent. Continue the quality program across milestones until supported work reaches diminishing returns.

**Authority:** On 2026-11-21, the owner approved the v1.71 direction and ordered roadmap after reviewing the next job, then asked for source-backed adversarial coverage and a final Storybook feedback/iteration checkpoint. Treat existing UI as material to critique and reshape; controls may be removed, consolidated, or redesigned when the job supports it.

**Target features:**
- Open a billing record from filtered Audit Events and return to the same filtered results within the current authorized owner scope; review and disposition the collection and Event-detail paths.
- Reopen the Payment/refund Storybook slice on the source-confirmed omission of the actual **Refund charge** entry action; preserve non-dispatching static stories and use mounted evidence for behavior.
- Review an ordinary invoice and Recent activity handoff as a complete job, including one useful failure or missing-evidence branch.
- Fix high-impact repeated issues at their shared primitive, pattern, copy owner, or composition, check adjacent consumers, and disposition remaining findings.
- Pause GSD Autonomous before final audit/archive, show the stable seeded Storybook to the owner with direct links and a guided review, iterate on in-scope feedback, then complete audit/archive.

**Boundaries:** Existing Admin behavior and presentation only. No new billing capability, new Admin room, Portal redesign, brand or Storybook migration, broad dependency, paid critique framework, or blanket replay of the accepted 136 unassessed historical visual cases. Static stories never trigger provider actions. Operator comprehension and live-provider outcomes remain unclaimed. `accrue_events.inserted_at` remains a separate GSD quick correctness task.

**Seed disposition:** Use SEED-010 as the continuing UI-quality context. Carry only SEED-004's delivered hierarchy/clarity principles; its diagnosis and new-room proposals remain out of scope. Apply the narrow GSD safety check from SEED-003 without turning general repo hygiene into milestone product work. Keep the billing work-queue seed dormant until recurring actionable work is evidenced.

**Source and process record:** [Approved scope, kickoff synthesis, canonical vocabulary, and owner-review procedure](notes/2026-11-21-admin-ui-quality-continuation.md) · [Owner feedback and refund blind spot](notes/2026-11-11-admin-ui-owner-feedback.md#owner-direction-and-refund-storybook-blind-spot-21-november-2026) · [Requirements](milestones/v1.71-REQUIREMENTS.md) · [Roadmap](milestones/v1.71-ROADMAP.md)

## Completed Milestone: v1.69 Audience & Brand-Aligned Admin Experience

**Goal:** Define evidence-backed audience jobs and deliver a source-linked, job-based Admin experience and Phoenix Storybook map before broader UI refinement around `brandbook-v2`.

**Delivered:**
- A source-linked audience/journey map and complete Admin JTBD/Storybook inventory, with Portal identity, authorization, and branding boundaries kept host-owned.
- An opt-in Accrue Admin brand profile that preserves legacy Admin configuration and Portal host branding.
- A customer/subscription investigation experience and bounded follow-up remediation across shared filters, record identity, empty/loading/error summaries, recovery, activity, webhooks, Connect, coupons, and billing detail.
- Production-backed Phoenix Storybook compositions with realistic scenarios and explicit source, static-render, mounted-behavior, provider, and operator-evidence limits.
- A Cadence project/demo identity, audience-specific first-hour path, and source/docs route contract. A dependency-free README/identity check now runs before Node and BEAM setup in CI.

**Evidence and limits:** Sixteen of sixteen mapped requirements are verified, and the static integration audit traced five of five expected flows with no blocker. Phase 257.13 remains `gaps_found`: six of 142 assigned visual cases have exact current visual-region matches and 136 remain unassessed, including dark theme, narrow outer viewports, and several long-content states. The owner accepted this limit on 2026-11-20 to proceed to Phase 258. Real operator comprehension remains unmeasured under the owner-approved automated-check and independent-expert-review contract. No live-provider outcome, remote CI run, deployment, or publication is claimed.

**Authority and boundaries:** The owner approved the original direction on 2026-11-04, expanded the Admin review program on 2026-11-10, accepted Phase 257.13's bounded visual-evidence limit on 2026-11-20, and authorized local milestone closeout. The milestone adds no billing capability or Portal redesign. `brandbook-v2` is a design source, not a package SemVer commitment. Phoenix Storybook remains the workbench; no Fablebook migration was made. The project core value and stable-core posture remain unchanged.

**Local closeout:** Planning artifacts are archived under v1.69; the tag remains local. No merge, push, deployment, or release publication is implied.

## Planning Context for v1.69

This direction from the owner is now scoped into v1.69. The durable [brand, language and UI direction note](notes/2026-11-04-brand-language-ui-direction.md) remains the detailed source:

- Map audience jobs, personas, user flows and information hierarchy before any isolated or broad UI polish. Phase 256.1 is the comprehensive prerequisite: reconcile every Admin area, route/screen, section/subsection/group, pattern, state and flow to live sources; catalog it in Phoenix Storybook; audit each component, screen and full flow. Apply Fablebook's useful Primitive → Pattern → Area → Screen ideas without depending on its tooling.
- Begin moving to `brandbook-v2` at the earliest clean phase boundary. Coordinate new visual identity, domain language, UX microcopy, README/package pitch, docs and demo examples. Keep `brandbook/` until the owner confirms the switch is complete.
- Give the demo app a direct project/task-tracking name; Taskly is acceptable but not required. Test-only fixture names are lower stakes; anything users see in the demo or docs should clearly communicate the domain.
- Preserve behavior, accessibility, security and data-correctness checks. Defer presentation checks likely to become obsolete during redesign, and revisit Vale only after copy rules stabilize.

**Previous milestone: v1.66 — Admin Usability and Visual Consistency, archived locally 2026-10-12.** All16requirements satisfied across Phases245–248,18 actual plans and41 task entries. Canonical phase checks passed14/14,10/10,31/31 and3/3 before archival; independent integration verified7/7handoffs and7/7flows with zero blockers. Audit is tech_debt; five incumbent design notices newly acknowledged and six earlier acknowledgements carried forward. Existing Admin collection controls, search, tables, exact Local/UTC timestamps, detail/navigation/status language and currency-qualified recovery are delivered; host-only scenarios and the13-topic/five-finding ledger make bounded evidence reproducible. See [audit](milestones/v1.66-MILESTONE-AUDIT.md), [integration](milestones/v1.66-INTEGRATION.md) and [phase records](milestones/v1.66-phases/).

**Evidence limits:** Historical receipts retain their recorded revisions and visual scores. Final Phase248 evidence is10inspectedcaptures across4scenarios at112d484d; ordinary1/1 and held-out3/3 are recorded, with fresh23Nodecontracts,13hosttests and4lifecycle controls for the later cleanup correction. This is representative evidence, not all-route or all-interaction subjective acceptance. Archival moves invalidate the runtime's path-bound digest projection; the archive preserves each passed pre-move receipt and does not claim a new post-move phase verification. Local completion does not claim remote CI, merge, publication or tag push.

**Post-archive tooling:** Canonical archive lookup now keeps recorded proof commands usable. Fresh 27 Node controls and both validators pass; this is tooling evidence, not a new phase-level verification verdict. See [archive compatibility](milestones/v1.66-ARCHIVE-COMPATIBILITY.md).

## Completed Milestone: v1.68 UI Storybook Stress Testing

**Goal:** Make the existing subscription job inspectable and improvable through production-backed compositions, realistic scenarios and repeatable mobile/light/dark quality checks, then expand the demonstrated method across the UI.

**Authority:** On 2026-10-26 the owner identified compositional Storybook coverage as the next major UI quality opportunity, requested and received a bounded multi-role research/adversarial review, then approved the recommended three-phase proposal with “what do u rec? do that”. This explicit strategy decision reopens quality work on existing surfaces under the stable-core posture. It authorizes derived requirements, routine implementation choices and the recommended roadmap without repeated confirmation of the same scope.

**Target features:**
- Components → small groups → areas → sections → whole pages per job, starting with finding, understanding and safely acting on a subscription. Stories call production rendering and copy/eligibility/link owners; metadata or copied page markup cannot stand in for composition coverage.
- Shared deterministic launch/team scenario facts and narrow story/test/seed adapters, with domain and persisted-conformance checks, explicit actor/billable/provider identities, and preserved ordinary/held-out fixture safety.
- A variation-aware reachable-situation manifest, real toolbar/table and full subscription-page examples, and mounted acceptance for authorization, queries, patches, lifecycle, actions and truthful outcomes.
- Mobile-first real/container/breakpoint-width coverage, both themes, professional typography, restrained colors, clear hierarchy, coherent journeys, consistent user-facing domain language and power-user depth. Bounded rendered review complements mechanical checks; baseline stability alone is not design excellence.
- Safe isolated local lab launch, dev/test-only scenario packaging, first-slice CI trigger coverage, conservative consumer selection, selected visual regression, measured cost and evidence-backed scenario pruning.

**Evidence and decisions:** [owner direction](notes/2026-10-26-ui-storybook-quality-direction.md), [research recommendations](research/ui-quality-engine/RECOMMENDATIONS.md), [approved scope and rolling roadmap](research/ui-quality-engine/MILESTONE-PROPOSAL.md), [adversarial review](research/ui-quality-engine/ADVERSARIAL-REVIEW.md). Research commit `ed4a9d68`. Existing group stories render metadata rather than described groups, and the subscription story copies an older screen; these source-backed process gaps justify the first slice without inventing current runtime UI defects.

**Boundaries:** Existing subscription job first; no new billing capability, provider parity, Admin room, rebrand, broad page rewrite, dependency campaign or parked paid-critic revival. Retain the component kitchen's independent test purpose and existing token ownership. Keep DataTable/stateful lifecycle where it belongs; static stories do not prove authority or money movement. Preserve host policy, exact scope, technical evidence, current canonical-host mounts and local milestone tags. Story rendering may be DB-free while the reused lab bootstrap is DB-backed: isolate its disposable DB/port/process from reset-capable test runs and prove that separation. No weakening gates, silent rebaselines, fixture sprawl or all-prop Cartesian product.

**Review/automation:** One assessment, one correction batch and one confirmation per coherent slice unless a named defect warrants reopening. Deterministic acceptance stays automated; owner taste is optional, not recurring manual UAT. Carry the known CI path-admission gap and review-server isolation findings into Phase 252. Measure startup separately from warm rendering before freezing preview/CI budgets. Prefer existing maintained tooling and small local helpers; justify any necessary dependency explicitly.

**Selected seed context:** SEED-009 supplies the current proposal; SEED-004 supplies delivered M1 hierarchy/operator-clarity guardrails only, without M2/M3 expansion; SEED-003 supplies bounded prerequisite hygiene only. Seed files remain unchanged.

**Sequence:** Phase 252 production-backed subscription stories → Phase 253 real groups and whole subscription job → Phase 254 recurring quality, reviewed fixes and curation. All three phases are complete as of 2026-11-04; no later milestone has been approved.

**Closeout:** v1.68 completed all 34 plans and 22 requirements across Phases 252–254. Phase 254 finished 18/18 plans with all seven requirements accepted, independent verification passed 5/5, and executable UAT passed 70/70. The archive records 12 previously acknowledged items as carried-forward overrides; no new items were acknowledged.

## Rolling Roadmap and Deferred Priorities

The next UI and language effort should first establish audience jobs, personas, flows and content hierarchy, then align the demo, documentation and selected product surfaces to `brandbook-v2`. Treat the book as the quality north star for visual design, voice and microcopy while preserving technical accuracy and host branding boundaries. Keep Phoenix Storybook as the active tool until Fablebook's written readiness criteria are met. This is planning direction, not a committed phase sequence; the detailed note is [here](notes/2026-11-04-brand-language-ui-direction.md).

The [Event timestamp correction](quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md) gives new writes a UTC database default after migration. The remaining v1.67 future items are the broader `_build` cache, helper awareness of provider-proof `should_run`, and smaller deferred v1.66 fixes. [Prior future requirements](milestones/v1.67-REQUIREMENTS.md#future-requirements)

## Shipped Milestone: v1.67 Integration & CI Green (**shipped 2026-10-26, released 1.7.0**)

**Goal:** Land the never-CI-validated v1.63–v1.66 work (≈853 local commits ahead of `origin/main` 7971753a) on `origin/main`, green at an exact head SHA, and make 1.7.0 release-ready.

**Target features:**
- Local gate parity: every merge-blocking `ci.yml` check that can run locally passes on the integration head — planning-doc contracts restored after milestone archival, admin compiles under `--warnings-as-errors`, CSS/module-boundary contracts satisfied, Phase 190 browser probe failures triaged as regression vs stale contract, and all three packages' test suites green.
- Honest planning truth: stale `HANDOFF.json` removed, STATE refreshed, and the out-of-band 2026-10-11..19 owner-feedback commits (`3d7d949d..b4a7eeac`) recorded as outside GSD with their notes as receipts — no backdated plans or claimed verification.
- Remote integration: one PR from an accurately named integration branch; every required job `success` (not `skipped`) on the exact 40-hex head; visual baselines and `copy_strings.json` regenerated where intentional changes require it; merged with a merge commit (no squash/rebase) so SHA-bound evidence and the changelog survive.
- 1.7.0 release alignment: release-please PR aligned on its branch (README pins, curated CHANGELOG instead of raw `feat(2xx-yy)` lines, companion notes).

**Authority:** Maintainer approved this shape on 2026-10-24 after a read-only fan-out (integration strategy, full-history publication hygiene, planning-state audit, backlog inventory) and a local replay of `ci.yml` found ~14 blocking reds. The scheduled nightly CI on `main` skips nearly every job, so it is not evidence; the last full push-CI on `main` was green on 2026-09-18.

**Boundaries:** Fix reds at their source; no new product behavior. Pushing to the public remote and publishing to Hex each require an explicit maintainer yes. Keep GSD milestone tags local (owner note 2026-10-11). Deferred to a later milestone: webhook list multi-status filter and raw event-type duplication, recovery demo fixture integrity, LiveView 1.1.32 lock alignment, ExMoney deprecation, Storybook asset notice, Sigra wrong-password datetime triage, dead phase-190 `ci.yml:881` path alternation, mailglass 1.x cap documentation. Process lesson adopted: push an integration branch / draft PR at every milestone close so CI actually runs. Start at Phase **249**.

<details>
<summary>Completed v1.66 scope and delivery record</summary>

## Completed Milestone: v1.66 Admin Usability and Visual Consistency

**Goal:** Make existing Admin journeys intentional, understandable and consistent through a complete rendered inventory, feedback-led shared refinements, truthful evidence presentation and realistic evaluation data.

**Target features:**
- Enumerate and inspect existing Admin lists, details and materially distinct interaction states, including surfaces not yet reviewed by the owner.
- Consolidate collection controls, table identity/status presentation, timestamp display/copy and destination language at existing shared owners.
- Refine detail disclosures, webhook investigation/replay, payload controls and recovery metrics without obscuring supported actions or uncertain evidence.
- Separate realistic feedback-preview scenarios from adversarial fixtures and prove the changed journeys against their actual source revision.

**Authority:** Owner approved this scope and automatic continuation on 2026-10-11. The canonical evidence and decisions are in [owner feedback brief](notes/2026-10-11-admin-owner-feedback.md), committed initially as `f457df86`. This supersedes the unapproved search-only proposal. Existing UI defects and copy/query discrepancies provide a concrete operator failure mode under the stable-core posture.

**Boundaries:** Existing Admin and necessary evaluation-host tooling only. No new billing capabilities, Portal work, new Admin rooms, rebrand, dependency migration, or broad redesign. SEED-004 contributes only established hierarchy/clarity guardrails; its deferred diagnosis/new-room scope remains excluded. SEED-003 informs bounded hygiene. Keep milestone tags local; retain quick tasks without provenance. Start at Phase **245**, preserving completed Phase 244 and its evidence.

**Phase 245 baseline:** Complete and independently verified 14/14 on 2026-10-11. The isolated ordinary Fake preview has 24 source/asset-bound captures; authenticated browser checks passed 5/5 and focused seed/story checks 11/11. Route/state gaps stay explicit; no production UI refinement is claimed yet. Phase 246 owns collection controls, global search and tables.

**Phase 246:** Complete, independently verified 10/10, five plans and five requirements. Final Admin suite passed 718/0; 24 populated route/viewport/theme captures passed source, served-asset and PNG validation. Shared filters, search, identities and responsive copy controls are delivered. Existing copy feedback is a copied state; timestamp/toast conventions and detail/analytics refinements remain Phase 247. Capture attempts are preserved outside the working tree.

**Phase 248:** Complete and independently verified 3/3, two plans and two requirements. Four guarded ordinary/empty/failure/boundary scenarios have recorded mounted runs (ordinary 1/1, held-out 3/3) and ten inspected captures at source `112d484d`. Fresh 23 focused Node contracts and 13 host regressions pass; fixture cleanup is bounded to five IDs and independently checked. The 13-topic/five-finding proof ledger keeps historical receipts and current coverage limits explicit. The original 15/24 UI score is preserved; two visual evidence gaps and WR-01 are closed without claiming broad subjective acceptance. Milestone audit and archive are next.

**Phase 247:** Complete and independently verified 31/31 with zero unverified behavior, eight plans and six requirements. The Admin suite passed 730/0, both ordinary and held-out browser lanes passed, and twenty inspected captures identify source `48a8d7fdde48` and actual served assets. Shared Local/UTC timestamps and truthful copy, detail/replay/payload hierarchy, concrete destinations and currency-qualified payment recovery are delivered. Phase 248 owns reproducible evaluation scenarios and integrated confirmation. Initial failed evidence and bounded review dispositions remain preserved.

**Automation:** The owner's automatic-continuation instruction applies to requirement/roadmap defaults consistent with this scope and discuss→plan→execute work. Preserve concrete human decisions only when a new consequential ambiguity arises; do not repeat approvals for existing scope. Screenshot evidence must identify route/state, theme, viewport, scenario, revision and served assets; missing coverage stays explicit. Bound rendered review to one batched assessment, one correction batch and one confirmation per coherent slice unless a named defect justifies reopening.

</details>

<details>
<summary>Completed v1.65 scope and guardrails</summary>

## Archived v1.65 Scope: v1.65 Accrue Admin Language & Consistency

**Goal:** Make existing Accrue Admin screens clearer to support and billing operators about what happened and what to do next, while keeping exact technical evidence available for investigation.

**Target features:**
- Correct confirmed Admin copy that obscures current state, consequences, or a supported next action; preserve truthful outcomes and exact technical evidence.
- Align repeated Admin labels, destinations, and shared patterns where current evidence shows inconsistency.
- Strengthen existing copy and owning LiveView/browser test contracts so user-facing language and supporting evidence are checked together.

**Boundaries:** No new billing capabilities, Portal work, diagnosis features, new Admin rooms, rebrand, or redesign. Carry Seed 004's content-hierarchy and operator-clarity guardrails as background only; its deferred M2/M3 ideas are not milestone scope.


</details>

## Shipped Milestone: v1.64 Admin Operator UI Cleanup (**shipped & archived 2026-10-10**)

**Outcome:** Existing Admin journeys now have consistent shared interaction patterns, scoped and truthful billing flows, investigations and catalog/Connect navigation, recurring mounted acceptance, current served-asset identity, a blocking Linux visual comparison, and an isolated Fake-backed feedback preview. No new billing capability or Portal scope was introduced.

**Closeout:** Audit `tech_debt`, with 18/18 requirements, 4/4 phase verifications, 10/10 integration seams, 6/6 flows, 4/4 Nyquist-compliant phases, and zero blockers. Two Phase 240 notices were newly acknowledged; four earlier acknowledgements were carried forward in `STATE.md` Deferred Items.

**Evidence:** The blocking Ubuntu comparison passed in run 38094642350 against source `849f72084a6460ed54ecc06bc261054b15efdde0`. The audit and phase artifacts are preserved under `milestones/v1.64-*`.

## Archived v1.64 Scope and Delivery Contract

**Current status:** Shipped and archived; v1.65 has since opened from this baseline.

**Goal:** Make existing Accrue Admin journeys clearer, more consistent, responsive, and easier to operate, with recurring automated acceptance and bounded agent visual inspection.

**Target features:**
- Shared typography, spacing, hierarchy, controls, theme behavior, and responsive composition, proven through real list/detail/action exemplars.
- Coherent customer, subscription, invoice, payment, and recovery work with preserved billing identity, exact money, authorization, and truthful outcomes.
- Consistent investigation, webhook, catalog, Connect, navigation, and user-facing domain language across the existing Admin routes.
- Deterministic interaction, accessibility, served-asset, and selected visual regression coverage in existing owners, plus a usable feedback preview.

**Upstream decision rule (completed):** One additional focused review covered graphic design, UX, information architecture, content, accessibility, motion, implementation seams, and proof. Alternatives and dispositions are recorded. Stop further upstream scanning unless named new evidence changes requirements, order, or acceptance. Source candidates require current mounted confirmation before fixes.

**Scope boundaries:** Existing `accrue_admin` surfaces and necessary example-host proof/preview seams. No Portal refinement, new core billing or diagnosis capabilities, new rooms, rebrand, dependency migration, or parked paid-AI ratchet revival. SEED-004's delivered M1 is continuity; M2/M3 remain deferred. SEED-003 informs bounded hygiene rather than a separate release campaign.

## Shipped Milestone: v1.63 Admin and Portal UI refinement (**shipped & archived 2026-10-09**)

**Goal (achieved):** Deliver a coherent, readable, responsive, and trustworthy baseline across existing Admin and Portal journeys and the example host's billing entry and return paths, with automated acceptance and bounded inspection of current rendered results.

**Delivered:** Personal, organization, and mixed Portal contexts use fresh host policy; Admin, Portal, and checkout actions revalidate exact scope and target; billing state and outcomes remain capability-explicit; and mounted routes, served assets, documentation, accessibility, and narrow layouts have repeatable evidence. No new billing engine or processor capability was added.

**Verification:** Override closeout. The audit scored 34/34 requirements, 7/7 phases, 5/5 integration seams, and 4/4 E2E flows with zero blockers. All phase verifications passed. Four items were newly acknowledged at closeout; see `STATE.md` Deferred Items and the v1.63 audit archive.

**Guardrails retained:** Host-owned account selection and policy, separate actor/billable/Customer/provider identity, supported provider SDK boundaries, and existing package asset and mount contracts remain in force.

## Shipped Milestone: v1.62 Release Integration & Repository Hygiene (**shipped & archived 2026-09-18**)

**Goal (achieved):** Reconcile the completed v1.61 lineage with `main` into a clean, reviewable, fully verified release candidate, then stop before cleanup becomes churn.

**Target features:**
- Canonical branch, tag, worktree, CI, and planning truth established without rewriting history.
- The diverged `main` and v1.61 histories integrated through a reviewable candidate that includes the four post-archive closure commits.
- Local and GitHub release gates proven, with every ship window resolved or explicitly waived and release automation ready for review.
- Evidence-backed cleanup limited to demonstrated release, maintenance, documentation, or comprehension risk.

**Key context:** This milestone is justified by a concrete operational failure: remote `main` and the v1.61 lineage have diverged substantially, the local `main` ref is stale and independently divergent, four audit-closure commits are not published, and the required live-CI monitor is unavailable. SEED-003 is selected. No product capability is being added.

**Guardrails:** No feature work, force-push, tag movement, destructive cleanup, broad rename/reformat, speculative refactor, required-check weakening, merge to `main`, Release Please merge, or package publication without the workflow's explicit authorization gates. Preserve user-owned untracked files until classified. Stop once the candidate is green and remaining findings are subjective nits.

**Closeout (override_closeout, 2026-09-18):** Phases 229–232 completed across 44 plans; all four verify `passed` with `behavior_unverified: 0` and `gaps: []`. The milestone audit scored 14/14 requirements, 4/4 phases, 5/5 integration seams, and 1/1 E2E flow with **zero blockers**, status `tech_debt`. One open artifact — dormant **SEED-008** (`mailglass ~> 1.0` downstream major cap) — was acknowledged and deferred, recorded in `STATE.md` Deferred Items.

**Carried forward (decided, not lost):**
- The candidate SHA is red on its own merge-blocking cohort. Path forward is already written down: push the phase-close commits, re-run CI at the new head, confirm the gates, merge PR #45, then run Release Please.
- Two instances of the same structural mistake — snapshot records bound to mutable state (a branch *name* instead of a 40-hex object; a 1:1 join asserted against an *append-only* ledger). Worth promoting to a convention rather than rediscovering.
- PR-body drift on PR #45 recurred twice from one root cause: a committed file asserting byte-equality with a remote surface the commit cannot update. Fix structurally (`gh pr edit --body-file` after push, or restate head-relative).
- Nyquist coverage is partial: 229 genuine PARTIAL, 230 MISSING, 231/232 `draft` (never reconciled). Discovery only; nothing auto-run.

## Shipped Milestone: v1.61 CI Evidence & Critical-Path Hardening

**Goal (achieved):** Restore trustworthy required CI evidence, then reduce proven critical-path waste without weakening release, host, browser, or provider proof for Accrue adopters.

**Target features:**
- A diagnosed and repaired required-lane baseline that distinguishes deterministic defects from genuine intermittent infrastructure or lifecycle failures.
- Durable CI timing, cache, provider-state, rerun, and root-cause summaries that make later topology or cache changes evidence-led.
- One measured critical-path improvement and explicit host/browser setup ownership, with the existing proof semantics and stable required-check identity retained.

**Key context:** Live Actions history shows green PR/push runs are bottlenecked by staged release → host integration → Playwright work rather than runner queueing. Recent four-cell release failures are one root cause amplified by the matrix; the Admin browser timeout must be trace-first investigated, not masked by retries. SEED-003 hygiene applies. This is stable-core maintenance/release-readiness work, not a new product feature, StoreKit effort, Crosswake change, or parked-admin-ratchet revival.

**Guardrails:** No test deletion, matrix collapse, branch-protection edit, cache rewrite, or required-gate demotion without recorded baseline evidence and a negative-control proof. Provider lanes remain visibly classified as proved, skipped, or advisory. Physical iPhone/StoreKit and Crosswake runtime work remain host/external-owner scope.

**v1.60 override closeout (2026-08-08):** Phases 223–224 validated the reusable iOS offline client and the Crosswake host-command bridge seam. HOST-01..03 and READY-01..02 remain deferred: the host-local StoreKit adapter, StoreKit Test proof, release/readiness truth, and physical-device gate were not delivered and must be explicitly re-scoped before work resumes.

The next milestone starts with fresh requirements via `$gsd-new-milestone`; it may choose to resume the deferred work only with an active adopter need and current external-device authorization.

The milestone promotes the verified Accrue Swift tracer into the reusable, iOS-compatible offline-proof client; Crosswake supplies only a route-scoped host-command extension; the adopter host owns StoreKit and every Accrue binding. Android, generic Crosswake commerce, generic sync/storage, Google Play, and any claim that runtime capability is proven before a redacted physical-iPhone artifact remain out of scope.

**Closeout:** Phases 212, 213, 214, 214.1, and 214.2 completed across 17 plans and 33 tasks. The audit passed 11/11 requirements and 5/5 flows with 10/11 integrations fully wired; the host-owned worker's lack of a production enqueuer and four other warning-level items remain documented technical debt. Phase 214.2 passed 19/19 verification with executable desktop/mobile UAT; its post-execution Nyquist metadata remains `ready` rather than authoritative `validated`.

**Reopen decision (recorded per the post-v1.48 pause rule, before ROADMAP/STATE change):** justification class **maintenance / dependency currency** (a major-version bump of a required core dependency, `lattice_stripe`, cf. v1.46) **plus closing a prior explicitly-deferred capability** (Phase 127's optional Stripe-native entitlements sync, unblocked only now that 2.0.0 ships the entitlements primitives). This is *not* broad new product surface: it stays inside the already-shipped entitlements feature, keeps local plan→feature mapping canonical as the gate, and keeps `scripts/ci/verify_entitlement_sync_isolation.sh` (`gate → seam` must never happen) green. Library pin target is `~> 2.0` (permissive within major 2 for adopters).

**v1.57 — Admin Operator Control Plane (SEED-004, M1)** shipped & archived **2026-07-30** (Phases 209–211, 11/11 requirements, milestone audit passed). The next SEED-004 candidate is **M2** (signature "Why blocked?" diagnosis surfaces + causality graph + the first core `accrue` diagnosis functions), deferred — reopen class *explicit strategy change*, to be recorded here before any ROADMAP/STATE change.

**v1.56 (Admin UI Ratchet) remains PARKED** — phases 205–207 shipped, 208 was 3/5, non-converging because the ratchet kept surfacing information-architecture findings (23 confirmed in round 99); that was exactly the work v1.57 took on and shipped. The ratchet ledger/baseline in `accrue_admin/e2e/ratchet/` are preserved and become the tool that re-freezes the v1.57 redesign after M3.

The Phase 204 hardening roadmap's top slice (**Public Truth And Proof-State Baseline**) remains the highest-ranked *release-readiness* follow-up, deferred — a candidate for a later milestone.

**Current milestone: v1.59 — Account-Scoped Multi-Rail & Offline Entitlements (SEED-006).** A concrete adopter, anonymized as **B2C Alpha**, requires one account to remain entitled across Stripe web billing, Apple in-app purchase, and extended offline study in a Phoenix/Crosswake application. This satisfies the post-v1.48 reopen bar as both a sourced adopter requirement and an explicit strategy expansion with reusable value for Phoenix apps going mobile. The approved direction is a common account entitlement projection fed by rail-specific lifecycle observers, plus signed device-bound offline proof whose freshness state is interpreted by host policy; lifecycle management remains honestly rail-aware. Google Play is SEED-007 and stays backlogged until Android is scheduled or a second adopter requires it. Source: `.planning/research/MULTI-RAIL-OFFLINE-ENTITLEMENTS.md`.

**Phase 215 complete (2026-08-01):** the versioned v1.59 authority bundle, canonical decision-case corpus, source-capability boundary, and checked-in Crosswake prove-or-block tracer are validated (19/19 must-haves; RSCH-01..03 and RAIL-04..05 satisfied). The canonical report remains honestly `feasibility_blocked` until genuine bridge and physical-device evidence exists, and caller-selected report roots cannot manufacture proof.

**Phase 216 complete (2026-08-02):** concurrent Stripe/Apple rail registration, legacy default-processor aliasing, rail/environment-qualified product mapping, and durable account/observation/grant/device persistence are validated (21/21 must-haves; RAIL-01..03 satisfied). PostgreSQL-backed automation now proves identity races, opaque cross-account ownership failures, named raw-write constraints, and whole-transaction rollback with no human UAT. The recurring persistence proofs already run in the existing PostgreSQL-backed `mix test --warnings-as-errors` CI job, so no duplicate workflow was added. Next: Phase 217, canonical projection and compatibility.

**Phase 217 complete (2026-08-02):** rail-qualified observations now converge through one revisioned account projection, preserve cross-rail grants, expose provider-honest management, and keep legacy single-processor hosts compatible (ACCT-01..05 satisfied).

**Phase 218 complete (2026-08-03):** strict Apple Notifications V2 and nested evidence verification, bind-once lineage ownership, bounded raw-body admission, durable quarantine, scheduled status/history reconciliation, lifecycle projection, and Stripe-isolated Apple management are validated (5/5 truths; AAPL-01..05 satisfied). All 16 plan summaries produce 30 deterministic automated UAT checks, `behavior_unverified` is zero, and CI rejects incomplete, forged, pending, or human-dependent acceptance evidence. Next: Phase 219, offline study contract.

**Phase 219 complete (2026-08-03):** registered devices now verify strict public-key ES256 proofs, preserve downloaded-study/local-progress continuity without a 72-hour cutoff, and converge through authenticated atomic reconnect. Durable attempt/wakeup workers, crash and race recovery, verified-only Swift cache replacement, key-retirement enforcement, and privacy-safe telemetry are executable (OFF-01..06 satisfied). Final evidence: clean independent review, 23/23 threats closed, 70 properties and 1,981 Elixir tests green, plus 27 Swift tests. Cross-language rotation/retirement corpus rows remain an explicit automated Phase 220 obligation. Next: Phase 220, first-adopter proof and release gates.

**Phase 220 complete (2026-08-05):** the anonymized Alpha reference-host and public-release contract are backed by 27 credential-free, production-derived scenario actions; a privacy-bounded operator diagnostic; bounded repair drills and runbooks; and coordinated release/adoption gates. The completed UAT confirms the Crosswake/Alpha evidence boundary remains honest: Accrue contract proof does not claim Crosswake bridge/device runtime proof or Alpha's external production integration evidence. PROOF-01..05 are satisfied; Crosswake stays `feasibility_blocked` until its separately owned bridge-compile and physical-device evidence exists.

## Archived v1.60 Context

**Goal:** Make the verified Accrue Apple/offline contract usable by one active iOS first adopter through a Crosswake bridge and host-local StoreKit adapter, without widening either project into a generic mobile billing framework.

**Target features:**
- A pinned, iOS-compatible SwiftPM offline client that preserves canonical proof, high-water, and cache semantics.
- A Crosswake route-scoped host command seam which retains the core bridge's validation boundary.
- A host-owned StoreKit 2 adapter for purchase, updates, entitlement refresh, restore, and offline reconnect evidence.
- Deterministic cross-repository proofs plus an explicit device-gated runtime status.
- Closeout of the retained v1.59 warning, public-review, and advisory Apple-delivery items.

**Guardrails:** Existing hosts remain compatible; lifecycle management stays provider-honest; the adopter identity and PII never enter artifacts; Crosswake must not acquire an Accrue dependency or generic commerce API; the host bridge remains route-, origin-, version-, and manifest-bound; physical-device authorization is an external gate, not something tests or documentation may simulate.

## Most recently shipped milestone: v1.57 — Admin Operator Control Plane (SEED-004, M1) (**shipped & archived 2026-07-30**)

**Goal (ACHIEVED):** Begin the SEED-004 redesign of `accrue_admin` from a CRUD surface into an "operator control plane over billing state," via the **M1 information-architecture / grammar pivot** — one health verdict + one primary action per zone, trim the redundant bands, and reign the two outlier pages (Home + Subscriptions) onto the same shared component vocabulary as the rest of the admin — so the whole admin reads as one cohesive, operator-first system.

**Delivered (Phases 209–211, 10/10 plans, 11/11 requirements):** the Subscriptions list reigned onto the canonical PageHeader/StatStrip/DataTable spine with one StatusBadge verdict, one primary CTA, a 4-stat StatStrip, compact cell idiom, and zero bespoke worklist bands or in-cell action buttons — COMP-01 resolved inline, no new component (209); Home recomposed onto `PageHeader` with a single verdict (StatusBadge + exposure-first StatStrip), one discoverable customer-search control, a primitive-built attention rail + EmptyState, and a launcher grid, with plain-language `AccrueAdmin.Copy`-sourced strings, real-parent breadcrumbs, and the answer-first IA certified across both pages (axe-clean, no density regression) (210); and the grep-gated retirement of 97 dead bespoke `.ax-home-*`/`.ax-launcher*`/`.ax-attention*`/`.ax-subscriptions-*` selectors with detail-page-shared classes preserved, both generated artifacts (`accrue_admin.css`, `copy_strings.json`) rebuilt, storybook recomposed, and the parked ratchet's dangling selector fixed — full unit (514/0) + e2e (200/0) + storybook suites green with zero regressions (211).

**Reopen decision (honored):** justification class **explicit strategy change** — flagship adopter-facing admin surface elevated to a strategic redesign (same class accepted for v1.50–v1.54). Scope stayed **admin-only** (`accrue_admin` LiveView templates + `assets/css`): no core `accrue` change (M2 owns the diagnosis fns like `blocking_reason_for_owner/1`), no new nav rooms (M3), no `accrue_portal` work, no new deps, no Tailwind migration; `ax-*` stayed the styling SSOT; the Cobalt/quiet-confidence brand + prior de-garish/card-grammar polish were kept.

**Closeout proof:** Phases 209–211; planning tag `v1.57`; milestone audit `passed` with 3/3 phase verifications, 11/11 requirements clean, 5/5 integration checks, 5/5 flows, zero blockers. UAT auto-closed with **zero human checkpoints** — the two former visual checkpoints replaced by a new deterministic Playwright `toHaveScreenshot` pixel-diff gate (4 admin surfaces × light/dark, blocking in browser-uat; quick-260729-rjo, PRs #35/#36/#37). See `.planning/MILESTONES.md`, `.planning/milestones/v1.57-ROADMAP.md`, `.planning/milestones/v1.57-REQUIREMENTS.md`, `.planning/milestones/v1.57-MILESTONE-AUDIT.md`, and `.planning/milestones/v1.57-phases/`.

**Key context:** driven by the 23 round-99 ratchet-confirmed IA findings (`research/admin-ratchet-round99-confirmed-findings.json`); the 12 on `dashboard` + `subscriptions` were the M1 acceptance checklist. **M2** (signature "Why blocked?" diagnosis surfaces + causality graph + core `accrue` diagnosis fns) and **M3** (new Usage/checkout/fee-reconciliation rooms + ratchet re-freeze) remain later milestones. North-star: `prompts/accrue_admin_operator_ui_journey_blueprint.md`; synthesis: `.planning/research/ADMIN-UI-REDESIGN-BLUEPRINT-SYNTHESIS.md`; seed: `.planning/seeds/SEED-004-admin-ui-blueprint-redesign.md`. GOTCHA logged: Phase 211 execution was 11 unpushed local-main commits (origin had plans, not the CSS retirement); reconciled + CI-validated via PR #36.

## Parked milestone: v1.56 — Admin UI Ratchet (PARKED 2026-07-19)
Machinery milestone (automated adversarial UI-eval ratchet). Phases 205–207 shipped; 208 parked at 3/5 (208-04/05 maintainer-gated, non-converging on IA findings — the work v1.57 now does). Ledger + baseline in `accrue_admin/e2e/ratchet/` preserved; the harness re-locks the v1.57 redesign later. Archived: `.planning/milestones/v1.56-{ROADMAP,REQUIREMENTS}.md`, `.planning/milestones/v1.56-phases/` (205–208). Resume via restore + `/gsd-execute-phase 208`.

## Prior shipped milestone: v1.55 — OSS Quality Evaluation & Hardening Roadmap (**shipped & archived 2026-07-03**)

**Goal (ACHIEVED):** Evaluate Accrue as a real OSS billing project end to end, identify the weakest quality dimensions with repo evidence, and produce a ranked hardening roadmap without changing product behavior.

**Delivered (Phases 201-204, 4/4 plans, 18/18 requirements):** an evidence-backed software-quality audit across adoption, production, maintenance, support, UI, release, upgrade, architecture, data, security, OSS trust, and Accrue-specific dimensions (201); a static-first CI/CD performance and determinism audit with workflow topology, critical path, measurement needs, flaky/determinism risks, cache risks, provider-state ambiguity, and target recommendations (202); an accepted database schema contract ADR keeping `billing` as the default dedicated Postgres schema while preserving explicit `public` and deferring rename/data-movement work (203); and a ranked top-10 hardening roadmap sliced into future milestones with impact, effort, risk reduction, done criteria, metrics needed, and explicit non-goals (204).

**Reopen decision (honored):** maintenance / release-readiness / support-contract hardening under the stable-core posture, not a broad feature milestone. The trigger was an explicit maintainer request to find the weakest quality dimensions before public-adoption/release confidence work. Scope stayed audit-only: no product behavior changes, public API changes, DB default changes, CI required-check topology changes, release automation changes, or runtime UI changes.

**Closeout proof:** Phases 201-204; planning tag `v1.55`; milestone audit `passed` with 4/4 phase verifications, 18/18 requirements clean by 3-source audit, 8/8 integration checks, 6/6 audit-only flows, zero blockers, and Nyquist-compliant validation metadata. See `.planning/MILESTONES.md`, `.planning/milestones/v1.55-ROADMAP.md`, `.planning/milestones/v1.55-REQUIREMENTS.md`, `.planning/milestones/v1.55-MILESTONE-AUDIT.md`, and `.planning/milestones/v1.55-phases/`.

**Key context:** Phase 204 ranks Public Truth And Proof-State Baseline first, followed by evaluator/release safety, measured CI cleanup, schema-prefix contract hardening, and portal parity readiness. These are follow-up implementation candidates; v1.55 itself only produced the audits, ADR, and roadmap.

## Prior shipped milestone: v1.54 — Admin UI Page-Level Streamlining & Storybook (**shipped & archived 2026-07-01**)

**Goal (ACHIEVED):** Take the already-component-hardened `accrue_admin` operator UI (v1.53) from *interaction-correct building blocks* to *page-level excellence* — every page driven from operator JTBD, the info-dump density reduced, firsthand-observed usability defects fixed, and the surface proven in light/dark/system with a rendered Storybook + page-flow gate.

**Delivered (Phases 193–200, 59/59 plans, 23/23 requirements):** locked SPEC-OVERVIEW/LIST/DETAIL guides plus a page-flow baseline and PhoenixStorybook dev/test-only scaffold (193); Dashboard and Recovery overview exemplar (194); Subscription detail summary-then-drill exemplar with canonical overlay/drawer action hosting (195); Subscriptions list exemplar plus shared `PageHeader` (196); LIST propagation across customers, invoices, payments, coupons, promotion codes, webhooks, events, and connect (197); DETAIL/analytics propagation across customer/invoice/charge/coupon/promotion-code/connect/webhook/event plus Recovery/Campaign (198); cross-cutting overlay/focus/scroll/floating correctness, deterministic fixture stress, and brand-voice microcopy (199); and final Storybook/theming/axe/no-FOUC/reduced-motion/CI guardrail sign-off with a 30,348-cell union baseline and zero regressions (200).

**Reopen decision (honored):** explicit strategy change for the flagship adopter-facing admin surface plus concrete firsthand usability defects. Scope stayed within `accrue_admin`: no new billing primitives, no breaking API/route changes, no Tailwind migration, no `accrue_portal` work, and core `accrue` stayed LiveView-runtime-free. PhoenixStorybook is dev/test-only.

**Closeout proof:** Phases 193–200; planning tag `v1.54`; milestone audit `passed` with 23/23 requirements clean, 8/8 phase verifications, 8/8 E2E flows, zero blockers, and one accepted out-of-scope deferral (TOOL-02 pixel-diff visual regression). See `.planning/MILESTONES.md`, `.planning/milestones/v1.54-ROADMAP.md`, `.planning/milestones/v1.54-REQUIREMENTS.md`, `.planning/milestones/v1.54-MILESTONE-AUDIT.md`, and `.planning/milestones/v1.54-phases/`.

**Key context:** PhoenixStorybook reverses v1.53's TOOL-01 deferral and is now adopted as a dev/test-only design lab. The in-app `/dev/components` kitchen remains a second renderer backing drift tests. TOOL-02 remains deferred; the scored-cell forward-only page-flow gate is the regression mechanism.

## Prior shipped milestone: v1.53 — Admin UI Design-System Hardening (**shipped & archived 2026-06-20**)

**Goal (ACHIEVED):** Take the already-shipped `accrue_admin` operator UI from *considered* (v1.51) to *interaction-correct and component-systematic* — audit the design system fractally (foundations → primitives → component groups → pages → flows), catch and fix the behavioral defects screenshot scoring can't see (modal-behind-scrim, scroll traps, focus loss, overlay z-index, hover-on-empty-state, disabled-looks-enabled), formalize every component in isolation across its full state matrix, and lock it all behind an idempotent only-forward verification loop.

**Delivered (Phases 187–192, 39/39 plans, 33/33 requirements):** a refreshed 12-dimension rubric with a 21,276-cell scored baseline + 800-row AX187 defect ledger (187); one package-local styling SSOT, composed `ax-*` typography bundles, a tokenized z-index/layer scale, motion-token closure, and contrast-correct dark-mode roles (188); a registry-driven `/dev/components` state-matrix gallery (14 families) + 8 new primitives + component-root token fixes (189); group/meta-component cohesion from a canonical group-contract registry with responsive table→card degradation (190); a package-local FocusTrap + regression coverage for the Phase-187 behavioral defects, LiveView disconnected-state handling, an on-brand microcopy pass, and idempotent one-click seed reachability (191); and a final scorecard ≥ baseline across all 21,276 cells with **zero regressions**, merge-blocking CI regression guardrails, and maintainer sign-off ACCEPT — discharging v1.51's open photographic-sign-off tech-debt (192).

**Reopen decision (recorded per the post-v1.48 pause rule):** Justification class **explicit strategy change** (design quality of the flagship adopter-facing surface elevated to a strategic priority — same class accepted for v1.50/v1.51/v1.52) **plus firsthand-observed interaction defects** in the running demo (concrete failure evidence). A hardening pass on the existing admin UI surface — no new billing primitives, no breaking API/route changes, no Tailwind migration; demo/host chrome and `accrue_portal` out of scope (all honored).

**Closeout proof:** Phases 187–192; planning tag `v1.53`; milestone audit `gaps_found` → all documentation/traceability gaps closed inline at milestone close; see `.planning/MILESTONES.md` v1.53 entry, `.planning/milestones/v1.53-ROADMAP.md`, `.planning/milestones/v1.53-REQUIREMENTS.md`, and `.planning/milestones/v1.53-MILESTONE-AUDIT.md`. CI runs the deterministic guardrail boundary; scorecard/sign-off regeneration accepted as locally-reproducible closeout evidence.

**Key context:** Component lab extends the in-app `/dev/components` kitchen (no new dependency; TOOL-01 PhoenixStorybook deferred). Standing constraints honored: custom `ax-*` CSS + tokens stayed SSOT; backward-compatible APIs/routes. Design source `.planning/research/v1.51-admin-ui-depth-design.md`. With v1.53 shipped, the project returns to **stable core / demand-driven** posture.

## Prior shipped milestone: v1.52 Brand System (**shipped & archived 2026-06-14**)

**Goal (ACHIEVED):** Pressure-test the brand book seed (`prompts/accrue-brand-book.md`) through a 14-section critical audit, run a user-judged SVG logo tournament to a locked winner, and ship a committed, self-contained `brandbook/` — standalone HTML brand book, full SVG logo system, design tokens, and voice/microcopy/marketing copy.

**Delivered (Phases 180–186, 29/29 plans, 14/14 requirements):** ratified `BRAND-DNA.md` + binding logo brief from a 14-section audit; an opentype.js Geist-outline SVG harness with 6 pre-gate lints; a user-judged tournament to locked winner **R2-7** (two-tone stepped mark); the full production logo system at `brandbook/logo/` (21 outlined-path, svgo-optimized files); `brandbook/tokens/` with admin `ax-*` parity check (zero admin changes) + specimens; a committed voice system + ready-to-paste copy for every adopter-facing surface; and a self-contained, file://-openable `brandbook/index.html` passing the quality gate within the ≤2 MB budget (~656K git-tracked).

**Closeout proof:** Phases 180–186; planning tag `v1.52`; see `.planning/MILESTONES.md` v1.52 entry, `.planning/milestones/v1.52-ROADMAP.md`, and `.planning/milestones/v1.52-REQUIREMENTS.md`. No formal milestone audit was produced — maintainer accepted the de-facto-complete state (14/14 requirements, all human checkpoints passed) and skipped the audit gate.

**Posture justification:** Brand/DX investment in adopter-facing presentation surfaces (README, Hex.pm, HexDocs, social previews, admin UI identity) — no new billing primitives; same justification class as v1.50/v1.51 and explicitly requested by the maintainer. This paragraph is the recorded reopen decision required by the post-v1.48 pause rule.

**Target features (Phases 180–186, deps 180→181→182→183→186, with 180→{184,185}→186 side-rails):**
- **180** Brand audit & DNA lock — 14-section pressure test with KEEP/TIGHTEN/REWORK/ADD/REMOVE verdicts; locked BRAND-DNA + binding logo design brief (✋ user ratifies)
- **181** SVG pipeline + tournament round 1 — opentype.js Geist-outline harness, pre-gate lints, Playwright QA; 12–16 candidates across 4 directions incl. fully-integrated typemarks; context-matrix gallery (✋ user picks winners)
- **182** Convergent refinement — variation rounds on winners via monotonic `TOURNAMENT.md` ledger until user settles (✋ looping checkpoint); locked winner
- **183** Logo system production — full derived suite in `brandbook/logo/` (primary lockup, typemark, icon-only, monochrome, dark/light, favicon, social card, subtitle variant, clearspace spec); outlined paths only, svgo-optimized
- **184** Design tokens & specimens — `brandbook/tokens/` with documented mapping + automated consistency check against admin `ax-*` tokens (admin `theme.css` stays SSOT, untouched)
- **185** Voice, microcopy & marketing copy — ready-to-paste blocks for GitHub/Hex.pm/HexDocs/README/landing/release notes (✋ batch copy review)
- **186** Standalone HTML brand book at `brandbook/index.html` (self-contained, no build step, no JS frameworks) + quality gate (≤2 MB `brandbook/` budget, ✋ final UAT)

**Hard logo constraints (binding on every candidate):** no rectangular background/container shape behind the mark; logotype optically close to the mark; main lockup carries no subtitle (a separate with-subtitle variant ships); fully-integrated custom typemark options required. **Seed latitude is evidence-gated:** Geist + the existing palette are defaults; changes only with a cited failure (contrast, distinctiveness, 16px rendering) and user ratification at the audit checkpoint.

Authoritative design source: `.planning/research/v1.52-brand-system-design.md` (user-approved 2026-06-11).

## Last shipped milestone

### v1.51 — Admin UI: Depth Pass (**shipped & archived 2026-06-04**)

**Goal:** Take the already-shipped `accrue_admin` UI from *consistent* (v1.50) to *considered* — persona-shaped IA, design-token gap closure, per-screen rubric uplift, restrained motion, seed expressiveness, screenshot-driven visual QA.

**Delivered (Phases 174–179, 33/33 plans, 22/22 requirements):** design-system gap closure (DSY), cordoned-hybrid persona-driven nav + threading (IA), systematic per-screen rubric uplift (SCR), token-based motion (MOT), single-click-through seed state coverage (SEED), and the screenshot/axe visual-QA loop (QA). Audit: `tech_debt` (photographic sign-off run is a standing human/CI gate; code-level compliance 100%) — see `.planning/v1.51-MILESTONE-AUDIT.md`.

Authoritative design source: `.planning/research/v1.51-admin-ui-depth-design.md`.

## Prior shipped milestone

### v1.50 — Admin UI Foundation (**shipped 2026-06-02 via PR #32; archived 2026-06-03**)

**Goal:** Systematically raise the design-system, information-architecture, and usability baseline of the already-shipped `accrue_admin` UI to a coherent, distinctly-branded standard.

**Delivered (Phases 167-173, merged via PR #32):**
- Tightened `ax-*` design tokens (radii, shadows, spacing, info/money color) + token-based motion.
- Distinct brand typography (self-hosted Geist display + body, tabular numerals) + heroicons + favicon.
- uk.gov-style task-launcher home, job-aligned nav regroup, always-on `Cmd-K` search.
- Cross-screen threading, path-aware breadcrumbs, plain-language microcopy.
- Shared `<.detail_section>` components across the 6 large detail screens; skeleton/empty states.
- Seed enrichment (+ host seed dunning-event bug fix); rebuilt component kitchen.
- 10-dimension rubric audit; screenshot coverage (desktop + mobile + dark) + automated axe a11y.

**v1.51 builds directly on this** — it is the second, depth-oriented pass on the same surface.

## Last shipped milestone

### v1.49 — Realistic Demo App & Adoption Evidence (**archived 2026-06-02**)

**Goal:** Turn `examples/accrue_host` into a realistic adoption-evidence demo app with rich seeds, deterministic E2E automation, frictionless Docker DX, and clear evaluator documentation.

**Delivered:**
- PingPal-style seeded host data with deterministic hero accounts, realistic background accounts, subscriptions, events, and time-series history.
- Docker-first local development path with dependency/build volume isolation and Docker-aware Phoenix endpoint binding.
- Native sharded Playwright CI, checked-in Docker boot smoke, and mandatory periodic live-Stripe parity.
- Host README Start Here flow and proof ladder that guide adopters from Docker boot to Fake-backed billing inspection.

**Closeout proof:** Phases 163–166; planning tag `v1.49`; see `.planning/MILESTONES.md` v1.49 entry, `.planning/milestones/v1.49-ROADMAP.md`, `.planning/milestones/v1.49-REQUIREMENTS.md`, `.planning/milestones/v1.49-MILESTONE-AUDIT.md`, and `.planning/milestones/v1.49-phases/`.

## Prior shipped milestone

### v1.47 — ENT-10 Polish + Adopter-Proof Completeness (**archived 2026-05-31**)

**Goal:** Close the ENT-10 advisory-cache follow-up set and prove entitlements gating, metered usage, and Oban cron wiring in the checked-in example host.

**Delivered:**
- Advisory entitlement cache writes now use a DB-level monotonic upsert guard with stale handling, accurate processor attribution, and livemode carry-forward.
- Stripe entitlement-summary fixtures can model absent `livemode` directly, and default metrics expose malformed/orphan entitlement-summary webhook signals.
- Fail-closed LiveView entitlement gating for unloaded organization billables is proven through the example host route.
- Example host metered usage proof subscribes to the metered plan, clicks the visible LiveView action, and asserts the durable meter event value.
- Base host Oban config wiring is validated directly for required cron workers and queues, with append-merge guidance anchored at the host crontab callsite.

**Closeout proof:** Phases 154–158; planning tag `v1.47`; see `.planning/MILESTONES.md` v1.47 entry, `.planning/milestones/v1.47-ROADMAP.md`, `.planning/milestones/v1.47-REQUIREMENTS.md`, and `.planning/milestones/v1.47-MILESTONE-AUDIT.md`.

## Prior shipped milestone

### v1.46 — Maintenance & Closure (**archived 2026-05-30**)

**Goal:** Routine maintenance, dependency updates, ENT-10 scoping fix, @since annotation cleanup, and shipping the linked 1.3.0 Hex publish across all three packages.

**Delivered:**
- ENT-10 webhook scoping fix: `customer` lookups now strictly scope by `processor_id + processor` to prevent cross-processor ID collisions.
- Dependency updates across accrue / accrue_admin / accrue_portal.
- All 8 malformed `@since` annotations fixed to canonical `@doc since: "1.3.0"` (dunning.ex ×7, funnel_chart.ex ×1).
- Three Zeros gate: all 13 `verify_*.sh` scripts + mix test/dialyzer/credo/coveralls green across all packages.
- `accrue_portal` credo baseline established (`.credo.exs` mirroring accrue_admin).
- `accrue / accrue_admin / accrue_portal` **1.3.0** published to Hex.pm via Release Please; git tags pushed.

**Closeout proof:** Phases 151–153; planning tag `v1.46`; see `.planning/MILESTONES.md` v1.46 entry.

## Prior shipped milestone

### v1.45 — Multi-channel Dunning (In-App Banners) (**archived 2026-05-29**)

**Goal:** Ship `Accrue.Dunning.requires_attention?/1` API and headless `<AccrueAdmin.Components.DunningBanner />` component for Phoenix LiveView host apps. Document integration in guides/dunning.md and prove adoption in examples/accrue_host.

**Delivered:**
- `Accrue.Dunning.requires_attention?/1` — billing-state-aware API for banner visibility.
- `AccrueAdmin.Components.DunningBanner` — headless LiveView component (core-only DIY path documented).
- In-app dunning banner documented in `guides/dunning.md` with explicit package dependency boundary.
- Adopter proof in `examples/accrue_host` (resolver uses `billing_state_for_scope/1`).

**Closeout proof:** Phases 149–150; planning tag `v1.45`; see `.planning/MILESTONES.md` v1.45 entry.

## Prior shipped milestone (v1.44)

### v1.44 — Recovered-Revenue Dashboard Completion (**archived 2026-05-28**)

**Goal:** Delivered the Recovered-Revenue dashboard in AccrueAdmin, visualizing the funnel query and at-risk table. Built on the Phase 143 MRR snapshotting foundation. Included cross-currency widening, recovery-rate API, time-window URL plumbing, and drill-down route.

**Delivered:**
- Funnel query + viz + campaign-anchor retrofit + money formatter polish.
- Time-window URL plumbing + window selector.
- At-risk query + at-risk table + last-failure enrichment.
- Per-subscription drill-down route + CampaignLive.
- Cross-currency widening + recovery-rate API + public docs + adopter-proof.

**Closeout proof:** Phases 144–148; planning git tag `v1.44`; see `.planning/MILESTONES.md` v1.44 entry.

## Prior shipped milestone

### v1.43 — Linked Release 1.2.0 Truth (**archived 2026-05-27**)

**Goal:** Close the linked release-truth gap by locking the three-package contract, shipping the public `1.2.0` trio with canonical proof, and finishing the post-publish planning-mirror plus inventory closeout.

**Delivered:**
- Ad-hoc invoice line items on Draft invoices.
- Example host adopter proofs (metered usage, checkout, recovery).
- Entitlement cache robustness fixes.

**Closeout proof:** `.planning/v1.42-v1.42-MILESTONE-AUDIT.md`.

## Prior shipped milestone

### v1.41 — Admin global search (native Postgres) (**archived 2026-05-26**)

**Goal:** Ecto-native global search for Customers, Invoices, and Subscriptions in the admin UI using Postgres native text search (`pg_trgm`), approaching the Stripe Dashboard UX without adding a separate sidecar dependency.

**Delivered:**
- Postgres native global search using `pg_trgm` indices and similarity queries.
- CMD+K global search component in `accrue_admin`.
- Verified across Customers, Invoices, and Subscriptions.

**Closeout proof:** `.planning/v1.41-v1.41-MILESTONE-AUDIT.md`.

## Prior shipped milestone

### v1.40 — Dunning depth / notification journeys (**archived 2026-05-25**)

**Goal:** Promote failed-payment recovery from today's single un-deduped email + grace/terminal sweeper into a first-party, configurable **multi-step dunning journey** (reminder → wait → escalate → final notice) with a customer recovery surface, admin visibility, and provider-honest + Fake-proven behavior — with Chimeway as an **optional** engine, not a hard dep. Also closes the v1.39 adopter-proof gap by demonstrating entitlements gating in `examples/accrue_host`.

**Delivered:**
- Built-in Oban `Accrue.Dunning.Campaign` — config-driven cadence + per-step Mailglass templates (default journey).
- `Accrue.Dunning.Engine` behaviour + off-by-default `Accrue.Integrations.Chimeway` adapter (SEED-002 #1).
- `:invoice_payment_failed` email idempotency (must-fix double-send) + cancel-on-recovery.
- Customer recovery surface (portal "update card" banner) + admin dunning-state visibility.
- Dunning ledger events + telemetry (incl. a recovered-revenue counter).
- Fake-lane deterministic clock-advance proof + default campaign wired into `examples/accrue_host`.
- Entitlements adopter-proof: an entitlement-gated route/page demonstrated in `examples/accrue_host`.

**Closeout proof:** `.planning/v1.40-v1.40-MILESTONE-AUDIT.md`.

## Prior shipped milestone

### v1.39 — Entitlements / Plan-Gating (**archived 2026-05-24**)

**Previously:** `v1.39 — Entitlements / Plan-Gating` **shipped & archived 2026-05-24** (Phases 123–127, ENT-01..12, planning tag `v1.39`). The canonical six-step SaaS loop (*bill → change/cancel → recover failed
payments → self-serve → **gate access** → operate with an audit trail*) is now
**complete** — entitlements was the last open step. The current public linked
release line is `accrue` / `accrue_admin` / `accrue_portal` `1.1.1`
(published 2026-05-08; tags have since moved to `1.1.2`).

**v1.39 delivered:** first-party, local-first, **fail-closed** plan/feature
gating with **no new tables and no Stripe dependency** on the core gate path
(`Accrue.has_active_plan?` / `entitled?` / `features_for` / `entitlement_quantity`),
a Plug guard + cond-compiled LiveView `on_mount` guard (core stays
runtime-LiveView-free), a provider-honest Resolver + capability matrix, a
lifecycle→entitlement truth-table SSOT, a read-only admin entitlements tab, the
`guides/entitlements.md` spine + JTBD ⛔→✅ flip, and an **isolated, off-by-default**
Stripe-native advisory-sync overlay. Milestone audit: `tech_debt` (DoD achieved,
zero blockers; non-critical follow-ups + partial Nyquist 123–125 deferred).

**Carried posture (unchanged):**

- The active strategy remains **PROC-08**: a bounded dual-provider **gateway subscription core** centered on **Stripe-first** defaults plus one Stripe-like gateway, with **`Accrue.Billing.subscribe/3`** as the primary public-facade entry and **Fake** as the deterministic merge-blocking proof lane. Entitlements shipped **provider-honest**: local plan→feature mapping canonical across all providers, with the optional off-by-default Stripe-native advisory overlay.
- Entitlement guards are **adapter-thin** over host identity (Sigra/Lockspire optional, never required). Accrue never owns the auth user schema.
- Braintree marketplace parity via Hyperwallet remains out of scope unless a future strategy change explicitly reopens it.
- **FIN-03** (app-owned finance exports) and dunning notification journeys remain out of scope (dunning is the leading next-milestone candidate).

## Last shipped milestone

### v1.37 — Subscription Change Management (**archived 2026-05-07**)

**Goal:** Make Accrue feel complete for the most common post-checkout SaaS billing work by promoting active subscription-change management into an explicit first-party contract across the public billing facade, admin/operator surfaces, and customer self-serve portal.

**Delivered:**

- [x] **SCM-01..SCM-02** (Phase 117) — `Accrue.Billing.swap_plan/3` and `preview_upcoming_invoice/2` are now explicit first-party APIs with provider-honest support labels, canonical docs, and merge-blocking drift gates.
- [x] **SCM-03..SCM-05** (Phase 118) — Stripe/Fake quantity and subscription-item changes are official, admin surfaces expose supported preview/change actions, and portal/host flows now support bounded plan-change preview and commit semantics.
- [x] **SCM-06** (Phase 119) — Braintree plan swaps are finalized around the `:plan_resolver` contract, with public docs, host mirrors, and verifier scripts all pinned to the same swap-only boundary.

**Closeout proof:** [milestones/v1.37-ROADMAP.md](milestones/v1.37-ROADMAP.md), [milestones/v1.37-REQUIREMENTS.md](milestones/v1.37-REQUIREMENTS.md), [117-VERIFICATION.md](milestones/v1.37-phases/117-contract-promotion-preview-truth/117-VERIFICATION.md), [118-VERIFICATION.md](milestones/v1.37-phases/118-admin-portal-change-flows/118-VERIFICATION.md), and [119-03-SUMMARY.md](milestones/v1.37-phases/119-braintree-bounded-plan-swap-closeout/119-03-SUMMARY.md). Milestone closeout accepted one known process gap: no dedicated `v1.37` milestone audit artifact was produced before archival.

## Prior shipped milestone

### v1.36 — Dual-Provider Core Completion (**archived 2026-05-07**)

**Goal:** Close the remaining staged rows in the official Stripe + Braintree gateway-subscription-core contract so the shipped support surface is fully consistent, merge-blocking, and no longer half-staged.

**Delivered:**

- [x] **PROC-21** (Phase 112) — `Accrue.Billing.update_customer/2` is now an explicit bounded first-party contract across Fake, Stripe, and Braintree, with matching host/helper proof.
- [x] **PROC-22..PROC-23** (Phase 113, verification backfilled by Phase 115) — immediate cancellation is first-party across the shipped slice, while Braintree scheduled-end semantics stay explicit, typed, and provider-honest across runtime labels, docs, and UI copy.
- [x] **PROC-24** (Phase 114, verification backfilled by Phase 116) — the processor support matrix, package docs, example-host proof docs, and support-contract verifier bundle now repeat one finalized contract and re-fail drift before merge.

**Closeout proof:** [v1.36-v1.36-MILESTONE-AUDIT.md](v1.36-v1.36-MILESTONE-AUDIT.md), [milestones/v1.36-ROADMAP.md](milestones/v1.36-ROADMAP.md), [milestones/v1.36-REQUIREMENTS.md](milestones/v1.36-REQUIREMENTS.md), [113-VERIFICATION.md](milestones/v1.36-phases/113-cancellation-semantics-closure/113-VERIFICATION.md), and [114-VERIFICATION.md](milestones/v1.36-phases/114-contract-drift-gate-closeout/114-VERIFICATION.md).

## Prior shipped milestone

### v1.35 — Dual-Provider Supportability Closure (**archived 2026-05-07**)

**Goal:** Make the shipped Stripe + Braintree surface easier to adopt, easier to operate, and harder to misunderstand by closing contract drift across docs, lifecycle semantics, portal behavior, and webhook/operator truth.

**Delivered:**

- [x] **SUP-01..SUP-02** (Phase 109) — provider-honest support contract across the support matrix, package docs, planning mirrors, First Hour, `accrue_portal`, and example-host proof docs; mounted Braintree onboarding contract and matching drift gates.
- [x] **LIF-01..LIF-02** (Phase 110) — one lifecycle semantics SSOT plus least-surprise portal/admin/example-host wording for cancel renewal, access timing, pause, past-due, ended, and provider-aware lifecycle copy.
- [x] **OPS-01..OPS-02** (Phase 111) — processor-aware webhook, telemetry, and operator runbooks; deterministic replay/DLQ/local portal-completion proof; bounded host verifier and milestone audit rerun green.

**Closeout proof:** [v1.35-v1.35-MILESTONE-AUDIT.md](v1.35-v1.35-MILESTONE-AUDIT.md), [milestones/v1.35-ROADMAP.md](milestones/v1.35-ROADMAP.md), [milestones/v1.35-REQUIREMENTS.md](milestones/v1.35-REQUIREMENTS.md), and [milestones/v1.35-phases/](milestones/v1.35-phases/).

## Prior shipped milestone

### v1.34 — Rendro Native Invoice PDF Default (**archived 2026-05-06**)

**Goal:** Make Rendro the default invoice PDF path in Accrue so the primary install story no longer requires Chrome, while preserving invoice-facing APIs, lazy render semantics, an explicit ChromicPDF compatibility path, and a published Rendro Hex release handoff.

**Delivered:**

- [x] **PDF-01..PDF-05** (Phase 106) — invoice-specific renderer seam, stable `render/store/fetch_invoice_pdf` facade semantics, Rendro default-path proof, and billing/mailer/admin parity.
- [x] **PDF-06..PDF-07** (Phase 107) — typed explicit-Chromic compatibility errors, migration-aware boot warnings, invoice-path telemetry, Hex-backed Rendro dependency resolution, and a clean-checkout release proof script.
- [x] **PDF-08..PDF-09** (Phase 108) — Rendro-first install and migration docs, advanced guide cleanup, package-doc verification, clean HexDocs build, and final billing/mailer/admin closeout proof.

**Closeout proof:** [v1.34-v1.34-MILESTONE-AUDIT.md](v1.34-v1.34-MILESTONE-AUDIT.md), [milestones/v1.34-ROADMAP.md](milestones/v1.34-ROADMAP.md), [milestones/v1.34-REQUIREMENTS.md](milestones/v1.34-REQUIREMENTS.md), and [milestones/v1.34-phases/](milestones/v1.34-phases/).

## Prior shipped milestone

### v1.33 — Braintree Full Maturity (**archived 2026-05-06**)

**Goal:** Close the remaining Braintree maturity gaps by shipping first-party hosted checkout and self-serve portal surfaces, local promotion-code discount mapping, local metered billing with renewal settlement, and a durable written no-go boundary for Hyperwallet marketplace parity.

**Delivered:**

- [x] **BT-01..BT-03** (Phase 101) — mounted `Accrue.Portal` shell, Braintree Hosted Fields checkout, customer dashboard/payment-method/invoice self-serve surfaces, telemetry, and public boundary docs.
- [x] **BT-04..BT-05** (Phase 102) — local discount-mapping table, `subscribe/3` revalidation and drift failure semantics, plus checkout preview/revalidation UX.
- [x] **BT-06..BT-07** (Phase 103) — local metering ledger, renewal invoice authoring, off-session settlement charges, stale-window repair, telemetry catalog, and Braintree metering/operator docs.
- [x] **BT-08..BT-09** (Phase 104) — Hyperwallet spike, explicit no-go verdict, strategy/support-matrix/verifier mirrors, and a narrow reopen rule.

**Closeout proof:** [v1.33-v1.33-MILESTONE-AUDIT.md](v1.33-v1.33-MILESTONE-AUDIT.md), [milestones/v1.33-ROADMAP.md](milestones/v1.33-ROADMAP.md), [milestones/v1.33-REQUIREMENTS.md](milestones/v1.33-REQUIREMENTS.md), and [milestones/v1.33-phases/](milestones/v1.33-phases/).

### v1.30 — `1.0.0` Declaration (Spine A) (**archived 2026-04-28**)

**Goal:** Cut `accrue` / `accrue_admin` `1.0.0` on a single linked Hex publish, with the final post-publish contract sweep verifying everything is consistent at `1.0.0`, the planning mirror aligned, the stability posture flipped to "1.0.0 stable, post-1.0 cadence," and a dated post-publish friction-inventory maintainer pass to certify the post-1.0 surface. **`PROC-08` (second processor) and `FIN-03` (app-owned finance exports) remain explicitly out of scope at 1.0.0** — calling stable does not lift those non-goals.

**Target features:**

- **REL-05..08** — Linked `1.0.0` Hex publish (single coordinated cut for `accrue` and `accrue_admin`), `CHANGELOG` "1.0.0 — Stable" entry per package, `RELEASING.md` post-1.0 cadence section (semver discipline + deprecation policy), planning git tag `v1.30`.
- **PPX-09..12** — Final post-publish contract sweep at `1.0.0`: `verify_package_docs` + `verify_adoption_proof_matrix` + the six-script `docs-contracts-shift-left` bundle re-run clean at `1.0.0`; First Hour + host README + adoption matrix needles refreshed across the surface for the `0.3.1 → 1.0.0` jump.
- **HYG-02** — `.planning/` mirror pass (`PROJECT.md`, `MILESTONES.md`, `STATE.md`) aligned to the published `1.0.0` pair after the linked publish lands.
- **DOC-03..04** — `accrue/README.md` Stability + root README maintenance posture flipped from "pre-1.0 closure" to "1.0.0 stable, post-1.0 cadence"; PROJECT.md non-goals section retained (PROC-08 / FIN-03 reaffirmed as explicitly out of scope at `1.0.0`, with written boundaries — not lifted).
- **INV-07** — Post-1.0 dated maintainer pass `(b)` in `v1.17-FRICTION-INVENTORY.md` certifying the inventory remains accurate at `1.0.0`.

**Key context:**

- Forcing function for the `1.0.0` declaration (Spine A) has been deferred since v1.28; v1.27/28/29 each closed cleanly with no half-finished migrations overhanging the surface, so calling `1.0.0` now does not stack risk.
- Same spine pattern as v1.11 (REL-01..04 / DOC-01..02 / HYG-01) and v1.23/v1.28 (PPX-01..08), but bumped to `1.0.0` rather than another `0.3.x` patch.
- "Ship complete, not MVP" — calling `1.0.0` is the obligation embedded in the project's Core Value (zero breaking-change pain through v1.x), not a stretch.
- **No new feature surface** in this milestone — explicitly out of scope (no second processor, no app-owned finance exports, no new billing primitives).

**Phase numbering:** continues from v1.29 → starts at **Phase 91** (default; no `--reset-phase-numbers`).

**Closeout proof:** `.planning/milestones/v1.30-phases/093-hyg-mirror-inv-tag/093-VERIFICATION.md`, `.planning/research/v1.17-FRICTION-INVENTORY.md` (`### v1.30 INV-07 maintainer pass (2026-04-28)`), and planning git tag `v1.30`.

**Archives:** [`milestones/v1.30-ROADMAP.md`](milestones/v1.30-ROADMAP.md), [`milestones/v1.30-REQUIREMENTS.md`](milestones/v1.30-REQUIREMENTS.md). **Phase trees:** [`milestones/v1.30-phases/`](milestones/v1.30-phases/).

### v1.29 — Mailglass Integration (**archived 2026-04-26**)

**Goal (shipped):** Replaced `mjml_eex` and `phoenix_swoosh` with the [Mailglass](https://github.com/szTheory/mailglass) framework as a path dependency. Mailglass provides HEEx-native components (no Node MJML compile), an append-only event ledger, native database-level idempotency via `idempotency_key`, and a LiveView dev-preview dashboard mounted at `/dev/mail` in `accrue_admin`. **No** **PROC-08** / **FIN-03**.

**Shipped:**

- [x] **MG-01..MG-03** (Phase 88 — Foundation): path-dep `mailglass` in `accrue` and `mailglass_admin` (dev+test) in `accrue_admin`; `/dev/mail` LiveView mounted via sibling scope; install + email guides updated for the three Mailglass migrations. Validated 2026-04-25 — `088-VERIFICATION.md` (5/5).
- [x] **MG-04..MG-06** (Phase 89 — Proof of Concept): `Accrue.Workers.Mailer` dispatches via `Mailglass.deliver/1` with explicit `idempotency_key` (Oban `unique: [period: 60]` removed); `Accrue.Emails.Receipt` + `Accrue.Emails.PaymentFailed` ported to `Mailglass.Mailable` with PDF attachment intact. Validated 2026-04-26 — `089-01-SUMMARY.md`, `089-02-SUMMARY.md`.
- [x] **MG-07** (Phase 90 — Cleanup): all 13 transactional templates Mailglass-backed; `mjml_eex` + `phoenix_swoosh` removed from `accrue/mix.exs`; 26 legacy `.mjml.eex`/`.text.eex` deleted; `mix accrue.mail.preview` + `Accrue.Emails.HtmlBridge` + `Accrue.Workers.Mailer.template_for/1` retired; `mailglass_cleanup_test` guards regressions. Validated 2026-04-26 — `090-VERIFICATION.md` (6/6) + `090-UAT.md` (7/7 automated).

**Archives:** [`milestones/v1.29-ROADMAP.md`](milestones/v1.29-ROADMAP.md), [`milestones/v1.29-REQUIREMENTS.md`](milestones/v1.29-REQUIREMENTS.md). **Phase trees:** [`milestones/v1.29-phases/`](milestones/v1.29-phases/). **Git tag:** `v1.29`. **Next forcing function:** linked Hex publish for Mailglass itself (gating Mailglass on Hex via `~> x.y` instead of path dep) — outside this milestone's scope.

### v1.28 — Next linked publish continuity (**archived 2026-04-25 — planning complete 2026-04-24**)

**Goal (planning closed):** Post-publish contract work (**PPX-05..08**, same semantics family as **v1.23** **PPX-01..04**) and the dated friction-inventory maintainer pass (**INV-06**). Strategic spine **B** (maintenance / wrap-up plan). **No** **PROC-08** / **FIN-03**.

**Shipped artifacts:**

- [x] **PPX-05..08** — Package docs, adoption matrix + script, `docs-contracts-shift-left`, `.planning/` Hex mirrors aligned to the new `@version` / registry reality. Validated 2026-04-24 — `.planning/milestones/v1.28-phases/086-post-publish-contract-alignment/086-VERIFICATION.md` (re-verification at **0.3.1**).
- [x] **INV-06** — Post-publish `v1.17-FRICTION-INVENTORY.md` maintainer pass (b) with `087-VERIFICATION.md` verifier evidence. Validated 2026-04-24 — `.planning/milestones/v1.28-phases/087-friction-inventory-post-publish/087-VERIFICATION.md`.

**Archived requirements:** `.planning/milestones/v1.28-REQUIREMENTS.md`. **Phases:** **86–87** in `.planning/milestones/v1.28-ROADMAP.md`. **Next forcing function:** linked Hex publish per `RELEASING.md` (outside this in-repo planning milestone).

### v1.27 — Pre-1.0 closure narrative (**archived 2026-04-24**)

**Goal (shipped):** Make the **“parked / intake-gated”** maintainer posture and **pre-1.0 vs 1.0.0** intent legible on integrator front doors and release docs—without new billing primitives. Close with a dated **friction inventory** maintainer pass after the doc touch (**INV-05**). **No** **PROC-08** / **FIN-03**.

**Shipped:**

- [x] **CLS-01** — Root + **`accrue`** README surfaces link **maturity-and-maintenance** + **production-readiness** and state **intake-gated** work (no speculative roadmap implied).
- [x] **CLS-02** — **`RELEASING.md`** documents **pre-1.0 closure** maintainer intent; **`upgrade.md`** adds **wrap-up semantics** pointer to maturity doc.
- [x] **CLS-03** — **`accrue/README.md` Stability** clarifies **`0.x`** ≠ open-ended feature expansion; **PROC-08** / **FIN-03** remain **`PROJECT.md`** non-goals (cross-linked from root **Maintenance posture**).
- [x] **INV-05** — Post-CLS doc touch: maintainer pass **(b)** on **`v1.17-FRICTION-INVENTORY.md`** with **`085-VERIFICATION.md`** verifier transcripts (same bundle family as **INV-03** / **INV-04**).

**Evidence:** **`.planning/milestones/v1.27-ROADMAP.md`**, **`v1.27-REQUIREMENTS.md`**, **`milestones/v1.27-phases/84-pre-1-0-closure-narrative/084-VERIFICATION.md`**, **`milestones/v1.27-phases/85-friction-inventory-post-closure/085-VERIFICATION.md`**; inventory **`### v1.27 INV-05 maintainer pass (2026-04-24)`**; planning git tag **`v1.27`**.

### v1.26 — First-hour billing facade spine (**archived 2026-04-24**)

**Goal (shipped):** Put **`Accrue.Billing.create_billing_portal_session/2`** on the same **First Hour + host README + adoption proof matrix + verifier** plane as **`create_checkout_session`**, then run a **dated friction-inventory maintainer pass** after that doc touch. **No** **PROC-08** / **FIN-03**.

**Shipped:**

- [x] **INT-13** — Guide capsule, host README parity (**D-02** / **INT-11**), matrix row + **`verify_adoption_proof_matrix`** (and coupled doc verifiers in the **same PR** when required). **Validated in Phase 82** (`milestones/v1.26-phases/082-first-hour-portal-spine/082-VERIFICATION.md`).
- [x] **INV-04** — Path **(b)** dated maintainer certification + **`083-VERIFICATION.md`** (`milestones/v1.26-phases/083-friction-inventory-post-touch/083-VERIFICATION.md`).

**Evidence:** **`.planning/milestones/v1.26-ROADMAP.md`**, **`v1.26-REQUIREMENTS.md`**, execution trees **`milestones/v1.26-phases/`**; planning git tag **`v1.26`**.

### v1.25 — Evidence-bound triad (friction + integrator + billing depth) (**archived 2026-04-24**)

**Goal (shipped):** **INV-03** maintainer pass; **`Accrue.Billing.create_checkout_session/2`** (**BIL-06**) with **Fake** + **`:telemetry` / span**; **BIL-07** / **INT-12** telemetry + integrator needles — **no** **PROC-08** / **FIN-03**.

**Evidence:** **`.planning/milestones/v1.25-ROADMAP.md`**, **`v1.25-REQUIREMENTS.md`**, execution trees **`milestones/v1.25-phases/`**; planning git tag **`v1.25`**.

### v1.24 — Billing portal facade + customer PM operator surfaces (**archived 2026-04-24**)

**Goal:** Ship bounded **billing depth** (customer **Billing Portal** session creation on **`Accrue.Billing`** with **Fake**-provable tests and **telemetry** aligned to **`guides/telemetry.md`** / runbooks) plus **admin/operator** quality on the **customer `payment_methods`** tab (**`AccrueAdmin.Copy`**, **`ax-*`**, **VERIFY-01** where routes change materially). **No** **PROC-08** / **FIN-03**; no integrator-milestone or Hex-release theme.

**Shipped (planning):**

- **`Accrue.Billing.create_billing_portal_session/2`** (+ **`!`**) delegating to **`Accrue.BillingPortal.Session`**, with **`:telemetry`** / span parity and catalog/runbook updates (**BIL-04**, **BIL-05**) — **`78-VERIFICATION.md`** under **`milestones/v1.24-phases/78-billing-portal-on-accrue-billing-telemetry-truth/`**.
- **Customer LiveView** payment-methods tab: Copy SSOT burn-down, token discipline, theme exceptions (**ADM-13**, **ADM-14**) — **`76-VERIFICATION.md`**.
- **VERIFY-01** + **axe** on materially touched customer paths; **`export_copy_strings`** / **`copy_strings.json`** hygiene (**ADM-15**, **ADM-16**) — **`77-VERIFICATION.md`**.

**Last closed:** **v1.27** (Phases **84–85**); prior **v1.26** (Phases **82–83**); prior **v1.25** (Phases **79–81**); prior **v1.24** (Phases **76–78**); prior **v1.23** (**2026-04-24**).

### v1.23 — Post-publish contract alignment (Branch A — **archived 2026-04-24**)

**Goal:** After each **linked Hex publish** for **`accrue` / `accrue_admin`**, keep merge-blocking **package docs**, **adoption proof matrix**, and **docs-contracts-shift-left** (including **production-readiness discoverability**) honest, and align **`.planning/`** public-Hex callouts — so integrators on **`main`** and on **Hex** see one coherent pin and doc story.

**Shipped:** **PPX-01..PPX-04**; evidence **`milestones/v1.23-phases/75-post-publish-contract-alignment/75-VERIFICATION.md`**; **`v1.17-P1-002`** **closed** in the friction inventory. Archives: **`.planning/milestones/v1.23-ROADMAP.md`**, **`v1.23-REQUIREMENTS.md`**. Planning git tag **`v1.23`**.

**v1.22 — Production path discoverability** is **archived** (**2026-04-24**). Phase **74**; **PRS-01..PRS-03** validated. Phase tree: **`.planning/milestones/v1.22-phases/74-production-path-discoverability/`**. Archives: **`.planning/milestones/v1.22-ROADMAP.md`**, **`v1.22-REQUIREMENTS.md`**. Planning git tag **`v1.22`**.

**v1.21 — Maturity posture and diminishing returns** is **archived** (**2026-04-23**). Phases **72–73**; **MAT-01..MAT-02**, **INT-11** validated. Phase trees: **`.planning/milestones/v1.21-phases/`**. Archives: **`.planning/milestones/v1.21-ROADMAP.md`**, **`v1.21-REQUIREMENTS.md`**. Planning git tag **`v1.21`**.

**v1.20 — Professional adoption confidence** is **archived** (**2026-04-24**). Phases **70–71**; **INV-01..INV-02**, **PRD-01..PRD-02** validated. Phase trees: **`.planning/milestones/v1.20-phases/`**. Archives: **`.planning/milestones/v1.20-ROADMAP.md`**, **`v1.20-REQUIREMENTS.md`**. Planning git tag **`v1.20`**.

**v1.19 — Release continuity + proof resilience** is **archived** (**2026-04-24**). Phases **67–69**; **PRF-01..PRF-02**, **REL-01..REL-03**, **DOC-01..DOC-02**, **HYG-01** validated. Phase trees: **`.planning/milestones/v1.19-phases/67-proof-contracts/`**, **`68-release-train/`**, **`69-doc-planning-mirrors/`**. Archives: **`.planning/milestones/v1.19-ROADMAP.md`**, **`v1.19-REQUIREMENTS.md`**. Planning git tag **`v1.19`**.

### Library maintenance posture (v1.21)

- **Maintenance mode** — merge-blocking **VERIFY-01**, **`verify_package_docs`**, and **host-integration** stay honest on **`main`**; default work is **intake-gated** (security, correctness, Hex publish, sourced integrator stall) rather than speculative multi-file doc sweeps. See stop rules **S1** / **S5** in [North star](research/v1.17-north-star.md).
- **New friction** — add rows only in [Friction inventory](research/v1.17-FRICTION-INVENTORY.md) using the table **priority bar** and **`sources`**; do not hide scope in **ROADMAP** prose alone.
- **Revisit triggers** — maintainer pass on the inventory after **linked Hex publish** for **`accrue` / `accrue_admin`**, or intentional **adoption-proof-matrix** / **`verify_adoption_proof_matrix.sh`** taxonomy edits (same-PR co-update discipline from **v1.19** **PRF**).
- **Spine for humans** — ship checklist **[`accrue/guides/production-readiness.md`](../accrue/guides/production-readiness.md)**; maintainer-facing summary **[`accrue/guides/maturity-and-maintenance.md`](../accrue/guides/maturity-and-maintenance.md)**.

**Triage doctrine (read-only context, v1.17–v1.18):** [North star + stop rules](research/v1.17-north-star.md) · [Friction inventory](research/v1.17-FRICTION-INVENTORY.md)

**v1.18 — Onboarding confidence** is **archived** (**2026-04-23**). Phase **66**; **UAT-01..UAT-05**, **PROOF-01** validated. Phase tree: **`.planning/milestones/v1.18-phases/66-onboarding-confidence/`**. Archives: **`.planning/milestones/v1.18-ROADMAP.md`**, **`v1.18-REQUIREMENTS.md`**. Planning git tag **`v1.18`**.

**v1.17 — Friction-led developer readiness** is **archived** (**2026-04-23**). Phases **62–65**; **FRG-01..FRG-03**, **INT-10**, **BIL-03**, **ADM-12** validated. Archives: **`.planning/milestones/v1.17-ROADMAP.md`**, **`v1.17-REQUIREMENTS.md`**; planning git tag **`v1.17`**. Phase working trees: **`.planning/milestones/v1.17-phases/`**.

**v1.16 — Integrator + proof continuity** is **archived** (2026-04-23). Phases **59–61**; **INT-06..INT-09** validated. Archives: `.planning/milestones/v1.16-ROADMAP.md`, `v1.16-REQUIREMENTS.md`. Planning git tag **`v1.16`**.

**v1.15 — Release / trust semantics** is **archived** (2026-04-23). Phases **57–58**; **TRT-01..TRT-04** validated. Archives: `.planning/milestones/v1.15-ROADMAP.md`, `v1.15-REQUIREMENTS.md`. Planning git tag **`v1.15`**.

**v1.14 — Companion admin + billing depth** is **archived** (2026-04-23). Phases **54–56**; **ADM-07..ADM-11**, **BIL-01..BIL-02** validated. Archives: `.planning/milestones/v1.14-ROADMAP.md`, `v1.14-REQUIREMENTS.md`. Planning git tag **`v1.14`**.

**v1.13 — Integrator path + secondary admin parity** is **archived** (2026-04-23). Phases **51–53**; **INT-01..INT-05**, **AUX-01..AUX-06** validated. Archives: `.planning/milestones/v1.13-ROADMAP.md`, `v1.13-REQUIREMENTS.md`. Planning git tag **`v1.13`**.

**v1.12 — Admin & operator UX** is **archived** (2026-04-22). Phases **48–50**; **ADM-01..ADM-06** validated. Archives: `.planning/milestones/v1.12-ROADMAP.md`, `v1.12-REQUIREMENTS.md`. Planning git tag **`v1.12`**.

**v1.11 — Public Hex release + post-release continuity** is **archived** (2026-04-22). Phases **46–47**; **REL-01..REL-04**, **DOC-01..DOC-02**, **HYG-01** validated. Archives: `.planning/milestones/v1.11-ROADMAP.md`, `v1.11-REQUIREMENTS.md`. Git tag **`v1.11`**.

**v1.10 — Metered usage + Fake parity** is **archived** (2026-04-22). Phases **43–45**; **MTR-01..MTR-08** validated. Archives: `.planning/milestones/v1.10-ROADMAP.md`, `v1.10-REQUIREMENTS.md`. Spike retained: `.planning/research/v1.10-METERING-SPIKE.md`. Git tag **`v1.10`**.

**v1.9 — Observability & operator runbooks** is **archived** (2026-04-22). Archives: `.planning/milestones/v1.9-ROADMAP.md`, `v1.9-REQUIREMENTS.md`. Gap audit (research): `.planning/research/v1.9-TELEMETRY-GAP-AUDIT.md`. Git tag **`v1.9`**.

**v1.7 Adoption DX + operator admin depth** is **archived** (2026-04-21). Archives: `.planning/milestones/v1.7-ROADMAP.md`, `v1.7-REQUIREMENTS.md`, `v1.7-MILESTONE-AUDIT.md` (**passed**). Git tag **`v1.7`**.

### Non-goals (until reprioritized in a future milestone)

**FIN-03** (app-owned finance exports) remains **explicitly out of scope** until a later milestone prioritizes it with written boundaries. **Stripe Dashboard** meter setup UX stays host/Stripe documentation unless a future requirement explicitly pulls UI scope in.

**PROC-08** is no longer a parked non-goal in the abstract: it has been **reopened in v1.31** as a bounded strategic track toward an official dual-provider core. The track remains constrained to **Stripe-like gateway** work and does **not** imply a merchant-of-record or accounting-surface expansion.

### Reaffirmed at 1.0.0 (2026-04-26)

- **PROC-08 (second processor):** explicit non-goal at 1.0.0; reopened on **2026-04-28** via **v1.31** with written boundaries and a persistent strategy tracker.
- **FIN-03 (app-owned finance exports):** explicit non-goal at 1.0.0; Accrue is a billing/subscription library, not an accounting system; revisit only via later-milestone reprioritization with written boundaries.

## Most Recent Milestone (shipped & archived)

### v1.43 — Linked Release 1.2.0 Truth (shipped & archived 2026-05-27)

**Goal (ACHIEVED):** Close the linked release-truth gap by locking the three-package contract, shipping the public `1.2.0` trio (`accrue` / `accrue_admin` / `accrue_portal`) with canonical proof, and finishing the post-publish planning-mirror plus inventory closeout.

**Delivered:**
- Three-package release contract locked in release automation and runbooks (Phase 140).
- Linked `1.2.0` trio published to Hex with canonical post-publish contract sweep (Phase 141).
- Planning-mirror alignment and friction-inventory maintainer pass (Phase 142).

**Phases:** 140–142. **Planning tag:** `v1.43`.

## Standalone post-v1.43 phase

### Phase 143 — Recovered-Revenue Analytics Foundation (verified 2026-05-27)

**Status:** `passed` (4/4 must-haves verified). Standalone phase — not part of v1.43 milestone scope, but informs v1.44.

**Delivered:**
- `Accrue.Analytics.Dunning` Ecto context with `recovered_vs_lost_mrr/1` (aggregates the existing `accrue_events` ledger via JSONB `sum(fragment("(?->>'mrr_value_cents')::integer", e.data))` — no new tables).
- MRR snapshotted into `dunning.recovered` and `dunning.exhausted` event payloads in `Accrue.Webhook.DefaultHandler` (atomic with the existing anchor-clear `Ecto.Multi`).
- `AccrueAdmin.Live.Analytics.RecoveryLive` at `/billing/analytics/recovery` with two `KpiCard` components ("Recovered MRR" / "Lost MRR"), nested in the admin `live_session` for auth inheritance.
- Tests: `accrue/test/accrue/analytics/dunning_test.exs` + `accrue_admin/test/.../recovery_live_test.exs`.

**v1.44 builds on this foundation** with funnel visualization, at-risk drill-down, time-window filters, public docs, and adopter-proof.

## Prior Shipped Milestone

### v1.41 — Admin global search (native Postgres) (shipped & archived 2026-05-26)

**Delivered:** Postgres-native global search (`pg_trgm`) + CMD+K LiveComponent across Customers, Invoices, and Subscriptions. **Phases:** 133–134. **Audit:** `passed`. See `.planning/v1.41-v1.41-MILESTONE-AUDIT.md`.

### v1.40 — Dunning depth / notification journeys (shipped & archived 2026-05-25)

**Goal (ACHIEVED):** Promote failed-payment recovery from today's single un-deduped email + grace/terminal sweeper into a first-party, configurable **multi-step dunning journey** (reminder → wait → escalate → final notice) with a customer recovery surface, admin visibility, and provider-honest + Fake-proven behavior — with Chimeway as an **optional** engine, not a hard dep. Also closes the v1.39 adopter-proof gap by demonstrating entitlements gating in `examples/accrue_host`.

**Delivered:**
- Built-in Oban `Accrue.Dunning.Campaign` — config-driven cadence + per-step Mailglass templates (default journey).
- `Accrue.Dunning.Engine` behaviour + off-by-default `Accrue.Integrations.Chimeway` adapter (SEED-002 #1).
- `:invoice_payment_failed` email idempotency (must-fix double-send) + cancel-on-recovery.
- Customer recovery surface (portal "update card" banner) + admin dunning-state visibility.
- Dunning ledger events + telemetry (incl. a recovered-revenue counter).
- Fake-lane deterministic clock-advance proof + default campaign wired into `examples/accrue_host`.
- Entitlements adopter-proof: an entitlement-gated route/page demonstrated in `examples/accrue_host`.

**Closeout proof:** `.planning/v1.40-v1.40-MILESTONE-AUDIT.md`.

## Recently Completed Milestone

### v1.49 — Realistic Demo App & Adoption Evidence

**Goal:** Transform the example host into a highly realistic, "click-around" adoption evidence demo with rich seeds, E2E automation, and frictionless Docker DX.

**Target features:**
- **Realistic Domain & Rich Seeds:** Define a concrete cohort persona/JTBD and populate the demo app with realistic fixtures (users, plans, subscriptions).
- **Docker DX:** Seamless Docker setup with optimized caching (e.g. Tailwind) for rapid local iteration.
- **E2E Automation:** Comprehensive, non-flakey Playwright tests covering the happy-path journey (install, onboarding, checkout).
- **Adoption DX Docs:** Clear guides with a simple "Start Here" DX summary at the top.

## Archived context

**v1.55 — OSS Quality Evaluation & Hardening Roadmap shipped & archived 2026-07-03.** Phase 201 produced the evidence-backed software-quality audit at `.planning/milestones/v1.55-phases/201-software-quality-evaluation/201-SOFTWARE-QUALITY-AUDIT.md`, verified 8/8 must-haves, and validated QLT-01 through QLT-05. Phase 202 produced the focused CI/CD performance and determinism audit at `.planning/milestones/v1.55-phases/202-ci-cd-performance-and-determinism-audit/202-CI-CD-PERFORMANCE-AUDIT.md`, verified 11/11 must-haves, and validated CI-01 through CI-05 with static topology evidence, explicit metrics-needed boundaries, provider proof classification, and Phase 204-ready handoff rows. Phase 203 produced the accepted database schema contract ADR at `.planning/milestones/v1.55-phases/203-database-schema-contract-adr/203-DB-SCHEMA-CONTRACT-ADR.md`, verified 5/5 must-haves, validated DB-01 through DB-04, kept `billing` as the default Accrue-owned Postgres schema, preserved explicit `public`, rejected a default `accrue` rename for v1.55, and handed schema-prefix hardening checks to Phase 204. Phase 204 produced the ranked hardening roadmap at `.planning/milestones/v1.55-phases/204-ranked-hardening-roadmap/204-HARDENING-ROADMAP.md`, verified 12/12 must-haves, validated RD-01 through RD-04, and grouped future hardening work around public truth, evaluator proof, provider semantics, release safety, CI baseline data, schema guards, package listing trust, host browser setup, release-gate cleanup, and portal readiness. The milestone stayed audit/ADR/roadmap-only: no product behavior, public API, DB default, CI topology, release automation, runtime UI, CSS, route, source, workflow, script, docs mirror, example host, or package metadata changes.

**v1.54 — Admin UI Page-Level Streamlining & Storybook shipped & archived 2026-07-01 (Phases 193–200, 59/59 plans, 23/23 requirements).** The milestone locked SPEC-OVERVIEW/LIST/DETAIL, extended the page-flow baseline, adopted PhoenixStorybook dev/test-only, delivered the Dashboard/Subscription-detail/Subscriptions-list archetype exemplars, extracted `PageHeader`, propagated LIST and DETAIL/analytics patterns across the admin surface, fixed overlay/focus/scroll/floating correctness, completed fixture stress and microcopy sweeps, and closed with Storybook/theming/axe/no-FOUC/reduced-motion/CI guardrail sign-off. The audit passed with 23/23 implementation-verified requirements, 8/8 phase verifications, 8/8 E2E flows, zero blockers, and TOOL-02 pixel-diff visual regression recorded as an accepted out-of-scope deferral.

**v1.53 — Admin UI Design-System Hardening shipped & archived 2026-06-20 (Phases 187–192, 39/39 plans, 33/33 requirements).** The fourth pass on the `accrue_admin` surface completed the interaction-correct and component-systematic baseline that v1.54 then lifted to page-level excellence.

The v1.50→v1.54 arc (Admin UI Foundation → Depth Pass → Brand System → Design-System Hardening → Page-Level Streamlining) closed out the adopter-facing presentation/DX investment: a coherent, distinctly-branded, interaction-correct, page-level-consistent operator UI plus a committed standalone brand book (`brandbook/`), logo system, design tokens, and voice/copy.

**Last shipped planning milestone:** **v1.55** — Phases **201–204** — **2026-07-03** (OSS Quality Evaluation & Hardening Roadmap)
**Hex.pm:** accrue 1.4.0 · accrue_admin 1.4.0 · accrue_portal 1.4.0 (unchanged — v1.55 shipped no package/runtime code; v1.50–v1.54 shipped no new core package code)

## Prior shipped milestone

### v1.48 — Release Readiness + Stable Core Posture (**archived 2026-06-01**)

**Goal:** Publish the post-1.3.0 / v1.47 correctness and adopter-proof work, make the stable-core posture explicit across public and planning surfaces, archive stale backlog anchors, and then pause broad feature work.

**Delivered:**
- Linked release readiness: verified package versions, changelogs, release automation, docs, and deterministic gates.
- Stable-core positioning: updated public docs, package docs, planning mirrors.
- Backlog anchor closure: retired stale planning seeds and friction anchors.
- Pause rule: recorded the maintainer decision that broad feature work should stop unless reopened by concrete evidence.

**Closeout proof:** Phases 159–162; planning tag `v1.48`; see `.planning/MILESTONES.md` v1.48 entry.

## Completed Milestone: v1.70 Admin UI Quality Continuation

**Goal:** Improve existing Admin jobs until no high-impact, source-backed improvement remains worth its cost; do not treat a milestone ending as a claim that the Admin UI is done.

**Authority:** The owner selected this Admin UI quality continuation on 2026-11-21 after requesting the current UI state, the agent's role, and a prioritized rolling roadmap. This is an explicit strategy continuation under the stable-core posture, bounded to existing Admin behavior and UI.

**Target features:**
- Prove and improve one coherent questioned-payment investigation and eligible refund job through its real entry, supported facts/uncertainty, guarded action/result, and return context (Phase 259).
- Fix only confirmed repeated cross-flow problems at shared source owners and check each affected Admin catalog consumer (Phase 260).
- Review unresolved issue impact and cost, preserve evidence limits, and recommend continue-versus-change-focus with the next candidate visible (Phase 261).

**Delivered:** Phase 259 verified the payment and refund investigation with production Storybook and mounted local Fake evidence. Phase 260 restored active billing collection context across the selected links, and Phase 261 ranked the next Admin job. Phase 257.13 retains 136 unassessed historical cases by owner-accepted disposition. [Phase evidence](milestones/v1.70-phases/) · [Milestone audit](milestones/v1.70-MILESTONE-AUDIT.md)

**Boundaries:** No new billing capability, Portal redesign, new Admin room, rebrand, Fablebook migration, broad dependency change, paid/agent critic framework, or automatic 136-case capture matrix. Keep behavior, authority, monetary meaning, identity, provider limits and uncertainty truthful. The previously waived manual comprehension gate remains nonblocking and unmeasured.

**Separate maintenance candidate:** The `accrue_events.inserted_at` session-timezone bug remains a bounded GSD quick task, separate from this milestone.

## Admin UI Quality Working Role and Rolling Roadmap

The agent leads first-pass whole-job design review and implementation from the canonical JTBD map, checks source-derived actions against the controls actually visible and reachable in Storybook, catches basic defects before asking the owner to inspect, groups fixes at shared owners, and shares matched before/after screenshots with route/scenario/viewport/theme/zoom/source identity. The owner steers priorities and taste; the owner is not the primary defect detector. At each milestone boundary, show the concrete next proposal and update the rolling roadmap. For an owner-approved final Storybook review, pause Autonomous before lifecycle, collect feedback, iterate within scope, then run audit/archive. The canonical hierarchy and definitions live in [the kickoff note](notes/2026-11-21-admin-ui-quality-continuation.md#canonical-admin-ui-catalog-vocabulary); the [full review procedure and evidence limits](notes/2026-11-21-admin-ui-quality-continuation.md) and [SEED-010](seeds/SEED-010-admin-ui-quality-continuation.md) carry forward.

## Requirements

### Validated v1.74 — Release Readiness and Candidate Integration

- [x] **CAND-01** — Exact shared 1.7.0 base, pinned candidate snapshot, complete package/repository change ledger, and completed-work provenance or explicit disposition. Verified in Phase 273.
- [x] **CAND-02** — PR #58 and its prior CI results remain tied to tested SHA `48500df706abda8afbf760c49bf5fb0f18f00625`; they do not verify the candidate. Verified in Phase 273.
- [x] **PKG-01** — Linked release metadata, changelogs, and runbook agree for all three packages; the readiness dry-run plans 1.7.0 to 1.8.0 without truncation. Verified in Phase 274, re-verified 2026-12-10.
- [x] **MIG-01** — The Event UTC migration and host instructions are packaged; historical rows may retain timezone shifts. Verified in Phase 274.
- [x] **GATE-01** *(passed with known limits)* — Every required hosted job passes on `226d936d2`. Six tests outside default hosted CI (four lineage tests, two catalog evidence-capture tests) were accepted as limits by the maintainer on 2026-12-10 and were not run.
- [x] **GATE-02** — Provider evidence followed the existing `workflow_dispatch` trigger; test mode only. Verified in Phase 275.
- [x] **HAND-01** — Source-linked release handoff, later superseded by the recorded release outcome. Verified in Phase 276.

[Requirements and traceability](milestones/v1.74-REQUIREMENTS.md) · [Audit](milestones/v1.74-MILESTONE-AUDIT.md)

### Validated v1.73 — Admin UI Consistency

All five requirements passed across shared pattern mapping, Webhook recovery, collection controls, record details and actions, and the seeded Storybook owner checkpoint. [Requirements and traceability](milestones/v1.73-REQUIREMENTS.md)

### Validated v1.72 — Admin Invoice Investigation and Storybook Reliability

- [x] **UIQ-14** — Reliable controls in the composed Event and Recent activity Storybook walkthroughs (Phase 266).
- [x] **UIQ-15** — Source-backed remaining balance and collection explanation on invoice detail (Phase 267).
- [x] **UIQ-16** — Scoped invoice investigation and filtered return through the retained controls (Phase 267).
- [x] **UIQ-17** — Seeded Storybook feedback checkpoint and bounded follow-up (Phase 268).
- [x] **UIQ-18** — Ranked next Admin job or documented diminishing-returns recommendation (Phase 268).

See the [atomic requirements and traceability](milestones/v1.72-REQUIREMENTS.md).

### Validated v1.71 — Systematic Admin UI Quality

- **UIQ-07..UIQ-08** — make the Audit Events → billing record → same filtered list job coherent, scope-safe, and visibly reviewable through its retained Storybook path(s) (Phase 262; validated).
- **UIQ-09..UIQ-10** — expose the actual Payment refund entry action and review/outcome branches in safe Storybook scenarios, with mounted action and authority evidence (Phase 263; passed after owner validated the seven retained plan flags as unresolved carry-forward).
- **UIQ-11** — complete realistic invoice and Recent activity handoffs with clear identity, plain language, useful failure or missing-evidence branches, and return context (Phase 264; verification passed).
- **UIQ-12..UIQ-13** — fix high-impact shared-source issues, verify adjacent consumers, disposition other findings, and complete the owner Storybook feedback iteration before final archive (Phase 265; validated).

Full atomic criteria: [v1.71 requirements](milestones/v1.71-REQUIREMENTS.md). Milestone sequence and success criteria are in the [archived roadmap](milestones/v1.71-ROADMAP.md). Ongoing review contract and evidence limits: [kickoff note](notes/2026-11-21-admin-ui-quality-continuation.md).

### Validated v1.70 — Admin UI Quality Continuation

- **UIQ-01..UIQ-03** — complete questioned-payment investigation and eligible refund job, with source-backed facts/uncertainty, production-owned composition, and mounted action/authority evidence (Phase 259).
- **UIQ-04** — repair only confirmed repeated Admin findings at shared owners and recheck all affected consumers (Phase 260).
- **UIQ-05..UIQ-06** — make a cost/impact-based diminishing-returns decision and preserve the next prioritized roadmap and kickoff lessons (Phase 261).

Full atomic criteria and traceability: [v1.70 requirements](milestones/v1.70-REQUIREMENTS.md). Completed phases: [v1.70 roadmap](milestones/v1.70-ROADMAP.md). Carry-forward roadmap: [kickoff note](notes/2026-11-21-admin-ui-quality-continuation.md) and [SEED-010](seeds/SEED-010-admin-ui-quality-continuation.md).

Canonical completed requirements: [v1.69 requirements archive](milestones/v1.69-REQUIREMENTS.md). Previous completed requirements: [v1.68 archive](milestones/v1.68-REQUIREMENTS.md); Phases 252–254 are complete.

### Validated v1.69 (18 phases; completed 2026-11-20)

- ✓ **AUD-01** — Source-linked audience/job map with evidence, confidence, explicit unknowns, and hypotheses labeled — Phase 255.
- ✓ **JRN-01** — Developer/evaluator first-hour path from install to supported billing/webhook proof and host responsibility boundary — Phase 258.
- ✓ **JRN-02** — Scoped Admin customer/subscription investigation through supported action/result and return — Phase 257.
- ✓ **JRN-03** — Personal and organization Portal journeys preserve host-owned policy/branding and actor/billable distinctions — Phase 255.
- ✓ **IA-01** — Job-based Admin navigation preserves existing routes and scopes — Phase 256.
- ✓ **BRD-01** — Opt-in brandbook-v2 Admin profile preserves font notices and packaged assets — Phase 256.
- ✓ **BRD-02** — Legacy Admin branding and host overrides remain compatible; Portal remains host-branded — Phase 256.
- ✓ **UI-01** — Priority Admin investigation preserves actions, authorization, data meaning, and return behavior — Phase 257.
- ✓ **UI-02** — Priority screens support responsive layouts, themes, and keyboard access — Phase 257.
- ✓ **SBK-01** — Production-shared Phoenix Storybook flows cover realistic states and distinguish static from mounted effects — Phase 257.
- ✓ **SBK-02** — Comprehensive JTBD-led Storybook catalog covers Admin areas, states, flows, and audits — Phase 256.1.
- ✓ **DES-01** — Source-bound whole-Admin scenario review includes evidence, six-dimension judgments, exclusions, and prioritized findings — Phase 257.1.
- ✓ **DES-02** — Bounded cross-consumer remediation and explicit remaining dispositions/follow-ups — Phase 257.2.
- ✓ **COPY-01** — Admin labels, statuses, actions, and outcomes preserve brand voice and evidence truth — Phase 257.
- ✓ **COPY-02** — Accurate audience-specific developer/evaluator value and first steps — Phase 258.
- ✓ **DEMO-01** — Cadence demo identity is consistent in the UI and documentation — Phase 258.

Phase 257.13's 136 unassessed visual cases remain an accepted phase-level evidence gap; they do not change the owner-mapped requirement status and are not represented as visually passed.

### Validated v1.68 (Phases 252–254 complete 2026-11-04)

- ✓ **SBK-04..SBK-06, UXQ-01, UXQ-03** — production-shared collection and whole subscription detail, 19 compiled variations, guarded mounted job, responsive/theme evidence and source-owned copy. Phase 253 independently verified 56/56 with zero unverified behavior; the fresh aggregate passed all 12 recorded commands, including 151/151 browser cells and two related Phase 254 lanes; automated UAT passed 24/24. Exact monetary values are shown only when supplied by production; unavailable values remain explicit. Six unclassified assumptions and the source-only UI advisory remain recorded.

- ✓ **CIQ-02..CIQ-04, UXQ-02, UXQ-04, CURATE-01..CURATE-02** — conservative recurring scenario selection, Linux visual and accessibility evidence, reviewed corrections, measured CI/browser costs and curated next-job guidance. Phase 254 completed 18/18 plans; independent verification passed 5/5 and automated UAT passed 70/70. Final required CI and Browser UAT owners passed on source `48500df7`; two non-owner CI reds were classified. Browser cache reuse reduced observed compile time from 165s to 101s and browser-test time from 932s to 635s in one comparison; concurrency remains at one worker until repeated samples support a change. Three accepted UI polish findings remain deferred: activity heading weight/accent, audit caption and disclosure affordance size.

- ✓ **SBK-01..SBK-03, SCEN-01..SCEN-04, LAB-01..LAB-02, CIQ-01** — production-backed subscription areas, deterministic ordinary/held-out facts, isolated lab, package boundaries and required CI. Independent verification 73/73, fresh required lanes 21/21, executable UAT 124/124. Static and synthetic evidence limits stay explicit; mounted journeys and recurring curation remain Phases 253–254.

### Validated v1.66 (Phases245–248; archived2026-10-12)

- ✓ BASE-01,BASE-02,DEMO-01 — existing-route inventory, provenance-bound representative baseline and coherent ordinary story data (Phase245).
- ✓ FILTER-01,FILTER-02,FILTER-03,SEARCH-01,TABLE-01 — coherent collection controls, exact criteria, global search and responsive identity tables (Phase246).
- ✓ TIME-01,LANG-02,STATE-02,DETAIL-01,DETAIL-02,METRIC-01 — exact timestamps/copy, concrete navigation, evidence-true detail/status/recovery (Phase247).
- ✓ DEMO-02,PROOF-01 — guarded four-state scenario tooling and executed owner/finding proof ledger with explicit current/historical limits (Phase248).
- Outcome:16/16satisfied,4/4verified before archive; no requirement dropped or invalidated. [Requirements archive](milestones/v1.66-REQUIREMENTS.md).

### Validated v1.65 (Phase 244 complete 2026-10-10)

- ✓ Producer-backed operator labels with neutral unknown states — LANG-01.
- ✓ Evidence-true replay outcomes and supported read-only recovery — STATE-01.
- ✓ Exact event keys, identifiers, and full timestamps available in persistent native disclosures — EVID-01.
- ✓ Shared labels and destination-accurate controls across targeted Admin surfaces — CONS-01.
- Evidence: independent verification 9/9, Admin suite 693/0, browser batch 6/6 at its recorded revision, and 13 executable UAT items; no new remote delivery claim.

### Validated v1.64 (Phases 240–243 complete; updated 2026-10-10)

- ✓ Shared Admin invoice list/detail/review and dense subscription exemplar, with responsive/theme, keyboard/focus, real busy/reconnect and truthful state patterns — DSN-01–05, UXC-02.
- ✓ Current 21-route/registry/provenance ledger and recurring acceptance owners, including the early fail-closed eight-baseline guard — EVR-01–02. Independent verification: 47/47, refreshed after Phase 242 and the named Phase 241 spacing closure; required maintainer UAT: 0. Consumer propagation is delivered through Phases 241–242; Phase243 completed the reviewed twelve-image Linux golden set at its recorded Ubuntu revision.
- ✓ Customer-scoped open invoices and separately named queues, validated paired return paths/labels, Recovery window round trips, and self-contained subscription/refund/payment-method reviews — JRN-01–04, Phase 241. Independent verification: 32/32, including Plan 08's named action-spacing closure; automated UAT: 20; required maintainer UAT: 0. Fresh authorization, exact money, step-up, dismissal zero-dispatch, provider uncertainty and duplicate/reconnect controls remain proved at their owners.

- ✓ Investigation returns/replay review, exact catalog relationships and truthful Connect policy/snapshot boundaries, scoped Home/search selection and coherent domain language — JRN-05–07, UXC-01, Phase 242. Independent verification: 80/80; automated UAT: 19; required maintainer UAT: 0. Four UI corrections and the search retry regression are closed with executed acceptance.

- ✓ Reviewed complete Linux goldens, stable authenticated Fake Admin preview with warm preservation and isolated proof custody, plus current mounted CSS/JS identity and final route/evidence reconciliation — EVR-03–04, Phase243. Independent verification 3/3; automated UAT 7/7; zero unverified behavior.

### Validated v1.63 (Phases 233–239 complete 2026-10-09)

- ✓ Deliver scoped and capability-explicit Admin, Portal, and checkout journeys while preserving host-owned authorization, exact billing identity, and provider boundaries. — Phases 233–238 (34 requirements)
- ✓ Cover route, interaction, served-asset, documentation, accessibility, responsive, and cross-surface behavior with repeatable executable evidence. — Phase 239
- ✓ Make deterministic automated acceptance and zero-human UAT the default for future phases whenever recurring evidence can establish the claim.

All seven phase verifications passed. The milestone audit scored 34/34 requirements, 5/5 integration seams, and 4/4 E2E flows with zero blockers. Four pre-close items were acknowledged; see `.planning/milestones/v1.63-MILESTONE-AUDIT.md` and `STATE.md` Deferred Items.

### Validated v1.62 (Phase 229 complete 2026-09-15)

Evidence-backed repository truth and recovery safety — 3/3 requirements satisfied in Phase 229.

- ✓ Establish one evidence-backed repository truth for local and remote refs, tags, worktrees, open PRs, release branches, and CI observability. — Phase 229 (REPO-01)
- ✓ Freeze recoverable state before observation, with a verifiable private capsule and an atomic publish transaction. — Phase 229 (REPO-02)
- ✓ Observe CI read-only against an exact SHA, with bounded polling and distinct no-match/ambiguity/unavailable/timeout failures. — Phase 229 (REPO-03)

Acceptance was fully executable: 58 automated UAT tests, zero human-verification
checkpoints, and seven hermetic suites shifted left into the merge-blocking
`docs-contracts-shift-left` CI job. Strict verification of the *published* capsule is
deliberately excluded from CI — it is a point-in-time check that fails on any
planning-doc update (see `229-VERIFICATION.md` § Operating Constraint).

### Validated v1.61 (Phase 227 complete 2026-09-12)

Measured critical-path improvement and safety — 4/4 requirements satisfied in Phase 227.

- ✓ **PATH-01** — The measured staged critical path, selected redundant dependency, before-state evidence, and literal rollback are durable and reproducible.
- ✓ **PATH-02** — Three immutable qualifying observations validate a lower critical-path median without removing required release, host, browser, or provider proof.
- ✓ **SAFE-01** — Required-check identities, artifacts, exact job roles, provider separation, and aggregate fan-in remain enforced.
- ✓ **SAFE-02** — Negative controls, bounded authority, fail-closed accounting, and a verified rollback path prevent retries or relabeling from masking failures.

### Validated v1.61 (Phase 225 complete 2026-08-09)

Required-lane reliability — 3/3 requirements satisfied in Phase 225.

- ✓ **REL-01** — Required CI failures have trace-backed deterministic, isolation, lifecycle, or infrastructure classifications.
- ✓ **REL-02** — Repaired release and Admin checks retain meaningful assertions and failure artifacts.
- ✓ **REL-03** — Identical release-matrix failures are handled as one root-cause incident while required and advisory cells remain distinct.

### Validated v1.61 (Phase 226 complete 2026-08-12)

CI baseline and proof semantics — 3/3 requirements satisfied in Phase 226.

- ✓ **BASE-01** — A durable privacy-safe comparable-run baseline records timing, reruns, cache/setup cost, provider state, root-failure signatures, and repository-bound immutable evidence.
- ✓ **BASE-02** — Required, skipped, advisory, failed, stale, and non-run provider states remain visibly distinct and cannot be promoted into release proof.
- ✓ **OWN-01** — Host and CI setup ownership is explicit, with stable diagnostics for Node, browser, Playwright, database, and fixture failure modes.

### Validated v1.59 (Phase 220 complete 2026-08-05)

First-adopter proof and release gates — 5/5 requirements satisfied in Phase 220.

- ✓ **PROOF-01** — Apple-to-web and Stripe-to-iOS access converge for one account without manual reconciliation.
- ✓ **PROOF-02** — Credential-free, production-derived deterministic checks cover duplicate purchases, offline continuity, restricted expansion, reconnect, revocation, device replacement, deny tombstones, clock rollback, and key rotation.
- ✓ **PROOF-03** — Operators can inspect a closed, privacy-bounded account diagnostic without raw transaction data or PII.
- ✓ **PROOF-04** — Bounded repair actions and runbooks cover required operational incidents without routine account reconstruction.
- ✓ **PROOF-05** — Public material and conformance gates define the additive v1.59 contract and its limits.

### Validated v1.59 (Phase 219 complete 2026-08-03)

Offline study contract — 6/6 requirements satisfied in Phase 219.

- ✓ **OFF-01** — Registered devices independently verify compact versioned ES256 proofs using public material only.
- ✓ **OFF-02** — Freshness is 30 days or an earlier provider bound; equality becomes stale and no independent 72-hour cutoff exists.
- ✓ **OFF-03** — Stale-offline continuity permits downloaded lessons and local progress while blocking value expansion.
- ✓ **OFF-04** — Fresh, stale-offline, denied, and invalid remain distinct without changing legacy server gates.
- ✓ **OFF-05** — Host-authenticated device PoP and durable due-source work converge through atomic allow/deny issuance and verified cache replacement.
- ✓ **OFF-06** — Confusion, replay, rollback, revocation, rotation-retention, crash, concurrency, and privacy paths fail closed; Phase 220 owns the remaining cross-language rotation corpus rows.

### Validated v1.59 (Phase 215 complete 2026-08-01)

Research, contracts, and Crosswake feasibility — 5/5 requirements satisfied in Phase 215.

- ✓ **RSCH-01** — One versioned v1.59 research authority records source provenance, accepted and rejected choices, and confidence.
- ✓ **RSCH-02** — One canonical decision-case corpus drives deterministic Markdown, JSON, and offline-vector consumers.
- ✓ **RSCH-03** — A dated owner/response watchlist and amendment workflow preserve current research memory.
- ✓ **RAIL-04** — A typed, processor-independent source-capability contract exposes rail-specific observation, control, restore, reconciliation, management, and offline capabilities.
- ✓ **RAIL-05** — The checked-in Crosswake tracer provides one provenance-bound prove-or-block boundary and remains fail-closed while required bridge and physical-device evidence is unavailable.

### Validated v1.59 (Phase 216 complete 2026-08-02)

Additive rail and persistence foundation — 3/3 requirements satisfied in Phase 216.

- ✓ **RAIL-01** — Hosts can register Stripe and Apple concurrently while legacy `processor` configuration remains the supported default-rail alias.
- ✓ **RAIL-02** — Rail/environment/product-qualified catalog keys map to logical plans without cross-rail or sandbox/production collisions.
- ✓ **RAIL-03** — Durable account, observation, grant, and device records enforce stable identity, bounded provenance, quarantine/order metadata, database-decided races, and transactional rollback safety.

### Validated v1.55 (Phases 201-204 complete 2026-07-03)

Software Quality Evaluation — 5/5 satisfied in Phase 201.

- ✓ **QLT-01** — Evidence-backed audit ranks Accrue's weakest adoption, production, maintenance, support, architecture, data, UI, security, release, upgrade, and OSS trust dimensions without equal weighting — Phase 201.
- ✓ **QLT-02** — Top-five weakness deep dives include repo evidence, practical consequences, highest-leverage fixes, and explicit restraint — Phase 201.
- ✓ **QLT-03** — Separate adopter journey, production/SRE journey, maintainer journey, GSD sanity, and missing project-specific dimension coverage — Phase 201.
- ✓ **QLT-04** — Strong and not-applicable dimensions are marked honestly without manufactured concerns — Phase 201.
- ✓ **QLT-05** — Direct repo facts, assumptions, metrics-needed items, and local evidence paths are separated for low scores and recommendations — Phase 201.

CI/CD Performance and Determinism Audit — 5/5 satisfied in Phase 202.

- ✓ **CI-01** — Current CI topology, trigger model, matrix shape, service usage, cache posture, and likely critical path are documented from checked-in workflow evidence — Phase 202.
- ✓ **CI-02** — Duplicated setup, bottlenecks, flaky/determinism risks, cache risks, release risks, and provider-parity risks are identified with concrete repo evidence — Phase 202.
- ✓ **CI-03** — Target pipeline recommendations preserve high-value gates and require measurement before deleting, demoting, reshaping, or making checks optional — Phase 202.
- ✓ **CI-04** — Follow-up work is classified by priority, expected impact, tradeoff, implementation approach, verification, rollback, metric-needed status, and Phase 204 slice fit — Phase 202.
- ✓ **CI-05** — Baseline metrics still needing live GitHub run data are explicit, with dynamic claims labeled as collected evidence, metrics-needed, static inspection, or assumption — Phase 202.

Database Schema Contract ADR — 4/4 satisfied in Phase 203.

- ✓ **DB-01** — ADR explains the current Accrue-owned Postgres schema contract: default `billing`, explicit `public`, Ecto compile-time schema prefix, migration prefix helpers, and host-owned data-migration responsibility — Phase 203.
- ✓ **DB-02** — ADR explains why v1.55 keeps `billing` instead of switching to `accrue`, including pros/cons and upgrade risk — Phase 203.
- ✓ **DB-03** — ADR lists concrete future hardening checks for prefix agreement, raw SQL qualification, installer/docs/test coverage, and explicit old-default compatibility — Phase 203.
- ✓ **DB-04** — ADR identifies which schema-related work belongs in a future implementation milestone and which work is not worth doing now — Phase 203.

Ranked Hardening Roadmap — 4/4 satisfied in Phase 204.

- ✓ **RD-01** — Ranked top-10 hardening list includes area/quality dimension, impact, effort, risk reduction, timing/slice, and done criteria — Phase 204.
- ✓ **RD-02** — Follow-up work is grouped into milestone-sized slices rather than one broad cleanup list — Phase 204.
- ✓ **RD-03** — Ranked rows, implementation cards, and follow-up slices trace back to concrete Phase 201, Phase 202, or Phase 203 evidence — Phase 204.
- ✓ **RD-04** — Polish-only or overbuilt work is explicitly deferred unless it reduces adoption, production, support, release, data, or maintenance risk — Phase 204.

### Validated v1.54 (archived in `.planning/milestones/v1.54-REQUIREMENTS.md`; milestone shipped & archived 2026-07-01)

Admin UI Page-Level Streamlining & Storybook — 23/23 satisfied across Phases 193–200.

- ✓ **RES-01..RES-04, STY-01** — Research, page-flow baseline, spike decisions, CSS source guards, and PhoenixStorybook dev/test-only foundation — Phase 193.
- ✓ **EXE-01** — Dashboard overview exemplar and Recovery analytics overview grammar — Phase 194.
- ✓ **EXE-02** — Subscription detail summary-then-drill object-detail exemplar with drawer-hosted actions and overlay handoff — Phase 195.
- ✓ **EXE-03, PGH-01** — Subscriptions list exemplar plus shared `PageHeader` contract — Phase 196.
- ✓ **PRP-01** — All eight remaining list pages conform to SPEC-LIST, adopt `PageHeader`, carry per-page JTBD microcopy, and have four-state coverage — Phase 197.
- ✓ **PRP-02** — Remaining detail and analytics pages conform to SPEC-DETAIL / overview grammar — Phase 198.
- ✓ **IXN-01..IXN-04, FIX-01..FIX-02, CPY-01** — Canonical overlay primitive, scroll/focus/floating/theme correctness, deterministic fixture stress, and brand-voice microcopy sweep — Phase 199.
- ✓ **VER-01..VER-03, STY-02..STY-03** — Zero-regression union scorecard, Storybook coverage/theming, axe/no-FOUC/reduced-motion/CI guardrails, adversarial judge, and maintainer ACCEPT sign-off — Phase 200.

### Validated v1.53 (archived in `.planning/milestones/v1.53-REQUIREMENTS.md`; milestone shipped & archived 2026-06-20)

Admin UI Design-System Hardening — 33/33 satisfied across Phases 187–192.

- ✓ **VER-01** — refreshed 12-dimension rubric + 21,276-cell scored baseline + 800-row AX187 severity-ranked defect ledger as the only-forward reference point — v1.53
- ✓ **FND-01..FND-06** — composed `ax-*` typography bundles + reading-measure; tokenized z-index/layer scale (no ad-hoc literals); motion-token closure with `prefers-reduced-motion`; inert-Tailwind resolved to one styling SSOT; contrast-correct dark-mode roles (focus rings, scrollbars, disabled) — v1.53
- ✓ **CMP-01..CMP-05** — registry-driven `/dev/components` state-matrix gallery (14 families) + 8 new primitives; full state matrix × theme × viewport; a11y (role/keyboard/focus/name); component-root token fixes propagating to all consumers — v1.53
- ✓ **GRP-01..GRP-04** — recurring component *groups* audited as units from a canonical group-contract registry; responsive table→card degradation; consistent KPI cards; de-emphasized empty pagination — v1.53
- ✓ **IXN-01..IXN-05** — package-local FocusTrap + regression coverage for Phase-187 behavioral defects (modal-behind-scrim, scroll traps, post-patch focus loss, overlay z-index); keyboard-complete flows — v1.53
- ✓ **PAGE-01..PAGE-04** — every page walked against persona/JTBD across happy/empty/loading/error/permission/boundary/disconnected paths; verified at 320/375/768/1024/1440 in light+dark — v1.53
- ✓ **CPY-01..CPY-03** — recoverable error microcopy, object-named destructive confirmations, consistent domain vocabulary — v1.53
- ✓ **SEED-01..SEED-02** — idempotent `examples/accrue_host` seeds reaching every matrix cell in one click — v1.53
- ✓ **VER-02..VER-04** — final scorecard ≥ baseline across all 21,276 cells (zero regressions); merge-blocking CI regression guardrails; maintainer sign-off ACCEPT (closes v1.51 photographic-sign-off tech-debt) — v1.53

### Validated v1.52 (archived in `.planning/milestones/v1.52-REQUIREMENTS.md`; milestone shipped & archived 2026-06-14)

Brand System — 14/14 satisfied (AUD-01..03, LOGO-01..04, TOK-01..03, COPY-01..02, BOOK-01..02) across Phases 180–186.

- ✓ **AUD-01..AUD-03** — 14-section ratified `BRAND-AUDIT.md`, locked `BRAND-DNA.md` + binding `logo-brief.md` + quality-gate checklist, committed WCAG contrast evidence; user ratified all verdicts at the audit checkpoint — v1.52
- ✓ **LOGO-01..LOGO-03** — opentype.js Geist-outline harness with 6 pre-gate lints; file://-openable round-1 gallery (16 candidates × 4 directions); monotonic `TOURNAMENT.md` tournament to locked winner **R2-7** (two-tone stepped mark) — v1.52
- ✓ **LOGO-04** — complete production logo system at `brandbook/logo/` (21 committed files): lockups, wordmark, mark, mono/inverse, clearspace, social card (SVG+PNG), favicon (SVG+.ico+PNG), with-subtitle variant, PWA/apple-touch icons; all outlined paths, svgo-optimized, `<title>`/`<desc>` metadata, OFL/Geist provenance — v1.52
- ✓ **TOK-01..TOK-03** — `brandbook/tokens/` (palette, semantic roles, type/spacing/radius/focus/state) + automated `ax-*` parity check (zero admin changes) + palette/typography/spacing specimens — v1.52
- ✓ **COPY-01..COPY-02** — committed voice system + ready-to-paste copy for GitHub/Hex.pm/HexDocs/README/landing/release-notes/microcopy, reviewed in one batch — v1.52
- ✓ **BOOK-01..BOOK-02** — self-contained, file://-openable `brandbook/index.html` (inline CSS/SVG, no build step); passes the Phase-180 quality gate within the ≤2 MB budget — v1.52

### Validated v1.51 (archived in `.planning/milestones/v1.51-REQUIREMENTS.md`; milestone shipped & archived 2026-06-04)

Admin UI Depth Pass — 22/22 satisfied (DSY-01..03, IA-01..07, SCR-01..04, MOT-01..03, SEED-01..02, QA-01..03) across Phases 174–179.

### Validated v1.50 (archived in `.planning/milestones/v1.50-REQUIREMENTS.md`; milestone shipped 2026-06-02 via PR #32, archived 2026-06-03)

Admin UI Foundation — 7/7 satisfied.

- ✓ **AUI-01..AUI-02** — Tightened `ax-*` design tokens + token-based motion (zero bypasses); distinct brand typography (Geist), heroicons, favicon — v1.50
- ✓ **AUI-03..AUI-04** — uk.gov-style task-launcher home, job-aligned nav regroup, always-on `Cmd-K` search; cross-screen threading (no dead ends), breadcrumbs, plain-language microcopy — v1.50
- ✓ **AUI-05..AUI-06** — Shared `<.detail_section>` components + skeleton/empty states; seed enrichment + rebuilt component kitchen (host seed dunning bug fixed) — v1.50
- ✓ **AUI-07** — 10-dimension rubric audit; desktop/mobile/dark screenshot coverage + automated axe a11y — v1.50

### Validated v1.49 (archived in `.planning/milestones/v1.49-REQUIREMENTS.md`; milestone shipped & archived 2026-06-02)

Realistic Demo App & Adoption Evidence — 11/11 satisfied.

- ✓ **EVD-01..EVD-02** — Realistic SaaS cohort persona and rich database seeds — v1.49
- ✓ **EVD-03..EVD-04** — Docker DX & optimized caching — v1.49
- ✓ **E2E-01..E2E-04** — Deterministic Playwright E2E coverage and CI integration — v1.49
- ✓ **DOC-01..DOC-03** — Docker-first, persona-framed Start Here documentation — v1.49

### Validated v1.48 (archived in `.planning/milestones/v1.48-REQUIREMENTS.md`; milestone completed 2026-06-01)

Release Readiness + Stable Core Posture — 9/9 satisfied.

- ✓ **REL-01..REL-03** — Linked release readiness, deterministic gate evidence, and canonical post-publish proof of the 1.4.0 line — v1.48
- ✓ **POS-01..POS-03** — Stable-core public positioning, package/doc mirrors, and CI posture contract — v1.48
- ✓ **BAK-01..BAK-02** — Historical backlog anchors and dormant/deferred planning surfaces no longer imply active broad-feature scope — v1.48
- ✓ **PAU-01** — Post-v1.48 broad-feature pause rule with concrete reopen criteria — v1.48

### Validated v1.47 (archived in `.planning/milestones/v1.47-REQUIREMENTS.md`; milestone shipped & archived 2026-05-31)

ENT-10 Polish + Adopter-Proof Completeness — 11/11 satisfied.

- ✓ **ADV-01..ADV-04** — Advisory cache concurrency, NULL watermark, stale telemetry, and concurrent delivery proof — v1.47
- ✓ **POL-01..POL-04** — Advisory cache processor/livemode fidelity, fixture polish, and telemetry metrics polish — v1.47
- ✓ **PRF-01** — Entitlements gating adopter proof in `examples/accrue_host` — v1.47
- ✓ **PRF-02** — Metered usage adopter proof in `examples/accrue_host` — v1.47
- ✓ **PRF-03** — Oban cron and queue wiring adopter proof in `examples/accrue_host` — v1.47

### Validated v1.46 (archived in `.planning/milestones/v1.46-REQUIREMENTS.md`; milestone shipped & archived 2026-05-30)

Maintenance & Closure — 1/1 satisfied.

- ✓ **MNT-01** — Routine issue triage and repository maintenance — v1.46

### Validated v1.41 (archived in `.planning/milestones/v1.41-REQUIREMENTS.md`; milestone shipped & archived 2026-05-26)

Admin global search — 4/4 satisfied.

- ✓ **SRCH-01** — Global search backend using Postgres `pg_trgm` similarity.
- ✓ **SRCH-02** — CMD+K Keyboard navigation in admin UI.
- ✓ **SRCH-03** — Unified search results for Customers, Invoices, Subscriptions.
- ✓ **SRCH-04** — Zero-sidecar search implementation.

... (rest of requirements unchanged) ...

## Key Decisions

v1.74 decisions and outcomes: ✓ Good — release PRs open red by design and are aligned on the release branch (Release Please cannot author the README pins, curated changelogs or release-notes stories its own gates demand); ✓ Good — a covered_digest is phase-scoped, so the live phase's digest is re-minted with the fixed-point module after a version bump; ⚠️ Revisit — GATE-01 closed with six tests outside default hosted CI accepted as limits (SEED-261210-wpy tracks a periodic run); ⚠️ Revisit — CI feedback latency and unrelated flakes on `main` (SEED-261209-ci1). The Core Value and stable-core posture were re-checked at close and remain correct.

Phase 273 decisions: use the shared v1.7.0 tag commit as the exact source base; keep the candidate snapshot pinned independently of planning commits; treat PR #58 outcomes as evidence for their tested SHA only; and require Phase 274 to identify the successor candidate after release metadata changes.

Phase 263 decisions: keep static Storybook refund controls as navigation and mounted `ChargeLive` as the sole dispatch owner; share one processor-support predicate between entry visibility and its explanation; distinguish declined, pending, unconfirmed, and unavailable outcomes; use the approved payment typography roles. The owner validated carrying forward five plan prohibitions and two unclassified edge probes as unresolved. This satisfies the Phase 263 transition gate without resolving or re-testing those claims; retain their flags and evidence limits.

Phase 264 decisions: preserve exact invoice identity, owner-scoped source context and local Storybook returns; keep the Event retry specimen inert and show its recovery guidance in the viewport; verify the ordinary and failure jobs with focused mounted and browser checks. Carry the UI review's narrow failure-heading clipping, narrow Event-title size mismatch, and duplicate mobile invoice links into Phase 265 for shared-source disposition. The invoice introduction must remain clear that its fixture shows balance facts, not the cause of a charge. All seven Phase 263 flags remain unresolved and untouched.

v1.69 decisions and outcomes: retain host-owned Portal authorization and branding while applying the opt-in Accrue profile only to Admin; keep Phoenix Storybook as the production-sharing workbench; keep inventory evidence, rendered behavior, provider results, and operator comprehension as separate claims; replace the former manual comprehension gate with useful automated checks and independent expert review; accept only the specific 136/142 Phase 257.13 visual-evidence limit to proceed to Phase 258; use Cadence consistently for the project/task demo; and move the dependency-free Cadence/VERIFY-01 contract before Node and BEAM setup without changing coverage. The owner-approved visual limit remains visible as `gaps_found`; no aesthetic or operator-understanding pass is implied.

The 2026-11-20 full-source status review confirmed the existing Core Value and stable-core posture remain correct. The Elixir/Phoenix/Ecto product boundaries did not change, and no new product dependency was introduced for v1.69. The existing out-of-scope decisions remain valid: no Portal redesign, no new billing capability, no package SemVer change from brandbook-v2, and no Fablebook migration.

Phase 252 decisions: share story and routed rendering through production-owned components, keep the independent component kitchen, and separate DB-free story facts from guarded persisted and mounted proof. Phase 253 decisions: share production collection/page rendering while retaining routed authority and DataTable lifecycle; bind each browser cell to its exact compiled case and executed test; generate review guidance at its existing owner so CI regeneration preserves it. Numeric amount absence remains explicit rather than inferred from a price ID.

Phase 254 decisions: reuse the identity-bound third-party build cache in Browser UAT and prune first-party outputs before compilation; keep browser concurrency at one worker because the observed timing improvement is a single comparison; retain the three owner-accepted UI polish items as follow-ups for a later scoped pass.

Phase 255 decisions: keep owner direction, repository behavior, synthetic scenarios, inference, and adopter research distinct; claim no validated adopter research; preserve host ownership of Portal identity, account selection, authorization, and branding; and keep the phase limited to design inputs. All six UAT checks passed from the recorded source review and verification evidence; no recurring CI job was added for this one-time Markdown deliverable.

Phase 257.3 decisions: keep filter state in navigable URLs while server-side owner scope remains the authorization boundary; replace history for transient single-field search and push deliberate criteria, presets, submit and Reset; derive history intent before removing `_target`, CSRF and `_unused_*` transport metadata. Keep Coupon and PromotionCode as global catalogs, and distinguish automated UI evidence from unmeasured operator comprehension and provider outcomes.

Phase 257.5 decisions: use nullable `result_count` as the resolved-summary signal while retaining `visible_count` as the loaded-row value; keep filtered-empty, first-use empty, loading, retryable error, and denied-access states distinct; preserve collection ownership and authorization while changing summary and state copy. Source-bound review claims remain limited to exact assessed cases; operator comprehension and provider outcomes remain unmeasured.

Phase 257.7 decisions: keep Recent activity and Audit Events distinct while preserving their existing routes and scopes; use the shared actor labels for typed billing events and reserve `Unknown actor` for missing or future types; preserve validated scoped returns; and limit visual claims to the two accepted canonical cases. Operator comprehension and provider outcomes remain unmeasured.

Phase 244 decisions: use explicit producer-confirmed labels, keep unknown outcomes neutral, preserve exact evidence and native disclosure intent through patches, and associate bulk outcomes only with already-authorized delivery reads. Reuse existing test owners and bind each result to the revision tested.

| Decision | Outcome |
| Keep evaluation scenario tooling host-only and guard cleanup with exact identities, sandbox, lane, database and foreign-child checks. | ✓ v1.66 — ordinary custody retained, fixture leak corrected; negative/lifecycle and host checks passed. |
| Preserve baseline receipts and original UI scores while distinguishing current scenario proof from uncovered surfaces. | ✓ v1.66 — final ledger accounts for13topics/fivefindings; no broader visual acceptance claim. |
| --- | --- |
| Use producer-backed labels while preserving exact evidence and neutral unknown states. | ✓ Good — Phase 244 labels and full timestamps verified in owning rendered tests and revision-bound browser evidence. |
| Keep read recovery read-only and bulk outcomes associated with selected IDs and already-authorized records. | ✓ Good — replay job/audit boundaries and denied/unknown/mixed outcomes verified; no widened reads. |
| Preserve native disclosure intent across LiveView patches and bind proof to the revision tested. | ✓ Good — patch, keyboard, touch, 320px and exact Unicode evidence covered; browser limits remain explicit. |
| Keep Linux golden generation separate from the blocking comparison and state the accepted source revision. | ✓ Phase243 — reviewed twelve-image mint followed by successful normal Ubuntu comparison at `849f72084a6460ed54ecc06bc261054b15efdde0` (run 38094642350); thresholds unchanged. |
| Prove full command custody before mutation, with real identities, safe proof paths and an exclusive preview runner. | ✓ Phase243 — 13 custody and one proof-path control pass; synthetic caller identities fail closed; authoritative warm preview state preserved. |
| Hash actual mounted browser response bytes and reconcile changed evidence against the existing inventory. | ✓ Phase243 — package/compiled/HTTP/browser identity and altered-response rejection pass; inventory remains 21 routes and registry 30/42/8. |
| Require nonempty mounted targets before universal geometry assertions, and retain all executed reporter/check batches in the evidence budget. | ✓ Good — Phase 241 Plan 08 guards against vacuous passes and records its complete RED/GREEN chronology; named spacing closure verified 32/32. |
| Treat identical matrix-cell failures as one root-cause incident while retaining each required check identity and artifact. | ✓ Good — Phase 225 repaired the shared causes and preserved the required/advisory distinction. |
| Bind CI evidence to repository, immutable run/job URLs, workflow topology, timestamps, and explicit provider proof state before comparing performance. | ✓ Good — Phase 226 produced a reproducible 20-path baseline and fail-closed evidence contracts. |
| Keep the one-edge host-integration dependency change only if three independent attempt-1 observations satisfy the frozen median and maximum thresholds. | ✓ Good — Phase 227 retained the candidate at a 1,125-second median and closed its bounded authority. |
| Never reinterpret a failed or skipped provider lane as proof, and never retry without new authorization. | ✓ Good — Phase 228 preserved the initial failed record; later separately authorized recurring proof closed the Stripe fidelity gaps honestly. |
| Treat v1.62 as release integration and repository hygiene, not feature development or a general refactor. | ✓ Good — Phases 229–232 completed and v1.62 was archived; its handoff is closed and is not carried as active v1.63 work. |
| Preserve published history and the v1.61 tag; reconcile through a reviewable integration candidate rather than force-push or tag movement. | ✓ Good — the v1.62 archive records the completed reviewable integration; history mutation is outside v1.63 scope. |
| Reopen bounded work on existing Admin and Portal journeys after v1.62. | ✓ Good — Phases 233–234 established the current baseline and delivered scoped Admin customer/subscription workflows; no new billing capability was added. |
| Use one generic Portal for personal and host-selected organization/custom billables, with optional resolution and fresh action authorization. | ✓ Good — Phase 233 proves personal defaults, mixed selection, stale-pin/revocation denial, actual human attribution, and separate Admin authority. |
| Share semantic visual roles while preserving Admin identity and customer host branding. | ✓ Good — Phase 233 defines shared roles and verifies bounded consumers, current served asset bytes, focus, contrast, status, and reflow. |
| Treat signed context pins as identity locators, never durable authorization grants. | ✓ Good — Phase 233 reloads host policy and exact targets on HTTP, LiveView actions, and reconnect; invalid selection cannot provision or fall back. |
| Preserve personal Customer identity for reads while requiring the configured processor for checkout tokens and mutations. | ✓ Good — Phase 233 verifies matching-provider success and mismatch zero-token/zero-write across both completion transports; no dynamic processor routing. |
| Run Braintree checkout browser proof in a separate test-configured process from the normal Fake browser lane. | ✓ Good — Phase 233 aligns the LocalSession provider contract with deterministic SDK proof, with both lanes wired into CI and local full verification. |
| Keep global search bounded and owner-scoped, and prove real asynchronous Repo completion in the existing merge-blocking browser lane. | ✓ Good — Phase 234 verifies query completion, scoped navigation, and stale-result removal against the real Repo pool. |
| Recheck actor, scope, target, eligibility, and material action facts immediately before dispatch; block blind retries when provider outcomes are uncertain. | ✓ Good — Phase 234 covers the reviewed dispatch boundary and evidence-specific outcomes. |
| Shift testable acceptance into deterministic executable evidence and skip confirmation-only UAT when that evidence passes. | ✓ Good — v1.63 made recurring evidence the default across the milestone and records zero-human UAT as the future GSD posture. |
| Refine the existing Admin under Impeccable Operate mode and preserve its identity and v1.63 safety contracts. | Approved v1.64 scope — existing routes and required host seams; no new billing capabilities or Portal refinement. |
| Perform one bounded additional multi-lens review before v1.64 requirements, then carry its decisions into delivery without restarting research. | Approved 2026-10-09 — admit findings that change scope, sequencing, or acceptance; retain explicit stopping rules and optional owner feedback. |
| Place recurring checks at existing behavior owners and CI; keep phase inventories as reconciliation evidence. | ✓ Phase 240 — unit/Node/package/host gates and focused negatives passed, with zero required human UAT and no new full-suite workflow. |
| Bind mounted acceptance to current source, build, compiled and served assets while preserving archived evidence. | ✓ Phase 240 — fresh manifest and coherent archive-aware test owners; initial failures and timing limits retained honestly. |
| Carry the named subscription invoice-queue findings into the owning billing journey phase. | ✓ Phase 241 — supported customer-scoped open invoices and the broader owner queue are composed and labeled truthfully; the Phase 240 continuation item is closed. |
| Derive bounded return destinations and labels together from the filters the destination actually consumes, under the fresh current owner. | ✓ Phase 241 — supported list/lens/tab/window returns pass; malformed, foreign and hostile origins fall back safely. |
| Review exact material action facts, revalidate before dispatch, and provide supported investigation paths for uncertain results. | ✓ Phase 241 — actual provider callback counters and mounted GET counters prove dismissal and navigation send no billing action; uncertainty prevents blind retry. |
| Reuse computed-style, atomic text-stress and existing package/host browser owners for consumer acceptance; serialize UAT through its generator before the CI contract. | ✓ Phase 241 — scoped UI findings closed, 19 automated UAT items passed, and the existing project-wide contract passes across 13 phases without new dependencies or required human UAT. |
| Preserve completed search groups when retrying failed groups, while rejecting stale query, generation and owner results. | ✓ Phase 242 — semantic retry controls passed; all 44 hook/focus/baseline controls now recur in the existing browser CI step. |
| Preserve the incumbent global catalog model and prove exact relationships rather than inventing tenant ownership fields. | ✓ Phase 242 — exact parent/child IDs and route/session context are verified; schema and capability scope stay unchanged. |
| Inspect fixture capture destinations before regression execution and keep generated output from overwriting historical evidence. | Phase 242 lesson — only this run’s generated historical captures were preserved in scratch and restored; no extra visual claim or correction loop. |
| Improve existing UI through production-backed Storybook situations, starting with the subscription job; preserve real lifecycle/authority proof, token owners, retained kitchen and bounded design review. | ✓ Good — v1.68 completed and archived with all 22 requirements, 34 plans and three verified phases; presentation findings that the redesign will replace remain deferred. |

The verification default now explicitly permits useful throwaway checks, uses recurring CI only for recurring value, and preserves completed owner reviews. Phase 256.1 acceptance is inventory/audit coverage with unmeasured comprehension disclosed; actual post-fix operator comprehension remains in Phase 257. See [the standing policy](notes/2026-11-04-shift-left-verification-and-ci-efficiency.md) and [reconciliation evidence](notes/2026-11-10-phase2561-automated-verification.md).

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd-transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd:complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-12-10 after v1.74 milestone.*
