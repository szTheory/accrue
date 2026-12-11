---
id: SEED-261209-ci1
status: dormant
planted: 2026-12-09
planted_during: v1.74 Phase 275 (exact candidate gates), driving PR #59 through hosted CI
trigger_when: the next milestone touches CI, release gates, or candidate integration; or any release candidate needs more than one hosted CI round to go green; or CI wall-clock or runner cost becomes a complaint
scope: Medium. One phase of workflow reordering and aggregation, plus one small phase of diagnostics and a local preflight script
audit_acknowledged:
  milestone: v1.74
  at: 2026-12-10
  status: dormant
---

# CI that fails fast and shows every failure in one round

Getting PR #59 green took repeated hosted rounds. Each round fixed the failures it showed and then exposed the next layer, because most failures hid the jobs and steps behind them. These are the causes, with the evidence from the 2026-12-09 session. They are ordered by how much feedback time each one would have saved.

## Why This Matters

A hosted round costs 25 to 60 minutes. Most of the rounds on PR #59 were avoidable, because the answer was already knowable from committed files or from a short local command.

1. **One failure hides everything behind it.**
   - Host integration, the Playwright E2E shards, Docker smoke, Admin drift and docs, and the ratchet self-tests all `needs: release-gate`. A single failing step in any release-gate cell skips all of them.
   - Inside the release gate, steps run serially: accrue test, then admin test, then admin dialyzer, then portal. Admin dialyzer sat last, so its failures were invisible until everything before it passed.
   - Direction: add a fast independent static lane (format, compile, credo, dialyzer, docs, hex audit) that does not wait on tests. Let the downstream jobs run on their own prerequisites instead of on the whole release gate.
2. **Cheap deterministic checks run after the slow ones.**
   - The visual baseline identity manifest check compares recorded hashes with committed files, and it takes seconds. It runs after the roughly 20-minute `npm run e2e` step, so a stale manifest was found only after the full browser run.
   - `recompose_storybook_css.mjs --check`, the baseline-set guard, and the committed asset freshness check have the same shape.
   - Direction: run every check that depends only on committed bytes before any browser or database job.
3. **The failure reason is swallowed.**
   - The D-32 contract (`verify_ci_script_contract.mjs`) reports `vacuous or failing under node --test: <script> (exit 1)` and nothing else. It gives each script a 150-second budget.
   - `phase254_selection.test.mjs` shells out to `MIX_ENV=test mix run`, so a cold dependency build can use the budget. That cost two hosted rounds and a job rerun to diagnose.
   - Direction: print the tail of stdout and stderr for the failing script and say whether it timed out. Precompile before the contract, which is what the Docs job now does.
4. **The same static analysis runs in every matrix cell.**
   - Admin dialyzer failed identically in three release-gate cells plus the advisory cell. Credo, docs, and hex audit are not Elixir-version dependent in the same way.
   - Direction: run static analysis once on the primary cell and keep the matrix for tests and the compatibility floor. Measure the saved runner minutes before changing it.
5. **Local runs did not reproduce hosted behavior.** Four separate gaps hid hosted failures from local runs:
   - A warm `_build` hides test-file compile warnings, so `mix test --warnings-as-errors` aborted hosted with `963 tests, 0 failures`. My local runs grepped the failure count and never checked the exit code.
   - A shared default test database partition held stray rows. Eight tests failed locally but not hosted.
   - A single-branch clone lacks `origin/main` and the installs the Docs job performs.
   - dialyxir 1.4.7 crashes on the OTP 28 `opaque_compare` warning type, so the real findings were hidden behind a stack trace.
   - Direction: add one `scripts/ci/local_preflight.sh` that clones the committed HEAD single-branch, installs as CI does, runs the cheap gates with exit codes checked, and prints a pass/fail table. Phase 275 already produced an `act` preflight document, and this should build on it. Also check whether a newer dialyxir handles `opaque_compare`.
