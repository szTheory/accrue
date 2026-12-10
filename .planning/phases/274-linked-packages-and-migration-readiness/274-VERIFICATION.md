---
phase: 274-linked-packages-and-migration-readiness
verified: 2026-12-05T22:01:50Z
status: passed
score: 7/7 must-haves verified
re_verified: 2026-12-10T17:20:00Z
re_verification_candidate_sha: 226d936d2e078c78b0a1489c5e1c3682b326b372
covered_files:
  - .planning/REQUIREMENTS.md
  - .planning/phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.md
  - .planning/phases/274-linked-packages-and-migration-readiness/274-01-PLAN.md
  - .planning/phases/274-linked-packages-and-migration-readiness/274-01-SUMMARY.md
  - .planning/phases/274-linked-packages-and-migration-readiness/274-REVIEW.md
  - .planning/phases/274-linked-packages-and-migration-readiness/274-SECURITY.md
  - .planning/phases/274-linked-packages-and-migration-readiness/274-VALIDATION.md
  - .release-please-manifest.json
  - RELEASING.md
  - accrue/CHANGELOG.md
  - accrue/guides/first_hour.md
  - accrue/guides/release-notes.md
  - accrue/lib/accrue/migration.ex
  - accrue/mix.exs
  - accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs
  - accrue_admin/mix.exs
  - accrue_portal/mix.exs
  - examples/accrue_host/README.md
  - release-please-config.json
  - scripts/ci/verify_release_changelog_curated.sh
  - scripts/ci/verify_release_contract.sh
  - scripts/ci/verify_release_manifest_alignment.sh
  - scripts/ci/verify_release_notes_contract.sh
  - scripts/ci/verify_release_pr_readiness.sh
covered_digest: "v4:sha256:0a512cc6e58c30ff784c73f4869e11c17413e457b028390d00b92cb1891fc5f2"
behavior_unverified: 0
overrides_applied: 0
candidate_source_sha: 7703ad59eb3b1343b15dbe27227a255bce7a7c29
candidate_source_archive_sha256: 485476a5a9e8c4244a94e7bcbdc7eefb8058fa769ff9de63f4024dc6d07579dc
requirements:
  PKG-01: verified
  MIG-01: verified
prohibitions_flagged: 3
gaps: []
resolved_gaps:
  - truth: "The exact-candidate Release Please dry-run finds all three linked packages, computes a stable target version, and observes an untruncated commit window."
    status: resolved
    resolved: 2026-12-10
    evidence: "Read-only verify_release_pr_readiness.sh against main at 9e25c4049 (tree identical to candidate 226d936d2) passed all six assertions: accrue, accrue_admin and accrue_portal 1.7.0 -> 1.8.0, 7 planned updates, about 1,075 commits examined under the 2,000 commit-search-depth ceiling. See 275-HOSTED-EXACT-SHA-EVIDENCE.md."
---


## Re-verification 2026-12-10: PKG-01 remote readiness

The one open row in this report (truth 2, the exact-candidate Release Please dry-run) now has evidence. **Phase status: passed, 7/7. PKG-01: verified.**

| Check | Result |
|---|---|
| Read-only `scripts/ci/verify_release_pr_readiness.sh`, `RELEASE_PR_READINESS_TARGET_BRANCH=main` | **PASS, all six assertions.** It read `main` at merge commit `9e25c4049`. `git diff 226d936d2 9e25c4049` is empty, so the tree is identical to the final v1.74 candidate. |
| Packages and target version | `accrue`, `accrue_admin`, and `accrue_portal` all plan 1.7.0 → **1.8.0**, with 7 planned updates (3 `mix.exs`, 3 `CHANGELOG.md`, and the manifest). |
| Commit-window truncation | None. About 1,075 commits were examined against the configured `commit-search-depth` of 2,000. |
| Linked release contracts on the exact candidate SHA | `Release manifest SSOT (REL-02)` and `Docs and bash contracts (shift-left)` (release notes freshness, curated CHANGELOG) succeeded in CI run 48585728747 on `226d936d2`. |

**Package and release inputs since the frozen `7703ad59`.** The only change is one added line in `accrue_admin/mix.exs`: the lane-owned `storybook_coverage_test.exs` test path (`796d19a7c`). The version, dependency, config, manifest, changelog, runbook, and migration files are unchanged. Truths 3–4 remain bound to the `7703ad59` archives and host run. They were not rebuilt for `226d936d2`.

**Limits.**

- `1.8.0` is the Release Please plan; the repository still holds 1.7.0.
- No release PR, tag, or Hex publication exists.
- The Release Please workflow run on the merge commit (48600598335) failed at `Run Release Please`. The cause was not determined, because the logs need authentication. That failure does not change the read-only dry-run result, but automation has not opened the release PR.

