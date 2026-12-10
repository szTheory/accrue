<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Keep `accrue`, `accrue_admin`, and `accrue_portal` in one combined Release Please plan with the existing `linked-versions` plugin and lockstep package versions.
- Treat the current Release Please dry-run output as the authority for the target version. Derive the version from the plan; do not guess or hardcode a new release number in advance.
- Keep `commit-search-depth: 2000` unless a candidate-specific run proves that the commit window truncates. Any change must preserve the existing fail-closed truncation check.
- Preserve the sibling packages' interpolated `{:accrue, "~> #{@version}"}` dependency and their explicit Hex-release build mode.
- Bind all release-readiness evidence to the exact candidate SHA. Phase 273's `fba997d62ebda741350fe0c5cd8f7829bb1bbe4d` is the starting snapshot; the final Phase 274 commit supersedes it for Phase 275.
- Build and inspect local package artifacts for all three packages, including their release metadata and the core migration. Artifact creation is local verification; no package is published.
- The current readiness script reads release config and history from a pushed GitHub branch, ignores the local worktree, and defaults to the historical `integration/v1.62-candidate-recut`. Do not treat that default or any historical output as evidence for this candidate. If exact-candidate proof requires a remote branch, record that as unavailable within this phase's authorization rather than pushing or claiming a pass.
- Ship the migration through the core package's existing `priv` package allowlist and verify it is present in the built artifact.
- Host guidance must say to copy the migration from `Accrue`'s `priv/repo/migrations` into the host migration directory and run `mix ecto.migrate`.
- Describe the behavior precisely: the database column default sets new `inserted_at` values in UTC after the migration is applied; historical values written under non-UTC sessions cannot be reconstructed and may remain shifted.
- Keep this work focused on release readiness and migration delivery; do not add unrelated billing behavior or UI work.

### the agent's Discretion
- Choose the smallest reproducible local artifact inspection and install-fixture procedure that proves package contents and host instructions without publishing or using live providers.
- Reuse the existing release-contract, manifest-alignment, release-notes, and package verification scripts where their assertions apply to the candidate.
- Keep any disposable package or host-fixture output in a per-run temporary directory and remove it after preserving required evidence.

### Deferred Ideas (OUT OF SCOPE)
- Creating or updating a public release-candidate branch or PR, and dispatching public CI, remain outside this phase's authority. Revisit only if exact-candidate remote proof is necessary and separately authorized.
- Public merge and Hex publication remain a separate release decision.
- `2026-11-11-recompose-recent-activity-hierarchy.md` — unrelated Admin UI hierarchy work; it does not support package or migration readiness and remains pending.
- `2026-11-15-add-route-target-reconciliation-coverage.md` — unrelated Admin Storybook route coverage; current routes work and it does not support this phase's package or migration acceptance criteria, so it remains pending.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PKG-01 | “The linked release output agrees across Release Please configuration and manifest, all three package `@version` values and dependencies, package changelogs and release notes, and the release runbook. The readiness dry-run finds all three packages and does not truncate the commit window.” [VERIFIED: `.planning/REQUIREMENTS.md:15`] | Run existing local release-contract, manifest-alignment, notes, and curated-changelog checks. Build all package archives from the final candidate SHA. Record the exact-candidate remote dry-run as unavailable under this phase's no-push boundary; do not treat the historical default branch as candidate evidence. |
| MIG-01 | “The release includes the Event UTC migration and host instructions that explain how to apply it, that it corrects new writes, and that historical rows may retain timezone shifts. The packaged install path is verified.” [VERIFIED: `.planning/REQUIREMENTS.md:19`] | Inspect the core archive payload for the migration, copy that artifact-extracted migration into a disposable host app, run the host's `mix ecto.migrate`, and retain the existing Event UTC regression evidence for the new-write behavior. |
</phase_requirements>

# Phase 274: Linked packages and migration readiness - Research

**Researched:** 2026-12-05  
**Domain:** Release automation, Elixir/Hex package artifacts, Ecto migration delivery  
**Confidence:** MEDIUM

## Summary

The phase has two separate proof tracks: local checks can establish linked package metadata and the files present in each locally built Hex archive; Release Please's candidate plan is a remote-branch read and cannot be established for the local candidate without putting that candidate on GitHub. The readiness script currently reads the target branch through GitHub and defaults to the historical `integration/v1.62-candidate-recut`, so that output must not be reused for this candidate. [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:47-55, 105-123, 186-195`; exact values are quoted under **Source-of-truth values** below.]

