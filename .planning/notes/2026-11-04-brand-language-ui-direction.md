# Accrue brand, language, and UI direction

**Captured:** 2026-11-04  
**Status:** Durable working context for upcoming planning and implementation.  
**Provenance:** User direction and follow-ups in the 2026-11-04 session; [brandbook-v2/BRAND.md](../../brandbook-v2/BRAND.md), `brandbook-v2/brand.json`, and `brandbook-v2/tokens.json`; [brand-and-language-review.md](brand-and-language-review.md); read-only repository searches and source inspection on 2026-11-04; Fablebook's unreleased design documents in `/private/tmp/fablebook-phase-01.1.1.6-docs`.

This note keeps the owner's direction, brand-book rules, verified code facts, recommendations, and unresolved product decisions separate. Search counts below describe the README, product record, package READMEs and guides, root guides, example-host README, and relevant UI source; they are not a claim that every repository file was exhaustively searched.

## Owner direction

- Treat the new brand book as the current high-quality north star for brand-related choices: voice, tone, UX microcopy, imagery, color, typography, and motion. Apply its guidance with judgment where product behavior or audience needs require nuance. Move off the old identity as soon as a clean phase boundary allows; do not keep designing toward the old book. Keep the old `brandbook/` in place until the owner confirms the switch is complete.
- Map audience jobs, personas, user flows, and information hierarchy before broad screen redesign. Start the brand transition as soon as practical, and avoid spending time making soon-to-be-reworked screens satisfy presentation checks that are likely to become obsolete.
- Use Phoenix Storybook to make the current UI inspectable by realistic states: small controls, related patterns, areas/sections, and whole screens and flows. Include empty, failure, boundary, long-content, and other meaningful situations.
- Keep Phoenix Storybook's own shell (header, navigation, canvas, and source panels) visually native to Phoenix Storybook. Apply Accrue's brandbook to Accrue-owned content inside its stories: primitives, patterns, areas, screens, flows, and rendered Admin examples. This boundary was clarified by the owner on 2026-11-09 to avoid confusing the documentation tool with the product and to prevent redundant shell-specific branding work.
- Fablebook is under development and is not ready to replace Phoenix Storybook, but its useful ideas can guide our process now: jobs and scenarios first, explicit hierarchy from primitives through screens, and realistic state coverage. Adopt those ideas without depending on Fablebook tooling; migrate only after its written readiness criteria are met.
- The current UI is a useful starting point, not a finished target. Aim for excellent quality through iteration. Preserve checks that protect behavior, accessibility, security, and data correctness; defer presentation-only findings when redesign will replace the relevant UI.
- Clean up AI-sounding copy and domain language across the README, package pitch, docs, UI, and examples as part of a coherent audience/job-based pass. Keep user-facing examples, fixtures, and terminology clear. Preserve public APIs, code identifiers, and accurate technical vocabulary; don't mechanically rewrite every occurrence. Consider Vale later if stable, agreed copy rules would benefit from automated checks.
- Review code comments for low-value AI-sounding narration. Remove comments where the code is self-documenting; retain comments that explain non-obvious intent, invariants, tradeoffs, safety constraints, or public behavior.
- The example host is framed as a team project/task-tracking SaaS (see `examples/accrue_host/lib/accrue_host/demo_brand.ex` and its home screen), while Accrue demonstrates billing. Give that demo a plain, self-explanatory name that signals its domain. Taskly is acceptable to the owner, but not mandatory; choose the final name during the coordinated demo/brand pass rather than preserving “Cadence” just because it is established. Names used only in test fixtures are lower stakes; names and examples visible in the demo app or documentation should be clear and should not make users mentally translate an abstract name into the product domain.
- Treat the language review as researched input and validate each recommendation as work is planned. Coordinate copy/domain-language changes with the UX refresh so we do not polish the old interface only to rewrite it again.

## Brandbook v2: verified facts and boundaries