See [Phase 275 hosted evidence](../275-exact-candidate-gates-and-blocker-closure/275-HOSTED-EXACT-SHA-EVIDENCE.md).

The original 2026-12-05 report follows unchanged. Its truth 2 row and Gaps Summary describe the state before this re-verification. The original gap frontmatter was:

```yaml
gaps:
  - truth: "The exact-candidate Release Please dry-run finds all three linked packages, computes a stable target version, and observes an untruncated commit window."
    status: failed
    reason: "No exact-candidate remote result exists under the no-push boundary. Phase 275 has exact-candidate release gates planned, but that follow-up is not evidence that this truth is met."
    artifacts:
      - path: "scripts/ci/verify_release_pr_readiness.sh"
        issue: "The readiness script reads a pushed branch through GitHub; it was not run for this local candidate."
      - path: ".planning/REQUIREMENTS.md"
        issue: "PKG-01 remains partial pending exact-candidate target and nontruncation evidence."
    missing:
      - "A separately authorized exact-candidate Release Please dry-run result naming all packages, the stable target version, and an untruncated commit window."
```

# Phase 274: Linked packages and migration readiness Verification Report

**Phase Goal:** Prepare all three linked package release contracts and the Event migration path for the candidate.
**Verified:** 2026-12-05T22:01:50Z
**Status:** gaps_found
**Re-verification:** No. The prior report had no `gaps:` frontmatter, so this followed initial verification mode.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | The three local package versions, linked Release Please scope, manifest, companion dependency constraints, changelog/release-note guidance, and runbook agree. | ✓ VERIFIED | Candidate config names exactly `accrue`, `accrue_admin`, and `accrue_portal`; manifest and all three `@version` values are `1.7.0`; Admin and Portal interpolate `~> #{@version}` only in their explicit Hex release modes. All four static release validators passed from the checkout, whose package/release inputs have no changes after the frozen candidate SHA. |
| 2 | The exact-candidate remote Release Please dry-run finds the three packages, computes a stable target version, and observes an untruncated commit window. | ✗ FAILED — FOLLOW-UP PLANNED | The remote command was not run under the no-push/no-remote-operation boundary. No candidate-specific target or truncation result exists. Phase 275 plans exact-candidate release gates, but this acceptance row remains open until evidence exists. Local checks do not satisfy it. |
| 3 | All three actual local package archives contain expected package metadata from one immutable full candidate source SHA; Admin and Portal use explicit Hex-release modes. | ✓ VERIFIED | The retained exact-candidate run record identifies all three Hex tarballs, versions, SHA-256 values, metadata/payload results, and the Admin/Portal release flags. The candidate commit exists and descends from the Phase 273 pinned SHA. A fresh complete `git archive` hash matched `485476a5…79dc`. Tarballs were intentionally removed during task cleanup, so this verifier did not re-hash the binaries or rebuild them. |
| 4 | The packaged UTC migration is byte-identical to candidate source, is copied from the archive into a host migration directory, and is applied by that host's Repo. | ✓ VERIFIED | The retained artifact-backed host run records the core archive as the host dependency and successful host `mix ecto.migrate`. This verifier recomputed the candidate migration blob and checkout file SHA-256 (`b71c1f55…ebe6b4`), matching the retained archived/host-copy digest; the three-way `cmp` result and negative controls are recorded in the prior evidence. |
| 5 | Migration instructions explain the host copy step, application, UTC effect on new writes, and historical-row limit. | ✓ VERIFIED | `accrue/guides/first_hour.md`, `examples/accrue_host/README.md`, the release notes, and `RELEASING.md` name the migration and `mix ecto.migrate`, state that new writes use a UTC default, and say prior non-UTC values cannot be reconstructed and may remain shifted. The host Repo run recorded an unchanged historical fixture row. |
| 6 | Phase 275 receives the frozen candidate SHA and SHA-bound local evidence without inheriting a false remote-readiness claim. | ✓ VERIFIED | The report and validation record name `7703ad59eb3b1343b15dbe27227a255bce7a7c29`; `RELEASING.md` separates local archive evidence from remote readiness. Descendant changes are planning/evidence records only; no package or release-contract input changed after that SHA. |
| 7 | Task-owned database and temporary outputs are removed and their absence is confirmed. | ✓ VERIFIED | This verifier confirmed `/private/tmp/accrue-phase274.hO9vjQ`, `.planning/tmp/accrue-phase274.active`, and database `accrue_p274_ho9vjq` are absent. The prior report records child-process and owner-marker cleanup. |

**Score:** 6/7 must-haves verified (the remote readiness truth is deferred; behavior-unverified count: 0).

### Outstanding Acceptance Row

