---
phase: "274"
slug: "linked-packages-and-migration-readiness"
status: verified
# Count of open threats at or above the configured high threshold.
threats_open: 0
asvs_level: 1
created: "2026-12-05"
---

# Phase 274 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Candidate source to Hex archives | A frozen Git tree is turned into three local package archives and metadata evidence. | Source files, package manifests, version and dependency metadata, archive bytes. |
| Core archive to host migration | Migration bytes leave the package archive and are copied into a temporary host's migration directory. | Migration SQL/source bytes and SHA-256 identity. |
| Disposable host to PostgreSQL and filesystem | A temporary Repo applies migrations in a uniquely owned local database and task-scoped directory. | Schema changes, synthetic timestamps, non-secret command output, DB connection settings. |
| Local readiness to remote release systems | Local package evidence could be misrepresented as a remote Release Please result. | Candidate SHA and release-readiness claims; no remote operation was performed. |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-274-01 | Spoofing / Tampering | Candidate snapshot, manifest and archive evidence | high | mitigate | Frozen full source SHA `7703ad59eb3b1343b15dbe27227a255bce7a7c29`; three actual archive builds and metadata/payload inspection; local and remote evidence are clearly separated. | closed |
| T-274-02 | Tampering / Elevation of privilege | Temporary archive/host helpers and cleanup | high | mitigate | Archive migration bytes were compared to the committed source; missing/changed controls failed; the unique database, owner marker and exact temp paths were removed and verified absent. | closed |
| T-274-03 | Information disclosure | Temporary logs and evidence | medium | mitigate | No GitHub token or package installation was used; retained records contain release metadata and test outcomes; temporary logs and build output were removed. | closed |
| T-274-04 | Repudiation | Verification and Phase 275 handoff | medium | mitigate | Verification records bind package hashes, migration SHA, command results, frozen candidate identity, cleanup and unavailable remote evidence. | closed |
| T-274-05 | Denial of service | Local package builds and fixture sessions | low | accept | Sequential local checks used owned output and a disposable database. Concurrent/interrupted migration behavior was not tested and is accepted only as a limitation of this bounded local-readiness phase. | closed |
| T-274-SC | Tampering | Package-manager install boundary | high | mitigate | Existing locked dependency sources were reused; no package or dependency install was performed. | closed |

*Statuses: closed; open; open below the high threshold (non-blocking).*
*Severity: critical > high > medium > low — only open threats at or above the configured high threshold count toward `threats_open`.*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party).*

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-274-01 | T-274-05 | This phase proves local package and migration readiness. It does not establish behavior under concurrent or interrupted migration execution; no such stress experiment was required or run. | Project owner (approved Phase 274 plan) | 2026-12-05 |

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-05 | 6 | 6 | 0 | The agent (ASVS L1 artifact review) |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-05