- `brandbook-v2/BRAND.md` is the LLM-facing source; `brand.json` and `tokens.json` provide structured rules and tokens. The new palette is Ledger Paper `#F3EEDF`, Ledger Green `#17392D`, Line Green `#3F8A68`, with separate semantic status colors. Line Green is a graphic accent, not small text. The new type families are Besley, Public Sans, and IBM Plex Mono; their OFL license files are included. Cobalt is removed from the new identity.
- `:admin_branding` is a real Admin configuration option in `accrue/lib/accrue/config.ex`, but it is an override bundle (name, logo URL, accent color, theme), not a full brand-theme contract or a separate white-label switch. Current Admin defaults and assets still use the old identity.
- The customer Portal uses the host-facing `:branding` configuration. Keep the Portal host-branded; do not apply Accrue's corporate palette to customer pages by default.
- The Admin's old stair mark, Geist fonts, cobalt defaults, and legacy tokens are still used by runtime code/build assets. README, favicon, HexDocs and social/Hex assets also need a coordinated inventory during a later migration. Preserve `brandbook/` until the owner confirms retirement.
- A full switch has practical risks: contrast for semantic/status colors, font-license notice retention, font subsets and package size, copied assets and ExDoc wiring, customer-brand compatibility, and old snapshots/tests that encode colors, logos, or fonts. Recheck the actual asset set before implementation; do not treat the brandbook's files as already integrated.

## Language audit: findings from real searches

The suggested grep is a starting point, not a reliable count by itself. In `README.md` plus root `guides/`, `proof path`, `fake-backed`, `billing state`, and `projection` match 12 lines and 18 total occurrences (1, 8, 1, and 8 respectively). In the broader current-doc search, the findings below were verified:

| Review-note item | Current evidence | Disposition |
|---|---|---|
| Mix/tool capitalization | No current `mix tasks` or prose `run mix verify` hits in README/root guides. Nearby current examples are correct literal commands (`examples/accrue_host/README.md:451`) and a technical “Mix task allowlist” (`:548`). | Already fixed or overbroad; retain lowercase `mix` in commands. |
| Fake processor / Fake-backed | 12 “Fake processor”, 28 “Fake-backed”, and 17 “the Fake” matches in current docs (overlapping searches); README, package pitch, and Stripe testing guide contain examples. | Confirmed for pitch copy; retain `Accrue.Processor.Fake` and exact test/CI lane wording in technical docs. |
| Proof path → demo app | “Proof path” occurs 7 times; “proof you can run” occurs 0 times. Current uses describe verification/evidence, including `README.md:9` and `examples/accrue_host/README.md:447`. | Blanket replacement is wrong: a proof path is not a demo app. Use “demo app” only for the actual runnable example. |
| Observed/confirmed → Paid/Pending | 8 doc uses of observed/confirmed; Admin has 6 “Outcome not confirmed” messages, including invoice and subscription LiveViews. | Blanket replacement is wrong: these describe uncertainty/evidence, not a payment status. |
| Not known/evidence missing → No update | Exact source wording found: 0; “stale” has 27 broad matches. Current Admin copy includes “No snapshot yet” and “Snapshot unavailable”; webhook read failure has distinct copy. | Unverified and too broad; use “No update” only for the specific missing processor update state. |
| Projection → records in your database | “Projection” occurs 59 times in docs; 28 matches in Admin/Portal source, including visible Admin loading messages in `accrue_admin/lib/accrue_admin/copy.ex`. Architecture defines the term in `accrue/guides/architecture.md:55–57`. | Confirmed for user-facing loading copy; retain in architecture and API descriptions. |
| Billing state → subscriptions, invoices and payments | “Billing state” occurs 17 times. The old tagline appears in `README.md:3`, `accrue/README.md:3`, and `accrue/mix.exs:17`. | Confirmed for tagline/search copy; do not mechanically replace every descriptive use. |
| Payment provider → payment processor | “Payment provider” has 0 current-doc hits; “processor” has 232, including `Accrue.Processor`, `:processor`, and architecture/API names. | Blanket replacement is wrong. Expand to “payment processor” in introductory prose where it helps. |
| Operators → support and billing staff | “Operator(s)” occurs 206 times in docs and 22 in Admin/Portal source. `PRODUCT.md:12–13,34–35` defines an operator role/access boundary. | Blanket replacement is wrong. Use the clearer audience phrase in general copy; retain the role where authorization/ownership is meant. |
| Billing facade → app's own module | 13 current-doc uses, including `README.md:5`, `PRODUCT.md`, and `accrue_admin/README.md`; `Accrue.Billing` and architecture tests use the term. | Simplify the pitch; retain “facade” in architecture/API context. |
| Append-only event ledger → never lose a billing event | One exact current-doc match, `accrue/guides/email.md:62`, refers to `mailglass_events`, not Accrue billing events. | Already fixed for Accrue marketing copy; do not rewrite the unrelated Mailglass sentence. |
| Ownership boundaries / billing engine | 5 current-doc matches across the README, PRODUCT.md, and architecture/first-hour guides. | Simplify the landing-page pitch; preserve architecture explanations. |
| Mounted admin / ready-made Admin dashboard | “Mounted admin” occurs 11 times, mostly accurately describing route integration. Root README hero uses bare lowercase “admin” (`README.md:7`). | Clarify the product name on first mention; retain “mounted Admin” where it describes integration. |
| Host/parent/consumer/client | 47 “host app(s)”, 0 “parent app”, 10 “consumer(s)”, 21 “client(s)” in current docs. | Mostly already aligned. Keep consumer/client when naming a technical caller or browser client. |
| Entitlements → feature access | 154 “entitlements” hits in current docs, 56 in its dedicated guide; also public API/config names. | Add a plain-language gloss in descriptions; keep the term in feature/API docs. |
| Post webhook / uppercase POST | “Post one signed webhook” occurs twice; “start a subscription” occurs 0 times; uppercase HTTP `POST` appears 5 times. | “Send a signed webhook” is clearer in prose; keep uppercase `POST` for the HTTP method and exact examples. |
| No money moves | Exact phrase occurs 0 times in current docs. | Already fixed/no action. |

