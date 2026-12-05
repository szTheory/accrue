# Releasing Accrue

This runbook is written for the **recurring** maintainer path: linked `accrue` +
`accrue_admin` + `accrue_portal` releases via **Release Please** on a green `main`,
followed by ordered Hex publishes and lightweight post-publish checks. The
**same-day `1.0.0`** bootstrap story is an **exceptional** appendix at the end —
read that only when you are intentionally coordinating a first public major.

**Planning milestones vs Hex SemVer:** files under **`.planning/`** may use labels like **`v1.14`** or **`v1.15`** for internal milestone bookkeeping. Those **do not** replace the **`accrue` / `accrue_admin` / `accrue_portal` `@version`** values in each **`mix.exs`** or the versions published on **Hex**. Consumers pin and upgrade against **Hex + changelogs**; maintainers use this runbook plus **`accrue/guides/upgrade.md`**.

## Post-1.0 cadence (maintainer intent)

The `1.0.x` line treats the documented public facade as the SemVer boundary: generated `MyApp.Billing`, the `Accrue.Billing` context, public behaviors such as `Accrue.Auth`, `Accrue.PDF`, and `Accrue.Mailer`, public Ecto schemas, public Plug routes, and the documented Telemetry event contract. Routine releases tighten correctness, docs, observability, and provider parity within that boundary; breaking the boundary requires a new major.

1. **SemVer discipline.** Patch releases carry bug fixes and doc-only changes inside the documented facade. Minor releases carry additive features, optional config, optional adapters, forward-compatible Telemetry events, and soft deprecations. Major releases remove hard-deprecated symbols, change the documented Plug/router contract, introduce breaking schema migrations on `accrue_*` tables, or change the webhook signature verification contract.
2. **Deprecation cycle.** Breaking changes on the documented surface follow a two-step deprecation cycle: first mark the old path in `CHANGELOG.md`, with `@deprecated`, and in `accrue/guides/upgrade.md` without a runtime warning; then hard-deprecate in a later minor with a runtime warning. The replacement path must exist for at least one minor before removal in the next major.
3. **Cadence.** Patch releases land as needed. Minor releases land when a coherent additive batch is ready. Major releases are rare and pre-announced with at least one `2.0.0-rc.N` stabilization window before the stable tag.
4. **Lockstep.** `accrue`, `accrue_admin`, and `accrue_portal` continue shipping as a coordinated combined Release Please PR. Major versions stay aligned, even when a UI-only minor leads the core package.
5. **Supported integration surface.** `accrue/guides/maturity-and-maintenance.md` is the authoritative list of the public facade, the Telemetry event contract, and the pieces that are explicitly not part of the SemVer boundary.
6. **Verification expectation.** Every release passes the merge-blocking `host-integration` Fake-backed gate. Majors additionally require the `live-stripe` lane green within the release window as maintainer sign-off.
7. **Forward-port policy.** critical security fixes are forward-ported to the latest minor of the previous major for 6 months after a new major ships. Older majors are end-of-life and documented in `accrue/guides/maturity-and-maintenance.md`.
8. **Pre-release tags.** Use `1.x.y-rc.N` for opt-in previews of risky changes and `2.0.0-rc.N` for the next major's stabilization window. RC tags publish to Hex with `--pre` and never auto-resolve for `~> 1.0` consumers.
9. **Verification lanes.** Fake stays the canonical deterministic gate, while provider parity remains a separate lane for Stripe-specific validation that Fake cannot cover.
10. **Last verified line.** Update the line below whenever `release-please-config.json`, `.release-please-manifest.json`, or `.github/workflows/release-please.yml` change.

**Pipeline efficiency:** When CI or a release/CD run is active or complete, review measured critical-path time and duplicated setup, waits, dependency work, and reusable artifacts. Preserve required release proofs and gates; make only evidence-backed changes. See the [shift-left verification and CI/CD efficiency policy](.planning/notes/2026-11-04-shift-left-verification-and-ci-efficiency.md).

