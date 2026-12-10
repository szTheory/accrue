# Phase 273: Candidate Lineage and Source Reconciliation - Research

**Researched:** 2026-12-05
**Domain:** Git source lineage, repository path inventory, and release evidence reconciliation
**Confidence:** HIGH

<user_constraints>
## User Constraints (from CONTEXT.md)

**Verbatim source:** [VERIFIED: .planning/phases/273-candidate-lineage-and-source-reconciliation/273-CONTEXT.md:7-9, 13-37, 72-76]

SOURCE_f07b2d61_START

### Phase Boundary

Identify the published 1.7.0 baseline, the current local source-lineage snapshot, the three linked package roots, and a complete path-level inventory of changes since that baseline. Reconcile every package source change with completed v1.68–v1.73 phase or Event UTC quick-task evidence, or record an explicit disposition. Keep the older Phase 254 PR/CI evidence bound to the SHA it tested. Any new public branch, PR, or workflow dispatch is a separate outward-facing action and is not authorized by this phase.

### Locked Decisions

#### Candidate lineage
- Use the shared published package release tag accrue-v1.7.0 at 20a3982c2b0fe834773efcd7be803d19981a2b26 as the comparison base. The accrue, accrue_admin, and accrue_portal 1.7.0 tags point to this same commit. — **Reversibility:** costly — changing the base would change the complete source diff and its path-level attribution.
- Record local HEAD fba997d62ebda741350fe0c5cd8f7829bb1bbe4d on gsd/phase-252-production-backed-subscription-stories as this phase's candidate source snapshot. It is 1,313 commits after the published package tag and includes the completed v1.68–v1.73 source line plus the Event UTC quick task. Phase 274 will change package release metadata; therefore its resulting exact head must supersede this snapshot for release checks. — **Reversibility:** costly — exact-candidate CI evidence must name the immutable SHA actually tested.
- Do not use origin/main or PR #58's older head as a substitute for the package release tag or current candidate snapshot.

#### Package and repository inventory
- Cover all tracked paths under accrue/, accrue_admin/, and accrue_portal/, including production code, tests, migration, package metadata, assets, and generated or temporary files; classify each path by role and disposition.
- Map package source changes to completed phase or quick-task evidence. Commit history can corroborate the mapping but is not sufficient evidence on its own.
- Keep all changed paths outside the three package roots in a separate repository-change disposition so unrelated or unexplained changes remain visible.
- The candidate package boundary is the three linked packages; no product capability or public API expansion is included.

#### Prior CI and external actions
- PR #58 remains a Phase 254 draft, not for merge. Its live head is 48500df706abda8afbf760c49bf5fb0f18f00625, distinct from the current local candidate snapshot. The CI workflow failed in run 41763455384; AccrueAdmin Browser UAT passed in run 41763455382. Both results remain evidence about that exact PR head only.
- Do not push a new branch, update PR #58, open another PR, or dispatch remote workflows in Phase 273. If an exact-head remote run is required later, identify the proposed operation and stop for explicit approval before it happens.
- Public merge and Hex publication remain outside this milestone.

#### Decided autonomously
- Keep non-package repository changes in a separate disposition list instead of mixing them into the package-source mapping — this grouping is cheap to change before the inventory is consumed.

### the agent's Discretion
- Choose the smallest reviewable inventory representation that preserves exact paths, package ownership, source role, provenance, and disposition.
- Derive repeated source-to-phase mappings from canonical repository and phase evidence rather than copying the same explanation for every file.

### Deferred Ideas (OUT OF SCOPE)
- Creating or pushing a release-candidate branch, opening a new draft PR, or dispatching public CI; revisit only if the exact-candidate verification plan requires it and the owner explicitly authorizes the outward-facing action.
- Public merge and Hex publication.

