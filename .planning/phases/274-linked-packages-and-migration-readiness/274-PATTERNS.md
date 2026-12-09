# Phase 274: Linked packages and migration readiness - Pattern Map

**Mapped:** 2026-12-05  
**Files analyzed:** 16 likely persistent, verification, or temporary deliverables  
**Analogs found:** 13 / 16 (the linked config files are unique; the archive helper has no direct local-build analog)

Phase 274 is primarily release metadata, adopter documentation, and artifact verification. The package versions currently agree at `1.7.0`; keep those values until a candidate-specific Release Please plan establishes another version. Its existing readiness script reads a pushed GitHub branch and defaults to an older candidate, so it is not a local-candidate analog.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `release-please-config.json` | config | batch | `RELEASING.md` §Release Please + Hex | role-match; unique source config |
| `.release-please-manifest.json` | config | batch | — | no direct analog; unique manifest |
| `accrue/mix.exs` | config | transform | `accrue_admin/mix.exs` | role-match; core package differs |
| `accrue_admin/mix.exs` | config | transform | `accrue_portal/mix.exs` | exact linked package pattern |
| `accrue_portal/mix.exs` | config | transform | `accrue_admin/mix.exs` | exact linked package pattern |
| `accrue/CHANGELOG.md` | config | transform | `accrue_admin/CHANGELOG.md` | exact release section structure |
| `accrue_admin/CHANGELOG.md` | config | transform | `accrue_portal/CHANGELOG.md` | exact compatibility-note structure |
| `accrue_portal/CHANGELOG.md` | config | transform | `accrue_admin/CHANGELOG.md` | exact compatibility-note structure |
| `accrue/guides/release-notes.md` | config | request-response | Its existing `1.7.0` sections | exact content and version-family pattern |
| `accrue/guides/first_hour.md` | config | request-response | Its existing database setup section | role-match; add host migration step here |
| `RELEASING.md` | config | batch | Its Release PR readiness and linked-release sections | exact runbook structure |
| `accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs` | migration | transform | `examples/accrue_host/priv/repo/migrations/20260411000001_create_accrue_events.exs` | role-match; same host-owned Ecto migration path |
| `accrue/test/accrue/events/record_test.exs` | test | request-response | Its non-UTC session regression case | exact behavior assertion |
| `$RUN_TMP/verify-package-artifacts.sh` | utility | batch | `scripts/ci/verify_release_manifest_alignment.sh` | role-match; no local Hex archive verifier exists |
| `$RUN_TMP/verify-host-migration.sh` | test | request-response | `scripts/ci/accrue_host_hex_smoke.sh` plus `examples/accrue_host/config/config.exs` | partial; existing smoke resolves published Hex packages |
| `.planning/phases/274-linked-packages-and-migration-readiness/274-VERIFICATION.md` | utility | transform | `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-VERIFICATION.md` | exact phase evidence report pattern |

The two `$RUN_TMP` shell helpers are intentionally temporary and must live with the run's other disposable build and fixture output; they are not repository source files or CI additions.

## Pattern Assignments

### `release-please-config.json` and `.release-please-manifest.json` (config, batch)

**Analog:** `RELEASING.md` lines 72-78 and the current config/manifest pair.

There is only one Release Please config and manifest in this repository. Preserve the existing combined linked-version configuration and the manifest's three component keys. Do not derive a version locally from old dry-run output.

**Linked scope pattern** (`release-please-config.json`, lines 3-11):

```json
"separate-pull-requests": false,
"include-component-in-tag": true,
"commit-search-depth": 2000,
"plugins": [
  {
    "type": "linked-versions",
    "groupName": "accrue-monorepo",
    "components": ["accrue", "accrue_admin", "accrue_portal"]
  }
]
```

Package entries below this block bind each component to the Elixir release type, package name, and package-local `CHANGELOG.md` (lines 13-34). **Manifest pattern** (`.release-please-manifest.json`, lines 1-5):

```json
{
  "accrue": "1.7.0",
  "accrue_admin": "1.7.0",
  "accrue_portal": "1.7.0"
}
```

The local validators at `scripts/ci/verify_release_contract.sh` lines 47-59 check that manifest keys match the plugin component list. `scripts/ci/verify_release_manifest_alignment.sh` lines 19-46 then checks each manifest value against the package's `@version`.

### Package metadata: `accrue/mix.exs`, `accrue_admin/mix.exs`, `accrue_portal/mix.exs` (config, transform)

