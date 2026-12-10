# scripts/ci — contributor map

**Pipeline efficiency:** When changing CI workflows or reviewing a run, follow the [shift-left verification and CI/CD efficiency policy](../../.planning/notes/2026-11-04-shift-left-verification-and-ci-efficiency.md) for critical-path measurement, safe artifact reuse, and coverage-preserving before/after checks.

## Phase 226 CI evidence: read this first

Phase 226 keeps one durable baseline and two small, privacy-safe runtime records. Read every incident in this order: **fact**, **literal state**, **owner**, **next command**, then the linked evidence artifact or log. A green job conclusion is a raw fact; it is not provider proof by itself.

| Evidence | What it answers | Command |
| --- | --- | --- |
| [CI baseline](../../.planning/milestones/v1.61-phases/226-ci-baseline-proof-semantics/226-CI-BASELINE.md) and [NDJSON record](../../.planning/milestones/v1.61-phases/226-ci-baseline-proof-semantics/226-CI-BASELINE.ndjson) | Which fixed workflow cohort was measured, where time went, and which critical-path claim is comparable | `node scripts/ci/verify_ci_baseline.mjs --fixtures --expected-repository acme/accrue` |
| `live-stripe-proof` Actions artifact | Whether the selected Stripe test-mode suite produced proof for its own SHA | `node scripts/ci/verify_provider_proof.mjs --fixtures` |
| `accrue-host-ci-setup-facts` Actions artifact | Whether the host or CI owns the setup failure and the narrow repair command | `bash scripts/ci/verify_ci_setup_diagnostics.sh` |

Run the complete contract before changing any of these surfaces:

```bash
node scripts/ci/verify_ci_baseline.mjs --fixtures --expected-repository acme/accrue && \
node scripts/ci/verify_ci_baseline.mjs --records .planning/milestones/v1.61-phases/226-ci-baseline-proof-semantics/226-CI-BASELINE.ndjson --rendered .planning/milestones/v1.61-phases/226-ci-baseline-proof-semantics/226-CI-BASELINE.md --expected-repository szTheory/accrue && \
node scripts/ci/verify_provider_proof.mjs --fixtures && \
bash scripts/ci/verify_ci_setup_diagnostics.sh && \
bash scripts/ci/verify_phase225_required_lane_evidence.sh
```

