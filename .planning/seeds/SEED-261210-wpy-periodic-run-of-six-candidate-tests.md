---
id: SEED-261210-wpy
status: dormant
planted: 2026-12-10
planted_during: v1.74 milestone close (Phase 275 GATE-01 accepted as passed-with-known-limits)
trigger_when: the next milestone touches CI, release gates, candidate lineage or the Storybook/Phase 200 catalog; or any release candidate is being prepared; or a scheduled or nightly CI lane is added or reviewed; or either of the two named test groups is edited
scope: Small. One scheduled workflow job (or a documented release-checklist step) and a short runbook note
---

# Run the six tests that default hosted CI skips, on a schedule

Phase 275 repaired the hosted failures on candidate `226d936d2`. In doing so, six tests left default hosted execution. On 2026-12-10 the maintainer chose "Accept as limits and archive" for GATE-01, so v1.74 closed with GATE-01 Passed-with-known-limits. This seed is the follow-up so those six tests are exercised periodically instead of never.

## Why This Matters

A test that never runs proves nothing. The acceptance covers one release (1.8.0). It does not make the coverage gap go away for the next one.

The six tests:

1. **Four candidate-lineage tests** in `scripts/ci/verify_candidate_lineage.test.mjs`. They pin a commit in history and skip when the checkout has filtered history (commit `47c5344d2`). They run only with `REQUIRE_HISTORY=1` in an unfiltered clone (full `fetch-depth: 0` clone, with the pinned candidate commit reachable).
2. **Two catalog evidence-capture tests** in `accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js` (the plan20 preflight and the catalog matrix). They are opt-in via `ACCRUE_ADMIN_CATALOG_CAPTURE=1` (commit `eb1de432a`). They compare against the frozen Phase 256.1 catalog, whose source digests are pinned to the 2026-11-20 tree, so they need the catalog regenerated first. They are slow, which is why they left the PR gate.

Neither group was run on `226d936d2`. Nothing in this repository shows the six tests pass today.

## Direction

- Lineage group: add a scheduled (nightly or weekly) job, or a release-checklist step, that checks out with full history and runs the lineage test file with `REQUIRE_HISTORY=1`. Cheap, so it can also run on release branches.
- Catalog group: decide first whether the frozen 256.1 comparison is still meaningful. If it is, regenerate the catalog and run with `ACCRUE_ADMIN_CATALOG_CAPTURE=1` on a schedule; if it is not, retire the two tests with a recorded reason instead of leaving them as permanent skips.
- Either way, make a skipped-by-default test visible: the job should fail when the opt-in variable is set but zero tests ran (a check that finds nothing must be shown able to find something).

## When to Surface

**Trigger:** the next milestone touches CI, release gates, candidate lineage, or the Storybook catalog; a release candidate is being prepared; a scheduled or nightly lane is added or reviewed; or either test group is edited.

Offer this seed whenever a milestone includes a release or integration phase. Surface it together with SEED-261209-ci1 (CI fail-fast and feedback latency), since both reshape which checks run when.

## Scope Estimate

**Small.** One scheduled job plus a runbook line for the lineage group; the catalog group may need a small decision phase.

## Breadcrumbs

- `.planning/milestones/v1.74-phases/275-exact-candidate-gates-and-blocker-closure/275-VERIFICATION.md` (the gap: GATE-01 coverage clause) and `275-HOSTED-EXACT-SHA-EVIDENCE.md`
- `.planning/milestones/v1.74-phases/276-release-decision-handoff/276-RELEASE-OUTCOME.md` ("Still open", GATE-01 Partial)
- `.planning/milestones/v1.74-REQUIREMENTS.md` (GATE-01 recorded as complete with this limit)
- `scripts/ci/verify_candidate_lineage.test.mjs` (`historyTest`, `REQUIRE_HISTORY`)
- `accrue_admin/e2e/admin-storybook-a11y-phase200.spec.js` (the two `ACCRUE_ADMIN_CATALOG_CAPTURE` skips)
- Commits `47c5344d2` and `eb1de432a`
- Related seed: `SEED-261209-ci1-ci-fail-fast-and-feedback-latency.md`

## Notes

The maintainer's acceptance is a recorded limit, not evidence the six tests pass.
