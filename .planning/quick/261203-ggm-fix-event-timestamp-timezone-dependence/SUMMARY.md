---
status: complete
date: 2026-12-03
---

# Event timestamps use UTC

The [migration](../../../accrue/priv/repo/migrations/20261203000000_set_accrue_event_timestamps_to_utc.exs) sets the `accrue_events.inserted_at` default to the PostgreSQL transaction time converted to UTC before storage. It uses the configured billing schema and preserves the column type, precision, and write guards. Rollback restores the previous default.

- The [regression test](../../../accrue/test/accrue/events/record_test.exs) failed with the original default in an `Asia/Tokyo` session. With the migration it confirmed both the recorded UTC instant and selection in a UTC query window.
- A disposable database upgraded from the prior schema preserved an existing ledger row to the microsecond. A direct insert in an `America/New_York` session used UTC. Rolling back restored `now()` and preserved the existing row.
- The Event and installer suites passed with `--warnings-as-errors` (64 tests). Migration and test formatting checks passed. The disposable databases and logs were removed.

The [unreleased changelog](../../../accrue/CHANGELOG.md#unreleased) explains how existing hosts apply the migration. The fix applies to new writes after migration. Historical rows may retain a time shift because the original session time zone is unavailable. Delivery of the migration to hosts belongs to the release workflow.
