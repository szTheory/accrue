# Phase 275: hosted exact-SHA evidence for candidate `226d936d2`

**Candidate:** `226d936d2e078c78b0a1489c5e1c3682b326b372`, the final head of [PR #59](https://github.com/szTheory/accrue/pull/59) (`gsd/v174-filtered-candidate-lineage-evidence`)
**Recorded:** 2026-12-10, from the public GitHub API (unauthenticated reads only)
**Supersedes:** the `dbb8fad9` hosted result in [275-DBB8-HOSTED-FAILURES.md](275-DBB8-HOSTED-FAILURES.md). Earlier local cohorts (`50b4cb31`, `dbb8fad9`) remain historical and are not evidence for this SHA.

## Runs bound to the exact SHA

| Run | Trigger | Conclusion | Jobs |
|---|---|---|---|
| CI [48585728747](https://github.com/szTheory/accrue/actions/runs/48585728747) | `pull_request` | `success` | 23 jobs: 19 success, 3 skipped, 1 failure. Skipped: Stripe test-mode parity (mandatory periodic), Stripe provider-proof trigger classifier, Stripe provider-proof incident reconciliation (provider jobs do not run on pull requests). Failure: `Admin UI ratchet guardrails [parked]` (see below). |
| AccrueAdmin Browser UAT [48585728725](https://github.com/szTheory/accrue/actions/runs/48585728725) | `pull_request` | `success` | `Browser UAT` success; `Mint visual baselines` skipped (dispatch-only). |
| CI [48592419586](https://github.com/szTheory/accrue/actions/runs/48592419586) | `workflow_dispatch`, `run_live_stripe=true` | `success` | 23 jobs: 22 success, 1 failure (the same parked lane). Includes Stripe test-mode parity (mandatory periodic), Stripe provider-proof trigger classifier, Stripe provider-proof incident reconciliation, and Phase 18 Stripe Tax gate, all success. |

Every required job in the PR run succeeded on this SHA: Docs and bash contracts (shift-left), Release manifest SSOT (REL-02), all four Release gate cells (Floor elixir 1.19.0 / OTP 28.0; Primary 1.19.5 / OTP 28.0 with and without OpenTelemetry; the advisory Sigra cell), Phase 18 Stripe Tax gate, iOS offline client compatibility, Admin drift and docs, Admin group contracts (Phase 190), Admin hardening guardrails (Phase 192), Admin Phase 200 deterministic guardrails, Admin UI ratchet self-tests, Host integration (required deterministic gate), Host Docker boot smoke, Playwright E2E shards 1–3, and Annotation sweep.

The required OTP 28.0 matrix and the app-backed browser and host lanes ran on GitHub-hosted runners. These were the 6 skipped and 181 non-run rows the local cohorts could not produce.

### What each run proves

- **CI `pull_request` run:** the required deterministic CI gates pass on the exact candidate. The annotation sweep passed, so no required upstream job emitted an error annotation.
- **Browser UAT `pull_request` run:** the Admin browser suite and the blocking visual-regression comparison pass on the exact candidate, against the baselines committed in `b18ce28ba`.
- **CI `workflow_dispatch` run:** the same gates passed again on the same SHA. Stripe test-mode provider evidence came from the existing dispatch input (`run_live_stripe=true`). The parity job ran against Stripe **test mode** only; no production credential was used.

## Provider incident issue

The `[provider-proof] recurring Stripe proof unhealthy` issue [#43](https://github.com/szTheory/accrue/issues/43) was not changed by the dispatch run. It is still `closed` and was last updated 2026-11-10T06:10:22Z. The reconciliation job succeeded and had no incident to open or reopen.

## Parked lane disposition

`Admin UI ratchet guardrails [parked]` failed in both CI runs. The job is declared non-blocking in `.github/workflows/ci.yml`, and its parked disposition is ship-window row 11, a recorded waiver. It is not a required gate and is **not counted as a pass**. The failure does not change the run conclusion and does not satisfy any other gate. Its required companion, `Admin UI ratchet self-tests`, which includes the parked-lane expiry trigger, passed.

## Visual baselines

Linux baselines were minted by AccrueAdmin Browser UAT `workflow_dispatch` run [48471846309](https://github.com/szTheory/accrue/actions/runs/48471846309) on `637dcf850da2669ca606826d1418244b3a19474d`. Its `Mint visual baselines` job succeeded. The run's overall conclusion is `failure` because its `Browser UAT` job compared against the pre-mint baselines. The minted baselines were committed in `b18ce28ba`.

The Phase 254 records were then re-attested to that mint in `721cb52e2`. DR-254-02 and DR-254-04 are recorded as not confirmed after the redesign, not as passes. The Phase 254 budget manifest digest was restamped in `2f8e04260` (DEV-254-28, maintainer-approved).

## Repair summary (`dbb8fad9` → `226d936d2`)

The repair is 83 commits, `dbb8fad9..226d936d2`, pushed to PR #59 in seven pushes. The groups below are a summary; the commit messages carry the detail.

- **Formatting and stale assertions:** `e70982eb7` (admin `mix format`) and `8bb91e1eb`. The Phase 190 spec now asserts the invoice-number heading. The Phase 200 storybook gate runs through the Phase 252 lab, so the DB-identity guard receives its identity; the guard is unchanged. Browser UAT sets `ACCRUE_ADMIN_E2E_BRAND_PROFILE=accrue`. The docs job installs the D-32 cohort dependencies.
- **Pre-redesign test expectations updated to the shipped UI:** most of the 48 `test(admin)`, `test(e2e)`, `test(host)`, and `test(host-e2e)` commits, for example `b73637235`..`ec7339e67` and `685cca626`..`91212fce4`.
- **Product fixes surfaced by the gates:** `a6e2d6ab5` (44px coarse-pointer actions), `2546ee94b` and `f6014ccf5` (WCAG 2.5.8 and 1.4.12 / 2.4.11), `08b366898`, `0a7dfa410`, `36b345b31` (dialyzer under OTP 28), `87fb62902`.
- **Evidence re-pins and regenerated projections:** `67b568d21`, `64e68f335`, `69d3e3f5f`, `e893b8301`, `02254f013`, `80c9e0af6`, `39a94417a`, `637dcf850`, `76a425da7`.
- **CI workflow changes:** `8bb91e1eb`, `5d40778ab`, `b5bb50710`, `2341fee1d`, `c179c643b`, `ab2d8fe10`. The workflow diff `dbb8fad9..226d936d2 -- .github` only adds env values, dependency-install and compile steps, and raises the Phase 200 job timeout from 30 to 60 minutes. It removes no job and step, and it adds no `continue-on-error` or advisory marker.

### Test-scope reclassifications

The repair moved some tests out of default hosted execution. Each one is documented in its commit and skips with a printed reason.

| Commit | Change | Where it still runs |
|---|---|---|
| `47c5344d2` | 4 `verify_candidate_lineage.test.mjs` tests skip when the pinned unfiltered history is absent, as on the filtered candidate. With `REQUIRE_HISTORY=1` they fail instead of skipping. | Local unfiltered release gate only, with `REQUIRE_HISTORY=1`. Not run in hosted CI. |
| `eb1de432a` | 2 catalog evidence-capture tests (the Phase 256.1 plan20 preflight and the about 17-minute catalog matrix) are opt-in through `ACCRUE_ADMIN_CATALOG_CAPTURE=1`. | Opt-in only. Not run in hosted CI. |
| `796d19a7c`, `03a5bd49b`, `ba9458667` | DB-backed StorybookCoverageTest and the lane-owned Phase 257.13/264/265 specs moved from default runs to their owning lanes. | Phase 200 / Phase 252 lab lanes and the isolated launcher lane. |

The last row moves execution rather than removing it. The first two rows reduce default hosted coverage by six tests. No record shows that this reduction is coverage-neutral, and the repair did not establish it. GATE-01's clause "coverage is not weakened" is therefore **not evidenced** for those six tests. The owner must accept these reclassifications as limits or run the tests on this SHA.

## Hosted critical path

| Run | Wall time | Longest job |
|---|---:|---|
| CI `pull_request` | 29m58s | Admin Phase 200 deterministic guardrails, 1,734 s (60-minute budget) |
| Browser UAT `pull_request` | 23m46s | Browser UAT, 1,422 s |
| CI `workflow_dispatch` | 37m20s | Admin Phase 200 deterministic guardrails, 2,193 s; the four release-gate cells took 986–1,156 s |

The Phase 200 guardrails job sets the CI critical path. The next longest jobs, Host integration (686 s) and Admin hardening (593 s), finish well before it. Any CI-latency work should start with that job. No optimization was applied.

## Release Please readiness (read-only)

`scripts/ci/verify_release_pr_readiness.sh` ran as a read-only dry run with `RELEASE_PR_READINESS_TARGET_BRANCH=main`, after PR #59 merged. It **passed all six assertions**:

- The plan bumps `accrue`, `accrue_admin`, and `accrue_portal` from `1.7.0` to `1.8.0`, with 7 planned file updates (3 `mix.exs`, 3 `CHANGELOG.md`, and the manifest).
- The commit window was not truncated: about 1,075 commits were examined against the configured `commit-search-depth` of 2,000.

The dry run read `main` at merge commit `9e25c4049`. `git diff 226d936d2 9e25c4049` is empty, so its tree is identical to the candidate. The dry-run log stays outside the repository; it contains no credential, and none was copied here. No release PR, branch, tag, label, or comment was created by this check.

## Main merge (recorded facts only)

PR #59 was merged into `main` with merge commit [`9e25c4049c655c2b8674d06e2abee43651509ede`](https://github.com/szTheory/accrue/commit/9e25c4049c655c2b8674d06e2abee43651509ede) at 2026-12-10T17:03:12Z. The owner had authorized merging when CI is green. A merge commit keeps `226d936d2` in `main`'s history.

Status of the merge-commit runs at the time of writing (public API, about 17:18Z):

- CI [48600598186](https://github.com/szTheory/accrue/actions/runs/48600598186): `in_progress`. No result recorded.
- AccrueAdmin Browser UAT [48600597938](https://github.com/szTheory/accrue/actions/runs/48600597938): `in_progress`. No result recorded.
- Release Please [48600598335](https://github.com/szTheory/accrue/actions/runs/48600598335): `completed` / **`failure`**. The `Run Release Please` step failed with exit code 1. The cause is not determined because step logs need authentication. The `Release PR wedge check` job succeeded, and the publish and linked-release-proof jobs were skipped.

No release PR was open at the time of writing; the only open PR was draft PR #58.

## Not done

- No Hex publish.
- No package version change; all three packages remain `1.7.0` in the repository.
- No release PR was merged, and none exists.
- No change to PR #58.
- No use of production Stripe credentials.

## Limits

- The merge-commit CI and Browser UAT results on `main` were pending at the time of writing.
- The Release Please workflow on `main` failed, so automation has not opened the 1.8.0 release PR. The cause is unknown here.
- Released-package consumer checks (installing published 1.8.0 packages into a host) cannot exist before publication.
- The six reclassified tests above did not run in hosted CI on this SHA.
- The Phase 275 local ledgers (`275-LOCAL-GATES.*`, `275-PR59-CANDIDATE-*`) describe the historical `50b4cb31` and `dbb8fad9` cohorts. Their per-attempt `evidence/<attempt>/` logs were not retained in the repository. Their `--verify` replay therefore cannot be rerun from the committed tree; the recorded accounting is historical only.