6. **A skipped job reads as satisfied.** `main` has no branch protection, and the Browser UAT workflow is path-filtered. This was recorded before as the masked-gates lesson.
   - Direction: add one aggregator job (`ci-complete`, `if: always()`, `needs` every gate) that fails when any expected job is skipped, cancelled, or absent. Make it the single required check. This is the same census the Phase 275 plan already calls for.
7. **Baselines go stale without a signal.** The visual manifest fails whenever the admin CSS changes without a Linux re-mint, and the remedy (a `workflow_dispatch` run, then download the artifact and commit it) is documented only in the workflow file.
   - Direction: make the manifest check print the exact remedy and the inputs, and run it in the cheap static lane so the author learns on the first push.
8. **Never-integrated work compounds.** PR #59 carried hundreds of commits that had never run in CI. About 109 stale Playwright specs, more than 20 stale ExUnit tests, and several dead-code and type findings all landed in one pile. The cheapest fix is cadence: run full CI on the milestone branch at each phase close, not once at release time. See also the existing `project_ci_scope_scan_v1_67` finding.

## When to Surface

**Trigger:** the next milestone touches CI, release gates, or candidate integration; a release candidate takes more than one hosted round to go green; or CI wall-clock or runner cost becomes a complaint.

If milestone scope is chosen by hand, offer this seed whenever a milestone includes a release or integration phase.

## Scope Estimate

**Medium.** Suggested split:

- **Phase A, workflow reordering.** Static lane, pre-browser deterministic checks, matrix de-duplication, `ci-complete` aggregator. Needs a measurement pass first (job times and failure rates from the last ~20 runs), so the reordering is driven by data and not by this one session.
- **Phase B, diagnostics and preflight.** D-32 failure output, `local_preflight.sh`, manifest remedy text, dialyxir check. Small and low-risk.

Constraint: editing `ci.yml` changes files that digest-pinned evidence covers (`covered_files`, the Phase 252 CI contract tests, the project ownership test). Run `verify_phase252_ci_contract.test.mjs`, the D-32 contract, and `verify_artifact_fixed_point.mjs` after any workflow edit, and re-mint digests with the module's own functions.

## Breadcrumbs

- `.github/workflows/ci.yml`: `release-gate` steps and `needs:` graph; the Docs job "Install admin cohort dependencies (D-32 cohort)" step
- `.github/workflows/accrue_admin_browser.yml`: step order (Run browser UAT, then Check visual baseline identity manifest, then Phase 211 visual regression gate) and the `workflow_dispatch` mint inputs
- `scripts/ci/verify_ci_script_contract.mjs`: 150s per-script timeout and the summary-only failure line
- `scripts/ci/phase254_visual_manifest.mjs`: `check` and `build`
- `scripts/ci/verify_artifact_fixed_point.mjs`: `computeDigest` and `scanArtifact` for re-minting
- `.planning/milestones/v1.74-phases/275-exact-candidate-gates-and-blocker-closure/275-ACT-LOCAL-PREFLIGHT.md`: existing local act preflight
- `.planning/milestones/v1.74-phases/275-exact-candidate-gates-and-blocker-closure/275-DBB8-HOSTED-FAILURES.md`: the failure table that motivated this seed
- Memory notes: masked CI gates lesson, CI scope scan for v1.67, shift-left guard suite

## Notes

Captured from evidence in one session (2026-12-09). The durations and the redundancy claims in items 1 and 4 come from three hosted rounds on one PR, so confirm them against a wider sample before restructuring the workflows.

### Addendum (2026-12-10): unrelated flakes seen on `main`

While driving the 1.8.0 release, three CI flakes appeared on `main` that are unrelated to the changes under test. Each passed on a plain re-run. None has a root cause.

- Phase 200 deterministic guardrails, `phase253-compositions-browser` lane.
- Release gate, `opentelemetry=on` cell, "Accrue portal test" step.
- Floor Release gate, "Accrue admin test" step.

They support item 6 (a green re-run must not be read as proof the gate is healthy) and the case for the measurement pass in Phase A. Rate them against the wider sample before treating any of them as noise.

