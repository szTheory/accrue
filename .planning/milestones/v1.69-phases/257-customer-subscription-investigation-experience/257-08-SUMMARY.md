---
phase: 257-customer-subscription-investigation-experience
plan: "08"
subsystem: ui
tags: [phoenix, liveview, investigation, realistic-fixtures, automated-acceptance]
requires:
  - phase: 256.1
    provides: "JTBD-led catalog and retained design findings"
provides:
  - "Purposeful customer/subscription primary and secondary facts with exact owner evidence"
  - "Same-LiveView customer peer tabs with URL/history/return continuity"
  - "Realistic ordinary organization scenario and source-safe known/unknown owner display"
  - "Owner-revised automated/expert acceptance without a fabricated operator study"
affects: [257.1, 257.2, 258]
tech-stack:
  added: []
  patterns:
    - "Names from exact matching authorized organization context; metadata remains exact"
    - "One test-host entitlement source for startup and reset"
    - "Single external-facts compiler owner with tracked source resource"
key-files:
  created:
    - accrue_admin/test/accrue_admin/owner_scope_display_test.exs
    - .planning/notes/2026-11-10-automated-review-realistic-scenarios.md
    - .planning/phases/257-customer-subscription-investigation-experience/257-REALISTIC-DATA-EVIDENCE.md
  modified:
    - accrue_admin/lib/accrue_admin/live/customer_live.ex
    - accrue_admin/lib/accrue_admin/live/subscription_live.ex
    - accrue_admin/lib/accrue_admin/owner_scope.ex
    - accrue_admin/test/support/e2e_fixtures.ex
    - accrue_admin/test/support/e2e_server.ex
    - accrue_admin/e2e/admin-page-flow-phase200.spec.js
key-decisions:
  - "The owner explicitly declined manual UAT and authorized useful automated/expert sanity checking and continuing; real operator comprehension stays unmeasured/non-blocking."
  - "Reuse existing Cadence business situations; keep separate boundary/stress and legacy mechanical harness cases."
  - "Do not infer a human owner, provider plan name or subscription MRR from contact, Admin, entitlement mapping or invoice amount."
requirements-completed: [JRN-02, UI-01, UI-02, SBK-01, COPY-01]
coverage:
  - id: D1
    description: "Scripted customer → exact subscription → supported review/dismissal/result owners → scoped return retains authority, target and context."
    requirement: JRN-02
    verification:
      - kind: integration
        ref: "test/accrue_admin/live/subscription_journey_test.exs; e2e/admin-page-flow-phase200.spec.js"
        status: pass
    human_judgment: false
  - id: D2
    description: "Primary/secondary hierarchy and first-desktop-scan action are rendered, measured and independently reviewed under the revised owner contract."
    requirement: UI-01
    verification:
      - kind: integration
        ref: "257-UI-REVIEW.md finding closure; ordinary business browser regression"
        status: pass
    human_judgment: false
  - id: D3
    description: "Meaningful lifecycle copy, owner-name provenance and truthful unknown/provider/amount boundaries are preserved."
    requirement: COPY-01
    verification:
      - kind: integration
        ref: "test/accrue_admin/owner_scope_display_test.exs; customer/subscription/entitlement owners; 257-REALISTIC-DATA-REVIEW.md"
        status: pass
    human_judgment: false
  - id: D4
    description: "Essential facts/actions, closed/open disclosures, saved themes, keyboard and narrow/container reflow remain available."
    requirement: UI-02
    verification:
      - kind: integration
        ref: "e2e/admin-page-flow-phase200.spec.js; admin-storybook-a11y-phase200.spec.js; admin-brand-profile-phase256.spec.js"
        status: pass
    human_judgment: false
  - id: D5
    description: "Affected whole-page scenarios retain production rendering, strict static attribution, exact records and guarded current catalog parity."
    requirement: SBK-01
    verification:
      - kind: integration
        ref: "test/accrue_admin/dev/storybook_coverage_test.exs; DB-free subscription_page_slice_test.exs"
        status: pass
    human_judgment: false
---

# Phase 257 Plan 08 — investigation gap closure

Customer scope/owner facts now align on a semantic grid, with identifiers/session/preferences in a named secondary disclosure. Peer tabs patch the current LiveView and retain URL/history/return behavior. Raw predicate dumps and duplicate customer navigation are removed; supporting sections explain their purpose and interaction.

Subscription primary facts lead into supported actions; provider/record/pricing diagnostics are closed secondary evidence. Exact records, lifecycle/provider state, action eligibility, fresh authority, step-up, truthful results and return semantics remain available. Unavailable MRR stays unavailable; no billing projection was invented.

The ordinary review now uses Northstar Research, a coherent organization/contact, saved test card, invoice and period/item facts, and the existing Cadence model. Organization names require the exact matching authorized scope. Global/stale/mismatched/blank scopes retain honest unknowns. Legacy stress cases remain separate; no Logistify application/brand was imported.

## Verification

Current full Admin suite passes898 tests; guarded catalog export passes36, followed by its ordinary comparison in the full suite; DB-free slices pass8. Final focused headless Playwright passes10 with4 expected once-only skips. It verifies future renewal, reset-derived access, a first-scan action, scoped ordinary review/dismissal/return, patch/history/no document reload, saved themes, all affected customer/payment story states, width/container, keyboard and axe owners. Existing source-bound projection and CSS composition checks pass.

Independent code review's reset/startup mapping finding is fixed and rereviewed. Rendered review's date, action-order and primary-diagnostic findings are closed by the final captures and source disposition. The pre-fix16/24 score remains historical, not a new grade. Full evidence/scope/source hashes and failure/recovery history are in257-REALISTIC-DATA-EVIDENCE.md and JSON. No full new catalog/pixel-matrix claim is made.

## Owner checkpoint revision

The owner explicitly declined manual work and authorized useful automated/expert sanity checking and continuing. UAT records the real-operator observation as skipped, not passed. Real adopter/operator comprehension remains unmeasured and non-blocking. The former manual gate must not be requested again absent a concrete new consequential evidence need. The approved systematic review/remediation program remains ahead of Phase258.

## Review and risk boundaries

No new dependency, billing capability, schema, public production route, auth source, host identity lookup, live-provider action, Portal change, package/branding-default policy or CI job was introduced. New seed/login presets and entitlement policy are test-host-only and closed to a known fictional scenario. Plan08 threat mitigations are recorded at ASVS L1 with no open threats. Existing prior code-review findings remain fixed.

## Lessons and next phase

Use ordinary business scenarios before asking for any owner review; check real local diagnostics, reset/startup coherence and dates early. Freeze source before broad checks, re-review changed findings only, and retain immutable hashed captures. Agent/browser evidence never becomes real adopter research. Phase257.1 applies this structured method across the catalog; the pilot is not whole-Admin design acceptance.