SOURCE_f07b2d61_END
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CAND-01 | SOURCE_2e0b5c31_START A maintainer can identify the exact candidate base, head, and source diff. The candidate includes all completed work since the v1.7.0 release — v1.68 through v1.73 and the Event UTC migration — with no unexplained package changes. SOURCE_2e0b5c31_END | Pin both full object IDs, compare their trees, inventory every path under the three package roots, map each source path to milestone/quick-task records, and explicitly disposition repository paths outside the package roots. [VERIFIED: .planning/REQUIREMENTS.md:10] |
| CAND-02 | SOURCE_19d4a6be_START Existing pull-request and CI evidence is tied to the SHA it tested. Evidence from the older Phase 254 draft does not count as verification of the full candidate. SOURCE_19d4a6be_END | Record each PR/workflow result with its tested SHA and outcome; do not transfer the Phase 254 result to the pinned Phase 273 candidate. [VERIFIED: .planning/REQUIREMENTS.md:11] |

</phase_requirements>

## Summary

Phase 273 is a local source-traceability and evidence-recording task, not a product-feature change. Use the exact published release tag as the base and the locked local snapshot as the candidate; Phase 274's release-metadata update will require its own exact successor SHA for release checks. The source context states: SOURCE_aa816f4c_START “Use the shared published package release tag accrue-v1.7.0 at 20a3982c2b0fe834773efcd7be803d19981a2b26 as the comparison base.” SOURCE_aa816f4c_END and SOURCE_68b510ca_START “Record local HEAD fba997d62ebda741350fe0c5cd8f7829bb1bbe4d on gsd/phase-252-production-backed-subscription-stories as this phase's candidate source snapshot.” SOURCE_68b510ca_END [VERIFIED: .planning/phases/273-candidate-lineage-and-source-reconciliation/273-CONTEXT.md:17-18; git rev-parse confirms the three release tags resolve to the same base object and the candidate resolves as a commit].

The exact comparison contains 407 changed package paths: 17 in accrue/, 388 in accrue_admin/, and 2 in accrue_portal/. This matches the phase context's quote: SOURCE_77c9eab1_START “The initial accrue-v1.7.0...HEAD path scan contains 407 package paths: 17 under accrue/, 388 under accrue_admin/, and 2 under accrue_portal/.” SOURCE_77c9eab1_END The path counts establish inventory size only; each row still needs a role and disposition. [VERIFIED: .planning/phases/273-candidate-lineage-and-source-reconciliation/273-CONTEXT.md:65-66; git diff --name-only -z between the pinned tag and candidate]

The same scoping scan reports: SOURCE_9d410fc8_START “It also contains 9,098 .planning/ paths and 317 other paths. These are scoping counts only; classify their role before claiming a path is shipped package content.” SOURCE_9d410fc8_END The separate repository-change disposition therefore needs to preserve the full path set while grouping repeated explanations. [VERIFIED: .planning/phases/273-candidate-lineage-and-source-reconciliation/273-CONTEXT.md:65-66; exact pinned-tree diff confirms the counts]

**Primary recommendation:** Maintain one complete path ledger with one row per changed path, group repeated source-to-phase explanations in a compact evidence map, and keep non-package paths in a separate disposition section or linked artifact. Re-derive the path set from the two pinned commits and verify that the ledger has neither missing nor extra paths. [VERIFIED: .planning/phases/273-candidate-lineage-and-source-reconciliation/273-CONTEXT.md:22-24, 36-37; CITED: git-scm.com/docs/diff-options]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Candidate identity and exact tree comparison | Repository / source control | — | The phase boundary is a pair of immutable Git objects, not a runtime application feature. [VERIFIED: 273-CONTEXT.md:16-19; CITED: git-scm.com/docs/git-rev-parse] |
| Changed-path inventory and package ownership | Repository / source control | Local planning artifacts | The changed paths are partitioned by the three linked package roots and by all other repository paths. [VERIFIED: 273-CONTEXT.md:21-25] |
| Source-to-milestone evidence mapping | Local planning artifacts | Repository / source control | Completed phase plans, summaries, and verification records establish provenance; Git history is corroborating evidence only. [VERIFIED: 273-CONTEXT.md:22-24, 44-52] |
| Prior PR and CI status | Existing release evidence | — | Each result belongs to the immutable SHA actually tested; this task does not create new remote evidence. [VERIFIED: 273-CONTEXT.md:27-30] |

