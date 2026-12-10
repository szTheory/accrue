# Phase 276 Release Outcome — v1.8.0 published (2026-12-10)

This note supersedes the HOLD recommendation in `276-RELEASE-HANDOFF.md` and the
`owner_checkpoint` in `276-PUBLICATION-PREFLIGHT.md` as the record of what happened.
Those two files are left unchanged as the pre-decision record.

## What was done, and on whose authority

- The maintainer told the session, in chat on 2026-12-10, to squash-merge the open PRs whenever CI was green
  and work was done ("You can squash merge all those PRs"), and to drive the milestone to its end. A standing
  authorization to release at any green, aligned, release-worthy stopping point (2026-10-26) also applied.
- The recorded recommendation was HOLD pending a GATE-01 coverage disposition. The release proceeded on the
  maintainer's explicit direction above, **not** because GATE-01 was closed. GATE-01 remains Partial.

## Sequence

| Step | Result |
|---|---|
| PR #59 (candidate `226d936d2`) merged with a merge commit | `9e25c4049` |
| Release Please on `main` | first run failed: GitHub returned HTTP 500 on `POST /pulls` during a GitHub Pull Requests outage; re-run after recovery opened PR #60 |
| PR #61 (these records, 4 commits) | squash-merged as `f1352e8eb` |
| PR #60 (1.7.0 → 1.8.0), aligned on its branch, merged with a merge commit (repo convention for release PRs) | merge commit `493baa5de` |
| Tags | `accrue-v1.8.0`, `accrue_admin-v1.8.0`, `accrue_portal-v1.8.0` |
| Hex | `accrue`, `accrue_admin`, `accrue_portal` all at 1.8.0 |
| Release Please workflow on the merge commit | Release Please, Publish accrue, Publish accrue_admin, Publish accrue_portal, Release PR wedge check, Linked release proof: all success |

## Release PR alignment (what Release Please could not author)

Release Please only bumped versions. On the release branch the following drift was fixed, none of it a product
regression: README and `guides/first_hour.md` pins to 1.8.0; curated 1.8.0 changelog highlights for all three
packages (replacing a 330-line raw `accrue_admin` dump); 1.8.0 stories in `guides/release-notes.md`; and the
Phase 276 `covered_digest` re-minted with the fixed-point module (`scanArtifact` + `computeDigest`). A conflict
on `274-VERIFICATION.md` after #61 landed was resolved by keeping main's version (phase 274 is frozen).
The admin changelog bullets were written from commit titles and diffs; only the core claims were checked
against code, so tone and wording deserve a maintainer skim.

## CI flakes observed on `main` (both passed on re-run, no code change)

- Phase 200 deterministic guardrails, `phase253-compositions-browser` lane, on the #59 merge commit.
- Release gate `opentelemetry=on` cell, "Accrue portal test" step, on the #60 merge commit.

The parked `Admin UI ratchet guardrails [parked]` lane stays a documented waived non-blocking job.

## Still open

- **GATE-01 is Partial.** Six tests are outside default hosted CI: four lineage tests skip on filtered history
  (`47c5344d2`) and two catalog-capture tests are opt-in (`eb1de432a`). Either accept them as recorded limits
  or run them; the release was published without that disposition.
- The two CI flakes above have no root-cause analysis.
- Product observations carried forward, not fixed: dark void-button hover contrast 4.49:1 near `app.css` 3330;
  unused `charge_refund_confirm_message`; unrendered "Back to Recovery" label at `campaign_live.ex:66-77`;
  collection Price ID wraps mid-token at 1280; `e2e:phase199` focus-after-back flake.
- The unauthenticated GitHub API quota was exhausted by this session's pollers; `gh` was logged out and was
  not restored (the maintainer declined token rotation).
- PR #58 (draft, Phase 254 first CI-runner observations) was not touched.
- The v1.74 milestone is not archived because GATE-01 is not Passed.