**Analogs:** Each linked package's `mix.exs` is the closest analog for the other two. All are tracked sources (verified with `git ls-files`).

**Core package version and payload allowlist** (`accrue/mix.exs`, lines 4-16, 151-156):

```elixir
@version "1.7.0"

def project do
  [
    app: :accrue,
    version: @version,
    elixir: "~> 1.19",
    deps: deps(),
    aliases: aliases(),
    package: package(),
    description: "Billing state, modeled clearly.",
```

```elixir
defp package do
  [
    licenses: ["MIT"],
    links: %{},
    files: ~w(lib priv guides mix.exs README* LICENSE* CHANGELOG*)
  ]
end
```

The `priv` allowlist is what carries the existing Event migration into the core archive. Verify the built artifact's unpacked path; source presence alone does not prove it ships.

**Companion release dependency pattern** (`accrue_admin/mix.exs`, lines 130-136; `accrue_portal/mix.exs`, lines 77-83):

```elixir
defp accrue_dep do
  if System.get_env("ACCRUE_ADMIN_HEX_RELEASE") == "1" do
    {:accrue, "~> #{@version}"}
  else
    {:accrue, path: "../accrue"}
  end
end
```

Portal uses the corresponding `ACCRUE_PORTAL_HEX_RELEASE` flag and the same interpolated constraint. Set those flags for archive builds so generated metadata describes the linked Hex package, not a sibling path. The package allowlists are `accrue_admin/mix.exs` lines 70-75 and `accrue_portal/mix.exs` lines 61-66; preserve their current package-specific files.

**Alignment check:** `scripts/ci/verify_release_manifest_alignment.sh` lines 27-46 parses the three `@version` attributes and checks lockstep equality. Lines 48-89 require the two companion dependencies to appear exactly once as `{:accrue, "~> #{@version}"}`. Keep this fail-closed shell style for any temporary validator: `set -euo pipefail`, a named `fail()` helper (lines 1-12), then explicit assertions with useful errors.

### Changelogs: all three package `CHANGELOG.md` files (config, transform)

**Analogs:** Core is the richest release-note model; Admin and Portal changelogs share the same companion compatibility note.

**Current unreleased migration entry** (`accrue/CHANGELOG.md`, lines 1-6):

```markdown
# Changelog

## Unreleased

* New events are recorded in UTC regardless of the PostgreSQL session time zone. Existing hosts can copy `20261203000000_set_accrue_event_timestamps_to_utc.exs` from Accrue's `priv/repo/migrations` into their migration directory and run `mix ecto.migrate`. The migration updates the column default. Events previously written in a non-UTC session may still have shifted timestamps.
```

**Companion compatibility-note pattern** (`accrue_admin/CHANGELOG.md`, lines 3-12; same shape in `accrue_portal/CHANGELOG.md`, lines 3-12):

```markdown
## Unreleased

## [1.7.0](...accrue_admin-v1.7.0) (...)

### Notes

* Compatibility only: the linked 1.7.0 release asks nothing further of the core `accrue` billing contracts beyond the entries in its own changelog.
```

Keep package-owned history in the correct package changelog; companion releases should describe compatibility only unless those packages have their own behavior change. `scripts/ci/verify_release_changelog_curated.sh` lines 39-47 and 99-124 define the curated section check and fail visibly on missing changelogs.

### `accrue/guides/release-notes.md` (config, request-response)

**Analog:** Existing core and companion version sections in this same document (for example lines 38-70 and 136-154).

The page tells the release story in plain language and points to package changelogs for exact entries (`accrue/guides/release-notes.md`, lines 1-10). The current core `1.7.0` section summarizes the shipped surface and then states the known issue plainly (lines 38-46):

```markdown
## accrue

### 1.7.0

**Admin and Portal refinement, steadier checkout, and safer webhook replay.**

`1.7.0` is mostly about the screens your operators and customers use. ...

Known issue: `accrue_events.inserted_at` follows the database session time zone, so UTC-windowed event queries can be wrong on a database session that is not UTC. Run the session in UTC until the fix, which is planned for the next release.
```

When revising the story, keep the component headings and `### <version>` subheadings. Describe the Event migration as a correction to new writes and keep the historical-row limit. The release-notes validator checks stable lockstep package versions, required story sections, and current core/admin version headings (`scripts/ci/verify_release_notes_contract.sh`, lines 34-51 and 219-236).

### `accrue/guides/first_hour.md` and `RELEASING.md` (config, request-response / batch)

