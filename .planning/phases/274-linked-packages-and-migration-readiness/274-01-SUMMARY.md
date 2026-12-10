---
phase: 274-linked-packages-and-migration-readiness
plan: "01"
subsystem: packages
tags: [elixir, hex, ecto, postgresql, release-please, migration]
requires:
  - phase: 273
    provides: Pinned candidate lineage and source reconciliation
provides:
  - Host-owned copy-and-migrate guidance for the UTC Event timestamp migration
  - SHA-bound local metadata evidence for all three linked Hex packages
  - Archive-backed host Repo migration proof and explicit historical-row limit
  - A Phase 275 handoff with the frozen candidate SHA and remote-evidence boundary
affects: [phase-275-exact-candidate-gates-and-blocker-closure]
actuals:
  tokens: 10745
  tasks: 3
  commits: 4
tech-stack:
  added: []
  patterns:
    - Inspect the exact built Hex tarball bytes with Hex.Tar.unpack!/2 before host migration checks
    - Keep local archive/path evidence distinct from remote Release Please and Hex registry evidence
key-files:
  created:
    - .planning/phases/274-linked-packages-and-migration-readiness/274-VERIFICATION.md
    - .planning/phases/274-linked-packages-and-migration-readiness/deferred-items.md
  modified:
    - accrue/guides/first_hour.md
    - examples/accrue_host/README.md
    - accrue/guides/release-notes.md
    - accrue/CHANGELOG.md
    - RELEASING.md
    - .planning/phases/274-linked-packages-and-migration-readiness/274-VALIDATION.md
key-decisions:
  - Keep package versions at 1.7.0; do not guess a target version without candidate-specific Release Please output.
  - Treat the exact-candidate remote readiness result as unavailable and leave PKG-01 partial.
  - Use actual archives for package and host migration evidence; a local path dependency does not establish Hex registry resolution.
  - Describe the migration as a UTC default correction for new writes; historical non-UTC values may remain shifted.
requirements-completed: [MIG-01]
coverage:
  - id: D1
    description: Existing hosts can copy the packaged UTC migration and apply it with their own Repo; prior shifted values are not reconstructed.
    requirement: MIG-01
    verification:
      - kind: integration
        ref: "274-VERIFICATION.md#Archive-and-Host-Results (host helper exit 0 against candidate 7703ad59eb3b1343b15dbe27227a255bce7a7c29)"
        status: pass
    human_judgment: false
  - id: D2
    description: Three linked package archives agree locally at 1.7.0; exact-candidate remote readiness remains unresolved.
    requirement: PKG-01
    verification:
      - kind: other
        ref: "274-VERIFICATION.md#Archive-and-Host-Results (final --all archive helper exit 0 against candidate 7703ad59eb3b1343b15dbe27227a255bce7a7c29)"
        status: pass
      - kind: other
        ref: "Exact-candidate Release Please dry-run, target version, and commit-window nontruncation"
        status: unknown
    human_judgment: false
commits: 4
plan_head_before: 5f9682a834bdba1b23656bde74f8d79031ccf9ea
plan_head_after: a0284be71d2e39cb6e6dd81cd8cc88eecdf560ec
duration: 60min
completed: 2026-12-05
status: complete
verification_status: gaps_found
---

# Phase 274 Plan 01: Linked packages and migration readiness Summary

**Host migration guidance and a SHA-frozen three-package Hex candidate with archive-backed UTC migration proof.**

## Performance

- **Duration:** 60 minutes (measured from the Phase 274 execution start recorded in STATE)
- **Started:** 2026-12-05T20:21:13Z
- **Completed:** 2026-12-05T21:20:53Z
- **Tasks:** 3
- **Files modified:** 11

## Accomplishments

- Added synchronized host instructions for copying `20261203000000_set_accrue_event_timestamps_to_utc.exs` from Accrue into the host migration directory and running `mix ecto.migrate` with the host Repo.
- Added an unnumbered Unreleased candidate story and clarified that applying the migration changes future `inserted_at` values; prior non-UTC timestamps cannot be reconstructed and may remain shifted.
- Preserved the three current package versions at 1.7.0, their linked Release Please contract, and the 2000-commit search-depth setting. Updated `RELEASING.md` to separate local artifact proof from exact-candidate remote readiness.
- Built and unpacked all three actual Hex archives from frozen source SHA `7703ad59eb3b1343b15dbe27227a255bce7a7c29`; applied the core archive's exact migration bytes through a disposable host Repo and verified the UTC default, non-UTC insert, historical-row preservation, repeat-run behavior, and cleanup.

## Task Commits

1. **Task 1: Prove archived migration delivery and document the host step** — `62a241bc3` (`docs(274-01): document host UTC event migration`)
2. **Task 2: Align the release story and preserve linked-version authority** — `7703ad59e` (`docs(274-01): align UTC candidate release guidance`)
3. **Task 3: Verify and record the frozen candidate** — `2695fd0ca` (`docs(274-01): record frozen candidate verification`)
4. **Task 3 verification metadata correction** — `a0284be71` (`docs(274-01): use supported verification status`)

The immutable package/release candidate is Task 2 commit `7703ad59eb3b1343b15dbe27227a255bce7a7c29`. Task 3 and later planning/bookkeeping commits are evidence descendants and do not change package or release inputs.

## Files Created or Modified

