# Milestones

## v1.74 Release Readiness and Candidate Integration (Shipped: 2026-12-10)

**Phases completed:** 4 phases (273–276), 5 plans, 3 tasks

**Outcome:** The complete post-1.7.0 source line (v1.68 through v1.73 plus the Event UTC migration) was reconciled into one candidate, `226d936d2`, which passed every required hosted job and merged to `main` as `9e25c4049`. `accrue`, `accrue_admin` and `accrue_portal` 1.8.0 were published to Hex on 2026-12-10 (release merge `493baa5de`; tags `accrue-v1.8.0`, `accrue_admin-v1.8.0`, `accrue_portal-v1.8.0`).

**Key accomplishments:**
- Host migration guidance and a SHA-frozen three-package Hex candidate with archive-backed UTC migration proof.
- Exact-SHA hosted evidence for the candidate: CI, Browser UAT, and Stripe test-mode provider checks through the existing `workflow_dispatch` path.
- A read-only Release Please readiness dry-run on `main` planned 1.7.0 to 1.8.0 for all three packages with no commit-window truncation.
- A source-linked release handoff and, after the decision, a recorded [release outcome](milestones/v1.74-phases/276-release-decision-handoff/276-RELEASE-OUTCOME.md).

**Closeout type:** `override_closeout` (`tech_debt`). The maintainer chose "Accept as limits and archive" on 2026-12-10. GATE-01 is passed with known limits: six tests are outside default hosted CI (four lineage tests skip on filtered history, commit `47c5344d2`; two catalog evidence-capture tests are opt-in, commit `eb1de432a`). They were not run on the candidate, and the acceptance is not a test result. `275-VERIFICATION.md` still records `gaps_found`. Phase 274's verification shows `stale` in the GSD readiness projection although its re-verification is recorded.

**Known verification overrides:** 5 newly acknowledged, 13 carried forward from prior closes (see `STATE.md` Deferred Items). The 5 are the Phase 275 verification gap, SEED-261209-ci1, and three Phase 274/275 deferred-items entries.

**Follow-up:** [SEED-261210-wpy](seeds/SEED-261210-wpy-periodic-run-of-six-candidate-tests.md) plants a periodic run of the six tests. Three unrelated CI flakes on `main` (Phase 200 `phase253-compositions-browser` lane, Release gate `opentelemetry=on` portal test, Floor Release gate admin test) passed on re-run with no root cause; see [SEED-261209-ci1](seeds/SEED-261209-ci1-ci-fail-fast-and-feedback-latency.md).

**Archive:** [Roadmap](milestones/v1.74-ROADMAP.md) · [Requirements](milestones/v1.74-REQUIREMENTS.md) · [Audit](milestones/v1.74-MILESTONE-AUDIT.md) · [Phase records](milestones/v1.74-phases/)

**Delivery boundary:** Public 1.8.0 release (merge `493baa5de`, tags and Hex). PR #58 was not touched. Provider checks used Stripe test mode only.

---

## v1.73 Admin UI Consistency (Completed locally: 2026-12-03)

**Outcome:** Shared list controls, record summaries, and action feedback are consistent across Admin. The Webhooks replay and Payment refund walkthroughs show what happens next. Composed previews keep their controls within each step. The owner accepted the seeded Storybook baseline after the refund result was made visible on entry.

**Verification:** All five requirements and four phases passed. The closeout checked the current renderer and seeded walkthroughs against the recorded mounted evidence.

**Archive:** [Roadmap](milestones/v1.73-ROADMAP.md) · [Requirements](milestones/v1.73-REQUIREMENTS.md) · [Audit](milestones/v1.73-MILESTONE-AUDIT.md) · [Phase records](milestones/v1.73-phases/)

---

## v1.72 Admin Invoice Investigation and Storybook Reliability (Shipped: 2026-11-29)

**Outcome:** Event and Recent activity walkthrough controls stay within their intended steps. Invoice detail groups the recorded balance and collection facts, puts line items and applicable tax recovery up front, and preserves the filtered return. The seeded owner review confirmed the revised hierarchy.

**Verification:** All five requirements and three phases passed. Headless checks exercised the scoped return and rendered the ordinary invoice, partial payment, tax failure, missing evidence, and long-content examples. The two dormant ideas carry forward under their existing triggers.

**Archive:** [Roadmap](milestones/v1.72-ROADMAP.md) · [Requirements](milestones/v1.72-REQUIREMENTS.md) · [Audit](milestones/v1.72-MILESTONE-AUDIT.md) · [Phase records](milestones/v1.72-phases/)

**Delivery boundary:** Local archive and tag. Mounted checks used isolated data and the Fake processor.

---

## v1.71 Systematic Admin UI Quality (Completed locally 2026-11-25)

**Outcome:** Audit Events preserves the filtered return through billing records. Payment Storybook exposes the inert refund entry and meaningful outcomes. Invoice and Recent activity retain investigation context across supported handoffs. Owner feedback led to the simplified invoice collection, and Audit and Webhook walkthrough headings and controls use native Storybook styling.

**Verification:** All seven requirements, four phases and selected integration flows passed. The broader Phase 262 suite limits and the carried-forward refund flags are documented. The composed Event and Activity ID issue remains tracked for a future Admin review.

**Archive:** [Roadmap](milestones/v1.71-ROADMAP.md) · [Requirements](milestones/v1.71-REQUIREMENTS.md) · [Audit](milestones/v1.71-MILESTONE-AUDIT.md) · [Phase records](milestones/v1.71-phases/)

**Delivery boundary:** Local archive and tag. The owner reviewed the seeded invoice examples. Mounted checks used disposable fixtures and the Fake processor.

---

## v1.70 Admin UI Quality Continuation (Completed locally: 2026-11-21)

**Phases completed:** 3 phases, 3 plans, 6 tasks

**Closeout:** All six requirements and three phase verifications passed. The existing evidence acknowledgements carry forward. [Audit](milestones/v1.70-MILESTONE-AUDIT.md) · [Roadmap](milestones/v1.70-ROADMAP.md) · [Phase records](milestones/v1.70-phases/)

**Key accomplishments:**
- Elevated payment and refund facts, preserved filtered return, and surfaced the complete job in Storybook.
- Restored filtered Invoices and Payments context through the related billing and customer details.
- Ranked remaining Admin work and carried Audit Events subject-link return into the next kickoff.

---

## v1.69 Audience & Brand-Aligned Admin Experience (Completed locally: 2026-11-20)

**Phases completed:** 18 phases, 101 plans, 179 tasks

**Closeout audit:** `tech_debt` / `override_closeout`. All 16 requirements are satisfied; 17 of 18 phase verifications passed; all five integration seams and five expected flows are wired. Phase 257.13 remains `gaps_found`: the owner accepted that 136 of 142 visual cases are unassessed, with six exact current-region matches. Nyquist coverage is 7 compliant, 1 partial, and 10 not validated. Operator comprehension remains unmeasured. See the [full audit](milestones/v1.69-MILESTONE-AUDIT.md).

**Acknowledgements:** 13 v1.69 open records were acknowledged at close; 12 earlier acknowledgements carry forward. Legacy `.planning/quick/` folders remain untouched by owner choice. No open audit records remain.

**Delivery boundary:** Local source/archive commit and local `v1.69` tag only. No push, remote CI run, deployment, package publication, or measured CI timing claim. The dependency-free Cadence/VERIFY-01 contract now runs before Node and BEAM setup; coverage and gate strength are unchanged.

**Key accomplishments:**
- A claim-linked audience evidence ledger and four ordered journeys now guide the later Admin redesign while preserving host-owned Portal policy.
- An explicit `:accrue` Admin profile now reaches the mounted Admin root while preserving host configuration and Portal branding.
- Customer billing destinations now follow the approved investigation order, with route, scope, and active-state compatibility covered by mounted and unit tests.
- The Admin shell now serves exact approved brand symbols and selects the sidebar and favicon marks across explicit and system theme modes.
- The opted-in Admin profile now serves and uses the approved interface, title, and numeric typefaces while preserving host defaults and font licensing.
- The opted-in Admin shell now uses a scoped, theme-aware brand palette with tested token contrast and a package-accurate compatibility guide.
- Served Accrue Admin identity now has measured three-theme browser evidence and an exact built-package asset check.
- The subscription investigation now traces from router and navigation sources through a stable catalog record to the existing production page renderer, with evidence limits and a six-dimension review.
- Customer billing inventory now connects source-owned states, safe fixtures, and native production-backed Page, Area, and Flow stories.
- Invoice and payment catalogs now show source-linked queue, detail, refund, and return paths through the existing Phoenix renderers.
- Coupon and promotion-code catalog stories use source-linked metadata, deterministic edge-state fixtures, and the existing production LiveView renderers.
- Connected-account collection, detail, and investigation stories now map source-owned states and evidence through the existing Phoenix renderers.
- Source-linked event and delivery screens now render production-backed states, with static investigation and replay-recovery flows.
- Recovery analytics now has source-linked production stories for its overview, campaign history, evidence limits, and return-preserving investigation flow.
- Six activity and development screens now have source-linked catalog records, safe production renders, complete state classifications, and two review flows.
- Exact runtime source reconciliation, five-tier Phoenix Storybook ordering, and zero-uncovered rendered-section/action-flow catalog export.
- Every catalog state was measured through the existing Storybook browser lane and its source-bound receipt.
- The six-dimension audit now covers every catalog item and rendered section, and the verifier checks its links back to the catalog and browser evidence.
- Phase 256.1 is complete. The next phase has a ready gap-closure plan, and its UAT gap remains open.
- Added source-bound Plan 13 evidence and retained a truthful limited result after the approved browser lane refused fixture seeding.
- Added a guarded catalog capture lane and exact-source reconciliation; the bounded sample remains uncertified because verification resolves its saved image paths twice.
- Recorder-shaped capture paths now resolve safely within their exact sample run; the fresh source-bound sample stays limited because required content is below the saved viewport.
- The exact Plan 18 framing and locator fixes passed focused review; the one authorized sample stopped before capture because its required output directory was absent.
- Measured Axe findings now remain visible as findings, while the seeded billing routes still fail to connect and leave SBK-02 open.
- Billing Storybook routes now connect from a cold boot; the sole full matrix is retained, but a receipt nullability assertion blocked audit assembly.
- CustomerLive now renders a shared customer-first investigation page with deterministic Storybook coverage and scoped peer navigation.
- Invoice and payment investigation now has a complete 340-case evidence ledger, 270 independently reviewed content supplements, 15 explicit mounted-flow gaps, and a passing strict gate.
- Recovery overview and campaign review with exact state evidence, independent findings, and explicit transition limits
- Event and webhook investigation/recovery received a complete 280-case expert review with 284 source-bound image regions and explicit transition evidence limits.
- Completed the full source-bound Activity Development review: 310 exact cases, seven transition gaps, and 25 prioritized findings with immutable supporting evidence.
- All 440 shared-controls cases reconciled with immutable source-bound images, four independent review artifacts, and explicit state-identity limits.
- 150 source-bound shared-evidence cases received independent, hash-bound review, with the absent component specimens and behavior routed to Phase 257.2.
- Source-bound visual review for all 540 shared-pattern cases, with exact static-documentation limits and Phase 257.2 follow-up gaps.
- A source-bound whole-Admin review with independent rendered evidence and ranked, inactive Phase 257.2 proposals.
- Webhook identifiers now name their source, copy results wait for the real browser write, and delivery details return to the scoped filtered list.
- Customer and subscription rows now show recognizable identities, source-labeled IDs, and distinct scoped detail destinations.
- Invoice, payment, and Connect records now separate recognizable identity from exact, source-labelled copyable IDs.
- A 32-case identity and copy ledger, independently reviewed evidence, and a source-bound closeout consumer with honest limits for unobserved states.
- Subscriptions now show one truthful resolved result count, retain scoped recovery, and use queue-aware empty/error copy proven in an independently accepted mounted pilot.
- Invoice navigation now says Invoices, drops the mismatched draft/open group count, and keeps the existing scoped queue and other attention badges.
- A current owner-scoped retry queue now leads the page, with separate recorded outcomes and exact visible UTC bounds.
- Global and organization recovery aggregates now report an amount only when every event in that outcome/currency group has supported integer evidence.
- Terminal snapshots now keep unsupported canonical MRR evidence unavailable while preserving supported zero and interval conversions.
- Recovery Storybook now distinguishes an empty retry queue from recorded outcomes and retains bounded source-linked evidence without closing unreviewed cases.
- Scoped Recent activity event returns and source-backed actor facts, verified by a matched mounted Accrue pilot.
- Recent Activity now uses distinct source-backed actor and event facts, while history failure tests preserve loaded event identity and make unavailable versus partial results explicit.
- Webhook details now expose distinct processor and local delivery IDs, while a reviewed mounted pilot proves keyboard copy recovery, inert cancellation, and scoped return.
- Phoenix Storybook now shows the ordered Webhook recovery job with source-bound evidence and explicit static, mounted, provider, and operator limits.
- The mounted Connect investigation now distinguishes stored readiness from local authorization and preserves a source-bound collection-to-detail-to-return path.
- Connect now uses view-specific collection language, wider identity/readiness columns, and consumer-specific read recovery; ordinary Storybook fixtures remain distinct from named stress cases.
- The Connect closeout now binds three accepted rendered boundaries, both review reports, current-source test receipts, and every remaining visual or UI disposition to one verifiable evidence index.
- Coupon detail now matches stored validity, isolates ANNUAL15, labels unknown terms, and preserves scoped retry and return behavior.
- Promotion-code detail and collection now keep exact code identity, verified coupon links, unknown stored facts, and compact redemption labels aligned.
- Coupon and promotion-code lists now recover from summary and row failures, preserve filters and cursor state, and show truthful resource-specific empty and unavailable messages.
- Fresh isolated Storybook searches now prove the Riverside, hostile long-text, and no-match customer cases, with one shared ordinary customer/subscription fixture.
- The Commercial coupon review now has source-bound route, theme, drawer, return, and honest static-control evidence, with older flow captions aligned to the shared renderer.
- Connect account links now have a visible resting affordance in Phoenix Storybook and mounted Admin without changing shared table styles.
- Scoped payment identity, a positive-balance refund guard, provider-specific Braintree evidence, and static Storybook payment review.

**Archives:** [roadmap](milestones/v1.69-ROADMAP.md), [requirements](milestones/v1.69-REQUIREMENTS.md), [audit](milestones/v1.69-MILESTONE-AUDIT.md), and [phase records](milestones/v1.69-phases/).

**Next:** Start `$gsd-new-milestone` when there is new evidence-backed scope; no owner action is needed to complete this closeout.

---

## v1.68 UI Storybook Stress Testing (Completed: 2026-11-04)

**Delivered:** Production-backed subscription stories and a guarded operator journey, with a recurring source-bound quality and curation workflow.

**Phases completed:** 252–254 (3 phases, 34 plans, 73 tasks)

**Key accomplishments:**
- Production collection and detail compositions are shared with Phoenix Storybook; stable variations cover real responsive and theme states.
- The mounted list → detail → action → return journey proves fresh authority, exact targets, inert dismissal, and truthful results.
- Deterministic launch/team situations and guarded database lanes establish realistic story inputs without weakening production package boundaries.
- The recurring owner selects affected cases from the 151-cell browser universe and checks accessibility, deep probes, visual evidence, and measured cost.
- Duplicate or unreachable stories were curated with evidence; reviewed accessibility defects were fixed at their owning layers.

**Verification:** All three phase verifications passed; requirements 22/22 complete. Phase 252 UAT 124/124, Phase 253 UAT 24/24, Phase 254 UAT 70/70. Phase 252's current UI review scored 19/24 with four presentation-only findings deferred to the planned redesign; three Phase 254 polish findings also remain deferred.

**Closeout type:** `override_closeout` — no separate v1.68 milestone audit was produced.

**Known verification overrides:** 0 newly acknowledged, 12 carried forward from earlier closes (see `STATE.md` Deferred Items). No v1.68 milestone audit was produced; this closeout relies on the completed phase verifications and requirement trace, and does not claim a separate milestone audit.

**Deferred warning:** Phase 252's guarded host integration still emits the existing ExMoney automatic exchange-rate service startup deprecation warning; it remains recorded in that phase's deferred items.

**Stats:** 320 commits since `v1.67`; 366 committed files changed, +112,589/-858 before closeout. Timeline: 2026-10-26 → 2026-11-04. Git range: `v1.67` → `2fd410b` (pre-archive closeout).

**Delivery boundary:** Local archive and tag only. No public tag push or package publication. The 65 quick-task folders remain in `.planning/quick/` because their milestone ownership is unclear.

**Archives:** [roadmap](milestones/v1.68-ROADMAP.md), [requirements](milestones/v1.68-REQUIREMENTS.md), [phase records](milestones/v1.68-phases/).

**Next:** Start `$gsd-new-milestone` from the owner direction in [the durable brand, language and UI note](notes/2026-11-04-brand-language-ui-direction.md).

---

## v1.67 Integration & CI Green (Shipped: 2026-10-26)

**Phases completed:** 3 phases (249–251), 32 plans
**Closeout:** override_closeout. No milestone audit was run. Phases 249 and 250 report a `stale` digest projection after later phases edited files they cover; this is by design, because archived fingerprints are frozen. All three VERIFICATION files are `passed`.

