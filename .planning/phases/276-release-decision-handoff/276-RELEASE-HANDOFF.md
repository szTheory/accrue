# v1.74 release handoff

**Updated:** 2026-12-10, with hosted exact-SHA evidence.

**Recommendation: HOLD.** The [owner scope amendment](../275-exact-candidate-gates-and-blocker-closure/275-SCOPE-AMENDMENT.md) requires PKG-01, GATE-01, and GATE-02 to pass for one candidate before the release moves forward. Candidate `226d936d2e078c78b0a1489c5e1c3682b326b372` passes every required hosted gate, and PKG-01 and GATE-02 are verified. GATE-01 is partial on one clause: six tests left default hosted execution during the repair, and nothing shows that was coverage-neutral.

The release becomes ready for the owner's decision once the owner does one of the following:

- accepts those six reclassifications as recorded limits, or
- has them run on this SHA.

This is a decision record, not release authorization. This handoff satisfies **HAND-01**.

## Candidate and scope

- **Candidate source:** `226d936d2e078c78b0a1489c5e1c3682b326b372`, the final head of [PR #59](https://github.com/szTheory/accrue/pull/59). It was merged to `main` with merge commit `9e25c4049c655c2b8674d06e2abee43651509ede` at 2026-12-10T17:03:12Z, under the owner's authorization to merge when CI is green. The merge tree is identical to the candidate.
- **Included work:** the v1.68–v1.73 source line and the verified Event UTC timestamp migration, reconciled from the published v1.7.0 baseline, plus the 83-commit gate repair `dbb8fad9..226d936d2`. Phase 273 records the source inventory. The older Phase 254 PR #58 results are not evidence for this candidate.
- **Linked package versions:** `accrue`, `accrue_admin`, and `accrue_portal` are all `1.7.0` in the repository. Release Please plans `1.8.0` for all three. That is a plan, not a committed version.

## Verification

All of the following ran on the exact SHA; see the [hosted evidence](../275-exact-candidate-gates-and-blocker-closure/275-HOSTED-EXACT-SHA-EVIDENCE.md).

- **CI [48585728747](https://github.com/szTheory/accrue/actions/runs/48585728747), `pull_request`: success.** Every required job passed: the OTP 28.0 release matrix, host integration, Docker smoke, the Playwright shards, the Phase 190/192/200 admin gates, the docs contracts, release manifest SSOT, and the annotation sweep.
- **Browser UAT [48585728725](https://github.com/szTheory/accrue/actions/runs/48585728725): success.** This includes the blocking visual comparison against the Linux baselines minted by run 48471846309 and committed in `b18ce28ba`.
- **CI [48592419586](https://github.com/szTheory/accrue/actions/runs/48592419586), `workflow_dispatch` with `run_live_stripe=true`: success.** Stripe test-mode parity, the provider-proof trigger classifier, incident reconciliation, and the Stripe Tax gate all passed. Issue #43 was untouched. Only test mode was used.
- **Release Please readiness dry-run (read-only, `main` at `9e25c4049`): PASS, 6/6 assertions.** It plans 1.7.0 → 1.8.0 for all three packages with 7 planned updates. The commit window was not truncated: about 1,075 commits against the 2,000 ceiling.
- **Parked lane.** `Admin UI ratchet guardrails [parked]` failed in both CI runs. It is waived and non-blocking under ship-window row 11, and it is not counted as a pass.

Phase 256's rendered review and owner acceptance remain human evidence. The owner-approved Phase 257.13 limit remains a gap: 136 of 142 visual cases are unassessed and are not reported as visual passes. Phase 254 was re-attested to the new mint in `721cb52e2`. DR-254-02 and DR-254-04 are not confirmed after the redesign.

## Package migration

Phase 274 verified the linked package contract, local archives, and archive-backed host migration. For an existing Hex-installed host, copy the packaged migration into the host's migration directory and run it with the host Repo:

```bash
cp deps/accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs \
  priv/repo/migrations/
mix ecto.migrate
```

After application, new `inserted_at` values use a UTC database default. Historical values written under non-UTC sessions cannot be reconstructed and may remain shifted. The command is also documented in [the first-hour guide](../../../accrue/guides/first_hour.md) and [the example host](../../../examples/accrue_host/README.md).

## Open items before publishing

1. **GATE-01 coverage clause, owner decision.** Two kinds of tests no longer run in hosted CI:
   - 4 lineage tests skip on filtered history (`47c5344d2`); they are required with `REQUIRE_HISTORY=1` locally.
   - 2 catalog evidence-capture tests are opt-in through `ACCRUE_ADMIN_CATALOG_CAPTURE=1` (`eb1de432a`).

   Accept them as limits, or run them on this SHA.
2. **Merge-commit results on `main`.** CI [48600598186](https://github.com/szTheory/accrue/actions/runs/48600598186) and Browser UAT [48600597938](https://github.com/szTheory/accrue/actions/runs/48600597938) were in progress at the time of writing. No result is claimed.
3. **Release Please workflow on `main` failed.** Run [48600598335](https://github.com/szTheory/accrue/actions/runs/48600598335) failed at `Run Release Please`, and the cause was not determined. No 1.8.0 release PR exists. The read-only dry-run passed, so this is an automation and operations issue, not a package-contract failure. It still has to be fixed before the normal release path can open the release PR.
4. **Publishing steps, separate owner decision.** These remain: review and merge the Release Please release PR, publish to Hex, and run released-package consumer checks. None has been performed. PR #58 is untouched, and no production Stripe credential was used.

## Measured critical path

The hosted PR CI took 29m58s. Its critical path is `Admin Phase 200 deterministic guardrails` at 1,734 s; the job has a 60-minute budget. The next longest jobs were host integration (686 s) and admin hardening (593 s). Browser UAT took 23m46s. The dispatch run took 37m20s, with Phase 200 at 2,193 s and the four release-gate cells at 986–1,156 s. No CI optimization was applied. Any latency work should start with the Phase 200 job.

### Local critical path (historical `50b4cb31` cohort)

The Phase 275 cohort took 788.333 seconds wall time; the group elapsed-time sum was 682.609 seconds. The CI script-contract step took 204.633 seconds, the static group took 416.087 seconds, Docker build/boot took 127.241 seconds, and the service smoke wait took 81.990 seconds. Inter-group gaps totaled 105.724 seconds, with the largest gap of 69.014 seconds between static and release. These are local timings, not GitHub Actions timings.

No CI optimization was applied without proof that it preserves coverage. A single supervised local invocation can reduce group handoff time on a future cohort. Before changing hosted CI concurrency, inventory per-script side effects, temporary files, ports, databases, child processes, and cleanup, then compare a bounded worker pool with the same test identities, timeouts, failure checks, and cleanup.

Evidence: [Phase 273 source inventory](../273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.md), [Phase 274 verification](../274-linked-packages-and-migration-readiness/274-VERIFICATION.md), [Phase 275 verification](../275-exact-candidate-gates-and-blocker-closure/275-VERIFICATION.md), [hosted exact-SHA evidence](../275-exact-candidate-gates-and-blocker-closure/275-HOSTED-EXACT-SHA-EVIDENCE.md), [external limits](../275-exact-candidate-gates-and-blocker-closure/275-EXTERNAL-LIMITS.md), and [measured local timings](../275-exact-candidate-gates-and-blocker-closure/275-TIMINGS.json). The earlier [publication preflight](276-PUBLICATION-PREFLIGHT.md) for `50b4cb31` is historical. PR #59 carried the lower-noise filtered candidate it recommended.
