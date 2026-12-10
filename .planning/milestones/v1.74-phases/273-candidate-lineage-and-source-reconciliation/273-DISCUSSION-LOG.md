# Phase 273: Candidate lineage and source reconciliation - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-05
**Phase:** 273-Candidate lineage and source reconciliation
**Areas discussed:** Candidate lineage, Package and repository inventory, Prior CI and external actions

---

## Candidate lineage

| Option | Description | Selected |
|--------|-------------|----------|
| Use the shared accrue-v1.7.0 package release tag as the baseline. | It is the exact published baseline shared by the three package tags. | ✓ |
| Use the current origin/main commit as the baseline. | This is a later public branch point and would not describe the full diff since the shipped package release. | |
| Use the local Phase 273 HEAD as the source snapshot. | This identifies the reviewed source line now; Phase 274 will supersede it after package metadata changes. | ✓ |
| Use PR #58's remote head as the candidate head. | This preserves the historical PR identity but excludes later local work. | |

**User's choice:** The recommended in-scope lineage choices were applied under the owner's authorization to run $gsd-autonomous.
**Notes:** The source snapshot SHA is not presented as the final release-check SHA.

---

## Package and repository inventory

| Option | Description | Selected |
|--------|-------------|----------|
| Inventory only production code under the three package roots. | Excludes tests, metadata, assets, generated files, and temporary paths from review. | |
| Inventory every tracked path under the three packages and classify its role. | Keeps tests, migration, metadata, assets, and generated or temporary paths visible for disposition. | ✓ |
| Ignore changes outside package roots. | Shortens the inventory but can hide unrelated or unexplained repository changes. | |
| Record non-package changes in a separate disposition list. | Keeps the package mapping focused while preserving repository-wide scope visibility. | ✓ |
| Infer provenance from commit subjects alone. | Uses history labels without checking completed phase or quick-task evidence. | |
| Map package source changes to completed phase or quick-task evidence, using history as corroboration. | Aligns with CAND-01 and preserves explicit dispositions for unmapped changes. | ✓ |

**User's choice:** The recommended in-scope inventory and provenance choices were applied under the owner's authorization to run $gsd-autonomous.
**Notes:** Inventory file format remains at the agent's discretion.

---

## Prior CI and external actions

| Option | Description | Selected |
|--------|-------------|----------|
| Reuse PR #58's passing checks as candidate verification. | The runs were performed on PR head 48500df706abda8afbf760c49bf5fb0f18f00625, not the current candidate. | |
| Keep PR #58's outcomes bound to its tested SHA as historical evidence. | The CI workflow failed and AccrueAdmin Browser UAT passed on that exact SHA. | ✓ |
| Push a new candidate branch and open a PR now. | Starts public CI but is a new outward-facing operation. | |
| Keep this phase local and request explicit approval if a later exact-head check needs a push. | Preserves the existing release policy while leaving the operation identifiable. | ✓ |

**User's choice:** The recommended evidence and external-action boundaries were applied under the owner's authorization to run $gsd-autonomous.
**Notes:** No public remote was changed. No push, PR update, PR creation, merge, publication, or workflow dispatch was attempted.

---

## the agent's Discretion

- Inventory representation, provided it preserves exact paths, package ownership, source role, provenance, and disposition.
- Group repeated source-to-phase mappings from canonical repository and phase evidence.

## Deferred Ideas

- A new public candidate branch, draft PR, or remote workflow dispatch, pending explicit approval if later verification requires it.
- Public merge and Hex publication.
