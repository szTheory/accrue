---
phase: "273"
slug: "candidate-lineage-and-source-reconciliation"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-05"
---

# Phase 273 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| CLI revision input → Git | Only full commit SHAs enter argv-based Git operations; the shell is disabled. | Revision strings |
| Git byte stream → inventory | NUL-delimited status/path records must remain exact; undecodable filenames fail closed. | Git path bytes and statuses |
| Ledger reference → phase evidence | Evidence stays repository-relative, archive-resolved, digest-bound and protected against symlink escape. | Local evidence paths and file bytes |
| Historical workflow evidence → release readiness | Each PR/CI outcome remains bound to the exact tested full SHA and cannot transfer to the candidate. | Tested SHA, run ID and conclusion |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-273-01 | Tampering | Git revision invocation | high | mitigate | Full-SHA validation, argv array, `shell: false`, and malformed-SHA controls in the focused suite. | closed |
| T-273-02 | Tampering | NUL path parser and tuple comparison | high | mitigate | NUL-delimited byte parsing, explicit invalid-UTF-8 rejection, complete tuple equality, and real Git rename/unusual-path fixtures. | closed |
| T-273-03 | Spoofing | Provenance and historical CI evidence | high | mitigate | Same-phase completion identity and status checks, immutable evidence digests, exact SHA/run-ID/outcome checks, and corrupt-ledger controls. Explicit `--check` arguments remain active even when `NODE_TEST_CONTEXT=1`; the retargeted-ledger negative control exits 1 and prints `candidate lineage: FAIL`. | closed |
| T-273-04 | Tampering | Evidence reference resolution | medium | mitigate | Archive-aware resolution, repository containment, symlink-escape rejection, and missing/ambiguous-path controls. | closed |
| T-273-05 | Denial of service | Git subprocess and inventory input | low | accept | Local repository data is trusted; commands have a 30-second timeout and bounded output buffer, and fail visibly on limits. The accepted consequence is a failed local check that must be rerun after diagnosing the input size. | closed — accepted below the high blocking threshold |
| T-273-SC | Tampering | Package installation | high | mitigate | The phase adds no dependency and invokes no package installation; Git and Node standard libraries provide the implementation. | closed |

*Status: open · closed · closed — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above the configured high threshold count toward `threats_open`.*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| R-273-01 | T-273-05 | Oversized local repository input can exceed bounded Git execution limits; the check fails closed and reports an error without accepting partial evidence. | Phase plan | 2026-12-05 |

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-05 | 6 | 6 | 0 | Codex — plan-time register, ASVS L1 |
| 2026-12-07 | 6 | 6 | 0 | Codex — re-audit after entrypoint fix, ASVS L1 |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-05
