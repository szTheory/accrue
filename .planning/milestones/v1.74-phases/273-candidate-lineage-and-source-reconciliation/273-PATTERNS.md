# Phase 273: Candidate lineage and source reconciliation - Pattern Map

**Mapped:** 2026-12-05  
**Files analyzed:** 4 likely deliverables  
**Analogs found:** 4 / 4 (role matches; no exact candidate path-ledger precedent)

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.md` | documentation / disposition | transform | `.planning/milestones/v1.62-phases/230-reviewable-history-integration/230-DISPOSITIONS.md` | role-match |
| `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.json` | evidence ledger | transform | `.planning/milestones/v1.62-phases/230-reviewable-history-integration/230-DISPOSITIONS.json` | role-match |
| `scripts/ci/verify_candidate_lineage.mjs` | utility / verifier | transform | `scripts/ci/verify_integration_disposition.mjs` | role-match |
| `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-VERIFICATION.md` | phase evidence | request-response | `.planning/milestones/v1.68-phases/254-recurring-quality-reviewed-fixes-and-curation/254-VERIFICATION.md` | role-match |

The exact inventory filenames are planning suggestions inferred from CONTEXT/RESEARCH; keep the paired Markdown/JSON artifacts only if the full path ledger is too large to review as Markdown alone. The phase needs one canonical, complete path set and a concise human-readable explanation. No application controllers, database models, or remote workflow files are in scope.

## Pattern Assignments

### `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.md` (documentation / disposition, transform)

**Analog:** `.planning/milestones/v1.62-phases/230-reviewable-history-integration/230-DISPOSITIONS.md`

Use the disposition artifact's structure to group repeated rationale, retain a row for every exact item, and keep shared proof separate from row-level facts. It distinguishes excluded, carried, and superseded groups and then records one shared proof for the latter group:

**Grouped disposition pattern** (lines 41-51):
```markdown
## Carried on candidate (carried-on-candidate)

**Fact:** already present on the candidate; recorded so nobody re-cherry-picks it (D-12). **State:** 1 row(s). **Owner:** release-engineering. **Next command:** `git merge-base --is-ancestor <commit> <candidate>`.

| Commit | Subject | Patch-id occurrences (main) | Patch-id occurrences (candidate) | Published elsewhere |
| --- | --- | --- | --- | --- |
| `afddc87c5245bd1abb97dcac735aef0a2938bdf5` | ... | 0 | 1 | none |
```

**Shared evidence pattern** (lines 109-120):
```markdown
## Shared supersession evidence

**Fact:** tree-level file-existence sweep plus the BASE-01/BASE-02 requirement-level completion citation, shared by every excluded-superseded and carried-on-candidate row above. **State:** proved. **Owner:** release-engineering. **Next command:** `git cat-file -e <candidate>:<path>`.

| Path | Exists on candidate | Superseded by |
| --- | --- | --- |
| scripts/ci/capture_ci_baseline.sh | false | scripts/ci/collect_ci_baseline.mjs |
```

Adapt these sections to package ownership, file role, evidence group, and explicit disposition. Keep `accrue/`, `accrue_admin/`, `accrue_portal/`, and all other repository paths visibly partitioned. History may corroborate a mapping, but each package source group should cite its completed phase or quick-task evidence.

### `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-SOURCE-INVENTORY.json` (evidence ledger, transform)

**Analog:** `.planning/milestones/v1.62-phases/230-reviewable-history-integration/230-DISPOSITIONS.json`

This is a large canonical JSON disposition ledger; the analog provides a schema-versioned top level, immutable candidate identity, and one structured object per row:

**Schema and row pattern** (lines 1-16):
```json
{
  "schema_version": 1,
  "repository": "szTheory/accrue",
  "candidate": {
    "ref": "refs/heads/integration/v1.62-candidate",
    "object": "bab50d92be2695b12d5853e7d578e600376e73d0"
  },
  "rows": [
    {
      "commit": "0720de884fb02b0b3c782f7a73518fa56f5f3003",
      "disposition": "excluded-rejected",
      "superseded_by": "no-equivalent"
    }
  ]
}
```

For Phase 273, preserve the full base and candidate SHAs at the top level; use one row per changed path with Git status, package/repository owner, role, evidence-group key, and disposition. If a separate prose summary is used, link to these rows rather than copying rationale into every record. Reject duplicate or missing paths in the verifier and compare the full `(status, path)` set, not only a count.

### `scripts/ci/verify_candidate_lineage.mjs` (utility / verifier, transform)

**Analog:** `scripts/ci/verify_integration_disposition.mjs`; supporting analogs are `scripts/ci/verify_recut_candidate.mjs` and `scripts/ci/phase_evidence_path.mjs`.

**Imports and Git invocation** (`verify_integration_disposition.mjs`, lines 1-25, 34-45):
```javascript
import assert from "node:assert/strict";
import fs from "node:fs";
import { spawnSync } from "node:child_process";
import test from "node:test";
import { isMainModule } from "./main_module.mjs";
import {
  V161_TAG_OBJECT,
  V161_COMMIT_OBJECT,
  CLOSURE_COMMITS,
  CANONICAL_D21_LANES,
  buildMergeCandidateForTests,
  collectAncestryGates,
  collectCoTouchedFiles,
  collectExcludedCommitLedger,
  collectIntegrationDisposition,
  collectScope,
  validateDisposition,
  validateDispositionLedger,
  validateExcludedRow,
  validateLaneRow
} from "./collect_integration_disposition.mjs";

