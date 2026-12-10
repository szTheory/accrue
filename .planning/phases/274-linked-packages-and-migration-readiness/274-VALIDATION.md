---
phase: "274"
slug: "linked-packages-and-migration-readiness"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-05"
candidate_source_sha: "7703ad59eb3b1343b15dbe27227a255bce7a7c29"
---

# Phase 274 — Validation Strategy

> Execution record for the approved Phase 274 plan. All local checks ran; the remote Release Please criterion remains unavailable and is not treated as a pass.

## Test Infrastructure

| Property | Value |
|---|---|
| **Framework** | Existing Bash/Node release-contract checks; local Hex archive builds and supported Hex unpack API; one-off Ecto host migration fixture. |
| **Config file** | `accrue/config/test.exs`; temporary host config under the task-owned run root. |
| **Quick run command** | `bash scripts/ci/verify_release_manifest_alignment.sh && bash scripts/ci/verify_release_contract.sh && bash scripts/ci/verify_release_notes_contract.sh && bash scripts/ci/verify_release_changelog_curated.sh` |
| **Full suite command** | `cd accrue && mix test` when migration/runtime behavior changes. Not rerun here because production code and SQL were unchanged. |
| **Dependencies** | Existing locked sources under `accrue/deps`; no package installation or lockfile change. |

## Per-Task Verification Map

| Task | Requirement | Threat refs | Automated evidence | Result |
|---|---|---|---|---|
| 274-01 Task 1 | PKG-01, MIG-01 | T-274-01, T-274-02, T-274-03 | `bash -n` on both temporary helpers; `verify-package-artifacts.sh --package accrue`; `verify-host-migration.sh`; post-commit tracer feedback reran both against `62a241bc3105f4bec4edd00882dd0e73db8a9b1e`. | PASS. Core archive, byte equality, host Repo, negative controls, and DB cleanup passed. |
| 274-01 Task 2 | PKG-01 | T-274-01, T-274-04 | Four existing release validators; targeted `git diff --check` for changed release/migration docs. | PASS locally. No package version or release configuration changed. |
| 274-01 Task 3 | PKG-01, MIG-01 | T-274-01, T-274-02, T-274-03, T-274-04, T-274-SC | From frozen candidate `7703ad59eb3b1343b15dbe27227a255bce7a7c29`: `verify-package-artifacts.sh --all`, then `verify-host-migration.sh`; final package archive hashes and host results are in `274-VERIFICATION.md`. | PASS for local evidence. PKG-01's exact-candidate remote portion remains unavailable. |

The helper scripts lived only under the unique run root `/private/tmp/accrue-phase274.hO9vjQ`. They were not added to repository tests or recurring CI. All tracked exec sessions exited. The owned database and marker were absent after each successful fixture run.

## Sampling and Sign-Off

- [x] Task 1 verification and its automatic tracer feedback gate completed.
- [x] Task 2 contract and documentation checks completed.
- [x] Task 3 final snapshot archive and host migration verification completed.
- [x] Helpers passed Bash syntax checks before execution.
- [x] Package builds and migration commands used the immutable candidate archive path.
- [x] No dependency install, Docker, provider access, or remote release operation occurred.
- [x] Temporary source/build/archive/host outputs and active pointer were removed after evidence capture; both exact paths are absent.
- [x] Requirements are reconciled honestly: MIG-01 verified; PKG-01 partial pending remote candidate evidence.

## Cross-Phase Regression Gate

Before phase verification, `node --check` passed for `scripts/ci/verify_candidate_lineage.mjs` and its test file, and `git diff --check` passed for both. The focused prior-phase suite `node --test --test-reporter=spec scripts/ci/verify_candidate_lineage.test.mjs` passed all 42 tests with 0 failures in 10.66 seconds. Its temporary run directory was removed after output capture, and the suite confirmed its own fixture directories were cleaned.

## Remote-Only Verification

