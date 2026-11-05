defmodule AccrueAdmin.Storybook.CustomerPageScenarios do
  @moduledoc false

  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.Storybook.SubscriptionScenarios
  alias AccrueAdmin.TaxOwnershipRow

  @scenarios [:launch]
  @attribution %{
    actor: "synthetic billing support operator",
    job: "inspect a customer and related billing records",
    input_source: "deterministic Cadence scenario facts",
    production_renderer: "AccrueAdmin.Live.CustomerLive.customer_page/1",
    proof_lane: "static whole-page render; no mounted effects or provider calls"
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
    base = SubscriptionScenarios.assigns!(scenario)
    customer = base.customer
    scope = base.current_owner_scope
    mount_path = base.admin_mount_path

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
      tab_counts: %{subscriptions: 1, invoices: 0, charges: 0},
      peer_records: [base.subscription],
      journey_path: journey_path,
      peer_return_path: journey_path,
      payment_methods: [],
      active_subscription_payment_method_ids: MapSet.new(),
      entitlements_view: unavailable_entitlements(),
      tax_risk: %{
        headline: "Not assessed",
        detail: "Tax risk is not represented in this static scenario.",
        tone: "slate"
      },
      tax_ownership_row: TaxOwnershipRow.from_subscription(base.subscription, customer),
      related_items: related_items(customer, mount_path, scope),
      flashes: [],
      timeline_events: [],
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

  defp unavailable_entitlements do
    %{
      local: {:error, :unavailable},
      stripe_advisory: %{state: :unavailable, lookup_keys: [], entitlement_count: 0, raw: %{}}
    }
  end

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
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
