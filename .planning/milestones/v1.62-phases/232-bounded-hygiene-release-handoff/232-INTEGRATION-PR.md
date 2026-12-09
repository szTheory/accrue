<!-- pr: https://github.com/szTheory/accrue/pull/45 -->

## What a reviewer would reject this for

- One required lane is still red at this head -- `docs-contracts-shift-left` -- and it is red for exactly one reason: this phase has not minted its own executable-UAT artifact yet.
  [Run 35256500599](https://github.com/szTheory/accrue/actions/runs/35256500599), sole failing assertion: `executable UAT contract: FAIL: .planning/phases/232-bounded-hygiene-release-handoff: missing automated UAT artifact`.
- That gap is self-referential -- it closes when phase 232 closes, which is itself gated on this PR existing. The two `human_judgment: true` Executable Acceptance Policy violations that also failed this lane at the re-cut SHA are gone, fixed at `11d42183`.
  Falsify either half: `node scripts/ci/verify_executable_uat_contract.mjs --phase 232`, and `mix test test/accrue/docs/package_docs_verifier_test.exs --seed 0` (46/46).
- `release-gate` was waived red at the re-cut SHA and is green at this head on all three required cells (Floor, Primary, Primary+OpenTelemetry), as is `Annotation sweep`.
  `.planning/WINDOWS.md` rows 13 and 14 still read `waived` deliberately: that ledger records each lane's disposition at the ship window, not live status. The live answer is [run 35256500599](https://github.com/szTheory/accrue/actions/runs/35256500599).
- The full per-lane disposition, including these two waived rows, is committed and joined 1:1 against the live ledger.
  Verify: `node scripts/ci/verify_window_dispositions.mjs --records .planning/phases/232-bounded-hygiene-release-handoff/232-WINDOW-DISPOSITIONS.json --rendered .planning/phases/232-bounded-hygiene-release-handoff/232-WINDOW-DISPOSITIONS.md --expected-repository szTheory/accrue --require-row-join --require-evidence-freshness --require-waiver-completeness --require-determinism`.
- The `admin-ui-ratchet-guardrails` lane stays parked and waived on the merits, not fixed -- `ledger.baseline.json` reports `frozen: false`.
  See `.planning/WINDOWS.md` row 11.
- Deliberately not in this cleanup: no remote branch or tag is deleted or renamed, classification-only, per the maintainer's decision.
  See [`232-HYGIENE-DISPOSITIONS.md`](https://github.com/szTheory/accrue/blob/gsd/milestone-v1.62-release-integration-hygiene/.planning/phases/232-bounded-hygiene-release-handoff/232-HYGIENE-DISPOSITIONS.md); one adopter-named remote branch and its origin peer keep their current names, rename deferred to a future capsule mint.

## Provenance

Link `integration/v1.62-candidate-recut` to see how this got here; diff `review/v1.62-candidate-code-only` to see what source behavior changed -- the former is a merge-plus-cherry-picks reconstruction with no independent review value of its own, the latter is the code-only line worth reading line by line.

- **Head branch:** `integration/v1.62-candidate-recut`.
- **Evidence SHA:** `9b50ce6a080b684263de6c53d54e0726df077fa2` -- every CI result cited in this body was measured there. The PR head is that commit plus later merges carrying this body's own corrections, the phase's closing artifacts, and two CI-script repairs.
  CORRECTED 2026-09-17: an earlier revision of this line asserted that the delta since the evidence SHA touches no file outside `.planning/` and `scripts/ci/verify_package_docs.sh`. That is measurably no longer true -- `git diff --name-only 9b50ce6a080b684263de6c53d54e0726df077fa2 origin/integration/v1.62-candidate-recut` now reports two files outside `.planning/`: `scripts/ci/verify_package_docs.sh` and `scripts/ci/preserve_repository_state.sh`. The earlier form also wrote `HEAD`, which resolves differently for every reader; the remote-explicit form above does not.
  Phase 232's closing work reached this branch by ordinary non-force merges rather than a fresh re-cut, so the published tip only ever moved forward: `git merge-base --is-ancestor c1397fe9127a9b4b2b1d3a0758d57879b14f4604 9b50ce6a080b684263de6c53d54e0726df077fa2` exits 0.
- **Known limit of the union proof below:** `verify_recut_candidate.mjs` proves the union at `c1397fe9`, the re-cut point, not at this head -- the two later merges are outside its window.
  What it does still cover is the whole published-release line; the delta it does not cover is milestone-line-only and readable directly: `git log --oneline c1397fe9127a9b4b2b1d3a0758d57879b14f4604..9b50ce6a080b684263de6c53d54e0726df077fa2`.

## What changed, and how to check it

- The re-cut unions the milestone line with the published 1.5.1 release state, proved lossless by blob identity (single-touched paths) and hunk union (co-touched paths), never diffstat.
  Verify: `node scripts/ci/verify_recut_candidate.mjs --record .planning/phases/232-bounded-hygiene-release-handoff/232-ROLLBACK-POINT.json --expected-repository szTheory/accrue --require-shape --require-ancestry --require-revert-proof --require-toolchain --require-supersession --require-union-hunks` -- `inspected=447 co_touched=7 drifted=0`.
- The declared 13-job merge-blocking cohort was re-derived live at the re-cut SHA `c1397fe9` and matched the previously-declared set with zero drift.
- Every lane's disposition is fixed-and-proved or waived-with-owner-and-cause, never silently red -- the ship-window ledger records no open window. [claim:C1]
  Verify: `git cat-file blob '9b50ce6a080b684263de6c53d54e0726df077fa2:.planning/WINDOWS.md' | grep -c -F -- 'open_count: 0'` -> `1`.
- Release Please is proven ready to produce a version-and-changelog-consistent release PR by a side-effect-free dry run: 1.5.1 -> 1.6.0 lockstep across all three packages, 7 planned updates, zero truncation. [claim:C2]
  Verify: `shasum -a 256 '.planning/phases/232-bounded-hygiene-release-handoff/232-RELEASE-PR-DRYRUN.log' | cut -d' ' -f1` -> `89f7ed79969a1f9544711867db955cbb7b3162367baea8f818b57d17b1516da2`.
  The archived log is pinned by content hash, so it cannot be quietly regenerated under the same name: [`232-RELEASE-PR-DRYRUN.log`](https://github.com/szTheory/accrue/blob/gsd/milestone-v1.62-release-integration-hygiene/.planning/phases/232-bounded-hygiene-release-handoff/232-RELEASE-PR-DRYRUN.log); re-run with `bash scripts/ci/verify_release_pr_readiness.sh`.
- The untracked-path/worktree/debug-session/remote-branch classification that gated this cleanup is committed and fails closed both ways (completeness and soundness); it classifies eleven remote branches and structurally cannot express deleting any of them -- every `remote_branch` row carries `retained` or `superseded`, never a deletion. [claim:C3]
  Verify: `grep -c -F -- '"kind": "remote_branch"' '.planning/phases/232-bounded-hygiene-release-handoff/232-HYGIENE-DISPOSITIONS.json'` -> `11`.
  Re-minted at the end of this phase so it also covers the re-cut branch the phase itself published: 25 rows, joined 1:1 against live repository state.
  Verify the join too: `node scripts/ci/verify_hygiene_dispositions.mjs --records .planning/phases/232-bounded-hygiene-release-handoff/232-HYGIENE-DISPOSITIONS.json --rendered .planning/phases/232-bounded-hygiene-release-handoff/232-HYGIENE-DISPOSITIONS.md --expected-repository szTheory/accrue --require-completeness --require-soundness --require-determinism` -- exits 0.
- The bounded cleanup pass is command-backed and capped, never open-ended: eight numbered findings across two passes, one commit per finding. [claim:C4]
  Verify: `grep -c -F -- '"finding":' '.planning/phases/232-bounded-hygiene-release-handoff/232-CLEANUP-FINDINGS.json'` -> `8`.
- Known transition, recorded rather than silently flipped: the never-git-tracked `.tool-versions` is now tracked on this line. [claim:C5]
  Verify: `git ls-files -- '.tool-versions' | wc -l` -> `1`.
- Known transition, recorded rather than silently flipped: the degraded `phase-200` shadow directory is gone, leaving only the good committed archive copy under `.planning/milestones/v1.54-phases/`. [claim:C6]
  Verify: `git cat-file -e '9b50ce6a080b684263de6c53d54e0726df077fa2:.planning/phases/200-idempotent-verification-sign-off' 2>/dev/null && echo true || echo false` -> `false`.

## Rollback

One command, run immediately after this PR lands, against the merge commit GitHub creates: `git fetch origin && git revert -m 1 --no-edit $(git rev-parse origin/main)`.
That single revert is sufficient because the candidate reaches `main` through exactly one merge commit, whatever the branch's internal shape; reverting any one merge *inside* the branch is not sufficient and never was.
Confirm that before trusting anything narrower: `git log --merges --oneline origin/main..origin/integration/v1.62-candidate-recut` lists the branch's internal merges, and no single one of them is the whole change.

## Scope

- Every referenced change maps to `REL-04`, `REL-05`, `HYG-01`, `HYG-02`, or `HYG-03`, or to a numbered row in `232-CLEANUP-FINDINGS.json`.
  See [the findings file](https://github.com/szTheory/accrue/blob/gsd/milestone-v1.62-release-integration-hygiene/.planning/phases/232-bounded-hygiene-release-handoff/232-CLEANUP-FINDINGS.json). Nothing else is in this PR.
- No remote branch or tag is deleted, moved, force-pushed, or rewritten by anything in this PR.
  Every disposition is `retained` or `superseded`, per the structural invariant `232-HYGIENE-DISPOSITIONS.md` enforces (D-47).
- This PR does not merge a Release Please PR, publish to Hex, or move a tag; it only opens (or updates) one integration pull request for review.
  Unchanged before and after: `gh pr list --state open --search "chore: release"` and `git ls-remote --tags origin | wc -l`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
