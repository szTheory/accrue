---
date: "2026-12-07"
candidate: 50b4cb311692796afd7cf7cd95e4c58071b7aed2
status: owner_checkpoint
---

# Candidate publication preflight

## Confirmed remote state

- The local Accrue candidate is `50b4cb311692796afd7cf7cd95e4c58071b7aed2` on `gsd/phase-252-production-backed-subscription-stories`.
- Draft PR #58 is still open against `main`; its remote head is `48500df706abda8afbf760c49bf5fb0f18f00625` (2026-11-03). Its current diff is 364 files and 111,581 additions.
- Remote `main` is `891ed451b16905ea4a71d6b3653310202bb10b5e` (2026-10-26). The candidate is a descendant, but is 1,364 commits beyond it and 1,048 commits beyond PR #58's head.

## Publishing the branch as-is

The candidate diff against `main` is 9,773 files (`+20,195,402 / -9,187`), including 9,041 `.planning/` files. Updating PR #58 directly would move it forward by 1,048 commits; the incremental diff from its current head is 9,659 files (`+20,088,038 / -12,544`). This would expose a very large set of planning evidence and make the existing draft substantially harder to review.

Do not push the current branch as-is. This is a candidate delivery-shape problem, not a source-code test failure. The workspace-binding correction is already recorded in [the cross-project incident note](../../notes/2026-12-06-cross-project-context-boundary.md); no emulator files or paths were added to Accrue.

## Lower-noise projection

The project's default `$gsd-pr-branch` mode filters transient phase/evidence directories while keeping structural planning files. A read-only projection over `main..50b4` would retain 785 files: 732 non-planning files and 53 planning files, with about 231,475 added and 9,177 deleted text lines (146 binary files). It would exclude 8,988 transient planning files.

This projection has not been materialized, locally gated, or published. Creating it will produce a different commit SHA. Before using it as the release candidate, build it in an isolated clean checkout, verify its exact source diff and required planning inputs, then run the cheapest preflight checks followed by the full local candidate cohort. Preserve the current draft PR #58 and its SHA-bound history during that work.

## Boundary and next action

No branch, PR, workflow, provider, merge, or package-publication mutation was made. The owner must authorize publishing a reconciled candidate ref for GitHub checks and a Stripe **test-mode** provider run. Release Please evidence can then be collected as a read-only dry run against that exact remote ref. Keep HOLD until the required candidate-bound results pass; do not merge or publish Hex as part of this preflight.
