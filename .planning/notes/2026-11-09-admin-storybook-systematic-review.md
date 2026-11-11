# Systematic Admin UI review with Phoenix Storybook

**Captured:** 2026-11-09 from owner feedback and a read-only review of Fablebook's design notes.
**Status:** Working method for GSD planning. Two narrow Storybook improvements were implemented during Phase 256.1 at the owner's request; the wider visual findings remain grouped for follow-up.

## Owner direction

**2026-11-10 reinforcement:** The owner accepted the new brand styling but rejected the customer composition, raw predicate strings, unclear disclosures and full-document tab navigation. The existing catalog and open audit did not cause those problems to be repaired before handoff. The [concrete review-program proposal](2026-11-10-admin-design-review-program-proposal.md) turns this method into a proposed GSD phase sequence, qualitative scenario gate and bounded remediation ledger. Current Phase 257 needs repair planning, not merely another operator pass. Earlier sequence notes below are historical where they conflict with current STATE.md.

Improve the Admin UI as a connected product, not as a sequence of isolated screenshot fixes. Map its users and jobs from small controls through full journeys, show meaningful success and failure states in Phoenix Storybook, and review whether each layer supports the job and connects to the larger workflow. Group findings and fix them in bounded, reviewable batches. Keep the Accrue brandbook as the design direction.

Keep Phoenix Storybook's own shell visually native. Apply the Accrue brand to Accrue-owned story content and Admin examples inside it. Fablebook is not ready to replace Phoenix Storybook, so borrow its useful design ideas without adding a dependency or assuming its features exist.

For visual changes, provide before/after screenshots during implementation whenever possible, using the same route, scenario, viewport, theme, and zoom. This gives the owner a quick feedback loop. Keep required behavior, accessibility, and UAT checks; screenshots do not replace them.

## Process to apply in Accrue

1. Start from an audience, a concrete job, and its ordered steps. Preserve which facts are observed, synthetic, inferred, or unknown.
2. Trace the job through Accrue's existing catalog: **Primitive → Pattern → Area → Screen → Flow**. Use each layer to ask a different question: is the control right; do the controls work together; does the area hold up with representative data; can the person finish the screen-level task; does the full flow reach a supported outcome and return with context?
3. Add or retain named scenarios for meaningful states: normal completion, empty data, failure, boundaries, long content, owner/scope differences, and other source-supported cases. Use production-shared UI and representative synthetic data; do not imply that a fixture proves live authorization or provider results.
4. Record each finding with its catalog entry, scenario/state, viewport, theme, source component, observed consequence, and evidence. Consolidate repeated findings at their shared source and note every affected story.
5. Review breadth first, then group the most consequential findings by shared pattern. Prioritize task blockers, repeated issues, and fixes that improve several flows. Plan one bounded GSD batch at a time; don't try to clear every finding in one pass.
6. Reuse deterministic source, browser, layout, keyboard, and accessibility evidence where it already covers the claim. Remeasure affected catalog rows after a shared fix. Keep these results distinct from visual judgment and real operator comprehension.
7. Use human review only where the question requires a person, such as whether operators understand an information hierarchy or can complete the actual task. Tests and synthetic stories cannot answer that question.

This adapts Fablebook's persona/job-first scenarios, Primitive/Pattern/Area/Screen ladder, traceable story states, and readiness-gated migration. Fablebook's own clearance scorecard says to switch only when all listed parity, fidelity, quality, adoption, and owner-verdict checks pass; those checks are currently open. See its `PERSONAS-JTBD.md`, ADR 0023, UX design notes, and clearance scorecard in `~/projects/fablebook`.

## Current evidence and feedback intake

Phase 256.1 completed its 12 implementation plans and maps 83 catalog entries. Its retained browser matrix covers 2,970 entry/state/theme/width rows and records 1,524 layout/keyboard finding rows; these are not 1,524 unique components. Three human UAT checks remain pending. See [phase status](../STATE.md), [catalog](../phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-CATALOG.json), [browser evidence](../phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-BROWSER-EVIDENCE.json), and [UAT](../phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UAT.md).

Owner screenshots on 2026-11-09 add these examples for triage:

- **Recovery flow:** spacing and type hierarchy among the MRR cards, their definition, the funnel explanation, and the funnel card; compressed at-risk table columns; alignment of the latest-event timestamp in subscription history.
- **Customer billing flow:** active-organization header hierarchy; hover and selected navigation states that look too similar; heavy icon plates in Related billing; awkward subscription-action layout; a crowded no-campaign explanation/action; repeated audit-event content across a summary, table, and timeline.

These reports span shared patterns, whole screens, and flow content. Link them to the existing catalog and matrix, consolidate them with matching findings, then select a small number of high-impact batches. Do not interpret the screenshot list as a request to patch every item independently.

**Current catalog mapping:** Recovery overview and campaign observations map to `area.recovery-analytics`, `screen.recovery.overview` (`section.recovery.overview.mrr`, `.retry-queue`, `.funnel`), `screen.recovery.campaign` (`section.recovery.campaign.summary`), and `flow.recovery-campaign-investigation`. Customer Billing observations map to `area.customer-billing` and `flow.customer-subscription-investigation`; the Related billing card is in `screen.customer.detail`, while subscription actions, dunning, and audit content are in `screen.subscription.detail`. The customer-detail catalog currently has no dedicated section anchor for Related billing, so check whether the next catalog pass should add one. The active-organization banner and selected/hover navigation are shared shell surfaces; review them across affected screens and flows instead of inventing a separate customer task for them. Source ownership is in `customer_live.ex`, `subscription_live.ex`, `recovery_live.ex`, `campaign_live.ex`, `AppShell`, `Sidebar`, and their shared components.

## Phase 256.1 follow-up — 2026-11-10

The owner authorized an expert review and asked for direct fixes where the evidence supported them. I made two bounded changes tied to their screenshots:

- The Customer Billing Area now puts four Screen links and the investigation Flow link before a collapsed source/evidence map. At a glance, a maintainer can choose a real screen or the complete journey without first reading the inventory text.
- Activity event rows show the record ID and actor as separate labeled facts. Missing actors read “Unknown” rather than “Recorded by unknown.” This makes observed event facts easier to scan without inventing an actor.

The focused ExUnit set passed (59 tests), the CSS recompose check passed, and both updated Storybook pages were visually checked in Chrome. These checks support the specific route, content, and rendering changes; they do not show that maintainers comprehend the full customer/subscription job. The existing browser matrix still records 1,524 layout/keyboard findings across 2,970 cases, including detail-header failures at 320/321 CSS px in both themes. G-257-1 remains failed in Phase 257.

## Sequence

1. Keep Phase 256.1 open for the one irreducible operator-comprehension check. The visual review found a remaining compact-width/keyboard issue; the three Plan 01 prohibitions have a documented reviewer disposition. Run `$gsd-verify-work 256.1` only after the operator evidence is supplied and the open visual issue is either fixed/re-measured or explicitly carried under the project's phase policy.
2. Continue with the already prepared Phase 257 investigation-gap plan after Phase 256.1 verification; keep its operator-comprehension claim human-validated.
3. Use a later GSD discussion/plan to select bounded visual/accessibility batches from the retained catalog and findings. Set the order from task impact, recurrence, and shared-source reach rather than screenshot order.

Keep further visual/accessibility work in bounded GSD batches tied to the affected jobs, catalog rows, and shared patterns. The two Phase 256.1 fixes above are narrow corrections to an Area's navigation and a shared event-row label; they do not replace that broader follow-up. Phoenix Storybook remains the active review tool until Fablebook's documented readiness gate is met.