### Language rules for future cleanup

- Rewrite the first-screen pitch around what each audience needs to do; avoid replacing an accurate architecture term just because it is technical.
- Preserve public modules, config keys, field names, test-lane identities, HTTP method names, and provider-specific statuses. Gloss them for newcomers instead of renaming them.
- “Active” is not equivalent to “Paid.” Status language must say which object/provider state is known and what is still unconfirmed.
- Uppercase `POST` is a method name; lowercase “post” is ordinary prose. Capitalize `Mix` for the tool in prose and `mix` in literal commands.
- Do not add Vale just to enforce this set: no existing Vale setup was found, and the broad substitutions would flag valid technical language.

## Finding-by-finding decisions and recommendations

These are verified repository facts and recommendations, not decisions made by the owner:

1. **`business_name` defaults to “Accrue” — confirmed, consequential.** The default in `accrue/lib/accrue/config.ex:374` flows into invoice and Portal branding (`accrue/lib/accrue/invoice_renderer/rendro.ex:89,152`; `accrue_portal/lib/accrue_portal/brand_plug.ex:22`). Recommendation: agree that customer surfaces should use the host's identity; first document and warn, then consider requiring a host name only with an explicit compatibility/release decision.
2. **Currency display — partly confirmed; book's description is inaccurate.** Invoices/email are locale-aware; Admin has a locale-aware formatter (`accrue_admin/lib/accrue_admin/components/money_formatter.ex`); Portal checkout still formats fixed dollars and cents, and one plan-change preview forces `en`. Recommendation: show explicit currency in multi-currency Admin contexts; respect host/customer currency, locale, and precision in customer Portal/invoices/email. Fix Portal formatting in a separately scoped decision.
3. **Admin branding/white-label switch — product decision, current header claim is wrong.** `:admin_branding` overrides exist, but default behavior inherits host branding for compatibility; no version footer exists. Sidebar's `app_name` is an accessible label, not adjacent visible title. Recommendation: retain compatibility defaults for this line; decide the Accrue default, host override switch, and footer before implementing the brand migration, then reconcile the book with the chosen behavior.
4. **Demo app naming — mismatch confirmed; final name intentionally flexible.** The runnable host is currently called Cadence (`examples/accrue_host/README.md:1–4`, `examples/accrue_host/lib/accrue_host/demo_brand.ex`) and is presented as a team project/task-tracking product; the new book uses Taskly. The owner wants a name that immediately signals the demo's domain rather than an abstract or cute name. Taskly is acceptable, but a similarly clear name is fine. Recommendation: choose the plain domain-signaling name during the coordinated demo/brand pass and use it consistently in the app and brand-book examples.
5. **Customer examples — mismatch confirmed, low priority.** “Northwind Labs”/“Tidewater Systems” occur 13 times across six selected files; these are synthetic fixtures, not real customer data. “Acme Bakery”/“Riverside Dental” aren't in the runnable demo; the book's possessive is already correct. Recommendation: align the book with canonical demo data first; only rename demo fixtures if maintainers prefer that separately.
6. **Evaluator trust information — partly addressed.** Existing README/package docs link setup, release notes, upgrade, maturity/maintenance, and troubleshooting. The compact supported-version/support path is hard to find. Recommendation: add discoverable links backed by current compatibility metadata; do not imply an open-source trial.
7. **Audience-oriented pitch — confirmed stale copy.** README still uses the old tagline and phrases; the suggested terms match 18 occurrences across 12 lines in README/root guides. Recommendation: make a narrow README/package-description rewrite for developers, evaluators, and support/billing staff; preserve detailed proof and architecture sections.
8. **Admin status copy — partly confirmed.** Some empty-state explanations are verbose; no visible “Submit”/“OK” labels were found; existing “Observed” copy denotes advisory evidence. Recommendation: simplify explanatory status copy while retaining precise provider/entity statuses, uncertainty, and action consequences.
9. **Old brand assets — confirmed still active.** Sidebar/layout use the old mark/colors; Admin still packages Geist/legacy tokens; cobalt remains in config defaults. New fonts/logos/CSS are not wired into the inspected package or ExDoc build. Recommendation: plan a coordinated migration over Admin, Portal boundary, core docs/assets, HexDocs/social assets, contrast checks, snapshots, and package metadata. Keep this distinct from the copy cleanup.
10. **Designer jargon / Vale — no current issue found; future option.** The examples are ordinary/technical uses; no Vale config or glossary exists. Recommendation: do not add Vale just for these terms. Revisit it after preferred audience language and copy rules stabilize; use it if it can catch off-brand copy without flagging valid technical language.