**Last verified against** `release-please-config.json`, `.release-please-manifest.json`,
and `.github/workflows/release-please.yml` on **2026-09-16** (UTC), commit `0327347a`. Update
this line when automation semantics change.

### Release PR readiness proof (REL-05)

`scripts/ci/verify_release_pr_readiness.sh` runs `release-please release-pr --dry-run`
exactly once against the real repository on GitHub and asserts six things about the plan it
would produce: the CLI exits 0; no commit-window truncation warning was logged; the planned
update count matches the expected number for this repository; all three packages land on the
same target version; that version is stable semver; and it compares greater than the current
manifest version. It is **side-effect free** — the dry run only reads config, releases, and
commit history, and creates no PR, branch, tag, release, or comment. It requires a
repo-scoped token (`GH_TOKEN` or `GITHUB_TOKEN`) and reads `release-please-config.json` and
`.release-please-manifest.json` **from the pushed branch on GitHub**, not from the working
tree — so a config change is only provable once it is pushed. Run it locally via
`GH_TOKEN=$(gh auth token) bash scripts/ci/verify_release_pr_readiness.sh`; it is wired as a
merge-blocking CI step in `release-manifest-ssot` (see below).

One configuration key backs the proof:

- `commit-search-depth: 2000` — a pure safety ceiling on how many commits release-please
  walks looking for the last release SHA of every tracked package; the walk breaks early once
  every package's release SHA is seen, so raising the ceiling costs nothing in steady state,
  and the readiness proof fails closed if the walk is ever truncated regardless.

#### Local candidate artifact proof

Local package proof must name one immutable full source SHA: record the SHA after the last
package or release-contract input change, then create a complete `git archive` from that
commit. Run the existing manifest, linked-contract, release-notes, and curated-changelog
validators from the extracted snapshot. Build the `accrue` Hex archive and build
`accrue_admin` and `accrue_portal` with `ACCRUE_ADMIN_HEX_RELEASE=1` and
`ACCRUE_PORTAL_HEX_RELEASE=1`. Unpack and inspect those exact archive bytes for package
identity, version, dependencies, allowed payload, and required documentation. Compare the
core archive's `20261203000000_set_accrue_event_timestamps_to_utc.exs` byte-for-byte with the
committed blob, copy that archived migration into a disposable host's migration directory,
and apply it with the host Repo's `mix ecto.migrate`. Record the source SHA, three archive
hashes, migration hash, command results, and cleanup. This proves local archive contents and
the archive-to-host migration path; a local path dependency on the unpacked archive does not
prove Hex registry resolution.

This local procedure does not replace REL-05. The readiness script reads the pushed remote
branch through GitHub and ignores the local worktree. Its default target,
`integration/v1.62-candidate-recut`, is a historical candidate and cannot prove a newer local
source SHA. The exact-candidate remote dry-run, computed target version, and observed
nontruncation are unavailable until a candidate is prepared remotely and the readiness run is
separately authorized. Do not infer them from local archives or validators.

### Why there is deliberately no `group-pull-request-title-pattern`

This repo **must not** set `group-pull-request-title-pattern` while every tracked package
lives under a subdirectory. release-please's Merge plugin takes the `${version}` for the
grouped title from the release candidate whose path is exactly `.`. This monorepo has no
package at `.` — only `accrue`, `accrue_admin` and `accrue_portal` — so that version is
`undefined` and `${version}` renders empty.

The resulting title (`chore: release accrue-monorepo`) then fails `PullRequestTitle.parse`
at release time, so release-please logs `Bad pull request title`, creates **no tags and no
GitHub Releases**, and blocks every subsequent release PR with `There are untagged, merged
release PRs outstanding` — all while the workflow still reports success.