- `accrue/guides/first_hour.md` — host migration copy and apply steps.
- `examples/accrue_host/README.md` — matching example-host instructions.
- `accrue/guides/release-notes.md` — Unreleased Event UTC correction and historical 1.7.0 context.
- `accrue/CHANGELOG.md` — precise Unreleased language for post-migration new writes and historical rows.
- `RELEASING.md` — local candidate archive procedure and the unavailable remote boundary.
- `.planning/phases/274-linked-packages-and-migration-readiness/274-VERIFICATION.md` — archive hashes, migration evidence, requirement dispositions, edge probes, limits, and cleanup.
- `.planning/phases/274-linked-packages-and-migration-readiness/274-VALIDATION.md` — completed verification map and explicit unavailable criterion.
- `.planning/phases/274-linked-packages-and-migration-readiness/deferred-items.md` — scoped record of inherited planning-document whitespace.

## Decisions Made

- Kept all package versions at 1.7.0; no target version was inferred without exact-candidate Release Please output.
- Kept PKG-01 partial because the remote dry-run, computed target version, and nontruncation observation remain unavailable under the no-push boundary.
- Used exact local Hex archive bytes for package and host migration proof, while stating that the temporary path dependency does not prove registry resolution.
- Preserved the historical-row limitation in the release story, changelog, host guides, and evidence report.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking helper incompatibility] Adjusted the Hex metadata/payload assertion**
- **Found during:** Task 1 archive validation
- **Issue:** `Hex.Tar.unpack!/2` exposed directory entries in `metadata.files` and added its generated `hex_metadata.config` sidecar, so a strict path-for-path comparison incorrectly rejected the valid archive.
- **Fix:** Compared declared regular payload files to unpacked files while excluding the Hex-generated sidecar, and required README, CHANGELOG, and LICENSE to appear in metadata.
- **Files modified:** Task-owned temporary `verify-package-artifacts.sh` only.
- **Verification:** Core tracer and final three-package archive checks passed; the exact archive metadata and payload inventories matched.

**2. [Rule 3 - Blocking fixture incompatibility] Matched PostgreSQL's rendered UTC expression**
- **Found during:** Task 1 host migration validation
- **Issue:** PostgreSQL rendered the default as `(now() AT TIME ZONE 'UTC'::text)`, while the helper expected a literal `timezone` token.
- **Fix:** Asserted the parsed `AT TIME ZONE`, `UTC`, and `now()` expression.
- **Files modified:** Task-owned temporary `verify-host-migration.sh` only.
- **Verification:** Final host Repo check confirmed the default, non-UTC new-write result, unchanged historical value, and idempotent second run.

**3. [Rule 3 - Blocking local runtime setup] Preserved the selected asdf runtime in the isolated host**
- **Found during:** Task 1 host fixture setup
- **Issue:** The asdf shim could not resolve Mix/Elixir from the temporary host directory, and an uppercase database suffix did not match PostgreSQL's lowercase database identity.
- **Fix:** Copied the committed `.tool-versions` into the temporary host, invoked the selected Mix binary, and lowercased the unique database suffix.
- **Files modified:** Task-owned temporary `verify-host-migration.sh` only.
- **Verification:** All baseline, migration, and repeat commands passed; the fixture dropped and verified its uniquely owned database.

**4. [Rule 3 - Blocking workflow metadata incompatibility] Used the supported verification status**
- **Found during:** Final ROADMAP bookkeeping
- **Issue:** The roadmap updater accepts only `passed`, `gaps_found`, or `human_needed`; it rejected the report's descriptive `partial` status.
- **Fix:** Set report metadata to `gaps_found` while keeping PKG-01 explicitly partial in the body and requirements record.
- **Files modified:** `.planning/phases/274-linked-packages-and-migration-readiness/274-VERIFICATION.md`
- **Verification:** The roadmap updater accepted the report and kept the phase in progress; no package/release input changed.
- **Committed in:** `a0284be71`

**Total deviations:** 4 executor/tool compatibility corrections (three temporary-helper fixes and one verification-metadata correction). **Impact:** They preserve the approved evidence contract without changing runtime behavior or remote scope.

## Issues Encountered

- The pinned-base `git diff --check` reports trailing spaces in existing Phase 273/274 planning Markdown. It is outside this task's release-input scope, remains unchanged, and is listed in `deferred-items.md`; targeted checks of the changed guidance and runbook pass.
- No dependency install, remote readiness run, push, PR mutation, workflow dispatch, merge, or package publication occurred.

## User Setup Required

None. The remote exact-candidate release criterion remains for separately authorized candidate preparation; no user action is needed to complete this local plan.

## Next Phase Readiness

Phase 275 can use candidate source SHA `7703ad59eb3b1343b15dbe27227a255bce7a7c29` and the evidence in `274-VERIFICATION.md`. It must preserve the PKG-01 remote limitation and rerun source-bound checks if any package or release input changes.

## Self-Check: PASSED

- `274-VERIFICATION.md`, `274-VALIDATION.md`, and `deferred-items.md` exist.
- Task commits `62a241bc3`, `7703ad59e`, `2695fd0ca`, and `a0284be71` are ancestors of the current plan head.
- The plan ledger measures four commits from `5f9682a834bdba1b23656bde74f8d79031ccf9ea` through `a0284be71d2e39cb6e6dd81cd8cc88eecdf560ec`.
- The source candidate SHA remains `7703ad59eb3b1343b15dbe27227a255bce7a7c29`; later evidence and bookkeeping do not modify candidate package/release files.

---
*Phase: 274-linked-packages-and-migration-readiness*
*Completed: 2026-12-05*