| Behavior | Requirement | Status | Boundary |
|---|---|---|---|
| Exact-candidate Release Please dry-run, computed stable target version, and commit-window nontruncation | PKG-01 | UNAVAILABLE / UNPASSED | The existing script reads the pushed branch through GitHub, ignores the local worktree, and defaults to historical `integration/v1.62-candidate-recut`. No push or remote candidate preparation is authorized in this phase. A later separately authorized candidate must contain the frozen SHA before that script can establish the criterion. |

## Manual-Only / Deferred

- PKG-01 exact-candidate Release Please dry-run, stable target version, and commit-window nontruncation remain unverified. This requires an actual pushed candidate and remote GitHub evaluation; local archive checks cannot establish it. Revisit only after a separately authorized candidate branch exists.

## Validation Findings

The broad pinned-base `git diff --check fba997d62ebda741350fe0c5cd8f7829bb1bbe4` reports trailing whitespace in Phase 273/274 planning Markdown already present at the starting HEAD. It is out of scope and recorded in `deferred-items.md`; targeted checks of all changed package/runbook files passed. The four release validators passed both during Task 2 and from the final extracted candidate. Existing dependency compile warnings were emitted in the clean validation build, but the validators completed with exit status 0.

**Execution sign-off:** All planned local verification is complete. The remote criterion is carried forward explicitly rather than marked green.

## Validation Audit 2026-12-05

| Metric | Count |
|---|---|
| Gaps found | 1 |
| Resolved | 0 |
| Escalated | 1 |

**Nyquist result:** PARTIAL. All reproducible local checks are covered by the executed validator, archive, migration-byte, and host Repo commands recorded above. The remaining PKG-01 criterion depends on a pushed candidate and GitHub's remote Release Please result; a local behavioral test or synthetic fixture cannot establish it. No new test file was added for that external-state check. The concurrency/interruption note remains an accepted limit, not a passing test claim.

## Nyquist Follow-up Audit 2026-12-07

| Gap | Type | Local evidence | Disposition |
|---|---|---|---|
| PKG-01 exact-candidate Release Please output naming all three packages, the computed target version, and an untruncated commit window | External release-system evidence | No local fixture or test can observe GitHub's candidate-specific result. The frozen package/release inputs remain unchanged from `7703ad59eb3b1343b15dbe27227a255bce7a7c29`; local contract checks passed again below. | **JUSTIFIED SKIP for this local audit; requirement remains PARTIAL.** Do not infer a remote pass or change the no-push boundary. |

No uncovered local behavior was found, so no new test or fixture was added. The existing Phase 274 archive-backed host migration run remains the recorded behavioral evidence; its task-owned helper, archive and database were intentionally cleaned after that run. This audit did not recreate that disposable environment.

| Check | Result |
|---|---|
| `bash -n` on the four local release validators | PASS |
| Targeted `git diff --check` for Phase 274 package/release inputs from the frozen candidate | PASS; no later changes to those inputs |
| `bash scripts/ci/verify_release_manifest_alignment.sh` | PASS |
| `bash scripts/ci/verify_release_contract.sh` | PASS |
| `bash scripts/ci/verify_release_notes_contract.sh` | PASS |
| `bash scripts/ci/verify_release_changelog_curated.sh` | PASS |

**Follow-up disposition:** 0 locally fillable gaps, 0 implementation blockers, 1 justified external skip. `nyquist_compliant` remains `false`; PKG-01 remains partial until exact-candidate remote evidence is separately available and authorized.

## External evidence follow-up 2026-12-10

The one escalated item now has external evidence. The read-only Release Please readiness dry-run against `main` at `9e25c4049` passed all six assertions; that tree is identical to the final candidate `226d936d2`. All three packages plan 1.7.0 → 1.8.0, and the commit window was not truncated (about 1,075 of 2,000). `Release manifest SSOT (REL-02)` also passed in CI run 48585728747 on the exact candidate. No new local test was needed. With this evidence, `nyquist_compliant` is `true` and PKG-01 is verified in [the re-verification](274-VERIFICATION.md). See [Phase 275 hosted evidence](../275-exact-candidate-gates-and-blocker-closure/275-HOSTED-EXACT-SHA-EVIDENCE.md).