That is not hypothetical: it is exactly what happened to release `1.6.0` (PR #46), which had
to be unwedged by hand. Leaving the key unset gives the default `chore: release ${branch}`
title, which parses correctly; the version comes from the PR body, not the title.
`scripts/ci/verify_release_pr_title_roundtrip.sh` enforces this and is merge-blocking.

## Routine linked releases (Release Please + Hex)

1. Confirm CI is green on `main`, especially the `release-gate` workflow and the lanes below.
2. Let **Release Please** open the **combined** linked release PR (see `release-please-config.json`
   — `separate-pull-requests: false` — and `.release-please-manifest.json` for per-package versions).
3. Review the PR: `accrue/mix.exs`, `accrue_admin/mix.exs`, and `accrue_portal/mix.exs` `@version`
   values match the manifest, all three package-local `CHANGELOG.md` files update, and automation outputs look sane.
   If the release PR is stale or empty (it no longer carries the release commit, or shows no changed files), close it,
   delete the remote `release-please--branches--main` branch, and dispatch Release Please: with no open release PR it
   creates a fresh one from the current `main`. Review the regenerated PR before any package-specific repair.
   If a merged release PR that tagged nothing is still labelled `autorelease: pending`, release-please will not open a
   new release PR (the **Release PR wedge check** job turns the workflow red): remove the label before the next release PR merges.
   Never run `release-please github-release` to "heal" such a PR — it would tag the wrong commit.
   Automation never rewrites the release branch; alignment commits on it are pushed fast-forward with maintainer
   credentials, because a push made with `GITHUB_TOKEN` triggers no CI.
   If Release Please leaves `accrue_portal` behind on the release branch, run
   `bash scripts/ci/repair_linked_release_pr.sh --version <target-version>` on the checked-out release branch,
   push the repaired branch, and re-run `bash scripts/ci/verify_release_pr_scope.sh --pr <number> --version <target-version>`.
4. **Default (primary path):** merge the combined Release Please PR manually on GitHub when required checks are green. Merge after checklist sign-off, **or** after review dispatch **Actions → Release PR automation → Run workflow**
   with the PR number so auto-merge queues **only** via **`workflow_dispatch`** (not on PR open/sync).
   Use `scripts/ci/gh_merge_release_pr.sh` if you need the Release Please PR number before dispatching.
   Record `PR_NUMBER` and `TARGET_VERSION` in the active release-phase verification ledger before starting publish follow-through.
5. Confirm Hex package availability for **`accrue`** before relying on **`accrue_admin`** or **`accrue_portal`** consumers.
6. Let `.github/workflows/release-please.yml` publish **`accrue_admin`** when the workflow gates
   (`needs.release.outputs.*`, `ACCRUE_ADMIN_HEX_RELEASE=1`) say it is safe — **`accrue` publishes first**.
7. Let `.github/workflows/release-please.yml` publish **`accrue_portal`** only after the same-workflow gates say both upstream packages are safe.
8. Verify HexDocs for all three packages, tags, and GitHub releases as appropriate.
   Record the successful Release Please workflow `RUN_ID` in the same active release-phase verification ledger.

### Rendro publish handoff

When the invoice renderer depends on a newly published Rendro version, preserve this order:

1. Publish `rendro`.
2. Confirm the new Rendro version is available on Hex.
3. Update `accrue/mix.exs` to use the published `{:rendro, "~> 1.0"}`-style dependency.
4. Run `bash scripts/ci/verify_rendro_hex_resolution.sh` to prove a clean checkout resolves Rendro from Hex instead of `../../rendro`.

### Release Please + Hex (linked automation)

The standard path is `.github/workflows/release-please.yml`:

- Release Please runs only on pushes to `main` and manual `workflow_dispatch`.
- `release-please-config.json` uses **one combined release PR** for `accrue`, `accrue_admin`, and `accrue_portal` (`separate-pull-requests: false`) so versions and `scripts/ci/verify_package_docs.sh` stay aligned.
- Authoritative package changelogs are only `accrue/CHANGELOG.md`, `accrue_admin/CHANGELOG.md`, and `accrue_portal/CHANGELOG.md` (the paths wired in `release-please-config.json`); do not add duplicate changelogs under nested directories such as `accrue/accrue/`, `accrue_admin/accrue_admin/`, or `accrue_portal/accrue_portal/`.
- Automated publish is gated by same-workflow outputs:
  - `needs.release.outputs.accrue_release_created`
  - `needs.release.outputs.accrue_admin_release_created`
  - `needs.release.outputs.accrue_portal_release_created`
- `accrue` publishes first.
- `accrue_admin` publishes only after the `accrue` publish job succeeds when multiple linked packages release together.
- `accrue_portal` publishes only after the `accrue` publish job succeeds and, when needed, after the `accrue_admin` publish job succeeds in the same workflow.
- The `publish-accrue-admin` job in `release-please.yml` declares `needs: [release, publish-accrue]`, which enforces `accrue` before `accrue_admin` for linked Hex publishes.
- The `publish-accrue-portal` job in `release-please.yml` declares `needs: [release, publish-accrue, publish-accrue-admin]`, which preserves `accrue` before `accrue_admin` before `accrue_portal` for linked Hex publishes.
- `accrue_admin` dry-run and publish steps export `ACCRUE_ADMIN_HEX_RELEASE=1`.
- `accrue_portal` dry-run and publish steps export `ACCRUE_PORTAL_HEX_RELEASE=1`.
- If Release Please creates the **core** GitHub Release but not the admin one in the same run, the workflow **lockstep fallback** still publishes `accrue_admin` when both manifest versions match (same push SHA).
- If Release Please creates the **core** GitHub Release but not the portal one in the same run, the workflow **lockstep fallback** still publishes `accrue_portal` when both manifest versions match (same push SHA).

This automation does not publish from `pull_request`, `pull_request_target`, or ordinary branch pushes.

### Optional: queue merge after maintainer review

`.github/workflows/release-pr-automation.yml` runs **only** on **`workflow_dispatch`**. After you review the Release Please PR, optionally dispatch it with the PR number so `gh pr merge --merge --auto` queues merge when required checks pass — there is **no** subscription to `pull_request` events.

Enable **Allow auto-merge** under repository **Settings → General**. If branch protection requires approving reviews, complete human review first, then dispatch (or merge manually / use `scripts/ci/gh_merge_release_pr.sh`).

## Changelog ship boundary (Release Please)

- **Release Please** is the single writer for **`@version` bumps** in **`accrue/mix.exs`** and **`accrue_admin/mix.exs`** and for **new numbered** sections in **`accrue/CHANGELOG.md`** and **`accrue_admin/CHANGELOG.md`**.
- At the **merge/tag/publish boundary**, **`## Unreleased`** / **`## [Unreleased]`** must not be the only home for work that already appears under the shipped version section: when the release PR is cut, freeze or drain **Unreleased** so nothing ships with prose that belongs under the version that is tagging.
- Human polish belongs on the **open release PR** or in **conventional commit bodies**, not as a competing manual version block on **`main`**.

## Release verification lanes

- `Canonical local demo: Fake` is the required deterministic gate for docs and release readiness. This is the normal release lane.
- `Provider parity: Stripe test mode` is for optional/manual provider-parity checks. Use it to prove hosted Checkout behavior, signed Stripe webhook delivery, SCA/3DS branches, and response-shape fidelity that Fake does not cover.
- `Advisory/manual: live Stripe` is for final app-level confidence before shipping your app. It is not required for clone-to-evaluate, standard CI, or normal Accrue releases.

Fake is the canonical front door and required deterministic gate. Stripe-backed lanes exist to catch provider drift and app-specific integration risk, not to replace Fake or to block ordinary package releases.

The required deterministic gate includes package verification, host integration, generated drift/docs drift, the checked-in security/trust artifact at `.planning/phases/15-trust-hardening/15-TRUST-REVIEW.md`, seeded performance smoke, compatibility floor/target checks, and browser accessibility/responsive checks.

For the provider-parity detail lane, see [guides/testing-live-stripe.md](guides/testing-live-stripe.md).

## Release PR review checklist

- The combined release PR updates `accrue/mix.exs`, `accrue_admin/mix.exs`, and `accrue_portal/mix.exs` `@version` consistently with `.release-please-manifest.json` before publish jobs run.
- The same PR updates all three package-local `CHANGELOG.md` files.
- `accrue` publishes before `accrue_admin` and `accrue_portal`.
- `accrue_portal` publishes after `accrue_admin` when both release in the same run.
- `Canonical local demo: Fake` remains the required deterministic gate before release.
- The required deterministic gate still includes `security/trust artifact`, `seeded performance smoke`, `compatibility floor/target checks`, and `browser accessibility/responsive checks`.
- `Provider parity: Stripe test mode` stays optional/manual and out of the required release lane.
- `Advisory/manual: live Stripe` stays advisory/manual before shipping your app, not a package release blocker.
- `RELEASE_PLEASE_TOKEN` and `HEX_API_KEY` exist only as GitHub Actions secrets.
- Secrets are never checked into docs, commit messages, config files, or echoed in workflow logs, and public docs must not ask for webhook secrets, customer data, or PII.

## Minimum secret setup

Create both secrets in GitHub before the first release run:

1. Open the repository on GitHub.
2. Go to **Settings** -> **Secrets and variables** -> **Actions**.
3. Add `RELEASE_PLEASE_TOKEN` as a GitHub token that can create release pull requests, push release tags, create GitHub releases, and write pull-request comments for this repository.
4. Add `HEX_API_KEY` as a Hex.pm API key that can publish the `accrue`, `accrue_admin`, and `accrue_portal` packages.
5. Never paste either value into workflow files, docs, commit messages, terminal transcripts, issues, or pull requests.

For the first anonymous maintainer release, use the GitHub identity `szTheory`
and the noreply commit email already configured in this checkout:
`szTheory@users.noreply.github.com`.

## Verification before publishing

Run the required deterministic gate first:

```bash
cd accrue
mix test --warnings-as-errors
bash ../scripts/ci/verify_package_docs.sh
```

That `Canonical local demo: Fake` lane is the required deterministic gate for release readiness because it stays credential-free and reproducible.

Required deterministic gate checklist:

- package verification
- host integration
- generated drift/docs drift
- security/trust artifact
- seeded performance smoke
- compatibility floor/target checks
- browser accessibility/responsive checks

If you need provider fidelity coverage, run `Provider parity: Stripe test mode` separately. It is optional/manual, uses Stripe test-mode secrets through environment variables or GitHub secrets, and exists to prove provider-specific behavior that Fake cannot:

- hosted Checkout behavior
- signed Stripe webhook delivery and signature fidelity
- SCA/3DS branches
- Stripe response-shape drift

Keep provider-backed checks out of the required release lane. In real integrations, signed webhook verification and runtime secrets remain required; this runbook does not make raw-body verification optional. Follow the public webhook guidance in `accrue/guides/webhooks.md` and the provider-parity detail guide at [guides/testing-live-stripe.md](guides/testing-live-stripe.md). Never paste webhook secrets, customer data, or PII into release docs, issue reports, or retained artifacts.

`Advisory/manual: live Stripe` is the last lane. Use it for final host-app confidence before shipping your app, after the Fake gate and any Stripe test-mode parity checks. It is advisory/manual before shipping your app, not a required Accrue release blocker.

## Manual fallback

If Release Please dry-run cannot produce a combined release PR when you need one, use the manual fallback only after creating and reviewing a manual release PR that sets all package versions and all package changelogs consistently.

Use `.github/workflows/publish-hex.yml` only as a manual fallback or recovery path after the primary `.github/workflows/release-please.yml` publish path fails or is unavailable:

- `package`: choose `accrue`, `accrue_admin`, or `accrue_portal`
- `tag`: reviewed tag or commit ref to publish from
- `release_version`: expected version at that ref

Manual fallback order:

1. Publish `accrue`.
2. Confirm Hex availability.
3. Publish `accrue_admin`.
4. Confirm Hex availability.
5. Publish `accrue_portal`.

If the current release also includes a Rendro handoff, insert the Rendro proof before publishing Accrue:

1. Publish `rendro`.
2. Confirm Rendro availability on Hex.
3. Update/use the published Rendro version in `accrue`.
4. Run `bash scripts/ci/verify_rendro_hex_resolution.sh`.
5. Publish `accrue`.
6. Confirm Hex availability.
7. Publish `accrue_admin`.
8. Confirm Hex availability.
9. Publish `accrue_portal`.

Each recovery run checks out the explicit ref, verifies the package `@version`, runs `mix hex.publish --dry-run`, then runs `mix hex.publish --yes`. The recovery workflow never references `steps.release.outputs[...]`.

## Partial Hex publish recovery

When the dual publish is not one atomic transaction, prefer the smallest corrective step first:

- **Follow the canonical-ledger recovery flow:** before taking action, use `capture_linked_release_proof.sh` to record a failed recovery block in the active phase verification ledger (e.g., `159-VERIFICATION.md` or as used in Phase 162 Plan 01). Document the failure, the fix, and the retry command.
- **Retry `accrue_admin` or `accrue_portal`** for the **same** version if upstream `accrue` at **V** is already correct on Hex — token, metadata, or transient CI issues often clear on a focused re-run.
- **`mix hex.publish --revert`** only for a **clear mistake** on **`accrue`** and **only** inside Hex’s short post-publish window; see [Hex immutability / retire FAQ](https://hex.pm/docs/faq).
- **Otherwise** use **`mix hex.retire`** on the bad release and ship a **new linked version** forward (new combined release PR), with changelog honesty about what not to use.
- If **`accrue`** at **V** should not be consumed without matching admin or portal **V**, document the partial state and follow the retire / forward-fix path rather than leaving a silent partial suite.

See [https://hex.pm/docs/faq](https://hex.pm/docs/faq) for revert windows, retirement, and registry semantics.

## Appendix: Same-day `1.0.0` bootstrap (exceptional)

Use this section only when you are intentionally coordinating a **first public `1.0.0`**
(or an equivalent historic bootstrap) for **all three** packages in one tightly managed window.

1. Confirm CI is green on `main`, especially the `release-gate` workflow and the required deterministic gate for all three packages.
2. Trigger or merge the **combined** Release Please PR that explicitly carries `Release-As: 1.0.0` for all package paths when needed. The first bootstrap should use Conventional Commits plus the `Release-As: 1.0.0` trailer for `accrue`, `accrue_admin`, and `accrue_portal`.
3. Review the release PR diff and confirm each package shows `@version "1.0.0"` in its `mix.exs` and the package-local changelog updates in `accrue/CHANGELOG.md`, `accrue_admin/CHANGELOG.md`, and `accrue_portal/CHANGELOG.md`.
4. Merge the reviewed release PR manually, **or** after checklist sign-off run **Actions → Release PR automation → Run workflow** and enter the PR number so auto-merge queues **only** via **`workflow_dispatch`** (not on PR open/sync). Then let `.github/workflows/release-please.yml` publish `accrue`. You can use `scripts/ci/gh_merge_release_pr.sh` to discover the Release Please PR number before dispatching.
5. Confirm Hex package availability for `accrue` before proceeding.
6. Let `.github/workflows/release-please.yml` publish `accrue_admin` with `ACCRUE_ADMIN_HEX_RELEASE=1`.
7. Let `.github/workflows/release-please.yml` publish `accrue_portal` with `ACCRUE_PORTAL_HEX_RELEASE=1`.
8. Verify HexDocs for all three packages and confirm `llms.txt` is present in generated docs output.
9. Verify repo health files, package changelogs, and GitHub release notes for all three tags.
