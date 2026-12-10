# Phase 252 — UI Review (Fresh Re-audit)

**Audited:** 2026-11-04

**Baseline:** Approved [252-UI-SPEC.md](252-UI-SPEC.md). The separate `brandbook-v2` redesign is out of scope.

**Screenshots:** Captured in the fresh owner run `25208-1793806486938-24497-048c22dd71ed`: all 12 canonical state/width/theme cells have images in `accrue_admin/tmp/phase252/ci-results/25208-1793806486938-24497-048c22dd71ed/screenshots/`. The aggregate records 14 passing cases, including two compatibility cases (`braintree_pruned` and `dunning_active`); only the 12 canonical cells have images in the supplied screenshot directory. The owner run passed its 21-command check. I inspected all 12 images. This replaces the stale 2026-10-29 evidence cited by the prior review.

**Interaction captures:** off (workflow.ui_interaction_capture is false)

The screenshots are settled renders of the shared `subscription_area/1` renderer. The aggregate's static assertions cover visible content, geometry, focus styling, and full-ID copy affordance markup. They do not show a menu opened, clipboard feedback, mounted authorization, provider completion, persistence, or successful action dispatch. This audit did not run tests or mount the production LiveView.

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | Visible labels and incomplete-evidence copy match the contract across the canonical renders. |
| 2. Visuals | 3/4 | At desktop width, the summary card and action band read as narrow islands beneath the much wider facts list. |
| 3. Color | 4/4 | Light and dark surfaces remain semantic; accent is limited to eligible primary actions, summary links, and focus. |
| 4. Typography | 3/4 | The “Subscription actions” heading renders at 20px, outside the approved 12/14/16/28px scale. |
| 5. Spacing | 2/4 | The action band explicitly has zero padding, leaving its heading and controls nearly flush with the card edge. |
| 6. Experience Design | 3/4 | Semantics and static focus/target-size checks are sound; the copyable ID has no visible copy cue. |

**Overall: 19/24**

No blocker was found. Four warnings remain; the first three are the priority fixes below.

## Top 3 Priority Fixes

1. **WARNING — Add interior spacing to the action band.** Its heading and controls nearly touch the card boundary, making the action area feel cramped. Apply the existing 16px `--ax-space-md` inset and recheck at 320px and 1280px.
2. **WARNING — Align the summary and action widths with the facts area.** In the 1280px captures, the summary is about 348px wide and the action band about 263px, while the facts span about 926px. Give these elements a shared content width so the page reads as one detail composition.
3. **WARNING — Put the action heading on the approved type scale.** Replace the 20px `.ax-heading` treatment for “Subscription actions” with an approved size, such as 16px semibold, while retaining its `h2` semantics.

## Detailed Findings

### Pillar 1: Copywriting (4/4)

- **PASS:** The active renders use `No cancellation scheduled`, `Change plan`, `Cancel renewal`, and `More actions`; the action band is titled `Subscription actions`. The production renderer owns the labels and eligibility in [subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:259), consistent with the exact-copy contract in [252-UI-SPEC.md](252-UI-SPEC.md:114).
- **PASS:** The scheduled-cancellation renders retain lifecycle text `Active`, show the scheduled effective date, and omit `Cancel renewal`. The incomplete-evidence renders show unavailable values and the ordered caveat `Renewal date unavailable, Price unavailable, Charge amount unavailable` where supplied by the fixture. The production helpers supply these values; no story-local copy is visible.
- **PASS:** The copy button's accessible name is `Copy subscription ID`; summary actions retain their visible `Change` label with contextual accessible names. The contract excludes empty-subscription UI and these valid states do not invent one.

### Pillar 2: Visuals (3/4)

- **WARNING:** All 1280px captures show the summary card at roughly 348px wide, the action band at roughly 263px, and the facts list at roughly 926px. The centered, narrow summary and action areas feel disconnected from the full-width facts. The layout comes from [Detail.summary_card/1](../../../accrue_admin/lib/accrue_admin/components/detail.ex:125) and [subscription_area/1](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:259). See the active light/dark screenshots and corresponding state cells in the current screenshot directory listed above.
- **PASS:** The title and lifecycle badge establish a focal point. At 320px, the title, dates, identifiers, caveats, and action labels wrap; the one-column facts remain readable. The static render aggregate reports no horizontal overflow or clipped required content in the 12 canonical cases.

### Pillar 3: Color (4/4)

