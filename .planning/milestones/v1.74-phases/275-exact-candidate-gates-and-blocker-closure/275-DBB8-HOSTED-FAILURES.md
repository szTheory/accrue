# Phase 275: exact-SHA hosted results for candidate `dbb8fad9`

> **Superseded 2026-12-10.** This page records the `dbb8fad9` hosted failure as it stood on 2026-12-09, and that history is kept below. Every failure here was repaired in `dbb8fad9..226d936d2`. On the final candidate `226d936d2e078c78b0a1489c5e1c3682b326b372`, CI run 48585728747 and Browser UAT run 48585728725 both succeeded. See [275-HOSTED-EXACT-SHA-EVIDENCE.md](275-HOSTED-EXACT-SHA-EVIDENCE.md). The "Root cause status" column and the "Next steps" list below are no longer current; the resolution of each row is in the table at the end.

Candidate: `dbb8fad9294a85613d89d3d60850bd2593851e89` on draft PR #59 (`gsd/v174-filtered-candidate-lineage-evidence`).
Read 2026-12-09 after the owner accepted the token-exposure risk and lifted the credentialed-call pause.
Decision: **HOLD stays.** GATE-01 is failed on this exact SHA, not merely pending. No merge, no Hex publish, PR #58 untouched.

Runs (both `completed`, both `failure`, `headSha` = candidate):

- CI [48248179346](https://github.com/szTheory/accrue/actions/runs/48248179346)
- AccrueAdmin Browser UAT [48248179636](https://github.com/szTheory/accrue/actions/runs/48248179636)

The earlier local cohort (66 proved, 0 failed unique rows) did not predict these results. The local checkout carries untracked `node_modules`, `deps` and `.planning` files that a clean CI clone does not.

## Failures by cause

| Failure | Jobs | What the log shows | Root cause status |
|---|---|---|---|
| `accrue_admin` not `mix format`-clean | All four Release gate lanes (Floor 1.19.0, Primary 1.19.5 with and without OTel, advisory sigra) | `mix format --check-formatted` in `accrue_admin` lists unformatted lib and test files. `accrue` core format passed. | **Found. Fixed locally**, not pushed: commit `e70982eb7` on local branch `gsd/v174-repair-local` (isolated checkout `/private/tmp/accrue-v174-prfilter-20261208`), 20 files, formatter output only. |
| Browser UAT | AccrueAdmin Browser UAT | 133 failed, 207 passed, 92 skipped. Mostly "element(s) not found" and timeouts. Two failures are `ENOENT` for `.planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-CATALOG.json`; that file exists only under `.planning/milestones/v1.69-phases/` and the filtered candidate does not track it. | **Corrected after fan-out triage:** only 1 test is the `.planning` ENOENT. About 85-90 failures are legacy contract specs asserting pre-redesign DOM, 24 are lane-owned specs run without lane env (`PHASE252_E2E_*`), about 12 clear with `ACCRUE_ADMIN_E2E_BRAND_PROFILE=accrue`, 3 are fixture-count drift. Committed CSS/JS assets verified fresh. Last green hosted Browser UAT was 2026-11-04 (`48500df7`). |
| Phase 190 group contracts and Phase 192 hardening | Both jobs | `admin-group-contracts.spec.js:479` expects an invoice-ID heading (`19100000-0000-4000-8000-000000000003`) and times out. | **Cause found:** the spec assertion was changed by candidate commit `077418030` to expect the invoice UUID as heading; the page heading is the invoice number (`E2E-191-JPY-001`). Stale assertion, not a product regression. |
| Phase 200 guardrails | Admin Phase 200 deterministic guardrails | `StorybookCoverageTest` `setup_all` raised "Phase 252 test database identity is incomplete; refusing fixture reset". 99 tests, 0 failures, 55 invalid. | **Open.** Probably an environment value CI does not set; not yet identified. |
| D-32 script contract | Docs and bash contracts (shift-left) | 13 `scripts/ci/*.mjs` files "vacuous or failing under node --test" (exit 1), including `generate_phase253_acceptance`, `phase254_*`, `recompose_storybook_css.test`, `verify_candidate_lineage.test`, `verify_phase252_ci_contract.test`, `verify_phase253_compositions`, `verify_phase254_curation.test`. The log gives exit codes only. | **Open.** In a clean clone without dependencies, some fail on missing `@playwright/test` or `mix`; not confirmed to match CI. |
| Annotation sweep | Annotation sweep | Fails because the jobs above emit error annotations. | Expected to clear once the others pass. |

## Next steps (in order) — historical, superseded

1. Decide which `.planning` files the candidate must carry, or make the specs and scripts tolerate their absence.
2. Triage the remaining Browser UAT failures after step 1.
3. Identify the missing Phase 252 identity environment value for the Phase 200 job.
4. Run a full local cohort in a clean clone with dependencies installed.
5. Push (owner approval required; a new SHA restarts all hosted checks) and re-read exact-SHA results.

The Release Please readiness check and the Stripe test-mode workflow stay unrun until a baseline CI passes on one exact SHA.

## Resolution on `226d936d2` (added 2026-12-10)

| Failure (as of `dbb8fad9`) | Resolution | Hosted result on `226d936d2` |
|---|---|---|
| `accrue_admin` not `mix format`-clean | `e70982eb7` was pushed as part of the candidate; `83b0f1ef0` formats a later test. | All four Release gate cells succeeded. |
| Browser UAT (133 failures) | The six archived v1.69 files are now tracked (`7f9ed4489`). Pre-redesign expectations were updated to the shipped UI in the `test(admin)`, `test(e2e)`, and `test(host-e2e)` commits. Lane-owned specs were assigned to their launcher lane (`ba9458667`). The brand profile env was set (`8bb91e1eb`). Two catalog evidence-capture tests became opt-in (`eb1de432a`). | Browser UAT 48585728725 succeeded. |
| Phase 190 group contracts and Phase 192 hardening | `8bb91e1eb` asserts the invoice-number heading. | Both jobs succeeded. |
| Phase 200 guardrails ("Open" above) | `phase200:storybook` runs through the Phase 252 lab, so the DB-identity guard gets its identity; the guard is unchanged (`8bb91e1eb`). StorybookCoverageTest is lane-owned (`796d19a7c`). The job timeout was raised from 30 to 60 minutes after the passing gate was cancelled mid-run (`b5bb50710`). | `Admin Phase 200 deterministic guardrails` succeeded (1,734 s). |
| D-32 script contract ("Open" above) | The docs job installs the admin npm and hex dependencies (`8bb91e1eb`) and precompiles `accrue_admin` in the test env (`5d40778ab`). Four lineage tests skip loudly on filtered history and are required under `REQUIRE_HISTORY=1` (`47c5344d2`). | `Docs and bash contracts (shift-left)` succeeded. |
| Annotation sweep | No upstream error annotations remain. | `Annotation sweep` succeeded. |

The two opt-in and four history-dependent tests are recorded as an unresolved GATE-01 coverage item in [275-EXTERNAL-LIMITS.md](275-EXTERNAL-LIMITS.md). They are not counted as passes.
