# Phase 275 deferred items and attempt history

## Superseded pre-repair attempt

The earlier `verify_ci_script_contract --repo` run exposed a Phase 252 reporter fixture that lacked an executed record for `mounted_subscription_structure`. The fixture was corrected in the local repair chain; the final exact-candidate D-32 check passes. Preserve this initial failure as history, not as a current blocker.

The executable UAT contract also reaches archived Phase 256 coverage D3 with `human_judgment: true`. Earlier checker versions treated its structured, human-reviewed evidence as an unresolved automated failure. The final candidate preserves the original Phase 256 intermediate summary and counts the later rendered review and owner acceptance as manual evidence; it does not convert that evidence into an automated pass. See the archived Phase 256 rendered evidence, UAT, and final UI review.

## Historical successor attempt — `ef93786eff5b5a5a5742a34f543c0b483449ab01`

At that SHA, D-32 reported nine failing scripts, D3 remained a human-judgment row, and D-16 found an incomplete window-disposition record. Later committed fixture, history, and UAT-contract repairs are included in final candidate `50b4cb311692796afd7cf7cd95e4c58071b7aed2`. The final static checks for the manual-evidence contract, window-disposition contract, and D-32 all pass. The full per-script side-effect/process-cleanup audit is still incomplete, so no CI concurrency change was made.

## Current candidate disposition

- `docs-contracts-shift-left#29`: passes on candidate `50b4cb311692796afd7cf7cd95e4c58071b7aed2`. The archived Phase 256 D3 is backed by its later rendered review and owner acceptance; it remains classified as human evidence.
- `docs-contracts-shift-left#42`: passes on the same candidate. The Phase 257.13 visual limit has a complete owner-approved waiver/disposition; 136 unassessed cases remain unassessed and are not described as passing.
- `docs-contracts-shift-left#47`: passes on the same candidate in 204,633 ms. The nine earlier failures are retained as historical evidence only.

GATE-01 remains partial: the final candidate has 66 required rows proved, 0 failed, 6 skipped, and 181 non-run. The required OTP 28.0 matrix and most pinned browser/host lanes are unavailable locally, and the remaining cohort needs candidate-bound hosted execution.

GATE-02 remains partial: candidate-bound GitHub annotations and live provider outcomes are unavailable while the candidate remains unpushed. PKG-01 remains partial because the exact-candidate Release Please result, target version, and commit-window nontruncation are unavailable. The linked package versions remain at the verified `1.7.0` baseline.
  status: acknowledged

## Hosted exact-SHA disposition — `226d936d2` (2026-12-10)

The local-cohort gaps above (OTP 28.0 matrix, pinned browser/host rows, candidate-bound annotations, and provider evidence) were closed on hosted runners for final candidate `226d936d2`. See [275-HOSTED-EXACT-SHA-EVIDENCE.md](275-HOSTED-EXACT-SHA-EVIDENCE.md).

Deferred and still open:

- **GATE-01 coverage clause.** Six tests left default hosted execution and need owner acceptance or a run: 4 history-dependent lineage tests and 2 catalog evidence-capture tests.
- **Phase 200 critical path.** The Phase 200 guardrails job is the hosted critical path at 1,734 s. Any CI-latency work starts there and must stay measured and coverage-preserving.
  status: acknowledged
