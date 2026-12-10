# Phase 273: Candidate lineage and source reconciliation - Context

**Gathered:** 2026-12-05
**Status:** Ready for planning

<domain>
## Phase Boundary

Identify the published 1.7.0 baseline, the current local source-lineage snapshot, the three linked package roots, and a complete path-level inventory of changes since that baseline. Reconcile every package source change with completed v1.68–v1.73 phase or Event UTC quick-task evidence, or record an explicit disposition. Keep the older Phase 254 PR/CI evidence bound to the SHA it tested. Any new public branch, PR, or workflow dispatch is a separate outward-facing action and is not authorized by this phase.

</domain>

<decisions>
## Implementation Decisions

### Candidate lineage
- Use the shared published package release tag accrue-v1.7.0 at 20a3982c2b0fe834773efcd7be803d19981a2b26 as the comparison base. The accrue, accrue_admin, and accrue_portal 1.7.0 tags point to this same commit. — **Reversibility:** costly — changing the base would change the complete source diff and its path-level attribution.
- Record local HEAD fba997d62ebda741350fe0c5cd8f7829bb1bbe4d on gsd/phase-252-production-backed-subscription-stories as this phase's candidate source snapshot. It is 1,313 commits after the published package tag and includes the completed v1.68–v1.73 source line plus the Event UTC quick task. Phase 274 will change package release metadata; therefore its resulting exact head must supersede this snapshot for release checks. — **Reversibility:** costly — exact-candidate CI evidence must name the immutable SHA actually tested.
- Do not use origin/main or PR #58's older head as a substitute for the package release tag or current candidate snapshot.

### Package and repository inventory
- Cover all tracked paths under accrue/, accrue_admin/, and accrue_portal/, including production code, tests, migration, package metadata, assets, and generated or temporary files; classify each path by role and disposition.
- Map package source changes to completed phase or quick-task evidence. Commit history can corroborate the mapping but is not sufficient evidence on its own.
- Keep all changed paths outside the three package roots in a separate repository-change disposition so unrelated or unexplained changes remain visible.
- The candidate package boundary is the three linked packages; no product capability or public API expansion is included.

### Prior CI and external actions
- PR #58 remains a Phase 254 draft, not for merge. Its live head is 48500df706abda8afbf760c49bf5fb0f18f00625, distinct from the current local candidate snapshot. The CI workflow failed in run 41763455384; AccrueAdmin Browser UAT passed in run 41763455382. Both results remain evidence about that exact PR head only.
- Do not push a new branch, update PR #58, open another PR, or dispatch remote workflows in Phase 273. If an exact-head remote run is required later, identify the proposed operation and stop for explicit approval before it happens.
- Public merge and Hex publication remain outside this milestone.

### Decided autonomously
- Keep non-package repository changes in a separate disposition list instead of mixing them into the package-source mapping — this grouping is cheap to change before the inventory is consumed.

### the agent's Discretion
- Choose the smallest reviewable inventory representation that preserves exact paths, package ownership, source role, provenance, and disposition.
- Derive repeated source-to-phase mappings from canonical repository and phase evidence rather than copying the same explanation for every file.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- accrue-v1.7.0, accrue_admin-v1.7.0, and accrue_portal-v1.7.0 provide a shared exact release anchor.
- .planning/milestones/v1.68-phases/ through .planning/milestones/v1.73-phases/ contain the completed phase plans, summaries, and verification evidence.
- .planning/quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md records the migration and its verification.
- Git's full-SHA revision and diff commands can produce reproducible candidate/path inventories without changing repository state.

### Established Patterns
- The project keeps public CI evidence attached to the exact SHA it tested and requires explicit maintainer approval for new public pushes.
- Completed milestone archives and quick-task summaries are the provenance sources; historic PR status is kept separate from candidate readiness.
- No .planning/codebase/ maps were present during the scout.

### Integration Points
- The three package roots are accrue/, accrue_admin/, and accrue_portal/.
- The Event migration is accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs; its regression coverage is in accrue/test/accrue/events/record_test.exs.
- PR #58 is https://github.com/szTheory/accrue/pull/58; its remote head remains 48500df706abda8afbf760c49bf5fb0f18f00625.

</code_context>

<specifics>
## Specific Ideas

- Preserve the full 40-character base and head SHAs in the inventory and all evidence references.
- The initial accrue-v1.7.0...HEAD path scan contains 407 package paths: 17 under accrue/, 388 under accrue_admin/, and 2 under accrue_portal/. It also contains 9,098 .planning/ paths and 317 other paths. These are scoping counts only; classify their role before claiming a path is shipped package content.
- PR #58's open draft metadata and its two workflow outcomes were retrieved against head 48500df706abda8afbf760c49bf5fb0f18f00625; neither outcome establishes readiness of fba997d62ebda741350fe0c5cd8f7829bb1bbe4d or a later release head.
- The Event UTC quick task verified that the migration corrects new writes after hosts apply it; historical rows may retain shifts because the original session time zone is unavailable.

</specifics>

<deferred>
## Deferred Ideas

- Creating or pushing a release-candidate branch, opening a new draft PR, or dispatching public CI; revisit only if the exact-candidate verification plan requires it and the owner explicitly authorizes the outward-facing action.
- Public merge and Hex publication.

</deferred>
