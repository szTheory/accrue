# Phase 274: Linked packages and migration readiness - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-05
**Phase:** 274-linked-packages-and-migration-readiness
**Areas discussed:** linked package versioning, candidate-bound release evidence, package artifact and migration delivery, scope and deferred todos

---

## Linked package versioning

| Option | Description | Selected |
|--------|-------------|----------|
| Guess a target version from the phase label or commit range | Set package versions and changelog headings before observing the release plan. | |
| Use the current Release Please plan as the authority | Derive the stable target from a candidate-specific release plan and keep all three packages linked. | ✓ |

**User's choice:** No interactive choice; `--auto` selected the evidence-based default.
**Notes:** Preserve the existing combined linked-versions configuration and interpolated sibling dependencies. Keep the current `1.7.0` baseline until the actual plan establishes a target. Retain the 2,000-commit ceiling unless a candidate run proves truncation.

## Candidate-bound release evidence

| Option | Description | Selected |
|--------|-------------|----------|
| Reuse the configured readiness script's default branch or an earlier run | The script currently defaults to `integration/v1.62-candidate-recut` and reads remote configuration/history. | |
| Require evidence for the Phase 274 candidate and label remote proof unavailable if it needs a push | The local candidate must not be represented by stale remote evidence; no branch or workflow is changed in this phase. | ✓ |

**User's choice:** No interactive choice; `--auto` selected the evidence-bound default.
**Notes:** The current script ignores the local worktree. Do not push a public branch, update a PR, or dispatch remote CI as part of this phase. If exact-candidate remote proof cannot be obtained locally, preserve that as an explicit limitation rather than claiming a pass.

## Package artifact and Event migration delivery

| Option | Description | Selected |
|--------|-------------|----------|
| Treat source-file presence as sufficient | The migration is visible in the repository, but package inclusion is unproven. | |
| Build and inspect local archives for all three packages | Verify release metadata and confirm the core archive carries the migration; use no publish action. | ✓ |

**User's choice:** No interactive choice; `--auto` selected the package-bound evidence default.
**Notes:** The host guidance must include copying the migration and running `mix ecto.migrate`, state that the default affects new writes, and retain the limitation for historical rows written under non-UTC sessions.

## Scope and pending todos

| Option | Description | Selected |
|--------|-------------|----------|
| Fold matching Admin UI todos into the release phase | Expand package readiness into unrelated UI hierarchy or Storybook route work. | |
| Keep unrelated todos pending | Preserve the bounded package and migration scope. | ✓ |

**User's choice:** No interactive choice; `--auto` selected the scope-aligned default.
**Notes:** Neither todo matched the package/migration acceptance criteria. No todo was folded into Phase 274.

## the agent's Discretion

- Select the smallest reproducible local archive and host-fixture procedure that proves the package install path.
- Reuse existing contract scripts without weakening checks.
- Keep disposable outputs scoped to one temporary directory and clean them after retaining needed evidence.

## Deferred Ideas

- Exact-candidate remote branch, PR, or workflow operations, if later required for remote proof.
- Public merge and Hex publication.
- Admin UI hierarchy review and Storybook route-target reconciliation remain in their existing pending todos.
