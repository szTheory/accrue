# Phase 275 owner scope amendment

**Recorded:** 2026-12-09
**Milestone:** Accrue v1.74 — Release Readiness and Candidate Integration

The owner authorized continuing the v1.74 milestone through its remaining exact-candidate release evidence. This supersedes Phase 275's original D-08 restriction and every plan clause that prohibited the following actions:

- Push a locally verified candidate successor to the existing draft PR #59 branch, then inspect GitHub Actions results and annotations bound to that exact SHA.
- Run the Release Please readiness check in read-only mode to establish the target version, package set, and complete commit window. Do not create or edit a release PR, branch, tag, label, or comment.
- Run the existing Stripe provider-proof workflow in **test mode only** to collect real provider evidence. The workflow may automatically create, update, reopen, or close its `[provider-proof] recurring Stripe proof unhealthy` issue; record any resulting change and its run URL. Do not manually mutate that issue.

The authorization does not include updating draft PR #58, merging any PR, publishing to Hex, using production Stripe credentials, or changing package versions without exact-candidate release evidence. Keep the release on HOLD until PKG-01, GATE-01, and GATE-02 all have passing evidence for the same candidate source.

Candidate results are source-bound. The Phase 275 cohort must be rerun after a source repair; previous candidate or PR #58 results cannot satisfy the successor's requirements.
