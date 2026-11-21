defmodule AccrueAdmin.Storybook.PaymentPageScenarios do
  @moduledoc false

  alias Accrue.Billing.{Charge, Refund}
  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios

  @canonical :questioned_payment
  @provider_scenarios [:braintree_capability]
  @charge_record_id "00000000-0000-0000-0000-000000002570"
  @refund_record_id "25700000-0000-4000-8000-000000000004"
  @instant ~U[2025-03-08 12:00:00Z]
  @scenarios [
    @canonical,
    :missing_evidence,
    :zero_refundable,
    :fully_refunded,
    :review_refund,
    :awaiting_step_up,
    :dispatching,
    :result_confirmed,
    :result_pending,
    :result_failed,
    :result_unconfirmed,
    :long_content
  ]
  @attribution %{
    actor: "vendor billing support operator",
    job: "explain a stored payment and its related refund evidence",
    input_source: "deterministic Riverside Dental customer facts and static payment facts",
    production_renderer: "AccrueAdmin.Live.ChargeLive.payment_page/1",
    proof_lane: "static whole-page render; no mounted effects or provider calls"
  }
  @allowed_attributes Map.keys(@attribution) ++ [:scenario]

  @doc "Lists the stable payment detail situations supported by this story."
  def list, do: @scenarios

  @doc "Returns the static-review attribution for a supported payment story."
  def attributes(scenario) when scenario in @scenarios,
    do: Map.put(@attribution, :scenario, scenario)

  def attributes(scenario) when scenario in @provider_scenarios,
    do: Map.put(@attribution, :scenario, scenario)

  def attributes(scenario),
    do: raise(ArgumentError, "unsupported whole payment page scenario: #{inspect(scenario)}")

  @doc "Builds deterministic payment page assigns without starting Repo or a provider."
  def assigns!(input) do
    scenario = scenario!(input)
    ordinary = AdminCatalogCustomerBillingScenarios.ordinary_investigation_fixture()
    customer = customer_for(scenario, ordinary.customer)
    customer = provider_customer_for(scenario, customer)
    scope = AdminCatalogCustomerBillingScenarios.owner_scope()
    charge = charge_for(scenario, charge(customer, ordinary.subscription.id))
    refunds = refunds_for(scenario, charge)
    charge = Map.put(charge, :refunds, refunds)
    mount_path = "/billing"
    destination = ScopedPath.return_destination(mount_path, nil, scope, customer.id, "/payments")
    pending_refund = pending_refund(scenario, charge, customer)

    %{
      brand: default_brand(),
      current_path: ScopedPath.build(mount_path, "/payments/#{charge.id}", scope),
      admin_mount_path: mount_path,
      page_title: "Payment",
      theme: "system",
      active_organization_name:
        scope.organization_display_name || scope.organization_slug || "selected organization",
      current_owner_scope: scope,
      current_admin: scope.current_admin,
      charge: charge,
      customer: customer,
      return_path: destination.path,
      return_label: destination.label,
      related_items: related_items(charge, customer, mount_path, scope, destination.path),
      refunds: refunds,
      refund_outcome: refund_outcome(scenario, charge, customer, refunds),
      flashes: flashes(scenario),
      timeline_events: timeline_events(scenario, charge),
      timeline_events_loaded?: scenario == :long_content,
      raw_json_loaded?: false,
      pending_refund: pending_refund,
      refund_drawer_open?: refund_drawer_open?(scenario),
      refund_dispatching?: scenario == :dispatching,
      step_up_pending: scenario == :awaiting_step_up,
      step_up_challenge: step_up_challenge(scenario, charge),
      step_up_error: nil
    }
  end

  defp scenario!(@canonical), do: @canonical
  defp scenario!(scenario) when scenario in @scenarios, do: scenario
  defp scenario!(scenario) when scenario in @provider_scenarios, do: scenario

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

  defp customer_for(:long_content, customer) do
    Map.merge(customer, %{
      name: "<phase257-payment> " <> String.duplicate("顧客🧾", 36),
      processor_id: "cus_" <> String.duplicate("顧客-🧾", 14)
    })
  end

  defp customer_for(_scenario, customer), do: customer

  defp provider_customer_for(:braintree_capability, customer) do
    Map.merge(customer, %{
      processor: "braintree",
      processor_id: "customer_RiversideDental_Bt7qM4"
    })
  end

  defp provider_customer_for(_scenario, customer), do: customer

  defp charge(customer, subscription_id) do
    %Charge{}
    |> Charge.changeset(%{
      customer_id: customer.id,
      subscription_id: subscription_id,
      processor: "stripe",
      processor_id: "ch_T5nR8kM2pV6qL9",
      amount_cents: 12_500,
      currency: "usd",
      status: "succeeded",
      stripe_fee_amount_minor: 375,
      stripe_fee_currency: "usd",
      fees_settled_at: @instant,
      last_stripe_event_ts: @instant,
      last_stripe_event_id: "evt_K3qM7nR2pV8lT6",
      data: %{
        "created" => 1_741_440_000,
        "invoice" => %{"id" => "in_Q8mL3pV7kR2nT6"},
        "application_fee_amount" => 375,
        "balance_transaction" => %{"net" => 11_750}
      }
    })
    |> Ecto.Changeset.apply_changes()
    |> Map.put(:id, @charge_record_id)
    |> Map.put(:customer, customer)
    |> Map.put(:inserted_at, @instant)
  end

  defp charge_for(:missing_evidence, charge) do
    Map.merge(charge, %{
      processor_id: nil,
      last_stripe_event_ts: nil,
      last_stripe_event_id: nil,
      stripe_fee_amount_minor: nil,
      stripe_fee_currency: nil,
      fees_settled_at: nil,
      data: %{}
    })
  end

  defp charge_for(:zero_refundable, charge), do: Map.put(charge, :amount_cents, 0)

  defp charge_for(:braintree_capability, charge) do
    Map.merge(charge, %{
      processor: "braintree",
      processor_id: "txn_RiversideDental_Bt8vN3",
      status: "settling",
      stripe_fee_amount_minor: nil,
      stripe_fee_currency: nil,
      fees_settled_at: nil,
      last_stripe_event_ts: nil,
      last_stripe_event_id: nil,
      data: %{}
    })
  end

  defp charge_for(:long_content, charge) do
    processor_id = "ch_" <> String.duplicate("顧客-🧾", 14)

    Map.merge(charge, %{
      processor_id: processor_id,
      last_stripe_event_id: "evt_" <> String.duplicate("顧客-🧾", 12),
      data: %{
        "created" => 1_741_440_000,
        "invoice" => %{"id" => "in_257_payment_context"},
        "application_fee_amount" => 375,
        "description" => "<phase257-payment-payload> " <> String.duplicate("顧客🧾", 40),
        "balance_transaction" => %{"net" => 11_750}
      }
    })
  end

  defp charge_for(_scenario, charge), do: charge

  defp refunds_for(@canonical, charge) do
    [
      refund(charge, @refund_record_id, %{
        processor_id: "re_3Q9pM4vK7xR2nL6aY8tB5cD",
        amount_minor: 2_500,
        status: :succeeded
      })
    ]
  end

  defp refunds_for(:braintree_capability, _charge), do: []

  defp refunds_for(:fully_refunded, charge) do
    [
      refund(charge, "25700000-0000-4000-8000-000000000021", %{
        processor_id: "re_3Q2mV8nP4xK6rL9aY5tB7cD",
        amount_minor: 12_500,
        status: :succeeded
      })
    ]
  end

  defp refunds_for(:result_confirmed, charge) do
    [
      refund(charge, "25700000-0000-4000-8000-000000000031", %{
        processor_id: "re_3Q5vN2pK8xM4rL7aY9tB6cD",
        amount_minor: 4_000,
        status: :succeeded
      })
    ]
  end

  defp refunds_for(:result_pending, charge) do
    [
      refund(charge, "25700000-0000-4000-8000-000000000032", %{
        processor_id: "re_3Q7nP4vK2xM6rL9aY8tB5cD",
        amount_minor: 4_000,
        status: :pending
      })
    ]
  end

  defp refunds_for(:long_content, charge) do
    [
      refund(charge, "25700000-0000-4000-8000-000000000041", %{
        processor_id: "re_257_payment_long_1",
        amount_minor: 2_500,
        status: :succeeded
      }),
      refund(charge, "25700000-0000-4000-8000-000000000042", %{
        processor_id: "re_257_payment_long_2",
        amount_minor: 1_000,
        status: :pending
      })
    ]
  end

  defp refunds_for(_scenario, _charge), do: []

  defp refund_outcome(scenario, charge, _customer, [refund])
       when scenario in [:result_confirmed, :result_pending] do
    kind = if refund.status == :succeeded, do: :created, else: :pending

    %{
      kind: kind,
      status: refund.status,
      payment_identity: charge.processor_id || charge.id,
      payment_record_id: charge.id,
      requested_amount_minor: refund.amount_minor,
      requested_currency: refund.currency,
      recorded_amount_minor: refund.amount_minor,
      recorded_currency: refund.currency
    }
  end

  defp refund_outcome(scenario, charge, customer, [])
       when scenario in [:result_failed, :result_unconfirmed] do
    action = refund_action(charge, customer, 4_000)
    kind = if scenario == :result_failed, do: :declined, else: :unconfirmed

    %{
      kind: kind,
      status: kind,
      payment_identity: action.charge_identity,
      payment_record_id: action.charge_id,
      requested_amount_minor: action.amount_minor,
      requested_currency: action.currency,
      recorded_amount_minor: nil,
      recorded_currency: action.currency
    }
  end

  defp refund_outcome(_scenario, _charge, _customer, _refunds), do: nil

  defp refund(charge, id, attrs) do
    %Refund{}
    |> Refund.changeset(
      Map.merge(
        %{
          charge_id: charge.id,
          currency: charge.currency,
          reason: "requested_by_customer",
          stripe_fee_refunded_amount_minor: 75,
          merchant_loss_amount_minor: 25
        },
        attrs
      )
    )
    |> Ecto.Changeset.apply_changes()
    |> Map.put(:id, id)
    |> Map.put(:inserted_at, @instant)
  end

  defp pending_refund(scenario, charge, customer)
       when scenario in [:review_refund, :awaiting_step_up],
       do: refund_action(charge, customer, 4_000)

  defp pending_refund(:dispatching, charge, customer),
    do: refund_action(charge, customer, 1)

  defp pending_refund(_scenario, _charge, _customer), do: nil

  defp refund_action(charge, customer, amount_minor) do
    refunds = charge.refunds || []

    refundable_minor =
      max(charge.amount_cents - Enum.sum(Enum.map(refunds, & &1.amount_minor)), 0)

    %{
      type: "refund",
      charge_id: charge.id,
      charge_identity: charge.processor_id || charge.id,
      reviewed_processor: charge.processor,
      reviewed_processor_id: charge.processor_id,
      reviewed_customer_id: customer.id,
      reviewed_owner_type: customer.owner_type,
      reviewed_owner_id: customer.owner_id,
      currency: charge.currency,
      reviewed_amount_minor: charge.amount_cents,
      reviewed_status: charge.status,
      reviewed_refundable_minor: refundable_minor,
      amount_minor: amount_minor,
      reason: "requested_by_customer",
      source_event_id: nil,
      source_webhook_event_id: nil
    }
  end

  defp flashes(:result_confirmed),
    do: [
      %{
        kind: :success,
        title: "Refund status",
        message: AccrueAdmin.Copy.charge_refund_created_info()
      }
    ]

  defp flashes(:result_pending),
    do: [
      %{
        kind: :warning,
        title: "Refund status",
        message: AccrueAdmin.Copy.charge_refund_pending_info()
      }
    ]

  defp flashes(:result_failed),
    do: [%{kind: :error, message: AccrueAdmin.Copy.charge_refund_declined_info()}]

  defp flashes(:result_unconfirmed),
    do: [
      %{
        kind: :warning,
        message: AccrueAdmin.Copy.charge_refund_unconfirmed_info()
      }
    ]

  defp flashes(_scenario), do: []

  defp timeline_events(:long_content, charge) do
    [
      %{
        id: 257_000_002,
        type: "<phase257-event> " <> String.duplicate("charge.refund.顧客", 18),
        inserted_at: @instant,
        subject_type: "Charge",
        subject_id: charge.processor_id,
        actor_type: "system"
      }
    ]
  end

  defp timeline_events(_scenario, _charge), do: []

  defp refund_drawer_open?(scenario),
    do:
      scenario in [
        :review_refund,
        :awaiting_step_up,
        :dispatching
      ]

  defp step_up_challenge(:awaiting_step_up, charge),
    do: %{
      kind: :totp,
      message: AccrueAdmin.Copy.charge_refund_step_up_message(charge.processor_id || charge.id)
    }

  defp step_up_challenge(_scenario, _charge), do: nil

  defp default_brand do
    AccrueAdmin.Storybook.PreviewBrand.brand()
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
