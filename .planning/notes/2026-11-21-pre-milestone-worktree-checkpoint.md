# Local checkpoint before the next milestone

v1.70 is archived. The Payments follow-up has reached diminishing returns. Start the next session with `$gsd-new-milestone` and review the proposed Audit Events and billing-record handoffs before selecting scope. [Project state](../STATE.md) · [Proposed milestone](2026-11-21-admin-ui-quality-continuation.md#proposed-v171-audit-events-and-billing-record-handoffs) · [Payments decisions and browser evidence](2026-11-21-admin-storybook-realistic-billing-scenarios.md#closeout-of-the-payments-follow-up)

## Checks at the checkpoint

The focused Payments tests and background Chromium checks passed at closeout. The stylesheet recomposition, capture hashes and changed JavaScript syntax checked out during worktree cleanup. The wider Admin check raised three distinct verification issues.

| Finding | Evidence and follow-up |
|---|---|
| Four static subscription checks assert that `AccrueAdmin.TestRepo` has not started | Normal `mix test` starts the repository for the Admin integration suite in [test_helper.exs](../../accrue_admin/test/test_helper.exs). Run the no-repository contract in a lane that leaves it stopped. |
| A catalog source-path check points at the old working phase directory | The [phase audit](../milestones/v1.69-phases/256.1-comprehensive-jtbd-led-admin-inventory-and-phoenix-storybook/256.1-UI-REVIEW.md) is archived. Existing catalog links in [AdminCatalog](../../accrue_admin/lib/accrue_admin/dev/admin_catalog.ex) and its subareas still expect that file under `.planning/phases`. Update the shared links and verify all catalog entries. |
| Two subscription curation assertions report frozen baseline drift and a stale generated ledger | The existing Kitchen test differs from the frozen Phase 254 digest at the pre-checkpoint revision. Trace what the baseline is supposed to guarantee before refreshing the ledger. Preserve the old baseline for historical evidence. [Curation tests](../../accrue_admin/test/accrue_admin/dev/subscription_manifest_test.exs) |

The worktree checkpoint saves the UI and its review evidence locally. Generated test output remains available under the local scratch paths and is excluded from Git. Machine tool and agent settings were saved separately. This checkpoint is for resuming local work. It carries no full-suite, release or remote CI result.