**Key accomplishments:**
- Local gate parity (249): every locally runnable merge-blocking check was fixed at its source. That includes planning-doc contracts, compiler warnings, CSS and module-boundary contracts, stale browser contracts, and two real 320px reflow regressions.
- Remote integration (250): 993 never-CI'd v1.63–v1.66 commits landed on `main` through PR #49, a merge commit, green on its exact head. Along the way it fixed a CI-only seed-boundary refusal, a missing focus ring, stale host specs and a portal test race.
- CI efficiency (quick task 261025-vdn, #52/#53): a PR run went from about 38m to about 20m. This came from the `_build` cache, PR-only concurrency, docs dedupe and timeouts. setup-beam is SHA-pinned in all 7 workflows, and 30 pipefail SIGPIPE-race sites were removed.
- Release-please repair (251, #54): the stale-base reset that emptied release PRs is gone, and a separate wedge-check job catches a merged PR still labelled `autorelease: pending`.
- 1.7.0 released (251, #55): curated adopter-facing CHANGELOGs, with every claim checked against code and a D2 known-issue note. It was published through a fail-closed pre-merge gate, and all three packages are on Hex with docs.

**Known deferred:** the `accrue_events.inserted_at` session-timezone fix (HIGH, v1.68); helper awareness of the provider-proof classifier; `_build` cache for the remaining jobs.

---

## v1.66 Admin Usability and Visual Consistency (Completed locally:2026-10-12)

**Delivered:** Coherent existing Admin collections/search/tables, exact shared timestamps, evidence-true details/navigation/recovery, and guarded evaluation scenarios with revision-bound proof.

**Phases completed:** 245–248:4phases,18actual plans,41task entries. The archive CLI reports34tasks; direct per-plan `<task>` counts and SUMMARYactuals both total41 (7+12+18+4). Its parser undercount is disclosed, not silently used as actual task count.

**Key accomplishments:**
- Isolated ordinary preview,21route inventory and24historical baseline captures with plausible stored billing stories.
- Shared filter/status/search and responsive identity/copy owners propagated through existing journeys.
- Shared Local/UTC timestamps, concrete destinations, readable webhook/payload/action review and currency-qualified recovery.
- Four guarded evaluation states and exact five-ID held-out cleanup with partial-seed failure and foreign-child protections.
- Integrated13-topic/five-finding ledger and10inspectedcurrent captures preserving historical receipts and coverage limits.

**Verification:** Override closeout for acknowledged nonblocking debt; audit tech_debt16/16requirements,4/4phase receipts,7/7handoffs,7/7flows;0blockers. Phase scores14/14,10/10,31/31,3/3 before archive. Nyquist3compliant/1partial; original visual scores remain unchanged.

**Known verification overrides:**5newly acknowledged,6carried forward from a prior close (STATE.md Deferred Items). These are disclosed scopes/debt, not rewritten passing behavior.

**Stats:**197pre-archive commits sincev1.65 through2b3d58fd;353files,+32,227/-1,093 before closeout record commit. Timeline2026-10-11→2026-10-12. Actual source and planning changes included; no broad LOC-only quality claim.

**Delivery boundary:** Local archive/tag only. No remote CI run, merge, remote tag push or publication. Quick tasks retained because provenance is unknown. Archival invalidates path-bound canonical fingerprints; passed pre-move receipts are retained without claiming a new post-move pass.

**Next:** `$gsd-new-milestone` for new scope and fresh requirements.

---

**Post-archive tooling:** Canonical archive lookup now keeps recorded proof commands usable. Fresh 27 Node controls and both validators pass; this is tooling evidence, not a new phase-level verification verdict. See [archive compatibility](milestones/v1.66-ARCHIVE-COMPATIBILITY.md).

**Out-of-band owner feedback (outside GSD):** 11 commits 3d7d949d..b4a7eeac landed 2026-10-12 to 2026-10-19 directly from owner review sessions, not through any GSD phase. Receipts: `.planning/notes/2026-10-11-admin-owner-feedback.md`, `.planning/notes/2026-10-12-admin-owner-feedback.md`, `.planning/notes/2026-10-13-admin-owner-feedback.md`, `.planning/notes/2026-10-14-admin-owner-feedback.md` and `.planning/notes/2026-10-18-admin-owner-feedback.md`. No plan, summary, verification or phase verdict is claimed for them; their regression coverage is exercised by the Phase 249 GREEN-05 suites. Two of the three resolved debug sessions were filed under `.planning/debug/resolved/` in Phase 249; the third, `.planning/debug/phase248-ordinary-login.md`, stays at its original path because the archived 248-01-SUMMARY.md and 248-SECURITY.md cite it there (commit 27c8168a).

## v1.65 Accrue Admin Language & Consistency (Shipped: 2026-10-11)

**Phases completed:** 1 phases, 4 plans, 8 tasks

**Key accomplishments:**
- Home presents a producer-backed customer update label and preserves the exact scoped event key, identity, timestamp, and matching browser assets.
- Shared event labels now reach Events and webhook activity while exact scoped evidence remains available through patch-safe disclosures at desktop and 320px touch widths.
- Replay acceptance and read recovery now describe verified effects, while scoped event links and replay step-up are bound to durable evidence.

- Unknown bulk replay outcomes retain each selected delivery identity and supported read-only next steps.

**Delivered:** Clearer existing Admin event language, exact investigation evidence, and truthful replay/read outcomes, without new billing capabilities or dependencies.

**Verification:** Verified closeout; audit passed (4/4 requirements, 1/1 phases, 4/4 integration seams, 4/4 flows). Phase 244 passed 9/9, zero unverified behavior.

**Known verification overrides:** 0 newly acknowledged, 6 carried forward from a prior close (see `STATE.md` Deferred Items).

**Stats:** 55 pre-archive commits, 58 files changed, +4,260/-98 across source and planning; 20 Admin/host files, +1,256/-58 including tests and generated assets. Timeline: 2026-10-10 → 2026-10-11. Git range: `v1.64` → `3e378992` (before archival commits).

**Delivery boundary:** Browser 6/6 at `1b62ad78`; final Admin 693/693; no new remote CI, merge, package publication, or remote tag claimed.

**Archives:** [roadmap](milestones/v1.65-ROADMAP.md), [requirements](milestones/v1.65-REQUIREMENTS.md), [audit](milestones/v1.65-MILESTONE-AUDIT.md), [phase records](milestones/v1.65-phases/).

**Next:** `$gsd-new-milestone`; next phase number 245. Quick-task folders remain in place.

---

## v1.64 Admin Operator UI Cleanup (Shipped: 2026-10-10)

**Phases completed:** 4 phases, 24 plans, 53 tasks

**Key accomplishments:**
- Established shared Admin invoice/subscription patterns with responsive, theme, keyboard, busy/reconnect, state, and served-asset proof.
- Completed scoped billing journeys, validated return paths, self-contained action reviews, and the approved mounted action-control spacing.
- Extended truthful investigation, webhook, catalog, Connect, Home, and search behavior across the remaining Admin surfaces.
- Passed current served-asset and mounted browser evidence against the existing 21-route inventory, preserving route and provider scope limits.
- Completed the reviewed twelve-image Linux visual set and blocking Ubuntu comparison at the unchanged thresholds.
- Delivered an isolated Fake `/admin` feedback preview with custody, warm-recovery, and authoritative-state preservation evidence.

**Delivered:** A consistent, scoped Admin operator experience with recurring mounted acceptance and current-source visual evidence; no new billing capability or Portal scope was added.

**Verification:** Override closeout; audit `tech_debt`, with 18/18 requirements, 4/4 phase verifications, 10/10 integration seams, 6/6 end-to-end flows, 4/4 Nyquist-compliant phases, and zero blockers.

**Linux evidence:** [GitHub Actions run 38094642350](https://github.com/szTheory/accrue/actions/runs/38094642350) passed Browser UAT and Mint visual baselines against source SHA `849f72084a6460ed54ecc06bc261054b15efdde0` on `gsd/phase-243-linux-evidence`.

**Known verification overrides:** 2 newly acknowledged, 4 carried forward from a prior close (see `STATE.md` Deferred Items).

**Stats:** 320 files changed, +26,725/-1,260; 2026-10-09 → 2026-10-10. Git range: `49f058d` → `d33cd11`.

**Archives:** [`milestones/v1.64-ROADMAP.md`](milestones/v1.64-ROADMAP.md), [`milestones/v1.64-REQUIREMENTS.md`](milestones/v1.64-REQUIREMENTS.md), [`milestones/v1.64-MILESTONE-AUDIT.md`](milestones/v1.64-MILESTONE-AUDIT.md), [`milestones/v1.64-phases/`](milestones/v1.64-phases/).

---

## v1.63 Admin and Portal UI refinement (Shipped: 2026-10-09)

**Phases completed:** 7 phases, 45 plans, 96 tasks

**Key accomplishments:**
- Personal, organization, and mixed Portal billing now use a bounded host-owned resolver with fresh per-action authorization; signed context pins locate identity but never grant authority.
- Admin, checkout, and Portal actions revalidate owner, target, provider, eligibility, and material state before dispatch, then report evidence-specific outcomes and safe recovery paths.
- Existing billing journeys now preserve exact lifecycle, money, scope, provider capability, and uncertainty across customer, subscription, invoice, payment, recovery, event, webhook, coupon, promotion-code, and Connect surfaces.
- Shared visual roles retain distinct Admin identity and host branding, with keyboard, accessibility, theme, narrow-layout, mounted-route, asset, copy, and docs evidence.
- The example host's checkout, Braintree and Stripe returns, mounted Admin/Portal journeys, and read-only feedback preview have deterministic browser and integration coverage.
- Testable acceptance is a durable shift-left default: recurring evidence runs in CI, zero-human UAT is the target, and confirmation is reserved for decisions or evidence that automation cannot establish.

**Delivered:** A scoped, capability-explicit, responsive Admin and Portal baseline with current served evidence and recurring automated acceptance.

**Verification:** Override closeout. The audit scored 34/34 requirements, 7/7 phases, 5/5 integration seams, and 4/4 E2E flows with zero blockers; every phase verification passed. Four pre-close items were explicitly acknowledged and recorded in `STATE.md` Deferred Items.

**Known verification overrides:** 4 newly acknowledged, 0 carried forward (see `STATE.md` Deferred Items).

**Stats:** 420 files changed, +44,734/-2,901; 2026-10-07 → 2026-10-09. Git range: `49d7026` → `b113b18`.

**Archives:** [`milestones/v1.63-ROADMAP.md`](milestones/v1.63-ROADMAP.md), [`milestones/v1.63-REQUIREMENTS.md`](milestones/v1.63-REQUIREMENTS.md), [`milestones/v1.63-MILESTONE-AUDIT.md`](milestones/v1.63-MILESTONE-AUDIT.md), [`milestones/v1.63-phases/`](milestones/v1.63-phases/).

**What's next:** No next milestone is selected. The maintainer will choose future scope after confirming a clean workspace; no additional UI cleanup is implied.

---

## v1.62 Release Integration & Repository Hygiene (Shipped: 2026-09-18)

**Phases completed:** 4 phases, 44 plans (229: 20, 230: 7, 231: 6, 232: 11)

**Key accomplishments:**

- **Repository truth & recovery safety (229).** One committed, privacy-safe inventory covering local and remote `main`, the v1.61 lineage and tag, release branches, worktrees, open PRs, untracked paths, ten ship windows, and planning state — with all 109 frozen refs independently verified in the actual bundle. Recovery is a physically isolated, exclusively published, mode-0600 out-of-repo capsule using argv-array restoration (never shell command text) so hostile ref names cannot execute. A read-only, repository-bound Actions monitor lists, inspects, and watches under hard timeout and polling bounds, surfacing every completed non-success through exit 69.
- **Reviewable history integration (230).** `integration/v1.62-candidate` built as a single `--no-ff` merge by pure git plumbing, uniting the diverged `origin/main` with the full v1.61 lineage and all four post-archive closure commits — no push, no force-push, no tag movement. The excluded-commit ledger disposes all 80 abandoned local-`main` commits with tree- and requirement-level supersession proofs (never `git cherry`), and the rollback point was proved by execution in a fresh scratch clone. Superseded PR #44 closed unmerged.
- **Exact-SHA release gate proof (231).** 19 declared lanes recorded under a closed `proved`/`failed`/`skipped`/`advisory`/`non_run` lexicon with **no aggregate green/passing boolean by design** — 11 proved, 1 real failure, 1 advisory, 6 non-run each with a named reason — backed by a real `workflow_dispatch` run (`35100620086`) recorded with its actual `conclusion: failure`. Every former ship window re-derived and disposed as fixed or explicitly waived.
- **Bounded hygiene & release handoff (232).** A shared realpath-resolved module-boundary guard (`isMainModule`) migrated across the `scripts/ci` cohort with its self-tests merge-blocking; the window-disposition renderer's fall-through if-chain replaced by a total, fail-closed `(disposition, state)` pair map so a failing lane can no longer be laundered as ship-safe; all 24 live untracked paths, worktrees, debug sessions, and remote branches classified with the no-deletion decision encoded as an unrepresentable schema constraint; a live Release Please readiness proof (1.5.1 → 1.6.0 lockstep across all three packages, 7 planned updates, zero truncation); and PR #45 written against a machine-checkable PR-body contract.

**Delivered:** A reviewable, provenance-backed, per-lane-proved v1.62 release candidate with reproducible repository truth and recoverable state — reconciled without rewriting one byte of published history.

**Not delivered, by design:** a *green* candidate. Phase 231's charter was to prove releasability from honest evidence, not to achieve it. The frozen candidate SHA is red on `docs-contracts-shift-left`, `release-gate` (Floor, Primary, Primary+OpenTelemetry), and `phase18-tax-gate`. Fixes exist on the milestone line but landing them in the frozen candidate would require a ref rewrite that invariant D-47 forbids. **Path forward:** push the phase-close commits, re-run CI at the new head, confirm the gates, merge PR #45, then run Release Please.

**Verification:** Override closeout. All 4 phases `passed` with `behavior_unverified: 0` and `gaps: []`; three carry re-verification stamps after shared covered files moved under later phases (229 re-ran 61 assertions across 5 suites, 230 re-ran 51 across 4, 231 re-ran 135 across 10 plus four strict fixture runs). Milestone audit status `tech_debt`: 14/14 requirements, 4/4 phases, 5/5 integration seams, 1/1 E2E flow, **0 blockers**, 0 orphaned requirements. Anti-pattern scan clean.

**Known verification overrides:** 1 (see STATE.md Deferred Items) — dormant **SEED-008** (`mailglass ~> 1.0` caps every downstream consumer at 1.x), acknowledged and deferred.

### Known Gaps / Carried Debt

- Candidate SHA red on its own merge-blocking cohort (above). The entire distance between this milestone and an actual release.
- **Snapshot records bound to mutable state**, twice: 230 pinned a disposition to a branch *name* instead of a 40-hex object (the re-cut moved it); 231 asserted an exact 1:1 join against an *append-only* ledger (232 appended rows 11-14). Neither invalidates a behavior; both belong in next-milestone conventions.
- **PR-body drift on PR #45**, twice from one root cause — a committed file asserting byte-equality with a remote surface the commit cannot update. Fix structurally (`gh pr edit --body-file` after push, or restate head-relative), not a third patch.
- ~~`adopter-app` in public refs~~ — **closed 2026-09-18.** It named one of the maintainer's own downstream apps, not a third-party client; the branch is already deleted from origin and nothing reached shipped code or any published package. No decision was pending.
- **`231-REVIEW.md` debt:** WR-01 (`--expected-repository` accepted but never checked), WR-02 (`--require-event-class`/`--require-exit-codes` vacuously pass on zero run-kind records), WR-03 (`OUT_OF_COHORT_LANES` hand-maintained with no live drift check).
- **Nyquist coverage partial:** 229 genuine PARTIAL, 230 MISSING, 231/232 `draft` (never reconciled, so their `nyquist_compliant: false` is not authoritative). Discovery only; nothing auto-run.
- **Pre-existing, unowned:** `.github/workflows/ci.yml:611` matches archived phase 190's PRE-ARCHIVE path, so that relevance-gate alternation has quietly stopped firing.

**Stats:** 291 files changed, +62,618/-585 across 400 commits; 2026-09-13 → 2026-09-18.

**Archives:** [`milestones/v1.62-ROADMAP.md`](milestones/v1.62-ROADMAP.md), [`milestones/v1.62-REQUIREMENTS.md`](milestones/v1.62-REQUIREMENTS.md), [`milestones/v1.62-MILESTONE-AUDIT.md`](milestones/v1.62-MILESTONE-AUDIT.md), [`milestones/v1.62-phases/`](milestones/v1.62-phases/).

---

## v1.61 CI Evidence & Critical-Path Hardening (Shipped: 2026-09-12)

**Phases completed:** 4 phases, 30 plans, 29 tasks

**Key accomplishments:**

- Two privacy-safe CI incident records now route maintainers to exact repro commands, while webhook ingest tests prove only event-owned persistence facts.
- Page 191 now reports five bounded viewport traversals without losing its 210 browser checks, and Phase 192 evidence uploads point to real archived outputs that fail closed when absent.
- Two repaired CI incidents now close on a fresh, SHA-bound Actions run with three required release cells and the required Admin guardrail green, while Sigra remains visibly advisory.
- Existing CI jobs now finalize redacted Stripe proof and host-setup evidence on every outcome, with literal maintainer triage that preserves the required Fake and release-proof boundaries.
- Full-CI non_run push and pull-request histories now form truthful timing cohorts, and both proof paths reject calendar-impossible UTC timestamps before arithmetic.
- Per-run release-to-latest-Playwright percentile derivation is deterministic and tested; live recollection moved to Plan 226-12 because direct Actions history invalidated the exact-fingerprint readiness assumption.
- A privacy-safe 90-day Actions snapshot now measures 20 compatible release-to-Playwright paths at p50 2083s and p95 2602s, while exposing eight workflow-fingerprint strata instead of hiding topology evolution.
- Baseline evidence now refuses missing proof/topology input, while the host gate preserves literal setup failures and reports only an honest aggregate fallback.
- Current GitHub Actions display names now flow into baseline DAG timing, while newly proved provider records immediately render fresh from their own trusted completion.
- Fail-closed comparable-run CI admission plus a fact-backed, owner-first Postgres readiness failure path.
- Historical workflow topology is bound to immutable head-SHA sources, with a freshly authenticated, byte-reproducible 20-path CI baseline (p50 2083s, p95 2602s, confirmed).
- CI baseline evidence now requires an independently supplied repository context, preventing foreign Actions links from becoming Markdown evidence.
- Exact host-prerequisite rollback is applied and locally preserved; the exhausted restoration proof remains unverified after the live suite failed at application boot.
- A zero-consumption v3 authority and exact-SHA one-edge host-integration candidate, proven locally with detached-worktree, CI-compatible checks and no remote effects.
- A live-verified, exact-three critical-path cohort reduced the frozen median to 1125 seconds while retaining every required proof vector, exclusion, and closed authority record.
- Trimmed Stripe webhook signing configuration now crosses the live CI job into fail-closed runtime boot, backed by exhaustive offline evidence mutations and a one-attempt pre-authorization record.

**Delivered:** Trustworthy required-lane incident classification, a privacy-safe repository-bound CI baseline, explicit provider proof semantics, a kept one-edge critical-path improvement, and a repaired live Stripe boot/fidelity path.

**Verification:** Verified closeout with 4/4 phases passed, 10/10 requirements complete, Phase 227 automated UAT 7/7, Phase 228 automated UAT 6/6, and zero open or acknowledged audit artifacts. The recurring Stripe provider lane proved 2/2 selected contracts with 0 skipped in run `34731755425`.

**Stats:** 204 files changed across 29 tasks in 30 plans; 2026-08-08 → 2026-09-12. The retained candidate reduced the frozen CI median from 2,083 seconds to 1,125 seconds.

**Archives:** [`milestones/v1.61-ROADMAP.md`](milestones/v1.61-ROADMAP.md), [`milestones/v1.61-REQUIREMENTS.md`](milestones/v1.61-REQUIREMENTS.md), [`milestones/v1.61-MILESTONE-AUDIT.md`](milestones/v1.61-MILESTONE-AUDIT.md), [`milestones/v1.61-phases/`](milestones/v1.61-phases/).

**What's next:** No active milestone. Resume with `$gsd-new-milestone` only when the stable-core intake rule is met.

---

## v1.60 First-Adopter iOS Bridge & Proof (Override closeout: 2026-08-08)

**Closeout type:** Override closeout — Phases 223–224 are verified; Phases 225–226 and HOST-01..03/READY-01..02 are deferred. This archive does not claim StoreKit, full first-adopter integration, or physical-device runtime proof.

**Phases completed:** 2 phases, 14 plans, 13 tasks

**Key accomplishments:**

- A standalone SwiftPM core verifies canonical ES256 proofs, persists only authenticated cache envelopes, and exposes the locked four-state offline result facade.
- 1. [Rule 3 - Blocking] Added a minimal tracer conformance test target
- Authenticated prepared transactions now retain and recover the exact prior offline envelope across late replacement and rollback durability failures, with fresh-process and concurrent-admission evidence.
- The offline client now durably rejects clock rollback after a later verified observation and fails oversized or overly nested compact proofs at the existing bounded invalid state.
- Immutable Crosswake source pin and one typed, zero-field entitlement-refresh tracer guarded by exact manifest and host-registration versions.
- Four literal Accrue host commands, validated before installation and terminalized once against the captured Crosswake route epoch.
- Pinned Crosswake host commands now turn delegate exceptions into one opaque, route-epoch-bound denial and verify the complete native suite at revision `57e03b61`.
- Sanitized, exact-revision Crosswake bridge compile/unit evidence with a combined integrity gate, while every runtime capability remains feasibility-blocked.
- Host-command dispatch now requires trusted page-world, main-frame, exact-origin WebKit metadata before body decoding, with immutable evidence pinned to Crosswake `fc5e399f`.
- Focused Crosswake evidence now accepts only the reviewed target and starts `HostCommandAdmissionTests` through fixed literal SwiftPM argv.
- Atomic epoch-scoped host-command replay protection and mandatory descriptor validation, re-pinned to reviewed Crosswake revision `789175f2`.

**Known gaps:** HOST-01..03 (host-local StoreKit adapter and StoreKit Test) and READY-01..02 (public truth, warning cleanup, and delivery smoke) were not implemented. They require a new milestone scope before work resumes.

---

## v1.59 Account-Scoped Multi-Rail & Offline Entitlements (Shipped: 2026-08-05)

**Phases completed:** 8 phases, 77 plans, 66 tasks

**Key accomplishments:**

- A standalone Swift client boundary now records every required evidence lane and fails closed to `feasibility_blocked` until Crosswake and physical-device proof exist.
- A single v1.59 authority entry point now locks policy precedence, preserves claim history, and mechanically rejects malformed watchlist governance.
- A versioned, privacy-safe entitlement decision corpus now deterministically drives maintainer Markdown, language-neutral JSON, exhaustive validation, and property evidence without becoming runtime logic.
- Typed, ordered entitlement-source inspection with actionable Apple management guidance and CI-enforced processor separation.
- Pinned ES256 offline-entitlement vectors now execute real Elixir and Swift verification, high-water denial handling, and atomic cache-fault assertions.
- Closed D-07 decision-case validation and generated conformance transitions without introducing a production entitlement reducer.
- Canonical v1.59 decision-table semantics and Elixir corpus validation now reject lease/continuity confusion and every tested metadata drift before vector observations run.
- Swift now rejects every tested deviation from the generated offline corpus and canonical decision cases before running its JWS/cache oracle, while retaining the existing feasibility-blocked boundary.
- HMAC-authenticated entitlement cache envelopes preserve denial high-water across process restarts under per-path advisory locking.
- One shared proof-replacement order keeps same-revision signed denials authoritative across public high-water, authenticated persistence, and reconnect-style restarts.
- Signed denial state can no longer be overwritten by a no-key process, and report evidence can no longer turn unavailable Crosswake lanes into false proof.
- Crosswake feasibility is now fail-closed for all caller-controlled data, with proven reserved for the checked-in report validator's evidence-root-aware checks.
- The Crosswake validator now authenticates the checked-in capability report location before it trusts report bytes or evidence, so a complete temporary proof tree cannot manufacture `.proven`.
- Validated Stripe-plus-Apple rail configuration with rail-qualified product lookup and durable, owner-stable PostgreSQL entitlement accounts.
- Rail-qualified catalog normalization now preserves processor-only hosts while making explicit Stripe/Apple mappings collision-safe and deterministic.
- Deterministic multi-rail persistence fixtures, opt-in generated host configuration, and executable Apple observer boundaries.
- 1. [Rule 1 - Bug] Corrected a test helper’s atom/string constraint-name comparison.
- Fail-closed LocalMap/canonical authority lane with durable clean-window evidence, rollback-only authority state, privacy-safe telemetry, and idempotent mapped Stripe backfill.
- The candidate `app_store_server_library` was rejected, locking Plan 218-03 to an Accrue-owned private verifier with no additional verifier dependency.
- Private, pure Apple ES256 verifier with pinned OTP certificate-path validation, independent nested evidence checks, bounded facts, and no new dependency.
- Authorized, row-locked Apple lineage repair with durable terminal quarantine and twelve-attempt retry exhaustion.
- Durable Apple reconciliation checkpoints with replay-safe Oban wakeups and final-page-only history completion.
- Complete scoped Apple lifecycle ordering with durable bounds that prevents delayed evidence from resurrecting retracted access.
- 1. [Rule 2 - Missing critical functionality] Added account-independent notification intake to the existing intake transaction boundary.
- Bounded Apple host reconciliation, explicit policy deferrals, exact management guidance, and Stripe-lifecycle isolation proof.
- Host-scheduled, row-locked Apple reconciliation repairs missed notifications without making Oban or timers entitlement authority.
- Fail-closed Apple expiry admission and normalization, opaque repair coverage, and real valid plus hostile ES256 Apple-purpose chain verification.
- Apple JWS validation now resolves bounded certificate time per verification policy, checks every pinned root, and restricts historical signed-date verification to delayed reconciliation.
- Verified unmapped Apple history now reaches the existing durable quarantine path, allowing later terminal facts to remove stale Apple access without retrying the scan.
- Production App Store Notifications V2 now authenticate outer envelopes, validate signed `data` claims, and independently verify nested evidence before one durable repair wakeup is acknowledged.
- Apple Notifications V2 now requires exact cached request bytes before any admission, while deterministic byte-level ES256 corruption proves every JWS boundary closes before entitlement authority.
- Scheduled Apple repair now locks a local lineage for durable work while using only its stored original transaction identifier in Apple status and history URLs.
- Strict v1.59 ES256 compact-proof verification with public-only JWKS rendering and host-retained signing custody.
- Four-state offline proof classification with signed-boundary enforcement, continuity-only stale access, and typed learner guidance.
- PostgreSQL-backed public P-256 device registration with hashed one-time challenges, issuance ordering metadata, and row-locked proof-of-possession.
- Versioned synthetic scenario corpus with closed evidence lanes, strict Elixir loading, Phoenix-host consumption, and Swift feasibility-truth checks.
- A closed account diagnostic projection with host-authorized, accessible job-and-next-action rendering.
- Host-authorized, lock-safe entitlement repairs with immutable operator audit records and a confirmed reference-host key-rotation guidance control.
- Fixture-derived v1.59 capability limits matrix with deterministic Mix checks and a merge-blocking public-contract drift gate.
- First-adopter recipe, bounded incident runbooks, and a v1.59 release guide that preserve generated facts and honest Crosswake evidence lanes.
- One v1.59 merge gate now composes generated evidence, adopter guidance, release procedures, and adversarial documentation checks without competing with fixture authority.
- 1. [Rule 1 - Contract bug] Require action contracts only in the deterministic lane
- 1. [Rule 3 - Blocking verification] Formatted Plan 11 and superseding action-contract sources.
- A host-authorized Offline.replace_device/3 operation atomically replaces or revokes a device, proves replacement possession, records one bounded audit event, and is exercised by the shared v1 action-contract corpus.
- 1. [Rule 1 - Contract mismatch] Normalized the fixture's expansion label to the production action vocabulary
- A real signed reconnect now settles durable admission and issuance before its opaque proof is verified for complete cache replacement.
- Device replacement now runs through the shipped public facade with fresh durable evidence, while key rotation proves finite issuance-backed JWKS retention without exposing proof or private-key material.
- Fixture-declared reconnect interruption now resumes the same signed durable authority to one verified cache replacement without exposing proof material.
- All 27 deterministic scenario actions now traverse their declared production family through one aggregate proof and one credential-free release command.
- Lifecycle, read, and signed-offline fixtures now compare every closed transition leaf against independently collected production facts.
- Every declared transition leaf now has a production-derived comparison and unchanged-observation mutation proof across the 27 deterministic actions.
- A concise first-adopter evidence map now distinguishes reusable Accrue contract proof from Crosswake runtime proof and Alpha's external production integration.
- Recorded the approved wrapper-forward route composition and production-only immutable Apple verifier contract that unblock the reference-host ingress tracer.
- A host-owned `/webhooks/apple` route now preserves exact request bytes through Accrue verification, PostgreSQL intake, and reconciliation wakeup before acknowledging delivery.
- The reference host now applies bounded local direct-peer backpressure and proves its Apple ingress contract across response, durability, concurrency, and privacy boundaries.
- The reference host now schedules Apple reconciliation additively and proves that durable ingress wakeups flow into the existing, production-configured repair path.
- Production-only Apple notification ingress guidance and a merge-blocking Fake-backed host verifier contract.
- Apple product maps now resolve only configured entitlement plans, while the local rate backstop safely resolves a client peer across an explicit trusted edge.

---

## v1.58 lattice_stripe 2.x Bump & Stripe-Native Entitlements Sync (Shipped: 2026-07-31)

**Delivered:** Upgraded every resolving package to `lattice_stripe ~> 2.0` and shipped an opt-in, client-backed Stripe entitlement sync whose output remains advisory-only while becoming visible in existing operator diagnostics.

**Phases completed:** 212-214.2 (5 phases, 17 plans, 33 tasks)

**Key accomplishments:**

- Bumped the sole dependency pin from `~> 1.1` to `~> 2.0`; all four lockfiles resolve 2.1.0 and their configured compile/test/Credo/Dialyzer/coverage/audit gates remained green.
- Added a client-backed advisory refresh path, optional Stripe processor callback, Fake-backed deterministic coverage, shared pull/webhook reconciler, monotonic ordering, and an explicitly host-owned refresh worker.
- Preserved the local plan→feature map as the only grant authority, with contradictory-cache grant-invariance tests and a static isolation gate covering resolver and Guard surfaces.
- Surfaced persisted advisory observations through the existing core diagnostic and admin customer detail, with independent failure containment and executable desktop/mobile/accessibility UAT.
- Reconciled package docs, JTBD/support/adoption mirrors, changelogs, `@since` metadata, writer provenance, pagination truth, and Release Please candidate contracts.
- Closed all audit blockers: 11/11 requirements, five verified phases, 10/11 integration connections, and 5/5 end-to-end flows; the remaining items are documented non-blocking tech debt.

**Stats:**

- 150 files changed across the milestone git range
- 5 phases, 17 plans, 33 tasks
- 2 calendar days (2026-07-30 → 2026-07-31)
- Git range: `66b055d9` → archive commits for v1.58

**Known technical debt:** Processor capability discovery does not advertise the implemented callback; non-Stripe rows are not rejected before refresh I/O; malformed worker arguments retry rather than cancel; the worker has no production enqueuer; Phase 214.2 validation metadata remains `ready` rather than authoritative `validated`. None is a requirement, integration-flow, or grant-boundary blocker. See the audit archive.

**Archives:** [`milestones/v1.58-ROADMAP.md`](milestones/v1.58-ROADMAP.md), [`milestones/v1.58-REQUIREMENTS.md`](milestones/v1.58-REQUIREMENTS.md), [`milestones/v1.58-MILESTONE-AUDIT.md`](milestones/v1.58-MILESTONE-AUDIT.md), [`milestones/v1.58-phases/`](milestones/v1.58-phases/).

**What's next:** Review and formally open queued v1.59 Account-Scoped Multi-Rail & Offline Entitlements with `$gsd-new-milestone`.

---

## v1.57 Admin Operator Control Plane (Shipped: 2026-07-30)

**Phases completed:** 3 phases, 10 plans, 19 tasks

**Key accomplishments:**

- Captured a confirmed-green 12/12 Elixir test run plus an 8-PNG (+8 bbox.json) light/dark/desktop/mobile visual baseline for Subscriptions list + Subscription-detail, preserved outside git, before any markup edit lands.
- Rebuilt `subscriptions_live.ex`'s PageHeader spine and list cells onto the canonical Invoices/Customers shape — one StatusBadge verdict, one primary CTA, a 4-stat unwrapped StatStrip, and zero bespoke worklist bands or in-cell action buttons — with COMP-01 resolved inline (no new component file).
- Proved the phase's namesake shared-CSS-coordination risk held via a 6-point grep-gate + PNG re-capture, migrated all 12 tests in `subscriptions_live_test.exs` to the post-reign template (still 12/12 green), and rebuilt/committed both generated artifacts — extending the `export_copy_strings` allowlist so it actually captures the 6 new Subscriptions copy strings instead of silently no-op'ing.
- All named phase-210 gates green on the reigned Home DOM — unit + phase194 + phase199 + axe — via an attention-rail forced-focus-ring restore, an axe-clean StatStrip `<dl>` restructure (stretched-link inside `<dd>`), and migration of the stale ratchet guards unmasked along the way; the only remaining red is the 2 explicitly-deferred dark-mode contrast items.
- Hand-recomposed `storybook.css` off the post-retirement `accrue_admin.css` bundle (SHA256-verified embed), then proved via the orphan guard that all 97 REIGN-04 target selectors are cleanly retired from `app.css` with zero live-class over-deletion — early smoke gate green (mix compile + 17 storybook unit tests, 0 failures).
- Phase 211 certified closed: the one dangling ratchet selector (D-03) fixed to the live `[data-ax-zone='attention-rail']`, the full accrue_admin unit suite (514/0) + e2e suite (200 passed/0 failed) + storybook gate green with zero regressions, no core/nav scope breach, and a human-confirmed unbroken subscription detail page across both themes.

**Verification:** 11/11 requirements complete; milestone audit `passed` with 3/3 phase verifications, 11/11 requirements clean, 5/5 integration checks, 5/5 flows, zero blockers. UAT auto-closed with **zero human checkpoints** — the two former visual checkpoints replaced by a deterministic Playwright `toHaveScreenshot` pixel-diff gate (4 admin surfaces × light/dark, blocking in browser-uat; quick-260729-rjo, PRs #35/#36/#37). Closeout type: `override_closeout` — known verification overrides: 1 (see STATE.md Deferred Items — quick-task 260719-fz6, absorbed into the Phase 210 Home reign).

**Archives:** [`milestones/v1.57-ROADMAP.md`](milestones/v1.57-ROADMAP.md), [`milestones/v1.57-REQUIREMENTS.md`](milestones/v1.57-REQUIREMENTS.md), [`milestones/v1.57-MILESTONE-AUDIT.md`](milestones/v1.57-MILESTONE-AUDIT.md), [`milestones/v1.57-phases/`](milestones/v1.57-phases/). Planning git tag `v1.57`.

---

## v1.55 OSS Quality Evaluation & Hardening Roadmap (Shipped: 2026-07-03)

**Phases completed:** 4 phases, 4 plans, 9 tasks

**Key accomplishments:**

- Evidence-backed release-readiness audit with ranked quality risks, top-five deep dives, journey sections, assumption labels, and Phase 204-ready hardening candidates.
- Static-first CI/CD audit with a partial GitHub run snapshot, explicit metrics-needed gaps, and Phase 204-ready hardening rows.
- Accepted ADR locking `billing` as the default Accrue-owned Postgres schema, preserving explicit `public`, rejecting a default `accrue` rename, and handing rankable schema-prefix hardening checks to Phase 204.
- Ranked the top 10 follow-up hardening items into milestone-sized implementation slices with impact, effort, risk-reduction, done criteria, explicit deferrals, and no implication that implementation happened in v1.55.

**Verification:** 18/18 requirements complete; milestone audit passed with 4/4 phase verifications, 18/18 requirements clean by 3-source audit, 8/8 integration checks, 6/6 audit-only flows, zero blockers, and Nyquist-compliant validation metadata.

**Archives:** [`milestones/v1.55-ROADMAP.md`](milestones/v1.55-ROADMAP.md), [`milestones/v1.55-REQUIREMENTS.md`](milestones/v1.55-REQUIREMENTS.md), [`milestones/v1.55-MILESTONE-AUDIT.md`](milestones/v1.55-MILESTONE-AUDIT.md), [`milestones/v1.55-phases/`](milestones/v1.55-phases/). Planning git tag `v1.55`.

---

## v1.56 Admin UI Ratchet: Automated Adversarial Design Evaluation (PARKED: 2026-07-19)

**Status:** PARKED mid-flight (not shipped) to open v1.57 (SEED-004 admin redesign). Phases 205–207 SHIPPED; Phase 208 (prove-convergence + ACCEPT) was 3/5 done with 208-04/05 remaining — both maintainer-gated and **non-converging: the ratchet kept surfacing information-architecture findings, which is exactly the work v1.57/SEED-004 now takes on.** Parking is the right call, not abandonment.

**Preserved (do NOT delete):** the forward-only ratchet ledger + frozen baseline live in `accrue_admin/e2e/ratchet/` (untouched); the harness (`ratchet-propose/verify/digest.mjs`, `mix accrue_admin.ui.{round,fix}`) remains functional. Per its own design, the ratchet becomes the tool that **re-locks** the v1.57 redesign once it lands (refresh design-lens rubric + persona exemplars + re-freeze baseline). The 23 round-99 confirmed IA findings are carried into v1.57 as M1 input at `research/admin-ratchet-round99-confirmed-findings.json`.

**Archives:** [`milestones/v1.56-ROADMAP.md`](milestones/v1.56-ROADMAP.md), [`milestones/v1.56-REQUIREMENTS.md`](milestones/v1.56-REQUIREMENTS.md), [`milestones/v1.56-phases/`](milestones/v1.56-phases/) (phases 205–208). To resume v1.56 later: restore from the archive and run `/gsd-execute-phase 208`.

---

## v1.35 : Dual-Provider Supportability Closure (Backfilled: 2026-07-01)

**Note:** Synthesized from archive snapshot by `/gsd-health --backfill`. Original completion date unknown.

---

## v1.54 Admin UI Page-Level Streamlining & Storybook (Shipped: 2026-07-01; archived 2026-07-01)

**Delivered:** Page-level excellence for the already-shipped `accrue_admin` operator UI: archetype specs, gold-standard overview/list/detail exemplars, pattern propagation across all pages, canonical overlay correctness, dev/test-only PhoenixStorybook, and a zero-regression page-flow sign-off.

**Phases completed:** 8 phases (193–200), 59 plans, 97 tasks

**Key accomplishments:**

- Locked SPEC-OVERVIEW, SPEC-LIST, and SPEC-DETAIL as design contracts, extended the forward-only baseline to page-flow cells, and stood up PhoenixStorybook as a dev/test-only design lab with no adopter runtime leak.
- Built three gold-standard exemplars: Dashboard/Recovery overview, Subscription detail object-detail, and Subscriptions list plus the shared `PageHeader` slot contract.
- Propagated LIST and DETAIL/analytics patterns across the admin surface, replacing page-level inconsistency with summary-first, task-oriented compositions and state-specific copy.
- Routed overlays through the canonical primitive and verified scroll lock, inert background, focus trap/restore, drawer geometry, floating bounds, theme persistence, and transformed-ancestor safety.
- Completed deterministic multi-step/edge fixture stress plus brand-voice microcopy, including contextual action labels and first-run vs filtered empty states.
- Closed Phase 200 with a 30,348-cell union scorecard, zero regressions, Storybook coverage/theming, axe/no-FOUC/reduced-motion/CI guardrails, adversarial judge findings, and maintainer ACCEPT sign-off.

**Verification:** 23/23 requirements complete; milestone audit passed with 8/8 phase verifications, 23/23 implementation-verified requirements, 8/8 E2E flows, zero blockers, and one accepted out-of-scope deferral (TOOL-02 pixel-diff visual regression). Audit close also aligned the Webhooks queue-empty copy with the centralized list contract.

**Known deferred items at close (10):** 7 stale quick tasks and 3 pending todos acknowledged as carryover/future-roadmap items; none v1.54-blocking. See STATE.md Deferred Items.

**Archives:** [`milestones/v1.54-ROADMAP.md`](milestones/v1.54-ROADMAP.md), [`milestones/v1.54-REQUIREMENTS.md`](milestones/v1.54-REQUIREMENTS.md), [`milestones/v1.54-MILESTONE-AUDIT.md`](milestones/v1.54-MILESTONE-AUDIT.md), [`milestones/v1.54-phases/`](milestones/v1.54-phases/). Planning git tag `v1.54`.

---

## v1.53 Admin UI Design-System Hardening (Shipped: 2026-06-20; archived 2026-06-20)

**Phases completed:** 6 phases (187–192), 39 plans, 68 tasks. Quality / interaction-correctness / design-system investment in the already-shipped `accrue_admin` operator UI — **not** a broad feature milestone (no new billing primitives, no breaking API/route changes, no Tailwind migration). Took the admin UI from *considered* (v1.51) to *interaction-correct and component-systematic* via a fractal audit (foundations → primitives → groups → pages → flows) locked behind an idempotent only-forward verification loop.

**Key accomplishments:**

- **Audit & baseline (187):** Refreshed the v1.51 rubric to 12 dimensions (added interaction-integrity, layer/z-index, microcopy) and built a manifest-driven baseline pipeline — 50 audited surfaces, **21,276 scored cells**, an **800-row AX187 severity-ranked defect ledger** with owner-phase routing, trace-backed live-interaction probes, and a checksum-backed evidence manifest as the only-forward reference point.
- **Foundations hardening (188):** Resolved the inert Tailwind config to one package-local styling SSOT; introduced composed `ax-*` typography role bundles + a reading-measure consumer; formalized a tokenized z-index/layer scale (base→sticky→dropdown→popover→drawer→modal→toast) with no ad-hoc literals; closed motion-token gaps with `prefers-reduced-motion`; and made every semantic role (focus rings, scrollbars, disabled states) contrast-correct in light and dark — all root-level, enforced by static guards + negative fixtures.
- **Primitive & form components + lab (189):** Extended the `/dev/components` kitchen into a registry-driven state-matrix gallery (14 families, 7-field schema, `data-ax-state`/`data-theme` cells) covering the full state matrix in both themes; added 8 new primitives (textarea, checkbox, radio, toggle, spinner, tooltip, empty-state, inline-id); and made component-root token fixes (focus ring, error/danger tokens, disabled/read-only, StatusBadge migration, axe duplicate-id fix) that propagate to every consuming page.
- **Group & meta-component cohesion (190):** Audited recurring component *groups* as units (page-header+actions+breadcrumbs, toolbar+search+filters, table+empty/loading/error/pagination, KPI+chart+table, detail-header+metadata, modal-confirm, drawer+form, tabs+subviews) from a canonical group-contract registry — responsive table→card degradation, consistent KPI cards, no box-prison nesting, de-emphasized pagination when empty.
- **Page/flow interaction pass + microcopy (191):** Walked every admin page against its persona/JTBD across all paths; fixed the Phase-187 behavioral defects (modal-behind-scrim, scroll traps, post-LiveView-patch focus loss, overlay z-index) with a package-local FocusTrap + regression coverage; added LiveView disconnected/reconnecting state with stale-action disabling; ran an on-brand microcopy pass (recoverable errors, object-named destructive confirmations, consistent domain vocabulary); and expanded idempotent `examples/accrue_host` seeds so every matrix cell is one-click reachable.
- **Idempotent verification & sign-off (192):** Re-ran the full audit and scored every cell with an adversarial multi-lens judge — **final scorecard ≥ Phase-187 baseline across all 21,276 cells with zero regressions**; wired the deterministic regression guardrails (interaction e2e, axe a11y, reduced-motion, component-lab coverage) into a merge-blocking CI job; and obtained explicit maintainer sign-off (ACCEPT), discharging v1.51's open photographic-sign-off tech-debt.

**Verification:** 33/33 requirements (VER-01, FND-01..06, CMP-01..05, GRP-01..04, IXN-01..05, PAGE-01..04, CPY-01..03, SEED-01..02, VER-02..04). All six phases have VERIFICATION reports; maintainer sign-off ACCEPT recorded for Phase 192.

**Milestone audit:** `v1.53-MILESTONE-AUDIT.md` initially `gaps_found` — all gaps were documentation/traceability reconciliation (missing 188/192 VERIFICATION.md, stale REQUIREMENTS.md checkboxes, draft 192-VALIDATION.md, ROADMAP markers), **closed inline at milestone close**. CI runs the deterministic guardrail boundary but not scorecard/sign-off regeneration — accepted as locally-reproducible closeout evidence.

**Known deferred items at close (9, all benign carryover):** 7 stale quick-tasks (already-shipped v1.49/v1.50 Docker DX + historical), 2 pending todos (brandbook favicon, future white-label portal design-system). None v1.53-scoped — see STATE.md Deferred Items. Standing tooling deferrals: TOOL-01 (PhoenixStorybook), TOOL-02 (pixel-diff VR), TOOL-03 (tokens.css distributable).

**Archives:** [`milestones/v1.53-ROADMAP.md`](milestones/v1.53-ROADMAP.md), [`milestones/v1.53-REQUIREMENTS.md`](milestones/v1.53-REQUIREMENTS.md), [`milestones/v1.53-MILESTONE-AUDIT.md`](milestones/v1.53-MILESTONE-AUDIT.md). Phase trees remain in `.planning/phases/187-*..192-*`. Planning git tag `v1.53`.

---

## v1.52 Brand System (Shipped: 2026-06-14; archived 2026-06-14)

**Phases completed:** 7 phases (180–186), 29 plans. Brand/DX investment in adopter-facing presentation surfaces — **not** a broad feature milestone (no new billing primitives).

**Key accomplishments:**

- Pressure-tested the brand book seed through a 14-section critical audit (KEEP/TIGHTEN/REWORK/ADD/REMOVE verdicts, each with a cited justification), then locked a ratified `BRAND-DNA.md` + binding logo brief at an explicit maintainer checkpoint.
- Built a reproducible opentype.js SVG logo harness emitting exact Geist outlines with 6 automated pre-gate lints (no-rect-background, lockup gap ratio, 16px legibility, monochrome-derivable, no-subtitle), then ran a user-judged tournament — 16 round-1 candidates across 4 directions → locked winner **R2-7** (two-tone stepped mark: 3 charcoal steps + 1 Moss green `#5E9E84` top step) via a monotonic `TOURNAMENT.md` ledger.
- Mechanically derived the full production logo system at `brandbook/logo/` (21 committed files: lockups, wordmark, mark, monochrome, favicon SVG/.ico/PNG, social card, with-subtitle variant, clearspace spec) — all outlined paths, svgo-optimized, with `<title>`/`<desc>` metadata and documented OFL/Geist provenance.
- Shipped `brandbook/tokens/` (raw palette, semantic roles, type/spacing/radius/focus/state) with an automated parity check against the admin `ax-*` SSOT (zero admin code changes), plus palette/typography/spacing specimens.
- Authored a committed voice system + ready-to-paste copy blocks for every adopter-facing surface (GitHub, Hex.pm, HexDocs, README hero, landing sections, release-note templates, microcopy), reviewed in one batch.
- Assembled it all into a self-contained, file://-openable `brandbook/index.html` (inline CSS/SVG, no build step, no JS frameworks) that passes the Phase-180 quality-gate checklist within the ≤2 MB budget (git-tracked weight ~656K).

**Verification:** 14/14 requirements (AUD-01..03, LOGO-01..04, TOK-01..03, COPY-01..02, BOOK-01..02). All human checkpoints passed (180 ratification, 181 winner pick, 182 lock, 183 derivative eyeball, 185 copy review, 186 final UAT).

**Known deferred items at close (8, all benign):** 6 completed quick-tasks flagged "missing" by the artifact scanner (work done, logged in STATE.md); Phase 182 UAT/verification trackers left `partial`/`human_needed` (both items de facto satisfied by the user's R2-7 lock + transitively confirmed by 183/186 checkpoints); plus 4 advisory harness warnings and a cosmetic POS-01/02/03 traceability gap (POS rows are standing requirements, all checked). No milestone audit (`v1.52-MILESTONE-AUDIT.md`) was produced — maintainer accepted the de-facto-complete state and skipped the formal audit gate.

**Archives:** [`milestones/v1.52-ROADMAP.md`](milestones/v1.52-ROADMAP.md), [`milestones/v1.52-REQUIREMENTS.md`](milestones/v1.52-REQUIREMENTS.md). Phase trees remain in `.planning/phases/180-*..186-*`. Planning git tag `v1.52`.

---

## v1.51 Admin UI: Depth Pass (Shipped: 2026-06-04; archived 2026-06-04)

**Phases completed:** 6 phases (174–179), 33 plans. Quality / operator-DX depth pass on the already-shipped `accrue_admin` surface — **not** a broad feature milestone (no new billing primitives). *(Entry added retroactively 2026-06-14 — the v1.51 close archived its ROADMAP/REQUIREMENTS but did not write a MILESTONES.md entry.)*

**Key accomplishments:**

- Closed design-system token gaps (line-height, letter-spacing, breakpoint, transition-bundle, reading-measure tokens) and killed the remaining token bypasses (DSY).
- Re-mapped information architecture from entity-shaped to job/persona-shaped: weighty Billing zone + recessed specialist rooms with attention badges, verb launchers, visible search, bidirectional threading, work-queue defaults, redirected route reshaping (IA).
- Lifted the under-iterated screen tail to a 10-dimension rubric baseline (≥2 on all dims, light/dark, desktop/mobile @360px) with documented before/after scores (SCR).
- Added restrained, token-based, reduced-motion-honoring motion to drawers, dropdowns, command palette, tabs, flash, and skeleton→content (MOT).
- Made every screen state reachable from seeded data on a single click-through (SEED) and proved it with a screenshot-driven visual-QA loop + axe sign-off (QA).

**Verification:** 22/22 requirements (DSY-01..03, IA-01..07, SCR-01..04, MOT-01..03, SEED-01..02, QA-01..03). Audit: `.planning/v1.51-MILESTONE-AUDIT.md` (`tech_debt` — photographic sign-off is a standing human/CI gate; code-level compliance 100%).

**Archives:** [`milestones/v1.51-ROADMAP.md`](milestones/v1.51-ROADMAP.md), [`milestones/v1.51-REQUIREMENTS.md`](milestones/v1.51-REQUIREMENTS.md), [`milestones/v1.51-MILESTONE-AUDIT.md`](milestones/v1.51-MILESTONE-AUDIT.md). Phase trees in `milestones/v1.51-phases/`. Planning git tag `v1.51`.

---

## v1.50 Admin UI Foundation (Shipped: 2026-06-02; archived 2026-06-03)

**Phases completed:** 7 phases (167–173). Built & merged to `main` via PR #32 (merge `da95c205`).

**Key accomplishments:**

- Tightened the `ax-*` design-token system (radii, shadows, spacing, `--ax-info`, money-state aliases) plus split duration/easing motion tokens with tiered reduced-motion — zero token bypasses remain.
- Gave the admin UI a distinct brand identity: self-hosted Geist display + body variable typefaces with tabular numerals, a heroicons inline-SVG system, and a favicon.
- Rebuilt the home as a uk.gov-style task-launcher start page (attention rail → launchers → demoted KPIs), regrouped nav (Billing / Recovery / Developer / Catalog / Connect), and made `Cmd-K` global search always-on.
- Threaded every detail screen with a shared "Related billing" component (no dead ends), path-aware breadcrumbs, and plain-language microcopy; refactored the 6 large detail screens onto shared `<.detail_section>` components.
- Enriched seed data so every screen expresses itself (fixing the host seed dunning-event bug), rebuilt the component kitchen, and ran a 10-dimension visual/UX rubric audit with desktop/mobile/dark screenshot coverage plus automated axe a11y.

**Verification:** 7/7 requirements (AUI-01..07). Evidence is merged PR #32 + the in-repo rubric/screenshot/axe harness (`accrue_admin/e2e/`) + main CI green on `30ff29f3` — see `milestones/v1.50-MILESTONE-AUDIT.md`.

**Known deferred/process gaps at close:** per-phase SUMMARY/VERIFICATION trees were not committed to `main` (v1.50 ran on the feature branch with the design source in `~/.claude/plans/`), so there is no `milestones/v1.50-phases/` archive; the formal audit was produced retroactively on 2026-06-03. Delivery is complete and live; these are archival-process gaps only.

**Archives:** [`milestones/v1.50-ROADMAP.md`](milestones/v1.50-ROADMAP.md), [`milestones/v1.50-REQUIREMENTS.md`](milestones/v1.50-REQUIREMENTS.md), [`milestones/v1.50-MILESTONE-AUDIT.md`](milestones/v1.50-MILESTONE-AUDIT.md). Planning git tag `v1.50`.

---

## v1.49 Realistic Demo App & Adoption Evidence (Shipped: 2026-06-02)

**Phases completed:** 4 phases, 10 plans, 10 tasks

**Key accomplishments:**

- Native Playwright shards, Docker boot smoke, and mandatory periodic Stripe parity now enforce E2E adoption evidence in CI
- Phoenix dev endpoint now binds through Docker Compose while native development remains loopback-only
- Docker-first host README flow now leads evaluators from localhost boot to Fake-backed billing inspection
- Host README proof depth now maps each command to its confidence level, with Start Here claims shift-left protected

---

## v1.48 Release Readiness + Stable Core Posture (Shipped: 2026-06-01)

**Phases completed:** 4 phases (159–162), 10 plans

**Key accomplishments:**

- Established and published the linked release line post-1.3.0 with unified changelog entries, version tags, and release notes across `accrue`, `accrue_admin`, and `accrue_portal`.
- Enforced a deterministic, single-artifact release gate spanning tests, documentation, Dialyzer, Credo, and adoption matrix contracts to assure stability.
- Explicitly positioned Accrue's stable-core / demand-driven strategy in all public READMEs and host integration paths to set clear adopter boundaries.
- Archived stale `.planning/research/` anchors (v1.17 items) and implemented explicit trigger bounds for dormant ecosystem seeds.
- Recorded a post-v1.48 broad-feature pause rule: new milestones only open on concrete, tracked failure or risk events.

---

## v1.47 ENT-10 Polish + Adopter-Proof Completeness (Shipped: 2026-05-31)

**Phases completed:** 5 phases, 5 plans, 11 tasks

**Key accomplishments:**

- Advisory entitlement cache writes now use a DB-level monotonic upsert guard with stale handling, accurate processor attribution, and livemode carry-forward.
- Stripe entitlement-summary fixtures can model absent `livemode` directly, and default metrics now expose the malformed/orphan entitlement-summary webhook signals.
- Fail-closed LiveView entitlement gating for unloaded organization billables, proven through the checked-in example host route.
- Example host metered usage proof now subscribes to the metered plan, clicks the visible LiveView action, and asserts the durable meter event value.
- Base host Oban config wiring is now validated directly for required cron workers and queues, with append-merge guidance anchored at the host crontab callsite.

---

## v1.46 (Shipped: 2026-05-30)

**Phases completed:** 3 phases, 8 plans, 9 tasks

**Key accomplishments:**

- Plan:
- Plan:
- All 8 malformed `@since` annotations across two packages fixed to canonical `@doc since: "1.3.0"` form, eliminating the compiler warning in dunning.ex and ExDoc junk text from rendered output
- accrue/accrue_admin/accrue_portal 1.3.0 published to Hex.pm; v1.46 Maintenance & Closure milestone shipped

---

## v1.45 Multi-channel Dunning (In-App Banners) (Shipped: 2026-05-29)

**Phases completed:** 2 phases (149–150)
**Timeline:** 2026-05-28 → 2026-05-29 (2 days)

**Delivered:** Shipped the `Accrue.Dunning.requires_attention?/1` API and the headless `<AccrueAdmin.Components.DunningBanner />` component to provide an idiomatic Phoenix LiveView way for host applications to display "Update your card" banners. Also documented integration steps in `guides/dunning.md` and proved adoption in the `examples/accrue_host` app.

**Milestone audit:** `passed` — definition of done **ACHIEVED**, 4/4 requirements satisfied, all 2 phases verified `passed`. See `.planning/v1.45-v1.45-MILESTONE-AUDIT.md`.

**Key accomplishments:**

- **Phase 149:** Shipped Dunning state API (`requires_attention?/1`) and headless banner component (`DunningBanner`).
- **Phase 150:** Documented In-App Banners in `guides/dunning.md` and wired adopter proof in `examples/accrue_host`.

---

## v1.44 Recovered-Revenue Dashboard Completion (Shipped: 2026-05-28)

**Phases completed:** 5 phases (144–148)
**Timeline:** 2026-05-27 → 2026-05-28 (2 days)

**Delivered:** The Recovered-Revenue dashboard in AccrueAdmin, visualizing the funnel query and at-risk table. This builds on the Phase 143 MRR snapshotting foundation. Includes cross-currency widening, recovery-rate API, time-window URL plumbing, and drill-down route. **BREAKING change DAN-07 included**, blocking post-v1.44 Hex publish until released.

**Milestone audit:** `passed` — definition of done **ACHIEVED**, 16/16 requirements satisfied, all 5 phases verified `passed`. See `.planning/v1.44-v1.44-MILESTONE-AUDIT.md`.

**Key accomplishments:**

- **Phase 144:** Funnel query + viz + campaign-anchor retrofit + money formatter polish (DAN-01, DAN-02, DAN-08, DAN-09, DAN-13).
- **Phase 145:** Time-window URL plumbing + window selector (DAN-10).
- **Phase 146:** At-risk query + at-risk table + last-failure enrichment (DAN-03, DAN-04, DAN-11).
- **Phase 147:** Per-subscription drill-down route + CampaignLive (DAN-05, DAN-12).
- **Phase 148:** Cross-currency widening + recovery-rate API + public docs + adopter-proof (DAN-06, DAN-07, DAN-14, DAN-15, DAN-16).

---

## v1.43 v1.43 (Shipped: 2026-05-27)

**Phases completed:** 1 phases, 2 plans, 0 tasks

**Key accomplishments:**

- Snapshotted MRR onto dunning lifecycle events and shipped the `Accrue.Analytics.Dunning` Ecto context that folds the `accrue_events` ledger into a flat recovered-vs-lost MRR map without adding new tables.
- Implemented the AccrueAdmin Recovery Live dashboard and routing to visualize the success of the Dunning Engine.

---

## v1.43 Linked Release 1.2.0 Truth (Shipped: 2026-05-27)

**Phases completed:** 3 phases (140–142)
**Timeline:** 2026-05-27 → 2026-05-27 (1 day)

**Delivered:** Closed the linked release-truth gap by locking the three-package contract for `accrue`, `accrue_admin`, and `accrue_portal`. Published the public `1.2.0` trio to Hex with canonical proof and verified post-publish doc mirrors. Concluded with the final friction inventory maintainer pass and planning closeout.

**Key accomplishments:**

- **Phase 140:** Locked the three-package release contract in release automation and runbooks.
- **Phase 141:** Shipped the `1.2.0` trio to Hex and passed the post-publish contract sweep.
- **Phase 142:** Performed planning-mirror alignment and the maintainer friction inventory pass.

---

## v1.42 Ad-hoc Invoices & Adopter Confidence (Shipped: 2026-05-27)

**Phases completed:** 5 phases (135–139)
**Timeline:** 2026-05-26 → 2026-05-27 (2 days)

**Delivered:** End-to-end adopter demos for checkout and metered usage, recovery wiring in the example host, fixes for entitlement cache robustness and fidelity, and full ad-hoc manual line item support on draft invoices via both API and Admin UI.

**Milestone audit:** `passed` — definition of done **ACHIEVED**, 7/7 requirements satisfied, all 5 phases verified `passed`. See `.planning/v1.42-v1.42-MILESTONE-AUDIT.md`.

**Key accomplishments:**

- **Phase 135:** Demonstrated metered usage and checkout facade in `examples/accrue_host`.
- **Phase 136:** Wired the `DetectExpiringCards` recovery cron in the example host.
- **Phase 137:** Resolved `Ecto.StaleEntryError` (WR-05) via race-safe upsert and fixed sync fidelity gaps (IN-01..04).
- **Phase 138:** Built the `Accrue.Billing` public API and processor extensions to manage manual ad-hoc line items on draft invoices.
- **Phase 139:** Shipped the admin UI in `accrue_admin` for operators to add and remove ad-hoc line items seamlessly.

---

## v1.41 Admin global search (native Postgres) (Shipped: 2026-05-26)

**Phases completed:** 2 phases (133–134)
**Timeline:** 2026-05-26 → 2026-05-26 (1 day)

**Delivered:** Ecto-native global search for Customers, Invoices, and Subscriptions in the admin UI using Postgres native text search (`pg_trgm`), approaching the Stripe Dashboard UX without adding a separate sidecar dependency.

**Milestone audit:** `passed` — definition of done **ACHIEVED**, 4/4 requirements satisfied, all 2 phases verified `passed`. See `.planning/v1.41-v1.41-MILESTONE-AUDIT.md`.

**Key accomplishments:**

- **Phase 133:** Implemented `Accrue.Billing.Search` module with `pg_trgm` similarity queries and added GIN indices for fast fuzzy-matching on core billing tables.
- **Phase 134:** Built the `AccrueAdmin.Components.GlobalSearch` LiveComponent and the `CommandPalette` JS hook, enabling `CMD+K` keyboard-first search navigation across the admin UI.

---

## v1.40 Dunning depth / notification journeys (Shipped: 2026-05-25)

**Phases completed:** 5 phases (128–132), 23 plans
**Timeline:** 2026-05-24 → 2026-05-25 (2 days)

**Delivered:** The headline JTBD — a multi-step configurable dunning journey (reminder → wait → escalate → final notice) with a customer recovery surface, admin visibility, and provider-honest + Fake-proven behavior, without new heavy dependencies. Included an optional, isolated Chimeway engine adapter and completed the v1.39 adopter-proof gap by demonstrating entitlements gating in `examples/accrue_host`.

**Milestone audit:** `passed` — definition of done **ACHIEVED**, 11/11 requirements satisfied, all 5 phases verified `passed`, cross-phase integration 10/10, all 3 E2E flows complete. See `.planning/v1.40-v1.40-MILESTONE-AUDIT.md`.

**Key accomplishments:**

- **Phase 128:** Delivered a durable Oban campaign engine for dunning cadences, solved the `:invoice_payment_failed` idempotency must-fix, and established cancel-on-recovery behavior.
- **Phase 129:** Built customer portal banner for recovery, admin dunning state components, and implemented comprehensive observability with dunning ledger events and a `recovered_vs_lost` counter.
- **Phase 130:** Updated `guides/dunning.md` for provider honesty, shipped deterministic Fake-lane merge-blocking proof, and wired the default campaign into `examples/accrue_host`.
- **Phase 131:** Standardized `Accrue.Dunning.Engine` behaviour, and shipped the off-by-default optional Chimeway engine adapter for multi-channel expansion.
- **Phase 132:** Implemented an entitlement-gated route/page in `examples/accrue_host` and proved the adopter-proof matrix rows for Entitlements.

**Next after ship:** `v1.40` complete; ready for `v1.41` roadmap or release process.

---

## v1.39 Entitlements / Plan-Gating (Shipped: 2026-05-24)

**Phases completed:** 5 phases (123–127), 21 plans, 53 tasks
**Timeline:** 2026-05-22 → 2026-05-24 (3 days) · 32 `feat` commits · 194 files changed (+31,759 / −252)
**Git range:** `4ad23a6` (milestone start) → `15b6709` (milestone audit)

**Delivered:** The headline JTBD — gate features and access on what a customer has paid for — first-party, local-first, fail-closed, with **no new tables and no Stripe dependency** on the core gate path, plus an isolated off-by-default Stripe-native advisory-sync overlay.

**Milestone audit:** `tech_debt` — definition of done **ACHIEVED**, 12/12 requirements satisfied, all 5 phases verified `passed`, cross-phase integration 9.5/10, all 3 E2E flows complete. Status `tech_debt` (not `passed`) only surfaces accumulated non-critical, non-fail-open review follow-ups + partial Nyquist coverage (123–125). See `.planning/v1.39-v1.39-MILESTONE-AUDIT.md`.

**Known deferred items at close:** 4 (see STATE.md → Deferred Items) — 2 stale pre-v1.39 quick tasks, the Phase 127 advisory-cache follow-up todo, and the dormant SEED-002 ecosystem-integrations seed. None block the milestone DoD.

**Key accomplishments:**

- NimbleOptions-validated `:entitlements` plan->feature/quota config schema with a runtime `entitlements/0` accessor and a boot-time `price_id`-collision guard that fails loud (`Accrue.ConfigError`) when one price_id maps to two plans.
- Extended the strict OTel `@allowed_attributes` allowlist with the six D-19 entitlement keys (`:feature`, `:result`, `:resolver`, `:reason`, `:subject_type`, `:subject_id`) so entitlement spans carry their decision metadata across the OTel bridge instead of being silently dropped.
- `Accrue.Entitlements` context tree — `%Plan{}` value struct + `Resolver` behaviour, the read-only `LocalMap` resolver that folds active subscription state into an `active_plans` SET / features UNION / merged quantities, and four fail-closed gate functions (`entitled?`, `has_active_plan?`, `features_for`, `entitlement_quantity`) wrapped in inline `[:accrue, :entitlements, :check]` telemetry with zero audit-ledger writes.
- Four `defdelegate` shims wire the entitlement gate API onto the top-level `Accrue` module (`has_active_plan?/2`, `entitled?/2`, `features_for/1`, `entitlement_quantity/2`), backed by the load-bearing D-10 fail-closed property test (never-true-on-garbage + true-iff-affirmative-match + a multi-active-plan affirmative leg) exercised through those public delegates, with the D-14 one-way-dependency invariant certified and the D-16 ROADMAP/REQUIREMENTS event name reconciled to the plural `[:accrue, :entitlements, :check]`.
- Extended the Phase 123 entitlement foundation with the three host-supplied guard config keys (billable / on_deny / deny_path, boot-validated via a custom validate_on_deny/1), an OTel :surface allowlist entry, and an additive surface: opt on entitled?/3 + has_active_plan?/3 — the contract layer both Plug and LiveView guards consume, with zero breakage to any Phase 123 caller.
- Built `Accrue.Entitlements.Guard` — the always-compiled, LiveView-runtime-free decision engine both enforcement surfaces call: it resolves the billable once (per-guard opt → config global → `current_scope.user`/`current_user` probe), delegates the allow/deny decision fail-closed to the Phase 123 gate carrying the `surface:` telemetry dimension, resolves the tiered `on_deny` (per-guard → config → `:forbidden`), builds a bounded no-PII `ctx`, and translates plug denies opaquely — with zero LiveView/Phoenix.Controller coupling, proven by 16 unit + telemetry tests.
- Shipped the route-level entitlement gate a Phoenix developer reaches for first: `Accrue.Plug.RequireEntitlement` — a pure-Plug `@behaviour Plug` whose `init/1` raises `ArgumentError` at compile on ambiguous intent (both / neither / wrong-type `feature:`/`plan:`, T-124-08) and whose `call/2` is a thin delegate to the Wave 2 `Accrue.Entitlements.Guard` engine (allow → conn untouched; deny → content-negotiated opaque 403 / redirect / status override) — plus the `require_feature/1` / `require_plan/1` router macros that expand to the canonical plug, proven by 21 tests with ZERO `Phoenix.Controller` coupling.
- Shipped `Accrue.Live.Entitlements` — the conditionally-compiled `on_mount/4` LiveView enforcement surface for ENT-07: `{:require_feature, x}` / `{:require_plan, y}` clauses that delegate the decision to the Wave 2 `Accrue.Entitlements.Guard.check(:live, …)` engine and only surface-translate the deny enum (`{:redirect, path}` → `redirect`; `:forbidden` and the `{status, body}` degradation → opaque `put_flash` + `redirect(to: deny_path())`), with a resolve-once billable-only `assign_new(:accrue_billable, …)` stash. It is the ONLY always-shipped core file permitted LiveView refs — all confined inside the `Code.ensure_loaded?(Phoenix.LiveView)` block (the Sigra 4-pattern) — proven by 10 tests including the cond-compile source assertion and the cont/halt legs.
- Every project artifact that claimed core `accrue` is 'LiveView-FREE / compiles with no LiveView present / phoenix_live_view absent-or-optional in core' is now reconciled to the accurate 'core stays LiveView-runtime-free' posture, with ROADMAP SC#3 pointing at the static merge-gate invariant instead of the infeasible compile-cell.
- Provider-honesty capability surface — an `Accrue.Entitlements.Resolver` behaviour plus additive `entitlements:` capability-matrix rows making local plan→feature mapping byte-identical across Stripe/Braintree/Fake, with a merge-blocking `verify_processor_support_matrix.sh` drift gate (positive byte-match asserts + a negative divergence guard) and the deterministic Fake-lane merge-blocking proof.
- Added `Subscription.entitling?/1` + its `Query.entitling/1` Ecto twin as the single source of truth for which lifecycle states grant entitlement, retargeted the LocalMap resolver to it (closing the paused fail-OPEN broken-access-control gap where a `status: :active` + `pause_collection` subscription still granted access), and documented + merge-blocking-pinned the canonical lifecycle truth table.
- Delivered the fail-safe `past_due_grace` knob (ENT-09 SC#3/#4): a boot-validated `:entitlements` config key (default fail-closed `:none`), a pure clock-driven `PastDueGrace.within_grace?/2` helper, a cost-aware conditional fold-widening in `LocalMap` (zero query change when `:none`, `:past_due`-widen + per-row clock filter when enabled), additive `:grace_plans` / `:grace_features` / `:expired_grace_plans` resolved signals, the additive `:past_due_grace` / `:past_due_expired` telemetry reasons, and the truth-table footnote — so a `:past_due` subscription within a configured window grants entitlement as an affirmative, resolved decision while `:unpaid` never does and the default preserves the shipped fail-closed contract.
- `Accrue.Entitlements.Admin.resolve_for_customer/1` — an internal read-only diagnostic seam that returns `{resolved_map, unmapped_price_ids}` by reusing the resolver's SSOT fold and independently surfacing the entitling price_ids the resolver structurally discards under `:deny`.
- A read-only `entitlements` tab on `AccrueAdmin.Live.CustomerLive` (`/customers/:id?tab=entitlements`) that renders a customer's resolved active plans, granted features, seats & limits, and grace state, then badges any active subscription whose `price_id` is unmapped with a self-explaining "⚠ Unmapped plan" drift signal — calling the Plan 01 read seam once and routing every operator string through the VERIFY-01 three-part Copy contract.
- The fail-closed-first `guides/entitlements.md` (gate API, Plug + LiveView guards, provider matrix, lifecycle truth table), the honest entitlements ⛔→✅ JTBD flip in both the public `jobs_to_be_done.md` and internal `JTBD-FRONTIER.md`, and the README + quickstart "Start here" spine pointers — with the package-doc verifiers restored to green.
- New `accrue_entitlement_summaries` advisory cache table (Ecto schema + forward-only migration), the off-by-default `stripe_native_sync: {:disabled, :advisory}` config enum that gates the entire Stripe-native sync path, and three RED test scaffolds encoding the full ENT-10 reducer/isolation contract.
- The heart of ENT-10: a config-gated, off-by-default webhook reducer that writes the advisory entitlement-summary cache with monotonic ordering, on-change-only ledgering, full span/event/ops telemetry, and orphan/malformed tolerance — plus a one-way read seam that exposes the cache without ever touching the gate path. Turns all three Plan 01 RED scaffolds GREEN.
- New `entitlements.stripe_native_sync` capability row (Stripe `native (advisory)`, Fake out-of-slice, Braintree unsupported) landed across code labels + matrix markdown + a tightened drift gate, plus a new merge-blocking static gate proving the advisory cache is unreachable from the always-on entitlement gate path.
- The human-facing half of D-12: guides/entitlements.md now tells the optional Stripe-native sync story end-to-end — the plain "advisory = observational, does NOT change `entitled?`" disclaimer, the two-step enable (config `:advisory` + host Stripe Dashboard event-enable), the eventual-consistency window, the 10-entitlement inline cap, and the deferred `lattice_stripe >= 1.2` paginated read — guides/telemetry.md catalogs the new sync span/event, and verify_package_docs.sh pins it all merge-blocking with four new byte-exact needles.

---

## v1.38 Linked Release Truth (Shipped: 2026-05-08)

**Planning opened:** 2026-05-07

**Phases completed:** **3** phases (**120–122**).

**Theme:** Close the linked release-truth gap by locking the three-package contract, shipping the public `1.1.1` trio with canonical proof, and finishing the post-publish planning-mirror plus inventory closeout.

Current public linked release line: accrue / accrue_admin / accrue_portal 1.1.1 (published 2026-05-08).

**Depends on:** **v1.37** shipped.

**Key accomplishments:**

- **120:** **REL-09**, **PPX-15** — locked the three-package release contract, aligned the runbook/workflows, and made release truth merge-blocking.
- **121:** **REL-10**, **REL-11**, **PPX-13**, **PPX-14** — published the linked `1.1.1` trio, recorded canonical public proof in `121-VERIFICATION.md`, and reran the post-publish docs/adoption/shift-left bundle.
- **122:** **HYG-03**, **INV-08** — aligned the live planning mirrors to the shipped trio line, recorded the dated path-`(b)` maintainer certification, and finalized the planning closeout ledger in `122-VERIFICATION.md`.

**Outcome:** Phases **120–122** closed the **v1.38** Linked Release Truth milestone with one coherent maintainer story: the public `1.1.1` trio is shipped, the canonical publish proof lives in `121-VERIFICATION.md`, and the live planning closeout proof lives in `122-VERIFICATION.md`.

**Key proof artifacts:**

- **`.planning/phases/121-linked-publish-proof-sweep/121-VERIFICATION.md`**
- **`.planning/phases/122-post-publish-mirrors-friction-pass/122-VERIFICATION.md`**

**Next after ship:** Open the next bounded milestone from the shipped `1.1.1` trio baseline.

---

## v1.37 Subscription Change Management (Shipped: 2026-05-07)

**Planning opened:** 2026-05-07

**Phases completed:** **3** phases (**117–119**).

**Theme:** Promote active subscription changes into a first-party contract across
the billing facade, admin/operator UI, customer self-serve portal, package
docs, host mirrors, and verifier gates, while keeping Braintree explicitly
bounded to resolver-backed plan swaps.

**Depends on:** **v1.36** shipped.

**Key accomplishments:**

- **117:** **SCM-01..SCM-02** — promoted `swap_plan/3` and `preview_upcoming_invoice/2` into the official active-subscription-change contract, aligned package/host docs to the same preview-before-commit story, and made drift in that wording merge-blocking.
- **118:** **SCM-03..SCM-05** — promoted Stripe/Fake quantity and subscription-item mutations into the first-party contract, added preview-backed admin flows, and shipped bounded customer self-serve plan-change support with provider-honest Braintree copy.
- **119:** **SCM-06** — finalized the bounded Braintree `:plan_resolver` contract across runtime, package docs, host mirrors, and support-contract verifier needles.

**Outcome:** Phases **117–119** closed the **v1.37** Subscription Change
Management milestone with all `SCM-01..06` requirements satisfied.

**Known gaps accepted at close:**

- No dedicated `v1.37` milestone audit artifact was run before archival; closeout proceeded on targeted phase verification plus a clean open-artifact audit.

**Archives:**

- **`.planning/milestones/v1.37-ROADMAP.md`**
- **`.planning/milestones/v1.37-REQUIREMENTS.md`**
- **`.planning/milestones/v1.37-phases/`**

**Git tag:** `v1.37`

**Next after ship:** Run the linked release-readiness pass or open the next
milestone with `$gsd-new-milestone`.

---

## v1.36 Dual-Provider Core Completion (Shipped: 2026-05-07)

**Planning opened:** 2026-05-06

**Phases completed:** **5** phases (**112–116**).

**Theme:** Close the remaining staged rows in the official Stripe + Braintree gateway-subscription-core contract, then restore the missing verification artifacts so the shipped support surface, planning mirrors, and drift gates all tell one merge-blocking story.

**Depends on:** **v1.35** shipped.

**Key accomplishments:**

- **112:** **PROC-21** — promoted `Accrue.Billing.update_customer/2` to an explicit bounded first-party contract across Fake, Stripe, and Braintree, with host/helper proof.
- **113:** **PROC-22..PROC-23** — promoted immediate cancellation to first-party support, kept Braintree scheduled-end semantics explicit, and aligned docs, portal/admin copy, and drift gates to the same provider-honest contract.
- **114:** **PROC-24** — settled the canonical support matrix, thinned package/example-host mirrors to point back to it, and documented the support-contract verifier bundle and CI home.
- **115–116:** restored `113-VERIFICATION.md` and `114-VERIFICATION.md`, cleared the audit orphan gaps, and flipped the `v1.36` milestone audit to `passed`.

**Outcome:** Phases **112–116** closed the **v1.36** Dual-Provider Core Completion milestone with all `PROC-21..24` requirements satisfied and represented by verification artifacts.

**Archives:**

- **`.planning/milestones/v1.36-ROADMAP.md`**
- **`.planning/milestones/v1.36-REQUIREMENTS.md`**
- **`.planning/v1.36-v1.36-MILESTONE-AUDIT.md`**

**Git tag:** `v1.36`

**Next after ship:** Run the linked release-readiness pass, then choose the next bounded milestone with `$gsd-new-milestone`.

---

## v1.34 Rendro Native Invoice PDF Default (Shipped: 2026-05-06)

**Planning opened:** 2026-05-06

**Phases completed:** **3** phases (**106–108**).

**Theme:** Make Rendro the default invoice PDF engine so the normal Accrue install story no longer requires Chrome. Preserve the existing invoice API and lazy render semantics, keep ChromicPDF as an explicit compatibility path, and finish by publishing the required Rendro version to Hex instead of leaving Accrue on a local path dependency.

**Depends on:** **v1.33** shipped.

**Phase execution trees:** **`.planning/milestones/v1.34-phases/106-invoice-renderer-seam-rendro-default/`**, **`107-rendro-release-optional-chromic-path/`**, **`108-docs-migration-proof-closeout/`**.

**Key accomplishments:**

- **106:** **PDF-01..PDF-05** — invoice-renderer seam, Rendro default, stable billing facade semantics, and billing/mailer/admin parity proof.
- **107:** **PDF-06..PDF-07** — typed explicit-Chromic compatibility contract, migration-safe warnings/telemetry, and Hex-backed Rendro dependency proof.
- **108:** **PDF-08..PDF-09** — Rendro-first install/migration docs, advanced guide cleanup, package-doc and HexDocs verification, and final closeout proof.

**Outcome:** Phases **106–108** closed the **v1.34** Rendro Native Invoice PDF Default milestone with all `PDF-01..PDF-09` requirements satisfied.

**Archives:**

- **`.planning/milestones/v1.34-ROADMAP.md`**
- **`.planning/milestones/v1.34-REQUIREMENTS.md`**
- **`.planning/v1.34-v1.34-MILESTONE-AUDIT.md`**

---

## v1.33 Braintree Full Maturity (Planning)

**Planning opened:** 2026-05-01

**Phases planned:** **4** phases (**101–104**).

**Theme:** Achieve full Braintree maturity and parity with Stripe. Addresses critical gaps by building a first-party Accrue Portal/Checkout UI (since Braintree lacks hosted versions), local coupon/discount mapping, a custom metered usage engine, and evaluating Connect parity.

**Depends on:** **v1.32** shipped.

**Phase execution trees (planned):** **`.planning/milestones/v1.33-phases/`**

**Archives:**

- **`.planning/milestones/v1.33-ROADMAP.md`**
- **`.planning/milestones/v1.33-REQUIREMENTS.md`**

---

## v1.32 Braintree Production Parity (Shipped: 2026-05-01)

**Planning opened:** 2026-04-30

**Phases completed:** **4** phases (**97–100**).

**Theme:** Expand the Braintree integration (v1.31 "thin slice") to achieve deeper feature parity with Stripe for production usage, adhering to Accrue's "direct gateway" explicit-capability strategy.

**Depends on:** **v1.31** shipped.

**Phase execution trees:** **`.planning/milestones/v1.32-phases/097-advanced-subscription-lifecycle/`**, **`098-payment-method-crud-operator-admin/`**, **`099-refunds-and-invoice-parity/`**, **`100-billing-portal-semantics/`**.

**Key accomplishments:**

- **97:** **PROC-14**, **PROC-15** — Advanced Subscription Lifecycle (Braintree subscription mutations, plan swaps, pause/resume, and webhook convergence).
- **98:** **PROC-16**, **PROC-17** — Payment Method CRUD & Operator Admin for Braintree payment methods.
- **99:** **PROC-18**, **PROC-19** — Refunds and Invoice Parity for Braintree.
- **100:** **PROC-20** — Billing Portal Semantics (explicit capability rejection and documentation for Braintree self-serve portal).

**Outcome:** Phases **97–100** closed the **v1.32** Braintree Production Parity milestone.

**Archives:**

- **`.planning/milestones/v1.32-ROADMAP.md`**
- **`.planning/milestones/v1.32-REQUIREMENTS.md`**

---

## v1.31 PROC-08 Phase 1: boundary hardening + thin slice (Shipped: 2026-04-29)

**Planning opened:** 2026-04-28

**Phases completed:** **3** phases (**94–96**).

**Theme:** Deliberately reopen **PROC-08** after the `1.0.0` declaration by keeping Stripe as the default first-user story while starting the official dual-provider track. This milestone locks the processor capability model, chooses a Stripe-like target provider, hardens the official processor boundary, and ships one real second-provider vertical slice through the documented public facade. **FIN-03** remains out of scope.

**Depends on:** **v1.30** shipped.

**Research:** Milestone-internal — provider selection is an explicit output of Phase 94 rather than a prerequisite external milestone.

**Phase execution trees:** **`.planning/milestones/v1.31-phases/094-strategy-capability-matrix-target-lock/`**, **`095-official-processor-contract-conformance-harness/`**, **`096-chosen-second-provider-thin-slice/`**.

**Key accomplishments:**

- **94:** **PROC-09** — Strategy + capability matrix + target-provider lock.
- **95:** **PROC-10**, **PROC-11** — Official processor contract + conformance harness + boundary hardening.
- **96:** **PROC-12**, **PROC-13** — Chosen second-provider thin slice + public positioning updates.

**Outcome:** Phases **94–96** closed the **v1.31** PROC-08 phase 1 without leaking FIN-03.

**Archives:**

- **`.planning/milestones/v1.31-ROADMAP.md`**
- **`.planning/milestones/v1.31-REQUIREMENTS.md`**

---

## v1.30 `1.0.0` Declaration (Spine A) (Shipped: 2026-04-28)

**Planning opened:** 2026-04-26

**Phases completed:** **3** phases (**91–93**), with the linked **`accrue` / `accrue_admin` `1.0.0`** declaration closed on the same day as the publish proof.

**Theme:** Declare the stable **`1.0.0`** pair, complete the post-publish contract sweep, align the maintainer planning mirrors, and finish the dated post-1.0 maintainer pass. **No** **PROC-08** / **FIN-03**.

**Depends on:** **v1.29** shipped.

**Research:** Brownfield from the v1.11 / v1.23 / v1.28 release-continuity pattern, with the canonical linked publish proof living in **`092-VERIFICATION.md`**.

**Phase execution trees:** **`.planning/milestones/v1.30-phases/091-pre-publish-prep/`**, **`092-linked-1-0-0-publish-post-publish-contract-sweep/`**, **`093-hyg-mirror-inv-tag/`**.

**Key accomplishments:**

- **91:** **REL-06**, **REL-07**, **DOC-03**, **DOC-04** — `CHANGELOG` stable entries, `RELEASING.md` post-1.0 cadence, README stability flip, and explicit `PROC-08` / `FIN-03` non-goal reaffirmation. Evidence: **`091-VERIFICATION.md`** and Phase 91 summaries.
- **92:** **REL-05**, **PPX-09..12** — linked `1.0.0` Hex publish for both packages, ordered workflow proof, `release-manifest-ssot`, the six-script `docs-contracts-shift-left` bundle, and host/adoption parity at `1.0.0`. Canonical publish proof: **`092-VERIFICATION.md`**.
- **93:** **HYG-02**, **INV-07**, **REL-08** — planning mirrors aligned to the published pair, dated maintainer-closeout artifacts recorded, and the planning tag closed after the final milestone state landed.

**Outcome:** Phases **91–93** closed the **v1.30** `1.0.0` declaration without reopening public release-surface work beyond the proof already captured in **`092-VERIFICATION.md`**. No **PROC-08** / **FIN-03**.

**Archives:**

- Roadmap: [`milestones/v1.30-ROADMAP.md`](milestones/v1.30-ROADMAP.md)
- Requirements: [`milestones/v1.30-REQUIREMENTS.md`](milestones/v1.30-REQUIREMENTS.md)

**Git tag:** `v1.30`

**Next after ship:** Next milestone pending reprioritization; the `1.0.0` declaration is closed.

---

## v1.29 Mailglass Integration (Shipped: 2026-04-26)

**Planning opened:** 2026-04-25

**Phases completed:** **3** phases (**88–90**), **MG-01..MG-07** validated.

**Theme:** Replace `mjml_eex` and `phoenix_swoosh` with the [Mailglass](https://github.com/szTheory/mailglass) framework as a path dependency. Mailglass provides HEEx-native components (no Node MJML compile), an append-only event ledger, native database-level idempotency via `idempotency_key`, and a LiveView dev-preview dashboard mounted at `/dev/mail` in `accrue_admin`. **No** **PROC-08** / **FIN-03**.

**Depends on:** **v1.28** planning closure.

**Research:** Brownfield from v1.28's `phoenix_swoosh`/`mjml_eex` baseline; sibling Mailglass repo as the canonical reference.

**Phase execution trees:** **`.planning/milestones/v1.29-phases/088-mailglass-foundation/`**, **`089-proof-of-concept-templates-pipeline/`**, **`090-full-template-port-cleanup/`**.

**Key accomplishments:**

- **88:** **MG-01..MG-03** — Mailglass and `mailglass_admin` path deps; `/dev/mail` LiveView mounted via sibling scope; install + email guides updated for the three Mailglass migrations. **`088-VERIFICATION.md`** (5/5).
- **89:** **MG-04..MG-06** — `Accrue.Workers.Mailer` dispatches via `Mailglass.deliver/1` with explicit `idempotency_key` (Oban `unique: [period: 60]` removed); `Receipt` and `PaymentFailed` ported to Mailglass HEEx with PDF attachment preserved. **`089-01-SUMMARY.md`** / **`089-02-SUMMARY.md`**.
- **90:** **MG-07** — All 13 transactional templates Mailglass-backed (including `payment_succeeded`); `mjml_eex` + `phoenix_swoosh` removed from `accrue/mix.exs`; 26 legacy `.mjml.eex`/`.text.eex` assets deleted; `mix accrue.mail.preview`, `Accrue.Emails.HtmlBridge`, and `Accrue.Workers.Mailer.template_for/1` retired; `mailglass_cleanup_test` guards regressions; email guide rewritten around `/dev/email-preview`. **`090-VERIFICATION.md`** (6/6) + **`090-UAT.md`** (7/7 automated).

**Archives:**

- Roadmap: [`milestones/v1.29-ROADMAP.md`](milestones/v1.29-ROADMAP.md)
- Requirements: [`milestones/v1.29-REQUIREMENTS.md`](milestones/v1.29-REQUIREMENTS.md)

**Git tag:** `v1.29`

**Next after ship:** **`/gsd-new-milestone`** when the next era is ready.

---

## v1.28 Next linked publish continuity (Planning opened: 2026-04-24)

**Planning opened:** 2026-04-24

**Phases planned:** **2** phases (**86–87**), **PPX-05..08** + **INV-06**. **Phases 86–87** evidence **Complete** **2026-04-24** (**`086-VERIFICATION.md`**, **`087-VERIFICATION.md`**).

**Theme:** **Spine B** from strategic wrap-up plan — **post-publish contract alignment** on the **next linked Hex publish** for **`accrue` / `accrue_admin`** (same obligation family as **v1.23** **PPX-01..04**), then **INV-06** friction-inventory maintainer pass per inventory **revisit triggers**. **No** **PROC-08** / **FIN-03**; **not** a **1.0.0** declaration unless reprioritized.

**Depends on:** **v1.27** shipped.

**Research:** Skipped — brownfield **v1.23** pattern; prior **`.planning/research/SUMMARY.md`** context.

**Live artifacts:** **`.planning/REQUIREMENTS.md`**, **`.planning/ROADMAP.md`** (Phases **86–87**).

**Key accomplishments (Phase 86):**

- **86:** **PPX-05..08** — **`verify_package_docs`**, **`package_docs_verifier_test.exs`**, **`verify_adoption_proof_matrix`**, full **`docs-contracts-shift-left`** six-script bundle, **`.planning/`** **0.3.1** mirrors — **`milestones/v1.28-phases/086-post-publish-contract-alignment/086-VERIFICATION.md`**.

**v1.28 closure (planning):** **Phase 87** (**INV-06**) **Complete** **2026-04-24** — **`087-VERIFICATION.md`** + **`### v1.28 INV-06 maintainer pass (2026-04-24)`** in **`v1.17-FRICTION-INVENTORY.md`**. **Next forcing function:** **linked Hex publish** per **`RELEASING.md`** (outside this planning milestone’s in-repo scope).

---

## v1.27 Pre-1.0 closure narrative (Shipped: 2026-04-24)

**Planning opened:** 2026-04-24

**Phases completed:** **2** phases (**84–85**), inline verification.

**Theme:** **CLS-01..03** — integrator-facing **maintenance posture** + **`RELEASING.md`** / **`upgrade.md`** wrap-up semantics for the **`0.3.x`** line. **INV-05** — dated friction inventory maintainer pass **(b)** after **CLS** doc landings. **No** **PROC-08** / **FIN-03**; **no** Hex-release theme.

**Depends on:** **v1.26** shipped.

**Research:** Skipped — maintainer narrative + inventory certification (brownfield).

**Phase execution trees:** **`.planning/milestones/v1.27-phases/84-pre-1-0-closure-narrative/`**, **`85-friction-inventory-post-closure/`**.

**Key accomplishments:**

- **84:** **CLS-01..03** — root **`README.md`** **Maintenance posture**; **`accrue/README.md`** maturity link + **Stability** clarification; **`RELEASING.md`** **Pre-1.0 closure**; **`upgrade.md`** **Pre-1.0 wrap-up semantics** — **`084-VERIFICATION.md`**.
- **85:** **INV-05** — **`### v1.27 INV-05 maintainer pass (2026-04-24)`** in **`v1.17-FRICTION-INVENTORY.md`** + **`085-VERIFICATION.md`** verifier transcripts.

**Archives:**

- Roadmap: [`milestones/v1.27-ROADMAP.md`](milestones/v1.27-ROADMAP.md)
- Requirements: [`milestones/v1.27-REQUIREMENTS.md`](milestones/v1.27-REQUIREMENTS.md)

**Git tag:** `v1.27`

**Next after ship:** **`/gsd-new-milestone`** when the next era is ready.

---

## v1.26 First-hour billing facade spine (Shipped: 2026-04-24)

**Planning opened:** 2026-04-24

**Phases completed:** **2** phases (**82–83**), **3** plans total (**2+1**).

**Theme:** **INT-13** — **`Accrue.Billing.create_billing_portal_session/2`** on **First Hour** + **`examples/accrue_host` README** + **adoption proof matrix** + merge-blocking verifiers (same-PR discipline). **INV-04** — post-touch **`v1.17-FRICTION-INVENTORY.md`** maintainer certification path **(b)**. **No** **PROC-08** / **FIN-03**; **no** Hex-release theme unless amended.

**Depends on:** **v1.25** shipped.

**Research:** Skipped — brownfield integrator parity; prior **`.planning/research/SUMMARY.md`** context.

**Phase execution trees:** **`.planning/milestones/v1.26-phases/082-first-hour-portal-spine/`**, **`083-friction-inventory-post-touch/`**.

**Key accomplishments:**

- **82:** **INT-13** — telemetry anchor, First Hour portal paragraph, adoption matrix blocking row, host README observability capsule; **`verify_package_docs`** / **`verify_adoption_proof_matrix`** needles + **`082-VERIFICATION.md`** (**`082-01`**, **`082-02`**).
- **83:** **INV-04** path **(b)** — **`### v1.26 INV-04 maintainer pass (2026-04-24)`** in **`v1.17-FRICTION-INVENTORY.md`** + **`083-VERIFICATION.md`** verifier transcripts.

**Archives:**

- Roadmap: [`milestones/v1.26-ROADMAP.md`](milestones/v1.26-ROADMAP.md)
- Requirements: [`milestones/v1.26-REQUIREMENTS.md`](milestones/v1.26-REQUIREMENTS.md)

**Git tag:** `v1.26`

**Next after ship:** **`/gsd-new-milestone`** for **v1.27+** priorities.

---

## v1.25 Evidence-bound triad (friction + integrator + billing depth) (Shipped: 2026-04-24)

**Planning opened:** 2026-04-24

**Phases completed:** **3** phases (**79–81**), **3** plans total (**1+1+1**).

**Theme:** Post–**v1.24** **FRG-01** maintainer pass (**INV-03**); **`Accrue.Billing.create_checkout_session/2`** (**Fake** + **`:telemetry` / span**, **BIL-06**); **telemetry/catalog/changelog** + integrator needles (**BIL-07**, **INT-12**). **No** **PROC-08** / **FIN-03**.

**Depends on:** **v1.24** shipped.

**Research:** `.planning/research/SUMMARY.md` (milestone pass **2026-04-24**).

**Phase execution trees:** **`.planning/milestones/v1.25-phases/079-friction-inventory-maintainer-pass/`**, **`080-checkout-session-on-accrue-billing/`**, **`081-telemetry-truth-integrator-contracts/`**.

**Key accomplishments:**

- **79:** **INV-03** path **(b)** — dated maintainer certification + **`079-VERIFICATION.md`** verifier transcripts.
- **80:** **BIL-06** — **`create_checkout_session/2`** (+ **`!`**) + **Fake** **`checkout_session_facade_test.exs`** + **PII-safe** span metadata — **`080-VERIFICATION.md`**.
- **81:** **BIL-07** + **INT-12** — **`guides/telemetry.md`** / **`operator-runbooks.md`** / **`CHANGELOG`**; **First Hour**, host README, adoption matrix, **`verify_package_docs`**, **`verify_adoption_proof_matrix`** — **`081-VERIFICATION.md`**.

**Archives:**

- Roadmap: [`milestones/v1.25-ROADMAP.md`](milestones/v1.25-ROADMAP.md)
- Requirements: [`milestones/v1.25-REQUIREMENTS.md`](milestones/v1.25-REQUIREMENTS.md)

**Git tag:** `v1.25`

**Next after ship:** **`/gsd-new-milestone`** for **v1.26+** priorities.

---

## v1.24 Billing portal facade + customer PM operator surfaces (Shipped: 2026-04-24)

**Planning opened:** 2026-04-24

**Phases completed:** **3** phases (**76–78**), **6** plans total (**2+2+2**).

**Theme:** **ADM-13..ADM-16**, **BIL-04..BIL-05** — **`Accrue.Billing.create_billing_portal_session/2`** (+ **`!`**) with **Fake** + **`:telemetry` / span** parity; **`guides/telemetry.md`** / runbook / **CHANGELOG**; **customer** **`payment_methods`** **Copy** / **`ax-*`** / **VERIFY-01** / **`export_copy_strings`**. **No** **PROC-08** / **FIN-03**.

**Depends on:** **v1.23** shipped.

**Phase execution trees:** **`.planning/milestones/v1.24-phases/76-customer-pm-tab-inventory-copy-burn-down/`**, **`77-customer-pm-tab-verify-theme-copy-export/`**, **`78-billing-portal-on-accrue-billing-telemetry-truth/`**.

**Key accomplishments:**

- **76:** **ADM-13** inventory + **ADM-14** **`AccrueAdmin.Copy`** / **`ax-*`** burn-down — **`76-VERIFICATION.md`**.
- **77:** **ADM-15** VERIFY-01 Playwright + **axe**; **ADM-16** theme exceptions + **`export_copy_strings`** — **`77-VERIFICATION.md`**.
- **78:** **BIL-04** billing-portal facade + span coverage tests; **BIL-05** telemetry + runbook + **CHANGELOG** — **`78-VERIFICATION.md`**.

**Archives:**

- Roadmap: [`milestones/v1.24-ROADMAP.md`](milestones/v1.24-ROADMAP.md)
- Requirements: [`milestones/v1.24-REQUIREMENTS.md`](milestones/v1.24-REQUIREMENTS.md)

**Git tag:** `v1.24`

**Next after ship:** **`/gsd-new-milestone`** for **v1.25+** priorities.

---

## v1.23 Post-publish contract alignment (Shipped: 2026-04-24)

**Planning opened:** 2026-04-24

**Phases completed:** **1** phase (**75**), contract verification at published **0.3.1** (no new SemVer bump in-tree).

**Theme:** **PPX-01..PPX-04** — **`verify_package_docs`**, **`verify_adoption_proof_matrix`**, **docs-contracts-shift-left** (including **`verify_production_readiness_discoverability.sh`**), **`verify_v1_17_friction_research_contract.sh`** (five-row inventory); **`v1.17-P1-002`** **closed**. **Branch A**. **No** **PROC-08** / **FIN-03**.

**Depends on:** **v1.22** shipped.

**Phase execution tree:** [`milestones/v1.23-phases/75-post-publish-contract-alignment/`](milestones/v1.23-phases/75-post-publish-contract-alignment/)

**Key accomplishments:**

- **75:** **PPX-01..04** — local **`docs-contracts-shift-left`** bash suite green; **`scripts/ci/README.md`** triage text updated for **5** inventory rows; **`75-VERIFICATION.md`** sign-off.

**Archives:**

- Roadmap: [`milestones/v1.23-ROADMAP.md`](milestones/v1.23-ROADMAP.md)
- Requirements: [`milestones/v1.23-REQUIREMENTS.md`](milestones/v1.23-REQUIREMENTS.md)

**Git tag:** `v1.23`

**Next after ship:** **`/gsd-new-milestone`** for **v1.24+** priorities.

---

## v1.22 Production path discoverability (Shipped: 2026-04-24)

**Planning opened:** 2026-04-23

**Phases completed:** **1** phase (**74**), bootstrap verification (no multi-plan breakdown).

**Theme:** **PRS-01..PRS-03** — repository root + **`accrue` package README** discoverability for **`accrue/guides/production-readiness.md`**; merge-blocking **`scripts/ci/verify_production_readiness_discoverability.sh`** for **§1–§10** checklist spine stability. **No** **PROC-08** / **FIN-03**.

**Depends on:** **v1.21** shipped.

**Phase execution tree:** [`milestones/v1.22-phases/74-production-path-discoverability/`](milestones/v1.22-phases/74-production-path-discoverability/)

**Key accomplishments:**

- **74:** **PRS-01..PRS-03** — root **`README.md`** + **`accrue/README.md`** ship-path links; **`verify_production_readiness_discoverability.sh`** in **`docs-contracts-shift-left`**; **`scripts/ci/README.md`** PRS gate map + co-update rule.

**Archives:**

- Roadmap: [`milestones/v1.22-ROADMAP.md`](milestones/v1.22-ROADMAP.md)
- Requirements: [`milestones/v1.22-REQUIREMENTS.md`](milestones/v1.22-REQUIREMENTS.md)

**Git tag:** `v1.22`

**Next after ship:** **`/gsd-new-milestone`** for **v1.23+** priorities.

---

## v1.21 Maturity posture and diminishing returns (Shipped: 2026-04-23)

**Planning opened:** 2026-04-23

**Phases completed:** **2** phases (**72–73**), bootstrap verification (no multi-plan breakdown).

**Theme:** **MAT-01..MAT-02** — **`.planning/PROJECT.md`** library maintenance posture + **`accrue/guides/maturity-and-maintenance.md`** + cross-links; **INT-11** — **`scripts/ci/README.md`** capsule parity checklist; **`.planning/research/v1.17-FRICTION-INVENTORY.md`** row **`v1.17-P2-001`** closed. **No** **PROC-08** / **FIN-03**.

**Depends on:** **v1.20** shipped.

**Phase execution trees (v1.21):** [`.planning/milestones/v1.21-phases/72-maturity-posture/`](milestones/v1.21-phases/72-maturity-posture/), [`73-capsule-parity-checklist/`](milestones/v1.21-phases/73-capsule-parity-checklist/)

**Key accomplishments:**

- **72:** **MAT-01..MAT-02** — maintenance bar + integrator-facing **maturity-and-maintenance** guide + **First Hour** / **production-readiness** / **CONTRIBUTING** links.
- **73:** **INT-11** — contributor same-PR checklist; **v1.17-P2-001** **closed**.

**Archives:**

- Roadmap: [`milestones/v1.21-ROADMAP.md`](milestones/v1.21-ROADMAP.md)
- Requirements: [`milestones/v1.21-REQUIREMENTS.md`](milestones/v1.21-REQUIREMENTS.md)

**Git tag:** `v1.21`

**Next after ship:** **`/gsd-new-milestone`** for **v1.22+** priorities.

---

## v1.20 Professional adoption confidence (Shipped: 2026-04-24)

**Planning opened:** 2026-04-24

**Phases completed:** **2** phases (**70–71**), bootstrap verification (no multi-plan breakdown).

**Theme:** Post–**0.3.1** **friction inventory** evidence pass (**INV-01..02**) — closes **`v1.17-P1-001`** with **v1.19** **PRF** pointers + **production readiness** doc spine (**PRD-01..02**) cross-linked from **First Hour**, **configuration**, and **`examples/accrue_host` README**. **No** **PROC-08** / **FIN-03**.

**Depends on:** **v1.19** shipped; **v1.19** execution trees under [`.planning/milestones/v1.19-phases/`](milestones/v1.19-phases/).

**Phase execution trees (v1.20):** [`.planning/milestones/v1.20-phases/70-friction-evidence-refresh/`](milestones/v1.20-phases/70-friction-evidence-refresh/), [`71-production-readiness-spine/`](milestones/v1.20-phases/71-production-readiness-spine/)

**Key accomplishments:**

- **70:** **`v1.17-P1-001`** closed in **`.planning/research/v1.17-FRICTION-INVENTORY.md`** with **v1.19** **PRF** evidence pointers + maintainer revisit note (**INV-01..02**).
- **71:** **`accrue/guides/production-readiness.md`** checklist spine + **First Hour** / **configuration** / **`examples/accrue_host` README** cross-links (**PRD-01..02**).

**Archives:**

- Roadmap: [`milestones/v1.20-ROADMAP.md`](milestones/v1.20-ROADMAP.md)
- Requirements: [`milestones/v1.20-REQUIREMENTS.md`](milestones/v1.20-REQUIREMENTS.md)

**Git tag:** `v1.20`

**Next after ship:** **`/gsd-new-milestone`** for **v1.21+** priorities.

---

## v1.19 Release continuity + proof resilience (Shipped: 2026-04-24)

**Planning opened:** 2026-04-23

**Phases completed:** **3** phases (**67–69**), **5** plans (**67-01**, **68-01**..**68-02**, **69-01**..**69-02**).

**Theme:** Proof-contract hardening (**PRF-01..02**, closes **v1.17-P1-001** drift class) → linked **Hex** publish **0.3.1** (**REL-01..03**) → **First Hour** / **`verify_package_docs`** + **`.planning/`** Hex mirrors (**DOC-01..02**, **HYG-01**). **No** **PROC-08** / **FIN-03**.

**Milestone audit:** No standalone **`v1.19-MILESTONE-AUDIT.md`**; closure used **`REQUIREMENTS.md`** (8/8 **Complete**), per-phase **`*-VERIFICATION.md`**, **`audit-open`** (all clear), and merge-blocking **`verify_package_docs`** / adoption-proof CI.

**Key accomplishments:**

- **67-01:** Merge-blocking **`verify_adoption_proof_matrix.sh`** needles for Layer C + **ORG-05** / **ORG-06**; contributor triage in **`scripts/ci/README.md`**; matrix co-commit with script (**PRF-01..02**).
- **68-01:** **`RELEASING.md`** publish ordering (**`publish-accrue-admin`** **`needs:`**), manual-merge default path, changelog ship-boundary section (**REL-01..REL-02** docs).
- **68-02:** **`68-VERIFICATION.md`** URL-first **0.3.1** Hex + GitHub tag + changelog-at-tag evidence; **REL-01..REL-03** traceability closed.
- **69-01:** **`69-VERIFICATION.md`** DOC integrator proof; **`verify_package_docs.sh`** + **`package_docs_verifier_test.exs`** green on **0.3.1** pins (**DOC-01..02**).
- **69-02:** **PROJECT** / **MILESTONES** / **STATE** **0.3.1** mirror pass; **HYG-01** closed.

**Depends on:** **v1.18** shipped; **v1.18** Phase **66** tree under [`.planning/milestones/v1.18-phases/66-onboarding-confidence/`](milestones/v1.18-phases/66-onboarding-confidence/).

**Phase execution trees (v1.19):** [`milestones/v1.19-phases/67-proof-contracts/`](milestones/v1.19-phases/67-proof-contracts/), [`68-release-train/`](milestones/v1.19-phases/68-release-train/), [`69-doc-planning-mirrors/`](milestones/v1.19-phases/69-doc-planning-mirrors/)

**Archives:**

- Roadmap: [`milestones/v1.19-ROADMAP.md`](milestones/v1.19-ROADMAP.md)
- Requirements: [`milestones/v1.19-REQUIREMENTS.md`](milestones/v1.19-REQUIREMENTS.md)

**Git tag:** `v1.19`

**Next after ship:** **`/gsd-new-milestone`** when **v1.20+** priorities are set.

---

## v1.18 Onboarding confidence (Shipped: 2026-04-23)

**Planning opened:** 2026-04-23

**Phases completed:** **1** phase (**66**), **3** plans (**66-01**..**66-03**).

**Theme:** Proof-first onboarding confidence — **UAT-01..UAT-05** (archived **62-UAT** baseline + friction/north-star SSOT contracts) + **PROOF-01** (adoption matrix / walkthrough / **`verify_adoption_proof_matrix.sh`** alignment). **No** **PROC-08** / **FIN-03**.

**Milestone audit:** No standalone **`v1.18-MILESTONE-AUDIT.md`**; closure used **`REQUIREMENTS.md`** (6/6 **Satisfied**), **`66-VERIFICATION.md`** (`status: passed`), **`audit-open`** (all clear), and merge-blocking doc-contract CI.

**Key accomplishments:**

- **66-01:** **`66-VERIFICATION.md`** matrix for **UAT-01..UAT-05** + **`62-UAT.md`** supersession banner (body preserved under **`milestones/v1.17-phases/`**).
- **66-02:** **`STATE.md`** deferred **62-UAT** row **closed**; **`verify_v1_17_friction_research_contract.sh`** archive gate + ExUnit + CI README row; **UAT-04** proof refreshed.
- **66-03:** **PROOF-01** semantic alignment (matrix, walkthrough, host README, verifier, org matrix ExUnit); **`.planning/REQUIREMENTS.md`** traceability closed.

**v1.17 phase tree archive:** [`.planning/milestones/v1.17-phases/`](milestones/v1.17-phases/)

**Archives:**

- Roadmap: [`milestones/v1.18-ROADMAP.md`](milestones/v1.18-ROADMAP.md)
- Requirements: [`milestones/v1.18-REQUIREMENTS.md`](milestones/v1.18-REQUIREMENTS.md)

**Git tag:** `v1.18`

**Next after ship:** **`/gsd-discuss-phase 68`** / **`/gsd-plan-phase 68`** (**v1.19**).

---

## v1.17 Friction-led developer readiness (Shipped: 2026-04-23)

**Planning opened:** 2026-04-23

**Phases completed:** **4** phases (**62–65**), **8** plans (Phase **64** ships verification + research closure on an empty billing **P0** queue).

**Known deferred items at close:** **1** (see [STATE.md](STATE.md) § **Deferred Items** — Phase **62** **UAT** scenarios acknowledged at milestone close).

**Key accomplishments:**

- **Phase 62 (FRG-01..FRG-03):** **`research/v1.17-FRICTION-INVENTORY.md`** + **`v1.17-north-star.md`**; scoped **FRG-03** backlog anchors for **INT-10** / **BIL-03** / **ADM-12** with explicit empty-queue rows where applicable.
- **Phase 63 (INT-10):** **First Hour** + package README **Hex vs branch** skimmable facts (**63-01**); stable **`[host-integration] phase=…`** stderr slugs + contributor map (**63-02**); remaining **INT-10** slice per **63-VERIFICATION.md** (**63-03**).
- **Phase 64 (BIL-03):** Maintainer-signed empty billing **P0** queue certification + **`64-VERIFICATION.md`** + friction research contract tests green.
- **Phase 65 (ADM-12):** **`65-VERIFICATION.md`** + inventory maintainer line; empty admin **P0** queue certification aligned to **63/64** verification table family.

**Theme:** Triage-led **P0** closure — **no** **PROC-08** / **FIN-03**; no broad **v1.16**-style sweeps without **FRG-01** evidence.

**Milestone audit:** No standalone **`v1.17-MILESTONE-AUDIT.md`**; closure used **`REQUIREMENTS.md`** (6/6 **Complete**), per-phase **`*-VERIFICATION.md`**, and **`audit-open`** with the **Phase 62 UAT** gap acknowledged in **STATE.md**.

**Note:** **`.planning/phases/`** was cleared (**`phases.clear`**, **43** trees) at milestone open; phases **62–65** directories were created by **`/gsd-plan-phase`**.

**Archives:**

- Roadmap: [`milestones/v1.17-ROADMAP.md`](milestones/v1.17-ROADMAP.md)
- Requirements: [`milestones/v1.17-REQUIREMENTS.md`](milestones/v1.17-REQUIREMENTS.md)

**Git tag:** `v1.17`

**Next after ship:** **`/gsd-new-milestone`** when priorities for **v1.18+** are set.

---

## v1.16 Integrator + proof continuity (Shipped: 2026-04-23)

**Planning opened:** 2026-04-23

**Phases completed:** 3 phases (**59–61**), **6** plans

**Key accomplishments:**

- **Phase 59 (INT-06):** **First Hour** trust boundary + **Sigra** capsule framing; **quickstart** auth routing hub; **CONTRIBUTING** doc preflight trio; **`verify_package_docs.sh`** quickstart hub + capsule structure + **`package_docs_verifier_test`** coverage.
- **Phase 60 (INT-07):** **Adoption proof matrix** + **evaluator walkthrough** trust/versioning stub with walkthrough ↔ matrix traceability; **`scripts/ci/README.md`** INT-06/INT-07 contributor map rows; **CONTRIBUTING** routes editors to the map.
- **Phase 61 (INT-08, INT-09):** **`verify_package_docs.sh`** **INT-08** ownership + root **README** merge-blocking line pin; **INT-09** **MILESTONES** / **PROJECT** Current State dual-track (**`@version`** vs **public Hex**) + CI README row + **CONTRIBUTING** pre-publish **`mix deps.get`** sharp edge.

**Theme:** Integrator + proof continuity after **v1.15** — **no** **PROC-08** / **FIN-03**; **no** new billing primitives.

**Milestone audit:** No standalone `v1.16-MILESTONE-AUDIT.md`; closure used **`audit-open`** (all clear), merge-blocking doc verifiers, and requirements archive (**4/4 Complete**).

**Phase directories:** **`phases.clear` not run** — preserves prior phase trees under `.planning/phases/`.

**Archives:**

- Roadmap: [`milestones/v1.16-ROADMAP.md`](milestones/v1.16-ROADMAP.md)
- Requirements: [`milestones/v1.16-REQUIREMENTS.md`](milestones/v1.16-REQUIREMENTS.md)

**Git tag:** `v1.16`

**Next after ship:** **`/gsd-new-milestone`** when priorities for **v1.17+** are set.

---

## v1.15 Release / trust semantics (Shipped: 2026-04-23)

**Planning opened:** 2026-04-23

**Phases completed:** 2 phases (57–58), docs-only (no new `.planning/phases/57-*` / `58-*` trees)

**Forcing function:** **B** (release / trust semantics — adoption readiness sanity check).

**Key accomplishments:**

- **Phase 57 (TRT-01..TRT-03):** **`accrue/guides/upgrade.md`** replaces stale **`v0.1.2` baseline** with **Hex + `mix.exs` `@version`** SSOT and **`.planning/` vs SemVer** explanation; **`RELEASING.md`** + root **`README.md`** call out internal milestone labels vs consumer pins.
- **Phase 58 (TRT-04):** **`examples/accrue_host/README.md`** **Sigra vs `Accrue.Auth`** callout above the fold; **`accrue/README.md`** **Stability** clarifies **`0.x`** deprecation discipline + **`RELEASING`** appendix; **`scripts/ci/verify_package_docs.sh`** aligned to current **`accrue_admin/mix.exs`** **extras** list.

**Theme:** Evaluator **trust** without new billing primitives — **no** **PROC-08** / **FIN-03**.

**Milestone audit:** No standalone `v1.15-MILESTONE-AUDIT.md`; closure used **`audit-open`** (all clear), **`verify_package_docs`**, package docs ExUnit, and requirements archive (**4/4 Complete**).

**Archives:**

- Roadmap: [`milestones/v1.15-ROADMAP.md`](milestones/v1.15-ROADMAP.md)
- Requirements: [`milestones/v1.15-REQUIREMENTS.md`](milestones/v1.15-REQUIREMENTS.md)

**Git tag:** `v1.15`

**Next after ship:** **`/gsd-new-milestone`** when priorities for **v1.16+** are set.

---

## v1.14 Companion admin + billing depth (Shipped: 2026-04-23)

**Planning opened:** 2026-04-22

**Phases completed:** 3 phases (54–56), **6** plans

**Key accomplishments:**

- **Phase 54 (ADM-07, ADM-08):** **`guides/core-admin-parity.md`** router-derived **ADM-07** matrix; **`AccrueAdmin.Copy.Invoice`** + **`InvoicesLive`** / **`InvoiceLive`** operator chrome burn-down on the invoice money-primary spine.
- **Phase 55 (ADM-09..ADM-11):** Merge-blocking **VERIFY-01** **`core-admin-invoices-*`** flows; host **E2E** deterministic **`invoice_id`**; **`verify_core_admin_invoice_verify_ids.sh`**; **`theme-exceptions.md`** + **`export_copy_strings`** / **`copy_strings.json`** hygiene and core list **org scoping** fixes.
- **Phase 56 (BIL-01, BIL-02):** **`Accrue.Billing.list_payment_methods/2`** and **`!/2`** with **`span_billing(:payment_method, :list, …)`**, Fake **`payment_method_list_test.exs`**, **`guides/telemetry.md`** + **CHANGELOG** + installer **`billing.ex.eex`** + **`first_hour.md`** alignment.

**Theme:** **Core `accrue_admin`** parity on money-primary surfaces, then **one** scoped **Billing** read API + honest telemetry/docs — **no** **PROC-08** / **FIN-03**; **integrator** and **Hex release-train** milestones **explicitly later**.

**Milestone audit:** No standalone `v1.14-MILESTONE-AUDIT.md`; closure used per-phase verification, **`ROADMAP.md`** progress table, and requirements archive (**7/7 Complete**).

**Known deferred items at close:** same **audit-open** carry-forward as prior closes (see `.planning/STATE.md` § Deferred Items).

**Phase directories:** **`phases.clear` not run** — preserves **1–53** trees under `.planning/phases/`.

**Archives:**

- Roadmap: [`milestones/v1.14-ROADMAP.md`](milestones/v1.14-ROADMAP.md)
- Requirements: [`milestones/v1.14-REQUIREMENTS.md`](milestones/v1.14-REQUIREMENTS.md)

**Git tag:** `v1.14`

**Next after ship:** `/gsd-new-milestone` when priorities for **v1.15+** are set.

---

## v1.13 Integrator path + secondary admin parity (Shipped: 2026-04-23)

**Planning opened:** 2026-04-22

**Phases completed:** 3 phases (51–53), **8** plans

**Key accomplishments:**

- **Phase 51 (INT-01..INT-03):** Single **First Hour** ↔ **`accrue_host` README** integrator spine with H/M/R capsules; repo-root **VERIFY-01** discoverability; **troubleshooting** / webhooks anchors with stable slugs and bounded first-run failure callouts.
- **Phase 52 (INT-04, INT-05, AUX-01, AUX-02):** Honest **adoption proof matrix** + **Hex** / **`verify_package_docs`** alignment; **`AccrueAdmin.Copy.Coupon`** + **`Copy.PromotionCode`** with LiveView + ExUnit literal discipline on coupon/promo paths.
- **Phase 53 (AUX-03..AUX-06):** **`AccrueAdmin.Copy.Connect`** + **`Copy.BillingEvent`** for Connect/events surfaces; **theme-exceptions** note; **VERIFY-01** Playwright + **axe** on auxiliary mounted routes; **`export_copy_strings`** allowlist + **`copy_strings.json`** regeneration.

**Theme:** **Integrator golden path** docs + **auxiliary admin** parity with **`AccrueAdmin.Copy`**, **`ax-*`**, and **VERIFY-01** — **no** **PROC-08** / **FIN-03** / new UI kits.

**Milestone audit:** No standalone `v1.13-MILESTONE-AUDIT.md`; closure used per-phase verification, **`ROADMAP.md`** shipped table, and requirements archive (**11/11 Complete**).

**Known deferred items at close:** same **audit-open** carry-forward as prior closes (see `.planning/STATE.md` § Deferred Items).

**Phase directories:** **`phases.clear` not run** — preserves **1–50** trees under **`.planning/phases/`** for traceability.

**Archives:**

- Roadmap: [`milestones/v1.13-ROADMAP.md`](milestones/v1.13-ROADMAP.md)
- Requirements: [`milestones/v1.13-REQUIREMENTS.md`](milestones/v1.13-REQUIREMENTS.md)

**Git tag:** `v1.13`

**Next after ship:** `/gsd-new-milestone` when priorities for **v1.14+** are set.

---

## v1.12 Admin & operator UX (Shipped: 2026-04-22)

**Planning opened:** 2026-04-22

**Phases completed:** 3 phases (48–50), **6** plans

**Key accomplishments:**

- **Phase 48 (ADM-01):** Dashboard **MeterEvent** terminal-failed KPI with honest **`/events`** deep link and **`AccrueAdmin.Copy`**-backed operator strings.
- **Phase 49 (ADM-02, ADM-03):** **SubscriptionLive** drill parity (**`ScopedPath`**, related billing card); automated drill href proofs at admin + mounted host; README **router vs sidebar** note.
- **Phase 50 (ADM-04..ADM-06):** **`AccrueAdmin.Copy.Subscription`** + LiveView migration; **`theme-exceptions.md`** register + contributor checklist; **`mix accrue_admin.export_copy_strings`** with CI **`copy_strings.json`**; VERIFY-01 **subscriptions** axe/spec fed from exported copy.

**Theme:** Post-metering **admin signals**, **drill/nav** polish, **Copy + token** discipline, **VERIFY-01** gates on touched mounted paths — **no** **PROC-08** / **FIN-03**.

**Milestone audit:** No standalone `v1.12-MILESTONE-AUDIT.md`; closure used per-phase **`*-VERIFICATION.md`** / **`50-VERIFICATION.md`** and requirements traceability (6/6 Complete).

**Known deferred items at close:** same **audit-open** carry-forward as prior closes (see `.planning/STATE.md` § Deferred Items).

**Phase directories:** **`phases.clear` not run** — preserves **40–50** trees under **`.planning/phases/`** for traceability.

**Archives:**

- Roadmap: [`milestones/v1.12-ROADMAP.md`](milestones/v1.12-ROADMAP.md)
- Requirements: [`milestones/v1.12-REQUIREMENTS.md`](milestones/v1.12-REQUIREMENTS.md)

**Git tag:** `v1.12`

**Next after ship:** `/gsd-new-milestone` when priorities for **v1.13+** are set.

---

## v1.11 Public Hex release + post-release continuity (Shipped: 2026-04-22)

**Planning opened:** 2026-04-22

**Phases:** **46–47** (see root `.planning/ROADMAP.md`) — **6** plans total, **Complete 2026-04-22**.

**Theme:** Publish **`accrue`** / **`accrue_admin`** to Hex via Release Please **linked versions**, then align **`RELEASING.md`**, **`first_hour`**, **`verify_package_docs`**, and planning Hex version callouts. **PROC-08** / **FIN-03** remain non-goals.

**Current public Hex (lockstep):** **`accrue` 0.3.0** and **`accrue_admin` 0.3.0** — mirror **`accrue/mix.exs`** / **`accrue_admin/mix.exs`** **`@version`** (not a second SSOT).

**Requirements:** archived in [`milestones/v1.11-REQUIREMENTS.md`](milestones/v1.11-REQUIREMENTS.md) (**REL-**, **DOC-**, **HYG-**); all **7/7** complete.

**Next after ship:** `/gsd-discuss-phase 48` or `/gsd-new-milestone` for the next implementation slice.

**Archives:**

- Roadmap: [`milestones/v1.11-ROADMAP.md`](milestones/v1.11-ROADMAP.md)
- Requirements: [`milestones/v1.11-REQUIREMENTS.md`](milestones/v1.11-REQUIREMENTS.md)

**Git tag:** `v1.11`

---

## v1.10 Metered usage + Fake parity (Shipped: 2026-04-22)

**Phases completed:** 3 phases (43–45), **10** plans

**Key accomplishments:**

- **Phase 43 (MTR-01..MTR-03):** Public `Accrue.Billing.report_usage` NimbleOptions + ExDoc SSOT; `accrue_meter_events` lifecycle semantics; Fake happy-path determinism without private-module assertions for ordinary cases.
- **Phase 44 (MTR-04..MTR-06):** Guarded `MeterEvents` failure + `meter_reporting_failed` telemetry (`:sync`, `:reconciler`, `:webhook`); idempotent retries on terminal rows; reconciler + webhook meter error coverage aligned to `DefaultHandler`.
- **Phase 45 (MTR-07..MTR-08):** `guides/metering.md` for public vs internal vs processor boundaries; `guides/telemetry.md` + `guides/operator-runbooks.md` alignment for metering failure sources.

**Theme:** Usage metering provable on **Fake** in CI with stable ops telemetry keys; **PROC-08** / **FIN-03** remain non-goals.

**Milestone audit:** No standalone `v1.10-MILESTONE-AUDIT.md`; closure used **research/v1.10-METERING-SPIKE.md**, per-phase verification, and requirements traceability (8/8 Complete).

**Known deferred items at close:** same **audit-open** carry-forward as prior closes (see `.planning/STATE.md` § Deferred Items).

**Archives:**

- Roadmap: [`milestones/v1.10-ROADMAP.md`](milestones/v1.10-ROADMAP.md)
- Requirements: [`milestones/v1.10-REQUIREMENTS.md`](milestones/v1.10-REQUIREMENTS.md)

**Git tag:** `v1.10`

---

## v1.9 Observability & operator runbooks (Shipped: 2026-04-22)

**Phases completed:** 3 phases (40–42), **8** plans

**Key accomplishments:**

- **Phase 40 (OBS-01, OBS-03, OBS-04):** Authoritative `guides/telemetry.md` ops catalog with measurements/metadata; firehose vs ops split; `OpsEventContractTest` anti-drift; `[:accrue, :ops, :webhook_dlq, :dead_lettered]` on exhausted dispatch; gap audit §1 reconciled in guide + research doc.
- **Phase 41 (OBS-02, TEL-01):** `MetricsOpsParityTest` (or documented omissions) vs ops signals; cross-domain host `Telemetry` example in docs + `examples/accrue_host`.
- **Phase 42 (RUN-01):** `accrue/guides/operator-runbooks.md` (Oban topology, Stripe verification, D-09 mini-playbooks); `telemetry.md` preface and row-level links to runbooks.

**Theme:** Telemetry discoverability, metrics wiring parity, operator first-response runbooks — **no** new billing primitives. **PROC-08** / **FIN-03** remain non-goals.

**Research:**

- [`.planning/research/v1.9-TELEMETRY-GAP-AUDIT.md`](research/v1.9-TELEMETRY-GAP-AUDIT.md)
- [`.planning/research/v1.10-METERING-SPIKE.md`](research/v1.10-METERING-SPIKE.md) (input to **v1.10+**)

**Milestone audit:** No standalone `v1.9-MILESTONE-AUDIT.md`; closure used gap-audit research, per-phase verification, and requirements traceability (6/6 Complete).

**Known deferred items at close:** same **audit-open** carry-forward as prior closes (see `.planning/STATE.md` § Deferred Items).

**Archives:**

- Roadmap: [`milestones/v1.9-ROADMAP.md`](milestones/v1.9-ROADMAP.md)
- Requirements: [`milestones/v1.9-REQUIREMENTS.md`](milestones/v1.9-REQUIREMENTS.md)

**Git tag:** `v1.9`

---

## v1.8 Org billing recipes & host integration depth (Shipped: 2026-04-22)

**Phases completed:** 3 phases (37–39), **8** plans

**Key accomplishments:**

- **Phase 37 (ORG-05, ORG-06):** Single `organization_billing.md` spine for session → billable + ORG-03; phx.gen.auth checklist; installer/README/quickstart/finance-handoff discoverability and guide tests.
- **Phase 38 (ORG-07, ORG-08):** Pow-oriented recipe with maintenance honesty; custom org obligations, admin scoping, webhook replay alignment, and ORG-03 anti-pattern table.
- **Phase 39 (ORG-09):** Adoption proof matrix non-Sigra org archetype; merge-blocking `verify_adoption_proof_matrix.sh`; contributor map in `scripts/ci/README.md`; guide + ExUnit gates from `accrue` package.

**Theme:** Deferred **ORG-04** — non-Sigra org billing recipes + VERIFY/adoption-proof alignment. **PROC-08** and **FIN-03** remain out of scope.

**Known deferred items at close:** same **audit-open** carry-forward as prior closes (see `.planning/STATE.md` § Deferred Items).

**Archives:**

- Roadmap: [`milestones/v1.8-ROADMAP.md`](milestones/v1.8-ROADMAP.md)
- Requirements: [`milestones/v1.8-REQUIREMENTS.md`](milestones/v1.8-REQUIREMENTS.md)

**Git tag:** `v1.8`

---

## v1.7 Adoption DX + operator admin depth (Shipped: 2026-04-21)

**Phases completed:** 5 phases (32–36), **14** plans

**Key accomplishments:**

- **Phase 32–33 (ADOPT):** VERIFY-01 reachable within two hops from the repo root; host README single authoritative Fake-first subsection; guides cross-linked; installer rerun semantics + doc anchors enforced by verifiers; CI/docs keep merge-blocking vs advisory Stripe lanes without renaming job ids.
- **Phase 34 (OPS-01..03):** Operator home KPIs with deep links; customer→invoice drill and invoice breadcrumbs; `AccrueAdmin.Nav` labels/order aligned with README **Admin routes** inventory.
- **Phase 35 (OPS-04..05):** Dashboard surfaces stay on `ax-*` / tokens; operator-visible strings centralized in `AccrueAdmin.Copy` with Playwright + ExUnit alignment (`copy_dashboard.js` where needed).
- **Phase 36:** Three-source traceability for Phase 32–33 plans; `scripts/ci/README.md` maps ADOPT-01..06 to owning verifiers + `[verify_package_docs]` stderr prefix; dual-contract notes in `accrue/guides/testing.md`; forward-coupling doc for OPS-03..05.

**Verification:** `32-VERIFICATION.md` through `36-VERIFICATION.md` (all **passed**).

**Milestone audit:** [`milestones/v1.7-MILESTONE-AUDIT.md`](milestones/v1.7-MILESTONE-AUDIT.md) — **passed** (refreshed 2026-04-21).

**Known deferred items at close:** same **audit-open** carry-forward as prior closes (2 missing quick-task stubs + Phase 21 UAT metadata); see `.planning/STATE.md` § Deferred Items.

**Archives:**

- Roadmap: [`milestones/v1.7-ROADMAP.md`](milestones/v1.7-ROADMAP.md)
- Requirements: [`milestones/v1.7-REQUIREMENTS.md`](milestones/v1.7-REQUIREMENTS.md)
- Audit: [`milestones/v1.7-MILESTONE-AUDIT.md`](milestones/v1.7-MILESTONE-AUDIT.md)

**Git tag:** `v1.7`

---

## v1.6 Admin UI / UX polish (Shipped: 2026-04-20)

**Phases completed:** 5 phases (25–29), 16 plans

**Key accomplishments:**

- Maintainer route matrix, component coverage vs `ComponentKitchenLive`, and Phase 20/21 UI-SPEC alignment tables shipped for v1.6 (INV-01..03); see **`.planning/milestones/v1.6-ROADMAP.md`** — prior **`25-admin-ux-inventory`** tree in **git history** after **2026-04-23** `.planning/phases/` prune.
- Money indexes, detail pages, and webhook surfaces aligned to `ax-*` hierarchy and typography; theme tokens default with documented exceptions (UX-01..04).
- Plain-language empty/error/confirm copy plus `AccrueAdmin.Copy` module for stable Playwright and LiveView literals (COPY-01..03).
- Step-up focus, table captions on customers/webhooks, VERIFY-01 axe (serious/critical) on mounted admin, and verification notes for contrast (A11Y-01..04).
- Mobile overflow/nav assertions, `verify01-admin-mobile.spec.js`, and README **Mounted admin — mobile shell** documentation for VERIFY-01 (MOB-01..03).

**Verification:** Phase `25-VERIFICATION.md`, `26-VERIFICATION.md`, `28-VERIFICATION.md`, `29-VERIFICATION.md`; host Playwright mobile + desktop gates per existing CI.

**Known deferred items at close:** 3 (see `.planning/STATE.md` § Deferred Items — `audit-open` at milestone close, acknowledged under yolo workflow).

**Archives:**

- Roadmap: [`milestones/v1.6-ROADMAP.md`](milestones/v1.6-ROADMAP.md)
- Requirements: [`milestones/v1.6-REQUIREMENTS.md`](milestones/v1.6-REQUIREMENTS.md)

---

## v1.6 audit gap closure — post-ship (Closed: 2026-04-21)

**Phases completed:** 2 phases (30–31), 5 plans (2 + 3)

**Key accomplishments:**

- **Phase 30 — Audit corpus:** COPY-01..03 requirement coverage table added to `27-VERIFICATION.md`; `requirements-completed` YAML backfilled on all Phase **26** and **29** plan summaries for strict 3-source traceability.
- **Phase 31 — Advisory integration:** VERIFY-01 README/CI contract enforces mobile spec anchors and `npm run e2e:mobile`; step-up modal operator chrome uses `AccrueAdmin.Copy`; fixture Playwright + `accrue_admin` browser workflow + README align on host VERIFY-01 as the merge-blocking mounted-admin path.

**Verification:** Phase summaries `30-01`, `30-02`, `31-01`..`31-03`; milestone audit refreshed to **passed** in [`milestones/v1.6-MILESTONE-AUDIT.md`](milestones/v1.6-MILESTONE-AUDIT.md).

**Known deferred items at planning line close:** 3 (`audit-open` 2026-04-21 — same carry-forward class as v1.6 ship: Phase 21 UAT metadata + two missing quick-task stubs; acknowledged per `/gsd-complete-milestone`, see `.planning/STATE.md` § Deferred Items).

**Git tag:** Existing **`v1.6`** tag unchanged (no duplicate tag); this slice is planning/audit closure only.

---

## v1.5 Adoption proof hardening (Shipped: 2026-04-18)

**Phases completed:** 1 phase (24), documentation-only execution

**Key accomplishments:**

- Host adoption proof matrix (`examples/accrue_host/docs/adoption-proof-matrix.md`) tying Fake VERIFY-01, bounded/full ExUnit, Playwright, and advisory Stripe test-mode parity.
- Evaluator screen-recording checklist (`evaluator-walkthrough-script.md`) linked from the host README.
- README VERIFY-01 contract extended; CI job display name clarifies Stripe test mode; `accrue/guides/testing.md` and `guides/testing-live-stripe.md` cross-linked for contributor clarity.

**Verification:** `verify_verify01_readme_contract.sh` + existing `mix test` for `accrue` docs guide tests.

**Known deferred items at close:** 3 (see `.planning/STATE.md` § Deferred Items — `audit-open` carry-forward).

**Archives:**

- Roadmap: [`milestones/v1.5-ROADMAP.md`](milestones/v1.5-ROADMAP.md)
- Requirements: [`milestones/v1.5-REQUIREMENTS.md`](milestones/v1.5-REQUIREMENTS.md)

---

## v1.4 Ecosystem stability + demo visuals (Shipped: 2026-04-17)

**Phases completed:** 1 phase (23), 2 plans

**Key accomplishments:**

- `lattice_stripe` lockfile refresh across monorepo packages on latest 1.1.x.
- Visual walkthrough (`e2e:visuals`), CI screenshot artifact documentation, committed real `accrue_admin` esbuild static bundle for mounted LiveView.

**Archives:** v1.4 requirements captured historically in git; see `PROJECT.md` Shipped v1.4 section.

---

## v1.3 Tax + Organization Billing (Shipped: 2026-04-17)

**Phases completed:** 5 phases (18–22), 23 plans

**Key accomplishments:**

- Stripe Tax core with automatic-tax projections, checkout parity, and Fake-backed regression coverage.
- Customer tax-location capture/validation, invalid-location recovery, finalization-failure surfacing, and rollout-safety documentation (including non-retroactive Stripe Tax enablement).
- Sigra-first organization billing in `examples/accrue_host` with active-organization scope, row-scoped admin queries, webhook replay proof, and cross-org denial UX.
- Admin/host UX proof: BillingPresentation, money-index signals, tenant chrome, Tax & ownership card, README VERIFY-01 + CI `host-integration` contract.
- Finance handoff guide (`accrue/guides/finance-handoff.md`) for Stripe Revenue Recognition, Sigma, Data Pipeline, audit-ledger positioning, and explicit non-accounting boundaries; doc contract test.

**Verification:**

- Milestone audit: [`milestones/v1.3-MILESTONE-AUDIT.md`](milestones/v1.3-MILESTONE-AUDIT.md) (passed; see STATE.md for acknowledged `audit-open` carry-forward).
- VERIFY-01: CI-backed host integration + `mix verify.full`; Phase 22 doc test for finance guide.

**Known deferred items at close:** see `.planning/STATE.md` § Deferred Items (quick-task stubs; GSD audit tooling flag on Phase 21 UAT).

**Archives:**

- Roadmap: [`milestones/v1.3-ROADMAP.md`](milestones/v1.3-ROADMAP.md)
- Requirements: [`milestones/v1.3-REQUIREMENTS.md`](milestones/v1.3-REQUIREMENTS.md)
- Audit: [`milestones/v1.3-MILESTONE-AUDIT.md`](milestones/v1.3-MILESTONE-AUDIT.md)

---

## v1.2 Adoption + Trust (Shipped: 2026-04-17)

**Phases completed:** 5 phases, 13 plans, 26 tasks

**Key accomplishments:**

- Manifest-backed demo modes with host-local `mix verify` and `mix verify.full`, plus a repo-root wrapper that now delegates to the same full gate
- Manifest-backed tutorial parity tests plus a narrow shell verifier for command labels, links, anchors, and package versions
- A Fake-first host tutorial, mirrored First Hour guide, and compact package README that now teach one coherent subscription, webhook, admin-inspection, and proof flow
- Root repository front door with a proof-backed package map, stable public setup boundaries, and downstream admin positioning
- Structured GitHub issue intake with no-secrets warnings, private security routing, and public-boundary support taxonomy
- Release guidance that locks Fake as the required deterministic lane while Stripe test mode and live Stripe stay separate provider-parity and advisory checks
- Checked-in trust review plus executable leakage and release-language contracts for trust evidence, secret-safe docs, and failure-only retained artifacts
- Seeded webhook latency smoke in `mix verify` plus desktop/mobile admin trust coverage with blocking Axe and responsiveness checks
- CI now encodes the support floor, primary target, advisory cells, and Phase 15 host trust artifact policy inside the existing workflow
- Ranked Phase 16 expansion decisions with a checked-in recommendation artifact, ExUnit docs contract, and artifact-first validation map
- Phase 16 verification evidence plus durable roadmap, requirements, and project guidance for the ranked Stripe Tax, org billing, revenue/export, and second-processor recommendations
- Exact ranked candidate-to-outcome docs contract for the Phase 16 expansion recommendation
- Canonical-demo bookkeeping is closed, host browser seed cleanup is fixture-scoped, and release/contributor docs now track the current trust lanes only

**Verification:**

- Milestone audit: 23/23 requirements, 4/4 pre-cleanup phases, 23/23 integrations, 6/6 flows; non-critical tech debt closed by Phase 17.
- Phase 17 verification: 5/5 must-haves passed after traceability cleanup.
- Security audit: 5/5 Phase 17 threats closed; `threats_open: 0`.

**Deferred / carry-forward:**

- Recommended next implementation candidate: Stripe Tax support.
- Backlog candidates: Organization / multi-tenant billing and Revenue recognition / exports.
- Planted seed: Official second processor adapter.

**Archives:**

- Roadmap archive: [`milestones/v1.2-ROADMAP.md`](milestones/v1.2-ROADMAP.md)
- Requirements archive: [`milestones/v1.2-REQUIREMENTS.md`](milestones/v1.2-REQUIREMENTS.md)
- Audit archive: [`milestones/v1.2-MILESTONE-AUDIT.md`](milestones/v1.2-MILESTONE-AUDIT.md)

---

## v1.1 Stabilization + Adoption (Shipped: 2026-04-17)

**Delivered:** Real host-app proof, CI integration gate, hermetic host-flow tests, and first-user DX/docs stabilization for the published Accrue packages.

**Phases completed:** 10-12 plus 11.1 (4 phases, 22 plans, 42 tasks)

**Key accomplishments:**

- Built `examples/accrue_host` as a realistic Phoenix dogfood app using the public installer, generated billing facade, scoped webhook route, Fake processor, and mounted `accrue_admin`.
- Proved signed-in billing, signed webhook ingest, admin inspect/replay, audit events, clean-checkout rebuild, and local boot paths with executable host tests.
- Promoted the host-app proof into CI with a Playwright browser gate, retained failure artifacts, ordered release jobs, Hex-mode smoke validation, and warning/error annotation sweeps.
- Closed the audit-discovered host-flow hermeticity gap by making focused subscription/webhook/admin proof files self-isolating outside the canonical UAT wrapper.
- Hardened first-user DX with installer no-clobber reruns, conflict sidecars, setup diagnostics, host-first First Hour/troubleshooting docs, strict package-doc verification, and correct `:webhook_signing_secrets` guidance.

**Verification:**

- Milestone audit: 21/21 scoped requirements, 4/4 phases, 21/21 integrations, 6/6 flows.
- Status: tech debt only; no requirement, integration, or flow blockers.
- Audit archive: [`milestones/v1.1-MILESTONE-AUDIT.md`](milestones/v1.1-MILESTONE-AUDIT.md)

**Deferred / carry-forward:**

- Adoption assets, quality hardening, and expansion discovery remain candidate next-milestone themes.
- Known debt at close: requirements traceability drift in the archived source, Phase 11.1 validation metadata cleanup, and legacy raw browser smoke retirement.

**Archives:**

- Roadmap archive: [`milestones/v1.1-ROADMAP.md`](milestones/v1.1-ROADMAP.md)
- Requirements archive: [`milestones/v1.1-REQUIREMENTS.md`](milestones/v1.1-REQUIREMENTS.md)
- Audit archive: [`milestones/v1.1-MILESTONE-AUDIT.md`](milestones/v1.1-MILESTONE-AUDIT.md)

---

## v1.0 Initial Release (Shipped: 2026-04-16)

**Status:** shipped  
**Public package versions:** `accrue` 0.1.2 and `accrue_admin` 0.1.2  
**Phases completed:** 9 phases, 69 plans, 117 tasks  
**Git range:** `3feb44f` through `e93efd0`

### Key Accomplishments

- Built the core Accrue billing domain: money safety, processor abstraction, Fake processor, polymorphic customers, subscriptions, invoices, charges, refunds, coupons, payment methods, checkout, portal, and Stripe Connect support.
- Shipped hardened webhook infrastructure with scoped raw-body capture, signature verification, transactional ingest, Oban dispatch, DLQ/replay tooling, out-of-order reconciliation, and event-ledger history.
- Added customer communication surfaces: transactional email catalogue, shared HEEx rendering, PDF adapters, branded invoice layouts, storage abstraction, and test assertion helpers.
- Delivered `accrue_admin` as a companion Phoenix LiveView package with dashboard, list/detail pages, destructive-action step-up, webhook inspector, replay controls, Connect administration, and dev-only Fake tools.
- Built installer and host-app DX: `mix accrue.install`, route/auth/test snippets, public `Accrue.Test` helpers, OpenTelemetry spans, and Fake-first testing documentation.
- Set up public OSS release infrastructure: CI matrix with warnings-as-errors, Credo, Dialyzer, docs, Hex audit, Release Please, Hex publishing, changelogs, ExDoc/HexDocs, MIT license, contributing, conduct, and security policies.

### Verification

- Phase 09 verification passed 12/12 must-have checks.
- Release Please PR #3 published `accrue` 0.1.2.
- Release Please PR #4 published `accrue_admin` 0.1.2.
- Main CI, Browser UAT, and Release Please completed successfully after both release merges.
- GitHub annotation sweeps found no warnings or errors, only the expected Browser UAT notice.
- HexDocs pages were checked after the docs hotfix and show `~> 0.1.2` snippets with internal guide links.

### Archives

- Roadmap archive: [`milestones/v1.0-ROADMAP.md`](milestones/v1.0-ROADMAP.md)
- Requirements archive: [`milestones/v1.0-REQUIREMENTS.md`](milestones/v1.0-REQUIREMENTS.md)
- Phase execution history: [`milestones/v1.0-phases/`](milestones/v1.0-phases/)

### Deferred Items

- No open GSD artifacts were reported by the pre-close audit.
- No standalone `.planning/v1.0-MILESTONE-AUDIT.md` existed at close. Phase-level verification, validation, release CI, Hex publishing, and post-release HexDocs checks were used as closure evidence.

---
