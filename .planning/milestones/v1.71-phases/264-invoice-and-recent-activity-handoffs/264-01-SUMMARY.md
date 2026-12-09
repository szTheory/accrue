---
phase: 264-invoice-and-recent-activity-handoffs
plan: "01"
subsystem: admin-ui
tags: [phoenix-storybook, elixir, invoice, event-handoff, owner-scope]

# Dependency graph
requires: []
provides:
  - Recent activity Event → exact invoice → local Recent activity return composition
  - Reachable Event unavailable specimen with unknown identity, inert retry, and safe return
affects: [264-02, UIQ-11]

# Actuals measured from the plan ledger and non-image diff
actuals:
  tokens: 20075
  tasks: 2
  commits: 3
commits: 3
plan_head_before: b3c602bd78cd9b7e78e39cabacb7bae48e9541b3
plan_head_after: 534c70fe24ec14c53be6dee290d86d1196b20681

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Reuse production LiveView renderers inside a static Storybook composition
    - Preserve owner-scoped source URLs beside local non-dispatching Storybook links
    - Disable and unbind provider or retry actions in static specimens

key-files:
  created:
    - accrue_admin/e2e/admin-handoffs-phase264.spec.js
    - .planning/phases/264-invoice-and-recent-activity-handoffs/evidence/activity-invoice-before-d59684ce504900e3d72aa6ab658547be7d85/manifest.json
    - .planning/phases/264-invoice-and-recent-activity-handoffs/evidence/activity-invoice-after-67f6a042da8527b3efb1fd0949475f5fcfed/manifest.json
  modified:
    - accrue_admin/lib/accrue_admin/dev/admin_catalog/activity_development.ex
    - storybook/flows/activity_development.story.exs
    - accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs
    - accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs

key-decisions:
  - "Keep UIQ-11 pending until Plan 02 completes the invoice-investigation half of the Phase 264 requirement."
  - "Use the production EventLive unavailable renderer, but make its Storybook retry disabled and unbound and add a local Recent activity return."
  - "Record the historical absence of an Activity invoice specimen instead of presenting the separate invoice_journey capture as an equivalent before state."

patterns-established:
  - "Static handoff: local anchor for preview navigation plus owner-scoped source URL metadata for the production destination."
  - "Unavailable Event: unknown identity/evidence, inert retry, and visible local recovery path."

requirements-completed: []

# Coverage metadata
coverage:
  - id: D1
    description: "Recent activity reaches the exact paid Event and INV-2026-1048 invoice, with owner-scoped source context and local returns."
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs#activity handoff assertions"
        status: pass
      - kind: e2e
        ref: "accrue_admin/e2e/admin-handoffs-phase264.spec.js#@phase264-handoff"
        status: pass
      - kind: automated_ui
        ref: ".planning/phases/264-invoice-and-recent-activity-handoffs/evidence/activity-invoice-after-67f6a042da8527b3efb1fd0949475f5fcfed/"
        status: pass
    human_judgment: false
  - id: D2
    description: "The unavailable Event specimen shows unknown identity and related evidence, an inert Retry read, and a visible local return."
    verification:
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs#activity flow assertions"
        status: pass
      - kind: unit
        ref: "accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs#mounted Activity composition assertions"
        status: pass
      - kind: e2e
        ref: "accrue_admin/e2e/admin-handoffs-phase264.spec.js#unavailable Event branch"
        status: pass
    human_judgment: false

# Metrics
duration: 48min
completed: 2026-11-23
status: complete
---

# Phase 264 Plan 01: Recent activity handoffs Summary

**The Activity job now follows its exact paid Event to invoice INV-2026-1048 and back, and exposes a truthful unavailable-read path with a static inert retry.**

## Performance

- **Duration:** 48 minutes from first recorded baseline capture through the final focused browser check.
- **Started:** 2026-11-23T06:01:51Z (first immutable baseline capture).
- **Completed:** 2026-11-23T06:49:01Z (final browser check and resource inventory).
- **Tasks:** 2/2.
- **Files modified:** 30 across source, focused checks, manifests, and immutable evidence.
- **Actuals:** 20,075 tokens estimated from 80,299 changed text-diff characters divided by four; PNG bytes excluded. Three commits measured from the persisted plan ledger.

