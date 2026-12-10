# Threadline UI brand refresh: start here

**Audience:** The owner and the LLM session planning the next milestone in `~/projects/threadline`.
**Source project:** Accrue, brandbook v2 and Admin review, November 2026.
**Authority:** The owner requested this transfer on 2026-11-10. Use it as experience to apply to Threadline's own code and new brandbook, not as a claim that Accrue's implementation or UAT is complete.

## The main lesson

**Latest correction:** Read the [2026-11-10 scenario-review program](2026-11-10-admin-design-review-program-proposal.md) before transferring this method. Accrue's completed catalog and new branding still left raw predicate copy, loose fact layouts and unclear interactions for the owner to discover. Require a qualitative whole-task review and an effective remediation gate; copying the inventory process alone repeats the failure.

Treat the refresh as a product-design change with a brand contract, representative situations, and real user tasks. A token swap and an extensive component inventory can both be correct while the assembled screens remain awkward. Establish the whole task and its ordinary data before spending a long time polishing isolated components.

Accrue's recurring problems were not just visual: the first example was dominated by test data; inventory prose crowded out the product; an organizational filter offered equivalent choices; helper copy repeated itself; counts, reset actions and footer summaries competed; framework wrapper CSS leaked into previews; automated evidence was mistaken for evidence of comprehension. Catch these in the first representative slice.

## What to do before planning the milestone

1. Read Threadline's current `AGENTS.md`, product record, new brandbook, existing roadmap, and implemented UI. Distinguish a written product/brand direction from behavior the code actually implements. Read Accrue's [structured learnings](../phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-LEARNINGS.md) for the reasons behind this guidance.
2. Identify Threadline's actual audiences and jobs. The brandbook describes investigating changes to records, but verify the current routes, access model, record identity, actors, transactions, redaction and export behavior. Do not copy Accrue's billing roles or invent multi-tenant behavior.
3. Map the existing UI from small controls through patterns, areas, screens and whole flows. For each surface record the job step, audience, domain wording, shared renderer, authority/ownership context and meaningful states. Reconcile the map with real navigation and routes so missing screens do not disappear from the plan.
4. Choose a small representative end-to-end slice before broad implementation. A useful candidate, if supported by the code, is finding a change, opening its transaction or record history, understanding old/new values and actor, and returning with the filters intact. Include an empty result, missing/redacted data and a failed read. Record what is unsupported rather than mocking it as working.
5. Agree the concrete compatibility rules once: which surfaces carry Threadline's own brand, which host overrides remain, and what remains controlled by the host. Translate those rules into fields, tests, assets and documentation without asking for approval at each routine sub-step.

## Establish a sample-data contract early

Use plausible fictional situations that explain the business: a support team closing a ticket and changing its assignee; a retailer changing an order's shipping address; a software team updating a project's access. Choose situations Threadline's existing tables and capabilities can represent. Every displayed person, organization, record, transaction, timestamp, changed value and redacted field should belong to the same story.

Use readable business labels and safe reserved email domains. Give real identifiers their correct formats, stable values, and useful copy affordances. Don't name normal records after the story, test phase or harness. Avoid sequential placeholder UUIDs and `storybook_*` references as the dominant visible content. Keep internal fixture identities stable where they bind routes or evidence; improve display data without corrupting that contract.

Maintain normal, empty, failed, boundary, long-content, Unicode and duplicate-label situations separately. The default must show ordinary work. A stress-test string does not become representative by being rendered with the production component. Conversely, realistic-looking sample data does not prove live behavior or adopter needs.

Existing scenarios that already represent real work should be reused. Don't rename shared identities casually or regenerate historical baselines just to make a picture prettier. Check schema uniqueness, relationships, event semantics, return URLs and deterministic assertions together when changing fixtures.

## Apply the brand to the assembled interface

- Extract the intended type roles, spacing, colors, surfaces, marks, themes, contrast, motion and voice from Threadline's new book. Avoid mixing attractive pieces from the old and new worlds by accident. Keep approved host compatibility explicit.
- Verify that the actual served fonts and weights load. Check composited colors over actual backgrounds: token contrast can pass while a legacy gradient or transparent surface makes the rendered text fail.
- Preserve the workbench/framework's native shell. Brand the product examples inside it. Constrain CSS to the real wrapper ancestry; a selector matching every `div` with a heading can change unrelated product cards.
- Put the primary answer and supported next action ahead of diagnostic detail. Show engineer-facing IDs and provenance where they help investigation; do not make routine operators parse a source map before they can begin a task.
- Make every control earn its place. Hide an unselected category filter when the current scope has zero or one possible value. Keep mixed-value filtering available and active URL filters visible/removable. Derive available choices independently of the current search to avoid jumping controls.
- Group related items. A result count and reset action usually belong on one row above the results, aligned to opposite sides. Remove duplicate filter pills, repeated counters and unnecessary end markers. Preserve load-more controls, transient loading/error information and screen-reader feedback.
- Use one clear empty-state explanation plus the next useful action. Keep “no matches,” “no records yet,” “no work pending,” “could not read,” and “not permitted” distinct. Read each message aloud against Threadline's voice; precision does not require robotic repetition or implementation jargon.