The six tests that default hosted CI skips are tracked separately in `SEED-261210-wpy-periodic-run-of-six-candidate-tests.md`.

### Addendum (2026-12-10): the archive sweep has a blind spot for root planning documents

Closing v1.74 failed hosted CI because `scripts/ci/verify_phase253_compositions.mjs` hashed `.planning/REQUIREMENTS.md` as a required source, and `/gsd-complete-milestone` deletes that file. The Phase 200 job failed on both attempts, in the db-free `phase253-manifest-contract` lane, which is how a deterministic failure is told apart from the flakes above.

`scripts/ci/verify_phase230_archive_invariants.mjs` only matches `.planning/phases/<slug>` literals. Root planning documents that a milestone close removes or rewrites, such as `.planning/REQUIREMENTS.md`, are outside what it checks. Three readers have each been fixed by hand so far: `verify_completion_evidence.mjs`, `verify_stable_core_posture.sh` and the Phase 253 aggregate. A durable fix adds a root-document class to the sweep, with a shared definition of an archive-aware read (content reads fall back to the newest `milestones/v*-REQUIREMENTS.md`; absence assertions must not) and a known-positive control. The sweep should enumerate every such site in one pass instead of leaving them to be found one red CI run at a time.

### Addendum (2026-12-11): a BEAM segfault in the test steps, seen on `main` after the v1.74 merge

CI on the `v1.74` archive merge (`81bf780ac`) was red for a reason unrelated to the change, then green on the third attempt without any edit.

- Attempt 1: Floor Release gate (Elixir 1.19.0, OTP 28.0, `sigra=off`) sat in "Accrue test" for 45 minutes and was cancelled. A normal run takes about 10.
- Attempt 2: the same cell failed in "Accrue portal test" with `Segmentation fault (core dumped) mix test --warnings-as-errors`, exit code 139, mid-way through a database query log. There was no Erlang crash dump and no assertion output, so the VM itself died.
- Attempt 3: everything passed.

The annotation sweep went red only because it correctly reports a failed release-facing job (exit code 139 annotation), so it is not a separate defect.