## Accomplishments

- Composed the Activity flow as Recent activity → the selected `invoice.paid` Event → the exact `PaymentPageScenarios.invoice_id()` invoice (`INV-2026-1048`) → Recent activity. Visible links remain local to the static specimen while their source metadata preserves the owner scope and validated return destination.
- Added a reachable Event unavailable alternative using `EventLive.render/1`. It states that identity and related evidence remain unknown, displays a disabled and unbound Retry read example, and adds a visible local Back to Recent activity link. It contains no event or invoice identity and no invented payment result.
- Added catalog, static Storybook, mounted composition, and Playwright assertions for the exact record identity, source scope, local anchors, return context, and inert failure action.
- Captured immutable before and after evidence. The Activity invoice step had no historical specimen, and the baseline manifest records that absence explicitly.

## Evidence

- Corrected baseline pair: [`activity-invoice-before-d59684ce504900e3d72aa6ab658547be7d85`](evidence/activity-invoice-before-d59684ce504900e3d72aa6ab658547be7d85/). The Event baseline shows the existing paid Event and related `INV-2026-1048`. The invoice baseline is the separate `invoice_journey` story for `INV-2026-0042`; it records the useful invoice-header viewport but is not a before image of the new Activity invoice step.
- Selected final after set: [`activity-invoice-after-67f6a042da8527b3efb1fd0949475f5fcfed`](evidence/activity-invoice-after-67f6a042da8527b3efb1fd0949475f5fcfed/). At 1280×900, Light, 100% zoom, it shows the Event link, the matching Riverside Dental invoice (`Paid`, `$126.40`), and the unavailable branch with its visible local return.
- Event before and after use the same route, scenario, dimensions, theme, and zoom. The final after capture scrolls the nested `.ax-event-page` into view, so the Storybook shell is shifted upward by roughly 64 pixels compared with the baseline's `#event-detail` viewport. The selected record content is comparable; the framing difference is retained here rather than described as pixel-identical. No historical Activity invoice image exists for a direct before/after comparison.
- Earlier immutable baseline attempts and after captures were retained rather than overwritten. The initial invoice baseline began midway through detail and was superseded by the corrected `d596…` baseline. The earlier `b120…`, `20c…`, `0c…`, and `fc21…` after captures are superseded by the aligned `67f6…` set because they either predated the unavailable branch or used misaligned nested-scroll positions.

## Checks and Resource Cleanup

- Scoped Elixir formatting passed; `node --check` passed; the locked local Playwright CLI listed the single `@phase264-handoff` test.
- Focused ExUnit checks passed for the ordinary Activity composition (2 tests, 0 failures) and for the unavailable branch (2 tests, 0 failures). No full Admin suite was run, as the plan limits verification to focused checks.
- The pre-change baseline browser check and both after browser checks passed. The final after run passed 1/1 selected browser tests in the isolated Phase 252 lane on partition `20261123264035`, port `59706`.
- Focused checks used unique Phase 252 partitions and ports. The final lane's port had no listener, its test database was absent, and PID `93077` no longer existed (`ps` was sandbox-denied; `kill -0` returned absent). Earlier successful lanes were also removed by their owned lifecycle and checked after use. No stable owner Storybook port was used and no Docker resources were created.
- No GitHub CI or release/CD run was active in this plan, so there was no remote critical path to optimize. The existing CI/CD efficiency policy remains documented in `AGENTS.md` and the linked shift-left note.

## Task Commits

1. **Task 1: Follow Recent activity through the exact Event and invoice to its return** — `abcd53fcd17b14cc9b6144a45c76c14d43c06ad7` (`feat`).
2. **Task 1 after-evidence record** — `7ccc80bec52a58138d0fb948b5466bf0db7378bb` (`docs`).
3. **Task 2: Expose the unavailable Event alternative without connecting Retry read** — `534c70fe24ec14c53be6dee290d86d1196b20681` (`feat`).

## Files Created or Modified