const SHA = /^[a-f0-9]{40}$/;
const fail = (message) => { throw new Error(message); };
function fullSha(value, label) { if (typeof value !== "string" || !SHA.test(value)) fail(`${label} must be a full lowercase SHA`); return value; }
function git(repo, args) {
  const result = spawnSync("git", ["-C", repo, ...args], { encoding: "utf8", shell: false, timeout: 20000, maxBuffer: 5_000_000 });
  if (result.error || result.status !== 0) fail(`git ${args[0]} failed: ${(result.stderr || result.error?.message || "unknown error").trim().slice(0, 400)}`);
  return result.stdout.trim();
}
```

**Immutable source binding** (`verify_integration_disposition.mjs`, lines 186-190):
```javascript
const liveCandidateObject = git(repo, ["rev-parse", `${ledger.candidate.ref}^{commit}`]);
if (liveCandidateObject !== ledger.candidate.object) fail(`STALE_BINDING: recorded ledger.candidate.object no longer matches the live ${ledger.candidate.ref} (live=${liveCandidateObject}, recorded=${ledger.candidate.object})`);
```

**Test and CLI entrypoint pattern** (`verify_integration_disposition.mjs`, lines 741-750):
```javascript
let invokedAsEntrypoint = false;
try {
  invokedAsEntrypoint = isMainModule(import.meta.url);
} catch {
  invokedAsEntrypoint = false;
}
if (invokedAsEntrypoint && process.env.NODE_TEST_CONTEXT) {
  test("integration disposition fixtures pass every negative control", () => verifyFixtures());
} else if (invokedAsEntrypoint) {
  main().catch((error) => { console.error(`integration disposition verify: FAIL: ${error.message}`); process.exitCode = 1; });
}
```

Use argv arrays with `shell: false`, reject non-full SHAs, and keep import-time behavior side-effect-free. The existing candidate scope helpers are only partial analogs: `collect_integration_disposition.mjs:288-309` derives paths from `git diff --name-only` and newline-splits the result, and `verify_recut_candidate.mjs:264-268` does the same. **Do not copy that parser for this inventory.** Research requires `git diff --name-status -z`; parse NUL-delimited status/path records and retain rename source/destination information. No existing script was found that fully validates this exact path/status ledger.

For phase artifact references that must work after archiving, follow the archive-aware resolver in `scripts/ci/phase_evidence_path.mjs:13-47`: validate the phase slug and repository-relative artifact path, search active then archived phase directories, and fail on missing or ambiguous matches.

### `.planning/phases/273-candidate-lineage-and-source-reconciliation/273-VERIFICATION.md` (phase evidence, request-response)

**Analog:** `.planning/milestones/v1.68-phases/254-recurring-quality-reviewed-fixes-and-curation/254-VERIFICATION.md`

Use the verification report's observable-truths table, requirement coverage, and explicit limits. Keep PR/CI checks tied to their run IDs and tested source SHA. The Phase 254 report records run-level and required-job outcomes separately (lines 184-188, 286); the UAT evidence names its exact tested SHA (lines 330-338):

```markdown
### 65. The required Browser UAT and visual regression gate pass against the committed baseline identity and the reviewed subscription states.
source: automated
verification: Browser UAT run 41763455382 succeeded on attempt 1 at 48500df706abda8afbf760c49bf5fb0f18f00625; the baseline-set and identity checks and Phase 211 visual gate passed, with all 32 Phase 254 visual cells retained.
result: [pass]
```

For Phase 273, state separately that run `41763455384` failed overall and Browser UAT run `41763455382` passed, both on `48500df706abda8afbf760c49bf5fb0f18f00625`. Neither result is evidence for `fba997d62ebda741350fe0c5cd8f7829bb1bbe4d` or Phase 274's successor head.

## Shared Patterns

### Full SHA and exact-set checks

**Sources:** `scripts/ci/verify_integration_disposition.mjs:34-52, 186-204`; `scripts/ci/verify_recut_candidate.mjs:29-44`.  
**Apply to:** inventory verifier and any structured evidence rows.

Pin the chosen base/candidate object IDs; validate 40 lowercase hex characters; compare sorted full sets or multisets against a freshly derived Git authority. A count match alone is insufficient. Bind every CI/PR result to its tested SHA.

### Local-only execution

**Sources:** Phase 273 CONTEXT decisions and local verifier analogs above.  
**Apply to:** all phase 273 outputs.

There is no auth layer: these are local evidence artifacts and a local checker. Keep remote push, PR update/open, workflow dispatch, merge, and publication out of the pattern and scope.

### Provenance grouping

**Source:** `230-DISPOSITIONS.md:41-51, 109-120`.  
**Apply to:** package source rows and repository-level dispositions.

Group repeated phase/quick-task rationale once, while retaining an exact row for every changed path. Keep non-package repository changes in a separate section or ledger partition.

## No Analog Found

| File or sub-pattern | Role | Data Flow | Reason |
|---------------------|------|-----------|--------|
| Exact Phase 273 `(status, path)` ledger generated from `git diff --name-status -z` | evidence ledger / verifier | transform | Existing candidate scope scripts use newline-delimited `--name-only`; none found that preserves NUL-delimited path/status pairs and validates this package/repository partition. Use the Git command design in `273-RESEARCH.md` and adapt the JSON disposition pattern above. |

## Metadata

**Analog search scope:** `scripts/ci/`, `.planning/milestones/v1.62-phases/230-reviewable-history-integration/`, `.planning/milestones/v1.68-phases/254-recurring-quality-reviewed-fixes-and-curation/`, and phase 273 artifacts.  
**Tracked-source gate:** all analog paths named above were confirmed by `git ls-files`; no runtime or ignored mirror paths are cited.  
**Pattern extraction date:** 2026-12-05