## Standard Stack

### Core

| Tool | Version | Purpose | Why Standard |
|------|---------|---------|--------------|
| Git CLI | 2.41.0 available in this workspace on 2026-12-05 | Resolve full commit IDs and derive changed paths/statuses from two committed trees. [VERIFIED: local git --version; CITED: git-scm.com/docs/git-rev-parse and git-scm.com/docs/diff-options] | The required source boundary is already expressed as Git tags and commit IDs; no additional dependency is needed. [VERIFIED: 273-CONTEXT.md:16-24] |
| Node.js built-ins | v22.14.0 available in this workspace on 2026-12-05 | Optional one-off ledger validation or focused path-parser tests using the repository's existing Node tooling. [VERIFIED: local node --version; scripts/ci/phase_evidence_path.mjs:1-9, 74-89] | Existing repository verification code uses node:assert and node:test; a custom package is unnecessary for this evidence task. [VERIFIED: scripts/ci/collect_repository_inventory.mjs:1-9] |

### Supporting

| Tool or format | Version | Purpose | When to Use |
|----------------|---------|---------|-------------|
| Markdown and JSON | — | Present a compact human-readable summary and, if machine checking is useful, a structured path ledger. [VERIFIED: .planning/milestones/v1.62-phases/230-reviewable-history-integration/230-DISPOSITIONS.md:1-5; 230-DISPOSITIONS.json:1-11] | Choose the smallest format that preserves every exact path and lets an automated check compare the ledger with the Git diff. |
| Archive-aware phase evidence resolver | Existing repository script | Locate completed milestone evidence without assuming the phase still lives under the active .planning/phases tree. [VERIFIED: scripts/ci/phase_evidence_path.mjs:29-47] | Use when referencing an archived phase summary or verification record. |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Full object IDs and a tree-to-tree diff | Mutable branch names, origin/main, or the older PR head | Moving refs can change the inventory; the phase decisions explicitly disallow these substitutes. [VERIFIED: 273-CONTEXT.md:17-19] |
| NUL-delimited machine-readable path/status output | Newline-split or manually copied path lists | Newline splitting can misread unusual filenames; Git documents -z as NUL-delimited and unquoted path output. [CITED: git-scm.com/docs/diff-options] |

**Installation:** None. Do not add an external package for this phase; local Git and the existing Node runtime are sufficient. [VERIFIED: phase scope in 273-CONTEXT.md:7-10, 21-25; .planning/REQUIREMENTS.md:10-11]

## Architecture Patterns

### System Architecture Diagram

~~~text
Published package tag ─┐
                       ├─> Resolve and pin exact Git commits
Local candidate SHA ───┘             │
                                     v
                       Tree-to-tree changed-path/status scan
                                     │
                   ┌─────────────────┴──────────────────┐
                   v                                    v
    Three package-root path rows           All other changed paths
                   │                                    │
                   v                                    v
      Role + source evidence group          Separate repository-change
      + explicit disposition                disposition
                   │                                    │
                   └─────────────────┬──────────────────┘
                                     v
                    Complete ledger + concise summary
~~~

The diagram describes the recommended evidence flow; Git's documented revision and diff commands supply the path set, and the locked scope supplies the package partition. [CITED: git-scm.com/docs/git-diff and git-scm.com/docs/diff-options; VERIFIED: 273-CONTEXT.md:21-24]

### Recommended Project Structure

Keep this phase's deliverable inside its phase evidence directory. Prefer a compact overview plus a canonical structured ledger if the full non-package disposition is too large for one readable Markdown table; do not duplicate the same phase rationale on every row. [VERIFIED: phase init output; 273-CONTEXT.md:36-37]