## Fablebook direction (unreleased; design intent, not available capability)

Read from `/private/tmp/fablebook-phase-01.1.1.6-docs` on 2026-11-04; the worktree is ahead of the older `~/projects/fablebook` checkout. Its README describes an unreleased workbench with only a development mount check today. Its product/tooling is not ready, while the following process ideas are useful immediately:

1. Define personas and jobs using when/want/so statements.
2. Link scenarios and flows to the people/jobs/state; keep journeys as ordered scenarios and actions.
3. Organize examples from **Primitive → Pattern → Area → Screen**, and test realistic empty, error, boundary, long-text, and localized conditions.
4. Treat the brandbook as read-only source for a separate design canon; keep product-specific tokens separate.
5. Keep Phoenix Storybook as the live source until Fablebook's written clearance criteria are met; its intended importer maps Phoenix Storybook Variation to Scenario and VariationGroup to Group.

Source trail: `NORTH-STAR.md`, `docs/adr/0002-scenarios-are-plain-functions.md`, `docs/adr/0012-canon-format.md`, `docs/adr/0023-vocabulary-scenario-and-tiers.md`, and `.planning/intent/CLEARANCE.md` in that worktree. The Accrue-specific order above is a recommendation inferred from those docs and the owner's stated workflow.

## Phase 257 operator feedback and next-milestone priority

