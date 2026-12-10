# Phase 275 external evidence limits

**Active candidate source:** `226d936d2e078c78b0a1489c5e1c3682b326b372` (final head of PR #59, merged to `main` as `9e25c4049`)
**Disposition:** Hosted exact-SHA gates pass; HOLD stays under the [owner scope amendment](275-SCOPE-AMENDMENT.md) until GATE-01's coverage clause is resolved (see below)
**Updated:** 2026-12-10

The earlier candidates `50b4cb311692796afd7cf7cd95e4c58071b7aed2` (local) and `dbb8fad9294a85613d89d3d60850bd2593851e89` (hosted failure, see [275-DBB8-HOSTED-FAILURES.md](275-DBB8-HOSTED-FAILURES.md)) are historical. Their results do not carry forward. Run details for the active candidate are in [275-HOSTED-EXACT-SHA-EVIDENCE.md](275-HOSTED-EXACT-SHA-EVIDENCE.md).

| Evidence | Status | Reason and consequence |
|---|---|---|
| Candidate GitHub Actions/check-run proof | `passed` | CI run 48585728747 and Browser UAT run 48585728725 (`pull_request`, exact SHA) both concluded `success`. Every required job succeeded, including the OTP 28.0 release matrix and the app-backed browser and host lanes the local cohorts could not run. A `workflow_dispatch` rerun (48592419586) also succeeded. |
| Annotation sweep | `passed` | The `Annotation sweep` job succeeded in both CI runs on the exact SHA. |
| Live Stripe result | `passed` (test mode) | `Stripe test-mode parity (mandatory periodic)` succeeded in dispatch run 48592419586 with `run_live_stripe=true` on the exact SHA. It ran through the existing `workflow_dispatch` input, not the PR trigger, which skips provider jobs by design. No production credential was used. |
| Provider-proof trigger | `passed` | `Stripe provider-proof trigger classifier` succeeded in the dispatch run. It was skipped on the PR run by design. |
| Provider-proof incident reconciliation | `passed`; no issue change | The reconciliation job succeeded in the dispatch run. Issue #43 (`[provider-proof] recurring Stripe proof unhealthy`) was not touched: it is still `closed`, last updated 2026-11-10. No manual issue mutation occurred. |
| Release Please readiness dry-run | `passed` | A read-only `verify_release_pr_readiness.sh` run targeting `main` (merge commit `9e25c4049`, tree identical to the candidate) passed all six assertions. All three packages move from 1.7.0 to 1.8.0 with 7 planned updates. The commit window was not truncated (about 1,075 commits against a ceiling of 2,000). |
| Release Please workflow on `main` | `failed`; cause unknown | Run 48600598335 on the merge commit failed at `Run Release Please` (exit 1). Logs need authentication and were not read. No release PR exists. This does not invalidate the dry-run, but automation has not opened the 1.8.0 release PR. |
| Merge-commit CI and Browser UAT on `main` | `pending` | Runs 48600598186 and 48600597938 were `in_progress` at the time of writing. No result is claimed. |
| Test-scope reclassifications | `not evidenced` | Six tests no longer run in default hosted CI: 4 lineage tests skip on filtered history, and 2 catalog evidence-capture tests are opt-in. GATE-01's clause "coverage is not weakened" is not evidenced for them. The owner must accept them as limits or run them on this SHA. |
| Parked `admin-ui-ratchet-guardrails` | Advisory / parked (failed) | It failed in both CI runs. It is non-blocking under ship-window row 11, is not a required pass, and does not satisfy any other gate. |
| Released-package consumer checks | `not available` | Nothing has been published, so these checks cannot exist yet. |

The repository still holds `accrue`, `accrue_admin`, and `accrue_portal` at `1.7.0`. `1.8.0` is the Release Please plan, not a committed version.

Not performed:

- Hex publication.
- A package version change.
- A release-PR merge.
- Any PR #58 update.
- Any production Stripe action.
