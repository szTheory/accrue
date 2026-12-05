# Requirements: Accrue — v1.74 Release Readiness and Candidate Integration

**Defined:** 2026-12-03  
**Core Value:** A Phoenix developer can install Accrue and its companion admin UI and launch a real SaaS with subscription billing on day one, without avoidable integration or release risk.

## v1.74 Requirements

### Candidate source

- [x] **CAND-01**: A maintainer can identify the exact candidate base, head, and source diff. The candidate includes all completed work since the v1.7.0 release — v1.68 through v1.73 and the Event UTC migration — with no unexplained package changes.
- [x] **CAND-02**: Existing pull-request and CI evidence is tied to the SHA it tested. Evidence from the older Phase 254 draft does not count as verification of the full candidate.

### Package release

- [ ] **PKG-01**: The linked release output agrees across Release Please configuration and manifest, all three package `@version` values and dependencies, package changelogs and release notes, and the release runbook. The readiness dry-run finds all three packages and does not truncate the commit window. Local contracts and archives are verified; the exact-candidate remote dry-run, target version, and nontruncation remain unavailable. See the [Phase 274 verification report](phases/274-linked-packages-and-migration-readiness/274-VERIFICATION.md).

### Migration delivery

- [x] **MIG-01**: The release includes the Event UTC migration and host instructions that explain how to apply it, that it corrects new writes, and that historical rows may retain timezone shifts. The packaged install path is verified.

### Release verification

- [ ] **GATE-01**: Required deterministic CI and release checks pass against the exact candidate revision. Confirmed failures are fixed at their cause; required checks and coverage are not weakened.
- [ ] **GATE-02**: Provider evidence follows the existing release trigger and policy. Required provider checks are completed; skipped or unavailable external checks are recorded as limits and are not reported as passes.

### Release handoff

- [ ] **HAND-01**: The release handoff identifies the exact candidate, linked package versions, verification evidence, migration steps, known limits, measured CI critical path, and a clear ship/hold recommendation. Public merge and package publication remain a separate release decision.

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
| PKG-01 | 274 | Partial — remote readiness unavailable |
| MIG-01 | 274 | Complete |
| GATE-01 | 275 | Pending |
| GATE-02 | 275 | Pending |
| HAND-01 | 276 | Pending |

**Coverage:**
- v1.74 requirements: 7 total
- Mapped to phases: 7
- Unmapped: 0

---
*Requirements defined: 2026-12-03*  
*Last updated: 2026-12-05 after roadmap approval*
