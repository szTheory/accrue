# Agent instructions

## Execution and approvals

- Carry authorized work through the required implementation, verification, review, and bookkeeping steps without asking for confirmation at each routine step.
- Use judgment for routine, reversible, in-scope choices and apply the user's stated recommendations directly. Ask only when the choice is materially controversial or has significant implications for safety, privacy, cost, public impact, or irreversibility.
- Treat a plain-language instruction such as “go ahead and do it” as authorization for the specific recommended action in context. Do not ask again for that action or its ordinary implementation details.
- When a plan contains a named owner checkpoint, check whether the user's current instruction already selects or clearly authorizes the recommendation. Ask only if authorization remains genuinely ambiguous or the choice introduces a material new consequence.
- Report concrete blockers and consequential decisions plainly. Avoid turning plan steps, test commands, routine commits, or previously authorized pushes into separate approval requests.
- When working on browser or CI paths, inspect the measured critical path and duplicated setup, then apply low-risk, evidence-backed optimizations within the authorized scope while preserving coverage and gate strength.
- Prefer reusing an already available cache or build artifact when measurements show repeated critical-path work; capture before/after timings when a follow-up run can verify the savings.

## Browser and test execution

- Launch automated apps and tests in the background by default so the user can keep working on the shared computer. Use foreground only when the specific check genuinely requires it, explain that need before activation, and bound the foreground interval. Diagnose background failures within existing limits; a timeout alone is not a reason to take focus. Apply this preference across projects and future sessions.

## Shift-left verification and CI/CD efficiency

- Before UAT, inspect the phase acceptance claims and existing test, integration, E2E, smoke, seam, and CI evidence. Run or reuse the smallest reliable checks first; move stable checks into recurring CI only when they provide repeated value.
- Use useful one-off or throwaway verification when it gives sufficient feedback; retaining a test or adding CI is not a requirement. Before verification or CI/release work, read the linked shift-left note for evidence reuse and handoff rules.
- Use passing automated or repository-verifiable evidence to close matching UAT rows without asking the user to repeat them. Hand off only evidence that requires real adopter input, irreducible human judgment, physical access, live-provider/external state, or another capability the workflow cannot observe. State why that evidence is necessary, and never treat tests or synthetic data as proof of adopter needs or live-provider outcomes.
- Before a human-only handoff, finish all safe setup and checks first. Put the brief instructions and the exact pass/issue reply format directly in chat; open the relevant local page with representative disposable data when possible. A linked Markdown runbook is optional background, never a prerequisite for the user's review.
- When CI or release/CD is active or complete, inspect its critical path, timings, duplicated setup, dependency work, cache/artifact reuse, and polling or wait steps for low-cost iteration improvements. Preserve coverage and gate strength; apply changes only when evidence supports the improvement, and capture before/after timings when a follow-up run can measure them. Do not add caches, concurrency, or dependencies without measured value.
- Record completed UAT and verified gap closure in `.planning`; do not reopen covered checks without new evidence or a regression. The durable policy and rationale are in [the shift-left verification and CI/CD efficiency note](.planning/notes/2026-11-04-shift-left-verification-and-ci-efficiency.md).

## Admin UI inventory before iteration

- Before planning or applying Admin UI polish, consult `.planning/ROADMAP.md` for the comprehensive JTBD-led Admin inventory. Treat that inventory as a prerequisite for isolated or broad hierarchy changes; do not generate speculative one-page refinements while the map is incomplete.
- Map every Admin area, section/subsection/group, reusable pattern, screen, and user flow to its audience/job, user-facing domain language, ownership/authorization context, and meaningful states in Phoenix Storybook. Use the resulting audits to choose UI work and its recurring checks.
- Keep automated visual evidence distinct from operator-comprehension evidence. Tests can verify layout, state, and behavior; only real user/adopter feedback supports claims that an information hierarchy is understandable.
- Treat screenshot feedback as intake for that map, not as a queue of unrelated one-off fixes. Link each observation to its catalog entry, scenario, job step, viewport/theme, and shared source; group repeated issues by component or pattern before planning a bounded GSD batch.
- Prioritize task blockers and repeated problems with cross-flow impact. Reuse the existing catalog and browser matrix, remeasure affected rows after a shared fix, and keep all other findings visible. Do not start a broad polish batch before the review scope and priority are recorded.
- For visual UI changes, show before/after screenshots as the work progresses whenever the surface can be rendered. Keep the route, scenario, viewport, theme, and zoom the same, label each image, and share the comparison in a progress update so the owner can give quick direction. Screenshots speed visual feedback; they do not replace behavior, accessibility, or required UAT checks.
- Start mounted Admin brand-refresh reviews with the same explicit Accrue profile as Phoenix Storybook (`ACCRUE_ADMIN_E2E_BRAND_PROFILE=accrue` for the E2E server). Before handing over a review URL, verify the rendered `data-admin-profile="accrue"`, brand fonts, palette and marks. The unset-profile compatibility lane is separate evidence and must not be presented as the new-brand review.
- Brand verification must inspect settled component styles, not just the canvas or profile marker. Start from saved light/dark preferences, switch through Light/Dark/System, reload and navigate; verify panels, navigation, selected controls, text contrast, page-title fonts and marks together. Keep mounted and Storybook evidence distinct, and close screenshot-reported defects before requesting operator review again.
- Keep Phoenix Storybook as Accrue's current workbench. Borrow Fablebook's jobs-first scenarios and small-to-large review structure without depending on its tooling; switch only after its written readiness criteria and owner verdict are satisfied.
- Before editing ordinary UI examples, collection controls, or empty-state copy, apply the [owner-review rules](.planning/notes/2026-11-10-customer-list-review-and-sample-data.md): representative business data, separate stress cases, meaningful filter choices, one results summary, and the brandbook's plain voice.
- Before another brand-refresh milestone or a cross-project transfer, read the [extracted learnings](.planning/phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-LEARNINGS.md) and [Threadline handoff](.planning/notes/2026-11-10-threadline-ui-refresh-handoff.md). Use their task-first sequence, evidence limits, and bounded commit checkpoints.
