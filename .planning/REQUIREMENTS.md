# Requirements: Accrue

**Defined:** 2026-11-04
**Milestone:** v1.69 — Audience & Brand-Aligned Admin Experience
**Core Value:** A Phoenix developer can install Accrue + its companion admin UI, and launch a real SaaS with subscription billing on day one, without avoidable integration or release risk.

## v1 Requirements

Requirements for the v1.69 milestone. Each maps to one roadmap phase.

### Audience

- [x] **AUD-01**: A maintainer can inspect a source-linked audience and job map for developers/evaluators, Admin users, and Portal customers, with evidence, confidence, and explicit unknowns; unvalidated personas are labeled as hypotheses.

### Journeys

- [x] **JRN-01**: A developer/evaluator can follow the first-hour path from installation to first supported billing/webhook proof and see which responsibilities belong to Accrue versus the host.
- [x] **JRN-02**: An Admin user can follow the priority customer/subscription investigation from list through detail, supported action/result, and context-preserving return, with actor, billed entity, scope, and evidence kept explicit in a task-clear hierarchy.
- [x] **JRN-03**: A maintainer can inspect mapped personal and organization Portal journeys, with host-owned account policy and branding and actor/billable distinctions intact; this does not require Portal screen changes.

### Information Architecture

- [x] **IA-01**: An Admin user can find the priority investigation work through a job-based navigation and content hierarchy that preserves existing routes and scopes.

### Brand and Compatibility

- [x] **BRD-01**: A maintainer can integrate the Accrue brandbook-v2 profile into `accrue_admin` while preserving font notices, packaged asset correctness, and host overrides.
- [x] **BRD-02**: Existing `:admin_branding` fallback and host-override behavior remain compatible; Portal continues to use host-owned branding, and this milestone does not change those defaults.

### Admin Experience and Storybook

- [x] **UI-01**: An Admin user can complete the priority investigation journey in the redesigned interface with a task-clear hierarchy, without changing supported actions, authority checks, data meaning, or return behavior.
- [x] **UI-02**: An Admin user can use redesigned priority screens across narrow/wide layouts, light/dark themes, and keyboard access, with essential information and actions remaining available.
- [x] **SBK-01**: A maintainer can inspect production-shared Phoenix Storybook compositions for the redesigned journey in realistic empty, failure, boundary, and long-content states; static stories do not claim mounted effects.
- [x] **SBK-02**: A maintainer can navigate a comprehensive JTBD-led Phoenix Storybook catalog of every Admin area, section/subsection/group, pattern, screen, meaningful state, and full user flow, and inspect traceable job-fit, hierarchy, domain-language, ownership, accessibility and `brandbook-v2` audits. The single authorized full matrix was reconciled offline; its 838 findings and remaining human/provider/adopter evidence limits remain explicit.

### Systematic Admin Design Review and Remediation

- [x] **DES-01**: A maintainer can inspect every existing Admin job and applicable happy/error/boundary scenario in a source-bound review ledger, with matched visual evidence, purpose/hierarchy/domain-language/interaction assessments, justified exclusions and prioritized shared-source findings. Expert review is distinct from operator evidence.
- [x] **DES-02**: Admin users receive purposeful, professionally composed existing flows through bounded remediation selected from that ledger; selected shared issues are repaired across consumers and reverified, while every remaining finding has an explicit disposition or owning follow-up phase before demo work begins.

### Language and Demo

- [x] **COPY-01**: Admin users can understand labels, statuses, actions, and outcomes in the brand voice while provider state, uncertainty, legal text, and exact investigation evidence remain accurate. Reopened on 2026-11-10 after raw predicate/boolean copy and unclear section purpose. Known pilot defects are repaired and independently verified under the owner-revised automated/expert contract. Real operator/adopter comprehension remains unmeasured and non-blocking. See the [mapped design-review intake](notes/2026-11-10-admin-design-review-program-proposal.md).
- [x] **COPY-02**: Developers/evaluators can understand Accrue's audience-specific value and first steps through updated product pitch and onboarding docs, with supported capability and API claims kept accurate.
- [x] **DEMO-01**: Evaluators see one clear project/task-tracking demo name applied consistently in the demo UI and documentation.

## Future Requirements

Deferred to a later milestone; not part of the v1.69 roadmap.

- **PORTAL-01**: Redesign customer Portal screens after a separate scope defines how host-owned brands should shape their visual hierarchy and journeys.
- **DIAG-01**: Add new Admin diagnosis surfaces or core billing diagnosis capabilities, such as a unified "why blocked" view or causal timeline.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Portal screen redesign | v1.69 maps Portal jobs and preserves host branding; changing customer surfaces needs a separate, host-brand-aware design scope. |
| New billing capabilities, diagnosis features, or Admin rooms | These require a separate strategy decision and domain scope; v1.69 refines existing Admin journeys. |
| Changing Admin branding defaults or package SemVer | Preserve the existing compatibility contract; the brandbook's version does not imply an Accrue package major release. |
| Replacing Phoenix Storybook with Fablebook | Fablebook is not ready; v1.69 continues with the existing production-backed Storybook workflow. |
| Retiring `brandbook/` before adoption is confirmed | Keep the old source until the owner confirms the new system is fully adopted. |
| Blanket copy substitutions or adding Vale before language rules stabilize | Technical terms, provider states, and evidence uncertainty need context-sensitive treatment. |
| Repository-hygiene campaign from SEED-003 | It is separate operational work; existing unrelated workspace edits and untracked files remain untouched. |

## Traceability

Every active requirement maps to exactly one v1.69 phase.

| Requirement | Phase | Status |
|-------------|-------|--------|
| AUD-01 | Phase 255 | Complete |
| JRN-01 | Phase 258 | Complete |
| JRN-02 | Phase 257 | Complete |
| JRN-03 | Phase 255 | Complete |
| IA-01 | Phase 256 | Complete |
| BRD-01 | Phase 256 | Complete |
| BRD-02 | Phase 256 | Complete |
| SBK-02 | Phase 256.1 | Complete — 19/19 verification; retained one-shot matrix reconciled offline with findings preserved |
| UI-01 | Phase 257 | Complete |
| UI-02 | Phase 257 | Complete |
| SBK-01 | Phase 257 | Complete |
| COPY-01 | Phase 257 | Complete |
| DES-01 | Phase 257.1 | Complete |
| DES-02 | Phase 257.2 | Complete |
| COPY-02 | Phase 258 | Complete |
| DEMO-01 | Phase 258 | Complete |

**Coverage:**
- v1 requirements: 16 total
- Mapped to phases: 16
- Unmapped: 0 ✓

---
*Requirements defined: 2026-11-04*
*Last updated: 2026-11-20 after Phase 256.1 retained-run verification*
