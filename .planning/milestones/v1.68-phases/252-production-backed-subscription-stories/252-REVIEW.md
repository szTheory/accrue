---
phase: 252-production-backed-subscription-stories
reviewed: 2026-11-04T13:33:44Z
depth: standard
files_reviewed: 10
files_reviewed_list:
  - accrue_admin/test/accrue_admin/dev/storybook_asset_test.exs
  - accrue_admin/test/accrue_admin/dev/subscription_production_boundary_test.exs
  - guides/ui-story-lab.md
  - scripts/ci/fixtures/phase252-transparency/heldout-clean.json
  - scripts/ci/fixtures/phase252-transparency/heldout-violation.json
  - scripts/ci/fixtures/phase252-transparency/lab-clean.json
  - scripts/ci/fixtures/phase252-transparency/lab-violation.json
  - scripts/ci/verify_phase252_heldout_attribution.test.mjs
  - scripts/ci/verify_phase252_lab_presentation.test.mjs
  - scripts/ci/verify_phase252_transparency.mjs
findings:
  critical: 0
  warning: 2
  info: 0
  total: 2
  necessity: 0
status: issues_found
---

# Phase 252: Code Review Report

**Reviewed:** 2026-11-04T13:33:44Z
**Depth:** standard
**Files Reviewed:** 10
**Status:** issues_found

## Summary

The review covered the two ExUnit boundary tests, the lab guide, four transparency fixtures, and three Node transparency test/check files. Two warning-level gaps can let transparency evidence pass without checking the live source or with unrelated failures in a negative control. No critical issues were found.

## Narrative Findings (AI reviewer)

### Warnings

### WR-01: Current transparency tests can validate an injected fixture instead of repository sources

**Severity:** WARNING
**File:** `scripts/ci/verify_phase252_lab_presentation.test.mjs:8-9`; `scripts/ci/verify_phase252_heldout_attribution.test.mjs:5-6`
**Issue:** Both tests call `loadLabSubject()` for their current-source assertion. That loader uses `GSD_PROHIB_SUBJECT` when the variable is present, so a value such as `scripts/ci/fixtures/phase252-transparency/lab-clean.json` or `heldout-clean.json` replaces the repository sources being checked. The Phase 252 runner inherits `process.env` for these direct Node test lanes, so the assertions can pass while the live guide, story, manifest, or attribution source violates the contract.
**Fix:** Use `collectLabSubject()` in the current-source tests. Keep `loadLabSubject()` for explicit injected-subject cases, and add a focused assertion that the current-source path ignores or rejects `GSD_PROHIB_SUBJECT`.

### WR-02: Lab negative control accepts extra test failures

**Severity:** WARNING
**File:** `scripts/ci/verify_phase252_transparency.mjs:630-632`
**Issue:** The violation branch checks `tap.fail < 1`, so it accepts any number of failures as long as the named lab assertion is red, the process exits with status 1, and the intended diagnostic appears. An unrelated failure in the same test run therefore still produces the `lab_static_violation_red` success marker. The held-out and Phase 253 controls require exactly one failure, but this lab control does not.
**Fix:** Require exactly one failed TAP record and require its name to equal `LAB_ASSERTION`; also check the reported failure count is exactly one before emitting the control marker.

---

_Reviewed: 2026-11-04T13:33:44Z_
_Reviewer: the agent (gsd-code-reviewer)_
_Depth: standard_
