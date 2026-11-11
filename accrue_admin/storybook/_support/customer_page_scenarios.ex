defmodule AccrueAdmin.Storybook.CustomerPageScenarios do
  @moduledoc false

  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.Storybook.SubscriptionScenarios
  alias AccrueAdmin.TaxOwnershipRow

  @scenarios [
    :launch,
    :empty_records,
    :incomplete_evidence,
    :evidence_unavailable,
    :action_failed,
    :long_content
  ]
  @instant ~U[2025-03-08 12:00:00Z]
  @action_failed_message "Payment method not found."
  @attribution %{
    actor: "synthetic billing support operator",
    job: "inspect a customer and related billing records",
    input_source: "deterministic Cadence scenario facts",
    production_renderer: "AccrueAdmin.Live.CustomerLive.customer_page/1",
    proof_lane:
      "static whole-page render; organization names from matching scope; no host person lookup; no mounted effects or provider calls"
  }
  @allowed_attributes Map.keys(@attribution) ++ [:scenario]

  @doc "Lists the canonical customer detail situations supported by this story."
  def list, do: @scenarios

  @doc "Returns the static-review attribution for a supported customer story."
  def attributes(scenario) when scenario in @scenarios do
    Map.put(@attribution, :scenario, scenario)
  end

  def attributes(scenario),
    do: raise(ArgumentError, "unsupported whole customer page scenario: #{inspect(scenario)}")

  @doc "Builds production customer page assigns from deterministic facts without starting Repo."
  def assigns!(input) do
    scenario = scenario!(input)
    base = SubscriptionScenarios.assigns!(:launch)
    customer = customer_for(scenario, base.customer)
    subscription = Map.put(base.subscription, :customer, customer)
    scope = base.current_owner_scope
    mount_path = base.admin_mount_path

    peer_records = peer_records(scenario, subscription)

    tab_counts =
      if scenario == :empty_records,
        do: %{subscriptions: 0, invoices: 0, charges: 0},
        else: %{subscriptions: length(peer_records), invoices: 0, charges: 0}

    destination =
      ScopedPath.return_destination(mount_path, nil, scope, customer.id, "/customers")

    journey_path =
      ScopedPath.build(mount_path, "/customers/#{customer.id}", scope, %{
        "tab" => "subscriptions"
      })

    %{
      brand: default_brand(),
      current_path: ScopedPath.build(mount_path, "/customers", scope),
      admin_mount_path: mount_path,
      page_title: "Customer",
      theme: "system",
      active_organization_name:
        scope.organization_display_name || scope.organization_slug || "selected organization",
      current_owner_scope: scope,
      current_admin: scope.current_admin,
      customer: customer,
      return_path: destination.path,
      return_label: destination.label,
      tab: "subscriptions",
      tab_counts: tab_counts,
      peer_records: peer_records,
      journey_path: journey_path,
      peer_return_path: journey_path,
      payment_methods: [],
      active_subscription_payment_method_ids: MapSet.new(),
      entitlements_view: entitlements_view(scenario),
      tax_risk: tax_risk(scenario),
      tax_ownership_row: TaxOwnershipRow.from_subscription(subscription, customer),
      related_items: related_items(customer, mount_path, scope),
      flashes: flashes(scenario),
      timeline_events: timeline_events(scenario, customer),
      timeline_events_loaded?: true,
      raw_json_loaded?: false,
      drawer_action_type: nil,
      pending_payment_method_action: nil
    }
  end

  defp scenario!(scenario) when scenario in @scenarios, do: scenario

  defp scenario!(attributes) when is_map(attributes) do
    scenario = Map.fetch!(attributes, :scenario)
    expected = attributes(scenario)
    unknown = Map.keys(attributes) -- @allowed_attributes

    mismatch =
      Enum.find(expected, fn {key, value} ->
        Map.has_key?(attributes, key) and Map.get(attributes, key) != value
      end)

    cond do
      unknown != [] ->
        raise ArgumentError,
              "whole customer page input contains unsupported fields: #{inspect(unknown)}"

      mismatch ->
        raise ArgumentError,
              "whole customer page attribution does not match the static review contract"

      attributes != expected ->
        raise ArgumentError, "whole customer page attribution is incomplete"

      true ->
        scenario
    end
  end

  defp scenario!(input),
    do:
      raise(
        ArgumentError,
        "whole customer page input must be a supported scenario or attribution map: #{inspect(input)}"
      )

  defp customer_for(:long_content, customer) do
    Map.merge(customer, %{
      name: "<phase257-customer> " <> String.duplicate("顧客🧾", 36),
      owner_id: "tenant-顧客-🧾-" <> String.duplicate("north-", 8),
      processor_id: "cus_" <> String.duplicate("顧客-🧾", 14)
    })
  end

  defp customer_for(_scenario, customer), do: customer

  defp peer_records(:empty_records, _subscription), do: []

  defp peer_records(:long_content, subscription) do
    display_id = "sub_shared_" <> String.duplicate("顧客-🧾", 10)

    [
      Map.merge(subscription, %{
        id: "25700000-0000-4000-8000-000000000011",
        processor_id: display_id
      }),
      Map.merge(subscription, %{
        id: "25700000-0000-4000-8000-000000000012",
        processor_id: display_id
      })
    ]
  end

  defp peer_records(_scenario, subscription), do: [subscription]

  defp entitlements_view(:launch), do: unavailable_entitlements(:not_observed)
  defp entitlements_view(:evidence_unavailable), do: unavailable_entitlements(:unavailable)

  defp entitlements_view(:incomplete_evidence) do
    %{
      local: {:error, :unavailable},
      stripe_advisory: %{
        state: :incomplete,
        lookup_keys: ["price_cadence_basic"],
        entitlement_count: 1,
        observed_at: @instant,
        source: :webhook,
        completeness: :incomplete,
        raw: %{"snapshot_state" => "incomplete"}
      }
    }
  end

  defp entitlements_view(_scenario), do: unavailable_entitlements(:not_observed)

  defp unavailable_entitlements(advisory_state) do
    %{
      local: {:error, :unavailable},
      stripe_advisory: %{
        state: advisory_state,
        lookup_keys: [],
        entitlement_count: 0,
        observed_at: nil,
        source: nil,
        completeness: nil,
        raw: %{}
      }
    }
  end

  defp tax_risk(:incomplete_evidence) do
    %{
      headline: "Evidence incomplete",
      detail: "The stored advisory snapshot is partial; local access is unchanged.",
      tone: "amber"
    }
  end

  defp tax_risk(:evidence_unavailable) do
    %{
      headline: "Evidence unavailable",
      detail: "No advisory snapshot is available for this customer.",
      tone: "slate"
    }
  end

  defp tax_risk(_scenario) do
    %{
      headline: "Not assessed",
      detail: "Tax risk is not represented in this static scenario.",
      tone: "slate"
    }
  end

  defp flashes(:action_failed),
    do: [%{kind: :error, message: @action_failed_message}]

  defp flashes(_scenario), do: []

  defp timeline_events(:long_content, customer) do
    [
      %{
        id: 257_000_001,
        type: "<phase257-event> " <> String.duplicate("customer.changed.顧客", 18),
        inserted_at: @instant,
        subject_type: "Customer",
        subject_id: customer.processor_id,
        actor_type: "system",
        actor_id: nil
      }
    ]
  end

  defp timeline_events(_scenario, _customer), do: []

  defp default_brand do
    AccrueAdmin.Storybook.PreviewBrand.brand()
  end

  defp related_items(customer, mount_path, scope) do
    [
      %{
        icon: :subscriptions,
        label: "Subscriptions",
        href:
          ScopedPath.build(mount_path, "/subscriptions", scope, %{"customer_id" => customer.id})
      },
      %{
        icon: :invoices,
        label: "Invoices",
        href: ScopedPath.build(mount_path, "/invoices", scope, %{"customer_id" => customer.id})
      },
      %{
        icon: :payments,
        label: "Payments",
        href: ScopedPath.build(mount_path, "/payments", scope, %{"customer_id" => customer.id})
      },
      %{
        icon: :events,
        label: "Activity",
        href:
          ScopedPath.build(mount_path, "/events", scope, %{
            "subject_type" => "Customer",
            "subject_id" => customer.id
          })
      }
    ]
  end
end