Provider triage is literal: `proved` means the selected suite executed, selected tests, passed, and wrote its manifest. `misconfigured` means configuration, fixtures, or selection was absent; `failed` means selected assertions failed; `blocked` means the runner or upstream could not complete; `skipped` is an intentional bypass with a reason; `non_run` means a PR or push has no provider proof for that SHA. Start a local repair with `cd accrue && mix test.live`. Setup codes and their owners are listed in the [host setup matrix](../../examples/accrue_host/README.md#phase-226-setup-ownership).

## Phase 228 zero-human provider proof

## Phase 229 repository truth and read-only CI observation

The Phase 229 [canonical JSON inventory](../../.planning/phases/229-repository-truth-recovery-safety/229-REPOSITORY-INVENTORY.json) is the factual authority; its [Markdown diagnostic](../../.planning/phases/229-repository-truth-recovery-safety/229-REPOSITORY-INVENTORY.md) is a deterministic projection. Verify both, including recovery, privacy, determinism, and command provenance, with:

| Evidence | What it answers | Command |
| --- | --- | --- |
| [Phase 229 repository inventory](../../.planning/phases/229-repository-truth-recovery-safety/229-REPOSITORY-INVENTORY.json), [deterministic diagnostic](../../.planning/phases/229-repository-truth-recovery-safety/229-REPOSITORY-INVENTORY.md), and exact-SHA CI monitor | Which repository objects were observed and preserved, and how to inspect the fixed repository's CI state without mutation | `node scripts/ci/ci_monitor.cjs list --repo szTheory/accrue` |

<!-- phase229-strict-verification:start -->
```bash
test -n "${PHASE229_PRIVATE_MANIFEST:-}" && \
test -n "${PHASE229_MANIFEST_SHA256:-}" && \
test -n "${PHASE229_RECOVERY_BUNDLE:-}" && \
node scripts/ci/verify_repository_inventory.mjs \
  --records .planning/phases/229-repository-truth-recovery-safety/229-REPOSITORY-INVENTORY.json \
  --rendered .planning/phases/229-repository-truth-recovery-safety/229-REPOSITORY-INVENTORY.md \
  --expected-repository szTheory/accrue \
  --recovery-manifest "$PHASE229_PRIVATE_MANIFEST" \
  --expected-manifest-sha256 "$PHASE229_MANIFEST_SHA256" \
  --recovery-bundle "$PHASE229_RECOVERY_BUNDLE" \
  --require-recovery --require-all-ref-recovery --require-typed-artifacts \
  --require-complete-categories --require-edge-cases --require-command-provenance \
  --require-privacy-controls --require-determinism \
  --require-workflow-metadata-authorization
```
<!-- phase229-strict-verification:end -->

The final Phase 229 handoff uses one allowlisted wrapper to snapshot the private capsule and protected workspace identities around the complete recapture and verification chain. Supply the five private values only in the maintainer shell. The `--records`/`--rendered` arguments must equal the fixed canonical repository paths shown below; the wrapper rejects any manifest, bundle, capsule, or attestation alias before touching either output, generates both as exclusive same-directory temporaries, verifies them there, and publishes the pair with an atomic rename-and-rollback transaction. The attestation must name a direct capsule sibling that does not yet exist; the wrapper creates it exclusively as a current-owner mode-`0600` file only after every comparison passes, and its schema-2 body binds the exact capture, manifest, bundle, authorization, collection-attestation, records, and rendered digests plus the before-capsule/before-workspace snapshot digests. The wrapper derives the fixed workflow-metadata authorization internally from the same capture the collector uses and passes it to both the collector and the strict verifier; `verify_repository_inventory.mjs --artifact-authorization ... --handoff-attestation ... --require-handoff-attestation` independently recomputes every one of those bindings.

```bash
test -n "${PHASE229_CAPSULE_DIR:-}" && \
test -n "${PHASE229_PRIVATE_MANIFEST:-}" && \
test -n "${PHASE229_MANIFEST_SHA256:-}" && \
test -n "${PHASE229_RECOVERY_BUNDLE:-}" && \
test -n "${PHASE229_FINAL_ATTESTATION:-}" && \
node scripts/ci/verify_phase229_handoff_invariants.mjs \
  --run-final-chain \
  --repository-root . \
  --capsule-directory "$PHASE229_CAPSULE_DIR" \
  --recovery-manifest "$PHASE229_PRIVATE_MANIFEST" \
  --expected-manifest-sha256 "$PHASE229_MANIFEST_SHA256" \
  --recovery-bundle "$PHASE229_RECOVERY_BUNDLE" \
  --attestation "$PHASE229_FINAL_ATTESTATION" \
  --records .planning/phases/229-repository-truth-recovery-safety/229-REPOSITORY-INVENTORY.json \
  --rendered .planning/phases/229-repository-truth-recovery-safety/229-REPOSITORY-INVENTORY.md \
  --expected-repository szTheory/accrue
```

The wrapper accepts no arbitrary child command. It only runs the Phase 229 preservation, bounded collection, deterministic rendering, gap/verifier/monitor/documentation checks, and real-capsule strict verification. It never fetches or refreshes refs, integrates history, cleans files or refs, mutates CI or pull requests, resolves ship windows, pushes, merges, or publishes.

The monitor is the single supported read-only observation implementation. Every command fixes the repository to `szTheory/accrue`; no command dispatches, reruns, cancels, or otherwise mutates Actions, refs, PRs, or providers.

When capturing a recovery-gated inventory, the collector requires the actual external bundle and a private final-capture attestation in addition to the private manifest. Set these three locations and the exact manifest SHA-256 only in the maintainer shell; paths and manifest contents are never written into committed evidence. The original manifest digest is anchored in the committed canonical inventory. Before parsing the manifest, touching the bundle, validating an attestation, reading supplemental authorization, or making a remote adapter call, the collector requires that independent expected digest; verifies the manifest is a current-effective-user-owned regular file with no group/other permissions (mode `0600` or stricter); and compares its bytes to that digest. It then independently checks the bundle SHA-256 against the trusted manifest, runs bounded `git bundle verify`, lists actual bundle heads for every frozen original ref/object, checks each encoded preservation ref, and validates timestamped typed pre/post artifact invariants. The attestation permits changed hashes only for `.planning/milestone.lock` and `.planning/state.json`; every other frozen artifact must retain its exact type and hash.

```bash
node scripts/ci/collect_repository_inventory.mjs \
  --repo szTheory/accrue \
  --recovery-manifest "$PHASE229_RECOVERY_MANIFEST" \
  --expected-manifest-sha256 "$PHASE229_MANIFEST_SHA256" \
  --recovery-bundle "$PHASE229_BUNDLE" \
  --final-capture-attestation "$PHASE229_FINAL_CAPTURE_ATTESTATION" \
  --artifact-authorization "$PHASE229_WORKFLOW_METADATA_AUTHORIZATION" \
  --observe-remote \
  --out .planning/phases/229-repository-truth-recovery-safety/229-REPOSITORY-INVENTORY.json
```

| Mode | Read-only command | Evidence returned |
| --- | --- | --- |
| List | `node scripts/ci/ci_monitor.cjs list --repo szTheory/accrue` | Repository-bound recent runs with full head SHA. |
| Inspect | `node scripts/ci/ci_monitor.cjs inspect --repo szTheory/accrue --sha FULL_SHA` | One exact-SHA run and sanitized failing-job/step details. |
| Watch | `node scripts/ci/ci_monitor.cjs watch --repo szTheory/accrue --sha FULL_SHA --timeout-seconds 900 --poll-seconds 10` | Exact-SHA polling bounded by explicit timeout and polling limits. |

### Supported `watch_ci.sh` compatibility path

`watch_ci.sh` is a thin compatibility entry, not a second implementation. It performs one `exec` into `ci_monitor.cjs watch`; it never queries GitHub independently. The wrapper fixes the repository to `szTheory/accrue` and supplies these deterministic defaults: branch `main`, workflow `CI`, timeout `900` seconds, and poll interval `10` seconds. The monitor resolves the selected branch/workflow run to one full SHA before polling, and locally filters returned rows so another workflow on the same branch cannot become the default target.

| Invocation | Deterministic selection |
| --- | --- |
| `bash scripts/ci/watch_ci.sh` | `szTheory/accrue`, branch `main`, workflow `CI`, timeout `900`, poll `10` |
| `bash scripts/ci/watch_ci.sh feature-branch` | The positional branch with workflow `CI` and the same bounds |
| `bash scripts/ci/watch_ci.sh --sha FULL_SHA` | The explicit full SHA takes precedence and bypasses branch resolution; workflow remains `CI` |
| `bash scripts/ci/watch_ci.sh --workflow Release` | Branch `main` with the explicit workflow override and the same bounds |

Compatible explicit `--workflow`, `--timeout-seconds`, and `--poll-seconds` values replace only their corresponding defaults. After a run is resolved, JSON or text output retains `szTheory/accrue` and the exact full SHA. A completed `success` exits `0`. Completed `failure`, `cancelled`, `action_required`, `stale`, `skipped`, `timed_out`, `neutral`, or unknown non-success conclusions render that repository/SHA result and exit `69`.

Other failures remain distinguishable: malformed usage exits `64`, no match exits `65`, ambiguity exits `66`, unavailable or malformed/null GitHub responses exit `67`, and a bounded polling deadline exits `68`. Exact-SHA errors include `szTheory/accrue` and the requested full SHA; a branch lookup that fails before resolution cannot invent a SHA.

Actions success is not live-provider proof: provider proof remains a separate, explicit state, and stays `provider_proof: non_run` without independent provider evidence. Remote facts that cannot be read remain explicitly unavailable rather than being substituted with cached or local values. All monitor and wrapper operations are read-only: CI execution, workflow dispatch/rerun/cancel, ship-window resolution, history integration, PR/ref mutation, cleanup, and publication are outside Phase 229. Preservation refs and their verified bundle are established locally before any refresh; the committed inventory deliberately omits the external bundle location.

After the one-time credential bootstrap, Stripe provider proof runs daily and
after pushes that change the provider-proof contract. Pull requests and
unrelated pushes do not spend provider API quota. A failure preserves the
sanitized `live-stripe-proof` artifact and creates or updates one deduplicated
GitHub issue; the next proved run closes that issue. CI does not retry provider
failures automatically.

The completed bootstrap accepted the Stripe endpoint signing secret on stdin,
never printed the value, validated all credential-free contracts first, checked
the required Actions secret names, and dispatched exactly one authorized proof.
The invocation is retained for provenance only; its archived evidence path is
intentionally occupied and the closed authority must not be rerun:

```bash
read -rs ACCRUE_STRIPE_WEBHOOK_SECRET
printf '%s' "$ACCRUE_STRIPE_WEBHOOK_SECRET" | \
  node scripts/ci/bootstrap_stripe_provider_proof.mjs \
    --authorize-one-proof \
    --repo szTheory/accrue \
    --ref PUSHED_NAMED_REF \
    --evidence-out .planning/milestones/v1.61-phases/228-repair-stripe-webhook-signing-ci-boot-contract-under-a-fresh/228-BOOTSTRAP-EVIDENCE.json
unset ACCRUE_STRIPE_WEBHOOK_SECRET
```

The bootstrap evidence contains
only names, booleans, counts, SHA, ref, and run URL. Rehearse both automation
surfaces without credentials or network mutation:

```bash
node scripts/ci/bootstrap_stripe_provider_proof.mjs --self-test
node scripts/ci/provider_proof_automation.mjs --self-test
```

## Phase 230 reviewable history integration

The Phase 230 [integration disposition](../../.planning/phases/230-reviewable-history-integration/230-INTEGRATION-DISPOSITION.json) is a fourth collect/render/verify triad instance answering "what did the v1.62 integration candidate merge decide on my behalf, and where did every excluded commit go?" in under a minute. Its [deterministic diagnostic](../../.planning/phases/230-reviewable-history-integration/230-INTEGRATION-DISPOSITION.md) leads with decisions adopted silently, then every hazard the merge produced classified from a closed enumeration, then the Phase-231-owned lanes explicitly excluded from this phase's scope, then the Phase-232 handoffs this phase deliberately recorded but did not act on, then convergent-identical rows collapsed last since they owe nothing. The companion [excluded-commit ledger](../../.planning/phases/230-reviewable-history-integration/230-DISPOSITIONS.json) and its [rendered ledger](../../.planning/phases/230-reviewable-history-integration/230-DISPOSITIONS.md) give every commit reachable from local `main` and not reachable from the candidate exactly one evidence-backed disposition, greppable by full 40-hex SHA.

A code-only sibling review branch, `review/v1.62-candidate-code-only` (declared in [230-REF-EXCEPTIONS.json](../../.planning/phases/230-reviewable-history-integration/230-REF-EXCEPTIONS.json), never pushed), is proved byte-identical to the candidate on every non-`.planning/` path -- read it with `git log --first-parent` for the reviewer's actual ~114-file source surface instead of the ~337-file milestone-vs-merge-base diff.

| Evidence | What it answers | Command |
| --- | --- | --- |
| [Phase 230 integration disposition](../../.planning/phases/230-reviewable-history-integration/230-INTEGRATION-DISPOSITION.json), [rendered diagnostic](../../.planning/phases/230-reviewable-history-integration/230-INTEGRATION-DISPOSITION.md), [excluded-commit ledger](../../.planning/phases/230-reviewable-history-integration/230-DISPOSITIONS.json), and [rendered ledger](../../.planning/phases/230-reviewable-history-integration/230-DISPOSITIONS.md) | What the merge decided silently on the reviewer's behalf, whether every hazard and every excluded commit has an evidence-backed disposition, and where an excluded commit went | `node scripts/ci/verify_integration_disposition.mjs --records .planning/phases/230-reviewable-history-integration/230-INTEGRATION-DISPOSITION.json --rendered .planning/phases/230-reviewable-history-integration/230-INTEGRATION-DISPOSITION.md --dispositions .planning/phases/230-reviewable-history-integration/230-DISPOSITIONS.json --candidate integration/v1.62-candidate --expected-repository szTheory/accrue --require-ancestry --require-scope --require-hazard-universe --require-excluded-ledger --require-post-merge-scope --require-determinism` |

<!-- phase230-integration-disposition:start -->
The rendered disposition Markdown is fenced with a stable `phase230-integration-disposition` start/end marker pair so a later phase can splice the rendered block into the integration PR body without re-deriving the content.
<!-- phase230-integration-disposition:end -->

```bash
node --test scripts/ci/collect_integration_disposition.mjs && \
node --test scripts/ci/render_integration_disposition.mjs && \
node scripts/ci/verify_integration_disposition.mjs --fixtures --expected-repository szTheory/accrue --require-hazard-universe && \
node scripts/ci/verify_phase230_archive_invariants.mjs --fixtures && \
node scripts/ci/verify_phase230_archive_invariants.mjs
```

## Phase 231 exact-SHA release gate proof

The maintainer's actual question at the end of this phase is "can this SHA ship, and what is still unproven?" Read it in under a minute: the candidate was re-cut from current milestone HEAD because the prior candidate object predated its own gating verifiers (it lacked the very checks GATE-01/GATE-02 must run), so `integration/v1.62-candidate` now points at a fresh merge that carries them. GATE-01 is a local proof: the repository's own declared merge-blocking cohort, executed from a scratch clone at the candidate's exact SHA. GATE-02 is a real GitHub Actions proof for that same SHA, but it is explicitly `workflow_dispatch`-class -- obtained by pushing the branch and dispatching `ci.yml` directly, never by opening a pull request. Phase 232 will produce a second, distinct `pull_request`-class check-run set for the same SHA; do not read the `workflow_dispatch` proof recorded here as if it were that pull-request proof, six months from now or otherwise. GATE-03 re-derives every one of the ten `.planning/WINDOWS.md` ship windows at the candidate SHA and drives each to `fixed` or `waived` with an owner, rationale, release impact, and current evidence.

| Evidence | What it answers | Command |
| --- | --- | --- |
| [Recut candidate rollback point](../../.planning/phases/231-exact-sha-release-gate-proof/231-ROLLBACK-POINT.json) | What the re-cut changed relative to the superseded candidate and how to undo it with a proven, executed revert | `node scripts/ci/verify_recut_candidate.mjs --repo . --record .planning/phases/231-exact-sha-release-gate-proof/231-ROLLBACK-POINT.json --candidate integration/v1.62-candidate --expected-repository szTheory/accrue --require-shape --require-ancestry --require-revert-proof --require-toolchain --require-supersession` |
| [GATE-01 cohort evidence](../../.planning/phases/231-exact-sha-release-gate-proof/231-GATE-01-EVIDENCE.json) and [rendered diagnostic](../../.planning/phases/231-exact-sha-release-gate-proof/231-GATE-01-EVIDENCE.md) | Which declared merge-blocking gates ran in a fresh, cache-free clean checkout at the exact candidate SHA, and with what exit codes | `node scripts/ci/verify_gate01_cohort.mjs --repo . --records .planning/phases/231-exact-sha-release-gate-proof/231-GATE-01-EVIDENCE.json --rendered .planning/phases/231-exact-sha-release-gate-proof/231-GATE-01-EVIDENCE.md --candidate integration/v1.62-candidate --expected-repository szTheory/accrue --require-cohort-completeness --require-declaration-drift --require-clean-checkout --require-determinism` |
| [GATE-02 evidence](../../.planning/phases/231-exact-sha-release-gate-proof/231-GATE-02-EVIDENCE.ndjson) and [rendered diagnostic](../../.planning/phases/231-exact-sha-release-gate-proof/231-GATE-02-EVIDENCE.md) | Which required GitHub Actions jobs ran for the exact candidate SHA, under which event class (`workflow_dispatch`, not `pull_request`), with which provider states | `node scripts/ci/verify_ci_baseline.mjs --records .planning/phases/231-exact-sha-release-gate-proof/231-GATE-02-EVIDENCE.ndjson --rendered .planning/phases/231-exact-sha-release-gate-proof/231-GATE-02-EVIDENCE.md --expected-repository szTheory/accrue --expect-event-class workflow_dispatch --require-required-job-set --require-event-class --require-exit-codes` |
| [Window dispositions](../../.planning/phases/231-exact-sha-release-gate-proof/231-WINDOW-DISPOSITIONS.json) and [rendered diagnostic](../../.planning/phases/231-exact-sha-release-gate-proof/231-WINDOW-DISPOSITIONS.md) | Whether every former `.planning/WINDOWS.md` ship window is fixed or waived, with owner, rationale, release impact, and current re-derived evidence | `node scripts/ci/verify_window_dispositions.mjs --repo . --records .planning/phases/231-exact-sha-release-gate-proof/231-WINDOW-DISPOSITIONS.json --rendered .planning/phases/231-exact-sha-release-gate-proof/231-WINDOW-DISPOSITIONS.md --candidate integration/v1.62-candidate --expected-repository szTheory/accrue --require-row-join --require-evidence-freshness --require-waiver-completeness --require-determinism` |
| [Integration PR body](../../.planning/phases/232-bounded-hygiene-release-handoff/232-INTEGRATION-PR.md) | Whether the committed REL-04 pull-request body leads with risk, separates provenance from behavior, carries an inline rollback command, makes every claim falsifiable by a code span or link, stays inside a density band, and leaks no filesystem path or adopter name. Checks shape, not currency -- the head SHA moves with each re-cut, and a contract that went red on every re-cut would be re-pointed reflexively rather than read. | `node scripts/ci/verify_pr_body_contract.mjs --body .planning/phases/232-bounded-hygiene-release-handoff/232-INTEGRATION-PR.md --expected-repository szTheory/accrue --require-sections --require-density --require-falsifiability` |

<!-- phase231-window-dispositions:start -->
The rendered window-dispositions Markdown is fenced with a stable `phase231-window-dispositions` start/end marker pair so Phase 232 can splice the rendered block into the integration PR body without re-deriving the content.
<!-- phase231-window-dispositions:end -->

<!-- phase231-gate01-cohort:start -->
The rendered GATE-01 cohort Markdown is fenced with a stable `phase231-gate01-cohort` start/end marker pair so Phase 232 can splice the rendered block into the integration PR body without re-deriving the content.
<!-- phase231-gate01-cohort:end -->

## Module-boundary guard convention

Every `scripts/ci/*.mjs` file with a CLI entrypoint must import `isMainModule` from `./main_module.mjs` and guard its `main()`/self-test dispatch with `isMainModule(import.meta.url)`. Do not compare `process.argv[1]` against a URL-derived path by hand -- the two idioms that convention replaces (`argv[1] === new URL(import.meta.url).pathname` and `` import.meta.url === `file://${argv[1]}` ``) both silently evaluate `false` when the repository checkout path contains a space, so a merge-blocking gate's `main()` never runs, the script prints nothing, and it exits `0`. `main_module.mjs` resolves both sides through `realpathSync` so a space, symlink, or relative `argv[1]` all still compare correctly, and it throws rather than returning a silent false when `process.argv[1]` is empty. `scripts/ci/verify_ci_script_contract.mjs` (landed in plan 232-03) is the gate that enforces this convention across every file in this directory -- see `## Phase 232` below.

A file guard-migrated in-place must also audit its own child `spawnSync`/dynamic-`import()` call sites that target another guard-migrated file: `NODE_TEST_CONTEXT` is inherited from the parent process by default, and node:test's recursion guard treats mere key PRESENCE (even an empty string) as "already inside a test run", silently skipping the nested invocation. A spawn that expects the child to run its real CLI (e.g. a deliberately-bad-args negative control expecting a non-zero exit) must delete (not blank) `NODE_TEST_CONTEXT` from the child's `env` first.

## Phase 232

Two new merge-blocking steps in `docs-contracts-shift-left` close plan 232-03's `D-32`/`D-34` invariants:

- **`CI baseline triad units and fixture contract (D-34)`** -- runs `node --test --test-reporter=tap` over `collect_ci_baseline.mjs`, `render_ci_baseline.mjs`, and `verify_ci_baseline.mjs` (all three now pass; two previously failed on any direct `node --test` invocation before this plan's guard migration), then `node scripts/ci/verify_ci_baseline.mjs --fixtures --require-required-job-set --expected-repository szTheory/accrue`. `--require-required-job-set` is the one strict flag on this verifier that is safe to combine with `--fixtures` without also supplying `--records`: it reads the live `ci.yml` directly.
- **`CI script contract (D-32)`** -- `node scripts/ci/verify_ci_script_contract.mjs`, the meta-verifier that enforces the module-boundary guard convention above and a non-vacuity contract across the whole `scripts/ci/*.mjs` cohort. Run: `node --test --test-reporter=tap scripts/ci/verify_ci_script_contract.mjs && node scripts/ci/verify_ci_script_contract.mjs --fixtures --expected-repository szTheory/accrue --require-guard-coverage --require-non-vacuity --require-cohort-floor && node scripts/ci/verify_ci_script_contract.mjs --repo . --expected-repository szTheory/accrue --require-guard-coverage --require-non-vacuity --require-cohort-floor`. Flags: `--fixtures` (hermetic self-test with synthetic conforming/vacuous/guard-less/failing files, no repo I/O), `--repo <path>` (defaults to cwd), `--expected-repository <owner/repo>` (required, compared against the repo's own `origin` remote URL), `--require-guard-coverage` (every cohort file imports `isMainModule` from `./main_module.mjs`, is a `*.test.mjs` file, or carries a one-line-reasoned entry in the file's committed `LIBRARY_MODULE_ALLOWLIST`), `--require-non-vacuity` (every cohort file exits 0 under `node --test --test-reporter=tap` and registers at least one TAP entry whose name is not the file's own path), `--require-cohort-floor` (the live `git ls-files 'scripts/ci/*.mjs'` count must not drop below a committed floor -- 41 at authoring time, re-measured live on every run, never trusted from a cached count -- so a short or empty glob can never be silently reported as a completeness pass). The real (non-`--fixtures`) `--repo .` invocation is the point: a fixtures-only wiring would only prove the verifier's own logic against synthetic inputs, repeating the exact D-16 "documented but never executed" defect this plan's window-dispositions work closed elsewhere.

## Phase 227 bounded critical-path measurement

Phase 227's bounded candidate cohort is terminally **kept**. The exact-three
repository-bound observations are recorded in the generated comparison report;
the candidate workflow remains active and the temporary candidate ref has been
removed. No command in this section authorizes a dispatch, rerun, replacement,
or remote ref operation.

```bash
node scripts/ci/verify_ci_critical_path.mjs --verify-live-actions \
  --evidence .planning/milestones/v1.61-phases/227-measured-critical-path-improvement/227-CI-CRITICAL-PATH.ndjson \
  --rendered .planning/milestones/v1.61-phases/227-measured-critical-path-improvement/227-CI-CRITICAL-PATH.md \
  --contract .planning/milestones/v1.61-phases/227-measured-critical-path-improvement/227-ci-contract.json \
  --expected-repository szTheory/accrue \
  --require-activation-evidence .planning/milestones/v1.61-phases/227-measured-critical-path-improvement/227-CANDIDATE-PREFLIGHT.json \
  --require-kept
```

Verify the generated report byte-for-byte and the current candidate workflow
state separately:

```bash
node scripts/ci/verify_ci_critical_path.mjs --render-evidence \
  --evidence .planning/milestones/v1.61-phases/227-measured-critical-path-improvement/227-CI-CRITICAL-PATH.ndjson \
  --rendered .planning/milestones/v1.61-phases/227-measured-critical-path-improvement/227-CI-CRITICAL-PATH.md \
  --contract .planning/milestones/v1.61-phases/227-measured-critical-path-improvement/227-ci-contract.json \
  --expected-repository szTheory/accrue

node scripts/ci/verify_ci_critical_path.mjs --verify-workflow \
  --workflow .github/workflows/ci.yml \
  --contract .planning/milestones/v1.61-phases/227-measured-critical-path-improvement/227-ci-contract.json \
  --expected-state candidate
```

The terminal report is a deterministic projection of the append-only, sanitized
ledger; its command above only verifies bytes and never edits the NDJSON source.
It retains the frozen 2,083-second baseline median, 2,602-second p95, 1,666-second
keep threshold, all three candidate observations, controls, exclusions,
reservation/consumption bindings, and literal provider separation. A green
workflow is not provider proof: the retained candidate provider state is
`non_run` because `run_live_stripe: false`.

If a formally authorized future supersession rejects this kept decision, apply
only the literal inverse recorded in the report (restore
`needs: [admin-drift-docs, docs-contracts-shift-left]`) and begin a separately
approved evidence process. This closed authority grants no self-service
rollback, rerun, replacement, dispatch, or ref creation.

This directory hosts merge-adjacent bash gates and host-app checks. Use it as the first stop when CI fails on documentation or VERIFY-01 contracts.

### Triage: Phase 225 required-lane incidents

- **Release webhook test-isolation signal:** run `cd accrue && mix test test/accrue/webhook/ingest_test.exs --warnings-as-errors`. The responsible source is `accrue/test/accrue/webhook/ingest_test.exs`; it must assert facts owned by its created webhook event rather than suite-global tables.
- **Admin page-flow budget signal:** run `bash scripts/ci/verify_phase192_admin_guardrails.sh`. The responsible source is `accrue_admin/e2e/admin-page-flow-phase191.spec.js`; it owns the bounded browser traversal, not CI retries or topology.

For classification, immutable Actions evidence links, current proof status, and the required/advisory distinction, see [Phase 225's causal index](../../.planning/milestones/v1.61-phases/225-required-lane-signal-repair/225-CI-INCIDENTS.md). Keep raw logs, reports, traces, screenshots, and payloads in Actions artifacts.

## v1.59 first-adopter release contract

Run one coordinated, credential-free release-contract check from the repository
root:

```bash
bash scripts/ci/verify_release_contract.sh
```

`docs-contracts-shift-left` owns this merge-blocking command. It first invokes
`verify_reference_scenario_contract.sh`, which owns the versioned fixture and
generated capability matrix, then checks the hand-authored adoption recipe,
App Review and privacy guide, scenario/runbook inventory, release notes, and
watchlist responsibilities. Do not copy generated support cells into a guide:
update the fixture and regenerate the matrix for exact facts; update guides and
runbooks only for explanation or procedure.

When it fails, fix the artifact named in the failure: the fixture or generated
matrix for exact-fact drift; the guide for public wording or App Review/privacy
content; `operator-runbooks.md` for a missing incident procedure or job/next
action copy; and `v1.59-WATCHLIST.md` for owner/reassessment drift. Keep the
fixture, generated matrix, linked scenario IDs, release guide, runbooks, notes,
and watchlist together in the same review whenever the v1.59 public contract
changes.

**After a push:** from the repo root, **`bash scripts/ci/watch_ci.sh`** waits on the latest GitHub Actions **CI** run for **`main`** (optional branch argument). Requires the **`gh`** CLI and auth (`gh auth login`).

## Executable acceptance ratchet (Phase 228+ strict enforcement)

Backend phases opt into the reusable zero-human policy with
`automation_contract: backend-zero-human` in plan frontmatter. Opted-in plans
must use automated task verification and may not contain checkpoints,
`<human-check>`, `why_human`, or `human_verification`. CI scans all opted-in
phases; complete Phase 228+ phases must also have reproducible executable-UAT
artifacts and no manual verification section.

Generate or refresh a phase artifact after its executable checks and verifier pass:

```bash
node scripts/ci/verify_executable_uat_contract.mjs --phase 218 --write
```

Use `--all-opted-in` to reproduce CI. `--all-since 218` remains available for
legacy milestone archaeology. Live provider checks are recurring automation,
not manual UAT.

## ADOPT gates (v1.7 adoption milestone)

Evidence for **ADOPT-01..06** is summarized in **`.planning/milestones/v1.7-ROADMAP.md`** / **`.planning/milestones/v1.7-REQUIREMENTS.md`** (milestone archives). Granular phase **`*-VERIFICATION.md`** ledgers for phases **32–36** live in **git history** (trees under `.planning/phases/` were pruned after **`phases.clear`** on **2026-04-23**).

| REQ-ID | Primary script(s) or artifact | Package ExUnit (if any) | Phase VERIFICATION owner |
|--------|-------------------------------|-------------------------|--------------------------|
| ADOPT-01 | `scripts/ci/verify_package_docs.sh` (root `README.md` proof path + merge-blocking labels); root `README.md` | `accrue/test/accrue/docs/package_docs_verifier_test.exs` (invokes verifier end-to-end) | `.planning/milestones/v1.7-ROADMAP.md` (Phases **32–33**) |
| ADOPT-02 | `scripts/ci/verify_verify01_readme_contract.sh`; `examples/accrue_host/README.md` (VERIFY-01 / Playwright / host-integration prose) | — (bash-only contract; runs in **`docs-contracts-shift-left`** CI job) | `.planning/milestones/v1.7-ROADMAP.md` |
| ADOPT-03 | `verify_package_docs.sh` pins on `accrue/guides/testing.md`, `accrue/guides/first_hour.md`, `guides/testing-live-stripe.md` | `package_docs_verifier_test.exs` | `.planning/milestones/v1.7-ROADMAP.md` |
| ADOPT-04 | `accrue/guides/first_hour.md` §4 + `upgrade.md#installer-rerun-behavior` anchor | `accrue/test/accrue/docs/first_hour_guide_test.exs` | `.planning/milestones/v1.7-ROADMAP.md` |
| ADOPT-05 | `verify_package_docs.sh` `require_fixed` / `require_regex` pins (First Hour, troubleshooting, host README, package READMEs) | `package_docs_verifier_test.exs` (fixture drift regressions) | `.planning/milestones/v1.7-ROADMAP.md` |
| ADOPT-06 | `.github/workflows/ci.yml` stable job-id header comments; `README.md` + `guides/testing-live-stripe.md` lane wording | `package_docs_verifier_test.exs` (workflow/contributor drift cases) | `.planning/milestones/v1.7-ROADMAP.md` |

## ORG gates (v1.8 org billing proof)

| REQ-ID | Primary script(s) or artifact | Package ExUnit (if any) | Phase VERIFICATION owner |
|--------|-------------------------------|-------------------------|--------------------------|
| ORG-09 | `scripts/ci/verify_adoption_proof_matrix.sh`; `examples/accrue_host/docs/adoption-proof-matrix.md` | `accrue/test/accrue/docs/organization_billing_guide_test.exs`; `accrue/test/accrue/docs/organization_billing_org09_matrix_test.exs` | `.planning/milestones/v1.8-ROADMAP.md` (Phase **39**) |

## INT gates (v1.16 integrator + proof continuity)

This table is **delta-maintained** for merge-blocking checks **touched by phases 59–61** on this milestone branch. The **normative** required-job set for every pull request remains **`.github/workflows/ci.yml`** plus **branch protection** — treat those as completeness SSOT, not this markdown registry alone.

Granular **`*-VERIFICATION.md`** for phases **59–61** live in **git history** (pruned from `.planning/phases/`); milestone narrative and requirements closure: **`.planning/milestones/v1.16-ROADMAP.md`**, **`.planning/milestones/v1.16-REQUIREMENTS.md`**.

| REQ-ID | Primary script(s) or artifact | Package ExUnit (if any) | Phase VERIFICATION owner |
|--------|-------------------------------|-------------------------|--------------------------|
| INT-06 | `accrue/guides/first_hour.md`; `examples/accrue_host/README.md`; `accrue/guides/quickstart.md`; `CONTRIBUTING.md` — scripts `verify_package_docs.sh`, `verify_v1_17_friction_research_contract.sh`, `verify_verify01_readme_contract.sh`, `verify_production_readiness_discoverability.sh`, `verify_adoption_proof_matrix.sh` | `accrue/test/accrue/docs/package_docs_verifier_test.exs` | `.planning/milestones/v1.16-ROADMAP.md` (Phase **59**) |
| INT-07 | `examples/accrue_host/docs/adoption-proof-matrix.md`; `examples/accrue_host/docs/evaluator-walkthrough-script.md` — scripts `verify_adoption_proof_matrix.sh` (add `verify_package_docs.sh` only when pins touch matrix paths) | `accrue/test/accrue/docs/organization_billing_org09_matrix_test.exs` when ORG-09 matrix literals change; else **—** | `.planning/milestones/v1.16-ROADMAP.md` (Phase **60**) |
| INT-08 | Root `README.md` merge-blocking proof path + cross-package pins — `verify_package_docs.sh`; VERIFY-01 host README depth — `verify_verify01_readme_contract.sh` | `accrue/test/accrue/docs/package_docs_verifier_test.exs` | `.planning/milestones/v1.16-ROADMAP.md` (Phase **61**) |
| INT-09 | Workspace **`@version`** vs **public Hex** honesty — `verify_package_docs.sh` enforces **`first_hour`**, **`accrue/README.md`**, **`accrue_admin/README.md`** pins; **`.planning/PROJECT.md`** / **`.planning/MILESTONES.md`** are **manual** mirrors (edit alongside intentional SemVer / milestone copy changes) | `accrue/test/accrue/docs/package_docs_verifier_test.exs` | `.planning/milestones/v1.16-ROADMAP.md` (Phase **61**) |
| INT-10 (planning SSOT) | `scripts/ci/verify_v1_17_friction_research_contract.sh` — **`.planning/research/v1.17-FRICTION-INVENTORY.md`**, **`v1.17-north-star.md`**, **`STATE.md` / `PROJECT.md` / `ROADMAP.md`** pointer anchors | `accrue/test/accrue/docs/v1_17_friction_research_contract_test.exs` | `.planning/milestones/v1.17-phases/62-friction-triage-north-star/62-VALIDATION.md` |
| INT-11 (v1.21 capsule parity) | Same-PR discipline for **First Hour** ↔ **host README** proof spine — see subsection **First Hour + host README capsule parity** below | — | `.planning/REQUIREMENTS.md` (**INT-11**); inventory row **`v1.17-P2-001`** |

### First Hour + host README capsule parity (**INT-11**)

When a PR edits **any** of:

- **`accrue/guides/first_hour.md`** — especially **§ How to enter this guide** (capsules **H** / **M** / **R**) or the ordered story that must stay aligned with the host demo, or
- **`examples/accrue_host/README.md`** — especially [**#proof-and-verification**](../../examples/accrue_host/README.md#proof-and-verification) and the numbered Fake-backed arc,

then **in the same PR** (unless it is a pure typo with zero semantic change):

1. Re-read the other file’s matching capsule / proof section and align command vocabulary, cross-links, and “Hex vs `main`” framing.
2. Run **`bash scripts/ci/verify_package_docs.sh`** when First Hour or package README pins move; run **`bash scripts/ci/verify_verify01_readme_contract.sh`** when host README VERIFY-01 depth changes.
3. If you intentionally change only one side, add a short PR note explaining why the other file does **not** need an edit (rare — reviewers should push back).

This checklist closes **`v1.17-P2-001`**-class drift risk (**P2** → **closed** in **`.planning/research/v1.17-FRICTION-INVENTORY.md`** with **v1.21** evidence).

### Support-contract mirror parity (Phase 119)

When a PR edits support wording for checkout, billing portal, Stripe, or
Braintree in any of:

- **`.planning/processor-support-matrix.md`** as the support SSOT,
- **`accrue/README.md`** or **`accrue/guides/first_hour.md`** as package-facing mirrors,
- **`examples/accrue_host/README.md`** or **`examples/accrue_host/docs/adoption-proof-matrix.md`** as proof/reference mirrors,

then update the same provider-honest wording in the **same PR** for:

- **`scripts/ci/verify_processor_support_matrix.sh`** when the SSOT literals move,
- **`scripts/ci/verify_package_docs.sh`** when package-doc or host README needles move,
- **`scripts/ci/verify_verify01_readme_contract.sh`** when host README proof wording changes,
- **`scripts/ci/verify_adoption_proof_matrix.sh`** when matrix wording changes.

Run the full support-contract bundle from the repo root before merging:

```bash
bash scripts/ci/verify_processor_support_matrix.sh && \
  bash scripts/ci/verify_package_docs.sh && \
  bash scripts/ci/verify_verify01_readme_contract.sh && \
  bash scripts/ci/verify_adoption_proof_matrix.sh
```

This rule exists so stale Stripe-only checkout or billing-portal wording
cannot drift back into package docs, host proof docs, or shift-left gates. For
Phase 119, the same-PR rule also applies to the official active-subscription-change
contract: `swap_plan/3` plus `preview_upcoming_invoice/2`, preview-before-commit
wording, `bounded first-party` / `testing/local-only` / `unsupported` labels,
and the explicit Braintree no-preview boundary.

### Support-contract bundle (Phase 119 closeout)

`docs-contracts-shift-left` is the merge-blocking CI home for the named
**support-contract bundle**. It pins the canonical support matrix plus the thin
mirrors for checkout, portal, and the promoted swap/preview contract. The exact
bundle membership is:

- `bash scripts/ci/verify_processor_support_matrix.sh` — canonical support SSOT in `.planning/processor-support-matrix.md`
- `bash scripts/ci/verify_package_docs.sh` — package-facing mirrors in `accrue/README.md`, `accrue/guides/first_hour.md`, `accrue/guides/testing.md`, and `guides/testing-live-stripe.md`
- `bash scripts/ci/verify_verify01_readme_contract.sh` — thin host README proof wording in `examples/accrue_host/README.md`
- `bash scripts/ci/verify_adoption_proof_matrix.sh` — thin host proof taxonomy in `examples/accrue_host/docs/adoption-proof-matrix.md`
- `bash scripts/ci/verify_stable_core_posture.sh` — stable-core posture alignment across public docs and planning mirrors

### Cadence identity and first-hour routes (Phase 258)

`bash scripts/ci/verify_verify01_readme_contract.sh` also binds the fictional Cadence name in the host source and visible home page to the root README, First Hour route map, and example-host entry guide. It protects the distinction between `/admin` (Accrue Admin), `/billing` (personal customer Portal), `/shared-billing` (optional context Portal), and `/app/billing` (workspace billing), as well as the Fake-vs-live evidence boundary.

The `docs-contracts-shift-left` workflow runs this Bash-only gate immediately after checkout, before Node setup, BEAM setup, and `mix deps.get`. That catches this class of documentation/source drift before toolchain installation. Passing runs still pay the remaining job setup cost; this placement improves failure feedback time, not successful-run duration.

Run the full bundle from the repo root when you touch support wording:

```bash
bash scripts/ci/verify_processor_support_matrix.sh && \
  bash scripts/ci/verify_package_docs.sh && \
  bash scripts/ci/verify_verify01_readme_contract.sh && \
  bash scripts/ci/verify_adoption_proof_matrix.sh && \
  bash scripts/ci/verify_stable_core_posture.sh
```

Surface-to-script map:

- If you edit `.planning/processor-support-matrix.md`, expect `verify_processor_support_matrix.sh` and job `docs-contracts-shift-left` to fail first.
- If you edit `accrue/README.md`, `accrue/guides/first_hour.md`, `accrue/guides/testing.md`, or `guides/testing-live-stripe.md`, expect `verify_package_docs.sh`.
- If you edit `examples/accrue_host/README.md`, expect `verify_verify01_readme_contract.sh` plus `verify_package_docs.sh` for shared structural pins.
- If you edit `examples/accrue_host/docs/adoption-proof-matrix.md`, expect `verify_adoption_proof_matrix.sh`.

### Local required-lane preflight

Before pushing a release-sensitive repair, run:

```bash
bash scripts/ci/verify_release_preflight.sh
```

It runs the deterministic docs-contract bundle plus local format, compile,
tests, Credo, Dialyzer, and ExDoc checks for `accrue` and `accrue_admin`, and
format, compile, and test checks for `accrue_portal`.
It does not replace GitHub's clean-host matrix, service-container, browser, or
artifact proof, so a fresh Actions run remains required for release evidence.

## PRS gates (v1.22 production path discoverability)

| REQ-ID | Primary script(s) or artifact | Package ExUnit (if any) | Phase VERIFICATION owner |
|--------|-------------------------------|-------------------------|--------------------------|
| PRS-01..03 | `scripts/ci/verify_production_readiness_discoverability.sh`; root **`README.md`**; **`accrue/README.md`**; **`accrue/guides/production-readiness.md`** §1–§10 headings | — (bash-only contract; runs in **`docs-contracts-shift-left`**) | `.planning/REQUIREMENTS.md` (**PRS-01..03**); **`.planning/ROADMAP.md`** Phase **74** |

**Co-update rule:** intentional edits to **`accrue/guides/production-readiness.md`** section titles **`### 1.`**–**`### 10.`**, or to the canonical link targets checked by the script, ship in the **same PR** as **`verify_production_readiness_discoverability.sh`** and any **root / `accrue` README** link text required to stay discoverable.

### Triage: verify_production_readiness_discoverability.sh

- **`verify_production_readiness_discoverability:`** (stderr prefix on failure) — treat as **PRS-01..03**: missing root or package README links to **`production-readiness.md`**, or missing **`### 1.`**–**`### 10.`** / intro heading in the guide. Fix docs first; only relax needles after an intentional checklist renumbering milestone.

### Triage: verify_v1_17_friction_research_contract.sh

- **`verify_v1_17_friction_research_contract:`** (stderr prefix on failure) — treat as **INT-10 / FRG-01..03** planning SSOT: inventory table shape (**five** rows: two **P0**, two **P1**, one **P2**; two P0 with **INT-10** + **→63**), backlog anchors (**INT-10** / **BIL-03** / **ADM-12**), no **`*(example)*`**, no ambiguous **`v1.17-P0-`** substring, **STATE**/**PROJECT** links, **S1**/**S5** rows in north star, **ROADMAP** FRG-03 slice links, plus **UAT-04** binary gate that **`.planning/milestones/v1.17-REQUIREMENTS.md`** exists (historical v1.17 requirements archive). Fix **`.planning/research/*.md`** first; only relax needles after an intentional milestone edit.

### Triage: verify_release_notes_contract.sh

- **`verify_release_notes_contract:`** (stderr prefix on failure) — treat as the plain-language release-notes freshness gate for `accrue/guides/release-notes.md`.
- The script requires the current lockstep package version from `accrue/mix.exs`, `accrue_admin/mix.exs`, and `accrue_portal/mix.exs` to appear in release-notes headings for both `accrue` and `accrue_admin`.
- If this fails during a release, update `accrue/guides/release-notes.md` in the same PR as the version bump so HexDocs does not stall on an older story while changelogs and package versions advance.

### Triage: verify_stable_core_posture.sh

- **`verify_stable_core_posture:`** (stderr prefix on failure) is the dedicated stable-core posture gate for POS-01..03.
- Expected anchor categories:
  - canonical posture surfaces (`README.md`, `accrue/README.md`, `maturity-and-maintenance.md`, `jobs_to_be_done.md`, `release-notes.md`),
  - maintainer mirrors (`.planning/PROJECT.md`, active `.planning/REQUIREMENTS.md` when present, otherwise the current archived milestone requirements from `.planning/STATE.md`, `.planning/processor-support-matrix.md`, adoption-proof matrix),
  - thin package/proof mirrors (`first_hour.md`, `accrue_admin/README.md`, `accrue_portal/README.md`, `examples/accrue_host/README.md`).
- Negative guards block retired public posture terms: `feature freeze`, `no new features ever`, and `maintenance only`.
- If this gate fails, update canonical public guides first and keep package/proof mirrors thin. Do not create a second support matrix or move policy authority away from public guides.

## BAK/PAU gates (v1.48 backlog anchor closure + pause rule)

| REQ-ID | Primary script(s) or artifact | Package ExUnit (if any) | Phase VERIFICATION owner |
|--------|-------------------------------|-------------------------|--------------------------|
| BAK-01 | `scripts/ci/verify_roadmap_hygiene.sh`; `.planning/ROADMAP.md` historical anchors and deferred ledger | — | `.planning/phases/161-backlog-anchor-closure-pause-rule/161-01-SUMMARY.md` |
| BAK-02 | `scripts/ci/verify_roadmap_hygiene.sh`; `.planning/ROADMAP.md`; `.planning/STATE.md` | — | `.planning/phases/161-backlog-anchor-closure-pause-rule/161-01-SUMMARY.md` |
| PAU-01 | `scripts/ci/verify_roadmap_hygiene.sh`; `.planning/PROJECT.md`; `.planning/ROADMAP.md`; `.planning/STATE.md` | — | `.planning/phases/161-backlog-anchor-closure-pause-rule/161-01-SUMMARY.md` |

### Triage: verify_roadmap_hygiene.sh

- **`verify_roadmap_hygiene:`** (stderr prefix on failure) is the dedicated roadmap hygiene gate for BAK-01, BAK-02, and PAU-01.
- Expected governed surfaces: `.planning/PROJECT.md` owns the canonical pause rule, `.planning/ROADMAP.md` owns the historical-anchor and dormant/deferred ledger, and `.planning/STATE.md` mirrors session-continuity deferred rows.
- Fix failures in the canonical surface first, then update mirrors. Do not loosen verifier needles unless an intentional planning-doctrine change moves the source of truth.

### Triage: verify_adoption_proof_matrix.sh

- **`verify_adoption_proof_matrix:`** (stderr prefix on failure) — treat as **ORG-09**: missing ORG-09 headings, primary/recipe lane markers, `phx.gen.auth` / `use Accrue.Billable` / `non-Sigra` literals, **ORG-05** / **ORG-06** / **ORG-07** / **ORG-08** rows, Layer C script names (including **`verify_core_admin_invoice_verify_ids.sh`**), or the self-referential script path in `adoption-proof-matrix.md`. Fix the matrix doc first; only change needles in the script after an intentional taxonomy edit.
- **SSOT:** the adoption proof matrix lives at **`examples/accrue_host/docs/adoption-proof-matrix.md`** — click-through from here: [**adoption-proof-matrix.md**](../../examples/accrue_host/docs/adoption-proof-matrix.md).
- **CI job:** this gate runs under GitHub Actions job id **`docs-contracts-shift-left`** (see `.github/workflows/ci.yml`).
- **Co-update rule:** any intentional change to adoption-proof matrix taxonomy, archetype labels, or row-level text that affects verifier needles **must** ship in the **same PR / commit** as edits to **`scripts/ci/verify_adoption_proof_matrix.sh`** and to **any ExUnit file that embeds matrix literals** — today that thin harness is **`accrue/test/accrue/docs/organization_billing_org09_matrix_test.exs`** (shell-out only; it does not duplicate bash needles). **`verify_adoption_proof_matrix.sh`** remains the **canonical substring list** for this contract.

### Triage: verify_docker_dx_contract.sh

- **`verify_docker_dx_contract:`** (stderr prefix on failure) — treat as the `examples/accrue_host` Docker DX contract: stable `http://accrue.localhost/admin`, shared Traefik `dev_proxy`, external `proxy` network, DNS-safe `INSTANCE`, loopback-only ephemeral fallback ports, no default DB host port, native Apple Silicon boot, path-dep volume shadows, and warm-cache asset markers.
- Fix the canonical surfaces first: `examples/accrue_host/Makefile`, `docker-compose.yml`, `docker-compose.override.yml.example`, `bin/dev-entrypoint.sh`, `bin/dev-banner.sh`, `README.md`, and `docs/docker-dx.md`. Only relax verifier needles when the Docker contract intentionally changes.
- The script renders Compose config for the default instance and `INSTANCE=accrue-foo`; it does not start containers. Live Docker route/boot proof still belongs in host UAT or a local smoke note.

### Triage: host-integration / `accrue_host_uat.sh`

Failures on **`host-integration`** start from **`bash scripts/ci/accrue_host_uat.sh`**, which runs **`mix verify.full`** inside **`examples/accrue_host`**.

- **`[host-integration] phase=bounded_mix_tests`** — bounded ExUnit slice (`mix verify`-style subset).
- **`[host-integration] phase=full_mix_tests`** — full **`mix test`** for the host app.
- **`[host-integration] phase=dev_boot_smoke`** — bounded **`mix phx.server`** boot check.
- **`[host-integration] phase=browser_playwright`** — headless Playwright gate.

Normative VERIFY-01 detail lives in the host README: [**Proof and verification**](../../examples/accrue_host/README.md#proof-and-verification).

## When package docs verification fails

Stderr lines from `verify_package_docs.sh` are prefixed with `[verify_package_docs]` so log scrapers and humans can tell this gate apart from other scripts. Use the triage bullets below to map the failing file or substring back to the ADOPT row before editing unrelated docs.

### Triage: verify_package_docs.sh

- `ADOPT-01` — failures mentioning root `README.md`, `## Proof path (VERIFY-01)`, `proof-and-verification`, or PR merge-blocking / `host-integration` wording in the root README pair.
- `ADOPT-02` — failures on `examples/accrue_host/README.md` sections (`## Proof and verification`, `### Verification modes`, VERIFY-01 markers); also run `bash scripts/ci/verify_verify01_readme_contract.sh` because VERIFY-01 depth is split across that script.
- `ADOPT-03` — failures on `accrue/guides/testing.md`, `accrue/guides/first_hour.md`, or `guides/testing-live-stripe.md` missing the merge-blocking one-liner / advisory lane text enforced by `require_fixed`.
- `ADOPT-04` — failures on `accrue/guides/first_hour.md` missing `upgrade.md#installer-rerun-behavior` or First Hour structure pins.
- `ADOPT-05` — failures on `accrue/guides/troubleshooting.md` (`mix accrue.install --check`), RELEASING/provider-parity phrasing, or other `require_fixed` clusters added in Phase 33.
- `ADOPT-06` — failures involving `.github/workflows/ci.yml` (not directly read here but referenced by docs), `CONTRIBUTING.md` UAT wording, or `guides/testing-live-stripe.md` / `RELEASING.md` keys such as `STRIPE_TEST_SECRET_KEY` / `release-gate` / `retain-on-failure`.

## REL gates (v1.48 linked release readiness + publish proof)

| REQ-ID | Primary script(s) or artifact | Package ExUnit (if any) | Phase VERIFICATION owner |
|--------|-------------------------------|-------------------------|--------------------------|
| REL-01 | `scripts/ci/verify_release_pr_scope.sh`; `scripts/ci/verify_release_manifest_alignment.sh`; `.planning/phases/159-linked-release-readiness-publish-proof/159-VERIFICATION.md` (`PR_NUMBER`, `TARGET_VERSION`) | — | `.planning/phases/159-linked-release-readiness-publish-proof/159-VERIFICATION.md` |
| REL-02 | `scripts/ci/verify_release_manifest_alignment.sh`; deterministic CI bundle evidence rows in `.planning/phases/159-linked-release-readiness-publish-proof/159-VERIFICATION.md` | — | `.planning/phases/159-linked-release-readiness-publish-proof/159-VERIFICATION.md` |
| REL-03 | `scripts/ci/capture_linked_release_proof.sh`; `scripts/ci/accrue_host_hex_smoke.sh`; `.github/workflows/release-please.yml`; `.planning/phases/159-linked-release-readiness-publish-proof/159-VERIFICATION.md` (`RUN_ID`) | — | `.planning/phases/159-linked-release-readiness-publish-proof/159-VERIFICATION.md` |

## POS gates (v1.48 stable-core public positioning)

| REQ-ID | Primary script(s) or artifact | Package ExUnit (if any) | Phase VERIFICATION owner |
|--------|-------------------------------|-------------------------|--------------------------|
| POS-01 | `scripts/ci/verify_stable_core_posture.sh`; root `README.md`; `accrue/README.md`; `accrue/guides/maturity-and-maintenance.md`; `accrue/guides/jobs_to_be_done.md` | — | `.planning/phases/160-stable-core-public-positioning/160-03-SUMMARY.md` |
| POS-02 | `scripts/ci/verify_stable_core_posture.sh`; `accrue/guides/first_hour.md`; `accrue_admin/README.md`; `accrue_portal/README.md`; `examples/accrue_host/README.md` | — | `.planning/phases/160-stable-core-public-positioning/160-03-SUMMARY.md` |
| POS-03 | `scripts/ci/verify_stable_core_posture.sh`; `scripts/ci/verify_release_notes_contract.sh`; `accrue/guides/release-notes.md`; `.planning/processor-support-matrix.md`; `examples/accrue_host/docs/adoption-proof-matrix.md` | — | `.planning/phases/160-stable-core-public-positioning/160-03-SUMMARY.md` |

### Triage: verify_release_pr_scope.sh

- `verify_release_pr_scope:` failures mean the live Release Please PR does not satisfy the locked three-package contract. The PR must update `.release-please-manifest.json`, all three package `mix.exs` files, and all three package `CHANGELOG.md` files before merge.
- Use `bash scripts/ci/verify_release_pr_scope.sh --pr <number-or-url> [--version <x.y.z>]` before merge. A passing result is the REL-01 pre-merge gate.
- Record the passing identifier pair in `.planning/phases/159-linked-release-readiness-publish-proof/159-VERIFICATION.md` as `PR_NUMBER:` and `TARGET_VERSION:` and stop using “latest release PR” shortcuts after that.
- If the Release Please PR is stale or empty (no release commit, or no changed files), close it, delete the remote `release-please--branches--main` branch, and dispatch Release Please; with no open release PR it creates a fresh one from `main`. Only then apply the portal repair on the regenerated branch. Automation never rewrites the release branch.
- If a merged release PR that tagged nothing is still labelled `autorelease: pending`, release-please will not open a new release PR: remove the label before the next release PR merges. Do not run `github-release` to clear it; that would tag the wrong commit.
- If Release Please leaves `accrue_portal` behind while `accrue` and `accrue_admin` advance together, run `bash scripts/ci/repair_linked_release_pr.sh --version <x.y.z>` on the checked-out release branch and push the repaired branch before merge.

### Triage: verify_release_branch_repair_safety.sh

- Guards `.github/workflows/release-please.yml` (Phase 251, PR #50): no forced `git push` (`--force`, `--force-with-lease`, `-f`, `+refspec`), no `git checkout -B "$release_branch" "$expected_base"` reset, the `release-pr-wedge-check` job's `--state merged --label 'autorelease: pending'` query with `exit 1` in its own job that no `needs:` names, and the `verify_release_pr_scope.sh --pr` canary. Comment lines are ignored.
- `--self-test` controls: control A (the verbatim db1b6d85 stale-base block fails), control B (a hermetic bare-origin git fixture where the legacy algorithm leaves `main...release` with 0 changed files, reproducing PR #50), the positive fixed algorithm (all 7 release files kept), and missing-detector, comment, placement (detector in a `needs:` list or inside the `release` job), missing-canary and forced-push-shape fixtures.
- Wired merge-blocking in the `release-manifest-ssot` job of `ci.yml` as `--self-test` then `--repo .`.

### Triage: verify_release_changelog_curated.sh

- Phase 251 SC1: the `## [<V>]` section of `accrue`, `accrue_admin` and `accrue_portal` `CHANGELOG.md` (V = `.release-please-manifest.json` `accrue`, or `--version`) must be curated, adopter-readable notes. Only that section is read, up to the next `## [` heading. It fails when the section is missing or empty, or when any line is a raw Release Please form: a phase-scoped bullet (`* **233-05:**`, `* **quick-261008-lbv:**`, `* **247-post-review:**`), a `feat(233` / `fix(233` subject, or a raw `([abc1234](https://github.com/<owner>/<repo>/commit/<sha>))` link. It prints `<pkg>: <n> raw line(s)` per package.
- Versions below `CURATED_FROM=1.7.0` print `grandfathered (released before the curated-notes rule)` and exit 0: released sections are history and are never rewritten.
- Remedy on a release PR: replace the generated bullets in each package's new section with curated `### Release highlights` / `### Notes` prose (no phase scopes, no commit links) on the release branch.
- `--self-test` controls (mktemp fixtures): raw bullet, suffixed scopes, conventional line, hash-link-only bullet, missing section and empty section FAIL; a curated section and a curated 1.7.0 above a raw 1.6.0 PASS; manifest 1.7.0 is enforced; a raw 1.6.0 under 1.6.0 is grandfathered. Real-data positive control: the uncurated 963ad2cd candidate fails all three packages (18, 168 and 41 raw lines).
- Wired merge-blocking in the `docs-contracts-shift-left` job of `ci.yml` as `--self-test` then the live run, directly after `Release notes freshness contract`.

### Triage: capture_linked_release_proof.sh

- `capture_linked_release_proof:` failures mean the shipped linked release is not publicly proven yet. The script requires one exact PR number, one exact `TARGET_VERSION`, and one exact Release Please `RUN_ID`.
- Use `bash scripts/ci/capture_linked_release_proof.sh --version <x.y.z> --run-id <id> --pr <number-or-url> --output .planning/phases/159-linked-release-readiness-publish-proof/159-VERIFICATION.md` after merge and after the Release Please workflow finishes.
- The ledger is append-only: the script records workflow ordering, git tags, GitHub release URLs, and Hex API truth for `accrue`, `accrue_admin`, and `accrue_portal`.
- The current proof chain is `verify_release_manifest_alignment.sh` -> `capture_linked_release_proof.sh` -> `accrue_host_hex_smoke.sh`, with all outcomes recorded in the Phase 159 ledger.
- If partial publish or post-publish verification fails, do not immediately retry, revert, or retire. Instead, use the structured recovery append path to record the failure in `159-VERIFICATION.md` before taking corrective action. See `.planning/phases/162-close-gap-rel-01-rel-03-linked-release-proof/162-VERIFICATION.md` for a non-authoritative index of this recovery flow.

## PII guard: `verify_no_home_paths.sh` + `.githooks/pre-commit`

`scripts/ci/verify_no_home_paths.sh` fails when tracked or staged content embeds
an absolute home directory (`/Users/<x>`, `/home/<x>`) whose user segment is not
a generic placeholder. It runs merge-blocking in `docs-contracts-shift-left` as
`--self-test` (fixture-driven positive and negative controls) then `--repo`.

`.githooks/pre-commit` runs the same check against the index, plus a
runtime-only check for the committing machine's own `$HOME`, plus the
`sensitive-token-census` ratchet. Enable it once per clone:

```bash
git config core.hooksPath .githooks
```

The hook is local and bypassable with `--no-verify`; the CI lane is the
enforcing gate.

**Design constraint — these files must never name what they guard.** A guard
that spells out the username or adopter token it blocks re-introduces exactly
the string being scrubbed, in a file that ships. So:

- the committing machine's username is derived at runtime from `$HOME` and is
  never written to disk;
- home paths are matched as a **class** against a placeholder allowlist, never
  by naming a person;
- the retired adopter token lives only in
  `.planning/hygiene/sensitive-token-census.json`, bracket-escaped
  (`a[d]opter-app`) and sha256-pinned, with `--require-no-cleartext` asserting
  the census itself never spells it out;
- offending values are redacted (`/Users/<redacted>`) in all guard output.

Adding a placeholder to the allowlist is a one-line edit to `ALLOWED_USERS`;
prefer that over weakening the pattern.

## CI efficiency contract (quick task 261025-vdn)

| Script | What it answers | Command |
| --- | --- | --- |
| `verify_ci_efficiency_contract.mjs` | Whether `ci.yml` and `accrue_admin_browser.yml` keep the efficiency shape without weakening a gate: workflow concurrency cancels only `pull_request` runs and gives every other event a `run_id`-unique group, `MIX_OS_DEPS_COMPILE_PARTITION_COUNT: 4` is set workflow-wide and never overridden, every job has `timeout-minutes` in [10, 60], and every third-party `uses:` in every `.github/workflows/*.yml` file is pinned to a 40-hex commit SHA with a `# vX.Y.Z` comment, and release-gate `mix docs` plus every doc/-consuming step runs only in the `sigra=off`/`opentelemetry=off` cells (Floor and Primary), and every third-party `_build` cache (release-gate x3 projects, playwright-e2e shard trees) is split restore/save, pruned right after restore, saved right after a `--warnings-as-errors` compile, and keyed on runner.os, OTP, Elixir, MIX_ENV, mix.lock and config | `node --test --test-reporter=tap scripts/ci/verify_ci_efficiency_contract.mjs && node scripts/ci/verify_ci_efficiency_contract.mjs --fixtures && node scripts/ci/verify_ci_efficiency_contract.mjs --repo .` |
| `prune_first_party_build.sh` | Deletes the first-party app dirs (`accrue`, `accrue_admin`, `accrue_portal`, `accrue_host`, `sigra`) from a restored `_build/<env>` so they always compile fresh; a cache miss is a no-op | `bash scripts/ci/prune_first_party_build.sh --self-test` (positive case, missing-dir case, and a negative control that empties the prune list) |

When reviewing an active or completed CI run, check its measured critical path and repeated setup, waits, dependency work, and cache/artifact reuse for low-risk iteration savings. Keep required checks and coverage intact; make changes only when evidence supports them. The [shift-left verification and CI/CD policy](../../.planning/notes/2026-11-04-shift-left-verification-and-ci-efficiency.md) is the durable default.