| # | Item | Addressed In | Evidence |
|---|---|---|---|
| 1 | Exact-candidate Release Please dry-run, target version, and commit-window nontruncation. | Phase 275 follow-up planned | Phase 275 is named “Exact-candidate gates and blocker closure”; its goal covers required release checks and its first success criterion requires gates against one exact candidate SHA. That plan does not close this row: the result remains unavailable here and PKG-01 remains partial. |

### Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `accrue/guides/first_hour.md` | Host migration copy and application instructions | ✓ VERIFIED | Substantive copy command, host Repo migration command, new-write effect, and historical limitation. |
| `examples/accrue_host/README.md` | Synchronized example-host instructions | ✓ VERIFIED | Same host-owned migration steps and limitations. |
| `accrue/guides/release-notes.md` | Unreleased UTC correction story and historical limit | ✓ VERIFIED | Candidate correction remains unnumbered; historical context is retained. |
| `RELEASING.md` | Local artifact proof and remote-evidence boundary | ✓ VERIFIED | Exact SHA procedure and remote script boundary are explicit. |
| `274-VERIFICATION.md` | Candidate identity, archive/host evidence, limits, cleanup | ✓ VERIFIED | This report records the source/input fingerprint and prior exact-candidate outputs. |

The artifact query passed all 5 declared artifacts. The archives are disposable build outputs, not retained repository files; their recorded identities remain in the evidence report.

### Key Link Verification

The GSD key-link query returned false negatives for all five declared links with `Target not referenced in source`. Manual checks below establish the intended links; these scanner results reflect its static text matching, not absent functionality.

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `release-please-config.json` | `.release-please-manifest.json` | Linked-versions component set and validator | ✓ WIRED | Both name the same three package identities; the manifest-alignment and linked-contract validators passed. |
| `accrue_admin/mix.exs` | `accrue/mix.exs` | Admin Hex-release flag and interpolated same-minor requirement | ✓ WIRED | `ACCRUE_ADMIN_HEX_RELEASE=1` selects `{:accrue, "~> #{@version}"}`; the exact-candidate archive metadata result is retained. |
| `accrue_portal/mix.exs` | `accrue/mix.exs` | Portal Hex-release flag and interpolated same-minor requirement | ✓ WIRED | `ACCRUE_PORTAL_HEX_RELEASE=1` selects the corresponding interpolated Hex dependency; the exact-candidate archive metadata result is retained. |
| Candidate migration source | `accrue/guides/first_hour.md` | Archive bytes copied into host migration directory and applied through host Repo | ✓ WIRED | Candidate source digest matches the recorded archive/host-copy digest; guide names the packaged source path and host command. Prior host fixture result confirms application. |
| `274-VERIFICATION.md` | Phase 273 source inventory | Candidate SHA descends from pinned snapshot | ✓ WIRED | `git merge-base --is-ancestor` passed for pinned `fba997d6…` and candidate `7703ad59…`; inventory records the pinned source SHA. |

### Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| Three Hex archives | Package name/version/dependency metadata and payload | Frozen candidate tree and three Mix project manifests | Yes; actual tarball identities and metadata inspection are retained in the prior run record | ✓ FLOWING (recorded archive run; binaries cleaned) |
| Core migration to host Repo | Migration bytes | Candidate source → core archive → host migration directory | Yes; three-way byte digest and host migration result are retained | ✓ FLOWING (recorded host run) |
| Host migration guidance | Migration path and commands | Packaged migration path and host-owned Repo workflow | Yes; direct source inspection plus recorded host execution | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command/evidence | Result | Status |
|---|---|---|---|
| Local linked-package/version/dependency contract | Four release validators run from the current checkout; no package/release input differs from frozen candidate SHA | All exited 0; versions remain `1.7.0` | ✓ PASS |
| Archive-backed host migration applies and changes only the new-write default | Recorded `bash …/verify-host-migration.sh` against the frozen candidate; exact helper was removed after cleanup | Exit 0; host Repo applied archived bytes, a non-UTC new write matched the UTC expression, historical value stayed unchanged, and second migration was a no-op | ✓ PASS (retained run evidence; not rerun) |
| Exact-candidate remote Release Please target and commit-window result | Not run | Requires remote candidate evaluation; no push or remote release operation was performed | ? DEFERRED to Phase 275; not a pass |

The Phase 273 focused regression suite passed 42 tests immediately before this verification, as reported by the orchestrator. It was not rerun. A preliminary validator attempt from a bare `git archive` lacked Mix dependency directories; that incomplete invocation is not treated as a product failure. The four validators were rerun successfully from the existing checkout with installed locked dependencies.

### Probe Execution

No executable `probe-*.sh` was declared by the plan or present in the conventional project probe location. The six planned edge probes are tracked below; they are not represented as a separate script run.

