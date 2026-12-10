# Phase 274: Linked packages and migration readiness - Context

**Gathered:** 2026-12-05
**Status:** Ready for planning

<domain>
## Phase Boundary

Prepare the three linked package release contracts and prove that the Event UTC migration and its release metadata are delivered to adopters through the package install path. Work from the Phase 273 source snapshot `fba997d62ebda741350fe0c5cd8f7829bb1bbe4d`; Phase 274's resulting commit becomes the exact candidate head for Phase 275. Keep release output aligned with the repository's combined linked-version automation, verify locally built package artifacts, and explain the host migration steps and historical-row limit. Do not push a branch, open or update a PR, dispatch a remote workflow, merge, or publish packages.

</domain>

<decisions>
## Implementation Decisions

### Linked release contract
- Keep `accrue`, `accrue_admin`, and `accrue_portal` in one combined Release Please plan with the existing `linked-versions` plugin and lockstep package versions.
- Treat the current Release Please dry-run output as the authority for the target version. Derive the version from the plan; do not guess or hardcode a new release number in advance.
- Keep `commit-search-depth: 2000` unless a candidate-specific run proves that the commit window truncates. Any change must preserve the existing fail-closed truncation check.
- Preserve the sibling packages' interpolated `{:accrue, "~> #{@version}"}` dependency and their explicit Hex-release build mode.

### Candidate evidence and artifact boundary
- Bind all release-readiness evidence to the exact candidate SHA. Phase 273's `fba997d62ebda741350fe0c5cd8f7829bb1bbe4d` is the starting snapshot; the final Phase 274 commit supersedes it for Phase 275.
- Build and inspect local package artifacts for all three packages, including their release metadata and the core migration. Artifact creation is local verification; no package is published.
- The current readiness script reads release config and history from a pushed GitHub branch, ignores the local worktree, and defaults to the historical `integration/v1.62-candidate-recut`. Do not treat that default or any historical output as evidence for this candidate. If exact-candidate proof requires a remote branch, record that as unavailable within this phase's authorization rather than pushing or claiming a pass.

### Event UTC migration and host guidance
- Ship the migration through the core package's existing `priv` package allowlist and verify it is present in the built artifact.
- Host guidance must say to copy the migration from `Accrue`'s `priv/repo/migrations` into the host migration directory and run `mix ecto.migrate`.
- Describe the behavior precisely: the database column default sets new `inserted_at` values in UTC after the migration is applied; historical values written under non-UTC sessions cannot be reconstructed and may remain shifted.
- Keep this work focused on release readiness and migration delivery; do not add unrelated billing behavior or UI work.

### the agent's Discretion
- Choose the smallest reproducible local artifact inspection and install-fixture procedure that proves package contents and host instructions without publishing or using live providers.
- Reuse the existing release-contract, manifest-alignment, release-notes, and package verification scripts where their assertions apply to the candidate.
- Keep any disposable package or host-fixture output in a per-run temporary directory and remove it after preserving required evidence.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Milestone scope and source boundary
- `.planning/ROADMAP.md` §Current Milestone, Phase 274 — phase goal, success criteria, and release boundary.
- `.planning/REQUIREMENTS.md` — PKG-01 and MIG-01 acceptance requirements.
- `.planning/PROJECT.md` — stable-core posture, package ownership, and release/publication authority.
- `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-CONTEXT.md` — pinned source snapshot and evidence boundary.
- `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.md` — candidate package and migration provenance.
- `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-VERIFICATION.md` — Phase 273 verification and exact source SHA.

### Release automation and package contracts
- `release-please-config.json` — linked components, combined release configuration, and commit-search depth.
- `.release-please-manifest.json` — current package versions.
- `RELEASING.md` §Release PR readiness proof and §Routine linked releases — dry-run semantics, release ordering, and package release procedure.
- `scripts/ci/verify_release_pr_readiness.sh` — candidate dry-run assertions and remote-branch behavior.
- `scripts/ci/verify_release_contract.sh` — linked release scope and release-policy contract.
- `scripts/ci/verify_release_manifest_alignment.sh` — manifest, package versions, and sibling dependency alignment.
- `scripts/ci/verify_release_notes_contract.sh` and `scripts/ci/verify_release_changelog_curated.sh` — release-note and changelog contracts.
- `accrue/mix.exs`, `accrue_admin/mix.exs`, and `accrue_portal/mix.exs` — versions, package file allowlists, and release dependency configuration.
- `accrue/CHANGELOG.md`, `accrue_admin/CHANGELOG.md`, and `accrue_portal/CHANGELOG.md` — authoritative package changelogs.
- `accrue/guides/release-notes.md` — adopter-facing release story and known-issue language.

### Migration delivery and host installation
- `accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs` — UTC default migration.
- `accrue/guides/first_hour.md` — host installation path and package setup.
- `accrue/guides/release-notes.md` — existing release-note description of the UTC correction.
- `.planning/quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md` — migration rationale, behavior, and historical-row limit.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `scripts/ci/verify_release_pr_readiness.sh`, `verify_release_contract.sh`, `verify_release_manifest_alignment.sh`, `verify_release_notes_contract.sh`, and `verify_release_changelog_curated.sh` already enforce parts of the linked-release contract.
- All three package `mix.exs` files define a Hex package allowlist. Core includes `priv`, so the migration can ship without changing the package boundary.
- `RELEASING.md` documents the existing combined Release Please and ordered Hex publication process.

### Established Patterns
- Release Please is configured for a single combined PR and linked package versions; admin and portal dependencies interpolate the package version.
- Readiness evidence must identify its source SHA. The existing dry-run script deliberately reads a pushed GitHub branch, not the local working tree.
- Migration ownership stays with the host application: hosts copy Accrue migrations and run them with their own Repo.

### Integration Points
- `release-please-config.json`, `.release-please-manifest.json`, the three package `mix.exs` files, all three package changelogs, `accrue/guides/release-notes.md`, and `RELEASING.md` form the release contract.
- The migration is `accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs`; the core package is responsible for delivering it to hosts.
- Phase 275 consumes the final Phase 274 candidate head and its release/migration evidence.

</code_context>

<specifics>
## Specific Ideas

- Current manifest and all package `@version` values remain at `1.7.0` until the actual release plan establishes the next stable version.
- A readiness run against `integration/v1.62-candidate-recut` is stale and cannot prove the Phase 274 candidate.
- The package archive is the evidence for migration delivery; source presence alone does not prove that the package allowlist includes it.

</specifics>

<deferred>
## Deferred Ideas

- Creating or updating a public release-candidate branch or PR, and dispatching public CI, remain outside this phase's authority. Revisit only if exact-candidate remote proof is necessary and separately authorized.
- Public merge and Hex publication remain a separate release decision.

### Reviewed Todos (not folded)
- `2026-11-11-recompose-recent-activity-hierarchy.md` — unrelated Admin UI hierarchy work; it does not support package or migration readiness and remains pending.
- `2026-11-15-add-route-target-reconciliation-coverage.md` — unrelated Admin Storybook route coverage; current routes work and it does not support this phase's package or migration acceptance criteria, so it remains pending.

</deferred>

---

*Phase: 274-linked-packages-and-migration-readiness*
*Context gathered: 2026-12-05*