Use the current local release-contract checks for the linked versions, build each of the three packages locally from the final committed candidate SHA, and inspect the archive metadata and unpacked files. The smallest migration delivery proof is an ephemeral host fixture that consumes the core package unpacked from its built archive, copies the included migration into the host migration directory, and applies it using the host Repo. Hex documents `mix hex.build` as a local archive build that does not push the package; Ecto documents `mix ecto.migrate` as the host Repo task for pending migrations. [CITED: [Hex `mix hex.build`](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html); [Ecto SQL `mix ecto.migrate`](https://ecto-sql.hexdocs.pm/Mix.Tasks.Ecto.Migrate.html).]

**Primary recommendation:** Keep Release Please and the package versions under existing automation, use the existing static validators, build and inspect all three local archives from one exact SHA in a per-run temporary directory, and explicitly mark the exact-candidate remote dry-run unavailable until a separately authorized remote target exists.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Linked package versions and release metadata | Repository build/release tooling (cross-cutting; outside the runtime tiers) | Package archives | Release Please, the manifest, each package's `mix.exs`, changelogs, and the runbook define one coordinated package release. [VERIFIED: `release-please-config.json:3-34`; `.release-please-manifest.json:1-5`; `274-CONTEXT.md:53-63`] |
| Event migration delivery | API / Backend (`accrue`) | Database / Storage (host Repo) | The core package owns the migration file; each adopter host owns copying and applying it with its configured Repo. [VERIFIED: `274-CONTEXT.md:65-70, 76-89`; migration behavior quoted below.] |
| Host migration instructions | Package documentation | Database / Storage (host migration directory) | Adopters need the migration source and command in package-facing guidance; no browser, frontend server, or live provider owns this operation. [VERIFIED: `274-CONTEXT.md:27-30, 65-69`] |

## Project Constraints (from AGENTS.md)

- Put disposable archive, host-fixture, and test output in a per-run temporary directory; retain only required evidence, then remove and verify the task's scratch paths. [VERIFIED: `AGENTS.md:17-19`; “Put disposable browser and test output in a per-run temporary directory”]
- Before verification, inspect current acceptance claims and existing test, integration, smoke, seam, and CI evidence; reuse the smallest reliable checks, and add recurring CI only when it provides repeated value. [VERIFIED: `AGENTS.md:25-30`; “Run or reuse the smallest reliable checks first”]
- Read and apply the shift-left note before release verification. It permits useful one-off checks and says persistent tests or recurring CI are not prerequisites for one-time verification. [VERIFIED: `.planning/notes/2026-11-04-shift-left-verification-and-ci-efficiency.md:8-16`; “permanent test infrastructure and CI are not prerequisites for a one-time verification”]
- No Docker is required by this phase's proposed local Postgres fixture. If a later plan uses Docker, it must read the Docker lifecycle note, scope cleanup to task-owned resources, and record before/after inventory; never use a global prune. [VERIFIED: `AGENTS.md:13`; `.planning/notes/2026-11-19-docker-resource-cleanup.md:6-13`]
- Preserve the no-push, no-PR, no-workflow-dispatch, no-merge, and no-publication boundary from the phase context. [VERIFIED: `274-CONTEXT.md:7-10, 102-106`]

## Standard Stack

### Core

| Library / Tool | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Elixir / Mix | Local: Elixir 1.19.5; Mix 1.19.5 | Run package tasks and a disposable host migration fixture. | All three package projects are Mix applications and CI uses the same Elixir line. [VERIFIED: local probe `elixir --version`, `mix --version`; `.github/workflows/ci.yml:1284-1291`] |
| Erlang/OTP | Local OTP 28.5; package-build CI pins OTP 28.1 | BEAM runtime for Mix and Hex. | CI explicitly pins 28.1 for the archive lane because Hex 2.4.2 cannot build under OTP 28.0. [VERIFIED: local probe `elixir --version`; `.github/workflows/ci.yml:1281-1291`] |
| Hex Mix tasks | Local/CI Hex 2.4.2; current docs page is Hex 2.5.1 | Build local package archives and unpack their packaged file set. | `mix hex.build` creates a local `.tar` and does not push it; `--unpack` exposes included files for inspection. [VERIFIED: local `mix hex.info`; `.github/workflows/ci.yml:1290-1291`; CITED: [Hex build task](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html)] |
| Release Please CLI | Existing script pins `17.6.0` | Derive linked release plan and target version when run against the correct remote candidate branch. | This is the repository's existing version authority; its exact-candidate run is unavailable while the candidate remains local. [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:115-123`; CITED: [Release Please CLI](https://github.com/googleapis/release-please/blob/main/docs/cli.md)] |
| Ecto SQL | Package constraint `~> 3.13`; current docs page is 3.14.0 | Apply migration using the host Repo. | Ecto owns the host migration lifecycle and default migration path. [VERIFIED: `accrue/mix.exs:60-61`; CITED: [Ecto SQL `mix ecto.migrate`](https://ecto-sql.hexdocs.pm/Mix.Tasks.Ecto.Migrate.html)] |

### Supporting

| Tool | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `jq` | 1.7.1 locally | Read the manifest and support existing release checks. | Existing scripts require it. [VERIFIED: local probe `jq --version`; `scripts/ci/verify_release_pr_readiness.sh:32-35`] |
| `gh` | 2.101.0 locally | GitHub API reads for remote readiness proof. | Only when the exact candidate branch exists remotely and that external read is separately in scope. [VERIFIED: local probe `gh --version`; `scripts/ci/verify_release_pr_readiness.sh:34, 105-107, 186`] |
| Node.js / npm / npx | Node 22.14.0; npm/npx 10.9.2 locally | Run repo Node validators and the readiness script's pinned CLI if remotely eligible. | Local static checks can use Node; do not invoke `npx` for this candidate's remote run under the current boundary. [VERIFIED: local probes; `scripts/ci/verify_release_pr_readiness.sh:33, 116`] |
| `tar` | bsdtar 3.5.3 locally | Stage an exact committed source snapshot into the temporary build tree. | Needed only for the source snapshot/build fixture. [VERIFIED: local probe `tar --version`] |
| PostgreSQL | Local server accepts at `localhost:5432` | Apply migration in a disposable test database. | Use only if the host fixture is run; assign a unique test database name and drop only that database afterward. [VERIFIED: local `pg_isready -h localhost -p 5432`] |

**New dependencies:** None recommended. Reuse installed Mix/Hex, the current release scripts, and existing Ecto test support. No Package Legitimacy Audit is required because this phase adds no external package.

**Installation:** No package install or publish command is required. Local builds use `mix hex.build`.

**Version verification:** Versions above were checked from local tool output and the repository CI source. Official docs were checked for Hex build/unpack behavior and Ecto migration semantics. Do not update Hex or Release Please as part of this phase absent a separate dependency change.

### Source-of-truth values

These are the exact in-repo values relevant to the plan, quoted from source-of-truth files opened this session:

- Release package names: [VERIFIED: `release-please-config.json:8-11`] `"type": "linked-versions"`, `"groupName": "accrue-monorepo"`, `"components": ["accrue", "accrue_admin", "accrue_portal"]`.
- Current package versions: [VERIFIED: `.release-please-manifest.json:1-5`; `accrue/mix.exs:4`; `accrue_admin/mix.exs:4`; `accrue_portal/mix.exs:4`] `"accrue": "1.7.0"`, `"accrue_admin": "1.7.0"`, `"accrue_portal": "1.7.0"`; each package defines `@version "1.7.0"`.
- Search ceiling: [VERIFIED: `release-please-config.json:5`] `"commit-search-depth": 2000`.
- Current readiness script target and expectations: [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:55, 81, 85`] `TARGET_BRANCH=${RELEASE_PR_READINESS_TARGET_BRANCH:-integration/v1.62-candidate-recut}`, `EXPECTED_UPDATES=7`, and `EXPECTED_MODULE_ATTRIBUTE_LINES=3`.
- Candidate start snapshot and migration path: [VERIFIED: `274-CONTEXT.md:23, 66`] `fba997d62ebda741350fe0c5cd8f7829bb1bbe4d` and `accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs`.
- Core archive allowlist: [VERIFIED: `accrue/mix.exs:151-156`] `files: ~w(lib priv guides mix.exs README* LICENSE* CHANGELOG*)`.
- Admin archive allowlist: [VERIFIED: `accrue_admin/mix.exs:70-75`] `files: ~w(lib config guides priv/static mix.exs README* LICENSE* CHANGELOG*)`.
- Portal archive allowlist: [VERIFIED: `accrue_portal/mix.exs:61-66`] `files: ~w(lib priv/static mix.exs README* LICENSE* CHANGELOG*)`.
- Sibling Hex-release dependency forms: [VERIFIED: `accrue_admin/mix.exs:130-135`; `accrue_portal/mix.exs:77-82`] `ACCRUE_ADMIN_HEX_RELEASE` selects `{:accrue, "~> #{@version}"}`; `ACCRUE_PORTAL_HEX_RELEASE` selects `{:accrue, "~> #{@version}"}`; otherwise each uses `{:accrue, path: "../accrue"}`.
- Migration behavior: [VERIFIED: `accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs:1-10`] `Accrue.Migration.qualified_table(:accrue_events)`, `ALTER COLUMN inserted_at SET DEFAULT (now() AT TIME ZONE 'UTC')`, and rollback `ALTER COLUMN inserted_at SET DEFAULT now()`.
- Existing release proof command: [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:116-123`] `npx --yes release-please@17.6.0 release-pr --dry-run` with `--repo-url`, `--target-branch`, `--config-file`, `--manifest-file`, and `--token`.

## Architecture Patterns

### System Architecture Diagram

```text
Final committed candidate SHA
  ├─ release config + manifest + package mix.exs/changelogs + release docs
  │    ├─ local release-contract validators ──> aligned / actionable failure
  │    └─ Release Please dry-run against GitHub target branch
  │          ├─ exact candidate branch present ──> target version + truncation evidence
  │          └─ exact candidate branch absent ──> unavailable; do not use historical default
  └─ Git archive of the same SHA
       ├─ Mix/Hex build for accrue, accrue_admin, accrue_portal
       │    └─ local .tar archives + unpacked package files + metadata
       └─ core archive's priv/repo/migrations file
            └─ copied to disposable host migration directory
                 └─ host Repo + mix ecto.migrate
                      └─ database column default changes for new writes
```

The only remote branch interaction in this flow is the Release Please readiness read. The local archive and host fixture stay on the build machine and do not publish anything. [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:47-58, 87-123`; CITED: [Release Please `--dry-run` behavior](https://github.com/googleapis/release-please/blob/main/docs/cli.md).]

### Recommended Project Structure

No permanent source structure change is needed for the artifact check. Stage the chosen full candidate SHA under one run-specific temporary directory, keeping source copies, build logs, `.tar` files, unpacked package directories, the disposable host fixture, and any database dump there. Retain compact evidence in the phase verification artifact (candidate SHA, archive checksums, included-file checks, migration result, and cleanup result); delete the temporary tree after recording it. [VERIFIED: `274-CONTEXT.md:22-25, 33-36`; `AGENTS.md:17-19`]

### Pattern 1: Build and inspect archives from one SHA

**What:** Stage committed package sources, then call `mix hex.build --unpack` for each package with the generated archive and unpacked directory both under the run temp root. Set the existing Admin and Portal Hex-release environment switches while building those archives so the archived sibling dependency metadata uses the interpolated Hex constraint, not the local path dependency. [VERIFIED: `accrue_admin/mix.exs:130-135`; `accrue_portal/mix.exs:77-82`; CITED: [Hex build task](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html).]

**When to use:** Every candidate-bound package payload check in this phase.

**Example:**

```bash
RUN_TMP="$(mktemp -d "${TMPDIR:-/tmp}/accrue-phase274.XXXXXX")"
mkdir -p "$RUN_TMP/src" "$RUN_TMP/unpacked" "$RUN_TMP/logs"
git archive "$CANDIDATE_SHA" accrue accrue_admin accrue_portal | tar -x -C "$RUN_TMP/src"

(cd "$RUN_TMP/src/accrue" && mix hex.build --unpack --output "$RUN_TMP/unpacked/accrue") \
  >"$RUN_TMP/logs/accrue-build.log" 2>&1
(cd "$RUN_TMP/src/accrue_admin" && ACCRUE_ADMIN_HEX_RELEASE=1 mix hex.build --unpack --output "$RUN_TMP/unpacked/accrue_admin") \
  >"$RUN_TMP/logs/accrue_admin-build.log" 2>&1
(cd "$RUN_TMP/src/accrue_portal" && ACCRUE_PORTAL_HEX_RELEASE=1 mix hex.build --unpack --output "$RUN_TMP/unpacked/accrue_portal") \
  >"$RUN_TMP/logs/accrue_portal-build.log" 2>&1
```

The value `CANDIDATE_SHA` must be the full SHA of the final committed Phase 274 candidate, not `HEAD` while source changes remain uncommitted. Inspect each build log for the package name, version, dependencies, and included files; inspect unpacked files from the actual archive. For the migration, compare the unpacked path `priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs` to the source and retain the archive checksum. [VERIFIED: `274-CONTEXT.md:22-25, 66`; `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.md:66-70`; CITED: [Hex `mix hex.build`](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html).]

### Pattern 2: Verify the host migration path from the artifact

**What:** Use the unpacked core archive as a local Mix path dependency in a small disposable host fixture. Copy the migration file from the unpacked package into the fixture's migration directory, configure a host Repo and its `:ecto_repos`, create only the baseline table/schema needed by this migration, and run `MIX_ENV=test mix ecto.migrate` against a unique disposable PostgreSQL database. Assert that the migration is recorded and the column default has the UTC conversion. This proves the host can consume the file that was actually packed. [CITED: [Mix path dependencies](https://mix.hexdocs.pm/Mix.Tasks.Deps.html); [Ecto SQL `mix ecto.migrate`](https://ecto-sql.hexdocs.pm/Mix.Tasks.Ecto.Migrate.html).]

**Evidence boundary:** The path dependency proves compilation/use of package contents unpacked from the archive; it does not prove Hex registry resolution or publication. Do not reuse `scripts/ci/accrue_host_hex_smoke.sh` for the unreleased candidate: it checks Git tags and package availability from public Hex, while the local candidate has not been published. [VERIFIED: `scripts/ci/accrue_host_hex_smoke.sh:3-10, 32-41, 65-95, 143-162`; CITED: [Mix dependency forms](https://hex.pm/docs/usage).]

**Why this is sufficient for the migration behavior:** The Event regression test already sets a non-UTC session, checks the timestamp against `transaction_timestamp() AT TIME ZONE 'UTC'`, and verifies UTC-window selection. The quick-task summary also records preservation of a historical row and rollback behavior. Reuse that evidence unless migration SQL changes; the new fixture adds the missing artifact-to-host delivery seam. [VERIFIED: `accrue/test/accrue/events/record_test.exs:34-47`; `.planning/quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md:8-14`]

### Pattern 3: Reuse release-contract checks, but do not overstate remote proof

Run the existing manifest alignment, release contract, release notes, and curated changelog checks on the candidate worktree. They validate local configuration and prose. The separate readiness script has a GitHub token requirement, reads a pushed target branch, and obtains both the remote branch tip and manifest via `gh api`; therefore it cannot prove a local-only candidate. [VERIFIED: `scripts/ci/verify_release_manifest_alignment.sh:14-46, 58-91`; `scripts/ci/verify_release_contract.sh:45-96`; `scripts/ci/verify_release_notes_contract.sh:34-51, 195-236`; `scripts/ci/verify_release_changelog_curated.sh:99-155`; `scripts/ci/verify_release_pr_readiness.sh:34-58, 105-123, 186-195`]

### Anti-Patterns to Avoid

- **Using the readiness script's default target:** It names the historical `integration/v1.62-candidate-recut`; its output is not proof for Phase 274. Do not run it against that default and label the result candidate readiness. [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:47-55`; exact default quoted above.]
- **Guessing the next version:** Do not edit `@version`, the manifest, or a numbered changelog heading to a guessed version. The phase decision says the dry-run is authoritative; if exact-candidate remote proof is unavailable, preserve the current source values and record that limit. [VERIFIED: `274-CONTEXT.md:16-25, 93-98`; exact current versions quoted above.]
- **Using only source presence as migration proof:** The Hex `:files` allowlist is part of the actual package boundary. Check the built core archive and its unpacked files, not just the source tree. [VERIFIED: `accrue/mix.exs:151-156`; `274-CONTEXT.md:76-79, 93-98`; CITED: [Hex package configuration](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html).]
- **Building companion packages in development mode:** Without the existing environment switches, `accrue_admin` and `accrue_portal` select a sibling `path:` dependency. That does not produce the release dependency contract. [VERIFIED: `accrue_admin/mix.exs:130-135`; `accrue_portal/mix.exs:77-82`]
- **Using `mix hex.publish` as an install test:** The phase authorizes local package builds only. Use the local archive/unpacked fixture and do not invoke package publication, even as a convenience step. [VERIFIED: `274-CONTEXT.md:7-10, 22-25, 102-106`]
- **Claiming historical-row repair:** The migration changes the database default for future writes; it cannot infer the original time zone for prior rows. Do not add a backfill or say existing values are corrected. [VERIFIED: migration lines quoted above; `274-CONTEXT.md:27-30`; `.planning/quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md:8-14`]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Hex package archive format/unpacking | A custom serializer or archive parser | `mix hex.build --unpack` and Hex's supported unpack behavior | The official Hex task builds a local `.tar`, supports an explicit output path, and unpacks the package's included file set for review. [CITED: [Hex build task](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html); [Hex tarball API](https://hex-core.hexdocs.pm/hex_tarball.html)] |
| Linked package version parsing/alignment | A second implementation of manifest and `@version` parsing | `scripts/ci/verify_release_manifest_alignment.sh` and `verify_release_contract.sh` | Existing checks already enforce the three component names, version equality, and interpolated same-minor sibling dependencies. [VERIFIED: `scripts/ci/verify_release_manifest_alignment.sh:19-46, 48-91`; `scripts/ci/verify_release_contract.sh:53-96`] |
| Release Please plan interpretation | A local mock that claims to derive the actual candidate's release plan | The existing readiness script only when an exact remote target is authorized and present; otherwise record unavailable | Release Please manifest mode requires its manifest at the target branch tip, and the repo's script reads branch data through GitHub. [CITED: [Release Please manifest docs](https://github.com/googleapis/release-please/blob/main/docs/manifest-releaser.md); VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:47-58, 105-123, 182-193`] |
| Host migration application | Raw SQL outside the host's migration lifecycle | Copy the packaged migration and use host `mix ecto.migrate` | This verifies the adopter-owned Repo and migration directory path. [CITED: [Ecto SQL `mix ecto.migrate`](https://ecto-sql.hexdocs.pm/Mix.Tasks.Ecto.Migrate.html)] |

**Key insight:** A source diff can show that the migration exists, but only a built package proves the current allowlist carries it; only a host fixture that applies the artifact-extracted migration proves the host path. The actual Release Please target remains a separate remote branch fact and cannot be inferred from the package build. [VERIFIED: `274-CONTEXT.md:76-89, 93-98`; CITED: Hex and Release Please docs above.]

## Runtime State Inventory

| Category | Items Found | Action Required |
|----------|-------------|-----------------|
| Stored data | Host databases may contain historical `accrue_events.inserted_at` values written under non-UTC sessions; the migration updates the default, not prior rows. The verified quick-task record reports existing ledger rows were preserved through migration and rollback. [VERIFIED: `274-CONTEXT.md:27-30`; `.planning/quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md:8-14`] | No historical-row rewrite. Explain that older values may remain shifted; the migration's database effect is verified with a disposable host DB. |
| Live service config | Release Please reads configuration, manifest, history, and target tip from the pushed GitHub branch. The current readiness script default is historical; local edits are not represented in that remote branch. [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:47-58, 101-112, 182-193`] | No remote write or workflow dispatch. Mark exact-candidate Release Please proof unavailable for this phase; do not substitute historical output. |
| OS-registered state | None identified: this phase adds no launchd, systemd, scheduler, or other OS registration. [VERIFIED: `274-CONTEXT.md:7-10, 27-31`] | None. |
| Secrets / environment variables | Existing readiness script requires `GH_TOKEN` or `GITHUB_TOKEN` for a GitHub read. Existing package build modes use `ACCRUE_ADMIN_HEX_RELEASE` and `ACCRUE_PORTAL_HEX_RELEASE`. [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:14-18, 57-58`; `accrue_admin/mix.exs:130-135`; `accrue_portal/mix.exs:77-82`] | No secrets or host env names change. Do not include token contents in logs or evidence. Use the two existing build flags only in the disposable archive build. |
| Build artifacts / installed packages | Phase-owned archives and unpacked package trees will be generated locally; no package is currently published by this phase. [VERIFIED: `274-CONTEXT.md:22-25, 102-106`; CITED: [Hex build task](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html)] | Store archive, logs, host fixture, and any test DB identity under a per-run temp name; retain artifact checksums and compact inspection results; remove task-owned artifacts and DB after recording proof. |

## Common Pitfalls

### Pitfall 1: Treating a remote dry-run as local-candidate proof

**What goes wrong:** A green dry-run may describe a different remote branch and release history.  
**Why it happens:** The script ignores the worktree, reads config and history from GitHub, and defaults to an older candidate branch.  
**How to avoid:** Do not run against the stale default or claim a pass. Record the exact-candidate remote proof as unavailable under the current authorization.  
**Warning signs:** Output reports `integration/v1.62-candidate-recut`, or the target SHA differs from the Phase 274 final SHA. [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:47-58, 87-112`; Phase boundary: `274-CONTEXT.md:7-10, 22-25`]

### Pitfall 2: Quietly accepting truncated release history

**What goes wrong:** Release Please can emit an incomplete changelog/version plan while exiting successfully.  
**Why it happens:** Its truncation is a warning, so the repo script must detect the warning explicitly.  
**How to avoid:** Preserve the existing fail-closed search-window check and `commit-search-depth: 2000`; only change the ceiling if a candidate-specific run proves it is too small.  
**Warning signs:** The captured output contains `Expected N commits, only found M commits`. [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:65-72, 135-142`; `release-please-config.json:5`; `274-CONTEXT.md:16-20`]

### Pitfall 3: Build metadata uses local sibling paths

**What goes wrong:** The companion archives may declare a path dependency instead of the intended Hex version constraint.  
**Why it happens:** Each package's Mix file selects local development dependencies unless its existing Hex-release environment flag is set.  
**How to avoid:** Set the package-specific flag when building Admin and Portal archives, then inspect their metadata/log output for the interpolated same-minor dependency.  
**Warning signs:** Archive metadata points at `../accrue`, or sibling dependencies fail to align with the current package version. [VERIFIED: `accrue_admin/mix.exs:130-135`; `accrue_portal/mix.exs:77-82`; `scripts/ci/verify_release_manifest_alignment.sh:48-91`]

### Pitfall 4: Source tree has a migration that the archive omits

**What goes wrong:** Host docs tell adopters to copy a file that was not shipped.  
**Why it happens:** Hex packages include only the configured allowlist; a file in the checkout is not proof of archive membership.  
**How to avoid:** Inspect the actual core archive's unpacked migration path and compare its bytes to the committed source.  
**Warning signs:** The migration is absent from the archive's unpacked `priv` tree even though the source file exists. [VERIFIED: `accrue/mix.exs:151-156`; `274-CONTEXT.md:76-79, 93-98`; CITED: [Hex build task](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html)]

### Pitfall 5: Host fixture gives false confidence

**What goes wrong:** A source path dependency or fixture table checks the migration source but not the archive contents or host migration process.  
**Why it happens:** The existing sample host defaults to sibling path dependencies; its Hex smoke script checks published tags and package registry availability.  
**How to avoid:** Make the fixture's dependency path point at the package extracted from the built archive; copy the archived migration into the host's migration directory; run the host Repo migration task. Keep a note that a local path dependency is not proof of Hex registry resolution.  
**Warning signs:** Fixture points to repository root `accrue/` rather than the run's unpacked package tree. [VERIFIED: `examples/accrue_host/mix.exs:78-99`; `scripts/ci/accrue_host_hex_smoke.sh:3-10, 32-41, 65-95, 143-162`]

### Pitfall 6: Claiming the migration repairs old timestamps

**What goes wrong:** Release notes promise a correction to stored historical rows that the migration does not perform.  
**Why it happens:** A new UTC default can be confused with a data rewrite.  
**How to avoid:** State that the migration changes the column default for new writes; prior non-UTC values may remain shifted because their original session timezone is unavailable.  
**Warning signs:** Any documentation says the migration backfills or normalizes existing rows. [VERIFIED: `274-CONTEXT.md:27-30`; `.planning/quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md:8-14`]

## Code Examples

Verified patterns from official sources:

### Local package archive build

```bash
mix hex.build --output "$RUN_TMP/accrue.tar"
```

`mix hex.build` creates a local package tarball and does not push it; with `--unpack`, `--output` names the unpack directory instead of the tar path. Use either form under the per-run temp directory. [CITED: [Hex `mix hex.build`](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html)]

### Host migration command

```bash
cp "$ARCHIVE_ROOT/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs" \
  "$HOST_ROOT/priv/repo/migrations/"
cd "$HOST_ROOT"
MIX_ENV=test mix ecto.migrate
```

The path and command are locked by the phase context; Ecto SQL runs pending migrations for the configured Repo and defaults to `priv/repo/migrations`. [VERIFIED: `274-CONTEXT.md:27-30, 65-69`; CITED: [Ecto SQL `mix ecto.migrate`](https://ecto-sql.hexdocs.pm/Mix.Tasks.Ecto.Migrate.html)]

### Expected behavior from the committed migration

```elixir
execute(
  "ALTER TABLE #{events_table} ALTER COLUMN inserted_at SET DEFAULT (now() AT TIME ZONE 'UTC')",
  "ALTER TABLE #{events_table} ALTER COLUMN inserted_at SET DEFAULT now()"
)
```

This is the committed `up`/`down` SQL; the migration resolves the configured billing schema through `Accrue.Migration.qualified_table(:accrue_events)`. [VERIFIED: `accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs:4-10`; exact values quoted above.]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Infer shipped files from source tree and `:files` allowlist alone. | Build the local Hex archive and inspect its unpacked contents before stating migration delivery. | Current Hex v2.5.1 docs expose `--unpack`; exact repository usage is phase-specific. [CITED: [Hex build task](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html)] | The phase's evidence is tied to package payload, not just source presence. |
| Reuse a prior remote readiness run or branch default as candidate proof. | Bind evidence to the exact final SHA; remote Release Please proof only counts when its target branch actually contains that SHA. | Phase 273/274 source boundary. [VERIFIED: `273-SOURCE-INVENTORY.md:66-70`; `274-CONTEXT.md:22-25`] | Old PR #58 and the historical default remain non-candidate evidence. |

**Deprecated/outdated:** No project behavior is deprecated by this phase. The stale readiness-script default is unsuitable as Phase 274 evidence; do not change it or claim it was refreshed unless a candidate-specific remote run is authorized and executed. [VERIFIED: `274-CONTEXT.md:22-25, 93-106`]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|

No `[ASSUMED]` claims are used. The disposable host fixture is a proposed verification that must pass before the planner can call artifact installation verified; it is not reported as already executed.

## Open Questions (RESOLVED)

1. **What stable target version will Release Please choose for the final candidate?**
   - What we know: The source manifest and all three package versions currently remain `1.7.0`; Release Please computes the target from the manifest, tags, and commit history on its target branch. [VERIFIED: values quoted above; CITED: [Release Please manifest docs](https://github.com/googleapis/release-please/blob/main/docs/manifest-releaser.md)]
   - What's unclear: The exact Phase 274 final SHA is not on a candidate-specific remote branch, and the current phase forbids creating or updating one. The local script cannot read the unpushed candidate. [VERIFIED: `274-CONTEXT.md:22-25, 102-106`; `scripts/ci/verify_release_pr_readiness.sh:47-58, 115-123`]
   - Resolution (RESOLVED): Under the locked no-push boundary, the target version is intentionally unknown for Phase 274. Do not guess or hardcode it; complete local metadata and archive checks, record the remote target/version/truncation proof as unavailable, and revisit only after separate authorization for a remote candidate branch.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / Mix | Local package build and host fixture | ✓ | Elixir 1.19.5 / Mix 1.19.5 | Use CI's pinned Elixir 1.19.5 / OTP 28.1 if local Hex build fails. |
| Erlang/OTP | Mix/Hex runtime | ✓ | Local OTP 28.5; CI build lane pins 28.1 | Use the CI pin; do not change project versions. |
| Hex | `mix hex.build` | ✓ | 2.4.2 | Existing local package dependencies are present; don't upgrade Hex as part of the phase. `mix hex.info` printed the version but then logged a Registry Server `{:error, :eaccess}` error, so avoid assuming registry operations work in this shell. |
| `jq`, `gh`, `npx` | Existing release readiness script | ✓ | jq 1.7.1; gh 2.101.0; npx 10.9.2 | These tools are available, but exact-candidate remote proof still has no authorized branch. |
| Node.js / `tar` | Repo validators and exact-SHA staging | ✓ | Node 22.14.0; bsdtar 3.5.3 | — |
| PostgreSQL | Disposable host install fixture | ✓ | `localhost:5432` accepts connections | Skip DB-backed fixture only if a unique task-owned test DB cannot be created; then migration application remains unverified. |
| GitHub target branch at final SHA | Release Please exact-candidate dry-run | ✗ within current authorization | — | No local substitute for exact branch history; report unavailable instead of using the stale default. |

**Missing dependencies with no fallback:** None of the local build/fixture tools are missing. Exact-candidate Release Please proof is unavailable because the target branch is not authorized to be created or pushed; this is an authority boundary, not an installation failure.

**Missing dependencies with fallback:** The remote release-plan observation has no fallback that preserves exact candidate evidence. Leave the target version unknown until the separate remote branch action is authorized.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit (existing Mix test setup) |
| Config file | `accrue/config/test.exs`; `accrue/test/test_helper.exs` |
| Quick run command | `cd accrue && mix test test/accrue/events/record_test.exs` |
| Full suite command | `cd accrue && mix test` (only needed if migration/runtime code changes; not a package-metadata default) |

The existing Event record test changes the PostgreSQL session timezone, compares the inserted timestamp to a UTC transaction timestamp, and checks UTC-window selection. [VERIFIED: `accrue/test/accrue/events/record_test.exs:34-47`]

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| PKG-01 | Local release config, manifest, package versions/dependencies, release docs and package changelog contracts align. | Static contract checks | `bash scripts/ci/verify_release_manifest_alignment.sh`; `bash scripts/ci/verify_release_contract.sh`; `bash scripts/ci/verify_release_notes_contract.sh`; `bash scripts/ci/verify_release_changelog_curated.sh` | ✅ Scripts exist. |
| PKG-01 | Three package archives are produced with release metadata, expected dependencies, allowlists, and core migration. | One-off build / artifact inspection | `git archive "$CANDIDATE_SHA" accrue accrue_admin accrue_portal`; then `mix hex.build --unpack --output "$RUN_TMP/unpacked/<package>"` in each staged package | ❌ No dedicated archive-inspection test; use a disposable phase fixture and retain checksums/file assertions. |
| PKG-01 | Readiness dry-run finds all three components and no truncation on the exact candidate. | Remote-only release-plan evidence | `bash scripts/ci/verify_release_pr_readiness.sh` only after the target branch contains the exact final SHA and the read is authorized | ✅ Script exists; ❌ exact candidate branch is unavailable in this phase. Do not count stale target output. |
| MIG-01 | Host can apply migration bytes included in the core archive; docs describe new-write effect and old-row limit. | One-off integration fixture + doc contract inspection | In temp host: use unpacked archive as local Mix path dependency, copy archived migration to host `priv/repo/migrations`, then run `MIX_ENV=test mix ecto.migrate` | ❌ No artifact-backed host fixture exists yet; create it only under the run temp root. Existing UTC regression test exists. |

### Sampling Rate

- **Per task commit:** Run the relevant static contract script for changed metadata/docs. If scripts change, run the script's self-test before its live local check.
- **Per wave merge:** Build and inspect all three archives once from the final candidate SHA; apply the artifact-extracted migration once in the disposable host fixture.
- **Phase gate:** Reconcile local evidence to the final full SHA. Do not claim PKG-01's exact-candidate dry-run portion passed without the authorized remote branch observation.

### Wave 0 Gaps

- No persistent infrastructure gap. The only missing reusable check is an artifact-backed host fixture; this phase's discretion allows a throwaway fixture in the per-run temp root instead of adding a permanent test or CI lane for a one-time release boundary.

## Security Domain

OWASP ASVS 5.0.0 is the current stable taxonomy. Its categories differ from older ASVS 4 numbering; this phase's relevant current categories are V5 File Handling and V13 Configuration. [CITED: [ASVS 5.0.0 overview](https://asvs.owasp.org/); [ASVS V5 File Handling](https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/en/0x14-V5-File-Handling.md); [ASVS V13 Configuration](https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/en/0x22-V13-Configuration.md)]

### Applicable ASVS Categories

| ASVS 5.0.0 Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V1 Encoding and Sanitization | Limited | Keep command arguments quoted and validators fail-closed when parsing Release Please output. [CITED: [V1](https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/en/0x10-V1-Encoding-and-Sanitization.md)] |
| V5 File Handling | Yes | Build/extract trusted local package archives under a task-owned temp root; inspect included file paths and avoid custom archive extraction logic. ASVS explicitly addresses archive/path handling. [CITED: [V5](https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/en/0x14-V5-File-Handling.md)] |
| V6 Authentication | No | This phase adds no application authentication behavior. GitHub token use for an optional read belongs to secret/config handling and is not a change to Accrue auth. [CITED: [ASVS 5.0.0 category list](https://github.com/OWASP/ASVS/tree/v5.0.0/5.0/en)] |
| V7 Session Management | No | No runtime application sessions are changed. [CITED: [ASVS 5.0.0 category list](https://github.com/OWASP/ASVS/tree/v5.0.0/5.0/en)] |
| V8 Authorization | No | No application access-control surface is changed. [CITED: [ASVS 5.0.0 category list](https://github.com/OWASP/ASVS/tree/v5.0.0/5.0/en)] |
| V13 Configuration | Yes | Protect configuration and secrets: do not persist GitHub tokens in temp evidence, and keep package build-mode flags separate from credentials. [CITED: [V13](https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/en/0x22-V13-Configuration.md)] |

### Known Threat Patterns for release/build tooling

| Pattern | STRIDE | Standard Mitigation |
|---------|---------|---------------------|
| Dry-run reads the wrong candidate branch and gives false confidence | Spoofing / Tampering | Bind every local artifact and gate report to the full candidate SHA; report remote release plan unavailable unless the target branch tip is that SHA. |
| Archive extraction writes outside the task directory | Tampering / Information Disclosure | Use Hex's supported unpack behavior into a per-run temp directory; inspect the expected file set; delete the task-owned directory. [CITED: [Hex build/unpack](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html); [ASVS V5](https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/en/0x14-V5-File-Handling.md)] |
| GitHub token appears in logs or verification records | Information Disclosure | Do not run the remote script without a valid exact-candidate reason; never capture or print token contents; keep evidence to redacted command/result metadata. [VERIFIED: `scripts/ci/verify_release_pr_readiness.sh:14-18, 57-58`]
| Historical Event timestamps are presented as corrected | Tampering | State the limit accurately; migration changes the default for new rows and does not reconstruct prior session time zones. [VERIFIED: `274-CONTEXT.md:27-30`; quick-task summary lines `8-14`]

## Sources

### Primary (HIGH confidence)

- `.planning/phases/274-linked-packages-and-migration-readiness/274-CONTEXT.md` — locked scope, package/build boundary, migration text, and evidence limit.
- `.planning/REQUIREMENTS.md` — PKG-01 and MIG-01 acceptance statements.
- `scripts/ci/verify_release_pr_readiness.sh` — remote branch, token, pinned Release Please CLI, truncation warning, and candidate-proof assertions.
- `release-please-config.json`, `.release-please-manifest.json`, and all three `mix.exs` files — linked components, current versions, allowlists, and sibling release mode.
- `accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs` and `accrue/test/accrue/events/record_test.exs` — migration SQL and existing non-UTC regression.
- `.planning/quick/261203-ggm-fix-event-timestamp-timezone-dependence/SUMMARY.md` — prior migration, historical-row, and rollback evidence.
- `.planning/notes/2026-11-04-shift-left-verification-and-ci-efficiency.md` — evidence reuse and one-off verification guidance.

### Secondary (MEDIUM confidence)

- [Hex `mix hex.build`](https://hex.hexdocs.pm/Mix.Tasks.Hex.Build.html) — local archive build, `--output`, and `--unpack` semantics; current docs identify Hex 2.5.1.
- [Hex Core tarball API](https://hex-core.hexdocs.pm/hex_tarball.html) — supported archive unpack API and metadata return shape.
- [Mix dependency usage](https://hex.pm/docs/usage) and [Mix `deps`](https://mix.hexdocs.pm/main/Mix.Tasks.Deps.html) — Hex and path dependency forms.
- [Ecto SQL `mix ecto.migrate`](https://ecto-sql.hexdocs.pm/Mix.Tasks.Ecto.Migrate.html) — configured Repo and migration-directory semantics.
- [Release Please CLI](https://github.com/googleapis/release-please/blob/main/docs/cli.md) and [manifest releaser](https://github.com/googleapis/release-please/blob/main/docs/manifest-releaser.md) — dry-run no-effect behavior, target/config flags, and manifest target-branch requirement.
- [OWASP ASVS 5.0.0 overview](https://asvs.owasp.org/) and its [V5](https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/en/0x14-V5-File-Handling.md) / [V13](https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/en/0x22-V13-Configuration.md) chapters — current file-handling and configuration controls.

## Metadata

**Confidence breakdown:**
- Standard stack: MEDIUM — package/tool constraints are read from the repository and local versions are probed; current Hex docs differ slightly from the repository's pinned Hex.
- Architecture: HIGH — source ownership and remote/local boundary are explicit in Phase 274 context and scripts.
- Pitfalls: HIGH — stale branch, search-window assertion, package allowlists, and sibling release mode were read directly from current source.
- Artifact-backed host fixture: MEDIUM — official Mix/Ecto mechanics support the procedure, but the proposed throwaway fixture has not yet been executed.

**Research date:** 2026-12-05  
**Valid until:** 2027-01-04 (stable package/migration mechanics; re-check the Release Please CLI docs if its pinned version changes)