**Captured:** 2026-11-06 from the owner's walkthrough of the seeded Admin customer/subscription journey. This is one concrete owner observation, not a representative adopter study.

- The subscription detail felt overwhelmingly dense. The billed-owner display (`User` plus a raw identifier) did not explain who that person was or why the identifier mattered. Record this as an information-hierarchy and user-facing identity-context gap; retain exact technical identifiers where useful for investigation, but do not make a UUID the only operator-facing explanation.
- Make a comprehensive Admin inventory a **high-priority prerequisite before any further isolated or broad Admin UI polish**. Map audiences, jobs, personas, and ordered flows to every navigation area, section/subsection/group, reusable pattern, and screen. Catalogue those layers in Phoenix Storybook with realistic states, then review both individual pieces and whole flows for task fit, information order, ownership context, and domain language. This is intended to prevent isolated page polish from being redone when the wider system is understood.
- Apply `brandbook-v2` during that inventory and the subsequent redesign. Borrow Fablebook's jobs-first and Primitive → Pattern → Area → Screen organization ideas while Phoenix Storybook remains the working tool; do not make Fablebook tooling a dependency.
- The active v1.69 milestone contains the v2 Admin shell/profile (Phase 256), the comprehensive all-area inventory (urgent Phase 256.1), the customer/subscription investigation and gap closure (Phase 257), and demo/developer entry work (Phase 258). Phase 257's original implementation predates the insertion; keep its hierarchy gap open until Phase 256.1's inventory and customer/subscription audit establish a sound direction. This sequencing change was explicitly approved on 2026-11-06.
- The review server used the unset compatibility profile, so its lowercase legacy mark was not evidence of the v2 profile. Phase 256 added the opt-in v2 profile to preserve existing branding behavior; launch E2E visual reviews with `ACCRUE_ADMIN_E2E_BRAND_PROFILE=accrue` when the intent is to inspect Accrue's new identity. Removing the broken placeholder logo from the default E2E fixture does not itself switch profiles.

## Suggested GSD planning sequence

- v1.68 was archived on 2026-11-04 from `gsd/phase-252-production-backed-subscription-stories`; 12 previously acknowledged items were carried forward, and no new artifact-audit items were open. Phase 252's fresh UI audit is 19/24 with four presentation-only follow-ups. Carry these into refresh scope where still relevant instead of polishing screens likely to be replaced.
- Plan the next work around audience JTBD, persona/flow mapping, and content hierarchy. Use Phoenix Storybook to inventory primitives, patterns, page areas, and whole workflows against those jobs.
- Start the v2 transition at the earliest clean phase boundary, coordinating brand assets, clear demo naming, and high-impact public language. Align the detailed UI refresh to the JTBD/content work; preserve functionality checks while replacing or revising obsolete visual checks.
- Record Admin default/compatibility decisions and map the actual `:admin_branding`/Portal options; then migrate assets/tokens/fonts and update contrast, package, Docs, and visual evidence.
- Fold domain-language, README/package pitch, documentation, and code-comment cleanup into the new UI/docs work so copy reflects the audience map and brand book. Add a small glossary or Vale checks only if the approved language is stable enough to make them useful.
- Retire the old `brandbook/` only after the owner confirms the new system is adopted.

## Durable knowledge indexing status

This note is stored under `.planning/notes/` with its source links so it survives context changes. On 2026-11-04, `mempalace.enabled` was absent, the MemPalace CLI/MCP tools were unavailable, `graphify.enabled` was not true, and `.planning/graphs/` did not exist. No external/graph index was updated or silently enabled. If the owner wants the project's graph/LLM wiki populated, enable and initialize that facility as a distinct GSD setup choice, then index this note and the linked artifacts.