Suggested ledger fields:

| Field | Purpose |
|-------|---------|
| path | Exact repository-relative path. |
| package_owner | One of the three linked package roots, or the repository-level disposition group. |
| git_status | Added, modified, deleted, renamed, copied, or type change as emitted by Git. [CITED: git-scm.com/docs/git-diff] |
| role | Production, test, migration, package metadata, asset, documentation, generated/temporary, or other. This is a proposed classification vocabulary based on the required source roles. [VERIFIED: 273-CONTEXT.md:22] |
| evidence_group | Link to a shared phase/quick-task provenance explanation. |
| disposition | Explicitly included, supporting/test-only, generated, unrelated, superseded, or unresolved, with a short reason. These labels are proposed; every changed path still needs an explicit outcome. [VERIFIED: 273-CONTEXT.md:22-25] |

### Pattern 1: Pin identity before inventory

**What:** Resolve the locked tag and candidate to commit objects before running the path scan. Git documents --verify and the ^{commit} peel for checking revision identity. [CITED: git-scm.com/docs/git-rev-parse]

**When to use:** Every comparison or evidence reference in this phase; do not let an alias such as HEAD silently change the candidate.

**Example:**

~~~bash
BASE=<locked-full-base-sha>
CANDIDATE=<locked-full-candidate-sha>
git rev-parse --verify "$BASE^{commit}"
git rev-parse --verify "$CANDIDATE^{commit}"
git diff --name-status -z --find-renames "$BASE" "$CANDIDATE" -- "$PACKAGE_ROOT_1" "$PACKAGE_ROOT_2" "$PACKAGE_ROOT_3"
~~~

The context locks the root names as: SOURCE_4ad87bf9_START “accrue/, accrue_admin/, and accrue_portal/” SOURCE_4ad87bf9_END [VERIFIED: 273-CONTEXT.md:22]. Git documents --name-status, NUL-safe -z output, and rename detection. [CITED: git-scm.com/docs/diff-options]

### Pattern 2: Group provenance, preserve path coverage

**What:** Keep a row per changed package path, but point repeated explanations to a shared evidence group derived from the completed phase or quick-task summary and verification artifact. Use history to locate likely owners, then confirm the mapping against canonical phase evidence. [VERIFIED: 273-CONTEXT.md:22-24, 44-52]

**When to use:** Multiple changed paths came from the same completed milestone or source change.

**Example:**

~~~text
path row A ─┐
path row B ─┼─> evidence group: completed phase summary + verification
path row C ─┘
                  └─> commit history listed as corroboration, not sole proof
~~~

Use the project resolver when linking archived evidence; it checks active and archived locations and rejects missing or ambiguous matches. [VERIFIED: scripts/ci/phase_evidence_path.mjs:29-47]

### Anti-Patterns to Avoid

- Treating a changed commit subject as sufficient path provenance; the locked decision requires phase/quick-task evidence, with history only corroborating it. [VERIFIED: 273-CONTEXT.md:22-24]
- Treating PR #58's CI or Browser UAT as candidate verification; its head is different from the locked local source snapshot. [VERIFIED: 273-CONTEXT.md:27-29, 65-67]
- Excluding tests, migrations, assets, package metadata, or generated/temporary files from the package inventory just because they are not production code. [VERIFIED: 273-CONTEXT.md:21-24]
- Using newline-delimited shell parsing for a path set that must remain exact. [CITED: git-scm.com/docs/diff-options]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Git object identity checks | A custom SHA/ref resolver | git rev-parse --verify with commit peeling | Git already validates that the supplied revision resolves to a commit object. [CITED: git-scm.com/docs/git-rev-parse] |
| Changed path/status detection | A custom file crawler or parser over git log prose | git diff --name-status -z over the two exact commits | The diff is the authoritative tree comparison; -z preserves unusual pathname bytes and status output identifies renames. [CITED: git-scm.com/docs/diff-options] |
| Archived phase evidence lookup | Hard-coded guesses about current versus archived directories | scripts/ci/phase_evidence_path.mjs | The repository resolver finds the unique active/archive artifact and fails for missing or ambiguous matches. [VERIFIED: scripts/ci/phase_evidence_path.mjs:29-47] |
| File-by-file repeated rationale | Duplicate prose on every row | Shared evidence groups plus an exact-path row for every changed path | This follows the locked discretion while keeping the full path coverage reviewable. [VERIFIED: 273-CONTEXT.md:36-37] |

