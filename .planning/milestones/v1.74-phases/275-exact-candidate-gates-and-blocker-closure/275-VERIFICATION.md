---
phase: 275-exact-candidate-gates-and-blocker-closure
verified: 2026-12-10T17:20:00Z
status: gaps_found
score: 4/5 must-haves verified
behavior_unverified: 0
re_verification: true
previous_candidate_source_sha: 50b4cb311692796afd7cf7cd95e4c58071b7aed2
candidate_source_sha: 226d936d2e078c78b0a1489c5e1c3682b326b372
requirements:
  GATE-01: partial
  GATE-02: verified
covered_files:
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-HOSTED-EXACT-SHA-EVIDENCE.md
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-EXTERNAL-LIMITS.md
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-DBB8-HOSTED-FAILURES.md
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-SCOPE-AMENDMENT.md
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-REPAIR-NOTES.md
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-GATE-MANIFEST.json
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-LOCAL-GATES.json
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-LOCAL-GATES.md
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-DOCKER-RESOURCES.json
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-TIMINGS.json
  - .github/workflows/ci.yml
  - .github/workflows/accrue_admin_browser.yml
  - scripts/ci/verify_candidate_lineage.test.mjs
  - accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js
covered_digest: "v4:sha256:92c35cc53f6f2a33eb560b20525a5e40397c582c57093e5b8d9c0feb8c0da6ad"
gaps:
  - truth: "Confirmed failures are fixed at their cause; required checks and coverage are not weakened."
    status: partial
    reason: "Required checks were not weakened: the workflow diff dbb8fad9..226d936d2 only adds env values, dependency installs and a timeout increase. Six tests left default hosted execution during the repair, and nothing shows that change is coverage-neutral: 4 lineage tests skip on filtered history (47c5344d2) and 2 catalog evidence-capture tests are opt-in (eb1de432a)."
    artifacts:
      - path: scripts/ci/verify_candidate_lineage.test.mjs
        issue: "Four pinned-history tests skip in hosted CI; they are enforced only with REQUIRE_HISTORY=1 in the unfiltered local gate."
      - path: accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js
        issue: "The plan20 preflight and catalog matrix run only with ACCRUE_ADMIN_CATALOG_CAPTURE=1."
    missing:
      - "Owner acceptance of the six reclassifications as recorded limits, or a run of those tests on 226d936d2 (REQUIRE_HISTORY=1 in the unfiltered repository; ACCRUE_ADMIN_CATALOG_CAPTURE=1 after regenerating the catalog)."
audit_acknowledged:
  milestone: v1.74
  at: 2026-12-10
  status: gaps_found
---

# Phase 275: Exact-candidate gates and blocker closure — Verification Report

**Re-verified:** 2026-12-10 against hosted exact-SHA evidence
**Candidate:** `226d936d2e078c78b0a1489c5e1c3682b326b372`, the final head of PR #59, merged to `main` as `9e25c4049`
**Status:** `gaps_found` (4/5). GATE-02 is verified. GATE-01 is partial on one clause: coverage preservation for six reclassified tests.
**Release recommendation:** **HOLD**. The [owner scope amendment](275-SCOPE-AMENDMENT.md) keeps HOLD until PKG-01, GATE-01, and GATE-02 all pass for one candidate. GATE-01 still has the open coverage clause. Once the owner disposes of it, the release is ready for the owner's release decision. That decision and the publishing steps belong to [Phase 276](../276-release-decision-handoff/276-RELEASE-HANDOFF.md).

## Goal achievement