- `accrue_admin/lib/accrue_admin/dev/admin_catalog/activity_development.ex` — ordered Activity flow contract and unavailable Event state/alternative.
- `storybook/flows/activity_development.story.exs` — exact Event and invoice composition, local handoffs, safe return metadata, and inert unavailable renderer wrapper.
- `accrue_admin/test/accrue_admin/dev/storybook_coverage_test.exs` — catalog and static composition assertions.
- `accrue_admin/test/accrue_admin/dev/billing_records_storybook_live_test.exs` — mounted Storybook composition assertions.
- `accrue_admin/e2e/admin-handoffs-phase264.spec.js` — baseline/after browser traversal and immutable evidence recording.
- `.planning/phases/264-invoice-and-recent-activity-handoffs/evidence/` — nonce-scoped baseline and after manifests/screenshots; all paths remain immutable.

## Decisions Made

- Kept static Storybook navigation local and non-dispatching, with owner-scoped production URLs retained as source metadata.
- Kept the unavailable retry distinct from the mounted EventLive retry behavior: the Storybook sample is disabled and has no `phx-click` binding.
- Kept `UIQ-11` pending because the phase-level requirement also includes the invoice-collection flow owned by Plan 02. Phase 264 is not complete after this plan.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Corrected the initial historical invoice capture region**
- **Found during:** Task 1 baseline review.
- **Issue:** The first attempted viewport began midway through invoice detail and omitted the invoice number/header, so it was not a useful invoice baseline.
- **Fix:** Captured a fresh nonce-scoped baseline after navigating to the supported invoice detail header; kept the earlier capture untouched and superseded.
- **Verification:** Inspected the corrected `invoice-review.png` and manifest in `activity-invoice-before-d59684ce504900e3d72aa6ab658547be7d85`.

**2. [Rule 1 - Bug] Fixed missing Activity flow bindings and focused selector assumptions**
- **Found during:** Tasks 1–2 focused checks.
- **Issue:** Early failures exposed a missing catalog entry binding for the unavailable Event, plus selectors that did not distinguish the ordinary Event from its failure alternative.
- **Fix:** Added the catalog entry reference and scoped assertions to the intended ordinary or unavailable branch; also separated the base invoice assigns before building related-item assigns to avoid a self-reference.
- **Verification:** Scoped formatter and focused ExUnit checks passed; the final Playwright check passed.

**3. [Rule 3 - Blocking Issue] Aligned immutable after captures with the nested Storybook scroll container**
- **Found during:** Task 2 browser verification.
- **Issue:** The first attempts captured the Event, invoice, or unavailable card at inconsistent vertical positions because Storybook scrolls an inner canvas.
- **Fix:** Used `scrollIntoView` with a temporary scroll margin and a fresh nonce directory; kept all prior captures intact and marked them superseded above.
- **Verification:** Inspected the final three images and passed the focused after browser test.

**Total deviations:** 3 auto-fixed. **Impact:** No change to phase scope; each correction improved source accuracy or evidence usefulness.

The phase-level requirement `UIQ-11` remains pending until Plan 02 completes. The plan's requirement ID is shared across both contributing plans, so it was not marked complete here.

## Threat Flags

None. No route, authorization path, schema, provider action, or new trust boundary was introduced. The static links preserve owner-scoped source metadata and the retry remains inert.

## Next Phase Readiness

Plan 02 can proceed from the committed Activity slice. The read-only Plan 02 audit identified handoff items for that plan: the invoice detail helper currently derives its return context from `nil`, and the collection current/table paths omit `q`; the static source URLs should explicitly preserve the filtered queue and owner scope. The current after-browser branch also returns before invoice assertions, so extend that same branch. Keep the before framing and the absence of a historical Activity invoice specimen explicit when comparing evidence. These findings are recorded for Plan 02 and were not changed in this Plan 01 execution.

Phase 263's seven carry-forward flags remain unresolved and untouched. No CI, release, Docker, or stable-owner Storybook resource was used.

---
*Phase: 264 — Invoice and Recent activity handoffs*
*Plan: 01 — complete; Phase 264 remains in progress*
*Completed: 2026-11-23*

## Self-Check: PASSED

- Summary file exists at the expected phase path.
- Task 1, evidence, and Task 2 commits are ancestors of HEAD.
- The plan ledger reports three execution commits before the metadata commit.
