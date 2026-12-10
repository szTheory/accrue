---
phase: 276-release-decision-handoff
verified: 2026-12-07T23:23:02Z
re_verified: 2026-12-10T17:20:00Z
status: passed
score: 5/5 must-haves verified
behavior_unverified: 0
covered_files:
  - .planning/REQUIREMENTS.md
  - .planning/phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.md
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-EXTERNAL-LIMITS.md
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-HOSTED-EXACT-SHA-EVIDENCE.md
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-LOCAL-GATES.json
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-TIMINGS.json
  - .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-ACT-LOCAL-PREFLIGHT.md
  - .planning/phases/276-release-decision-handoff/276-01-PLAN.md
  - .planning/phases/276-release-decision-handoff/276-01-SUMMARY.md
  - .planning/phases/276-release-decision-handoff/276-RELEASE-HANDOFF.md
  - .release-please-manifest.json
  - accrue/guides/first_hour.md
  - accrue/mix.exs
  - accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs
  - accrue_admin/mix.exs
  - accrue_portal/mix.exs
  - examples/accrue_host/README.md
covered_digest: "v4:sha256:c812fcc508d65b0092c4735e70d03a18b21e918910bbf0f069997df3c7bc0f1f"
candidate_source_sha: 226d936d2e078c78b0a1489c5e1c3682b326b372
previous_candidate_source_sha: 50b4cb311692796afd7cf7cd95e4c58071b7aed2
requirements:
  HAND-01: verified
  PKG-01: verified
  GATE-01: partial
  GATE-02: verified
---


# Phase 276: Release decision handoff — Verification Report

## Re-verification 2026-12-10: handoff facts updated to the hosted candidate

The [handoff](276-RELEASE-HANDOFF.md) now names candidate `226d936d2e078c78b0a1489c5e1c3682b326b372`, the final PR #59 head, merged to `main` as `9e25c4049`. Only facts changed; the decision and publishing steps stay with the owner. HAND-01 remains **verified**.

| # | Check | Status | Evidence |
|---|---|---|---|
| 1 | The handoff identifies the exact candidate, included work, and package versions without guessing a version. | VERIFIED | Names `226d936d2` and the merge commit. The repository versions stay 1.7.0; `1.8.0` is labelled as the Release Please plan. |
| 2 | Gate and provider results match the hosted evidence. | VERIFIED | The run IDs and conclusions for 48585728747, 48585728725, and 48592419586 match [275-HOSTED-EXACT-SHA-EVIDENCE.md](../275-exact-candidate-gates-and-blocker-closure/275-HOSTED-EXACT-SHA-EVIDENCE.md). The parked lane is shown as waived, not passed. |
| 3 | The recommendation follows the recorded rule and names every remaining blocker. | VERIFIED | The scope amendment keeps HOLD while GATE-01 is partial. The handoff lists four open items: the GATE-01 coverage clause, the pending merge-commit CI, the failed Release Please workflow, and the separate publishing steps. |
| 4 | No public release action is implied. | VERIFIED | No release-PR merge, Hex publish, version change, PR #58 change, or production Stripe use is claimed. Merge-commit runs are recorded as in progress, not as results. |
| 5 | The migration steps are unchanged and still match the package guide and example host. | VERIFIED | The migration section was carried over verbatim. |

**Requirement status after re-verification:**

| Requirement | Status |
|---|---|
| HAND-01 | verified |
| PKG-01 | verified (Phase 274 re-verification) |
| GATE-02 | verified (Phase 275) |
| GATE-01 | partial; coverage preservation for six reclassified tests is not evidenced |

The original 2026-12-07 report follows unchanged. Its `50b4cb31` facts and HOLD reasons are historical.

## Original report (2026-12-07)

**Phase goal:** Give the maintainer a source-linked basis for a ship/hold decision.  
**Verified:** 2026-12-07T22:24:27Z  
**Phase status:** `passed` for HAND-01. **Release recommendation:** **HOLD**.

## Goal achievement

| # | Observable truth | Status | Evidence |
|---|---|---|---|
| 1 | The handoff identifies the exact candidate and included work. | VERIFIED | Candidate SHA `50b4cb311692796afd7cf7cd95e4c58071b7aed2` is the source commit used by Phase 275's final cohort. |
| 2 | Linked package versions and migration steps are precise, with no guessed target version. | VERIFIED | The manifest and all three `mix.exs` files state 1.7.0. The migration filename, host copy command, host Repo `mix ecto.migrate`, UTC behavior for new writes, and historical-row limit match the package guide and example host. |
| 3 | Gate results, external limits, and local timings are stated accurately. | VERIFIED | Phase 275 records 66 required rows proved, 0 failed, 6 skipped, and 181 non-run. OTP 28.0, pinned host/browser, candidate GitHub, provider, and Release Please evidence remain unavailable. Timings match `275-TIMINGS.json`. |
| 4 | The recommendation follows the evidence and names the remaining blockers. | VERIFIED | The handoff recommends HOLD while preserving the exact partial PKG-01, GATE-01, and GATE-02 requirements. It distinguishes prior owner-reviewed Phase 256 rendered evidence from the accepted but still-unassessed Phase 257.13 visual cases. |
| 5 | The local handoff does not perform or imply a public release action. | VERIFIED | No push, workflow dispatch, PR/provider mutation, merge, or Hex publication is claimed or performed. |

## Required artifacts

| Artifact | Result | Evidence |
|---|---|---|
| `276-RELEASE-HANDOFF.md` | VERIFIED | Source-linked handoff with candidate identity, scope, versions, migration instructions, exact gate totals, limits, timings, HOLD, and the required next owner decision. |
| `276-VERIFICATION.md` | VERIFIED | This report records the checked phase outcome and source fingerprint. |

All relative links in the handoff resolve to existing files. The package guide and example-host links also resolve.

## Release blockers retained

- **PKG-01 partial:** exact-candidate Release Please output, target version, and nontruncation result are absent. Versions remain the verified local 1.7.0 baseline.
- **GATE-01 partial:** required exact-candidate rows include 6 skipped and 181 non-run; required OTP 28.0 and most pinned browser/host lanes were unavailable locally.
- **GATE-02 partial:** candidate-bound GitHub annotations and live provider evidence are absent for this unpushed source.

The previous static failures are no longer current: the executable-UAT and window-disposition contracts pass on the final candidate, as does D-32. Existing Phase 256 owner review is documented and does not need to be repeated. The Phase 257.13 visual limit remains explicitly unassessed and is not called a pass.

## Timing and cleanup

The local cohort wall span is 788.333 seconds. The CI script-contract check took 204.633 seconds, the static group 416.087 seconds, Docker build/boot 127.241 seconds, and service smoke wait 81.990 seconds. Inter-group gaps totalled 105.724 seconds, with a 69.014 second gap between static and release. These are local timings, not hosted GitHub Actions timings. Phase 275's scoped Docker cleanup verifier passed and its shared proxy was preserved.

## Requirements coverage

| Requirement | Status | Evidence |
|---|---|---|
| HAND-01 | VERIFIED | The handoff contains the exact candidate, scope, versions, migration steps, verification results, external limits, local timing, HOLD, and separate public-candidate boundary. |
| PKG-01 | PARTIAL | Remote Release Please dry-run, target version, and nontruncation remain unavailable. |
| GATE-01 | PARTIAL | Required exact-candidate checks contain skipped and non-run rows. |
| GATE-02 | PARTIAL | Candidate-bound GitHub/provider evidence is absent. |

No user-facing product behavior is added by Phase 276; human verification is not applicable to HAND-01. Candidate-bound public release actions remain a separate owner decision.