| # | Truth | Result | Evidence |
|---|---|---|---|
| 1 | The required deterministic gates run and pass against one exact candidate SHA. Checks on old `main` and PR #58 are not used as a substitute. | VERIFIED | CI 48585728747 and Browser UAT 48585728725 ran on `pull_request` at `headSha` `226d936d2` and concluded `success`. Every required job succeeded, including the OTP 28.0 release matrix, host integration, Playwright shards, the Phase 190/192/200 admin gates, and the annotation sweep. Dispatch run 48592419586 on the same SHA also succeeded. See [hosted evidence](275-HOSTED-EXACT-SHA-EVIDENCE.md). |
| 2 | Confirmed failures are fixed at their cause and retested. Required checks and coverage are not weakened. | PARTIAL | Every `dbb8fad9` failure has a recorded cause and fix; see the [resolution table](275-DBB8-HOSTED-FAILURES.md#resolution-on-226d936d2-added-2026-12-10). The workflow diff is additive only. Six tests now skip by default in hosted CI (4 history-dependent, 2 catalog evidence-capture), and nothing shows that change is coverage-neutral. |
| 3 | Provider checks follow the existing release trigger and policy. Skipped or unavailable checks are recorded as limits, not passes. | VERIFIED | The provider jobs are skipped on `pull_request` by design and are recorded as skipped. Under the existing `workflow_dispatch` input `run_live_stripe=true`, Stripe test-mode parity, the provider-proof trigger classifier, incident reconciliation, and the Stripe Tax gate succeeded on the exact SHA. Issue #43 was untouched. Only test mode was used. |
| 4 | The CI critical path is measured, and any optimization is backed by evidence. | VERIFIED | Hosted timings were recorded. The PR CI took 29m58s and was bounded by the Phase 200 guardrails job (1,734 s). No CI optimization was applied. The 60-minute Phase 200 budget is a timeout fix for a cancelled passing gate, not an optimization. The local timings in `275-TIMINGS.json` remain historical. |
| 5 | Docker-backed checks have scoped resource inventory and cleanup. | VERIFIED | The local scoped cleanup record remains valid (`275-DOCKER-RESOURCES.json`, `cleanup_verified=true`). The hosted `Host Docker boot smoke` succeeded on the exact SHA. |

## Requirement dispositions

- **GATE-01: partial.**
  - *Pass on the exact candidate:* evidenced (truth 1).
  - *Confirmed failures fixed at their cause:* evidenced (truth 2, resolution table).
  - *Required checks not weakened:* evidenced. No job or step was removed, and no `continue-on-error` or advisory marker was added.
  - *Coverage not weakened:* **not evidenced** for the six reclassified tests.
- **GATE-02: verified.** Provider evidence followed the existing trigger and policy. The dispatch input is the documented path; PRs skip provider jobs. Recorded limits: test mode only; the provider run used `workflow_dispatch`, not the PR trigger; no released-package provider check exists before publication.
- **PKG-01 (Phase 274): verified** by the read-only readiness dry-run on `main` at `9e25c4049` (tree identical to `226d936d2`). It passed all six assertions: all three packages planned 1.7.0 → 1.8.0, and the commit window was not truncated. The exact-SHA `Release manifest SSOT (REL-02)` job also passed. See the [Phase 274 re-verification](../274-linked-packages-and-migration-readiness/274-VERIFICATION.md).

## Not measured

- Merge-commit CI 48600598186 and Browser UAT 48600597938 on `main` were `in_progress` at the time of writing.
- Release Please workflow run 48600598335 on the merge commit **failed** at `Run Release Please`, and the cause is not determined. No release PR exists.
- No Hex publish, package version change, or release-PR merge has happened, so released-package consumer checks were not performed. PR #58 is untouched.
- The Phase 275 local ledgers stay as historical records of the `50b4cb31` and `dbb8fad9` cohorts. Their per-attempt evidence logs were not committed, so `275-gates.mjs --verify` cannot be replayed from the repository tree.

## Prior verification (2026-12-07, local candidate `50b4cb31`, historical)

The report below is preserved as written. Its HOLD reasons about unpushed candidates and unavailable hosted evidence were superseded by the hosted run above.



**Verified:** 2026-12-07T23:23:02Z  
**Candidate:** `50b4cb311692796afd7cf7cd95e4c58071b7aed2`  
**Status:** `gaps_found`; release recommendation is **HOLD**.

### Goal achievement

The final exact-candidate cohort completed all six local groups with valid accounting. Among required gate rows, 66 passed and none failed; 6 were skipped and 181 did not run. The exact-source and cleanup checks pass, but the candidate is not release-ready because required runtime/hosted coverage and external evidence remain unavailable.

| Truth | Result | Evidence |
|---|---|---|
| One exact source SHA accounts for the final local groups and required steps. | Verified | `275-LOCAL-GATES.json`; all six final attempts identify the full SHA `50b4cb311692796afd7cf7cd95e4c58071b7aed2`. |
| Reproduced local contract defects were corrected without weakening historical evidence rules. | Verified | The final static group has zero failed rows. The executable-UAT verifier preserves manual/historical evidence and declared no-UAT phases as separate dispositions; archived Phase 256 evidence is not converted into an automated pass. |
| Every required deterministic gate row passed. | Not verified | 66 proved, 0 failed, 6 skipped, and 181 non-run. The required OTP 28.0 matrix and most pinned browser/host and hosted candidate rows were unavailable in this environment. |
| Docker host smoke completed and task-owned resources were removed. | Verified | Three smoke/cleanup steps passed; shared proxy reuse was skipped; `--verify-cleanup` reports `cleanup_verified=true`. |
| Timing and iteration cost were measured and reviewed for low-cost improvements. | Verified | Local cohort wall span was 788.333s. The longest step was the serial CI script contract at 204.633s; no hosted timing or complete side-effect audit supports changing CI concurrency. |

### Final local cohort

The separate local Act probe did not reach any workflow step and is not counted as a gate result; see [the Act preflight disposition](./275-ACT-LOCAL-PREFLIGHT.md).

| Group | Outcomes | Elapsed |
|---|---|---:|
| Tracer | 1 proved | 47 ms |
| Static | 58 proved, 5 skipped, 3 non-run | 416.087 s |
| Release | 28 advisory, 87 non-run | 5.610 s |
| Browser/host | 9 proved, 90 non-run | 6.139 s |
| Docker | 3 proved, 1 shared-proxy reuse skipped | 249.292 s |
| Annotation | 1 non-run (candidate is unpushed) | 5.434 s |

There were no failed rows. The previously failing executable-UAT contract and window-disposition contract both pass on this candidate. Phase 256's rendered review and owner acceptance remain recorded as human evidence; Phase 257.13's accepted visual limit remains a gap with 136 cases unassessed, not a visual pass.

### Remaining requirement dispositions

- **GATE-01: partial.** The six local groups are fully accounted, but required runtime and candidate-bound hosted rows remain skipped or non-run. Local OTP 28.5 does not substitute for OTP 28.0.
- **GATE-02: partial.** Candidate-bound GitHub annotations and live provider outcomes do not exist. Local classifiers and fixtures cannot establish an external event.
- **PKG-01: partial (Phase 274).** The exact-candidate Release Please result, target version, and commit-window nontruncation remain unavailable. Linked package versions remain `1.7.0`.
- **MIG-01: verified (Phase 274).** The packaged UTC migration and host copy/apply guidance remain verified; new writes use UTC and historical shifted values may remain.
- **HAND-01: verified (Phase 276).** The source-linked handoff recommends HOLD and preserves the partial release requirements.

### Timing and cleanup

The final exact-candidate cohort spanned 788,333 ms (13m08.333s) from first start to final completion. Group elapsed time summed to 682,609 ms; child-step durations summed to 620,308 ms; inter-group gaps totalled 105,724 ms. The largest gap was 69,014 ms between static and release. The longest step was the CI script contract at 204,633 ms. Docker build/boot took 127,241 ms and service wait took 81,990 ms. These are local measurements, not hosted GitHub timings.

The uniquely named Phase 275 builder and scoped containers, volumes, networks, images, and caches were absent after cleanup. The existing shared proxy was preserved. Runner verification reports `cleanup_verified=true`; no public branch, push, workflow dispatch, PR mutation, merge, provider mutation, or package publication occurred.

### Next

Phase 276's handoff remains **HOLD** and must identify this exact candidate. Closing the remaining milestone requirements requires a separate public-candidate decision before candidate-bound GitHub, Release Please, and provider evidence can be collected. No local check or handoff document can replace those outcomes.
