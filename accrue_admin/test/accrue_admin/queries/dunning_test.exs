defmodule AccrueAdmin.Queries.DunningTest do
  use AccrueAdmin.RepoCase, async: false

  alias Accrue.Billing.{Customer, Subscription}
  alias Accrue.Events.Event
  alias AccrueAdmin.OwnerScope
  alias AccrueAdmin.Queries.Dunning
  alias AccrueAdmin.TestRepo

  describe "recovered_vs_lost_mrr/2" do
    test "global delegation preserves zero and keeps missing-only amounts unavailable" do
      insert_global_event!("dunning.recovered", %{"mrr_value_cents" => 0, "currency" => "usd"})
      insert_global_event!("dunning.exhausted", %{"currency" => "cad"})

      assert Dunning.recovered_vs_lost_mrr(nil) == %{
               recovered: [%{currency: "usd", cents: 0}],
               lost: [%{currency: "cad", cents: nil}]
             }
    end

    test "organization groups keep owner and inclusive UTC window boundaries" do
      organization_id = "org-recovery-allowed"
      other_organization_id = "org-recovery-other"
      subscription = insert_organization_subscription!(organization_id)
      other_subscription = insert_organization_subscription!(other_organization_id)
      since = ~U[2026-10-01 00:00:00.000000Z]
      until = ~U[2026-10-02 00:00:00.000000Z]

      insert_org_event!(
        subscription,
        "dunning.recovered",
        %{"mrr_value_cents" => 1000, "currency" => "usd"},
        since
      )

      insert_org_event!(
        subscription,
        "dunning.recovered",
        %{"currency" => "usd"},
        DateTime.add(since, 1, :hour)
      )

      insert_org_event!(
        subscription,
        "dunning.recovered",
        %{"mrr_value_cents" => 200, "currency" => "eur"},
        since
      )

      insert_org_event!(
        subscription,
        "dunning.recovered",
        %{"mrr_value_cents" => 500, "currency" => "eur"},
        until
      )

      insert_org_event!(
        other_subscription,
        "dunning.recovered",
        %{"currency" => "eur"},
        DateTime.add(since, 2, :hour)
      )

      insert_org_event!(
        subscription,
        "dunning.recovered",
        %{"currency" => "eur"},
        DateTime.add(until, 1, :microsecond)
      )

      insert_org_event!(
        subscription,
        "dunning.recovered",
        %{"currency" => "gbp"},
        DateTime.add(since, -1, :microsecond)
      )

      insert_org_event!(
        subscription,
        "dunning.recovered",
        %{"mrr_value_cents" => 400, "currency" => "gbp"},
        since
      )

      insert_org_event!(
        subscription,
        "dunning.recovered",
        %{"currency" => "cad"},
        DateTime.add(since, 3, :hour)
      )

      insert_org_event!(
        subscription,
        "dunning.exhausted",
        %{"mrr_value_cents" => 0, "currency" => "usd"},
        since
      )

      scope = organization_scope(organization_id)
      result = Dunning.recovered_vs_lost_mrr(scope, since: since, until: until)

      assert Enum.sort_by(result.recovered, & &1.currency) == [
               %{currency: "cad", cents: nil},
               %{currency: "eur", cents: 700},
               %{currency: "gbp", cents: 400},
               %{currency: "usd", cents: nil}
             ]

      assert result.lost == [%{currency: "usd", cents: 0}]
    end
  end

  defp insert_global_event!(type, data) do
    TestRepo.insert!(%Event{
      type: type,
      subject_type: "Subscription",
      subject_id: Ecto.UUID.generate(),
      actor_type: "system",
      schema_version: 1,
      data: data
    })
  end

  defp insert_org_event!(subscription, type, data, inserted_at) do
    TestRepo.insert!(%Event{
      type: type,
      subject_type: "Subscription",
      subject_id: subscription.id,
      actor_type: "system",
      schema_version: 1,
      data: data,
      inserted_at: inserted_at
    })
  end

  defp insert_organization_subscription!(organization_id) do
    fixture_id = System.unique_integer([:positive])

    customer =
      %Customer{}
      |> Customer.changeset(%{
        owner_type: "Organization",
        owner_id: organization_id,
        processor: "stripe",
        processor_id: "cus_recovery_#{fixture_id}",
        metadata: %{},
        data: %{},
        lock_version: 1
      })
      |> TestRepo.insert!()

    %Subscription{}
    |> Subscription.changeset(%{
      customer_id: customer.id,
      processor: "stripe",
      processor_id: "sub_recovery_#{fixture_id}",
      metadata: %{},
      data: %{},
      lock_version: 1
    })
    |> TestRepo.insert!()
  end

  defp organization_scope(organization_id) do
    %OwnerScope{
      mode: :organization,
      current_admin: %{id: "admin_recovery", role: :admin},
      organization_id: organization_id,
      platform_admin?: false,
      admin_org_ids: [organization_id]
    }
  end
end
