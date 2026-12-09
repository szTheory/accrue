# Phase 254 — UI Review

**Audited:** 2026-11-03
**Baseline:** Abstract six-pillar standards; this phase has no UI-SPEC.md
**Screenshots:** Not captured in this audit. Port 8080 answered, but all three Playwright viewport captures failed. The CLI reported EPERM reading the npm cache. Existing committed Phase 254 UAT screenshots were inspected.
**Interaction captures:** off (workflow.ui_interaction_capture is false)

The committed browser evidence covers 320px and 1280px layouts in light and dark themes, including populated/partial-error collections, active and cancellation detail states, the open review drawer, and keyboard focus. The final Browser UAT run passed on the measured source commit: 32/32 visual cells and 151 accessibility cells were retained. These are prior CI captures and results, not captures made during this audit.

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 2/4 | The audit strip says “table” although it renders a three-field summary group. |
| 2. Visuals | 3/4 | Mobile and desktop states retain clear hierarchy, but the activity heading is an outsized visual outlier. |
| 3. Color | 3/4 | Neutral surfaces and blue actions are balanced; the activity heading uses the accent color as decoration. |
| 4. Typography | 2/4 | The activity heading uses weight 950 while sibling section titles use 600. |
| 5. Spacing | 2/4 | The “sm” stack and “md” stack both resolve to 16px; detail spacing also contains un-tokenized fractional values. |
| 6. Experience Design | 2/4 | Detail disclosure summaries have a 22px minimum height and lack the shared 44px target treatment. |

**Overall: 14/24**

## Top 3 Priority Fixes

1. **Correct the audit-strip caption** — “Audit event table” describes a table that is not present and conflicts with the group’s accessible name — label it “Latest audit event” or render a real table if tabular presentation is intended.
2. **Give subscription disclosures a full-size, explicit affordance** — a 22px summary is difficult to activate on touch and does not receive the shared cursor, chevron, and explicit focus treatment — apply the shared disclosure class and add a focused assertion for collapsed detail summaries.
3. **Normalize the activity heading’s visual role** — weight 950 and accent color make a section title compete with action and status elements — use the section-title weight and primary text color, reserving the accent for interactive or selected states.

## Detailed Findings

### Pillar 1: Copywriting (2/4)

- **WARNING — Inaccurate structure label.** accrue_admin/lib/accrue_admin/live/subscription_live.ex:500-502 renders “Audit event table: Actor / Action / Timestamp” above a role="group" containing three summary fields, while the accessible name calls it “Latest audit event summary.” The mismatch can lead users and assistive technology users to expect a sortable or navigable table. This is also recorded as deferred finding DR-254-07 in 254-DESIGN-REVIEW.md:131-139.
- **Positive evidence.** The partial-load message and action are task-specific: accrue_admin/lib/accrue_admin/components/data_table.ex:81-85,386-390 explains incomplete results and offers “Retry loading remaining rows.” The cancellation review uses “Cancel immediately,” “Confirm Cancel immediately,” and “Back to subscription” in the committed visual case data.

### Pillar 2: Visuals (3/4)

- **WARNING — One section title dominates its peers.** The captured detail states show the activity heading as a distinct outlier; source confirms sibling detail titles use weight 600, while the activity title is weight 950 (accrue_admin/assets/css/app.css:6521-6540). This pulls focus toward a label instead of the subscription facts and available actions. The change is tracked as deferred DR-254-06.
- **Positive evidence.** The committed 320px and 1280px screenshots show the open review drawer, collection error, and active/scheduled details without obvious horizontal clipping. The cancellation actions remain visible in the narrow review drawer.

### Pillar 3: Color (3/4)

- **WARNING — Accent used decoratively.** In accrue_admin/assets/css/app.css:6536-6540, the activity section heading uses --ax-accent-readable; the phase review notes that the accent is intended for interactive, selected, link, and focus states. Light/dark UAT images otherwise show a mostly neutral surface with blue action/selection accents, so this is a localized misuse rather than a palette-wide imbalance. See DR-254-06 in 254-DESIGN-REVIEW.md:121-129.

