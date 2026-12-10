# PR #59 candidate local evidence

**Candidate:** `dbb8fad9294a85613d89d3d60850bd2593851e89`  
**Branch:** `gsd/v174-filtered-candidate-lineage-evidence`  
**Pull request:** [#59](https://github.com/szTheory/accrue/pull/59)  
**State:** Local exact-source cohort complete; remote CI and provider evidence still pending.

> **Historical (2026-12-10).** This is the local record for `dbb8fad9`, which then failed hosted CI. The final candidate is `226d936d2`; see [275-HOSTED-EXACT-SHA-EVIDENCE.md](275-HOSTED-EXACT-SHA-EVIDENCE.md). The `pr59-dbb8fad9/` snapshot directory cited below was not committed to the repository and is not available from the repository tree.

This is a separate candidate stream from the shared worktree's earlier `50b4cb31` candidate. No `50b4` result is reused for `dbb8`. The exact candidate manifest, local ledger, Docker record, and executed logs are preserved in [`pr59-dbb8fad9/`](pr59-dbb8fad9/); the candidate runner's accounting and cleanup verifiers passed before the snapshot was copied here.

Copy integrity was rechecked against the isolated candidate checkout: the static, tracer, browser-host, and Docker evidence directories contain 132 files total, with no missing, extra, or SHA-256-mismatched files in this snapshot. The candidate ledger, manifest, group summary, and Docker record also match their retained source files byte-for-byte.

## Local checks

| Group | Exact-source result | Notes |
|---|---:|---|
| Static workflow steps | 58 proved, 5 skipped, 3 non-run, 0 failed | D-32 passed serially in 261.691 seconds. The skipped setup steps reuse the installed locked tools; non-runs need actual GitHub event/check data. |
| Release matrix | 87 non-run, 28 advisory | Required OTP 28.0 is unavailable locally; OTP 28.5 was not substituted. The optional Sigra cell remains advisory. |
| Browser and host | 9 proved, 90 non-run | App-backed checks require the pinned Elixir/OTP runtime, database, and browser service. |
| Docker smoke | 3 proved, 1 skipped | All task-owned resources were removed; the shared proxy was preserved. |
| Annotation sweep | 1 non-run | Local execution cannot inspect candidate-bound GitHub checks. |
| Tracer | 1 proved | Exact workflow step passed. |

Across 281 unique workflow step identities: **66 proved, 6 skipped, 181 non-run, 28 advisory, 0 failed**. Five rows are repeated across the overlapping local group attempts; the verifier deduplicates them by exact step identity. This is valid local accounting, not a release pass. The missing runtime, hosted checks, annotations, Release Please evidence, and Stripe test-mode evidence remain explicit.

Focused checks on the same source also passed: the Phase 254 ownership contract (15/15 under `CI=true`), the ordinary Playwright listing (432 tests in 43 files with the two Phase 257 commercial specs excluded), and the isolated admin-test listing (5 tests across those two specs). The new negative/positive ownership contract proves those specs stay out of ordinary runs and remain runnable through the isolated launcher.

## Docker and iteration notes

The Docker smoke took about 248 seconds end to end. It created uniquely named `accrue-phase275-…` resources and removed its containers, volumes, network, image, builder, and task scratch. Global inventory counts and fingerprints matched before and after. Unrelated global names and labels were reduced to counts and SHA-256 fingerprints before this evidence was retained; task-scoped resource details and cleanup outcomes remain available in the Docker record.

The serial D-32 gate took 261.691 seconds. A prior two-worker experiment was reverted after hosted child tests failed, so concurrency remains disabled. No coverage, required check, cache policy, or dependency was changed for speed. Reassess measured timings after the exact-SHA hosted run completes.

## Hosted run snapshot

The push to PR #59 started CI run [48248179346](https://github.com/szTheory/accrue/actions/runs/48248179346) and Browser UAT run [48248179636](https://github.com/szTheory/accrue/actions/runs/48248179636), both for this exact SHA. They were `in_progress` at the first post-push status read. Do not mark any remote gate passed until the completed run and its check annotations are read from GitHub.

The owner authorized the candidate push, exact-SHA hosted checks, read-only Release Please run, and Stripe test-mode evidence; the durable scope is in [275-SCOPE-AMENDMENT.md](275-SCOPE-AMENDMENT.md). Keep HOLD until PKG-01, GATE-01, and GATE-02 have passing evidence for the same candidate.