| Probe | Evidence or limit |
|---|---|
| PKG-01 adjacency: equal versions across distinct package names; duplicate identity rejected | All three package identities and versions are separately recorded from archive metadata; validator and keyed archive checks passed. No generalized arbitrary-record parser is claimed. |
| PKG-01 empty: missing package/metadata/manifest/migration fails closed | Archive helper result records exact expected packages and required metadata; a missing-migration archive control was rejected. |
| PKG-01 encoding: migration identity is byte equality | Candidate source hash recomputed; archive/host hashes and byte comparisons, including a changed-byte negative control, are recorded. |
| PKG-01 ordering: package ordering does not omit equal-version siblings | Helper evidence checks package identities by name and found all three. Arbitrary permutation testing was not performed and is not claimed. |
| MIG-01 idempotency | Recorded host fixture ran `mix ecto.migrate` twice; second run did not change the default, historical value, or migration row count. |
| MIG-01 concurrency/interruption | Not tested. The security assessment accepts this low-risk limit for this bounded phase; it is not a verified guarantee. |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| PKG-01 | `274-01-PLAN.md` | Linked release outputs agree and readiness dry-run proves all packages, target version, and nontruncation | PARTIAL | Local release contracts, docs, and archive metadata pass; exact-candidate remote result is deferred and remains unavailable. `.planning/REQUIREMENTS.md` correctly leaves the requirement unchecked/partial. |
| MIG-01 | `274-01-PLAN.md` | Event UTC migration is packaged and host instructions/install path explain effects and historical limit | SATISFIED | Archived migration hash and host Repo result are recorded; source/docs confirm new-write behavior and historical-row limit. `.planning/REQUIREMENTS.md` marks it complete. |

No other requirement is mapped to Phase 274, so there are no orphaned Phase 274 requirement IDs.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| — | — | None found in the five changed implementation documents | — | `TBD`, `FIXME`, `XXX`, `TODO`, `HACK`, and placeholder implementation markers were absent. |

### Flagged Prohibitions

All three plan prohibitions remain **FLAGGED-UNVERIFIED** as required by the plan; no flag was silently converted into an automated pass. Their wording/evidence checks were reviewed here, so they do not require a separate human handoff. The prohibition statuses themselves remain unresolved and are not authoritative passes.

| Prohibition | Evidence checked | Disposition |
|---|---|---|
| Do not represent local or historical evidence as a passing exact-candidate remote Release Please run. | Direct review of `RELEASING.md`, release notes, and this report confirms that remote dry-run, target version, and nontruncation remain unavailable; PKG-01 remains partial. | FLAGGED-UNVERIFIED; wording reviewed, prohibition not converted to PASS |
| Do not push, mutate a PR, dispatch a workflow, merge, or publish as part of local readiness. | This verifier's tool activity consists of local file/Git/GSD checks and a read-only local DB inventory; committed phase records report no remote operation. No remote query or mutation was used to reach this disposition. | FLAGGED-UNVERIFIED; activity reviewed, prohibition not converted to PASS |
| Do not imply the migration reconstructs prior non-UTC timestamps. | Direct review of host guides, changelog, and release notes confirms prior values may remain shifted; the retained host result records the historical fixture row unchanged. | FLAGGED-UNVERIFIED; wording/result reviewed, prohibition not converted to PASS |

### Planner Review Checks

Both `<human-check>` blocks on auto tasks were harvested and completed during this independent review. They explicitly require no owner acknowledgement:

| Check | Result |
|---|---|
| Confirm migration guidance is precise, historical notes keep version context, no target version is guessed, and remote limitation is explicit. | Completed: source docs retain historical context and explicit remote boundary; versions remain `1.7.0`. |
| Compare final record to command output, SHA, archive/host evidence, later input changes, and registry/historical limits. | Completed: candidate and source archive digests were recomputed; no post-candidate release-input changes exist; retained evidence distinguishes archive path from registry resolution and preserves limits. |

### Human Verification Required

None. The three prohibition evidence checks were dispositioned from the documents, retained host result, this verifier's local tool activity, and committed phase records. Their required `FLAGGED-UNVERIFIED` statuses and count remain intact; the only open acceptance row is the exact-candidate remote Release Please result.

### Gaps Summary

Local release-contract checks, package archive evidence, migration delivery, host instructions, and cleanup are established. The exact-candidate Release Please dry-run, computed target version, and observed commit-window nontruncation remain an open PKG-01 gap under the no-push boundary; Phase 275 has a planned exact-candidate gate follow-up, but no result is assumed. MIG-01 passes on the retained archive-backed host Repo proof and historical-row evidence. Three prohibitions remain prominently `FLAGGED-UNVERIFIED`, with their evidence checks reviewed and no automated pass inferred. No push, PR mutation, workflow dispatch, merge, publication, archive rebuild, or host database recreation occurred during this verification.

---

_Verified: 2026-12-05T22:01:50Z_
_Verifier: the agent (gsd-verifier)_
