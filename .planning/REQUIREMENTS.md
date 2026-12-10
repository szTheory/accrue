# Requirements: Accrue — v1.74 Release Readiness and Candidate Integration

**Defined:** 2026-12-03  
**Core Value:** A Phoenix developer can install Accrue and its companion admin UI and launch a real SaaS with subscription billing on day one, without avoidable integration or release risk.

## v1.74 Requirements

### Candidate source

- [x] **CAND-01**: A maintainer can identify the exact candidate base, head, and source diff. The candidate includes all completed work since the v1.7.0 release — v1.68 through v1.73 and the Event UTC migration — with no unexplained package changes.
- [x] **CAND-02**: Existing pull-request and CI evidence is tied to the SHA it tested. Evidence from the older Phase 254 draft does not count as verification of the full candidate.

### Package release

- [x] **PKG-01**: The linked release output agrees across Release Please configuration and manifest, all three package `@version` values and dependencies, package changelogs and release notes, and the release runbook. The readiness dry-run finds all three packages and does not truncate the commit window. A read-only readiness dry-run on `main` at `9e25c4049` passed all six assertions; that tree is identical to candidate `226d936d2`. It plans 1.7.0 → 1.8.0 for all three packages with no truncation, and `Release manifest SSOT` passed on the exact SHA. See the [Phase 274 re-verification](phases/274-linked-packages-and-migration-readiness/274-VERIFICATION.md).

### Migration delivery

- [x] **MIG-01**: The release includes the Event UTC migration and host instructions that explain how to apply it, that it corrects new writes, and that historical rows may retain timezone shifts. The packaged install path is verified.

### Release verification

- [x] **GATE-01** *(Passed with known limits)*: Required deterministic CI and release checks pass against the exact candidate revision. Confirmed failures are fixed at their cause; required checks and coverage are not weakened. All required hosted jobs pass on `226d936d2`. **Known limit, accepted by the maintainer on 2026-12-10 ("Accept as limits and archive"):** coverage preservation is not evidenced for six tests that left default hosted execution during the repair. Four lineage tests skip on filtered history (commit `47c5344d2`) and two catalog evidence-capture tests are opt-in (commit `eb1de432a`). These six tests were not run on `226d936d2`; accepting the limit is not a test result. A periodic run is tracked in `SEED-261210-wpy`. See the [Phase 275 verification](phases/275-exact-candidate-gates-and-blocker-closure/275-VERIFICATION.md), which still records `gaps_found` as written.
- [x] **GATE-02**: Provider evidence follows the existing release trigger and policy. Required provider checks are completed; skipped or unavailable external checks are recorded as limits and are not reported as passes. Stripe test-mode parity and the provider-proof jobs passed on `226d936d2` through the existing `workflow_dispatch` path; pull requests skip them by design. Only test mode was used.

### Release handoff

- [x] **HAND-01**: The release handoff identifies the exact candidate, linked package versions, verification evidence, migration steps, known limits, measured CI critical path, and a clear ship/hold recommendation. Public merge and package publication remain a separate release decision. The handoff tracks the release recommendation; it does not satisfy the other release gates. See the [Phase 276 handoff](phases/276-release-decision-handoff/276-RELEASE-HANDOFF.md).

## Future Requirements

None added by this milestone.

## Out of Scope

| Feature | Reason |
|---------|--------|
| New billing capabilities or unrelated product changes | The project remains stable-core; no new adopter failure or strategy change opened product scope. |
| Admin UI redesign or polish | The v1.73 baseline was accepted; reopen UI work only for a reproduced blocker or adopter need. |
| Public merge and Hex publication | This milestone prepares a candidate and readiness decision; publishing requires the separate release decision. |
| Unmeasured CI optimization or new dependencies | Preserve gate strength and make only changes supported by measured critical-path evidence. |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| CAND-01 | 273 | Complete |
| CAND-02 | 273 | Complete |
| PKG-01 | 274 | Complete |
| MIG-01 | 274 | Complete |
| GATE-01 | 275 | Complete (passed with known limits) — all required hosted jobs pass on `226d936d2`; six tests outside default hosted CI were accepted as limits, not run |
| GATE-02 | 275 | Complete |
| HAND-01 | 276 | Complete |

**Coverage:**
- v1.74 requirements: 7 total
- Mapped to phases: 7
- Unmapped: 0

---
*Requirements defined: 2026-12-03*  
*Last updated: 2026-12-10 at v1.74 close; GATE-01 accepted as passed-with-known-limits*