**Key insight:** The ledger has two distinct jobs: prove that every changed path is represented, and prove why each package source path belongs in the candidate. A matching path count cannot prove source provenance, and commit history alone cannot prove the reason for a path. [VERIFIED: 273-CONTEXT.md:21-24, 65-66]

## Common Pitfalls

### Pitfall 1: Letting a mutable checkout define the candidate

**What goes wrong:** A later planning commit or release-metadata edit changes what HEAD refers to, silently changing the source inventory. [VERIFIED: 273-CONTEXT.md:18]

**Why it happens:** Branch names are movable references; the release workflow is expected to add package metadata after this phase. [CITED: git-scm.com/docs/git-rev-parse; VERIFIED: 273-CONTEXT.md:18]

**How to avoid:** Use the full candidate object recorded in context for the Phase 273 inventory. The current checkout has planning-only changes after that snapshot, so resolve the pinned object instead of using HEAD shorthand. [VERIFIED: 273-CONTEXT.md:18; current local git diff of the pinned candidate to checkout]

**Warning signs:** A report uses HEAD, origin/main, PR #58, or a short SHA where the locked object ID should appear. [VERIFIED: 273-CONTEXT.md:18-19]

### Pitfall 2: Counting paths without classifying them

**What goes wrong:** The large .planning and repository-level portions can be misreported as shipped package content or disappear from the audit. [VERIFIED: 273-CONTEXT.md:24, 65-66]

**Why it happens:** A package-only summary does not explain all other changed repository paths; raw counts do not explain file roles. [VERIFIED: 273-CONTEXT.md:22-24]

**How to avoid:** Keep package rows and repository-level dispositions separate, but preserve exact path membership and explicit dispositions for both. [VERIFIED: 273-CONTEXT.md:22-24]

**Warning signs:** Paths are omitted solely because they are planning files, generated files, tests, assets, or appear unrelated. [VERIFIED: 273-CONTEXT.md:22-24, 65-66]

### Pitfall 3: Promoting old PR evidence to candidate evidence

**What goes wrong:** A prior check is presented as evidence about a different source revision. [VERIFIED: .planning/REQUIREMENTS.md:11; 273-CONTEXT.md:27-29]

**Why it happens:** The Phase 254 run records contain passing owner jobs while the overall workflow also records non-owner reds; a summary that omits run-level versus job-level status can misstate the result. The archived verifier explicitly records two overall CI reds while saying neither required owner failed. [VERIFIED: .planning/milestones/v1.68-phases/254-recurring-quality-reviewed-fixes-and-curation/254-VERIFICATION.md:184-187, 286]

**How to avoid:** Preserve the exact tested SHA alongside each run ID and outcome. The Phase 254 evidence places both workflow results on SOURCE_35c2d6f1_START “48500df706abda8afbf760c49bf5fb0f18f00625” SOURCE_35c2d6f1_END; the phase context says neither result establishes readiness for the full candidate. [VERIFIED: .planning/milestones/v1.68-phases/254-recurring-quality-reviewed-fixes-and-curation/254-UAT.md:330-338; 273-CONTEXT.md:27-29, 67]

**Warning signs:** Any evidence row has a status but no tested SHA, or describes the old workflow result as a candidate pass. [VERIFIED: .planning/REQUIREMENTS.md:11]

