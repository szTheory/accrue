# Candidate source inventory

The [canonical ledger](273-SOURCE-INVENTORY.json) reconciles the published linked-package baseline with the complete local source snapshot. It contains every Git change tuple, grouped completion references with content digests, path-level roles and dispositions, and the historical PR evidence. The checker derives its authority from the pinned objects, independently of the current checkout or branch name.

| Identity | Value |
|---|---|
| Published base | `20a3982c2b0fe834773efcd7be803d19981a2b26` |
| Shared published tags | `accrue-v1.7.0`, `accrue_admin-v1.7.0`, `accrue_portal-v1.7.0` |
| Candidate source snapshot | `fba997d62ebda741350fe0c5cd8f7829bb1bbe4d` |
| Descriptive source branch | `gsd/phase-252-production-backed-subscription-stories` |
| Comparison | `git diff --name-status -z --find-renames <base> <candidate> --` |
| Package boundary | `accrue/`, `accrue_admin/`, `accrue_portal/` |

## Exact coverage and dispositions

The comparison has **9,822 change tuples**: 407 package tuples and 9,415 repository tuples. Package counts remain 17 Core, 388 Admin and 2 Portal. The repository partition contains 9,098 planning records and 317 other records. There are 86 repository renames and no package renames; the 9,822 tuples therefore preserve 9,908 source/destination endpoint occurrences. Endpoint occurrences include rename sources, while the initial scouting count counted destination records. Cross-package renames are supported by the checker even though this candidate contains none.

| Package role | Tuples | Disposition |
|---|---:|---|
| Production source | 93 | Completed Admin work or explicit source-specific disposition |
| Host migration | 1 | Event UTC quick task |
| Shipped assets | 14 | Generated bundles, profile marks, fonts and licenses |
| Package documentation | 6 | Branding, onboarding and release/migration guidance |
| Package/build support | 7 | Build configuration and dev/test isolation |
| Regression tests and baselines | 183 | Supporting verification; not claimed as runtime implementation |
| Asset source | 18 | Source for the shipped/generated Admin presentation |
| Storybook support | 25 | Dev/test specimen and scenario implementation |
| Historical render evidence | 57 | Retained tracked review evidence, excluded by Hex file allowlist |
| Development lockfiles | 3 | Exact local dependency resolutions; successor gates must test these |

The 115 proof groups pair a relevant source record with its completed phase summary. There are 298 literal-path mappings and 109 explicit dispositions. Literal-path mappings prove that the cited record names the path; they do not prove that historical tests verify the current source. Explicit dispositions explain the changed path and consequence, retain the last modifying commit, and verify both ancestor reachability and that the commit actually touches the path. Structural checks do not replace independent semantic review of these explanations.

Eight production paths use explicit dispositions: the invoice email footer; shared Disclosure, TaxOwnershipCard, Tooltip and WebhookEndpoint presentations; legacy Storybook redirects; Event presentation labels; and centralized StepUp errors. Disclosure adds a reusable `<summary>` trigger for native `<details>` parents, which own open state. WebhookEndpoint adds provider endpoint labels and Test/Unknown mode badges; it does not render a URL. Their row-level explanations describe the actual delta rather than attributing unrecorded work to a generic phase. The paired completion record supplies the adjacent completed work; the exact retained source change is an explicit disposition. No new implementation or removal was performed during this audit.

The three lockfiles retain Ecto 3.14.3, Phoenix LiveView 1.1.34 and Plug 1.20.4; Admin/Portal also advance Ecto SQL from 3.13.5 to 3.14.0. These are local reproduction inputs, not a new package dependency constraint. They remain subject to Phase 275's exact-candidate gates. Admin's narrowly scoped Dialyzer ignores are documented dev/test Storybook shapes, not a blanket suppression of production diagnostics.

The 57 `accrue_admin/tmp` records are already tracked historical artifacts. The Admin package allowlist in `accrue_admin/mix.exs` includes `lib config guides priv/static mix.exs README* LICENSE* CHANGELOG*`, so `tmp`, tests, E2E, assets and Storybook source do not enter the Hex archive through that allowlist. Preserve these earlier immutable records; Phase 274 independently verifies the actual built package manifest. Their presence is not a reason to delete evidence or pretend they are shipped source.

Repository changes are kept in `repository_changes`: planning evidence (9,098), root Storybook specimens (103), local tooling (80), workflow definitions (2), example host paths (10), and other repository/brandbook support (122). Every tuple has a disposition reason. These paths support the completed program and remain outside the three package roots; their presence does not establish a package payload or current CI pass.

## Completed source work

