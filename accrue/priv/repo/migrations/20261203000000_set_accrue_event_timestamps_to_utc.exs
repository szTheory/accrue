defmodule Accrue.Repo.Migrations.SetAccrueEventTimestampsToUtc do
  use Ecto.Migration

  def change do
    events_table = Accrue.Migration.qualified_table(:accrue_events)

    execute(
      "ALTER TABLE #{events_table} ALTER COLUMN inserted_at SET DEFAULT (now() AT TIME ZONE 'UTC')",
      "ALTER TABLE #{events_table} ALTER COLUMN inserted_at SET DEFAULT now()"
    )
  end
end
