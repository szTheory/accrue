# Shift-Left Verification and CI/CD Efficiency

**Recorded:** 2026-11-04  
**Source:** User workflow preference, reaffirmed during Phase 255 verification and Phase 256.1 evidence reconciliation on 2026-11-10.

## Verification default

- Start from observable acceptance claims and inspect existing automated evidence before presenting UAT.
- Reuse focused tests, integration/E2E/smoke/seam checks, browser evidence, and CI owners that already cover a claim. Add recurring CI coverage only when the check has repeated value; keep one-off documentation or review checks local when CI would not provide recurring feedback.
- Start automating observable checks as soon as they can give useful feedback. Useful throwaway probes are allowed; permanent test infrastructure and CI are not prerequisites for a one-time verification. Choose the smallest sufficient evidence and stop broadening once acceptance is covered or the remaining boundary is unobservable.
- Target zero user-run UAT when evidence can be produced and reviewed locally. Close matching checks from current passing evidence, and hand off only what requires real adopter input, irreducible human judgment, physical access, live-provider/external state, or unavailable observation. Name the concrete missing evidence. Never treat tests, fixtures, demos, or repository behavior as adopter research or live-provider proof.
- Before a genuinely human-only handoff, finish all safe setup and checks first. Give the minimal steps and expected reply inline in chat, and open the relevant local page with representative disposable data when possible. A linked Markdown runbook may be optional backup, but must never be required reading for the user's check.
- Preserve completed UAT and gap-closure evidence. Do not rerun or reopen a verified check unless new evidence, changed behavior, or a regression calls it into question.
- Record each closed claim's evidence, covered inputs, and concrete reopening trigger in the owning phase. A repeated boilerplate request reaffirms this default; it does not reset completed checks or authorize downstream phases through an unresolved acceptance stop.
- Reconcile generated UAT with the approved phase contract and executable SUMMARY coverage. Proving that a catalog honestly labels comprehension as unmeasured is different from measuring comprehension. Keep the latter at the phase that actually promises it; preserve genuine gaps and owner feedback when correcting an added workflow prerequisite.
- Before an expensive test suite, build, browser lane, or other long process, run the cheapest deterministic checks that can catch likely scope, fixture/input, syntax/format, target-discovery, or artifact mismatches. Reuse existing checks; add a targeted preflight when it has clear signal. If a long run fails or drags, inspect the measured critical path and root cause before retrying. Preserve coverage and gates, and do not add speculative caches, concurrency, or dependencies.
- When dependencies are already installed, invoke the repository's locked local test CLI for `--list` and focused checks instead of resolving it through `npx`. Phase 263's `npx --list` preflight failed before test discovery because the shared npm cache was not writable; the local Playwright CLI listed the exact test without cache repair or a package fetch.
- For Phoenix Storybook browser work after changing `accrue_admin.css`, run `node scripts/ci/recompose_storybook_css.mjs --check` first. The Storybook server serves `storybook.css`, which embeds the Admin bundle; on drift, use `--write` and recheck before browser verification. This catches a stale served specimen stylesheet in a very cheap preflight.

## CI and release/CD efficiency

Whenever a CI or release/CD run is active or complete, look for evidence-backed ways to shorten feedback and reduce wasted runner time: measure the critical path; find duplicated setup, dependency installation, polling, or waits; and check whether an existing cache or build artifact can be reused. Do not interrupt an active run to optimize it; use its measurements for a safe follow-up change. Keep required checks, coverage, release proofs, and security gates intact. Prefer small changes with measured before/after timings. Do not add caches, concurrency, or dependencies unless measurements show they help.

## Phase 255 disposition

Phase 255 produces a one-time Markdown design-input artifact. Its six pending UAT rows duplicated the already recorded source and semantic review, and the repository checks confirmed structure, audiences, and shared map columns. The rows were closed from that evidence and recorded in `255-UAT.md`; no recurring CI job was added because this phase has no repeated executable behavior to protect. Reopen these checks only if the artifact or cited evidence changes, or a concrete error is found.

This preference is summarized in the root `AGENTS.md` and `.planning/STATE.md` so planning and execution workflows discover it by default.

## 2026-11-23 Phoenix Storybook CSS preflight

Phase 263's first browser diagnostics found the generated `accrue_admin.css` was current while the separately composed `storybook.css` still embedded the earlier bundle. The existing `node scripts/ci/recompose_storybook_css.mjs --check` immediately identified the byte mismatch; `--write` followed by `--check` restored parity before the focused browser run. Run this check before Phoenix Storybook browser verification whenever the Admin CSS bundle changes. This avoids spending even a focused browser lane on an outdated specimen stylesheet.

## 2026-11-10 explicit Admin acceptance revision

The owner explicitly declined the pending Phase 257 manual work and authorized best-available automated sanity checks, expert review and continuing. This is more specific than the repeated boilerplate: it supersedes that named comprehension gate. See [the durable decision](2026-11-10-automated-review-realistic-scenarios.md). Keep comprehension unmeasured, close observable acceptance from evidence, and do not loop back for a manual PASS. Apply the existing useful-feedback/throwaway/CI-recurring-value and measured CI/CD-efficiency rules throughout the broader Admin program. No live-provider or adopter-validation claim follows from this decision.