Together with the earlier "Accrue portal test" failures on 2026-12-10 (the advisory `sigra=on` cell, and again on PR #63), the Portal test step has now failed intermittently on at least three runs in two days across different cells. Treat it as a real intermittent VM crash, not noise, and do not read a green re-run as proof it is gone (item 6).

A fourth occurrence came on PR #64, a docs-only change that touched no code: the Primary dev target cell (Elixir 1.19.5, OTP 28.0, `sigra=off`) died in "Accrue portal test" with the same `Segmentation fault (core dumped) mix test --warnings-as-errors`, about 20 seconds into the Portal suite, while an `AddPaymentMethodLive` request was being served. The preceding 963-test admin run and the 2102-test core run in the same job passed, so the crash is specific to the Portal suite and is not tied to the Floor cell or to one Elixir version. Every cell pins OTP exactly `28.0`, the first release of the 28 line; that is a hypothesis worth testing, not a finding.

Suggested first steps, none attempted yet: record the OTP patch level and any NIF in play (the Portal suite loads the PDF and email render paths) on each crash; look for a pattern in which cell and which test file was running; try `ERL_CRASH_DUMP` plus an `ulimit -c` core upload on failure so the next occurrence leaves evidence; and compare against OTP 28.0 versus a later 28.x on the Floor cell.

### Addendum (2026-12-11): a motion-probe flake in the Phase 253 browser lane, and what an OTP experiment would cost

**Motion probe.** The Phase 200 job's `phase253-compositions-browser` lane failed once on PR #64 (a seed-only change) with 160 of 161 cells passing. The failing cell was `review_cancel_now` at 1280px in dark mode: "1 undispositioned accessibility observation(s), first: violation probe-motion-no-preference at [data-ax-overlay-shell][data-presentation=drawer] (entering) (drawer has no enter transition under no-preference)". It passed on a plain re-run, and the same lane flaked on `main` on 2026-12-10. A probe that samples a drawer mid-transition can miss its window on a loaded runner, so the first thing to check is whether the probe waits for the transition to start before sampling, rather than reading a snapshot. It is not evidence of a broken drawer.

**Sizing the OTP experiment for the Portal segfault.** The suggestion above (try a later OTP 28.x) is bigger than it looks, so it is recorded here instead of being done as a drive-by:

- `otp-version: '28.0'` is pinned in about a dozen jobs in `.github/workflows/ci.yml`, plus `accrue_host_uat.yml` and `accrue_admin_assets.yml`.
- The Primary cell's build cache (`release-gate-otp28.0-elixir1.19.5`) is shared by the browser, e2e and host jobs, and `scripts/ci/verify_ci_efficiency_contract.mjs` requires their OTP version to match that cell. Bumping only the Primary cells would break the cache sharing, so a real experiment moves every consumer together.
- Job names embed the OTP version and are enumerated in `scripts/ci/verify_ci_baseline.mjs`; `verify_phase192_ci_contract.sh` also asserts the pin.
- The Phase 200 job already runs OTP 28.1 (Hex 2.4.2 cannot run `mix hex.build` on 28.0), and the segfaults have all been in the Release gate matrix, so that job is not evidence either way.
- Floor should stay on 28.0 because it is the minimum-supported cell.

A cheaper first step is to make the next crash leave evidence before changing any version: on failure of the Portal test step, capture the kernel core or a native backtrace so the faulting native library is known. That is additive and does not touch the cache contract.

### Addendum (2026-12-11): the first captured Portal crash

The native crash capture (`scripts/ci/native_crash_capture.sh`) caught its first real crash on its own PR: the Floor Release gate (Elixir 1.19.0, OTP 28.0) segfaulted in "Accrue portal test", about 20 seconds into the Portal suite after the admin (963) and core (2102) suites in the same job had passed. The report step ran and printed:

- The core came from `beam.smp` of `erts-16.0.3` (an OTP 28.0.x build), a 443 MB core. The faulting thread was a normal scheduler thread, `erts_sched_3`.
- Frame #0 is an unsymbolized address inside the VM binary and frame #1 is a null return address, so the stack could not be walked. The mapping notes also mention `/memfd:vmem`, which is the BEAM's JIT code memory.
- Native libraries loaded in the crashing VM: `crypto.so`, `crypto_callback.so`, `asn1rt_nif.so`, OpenSSL's `libcrypto` and `legacy.so`, and one non-OTP NIF, `lazy_html` (`liblazy_html.so`, the C++ HTML parser LiveView tests use).

What this does and does not establish. The faulting instruction is inside the VM, not inside `liblazy_html.so`, so the evidence does not blame the NIF, although a NIF that corrupted memory earlier could still be the cause. Admin and Portal both pin `lazy_html` 0.1.11 and the Admin suite, which also uses it, passes in the same job, which argues against a `lazy_html`-only explanation. A null return address in a VM frame is more consistent with a VM or JIT defect than with an application bug. Nothing here is proven; it narrows the suspects to the VM build and the Portal suite's mix of LiveView, database and NIF use.

Next steps, in order of cost: (1) get a symbolized backtrace by installing the OTP debug symbols or running the Portal suite on a build with them, so frame #0 names a function; (2) run the experiment sized above, a later OTP 28.x on every cell together, since the crash is on 28.0.x and every cell pins it; (3) only then suspect the NIFs.

### Addendum (2026-12-11): probe results, and a corrected order of next steps

Two throwaway probe workflows (branches deleted) ran only the Portal suite with crash capture armed, to find out what a segfault needs.

| Probe | Cell | Result |
|---|---|---|
| Cold build, no caches | Elixir 1.19.5, OTP 28.0 | 4 of 4 passed |
| Cold build, no caches | Elixir 1.19.5, OTP latest 28.x | 4 of 4 passed |
| Cold build, no caches | Elixir 1.19.0, OTP 28.0 | 4 of 4 passed |
| Warm, same cached `_build` and deps as the Release gate | Elixir 1.19.0, OTP 28.0 | 3 of 4 passed; 1 crashed |

The one warm crash reproduced the Release gate signature exactly: `erts-16.0.3`, a scheduler thread, frame #0 at the same code offset as the two crashes captured in the Release gate (low bits `...525342` in all three), a null return address, and a `SubscriptionLive` request as the last thing served.

What this does and does not establish:

- OTP 28.0 alone is not sufficient to crash: twelve cold runs, four of them on 28.0, all passed. This corrects the earlier suggestion that a later OTP 28.x is the first experiment; it is no longer the cheapest or most likely lever.
- The crash has so far appeared only when the job restores the cached `accrue_portal/_build/test` (and deps); no cold run has crashed. With one warm failure in four, this is consistent with a cache-related cause but not proof of it: a timing-dependent VM defect would look the same at this sample size.
- The cache restores third-party builds including `liblazy_html.so`. Whether the cached build, the restored beam files, or only the shorter time to first test matters is untested.

Next steps, cheapest first: (1) repeat the warm probe about eight times, alongside a warm variant that deletes `_build/test/lib/lazy_html` after the restore so the NIF rebuilds, to see whether the NIF's cached build is the difference; (2) if so, exclude it from the cache path the way the first-party apps already are (`!accrue_portal/_build/test/lib/lazy_html`), a one-line change that keeps the cache contract's shape; (3) otherwise key the cache on the resolved ERTS version and treat the crash as a VM defect to report upstream, with the captured cores as evidence. Only after those, consider moving every cell to a later OTP 28.x.

### Addendum (2026-12-11, later): the Portal segfault probes are exhausted; what is known and what to do next

Three further throwaway probes (branches deleted) ran only the Portal suite on the Floor cell (Elixir 1.19.0) with crash capture armed. Combined with the earlier cold-build probe the tally on OTP 28.0.x (`erts-16.0.3`) is:

| Variant | Crashed |
|---|---|
| Cold build, no cache | 0 of 12 |
| Warm, Release-gate cache restored | 1 of 4, then 1 of 8, then 0 of 12 |
| Warm, `lazy_html` forced to rebuild | 2 of 8 |
| Warm, latest OTP 28.x (`erts-16.4.0.9`) | 0 of 12 |

What is established:

- **The crash is at one fixed place.** Every captured core, from the Release gate and from every probe (about eight), faults on a scheduler thread at an address with identical low 20 bits (`...25342`) inside `beam.smp` of `erts-16.0.3`, with a null return address. That is the same instruction each time, which points at one specific VM defect, not at corruption that varies with our code.
- **The cached `lazy_html` build is not the cause.** Forcing it to rebuild did not avoid the crash (2 of 8 versus 1 of 8 for the control).
- **No cause in our code is indicated.** Docs-only PRs crash too.

What is not established, so do not claim it:

- **That a later OTP fixes it.** The latest-28.x arm was clean, but so was the OTP 28.0 arm in that same probe (0 of 12 each), so the probe could not tell them apart. At roughly 12 percent per Portal run, twelve clean runs are not rare enough to count as evidence.
- **Why the real Release gate crashes far more often than any probe.** The probes crash at about 12 percent; the real job has crashed on most Floor and Primary runs today. The real job runs the core and admin suites first on the same runner, so something about the runner's state, load or elapsed time before the Portal suite is a stronger suspect than the cache or the NIF.

Next steps, in order: (1) report the fixed faulting offset, the OTP build and the captured backtrace to the Erlang/OTP project, since that is the one hard fact, noting the stripped binary means a symbolized frame needs a debug build; (2) the only experiment that can now discriminate is a whole-job one: run the real Release gate matrix on a branch with every cell on a later OTP 28.x for several consecutive CI runs and compare the crash rate with `main`'s, which is the multi-file OTP change sized earlier; (3) do not run more Portal-only probes, they cannot reproduce the real rate.
