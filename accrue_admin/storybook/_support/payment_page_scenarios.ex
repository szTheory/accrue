defmodule AccrueAdmin.Storybook.PaymentPageScenarios do
  @moduledoc false

  alias Accrue.Billing.{Charge, Refund}
  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.Components.MoneyFormatter
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios

  @canonical :questioned_payment
  @provider_scenarios [:braintree_capability]
  @charge_record_id "1ccf269a-1c2c-4824-819c-ca3b29e693f5"
  @refund_record_id "babd676a-16e5-4592-b770-ebb0f3b1b23e"
  @instant ~U[2026-10-28 14:12:09.000000Z]
  @prior_refund_time ~U[2026-10-28 19:37:11.000000Z]
  @refund_time ~U[2026-10-29 15:24:12.000000Z]
  @seat_amount 3_160
  @payment_amount 4 * @seat_amount
  @invoice_id "45dee226-7bd3-4d84-8c5c-7883eb488a9f"
  @invoice_number "INV-2026-1048"
  @scenarios [
    @canonical,
    :missing_evidence,
    :zero_refundable,
    :fully_refunded,
    :unsupported_processor,
    :review_refund,
    :awaiting_step_up,
    :dispatching,
    :result_confirmed,
    :result_pending,
    :result_failed,
    :result_unconfirmed,
    :long_content,
    :localized_content,
    :escaped_text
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

  def invoice_id, do: @invoice_id
  def invoice_number, do: @invoice_number

  def payment_fixture do
    %{
      id: @charge_record_id,
      processor: "stripe",
      processor_id: "ch_T5nR8kM2pV6qL9",
      amount_cents: @payment_amount,
      currency: "usd",
      status: "succeeded",
      stripe_fee_amount_minor: 397,
      stripe_fee_currency: "usd",
      fees_settled_at: ~U[2026-10-29 12:00:00Z],
      last_stripe_event_ts: @instant,
      last_stripe_event_id: "evt_K3qM7nR2pV8lT6",
      inserted_at: @instant,
      data: %{
        "created" => DateTime.to_unix(~U[2026-10-28 14:12:02Z]),
        "invoice" => %{"id" => "in_1R7pK4nL9qT2vM6cD8hN"},
        "balance_transaction" => %{"net" => @payment_amount - 397, "currency" => "usd"}
      }
    }
  end

  def previous_payment_fixture do
    previous_at = ~U[2026-09-28 14:12:13.000000Z]

    %{
      payment_fixture()
      | id: "fa55dba3-c727-478a-90b2-c90115745206",
        processor_id: "ch_3Q7cH6pL2mV9rK8sT4nD",
        amount_cents: 9_480,
        data: %{"created" => DateTime.to_unix(previous_at)},
        inserted_at: previous_at,
        stripe_fee_amount_minor: 305,
        fees_settled_at: ~U[2026-09-29 12:00:00Z],
        last_stripe_event_ts: previous_at,
        last_stripe_event_id: "evt_1R8mK4pQ7vL2nT6hC9dN"
    }
  end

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
      flashes: [],
      timeline_events: timeline_events(charge),
      timeline_events_loaded?: false,
      raw_json_loaded?: false,
      pending_refund: pending_refund,
      storybook_refund_request:
        if(scenario == :review_refund,
          do:
            refund_request_preview(pending_refund, :partial_refund, refund_result_example_href())
        ),
      storybook_refund_action_href: refund_action_href(),
      storybook_refund_result_example_href: refund_result_example_href(),
      refund_drawer_open?: refund_drawer_open?(scenario),
      refund_dispatching?: scenario == :dispatching,
      step_up_pending: scenario == :awaiting_step_up,
      step_up_challenge: step_up_challenge(scenario),
      step_up_error: nil
    }
  end

  def refund_action_href,
    do:
      AdminCatalogStory.catalog_story_href("screen.payment.detail", %{"tab" => "review_refund"}) <>
        "#refund-request"

  def refund_request_preview(pending_refund, scenario, confirmation_href) do
    amount =
      case scenario do
        :remaining_balance ->
          nil

        :amount_over_balance ->
          MoneyFormatter.decimal_input(
            pending_refund.reviewed_amount_minor,
            pending_refund.currency
          )

        :decimal_amount ->
          "31.605"

        :partial_refund ->
          MoneyFormatter.decimal_input(pending_refund.amount_minor, pending_refund.currency)
      end

    %{
      amount: amount,
      reason: if(scenario != :remaining_balance, do: pending_refund.reason),
      confirmation_href: confirmation_href,
      show_error?: scenario in [:amount_over_balance, :decimal_amount]
    }
  end

  def refund_result_example_href(story_root \\ "..") do
    "screen.payment.detail"
    |> AdminCatalogStory.catalog_story_href(%{"tab" => "result_confirmed"})
    |> String.replace_prefix("..", story_root)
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

  defp customer_for(:long_content, customer),
    do: %{customer | name: "Sainte-Claire Regional Dental and Maxillofacial Surgery Associates"}

  defp customer_for(:localized_content, customer),
    do: %{customer | name: "林雅婷"}

  defp customer_for(:escaped_text, customer),
    do: %{customer | name: "Riverside Dental <script>"}

  defp customer_for(_scenario, customer), do: customer

  defp provider_customer_for(:braintree_capability, customer) do
    Map.merge(customer, %{
      processor: "braintree",
      processor_id: "customer_RiversideDental_Bt7qM4"
    })
  end

  defp provider_customer_for(_scenario, customer), do: customer

  defp charge(customer, subscription_id) do
    struct!(
      Charge,
      Map.merge(payment_fixture(), %{
        customer_id: customer.id,
        subscription_id: subscription_id,
        customer: customer
      })
    )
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

  defp charge_for(:zero_refundable, charge) do
    charge_for(:missing_evidence, charge)
    |> Map.merge(%{amount_cents: 0, status: "unknown"})
  end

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

  defp charge_for(:unsupported_processor, charge) do
    Map.merge(charge, %{
      processor: "unsupported",
      processor_id: "ch_unsupported_refund",
      status: "succeeded"
    })
  end

  defp charge_for(_scenario, charge), do: charge

  defp refunds_for(scenario, charge)
       when scenario in [
              @canonical,
              :review_refund,
              :awaiting_step_up,
              :dispatching,
              :result_failed,
              :result_unconfirmed,
              :long_content,
              :localized_content,
              :escaped_text
            ],
       do: [prior_refund(charge)]

  defp refunds_for(:braintree_capability, _charge), do: []

  defp refunds_for(:fully_refunded, charge) do
    [
      refund(charge, "d54652dc-9164-48ad-bb3f-916b8874a9d0", %{
        processor_id: "re_3Q2mV8nP4xK6rL9aY5tB7cD",
        amount_minor: @payment_amount,
        reason: "duplicate",
        status: :succeeded
      })
    ]
  end

  defp refunds_for(:result_confirmed, charge) do
    [
      refund(charge, "e32712ba-63a4-4dfc-8d79-f930dd9cdca2", %{
        processor_id: "re_3Q5vN2pK8xM4rL7aY9tB6cD",
        amount_minor: @seat_amount,
        status: :succeeded
      }),
      prior_refund(charge)
    ]
  end

  defp refunds_for(:result_pending, charge) do
    [
      refund(charge, "e7b5aba0-c305-4122-876e-cc399eedb31b", %{
        processor_id: "re_3Q7nP4vK2xM6rL9aY8tB5cD",
        amount_minor: @seat_amount,
        status: :pending,
        stripe_fee_refunded_amount_minor: nil,
        merchant_loss_amount_minor: nil
      }),
      prior_refund(charge)
    ]
  end

  defp refunds_for(_scenario, _charge), do: []

  defp prior_refund(charge) do
    charge
    |> refund(@refund_record_id, %{
      processor_id: "re_3Q9pM4vK7xR2nL6aY8tB5cD",
      amount_minor: 2_500,
      status: :succeeded
    })
    |> Map.put(:inserted_at, @prior_refund_time)
  end

  defp refund_outcome(scenario, _charge, _customer, [refund | _prior_refunds])
       when scenario in [:result_confirmed, :result_pending] do
    kind = if refund.status == :succeeded, do: :created, else: :pending

    %{
      kind: kind,
      status: refund.status,
      refund_id: refund.id,
      requested_amount_minor: refund.amount_minor,
      requested_currency: refund.currency
    }
  end

  defp refund_outcome(scenario, charge, customer, _prior_refunds)
       when scenario in [:result_failed, :result_unconfirmed] do
    action = refund_action(charge, customer, @seat_amount)
    kind = if scenario == :result_failed, do: :declined, else: :unconfirmed

    %{
      kind: kind,
      status: kind,
      requested_amount_minor: action.amount_minor,
      requested_currency: action.currency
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
    |> Map.put(:inserted_at, @refund_time)
  end

  defp pending_refund(scenario, charge, customer)
       when scenario in [:review_refund, :awaiting_step_up],
       do: refund_action(charge, customer, @seat_amount)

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

  defp timeline_events(%{last_stripe_event_id: nil}), do: []

  defp timeline_events(charge) do
    [
      %{
        id: charge.last_stripe_event_id,
        type: "charge.succeeded",
        inserted_at: @instant,
        subject_type: "Charge",
        subject_id: charge.id,
        actor_type: "webhook",
        data: %{"amount_cents" => charge.amount_cents, "currency" => charge.currency}
      }
    ]
  end

  defp refund_drawer_open?(scenario),
    do:
      scenario in [
        :review_refund,
        :awaiting_step_up,
        :dispatching
      ]

  defp step_up_challenge(:awaiting_step_up), do: %{kind: :totp}

  defp step_up_challenge(_scenario), do: nil

  defp default_brand do
    AccrueAdmin.Storybook.PreviewBrand.brand()
  end

  defp related_items(charge, customer, mount_path, scope, return_path) do
    invoice =
      if charge.processor_id == payment_fixture().processor_id do
        %{
          icon: :invoices,
          label: "Invoice",
          value: @invoice_number,
          href: ScopedPath.build(mount_path, "/invoices/#{@invoice_id}", scope)
        }
      end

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
      invoice,
      if(charge.processor_id == payment_fixture().processor_id,
        do: %{
          icon: :events,
          label: "Charge events",
          href: "#{mount_path}/dev/storybook/pages/audit_delivery?tab=payment_audit"
        }
      )
    ]
    |> Enum.reject(&is_nil/1)
  end
end