### Pillar 4: Typography (2/4)

- **WARNING — Weight range weakens hierarchy.** The stylesheet uses seven numeric weights (500, 600, 700, 800, 850, 900, and 950); the activity section title is 950 beside 600-weight peer titles (accrue_admin/assets/css/app.css:6521-6540). The intentional seven-step size scale is tokenized in accrue_admin/assets/css/theme.css:25-32, but this title weight is an unexplained exception and creates the strongest mismatch in the reviewed screens.
- **Positive evidence.** The field-label correction uses the small label role and preserves tabular figures for values (accrue_admin/assets/css/app.css:6729-6744).

### Pillar 5: Spacing (2/4)

- **WARNING — The small spacing rung is not small.** .ax-stack-sm and .ax-stack-md both use var(--ax-space-md) at accrue_admin/assets/css/app.css:3056-3065, so consumers cannot get the tighter stack their class name promises. The phase itself records this as DEF-254-01 (254-DESIGN-REVIEW.md:200-203).
- **WARNING — Detail spacing has un-tokenized values.** accrue_admin/assets/css/app.css:6481-6492 uses 0.125rem and 0.03125rem rather than the declared spacing tokens in theme.css:34-42. Replace the 2px value with the matching token and either use a defined value for the half-pixel padding or document why the exception is needed.
- **Positive evidence.** The field-list grid and 4px/8px/16px/24px spacing tokens provide a responsive, mostly token-led structure after the 254-12 corrections.

### Pillar 6: Experience Design (2/4)

- **WARNING — Disclosure target and affordance remain undersized.** summary.ax-detail-section-head has only a 22px minimum height at accrue_admin/assets/css/app.css:6486-6492; the markup uses it at accrue_admin/lib/accrue_admin/live/subscription_live.ex:488. It does not use .ax-disclosure-summary, which adds a 44px target, pointer cursor, chevron, and explicit focus ring (app.css:6495-6518). This is code-derived because interaction capture was off. The prior focus snapshots and 151-cell accessibility run are useful evidence, but the design review says collapsed detail summaries were not reached by the focus probe and leaves this as DR-254-08 (254-DESIGN-REVIEW.md:141-149).
- **Positive evidence.** The final Browser UAT retained 151 accessibility cells with no observations and passed all 32 visual cells. The screen states include partial-load retry and a destructive-action confirmation, and the prior D-29 journey exercises focus restoration.

### Other Recommendations

- **WARNING — Duplicate title rules.** The base and subscription-scoped detail-title rules repeat the same color, size, and weight at accrue_admin/assets/css/app.css:6521-6534. Remove the duplicate when the section-title styles are next touched; this is already tracked as DR-254-09.
- The screenshot gate could not run because the current npm cache is not readable by this workspace. Existing committed UAT screenshots and CI results were sufficient to assess the reviewed states, but a future local capture requires a usable npm cache.

## Human Review Needs

The phase's design review deliberately deferred DR-254-06 (activity heading emphasis/color), DR-254-07 (audit-strip wording), and DR-254-08 (detail disclosure treatment). A design/copy owner should choose these treatments before calling the affected screen fully polished. They do not invalidate the passing browser UAT or accessibility evidence.

## Files Audited

- .planning/phases/254-recurring-quality-reviewed-fixes-and-curation/254-01-PLAN.md through 254-18-PLAN.md and corresponding summary files for scope, test outcomes, and browser/UAT references.
- .planning/phases/254-recurring-quality-reviewed-fixes-and-curation/254-DESIGN-REVIEW.md, 254-VALIDATION.md, 254-15-SUMMARY.md, and 254-18-SUMMARY.md.
- accrue_admin/assets/css/app.css, accrue_admin/assets/css/theme.css, accrue_admin/lib/accrue_admin/live/subscription_live.ex, and accrue_admin/lib/accrue_admin/components/data_table.ex.
- accrue_admin/e2e/subscription-design-phase254.spec.js, accrue_admin/storybook/phase254-visual-cases.json, and accrue_admin/e2e/__screenshots__/visual-desktop/manifest.json plus representative committed 320px/1280px light/dark screenshots.