### Pitfall 4: Losing rename or unusual-path information

**What goes wrong:** A path is dropped or split incorrectly while turning Git output into an inventory. [CITED: git-scm.com/docs/diff-options]

**Why it happens:** Newline parsing and name-only output lose status or do not represent rename source/destination clearly. [CITED: git-scm.com/docs/diff-options]

**How to avoid:** Capture name-status with -z, preserve the Git status, and test any parser against a scratch Git repository with rename and unusual-name cases. Project guidance requires exercising Git fixtures in a temporary repository rather than in the live working tree. [CITED: git-scm.com/docs/diff-options; VERIFIED: CLAUDE.md:216-231]

**Warning signs:** The final ledger matches a count but has not been set-compared against the exact Git path/status output. [VERIFIED: 273-CONTEXT.md:22, 65-66]

## Code Examples

### Exact candidate path scan

~~~bash
git rev-parse --verify "$BASE^{commit}"
git rev-parse --verify "$CANDIDATE^{commit}"
git diff --name-status -z --find-renames "$BASE" "$CANDIDATE" -- "$PACKAGE_ROOT_1" "$PACKAGE_ROOT_2" "$PACKAGE_ROOT_3"
~~~

The Git documentation describes verifying a single commit-ish and supports two-commit diffs, name-status records, rename detection, and NUL-delimited path output. [CITED: git-scm.com/docs/git-rev-parse; git-scm.com/docs/git-diff; git-scm.com/docs/diff-options]

### Archived evidence lookup

~~~bash
node scripts/ci/phase_evidence_path.mjs <phase-slug> <artifact>
~~~

The existing resolver validates the artifact path, searches active and archived phase directories, and reports missing or ambiguous matches instead of guessing. [VERIFIED: scripts/ci/phase_evidence_path.mjs:20-47, 55-63]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Branch names or abbreviated revisions as source identity | Full commit IDs resolved as commits before diffing | Current Git object workflow | Makes the candidate identity stable even if a branch moves. [CITED: git-scm.com/docs/git-rev-parse; VERIFIED: 273-CONTEXT.md:17-19] |
| Human-copied filenames or newline-delimited output | Git name-status with NUL-delimited paths and an exact-set check | Current Git diff options | Preserves status and path boundaries for the reviewed diff. [CITED: git-scm.com/docs/diff-options] |
| Treating a successful PR check as source-independent proof | Bind each check to the SHA it actually tested | Required by the current candidate requirements | Prevents old Phase 254 evidence from closing CAND-02 for this candidate. [VERIFIED: .planning/REQUIREMENTS.md:10-11] |

**Deprecated/outdated:**

- Use of origin/main or the older PR head as the package diff base: explicitly excluded by the phase decisions. [VERIFIED: 273-CONTEXT.md:17-19]
- Treating Phase 254's PR/CI result as proof of the current candidate: the requirements explicitly reject that transfer. [VERIFIED: .planning/REQUIREMENTS.md:11]

## Assumptions Log

> No unresolved technical assumptions. The proposed ledger plus grouped evidence map is a recommendation in the user-authorized discretion area, and exact fields are specified by the locked scope. [VERIFIED: 273-CONTEXT.md:22-24, 36-37]

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| — | None | — | — |

## Open Questions

No blocking question remains. The candidate source SHA is locked, and the current checkout contains planning-only changes beyond it; Phase 273 should still scan the pinned source object, while Phase 274's resulting head supersedes it for release checks. [VERIFIED: 273-CONTEXT.md:18; current local git diff of the pinned candidate to checkout]

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Git | Exact object resolution and tree diff | Yes | 2.41.0 | No reliable fallback for the committed-tree comparison. |
| Node.js | Optional repository-local evidence/path verification | Yes | v22.14.0 | Git CLI output and direct artifact inspection. |

No remote service or package registry is required to build the Phase 273 inventory. [VERIFIED: 273-CONTEXT.md:7-10, 27-30]

