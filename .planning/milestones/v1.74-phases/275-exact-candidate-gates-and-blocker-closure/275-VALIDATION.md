---
phase: "275"
slug: "exact-candidate-gates-and-blocker-closure"
status: validated
nyquist_compliant: false
wave_0_complete: true
created: "2026-12-07"
candidate_source_sha: "50b4cb311692796afd7cf7cd95e4c58071b7aed2"
---

# Phase 275 — Validation Strategy

> Audit of the local behavioral checks and release-gate evidence. A passing accounting verifier does not mean the candidate is ready to release.

## Test Infrastructure

| Property | Value |
|---|---|
| **Framework** | Dependency-free Node.js runner with built-in adversarial self-tests and source-bound evidence checks. |
| **Config file** | `.planning/phases/275-exact-candidate-gates-and-blocker-closure/275-GATE-MANIFEST.json` |
| **Quick run command** | `node --check .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --self-test && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify-cleanup` |
| **Full cohort** | The six scoped commands in the plan's verification map; they consume the already-recorded cohort and do not recreate unavailable hosted or provider events. A source change requires a new exact candidate and a complete deterministic rerun. |
| **Runtime** | Quick validation completed in under 5 seconds. The full local cohort took 788.333 seconds; see `275-TIMINGS.json`. |

The existing runner's `--self-test` exercises actual rejection behavior for a wrong candidate SHA, false proof on nonzero exit, changed command/log hashes, stale evidence reuse, unavailable provider evidence mislabeled as proved, duplicate or missing step identity, and a missing required matrix cell. These checks provide behavioral coverage for the recorder's central trust boundary; no new test file or dependency is needed.

## Per-Task Verification Map

| Task ID | Requirement | Test type | Automated command | Result |
|---|---|---|---|---|
| 275-01 Task 1 | Exact candidate provenance and truthful evidence recording (GATE-01/GATE-02 support) | Unit/contract | `node --check .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --self-test && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify --group tracer` | **Green locally.** Adversarial self-test and exact-source tracer accounting pass. |
| 275-01 Task 2 | Static contract coverage and explicit unavailable-event dispositions (GATE-01/GATE-02) | Integration/contract | `node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify --group static && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify-cleanup` | **Green accounting; acceptance partial.** Local contracts are accounted, while candidate-bound GitHub/event checks remain unavailable. |
| 275-01 Task 3 | Required package/runtime matrix and deterministic tax path (GATE-01) | Integration | `node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify --group release && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify-cleanup` | **Green accounting; acceptance partial.** Required pinned OTP 28.0 coverage is not complete; the installed OTP 28.5 is not a substitute. |
| 275-02 Task 1 | Host, Admin browser, and Playwright workflow-derived coverage (GATE-01) | Integration/E2E | `node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify --group browser-host && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify-cleanup` | **Green accounting; acceptance partial.** Required hosted/pinned browser and host rows remain non-run. |
| 275-02 Task 2 | Docker smoke outcome and scoped resource cleanup (GATE-01 support) | Integration | `node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify --group docker && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify-cleanup` | **Green.** Smoke and scoped cleanup are proved; one shared proxy reuse is explicitly skipped. |
| 275-02 Task 3 | Final accounting, timing, cleanup, and hold-capable release decision | Integration/contract | `node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --finalize && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify && node .planning/phases/275-exact-candidate-gates-and-blocker-closure/275-gates.mjs --verify-cleanup && git diff --check HEAD` | **Green accounting; release HOLD.** The completed exact-candidate cohort is independently verified and cleanup is confirmed. |

Audit rerun on 2026-12-07: `node --check`, `--self-test`, `--verify`, and `--verify-cleanup` all exited successfully. The overall verifier checked 281 source-step identities. Its output labels an all-groups verification as `group=tracer`; this is only a misleading label, not a coverage failure, and is reported to the orchestrator for a later in-scope tooling fix. The runner and evidence artifacts were not modified by this audit.

## Final Cohort Outcomes