**Analogs:** The guide's existing database setup section and the runbook's Release PR readiness / linked release sections.

`first_hour.md` already presents host setup as ordered shell steps (`accrue/guides/first_hour.md`, lines 143-148):

````markdown
Run your database setup before boot:

```bash
mix ecto.create
mix ecto.migrate
```
````

Add any adopter migration guidance beside this host-owned setup step, using the explicit source (`Accrue`'s `priv/repo/migrations`), destination (host migration directory), and command (`mix ecto.migrate`). Keep the behavior statement limited to the database default for new writes and note that historical timestamps cannot be reconstructed. This is a package-facing guide, so also retain its synchronization rule with `examples/accrue_host/README.md` (`first_hour.md`, lines 28-30).

For release runbook prose, preserve the existing numbered process and explicit ownership. `RELEASING.md` lines 34-45 documents the remote read boundary; lines 74-99 give the ordered release flow. For example:

```markdown
2. Let **Release Please** open the **combined** linked release PR ...
3. Review the PR: `accrue/mix.exs`, `accrue_admin/mix.exs`, and `accrue_portal/mix.exs` `@version` values match the manifest, all three package-local `CHANGELOG.md` files update, and automation outputs look sane.
```

Do not describe the historical default branch's dry-run as evidence for this candidate: the existing `scripts/ci/verify_release_pr_readiness.sh` explicitly fetches the target branch and its manifest through GitHub (`lines 47-58, 105-123, 182-193`).

### Event migration and regression evidence (`migration`, `test`)

**Analogs:** The migration itself is the source contract; the existing Event recording test is the behavior proof. The host example provides the established Ecto migration style.

The migration (`accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs`, lines 1-12) uses the package helper for a schema-qualified table and declares reversible SQL:

```elixir
defmodule Accrue.Repo.Migrations.SetAccrueEventTimestampsToUtc do
  use Ecto.Migration

  def change do
    events_table = Accrue.Migration.qualified_table(:accrue_events)

    execute(
      "ALTER TABLE #{events_table} ALTER COLUMN inserted_at SET DEFAULT (now() AT TIME ZONE 'UTC')",
      "ALTER TABLE #{events_table} ALTER COLUMN inserted_at SET DEFAULT now()"
    )
  end
end
```

`examples/accrue_host/priv/repo/migrations/20260411000001_create_accrue_events.exs` lines 15-25 also starts with `use Ecto.Migration` and uses `Accrue.Migration` helpers. The regression case (`accrue/test/accrue/events/record_test.exs`, lines 34-47) pins the session to Asia/Tokyo and compares the inserted event to UTC transaction time:

```elixir
test "the database default records UTC and matches UTC bounds in a non-UTC session" do
  TestRepo.query!("SET LOCAL TIME ZONE 'Asia/Tokyo'")
  %{rows: [[utc_timestamp]]} =
    TestRepo.query!("SELECT transaction_timestamp() AT TIME ZONE 'UTC'")
  expected = DateTime.from_naive!(utc_timestamp, "Etc/UTC")
  assert {:ok, event} = Events.record(@valid_attrs)
  assert DateTime.compare(event.inserted_at, expected) == :eq
```

This test is existing behavior evidence and need not be rewritten for a package allowlist/documentation task. The new host fixture should instead copy the archived migration and invoke the host Repo's migration task.

### `$RUN_TMP/verify-package-artifacts.sh` and `$RUN_TMP/verify-host-migration.sh` (utility/test)

**Analog:** `scripts/ci/verify_release_manifest_alignment.sh` for local, fail-closed checks; `scripts/ci/accrue_host_hex_smoke.sh` for a host install/migration sequence. These are partial analogs only. The smoke script resolves already-published Hex packages and must not be presented as proof for an unpublished candidate.

Use the existing validator's root resolution, strict shell mode, named `fail()` routine, and explicit checks (`verify_release_manifest_alignment.sh`, lines 1-12, 19-46). The host smoke sequence is (`accrue_host_hex_smoke.sh`, lines 146-162):

```bash
mix deps.unlock accrue accrue_admin accrue_portal rendro
mix deps.get
mix accrue.install --yes \
  --billable AccrueHost.Accounts.User \
  --billing-context AccrueHost.Billing \
  --admin-mount /admin \
  --webhook-path /webhooks/stripe
mix compile --warnings-as-errors
MIX_ENV=test mix ecto.create
MIX_ENV=test mix ecto.migrate
MIX_ENV=test mix test --warnings-as-errors \
  test/install_boundary_test.exs \
  test/accrue_host/billing_facade_test.exs
```

For this phase, use the same host Repo/migration lifecycle but point the fixture dependency at the core package unpacked from the local archive, copy the migration from that unpacked package, and use only a uniquely named disposable database. `examples/accrue_host/config/config.exs` lines 42-44 supplies the Repo registration shape:

```elixir
config :accrue_host,
  ecto_repos: [AccrueHost.Repo],
  generators: [timestamp_type: :utc_datetime, binary_id: true]
```

There is no existing repository script that builds and inspects local Hex archives. Therefore keep the archive helper run-scoped, call `mix hex.build --unpack` from one committed candidate SHA, inspect each package's metadata/files, and preserve only concise evidence in the verification report. Avoid the public-Hex smoke's `deps.unlock` / `deps.get` release resolution path for the local artifact fixture.

### `274-VERIFICATION.md` (utility, transform)

**Analog:** `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-VERIFICATION.md` (tracked source, verified with `git ls-files`).

Follow its report structure: frontmatter with phase/status and coverage, then **Goal Achievement**, **Observable Truths** with evidence, **Required Artifacts**, **Key Link Verification**, **Behavioral Spot-Checks**, **Requirements Coverage**, and **Limits and Next Phase**. Phase 273 uses a concise evidence table to keep exact source identities and proof limits visible (lines 22-49) and explicitly separates historical/read-only evidence from unproven later outcomes (lines 129-133). For Phase 274 bind local archives and host migration results to the exact final candidate SHA, record cleanup, and state that Release Please's exact-candidate remote dry-run is unavailable within the no-push boundary.

## Shared Patterns

### Linked version authority

**Sources:** `release-please-config.json` lines 3-11; `.release-please-manifest.json` lines 1-5; `scripts/ci/verify_release_manifest_alignment.sh` lines 27-46, 58-89.  
**Apply to:** All three package `mix.exs` files and all three package changelogs.

The single combined Release Please component list, manifest keys, package `@version` attributes, and interpolated sibling constraints must stay aligned. Current values are `1.7.0`; only a candidate-specific plan can authorize a newer release number.

### Candidate evidence and artifact boundary

**Sources:** `scripts/ci/verify_release_pr_readiness.sh` lines 47-58, 105-123, 182-193; `RELEASING.md` lines 34-45; Phase 274 CONTEXT decisions.  
**Apply to:** Runbook and verification report.

Treat Release Please output as a remote branch read. Bind local package builds, unpacked payload checks, and the host fixture to one final full SHA. Record exact-candidate remote planning as unavailable instead of substituting the historical target.

### Migration ownership and precision

**Sources:** Core migration lines 4-10; `accrue/CHANGELOG.md` lines 3-6; `accrue/test/accrue/events/record_test.exs` lines 34-47.  
**Apply to:** Migration, host guide, release notes, and host fixture.

Accrue ships the migration; the adopting application copies it into its own migration directory and applies it through its own Repo. The database default corrects new writes after migration. Historical non-UTC values may remain shifted; do not describe the migration as a backfill.

### Temporary shell and fixture cleanup

**Sources:** `scripts/ci/verify_release_manifest_alignment.sh` lines 1-12; `274-VALIDATION.md` Wave 0 instructions.  
**Apply to:** Both run-scoped helper scripts.

Keep generated source copies, archive tarballs, unpacked packages, database/fixture state, build logs, helper scripts, and dumps inside one per-run temporary root. Preserve compact proof in `274-VERIFICATION.md`, then remove the task-owned directory and database; do not remove any unattributed database or shared service.

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| `release-please-config.json` | config | batch | The repository has one canonical Release Please configuration, with no parallel config to copy. |
| `.release-please-manifest.json` | config | batch | This is the sole linked release version manifest. |
| `$RUN_TMP/verify-package-artifacts.sh` | utility | batch | No tracked helper currently builds and inspects local Hex `.tar` archives and their unpacked allowlists. Use Mix/Hex directly and keep this helper temporary. |

## Metadata

**Analog search scope:** Release configuration, package Mix files/changelogs, release and host guides, migration/test sources, `scripts/ci`, example host config, and recent phase verification reports.  
**Files scanned:** 16 target or artifact paths; all existing analog paths named above were confirmed tracked with `git ls-files`.  
**Pattern extraction date:** 2026-12-05
