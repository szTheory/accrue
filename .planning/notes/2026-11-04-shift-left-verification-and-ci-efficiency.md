# Shift-Left Verification and CI/CD Efficiency

**Recorded:** 2026-11-04  
**Source:** User workflow preference, reaffirmed during Phase 255 verification.

## Verification default

- Start from observable acceptance claims and inspect existing automated evidence before presenting UAT.
- Reuse focused tests, integration/E2E/smoke/seam checks, browser evidence, and CI owners that already cover a claim. Add recurring CI coverage only when the check has repeated value; keep one-off documentation or review checks local when CI would not provide recurring feedback.
- Target zero user-run UAT when evidence can be produced and reviewed locally. Close matching checks from current passing evidence, and hand off only what requires real adopter input, irreducible human judgment, physical access, live-provider/external state, or unavailable observation. Name the concrete missing evidence. Never treat tests, fixtures, demos, or repository behavior as adopter research or live-provider proof.
- Before a genuinely human-only handoff, finish all safe setup and checks first. Give the minimal steps and expected reply inline in chat, and open the relevant local page with representative disposable data when possible. A linked Markdown runbook may be optional backup, but must never be required reading for the user's check.
- Preserve completed UAT and gap-closure evidence. Do not rerun or reopen a verified check unless new evidence, changed behavior, or a regression calls it into question.

## CI and release/CD efficiency

Whenever a CI or release/CD run is active or complete, look for evidence-backed ways to shorten feedback and reduce wasted runner time: measure the critical path; find duplicated setup, dependency installation, polling, or waits; and check whether an existing cache or build artifact can be reused. Do not interrupt an active run to optimize it; use its measurements for a safe follow-up change. Keep required checks, coverage, release proofs, and security gates intact. Prefer small changes with measured before/after timings. Do not add caches, concurrency, or dependencies unless measurements show they help.

## Phase 255 disposition

Phase 255 produces a one-time Markdown design-input artifact. Its six pending UAT rows duplicated the already recorded source and semantic review, and the repository checks confirmed structure, audiences, and shared map columns. The rows were closed from that evidence and recorded in `255-UAT.md`; no recurring CI job was added because this phase has no repeated executable behavior to protect. Reopen these checks only if the artifact or cited evidence changes, or a concrete error is found.

This preference is summarized in the root `AGENTS.md` and `.planning/STATE.md` so planning and execution workflows discover it by default.