## Validation Architecture

**Nyquist validation:** enabled; the project config contains the exact value SOURCE_ba1ef079_START "nyquist_validation": true SOURCE_ba1ef079_END. [VERIFIED: .planning/config.json:19]

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Node.js built-in node:test for an optional focused inventory/parser check. [VERIFIED: scripts/ci/collect_repository_inventory.mjs:7-9] |
| Config file | None required for a one-off verifier; existing repository tests use direct node --test invocation. [VERIFIED: scripts/ci/phase_evidence_path.mjs:74-89] |
| Quick run command | The phase's deterministic ledger-versus-Git verifier, using the pinned base and candidate. Select its concrete command in PLAN.md. |
| Full suite command | Not needed for the evidence-only phase; run only the targeted repository-backed validation. [VERIFIED: .planning/REQUIREMENTS.md:10-11; CLAUDE.md:203-207] |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CAND-01 | Ledger path/status set equals the exact base-to-candidate Git diff; every package path has a role, source evidence group, and explicit disposition. [VERIFIED: .planning/REQUIREMENTS.md:10; 273-CONTEXT.md:21-24] | Repository-backed assertion | A one-off verifier compares the ledger path/status set with git diff --name-status -z for the pinned commits and checks every required field. | Create during phase if no suitable checker is already in scope. |
| CAND-02 | Every recorded PR/CI result names the tested SHA and retains its own outcome; older Phase 254 evidence is not marked as candidate verification. [VERIFIED: .planning/REQUIREMENTS.md:11; 273-CONTEXT.md:27-29] | Structured evidence assertion | Validate the evidence rows against their source record SHA and reject a transfer to the Phase 273 candidate. | Create during phase if the chosen ledger format is machine-readable. |

### Sampling Rate

- **Per task commit:** Run the focused ledger/path-set verifier after each ledger or mapping change.
- **Per wave merge:** Re-run the exact path and evidence assertions for the completed inventory.
- **Phase gate:** Confirm both CAND requirements are represented in the final automated UAT and phase verification.

### Wave 0 Gaps

- [ ] Define the ledger's data shape and its expected source-role/disposition fields.
- [ ] Add or prepare a focused verifier that re-derives the changed path set from the pinned Git objects.
- [ ] If implementing a path parser, cover rename and unusual filenames in a disposable scratch repository; clean its temporary files after the check. [VERIFIED: CLAUDE.md:216-231]

## Security Domain

ASVS 5.0.0 is the stable OWASP ASVS release, and its current taxonomy places Input Validation in V2.2. This phase has no new web endpoint, session, identity, or secret-storage surface; the relevant control is validating path and revision inputs if a local inventory verifier is written. [CITED: asvs.owasp.org; cornucopia.owasp.org/taxonomy/asvs-5.0/02-validation-and-business-logic/02-input-validation]

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2.2 Input Validation | Yes, for local path and revision arguments | Validate against a full-commit pattern and normalized repository-relative path rules; pass Git arguments as an argv array and use NUL-delimited path records. [CITED: cornucopia.owasp.org/taxonomy/asvs-5.0/02-validation-and-business-logic/02-input-validation; VERIFIED: scripts/ci/collect_repository_inventory.mjs:25-30] |
| Authentication, session management, and access control | No new surface | The phase writes local release evidence and does not add an application or remote workflow. [VERIFIED: 273-CONTEXT.md:7-10, 27-30] |
| Cryptographic storage | No new surface | No secrets or application data are introduced by the source inventory. [VERIFIED: phase scope in 273-CONTEXT.md:7-10, 21-25] |

### Known Threat Patterns for the local inventory verifier

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Command injection from path/revision text | Tampering | Use child-process argument arrays with shell disabled, validate the SHA/path, and do not concatenate values into a shell command. The repository's inventory code invokes Git through argv and validates full SHAs and relative paths. [VERIFIED: scripts/ci/collect_repository_inventory.mjs:25-30; scripts/ci/verify_repository_inventory.mjs:46] |
| Path boundary confusion or truncation | Tampering | Parse Git's NUL-delimited status output without splitting on newlines; compare the complete path set with the ledger. [CITED: git-scm.com/docs/diff-options] |

