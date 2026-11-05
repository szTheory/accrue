defmodule AccrueAdmin.Storybook.PaymentPageScenarios do
  @moduledoc false

  alias Accrue.Billing.{Charge, Refund}
  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.Storybook.SubscriptionScenarios

  @scenario :questioned_payment
  @charge_record_id "25700000-0000-4000-8000-000000000003"
  @refund_record_id "25700000-0000-4000-8000-000000000004"
  @instant ~U[2025-03-08 12:00:00Z]
  @attribution %{
    actor: "vendor billing support operator",
    job: "explain a stored payment and its related refund evidence",
    input_source: "deterministic Cadence customer facts and static payment facts",
    production_renderer: "AccrueAdmin.Live.ChargeLive.payment_page/1",
    proof_lane: "static whole-page render; no mounted effects or provider calls"
  }
  @allowed_attributes Map.keys(@attribution) ++ [:scenario]

  @doc "Lists the canonical payment detail situations supported by this story."
  def list, do: [@scenario]

  @doc "Returns the static-review attribution for the canonical payment story."
  def attributes(@scenario), do: Map.put(@attribution, :scenario, @scenario)

  def attributes(scenario),
    do: raise(ArgumentError, "unsupported whole payment page scenario: #{inspect(scenario)}")

  @doc "Builds deterministic payment page assigns without starting Repo or a provider."
  def assigns!(input) do
    scenario!(input)
    base = SubscriptionScenarios.assigns!(:active)
    customer = base.customer
    scope = base.current_owner_scope
    mount_path = base.admin_mount_path
    charge = charge(customer, base.subscription.id)
    destination = ScopedPath.return_destination(mount_path, nil, scope, customer.id, "/payments")

    %{
      brand: default_brand(),
      current_path: ScopedPath.build(mount_path, "/payments/#{charge.id}", scope),
      admin_mount_path: mount_path,
      page_title: "Payment",
      theme: "system",
      active_organization_name:
        scope.organization_display_name || scope.organization_slug || "selected organization",
      current_owner_scope: scope,
      charge: charge,
      customer: customer,
      return_path: destination.path,
      return_label: destination.label,
      related_items: related_items(charge, customer, mount_path, scope, destination.path),
      refunds: charge.refunds,
      flashes: [],
      timeline_events: [],
      timeline_events_loaded?: false,
      raw_json_loaded?: false,
      pending_refund: nil,
      refund_drawer_open?: false,
      step_up_pending: false,
      step_up_challenge: nil,
      step_up_error: nil
    }
  end

  defp scenario!(@scenario), do: @scenario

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
              "whole payment page input contains unsupported fields: #{inspect(unknown)}"

      mismatch ->
        raise ArgumentError,
              "whole payment page attribution does not match the static review contract"

      attributes != expected ->
        raise ArgumentError, "whole payment page attribution is incomplete"

      true ->
        scenario
    end
  end

  defp scenario!(input),
    do:
      raise(
        ArgumentError,
        "whole payment page input must be a supported scenario or attribution map: #{inspect(input)}"
      )

  defp charge(customer, subscription_id) do
    charge =
      %Charge{}
      |> Charge.changeset(%{
        customer_id: customer.id,
        subscription_id: subscription_id,
        processor: "stripe",
        processor_id: "ch_257_questioned_payment",
        amount_cents: 12_500,
        currency: "usd",
        status: "succeeded",
        last_stripe_event_ts: @instant,
        last_stripe_event_id: "evt_257_payment_recorded",
        data: %{
          "created" => 1_741_440_000,
          "invoice" => %{"id" => "in_257_payment_context"},
          "application_fee_amount" => 375,
          "balance_transaction" => %{"net" => 11_750}
        }
      })
      |> Ecto.Changeset.apply_changes()
      |> Map.put(:id, @charge_record_id)
      |> Map.put(:customer, customer)
      |> Map.put(:inserted_at, @instant)

    refund =
      %Refund{}
      |> Refund.changeset(%{
        charge_id: charge.id,
        processor_id: "re_257_payment_partial",
        amount_minor: 2_500,
        currency: "usd",
        reason: "requested_by_customer",
        status: :succeeded,
        stripe_fee_refunded_amount_minor: 75,
        merchant_loss_amount_minor: 25
      })
      |> Ecto.Changeset.apply_changes()
      |> Map.put(:id, @refund_record_id)
      |> Map.put(:inserted_at, @instant)

    Map.put(charge, :refunds, [refund])
  end

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end

  defp related_items(charge, customer, mount_path, scope, return_path) do
    [
      %{
        icon: :users,
        label: "Customer",
        value: customer.name || customer.email,
        href:
          ScopedPath.build(mount_path, "/customers/#{customer.id}", scope, %{
            "return_to" => return_path
          })
      },
      %{
        icon: :payments,
        label: "Other payments for this customer",
        href:
          ScopedPath.build(mount_path, "/payments", scope, %{
            "customer_id" => customer.id,
            "return_to" => return_path
          })
      },
      %{
        icon: :events,
        label: "Charge events",
        href:
          ScopedPath.build(mount_path, "/events", scope, %{
            "subject_type" => "Charge",
            "subject_id" => charge.id
          })
      }
    ]
  end
end
