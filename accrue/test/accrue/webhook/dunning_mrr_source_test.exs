defmodule Accrue.Webhook.DunningMrrSourceTest do
  @moduledoc """
  Deterministic source-boundary coverage for terminal dunning MRR snapshots.

  The Braintree cases use local gateway structs and exercise the existing
  prehook, reducer, and terminal writer path. They make no provider request.
  """
  use Accrue.BillingCase, async: false

  import Ecto.Query, only: [from: 2]

  alias Accrue.Billing.Subscription
  alias Accrue.Events.Event, as: LedgerEvent
  alias Accrue.Webhook.DefaultHandler

  @period_start ~U[2026-04-01 00:00:00Z]
  @period_end ~U[2026-05-01 00:00:00Z]
  @prehook_ignored_at ~U[2026-04-15 00:00:00Z]
  @campaign_anchor ~U[2026-01-01 00:00:00Z]

  defmodule LocalBraintreeGateway do
    def find(id, _opts) do
      send(self(), {:braintree_gateway_find, id})

      case Application.get_env(:accrue, :phase2576_dunning_mrr_gateway_response) do
        {:error, reason} ->
          {:error, reason}

        status when is_binary(status) ->
          {:ok,
           struct!(Elixir.Braintree.Subscription,
             id: id,
             plan_id: "plan_mrr_source_boundary",
             status: status,
             billing_period_start_date: "2026-04-01T00:00:00Z",
             billing_period_end_date: "2026-05-01T00:00:00Z",
             updated_at: "2026-04-15T00:00:00Z"
           )}
      end
    end
  end

  @supported_items [
    {"monthly price with quantity",
     [
       %{
         "price" => %{
           "unit_amount" => 2500,
           "recurring" => %{"interval" => "month"}
         },
         "quantity" => 2
       }
     ], 5000},
    {"annual plan with quantity and interval count",
     [
       %{
         "plan" => %{"amount" => 24000, "interval" => "year", "interval_count" => 2},
         "quantity" => 3
       }
     ], 3000},
    {"annual price converts to monthly cents",
     [
       %{
         "price" => %{
           "unit_amount" => 12000,
           "recurring" => %{"interval" => "year", "interval_count" => 1}
         }
       }
     ], 1000},
    {"weekly recurring price",
     [
       %{
         "price" => %{"unit_amount" => 1200, "recurring" => %{"interval" => "week"}}
       }
     ], 5200},
    {"daily plan with quantity and count",
     [
       %{
         "plan" => %{"amount" => 1200, "interval" => "day", "interval_count" => 2},
         "quantity" => 2
       }
     ], 36500},
    {"explicit zero amount",
     [
       %{
         "price" => %{"unit_amount" => 0, "recurring" => %{"interval" => "month"}}
       }
     ], 0}
  ]

  @unsupported_items [
    {"empty canonical items", []},
    {"missing amount", [%{"price" => %{"recurring" => %{"interval" => "month"}}}]},
    {"missing recurrence", [%{"price" => %{"unit_amount" => 1200}}]},
    {"unsupported interval",
     [
       %{"price" => %{"unit_amount" => 1200, "recurring" => %{"interval" => "decade"}}}
     ]},
    {"malformed amount",
     [
       %{"price" => %{"unit_amount" => "1200", "recurring" => %{"interval" => "month"}}}
     ]},
    {"negative quantity",
     [
       %{
         "price" => %{"unit_amount" => 1200, "recurring" => %{"interval" => "month"}},
         "quantity" => -1
       }
     ]},
    {"malformed interval count",
     [
       %{
         "price" => %{
           "unit_amount" => 1200,
           "recurring" => %{"interval" => "month", "interval_count" => "2"}
         }
       }
     ]},
    {"zero interval count",
     [
       %{
         "price" => %{
           "unit_amount" => 1200,
           "recurring" => %{"interval" => "month", "interval_count" => 0}
         }
       }
     ]},
    {"one unsupported item makes a mixed group unavailable",
     [
       %{"price" => %{"unit_amount" => 1200, "recurring" => %{"interval" => "month"}}},
       %{"price" => %{"recurring" => %{"interval" => "month"}}}
     ]}
  ]

  setup do
    previous = %{
      processor: Application.get_env(:accrue, :processor),
      gateway: Application.get_env(:accrue, :braintree_subscription_gateway),
      response: Application.get_env(:accrue, :phase2576_dunning_mrr_gateway_response)
    }

    on_exit(fn ->
      restore_env(:processor, previous.processor)
      restore_env(:braintree_subscription_gateway, previous.gateway)
      restore_env(:phase2576_dunning_mrr_gateway_response, previous.response)
      Fake.reset_preserve_connect()
    end)

    :ok
  end

  test "Braintree translation supplies list items with identity and quantity but no amount or recurrence" do
    translated =
      Elixir.Braintree.Subscription
      |> struct!(id: "sub_source", plan_id: "plan_source", status: "Active")
      |> Accrue.Processor.Braintree.translate_subscription()

    assert [%{id: "sub_source:plan", price: %{id: "plan_source"}, quantity: 1} = item] =
             translated.items

    refute Map.has_key?(item, :amount)
    refute Map.has_key?(item, :unit_amount)
    refute Map.has_key?(item, :recurring)
  end

  test "Braintree canceled lifecycle reaches exhaustion with unavailable source evidence" do
    use_braintree_gateway("Canceled")
    customer = insert_customer("braintree")

    subscription =
      insert_subscription(customer, "braintree",
        status: :past_due,
        anchor: @campaign_anchor,
        period: true
      )

    event = braintree_event(subscription.processor_id, "evt_bt_dunning_exhausted")

    assert :ok = DefaultHandler.handle_event("subscription_canceled", event, %{})
    assert_received {:braintree_gateway_find, id}
    assert id == subscription.processor_id
    refute_received {:braintree_gateway_find, _}

    assert %Subscription{status: :canceled, dunning_campaign_started_at: nil} =
             Repo.reload!(subscription)

    assert %Accrue.Billing.SubscriptionItem{
             processor: "braintree",
             price_id: "plan_mrr_source_boundary",
             quantity: 1
           } = Repo.get_by!(Accrue.Billing.SubscriptionItem, subscription_id: subscription.id)

    assert [ledger] = ledger_events("dunning.exhausted", subscription.id)
    assert ledger.data["to_status"] == "canceled"
    assert_recorded_anchor(ledger, @campaign_anchor)
    assert is_nil(ledger.data["mrr_value_cents"])
  end

  test "Braintree went-active prehook permits the recovery reducer while retaining unavailable evidence" do
    use_braintree_gateway("Active")
    customer = insert_customer("braintree")

    subscription =
      insert_subscription(customer, "braintree",
        status: :past_due,
        anchor: @campaign_anchor,
        period: true
      )

    event = braintree_event(subscription.processor_id, "evt_bt_dunning_recovered")

    assert :ok = DefaultHandler.handle_event("subscription_went_active", event, %{})
    assert_received {:braintree_gateway_find, id}
    assert id == subscription.processor_id
    assert_received {:braintree_gateway_find, ^id}
    refute_received {:braintree_gateway_find, _}

    assert %Subscription{status: :active, dunning_campaign_started_at: nil} =
             Repo.reload!(subscription)

    assert [ledger] = ledger_events("dunning.recovered", subscription.id)
    assert_recorded_anchor(ledger, @campaign_anchor)
    assert is_nil(ledger.data["mrr_value_cents"])
  end

  test "a failed existing metered-renewal prehook still stops the terminal writer" do
    use_braintree_gateway(
      {:error, %Elixir.Braintree.ErrorResponse{message: "local gateway stub failure"}}
    )

    customer = insert_customer("braintree")

    subscription =
      insert_subscription(customer, "braintree",
        status: :past_due,
        anchor: @campaign_anchor,
        period: true
      )

    event = braintree_event(subscription.processor_id, "evt_bt_dunning_pre_hook_stopped")

    assert {:error, _reason} = DefaultHandler.handle_event("subscription_went_active", event, %{})
    assert_received {:braintree_gateway_find, id}
    assert id == subscription.processor_id
    refute_received {:braintree_gateway_find, _}

    assert %Subscription{status: :past_due, dunning_campaign_started_at: anchor} =
             Repo.reload!(subscription)

    assert DateTime.compare(anchor, @campaign_anchor) == :eq
    assert ledger_events("dunning.recovered", subscription.id) == []
  end

  test "terminal writers preserve supported canonical conversions and source currency" do
    use_fake_processor()
    customer = insert_customer("fake")

    for {status, terminal_type} <- [
          {:active, "dunning.recovered"},
          {:canceled, "dunning.exhausted"}
        ],
        {case_name, items, expected_cents} <- @supported_items do
      subscription =
        insert_subscription(customer, "fake", status: :past_due, anchor: @campaign_anchor)

      stub_fake_subscription(subscription, status, items, "cad")
      event = fake_event(subscription.processor_id, status)

      assert {:ok, %Subscription{status: ^status}} = DefaultHandler.handle(event)

      assert [ledger] = ledger_events(terminal_type, subscription.id)
      assert ledger.data["mrr_value_cents"] == expected_cents, case_name
      assert ledger.data["currency"] == "cad"
    end
  end

  test "terminal writers keep incomplete canonical amount evidence unavailable" do
    use_fake_processor()
    customer = insert_customer("fake")

    for {status, terminal_type} <- [
          {:active, "dunning.recovered"},
          {:canceled, "dunning.exhausted"}
        ],
        {case_name, items} <- @unsupported_items do
      subscription =
        insert_subscription(customer, "fake", status: :past_due, anchor: @campaign_anchor)

      stub_fake_subscription(subscription, status, items, "usd")
      event = fake_event(subscription.processor_id, status)

      assert {:ok, %Subscription{status: ^status}} = DefaultHandler.handle(event)

      assert [ledger] = ledger_events(terminal_type, subscription.id)
      assert is_nil(ledger.data["mrr_value_cents"]), case_name
    end
  end

  defp use_braintree_gateway(response) do
    Application.put_env(:accrue, :processor, Accrue.Processor.Braintree)
    Application.put_env(:accrue, :braintree_subscription_gateway, LocalBraintreeGateway)
    Application.put_env(:accrue, :phase2576_dunning_mrr_gateway_response, response)
  end

  defp use_fake_processor do
    Application.put_env(:accrue, :processor, Accrue.Processor.Fake)
  end

  defp insert_customer(processor) do
    {:ok, customer} =
      %Customer{}
      |> Customer.changeset(%{
        owner_type: "User",
        owner_id: Ecto.UUID.generate(),
        processor: processor,
        processor_id: "cus_mrr_source_" <> Integer.to_string(System.unique_integer([:positive])),
        email: "mrr-source@example.com"
      })
      |> Repo.insert()

    customer
  end

  defp insert_subscription(customer, processor, opts) do
    attributes = %{
      processor_id: "sub_mrr_source_" <> Integer.to_string(System.unique_integer([:positive])),
      status: Keyword.get(opts, :status, :past_due)
    }

    attributes =
      if anchor = Keyword.get(opts, :anchor),
        do: Map.put(attributes, :dunning_campaign_started_at, anchor),
        else: attributes

    attributes =
      if Keyword.get(opts, :period),
        do:
          Map.merge(attributes, %{
            current_period_start: @period_start,
            current_period_end: @period_end
          }),
        else: attributes

    {:ok, subscription} =
      %Subscription{customer_id: customer.id, processor: processor}
      |> Subscription.force_status_changeset(attributes)
      |> Repo.insert()

    subscription
  end

  defp stub_fake_subscription(subscription, status, items, currency) do
    items =
      Enum.with_index(items, fn item, index ->
        Map.put_new(item, "id", "#{subscription.processor_id}:item:#{index}")
      end)

    canonical = %{
      "id" => subscription.processor_id,
      "object" => "subscription",
      "customer" => "cus_mrr_source",
      "status" => Atom.to_string(status),
      "cancel_at_period_end" => false,
      "pause_collection" => nil,
      "currency" => currency,
      "items" => %{"object" => "list", "data" => items},
      "metadata" => %{}
    }

    :ok = Fake.stub(:retrieve_subscription, fn _id, _opts -> {:ok, canonical} end)
  end

  defp braintree_event(subscription_id, event_id) do
    %Accrue.Webhook.Event{
      processor: :braintree,
      object_id: subscription_id,
      processor_event_id: event_id,
      created_at: @prehook_ignored_at
    }
  end

  defp fake_event(subscription_id, status) do
    event =
      StripeFixtures.webhook_event(
        "customer.subscription.updated",
        StripeFixtures.subscription_created(%{
          "id" => subscription_id,
          "status" => Atom.to_string(status)
        })
      )

    event
  end

  defp ledger_events(type, subject_id) do
    Repo.all(
      from(event in LedgerEvent,
        where:
          event.type == ^type and event.subject_type == "Subscription" and
            event.subject_id == ^subject_id
      )
    )
  end

  defp assert_recorded_anchor(ledger, expected_anchor) do
    assert {:ok, recorded_anchor, 0} = DateTime.from_iso8601(ledger.data["campaign_anchor"])
    assert DateTime.compare(recorded_anchor, expected_anchor) == :eq
  end

  defp restore_env(key, nil), do: Application.delete_env(:accrue, key)
  defp restore_env(key, value), do: Application.put_env(:accrue, key, value)
end