- **PASS:** In both themes, the screenshots use neutral base surfaces and elevated cards. Accent appears on the eligible filled `Change plan` action and summary-row links; `Cancel renewal` remains secondary. Status labels remain visible beside decorative color dots, so lifecycle meaning does not rely on hue alone.
- **PASS:** The scoped markup has zero Tailwind `text-primary`/`bg-primary`/`border-primary` utility matches; the CSS uses the existing semantic accent and surface variables. The four raw-hex matches across the inspected feature module and broad application stylesheet are a default brand fallback and unrelated theme-picker rules/comment, not component-level color overrides. See [theme.css](../../../accrue_admin/assets/css/theme.css:12) and [app.css](../../../accrue_admin/assets/css/app.css:2828).

### Pillar 4: Typography (3/4)

- **WARNING:** The `Subscription actions` `h2` uses `.ax-heading`, defined as 1.25rem/20px at [app.css](../../../accrue_admin/assets/css/app.css:761). The contract allows 12px, 14px, 16px, and 28px for this surface ([252-UI-SPEC.md](252-UI-SPEC.md:85)). This is a direct type-scale deviation.
- **PASS:** The summary title is 28px semibold, summary values 14px, and summary keys 12px; Geist and Geist Mono remain the declared UI and identifier fonts ([app.css](../../../accrue_admin/assets/css/app.css:5712), [theme.css](../../../accrue_admin/assets/css/theme.css:22)). The extra 20px heading is the material in-scope mismatch.

### Pillar 5: Spacing (2/4)

- **WARNING:** `.ax-detail-action-band` explicitly sets `padding: 0` in [app.css](../../../accrue_admin/assets/css/app.css:6558). The new desktop images confirm the heading and action cluster sit close to the card boundary. Add an inset from the declared scale, preferably `--ax-space-md` (16px).
- **PASS:** Summary rows use the existing 8px/16px row spacing and the responsive single-column layout below 600px ([app.css](../../../accrue_admin/assets/css/app.css:6401)). The existing 2px micro-gap remains local to inline action content; it is not being introduced as a layout spacing rung. The buttons retain their 44px minimum height ([app.css](../../../accrue_admin/assets/css/app.css:6571)).

### Pillar 6: Experience Design (3/4)

- **PASS:** The components retain the required `h1`, `h2`, `dl`/`dt`/`dd`, buttons, and summary links. The action menu source provides the named menu/group/menuitem roles ([subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:287), [detail.ex](../../../accrue_admin/lib/accrue_admin/components/detail.ex:73), [dropdown_menu.ex](../../../accrue_admin/lib/accrue_admin/components/dropdown_menu.ex:51)). Buttons remain at least 44px high and keyboard focus uses the specified 2px outline and offset ([app.css](../../../accrue_admin/assets/css/app.css:6875)). The owner aggregate reports these static predicates across the canonical matrix.
- **WARNING:** The subscription ID is a button with the right accessible name and complete `data-clipboard-text`, but its `plain` variant omits the copy icon ([subscription_live.ex](../../../accrue_admin/lib/accrue_admin/live/subscription_live.ex:270), [id_badge.ex](../../../accrue_admin/lib/accrue_admin/components/id_badge.ex:35)). In the screenshots it reads like passive monospace text. Add a restrained visible copy cue without changing its accessible name or full value.
- **Evidence limit:** Interaction capture was off, so no post-interaction image was made of focus, menu-open, copy feedback, or action submission. The current evidence is static rendering plus code and aggregate assertions; it does not establish mounted authorization, provider completion, persistence, or action success. This matches the scope statement in [252-UI-SPEC.md](252-UI-SPEC.md:29).

## Evidence Reviewed

- All 12 canonical screenshots under `accrue_admin/tmp/phase252/ci-results/25208-1793806486938-24497-048c22dd71ed/screenshots/`: active, scheduled cancellation, and incomplete evidence at 320px/1280px in light/dark themes.
- `accrue_admin/tmp/phase252/render-results-25208-1793806486938-24497-048c22dd71ed.json`: 14 passing records (12 canonical and two compatibility cases); generated 2026-11-04. The owner reported the associated 21-command check passed. No tests were run during this audit.
- The approved UI specification, all ten Phase 252 plans and summaries, prior UI review, UAT, validation, the relevant production HEEx components, and their semantic CSS.

## Files Audited

- `252-UI-SPEC.md`, `252-UI-REVIEW.md`, `252-UAT.md`, and `252-VALIDATION.md`
- `252-01-PLAN.md` through `252-10-PLAN.md`; `252-01-SUMMARY.md` through `252-10-SUMMARY.md`
- `accrue_admin/lib/accrue_admin/live/subscription_live.ex`
- `accrue_admin/lib/accrue_admin/components/detail.ex`, `id_badge.ex`, and `dropdown_menu.ex`
- `accrue_admin/assets/css/theme.css` and `accrue_admin/assets/css/app.css`
- The 12 canonical PNGs and aggregate JSON from owner run `25208-1793806486938-24497-048c22dd71ed`