## Sources

### Primary (HIGH confidence)

- .planning/phases/273-candidate-lineage-and-source-reconciliation/273-CONTEXT.md — locked base/head, package roots, scope counts, PR/CI boundary, and phase evidence sources. [VERIFIED: lines 7-78]
- .planning/REQUIREMENTS.md — exact acceptance language and phase mapping for CAND-01 and CAND-02. [VERIFIED: lines 8-11, 43-48]
- .planning/milestones/v1.68-phases/254-recurring-quality-reviewed-fixes-and-curation/254-VERIFICATION.md and 254-UAT.md — older run-level and job-level status with tested SHA. [VERIFIED: 254-VERIFICATION.md:184-187, 286; 254-UAT.md:330-338]
- scripts/ci/phase_evidence_path.mjs — archive-aware evidence resolution and path validation. [VERIFIED: lines 20-47, 55-89]
- .planning/milestones/v1.62-phases/230-reviewable-history-integration/230-DISPOSITIONS.json and 230-DISPOSITIONS.md — existing structured-plus-readable disposition pattern. [VERIFIED: 230-DISPOSITIONS.json:1-11; 230-DISPOSITIONS.md:1-9, 49-53]

### Secondary (MEDIUM confidence)

- [Git diff options](https://git-scm.com/docs/diff-options) — name-status output, NUL-safe path formatting, and rename detection.
- [Git diff](https://git-scm.com/docs/git-diff) — two-commit comparisons and path-limited diff examples.
- [Git rev-parse](https://git-scm.com/docs/git-rev-parse) — verifying and peeling revision names to commits.
- [OWASP ASVS](https://asvs.owasp.org/) and [ASVS 5.0 Input Validation](https://cornucopia.owasp.org/taxonomy/asvs-5.0/02-validation-and-business-logic/02-input-validation) — current standard version and the applicable positive-validation guidance.

## Project Constraints (from AGENTS.md)

- Keep Phase 273 local. Do not push a branch, alter PR #58, or dispatch remote workflows; the context says those actions require separate explicit authorization. [VERIFIED: 273-CONTEXT.md:27-30; AGENTS.md:5-10]
- Keep repo edits within the active GSD workflow and use exact evidence paths; do not turn research or planning into unrelated source changes. [VERIFIED: CLAUDE.md:188-198]
- Avoid destructive Git commands or live-tree reset/merge experiments. Use a disposable scratch repository for Git behavior fixtures and remove its temporary data afterward. [VERIFIED: CLAUDE.md:216-231]
- Close each requirement with repository-verifiable evidence before any UAT handoff; do not claim synthetic checks prove live-provider or adopter outcomes. [VERIFIED: CLAUDE.md:203-207]
- Do not add packages or CI checks without evidence of recurring value; this phase can use a one-off verifier while preserving gate strength. [VERIFIED: .planning/REQUIREMENTS.md:40-41; CLAUDE.md:203-208]
- The phase has no Admin UI work, Docker dependency, external provider check, or release publication task. UI-only and Docker-specific instructions therefore do not apply. [VERIFIED: 273-CONTEXT.md:7-10, 27-30; .planning/ROADMAP.md:49-59]

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — exact local Git/Node tools were inspected; official Git docs describe the required revision and path commands.
- Architecture: HIGH — scope, package roots, immutable source anchor, and evidence sources are locked in phase context.
- Pitfalls: HIGH — the old evidence SHA and run outcomes are explicitly recorded in both context and Phase 254 archives.

**Research date:** 2026-12-05
**Valid until:** 2026-12-12 for the local checkout observation; immutable base/candidate decisions remain valid until the phase context is deliberately amended.