## Review from small to large, with bounded evidence

Use the existing workbench and production-shared renderers where possible. Verify primitives and patterns, then inspect ordinary screens and whole jobs. Include narrow widths, embedded containers, both themes, long values, real keyboard navigation and visible focus. Confirm that a probe measured the intended control and the containing surface; a tiny shrink-wrapped child is not proof of a 320 px layout.

Show before/after images during implementation using the same route, scenario, viewport, theme and zoom. An owner can often spot a wrong hierarchy in seconds. Screenshots accompany behavior/accessibility checks; they do not replace them. Close a matching UAT row with existing automated evidence when the claim is observable. Reserve operator comprehension and actual adopter-fit questions for people; never substitute synthetic data for that evidence.

Record findings against the inventory, state, viewport/theme and shared source. Group recurring problems and choose a bounded batch by task impact and reach. Don't turn every screenshot into an unrelated patch or widen a batch indefinitely. Define its acceptance criteria and deferred findings before executing. Commit a useful, verified checkpoint after the batch even while the milestone has honest remaining work.

## Keep verification and handoffs efficient

Run the smallest reliable check first. Avoid rediscovering the full catalog for every rendered state, scanning identical containers repeatedly, or running fixture-mutating tests alongside a preview server using the same database. Inspect measured critical paths before adding caches, concurrency or dependencies. Reuse existing artifacts only when their identity and freshness support the claim.

Finish asset generation before exporting source-bound catalog snapshots. Then run ordinary no-export checks and inspect the served app; restarting a server can be necessary when asset hashes or compiled routes change. Keep old browser findings historical when sources change rather than pretending that a new digest remeasured them.

Investigate the actual failing resource before retrying: the fixture owner, pool, browser process, build lock, cache permissions or task transport. A shared setup transaction can outlive a default lease even when individual queries are quick. Use targeted cleanup or a bounded fixture lease when evidence supports it; a whole-machine restart is a last resort. Keep useful logs/artifacts, but don't commit disposable browser traces and per-run caches.

Maintain a concise current state, next action and safety stops in the repository. A model conversation can fail independently of the application; another session should recover from files without replaying the entire chat. Keep detailed provenance in linked artifacts and chat updates focused on outcomes, remaining blockers and who acts next.

## Suggested opening prompt for the Threadline session

> Read `../accrue/.planning/notes/2026-11-10-threadline-ui-refresh-handoff.md` and its linked learnings, then inspect Threadline's own instructions, current UI and new brandbook. Use the lessons to prepare our new UI milestone. Start with audiences, jobs, the complete existing surface/state map and coherent normal sample data. Select one representative whole-task slice to validate the visual direction before broad implementation. Preserve actual authorization, record/event semantics and host compatibility; keep edge cases separately named. Plan bounded batches with matched before/after captures, behavioral/accessibility evidence and explicit human-only questions. Record deferred findings and commit verified checkpoints so the refresh does not become endless visual iteration.

## Source trail and current limits

- [Structured phase learnings](../phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-LEARNINGS.md): decisions, lessons, patterns and surprises, with source attribution.
- [Accrue brand/language direction](2026-11-04-brand-language-ui-direction.md) and [brand review](brand-and-language-review.md): audience language and compatibility nuance; avoid blanket substitutions that change technical meaning.
- [Systematic review method](2026-11-09-admin-storybook-systematic-review.md): inventory, screenshot intake and workbench boundaries.
- [Customer review and sample-data direction](2026-11-10-customer-list-review-and-sample-data.md): the owner's concrete control, spacing, copy and fixture corrections.
- [Session recovery](2026-11-10-storybook-session-recovery.md): wrapper CSS, asset composition, fixture contention and conversation recovery.

This is checked-in OpenGSD knowledge, as selected by the owner. MemPalace is not configured and no external memory indexing is claimed. Accrue's broad compact-width/keyboard findings and operator-comprehension gates remain open; this handoff does not accept that risk, advance a phase or start Threadline's milestone.