| Work | Completion authority | Candidate inclusion and evidence limit |
|---|---|---|
| v1.68 | [Milestone record](../../MILESTONES.md), completed Phase 252–254 records | Local milestone tag is an ancestor; override closeout produced no separate milestone audit |
| v1.69 | [Audit](../../milestones/v1.69-MILESTONE-AUDIT.md) | Tag is an ancestor; accepted visual gaps and unmeasured comprehension remain |
| v1.70 | [Audit](../../milestones/v1.70-MILESTONE-AUDIT.md) | Tag is an ancestor; source completion is distinct from release readiness |
| v1.71 | [Audit](../../milestones/v1.71-MILESTONE-AUDIT.md) | Tag is an ancestor; local implementation/verification evidence |
| v1.72 | [Audit](../../milestones/v1.72-MILESTONE-AUDIT.md) | Tag is an ancestor; local implementation/verification evidence |
| v1.73 | [Audit](../../milestones/v1.73-MILESTONE-AUDIT.md) | Tag is an ancestor; accepted owner baseline is preserved |
| Event UTC | [Quick-task summary](../../quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md) | Migration source commit is an ancestor; corrects new writes after host migration, with historical shifts retained as a limit |

Each exact completion commit, evidence content digest, and accepted limit is retained in `completed_source_work`. The v1.68 milestone-index bytes are read from the pinned candidate Git tree, so unrelated later additions to the working-tree index do not retarget historical proof. Package row groups point to the relevant completed phase or quick task; the checker requires a supported same-identity summary with authoritative completion metadata. Git history corroborates those mappings.

## Historical PR and CI evidence

[PR #58](https://github.com/szTheory/accrue/pull/58) remains the older Phase 254 draft. Its recorded head is `48500df706abda8afbf760c49bf5fb0f18f00625`.

| Workflow | Recorded overall outcome | Tested SHA | Source |
|---|---|---|---|
| CI | failure | `48500df706abda8afbf760c49bf5fb0f18f00625` | [Run 41763455384](https://github.com/szTheory/accrue/actions/runs/41763455384), archived Phase 254 verification |
| AccrueAdmin Browser UAT | success | `48500df706abda8afbf760c49bf5fb0f18f00625` | [Run 41763455382](https://github.com/szTheory/accrue/actions/runs/41763455382), archived Phase 254 UAT |

The failed CI workflow contains successful owner jobs; their success does not change the overall workflow conclusion. Both records have `candidate_applicable: false` because their tested SHA differs. They verify neither this source snapshot nor Phase 274's successor. This phase performed no remote mutation or remote check dispatch; its historical facts reuse the already retrieved, SHA-bound evidence.

## Reproduction and successor handoff

Run `node scripts/ci/verify_candidate_lineage.mjs --check`. It validates full SHA/tag identity, exact complete tuple membership and ordering, both rename owners, evidence references and digests, completion relevance, explicit dispositions, source ancestry and the two historical outcomes. It never fetches, changes refs, resolves the candidate from current HEAD, or writes a success artifact. Valid UTF-8 filenames preserve tabs, newlines, spaces, Unicode and leading dashes. Unsupported invalid UTF-8 bytes fail explicitly before evidence is accepted.

Phase 274 changes linked release metadata and verifies package/migration delivery. Its resulting immutable commit must replace this source snapshot for Phase 275 release gates. This inventory remains valid as the pinned source-lineage record; a successor delta must explain subsequent package changes. Public merge and publication remain a separate release decision.

## Current verification and controls

The focused Node suite after review fixes completed in 17.22 seconds, with no failures, skips or pending tests. It exercises real Git empty/single/change/rename comparisons; tabs, newlines, spaces, Unicode and leading dashes; cross-package rename endpoints; explicit rejection of invalid UTF-8 bytes from a raw Git tree; deterministic sorting and zero-padded rename scores; fixed revisions after branch advancement; and 26 independent malformed-ledger controls. Completion substitutions with unrelated research or a completed quick task fail while every current phase/quick-task identity passes. Later milestone bookkeeping leaves the pinned Git proof valid; altered bound bytes/assertions fail. A real CLI clean copy passes, a corrupted copy and interrupted/partial JSON fail, and the checker leaves both subject and canonical evidence unchanged. Canonical ledger/source loading works with an archived-only phase; traversal, missing/ambiguous artifacts and symlink escape are rejected. The fixture harness confirms all six owned temporary roots were removed in finally blocks.

The final pinned ledger check completes in under one second on this checkout. Repeated explicit-disposition commit proof is read once per unique commit inside a check; this avoids redundant Git process setup without changing the asserted ancestry/path facts. No recurring CI lane or dependency was added. These timings describe local verifier feedback only and do not claim remote CI performance.