The final cohort belongs to exact candidate `50b4cb311692796afd7cf7cd95e4c58071b7aed2`. The required-row accounting is **66 proved, 0 failed, 6 skipped, and 181 non-run**. `--verify` establishes that rows and evidence are internally consistent; it does not convert skipped or non-run rows into passes.

See `275-VERIFICATION.md`, `275-LOCAL-GATES.md`, `275-LOCAL-GATES.json`, `275-DOCKER-RESOURCES.json`, and `275-TIMINGS.json` for the complete result set, retained attempts, cleanup inventory, and timings.

## External / Manual-Only Evidence

| Behavior | Requirement | Status and reason |
|---|---|---|
| All required merge-blocking checks pass on the frozen candidate, including pinned runtime and hosted rows | GATE-01 | **Partial / escalated.** Six rows are skipped and 181 are non-run; a local substitute or later SHA cannot establish the missing exact-candidate results. |
| Candidate-bound GitHub annotation sweep and qualifying provider outcome exist | GATE-02 | **Partial / escalated.** The candidate is unpushed and has no qualifying GitHub or provider event. Local fixtures prove classification behavior only. |
| Exact-candidate Release Please readiness, target version, and commit-window nontruncation | PKG-01 (carried from Phase 274) | **Partial / unavailable.** The verifier reads a pushed branch. No target version or remote result is inferred. |

These are external-state requirements, not uncovered local software behavior. Synthetic tests cannot prove a GitHub check, annotation, provider event, or remote Release Please result. They remain escalated and must not be reported as green. No public GitHub/provider/package action was taken in this validation audit.

## Validation Sign-Off

- [x] All six plan tasks have automated verification commands.
- [x] Recorder negative controls were run and passed.
- [x] Exact-candidate accounting and scoped cleanup verification were run and passed.
- [x] No watch-mode flags or new dependencies were introduced.
- [x] Disposable audit scratch was removed.
- [ ] GATE-01 complete: **no** — exact required evidence remains skipped/non-run.
- [ ] GATE-02 complete: **no** — candidate-bound GitHub/provider evidence is unavailable.
- [ ] `nyquist_compliant: true` — **no**; the release requirements remain partial.

**Nyquist result: PARTIAL.** Local behavioral and accounting checks are covered. GATE-01 and GATE-02 remain escalated because the required candidate-bound evidence does not exist in this environment; preserve the release HOLD.

## Hosted exact-SHA follow-up 2026-12-10

The escalated external rows now have hosted evidence on final candidate `226d936d2e078c78b0a1489c5e1c3682b326b372`. See [275-HOSTED-EXACT-SHA-EVIDENCE.md](275-HOSTED-EXACT-SHA-EVIDENCE.md).

| Behavior | Requirement | Status |
|---|---|---|
| All required merge-blocking checks pass on the exact candidate, including the pinned OTP 28.0 and hosted rows | GATE-01 | **Passed on hosted runners.** CI 48585728747 and Browser UAT 48585728725 succeeded, and every required job is green. The parked ratchet lane failed under its ship-window row 11 waiver and is not counted. |
| Coverage is not weakened by the repair | GATE-01 | **Not evidenced.** Six tests left default hosted execution: 4 history-dependent lineage tests and 2 catalog evidence-capture tests. They need owner acceptance or a run. |
| Candidate-bound annotation sweep and qualifying provider outcome | GATE-02 | **Passed.** The annotation sweep is green. Stripe test-mode parity, the trigger classifier, and incident reconciliation succeeded in dispatch run 48592419586. |
| Release Please readiness, target version, and nontruncation | PKG-01 | **Passed** (read-only dry-run on `main` at `9e25c4049`, tree identical to the candidate). |

The local runner's `--verify` and `--verify-cleanup` results above belong to the historical `50b4cb31` cohort. The per-attempt `evidence/<attempt>/` logs that `--verify` hashes were not committed, so it cannot be replayed from the repository tree.

**Nyquist result: still PARTIAL** (`nyquist_compliant: false`) because of the GATE-01 coverage clause.
