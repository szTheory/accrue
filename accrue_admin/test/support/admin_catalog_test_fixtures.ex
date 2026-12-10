defmodule AccrueAdmin.Storybook.AdminCatalogTestFixtures do
  @moduledoc false

  alias Accrue.Billing.{
    Charge,
    Coupon,
    Customer,
    Invoice,
    InvoiceItem,
    PaymentMethod,
    PromotionCode,
    Subscription,
    SubscriptionItem
  }

  alias Accrue.Connect.Account
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias AccrueAdmin.TestRepo

  @doc false
  def seed! do
    investigation_fixture = AdminCatalogCustomerBillingScenarios.ordinary_investigation_fixture()

    for %{id: id} = facts <- AdminCatalogCustomerBillingScenarios.directory_customers() do
      TestRepo.insert!(Customer.changeset(%Customer{id: id}, facts))
    end

    busy_customers = AdminCatalogCustomerBillingScenarios.busy_customers()

    for {facts, saved?} <- busy_customers do
      customer = TestRepo.insert!(Customer.changeset(%Customer{}, facts))

      if saved? do
        method =
          PaymentMethod.changeset(%PaymentMethod{}, %{
            customer_id: customer.id,
            processor: customer.processor,
            processor_id: String.replace_prefix(customer.processor_id, "cus_", "pm_"),
            type: "card",
            is_default: true,
            card_brand: "visa",
            card_last4: "1285",
            exp_month: 9,
            exp_year: 2029
          })
          |> TestRepo.insert!()

        customer
        |> Customer.changeset(%{default_payment_method_id: method.id})
        |> TestRepo.update!()
      end
    end

    customer_attributes = investigation_fixture.customer
    subscription_attributes = investigation_fixture.subscription
    related_subscription_attributes = investigation_fixture.related_subscriptions
    customer_id = customer_attributes.id
    subscription_id = subscription_attributes.id
    owner_id = customer_attributes.owner_id

    {:ok, _customer} =
      TestRepo.insert(
        Customer.changeset(%Customer{id: customer_id}, Map.delete(customer_attributes, :id))
      )

    for attributes <- [subscription_attributes | related_subscription_attributes] do
      item_attributes = attributes.items

      {:ok, _subscription} =
        TestRepo.insert(
          Subscription.changeset(
            %Subscription{id: attributes.id},
            Map.drop(attributes, [:id, :items])
          )
        )

      for item <- item_attributes do
        TestRepo.insert!(
          SubscriptionItem.changeset(
            %SubscriptionItem{id: item.id},
            Map.delete(item, :id)
          )
        )
      end
    end

    finalized_at = ~U[2026-11-24 15:00:00.000000Z]

    {:ok, invoice} =
      TestRepo.insert(
        Invoice.force_status_changeset(
          %Invoice{id: AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.invoice_id()},
          %{
            customer_id: customer_id,
            subscription_id: subscription_id,
            processor: "stripe",
            processor_id: "in_Q8mL3pV7kR2nT6",
            number: "INV-2026-0042",
            status: :open,
            finalized_at: finalized_at,
            currency: "usd",
            collection_method: "charge_automatically",
            amount_due_minor: 12_500,
            amount_paid_minor: 0,
            amount_remaining_minor: 12_500,
            total_minor: 12_500,
            metadata: %{},
            data: %{},
            lock_version: 1
          }
        )
      )

    {:ok, send_invoice} =
      TestRepo.insert(
        Invoice.force_status_changeset(
          %Invoice{id: "285cf403-b34a-42d1-bfe3-40502b1d537f"},
          %{
            customer_id: customer_id,
            subscription_id: related_subscription_attributes |> hd() |> Map.fetch!(:id),
            processor: "stripe",
            processor_id: "in_J4pN8vR3mT6qL2",
            number: "INV-2026-0043",
            status: :open,
            currency: "usd",
            collection_method: "send_invoice",
            due_date: ~U[2026-12-15 12:00:00Z],
            amount_due_minor: 48_000,
            amount_paid_minor: 0,
            amount_remaining_minor: 48_000,
            total_minor: 48_000,
            metadata: %{},
            data: %{},
            lock_version: 1
          }
        )
      )

    {:ok, partially_paid_invoice} =
      TestRepo.insert(
        Invoice.force_status_changeset(
          %Invoice{
            id: AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.partial_invoice_id()
          },
          %{
            customer_id: customer_id,
            subscription_id: related_subscription_attributes |> Enum.at(1) |> Map.fetch!(:id),
            processor: "stripe",
            processor_id: "in_H8mP3vN9qL2rK5",
            number: "INV-2026-0044",
            status: :open,
            currency: "usd",
            collection_method: "send_invoice",
            due_date: ~U[2026-12-05 12:00:00Z],
            finalized_at: ~U[2026-11-05 12:00:00Z],
            amount_due_minor: 234_000,
            amount_paid_minor: 40_000,
            amount_remaining_minor: 194_000,
            total_minor: 234_000,
            metadata: %{},
            data: %{},
            lock_version: 1
          }
        )
      )

    for {record, description, quantity, amount_minor, price_ref, period_start, period_end} <- [
          {invoice, "November 2026 scheduling seats", 4, 10_000, "price_1Qv7Km4Np8Lt2Rc6",
           ~U[2026-11-01 00:00:00Z], ~U[2026-12-01 00:00:00Z]},
          {invoice, "November 2026 online booking and reminders", 1, 2_500,
           "price_1Qv7Km4Np8Lt2Rc9", ~U[2026-11-01 00:00:00Z], ~U[2026-12-01 00:00:00Z]},
          {send_invoice, "Scheduling setup for four clinic locations", 4,
           send_invoice.total_minor, "price_1Qv7Km4Np8Lt2Rc7", nil, nil},
          {partially_paid_invoice, "Annual online booking and appointment reminders", 1,
           partially_paid_invoice.total_minor, "price_1Qv7Km4Np8Lt2Rc8", nil, nil}
        ] do
      TestRepo.insert!(
        InvoiceItem.changeset(%InvoiceItem{}, %{
          invoice_id: record.id,
          description: description,
          quantity: quantity,
          amount_minor: amount_minor,
          currency: record.currency,
          price_ref: price_ref,
          period_start: period_start,
          period_end: period_end
        })
      )
    end

    %{
      type: "invoice.finalized",
      actor_type: "system",
      subject_type: "Invoice",
      subject_id: invoice.id,
      data: %{
        "invoice_number" => invoice.number,
        "amount_due_minor" => invoice.amount_due_minor,
        "currency" => invoice.currency
      }
    }
    |> Accrue.Events.Event.changeset()
    |> Ecto.Changeset.put_change(:inserted_at, finalized_at)
    |> TestRepo.insert!()

    duplicate_customer_id = "088a50d4-030e-43d1-96b7-f1f55edf396d"
    hostile_customer_id = "0e75830b-f41d-4985-8e62-c090317eaaaf"

    {:ok, _duplicate_customer} =
      TestRepo.insert(
        Customer.changeset(%Customer{id: duplicate_customer_id}, %{
          owner_type: "Organization",
          owner_id: owner_id,
          processor: "braintree",
          processor_id: "cus_D8nV2pR6kM4qL7",
          name: "Riverside Dental",
          email: "accounts@riverside-labs.example"
        })
      )

    {:ok, _hostile_customer} =
      TestRepo.insert(
        Customer.changeset(%Customer{id: hostile_customer_id}, %{
          owner_type: "Organization",
          owner_id: owner_id,
          processor: "fixture",
          processor_id: "cus_phase257_customer_顧客🧾_" <> String.duplicate("long-id-", 12),
          name: "<script>phase257-customer 顧客🧾" <> String.duplicate("契約🧾", 20) <> "</script>",
          email: "hostile-text@example.test"
        })
      )

    for {id, customer_id, processor, processor_id, status} <- [
          {"11309264-22dd-42bf-8140-01383f5f1940", duplicate_customer_id, "braintree",
           "sub_M2pR7nL4kV8qT6", :active},
          {"14fb1c2a-d03a-4603-bf67-d5dda0047326", hostile_customer_id, "fixture",
           "sub_phase257-subscription_" <> String.duplicate("long-id-", 12), :active}
        ] do
      {:ok, _subscription} =
        TestRepo.insert(
          Subscription.changeset(%Subscription{id: id}, %{
            customer_id: customer_id,
            processor: processor,
            processor_id: processor_id,
            status: status
          })
        )
    end

    for {id, invoice_customer_id, invoice_subscription_id, number, processor_id, status} <- [
          {"19da1856-0446-48a1-a860-e5cc1845056b", duplicate_customer_id,
           "11309264-22dd-42bf-8140-01383f5f1940", "INV-2026-0039", "in_Q7nM3pK8rL2vT5", :draft},
          {"1bee1fe9-f687-40f5-a50e-9bc655b832b1", customer_id, subscription_id,
           "RD-NORTH-COUNTY-SPECIALTY-2026-0038", "in_Q7nM3pK8rL2vT4", :void}
        ] do
      {:ok, _invoice} =
        TestRepo.insert(
          Invoice.force_status_changeset(%Invoice{id: id}, %{
            customer_id: invoice_customer_id,
            subscription_id: invoice_subscription_id,
            processor: "stripe",
            processor_id: processor_id,
            number: number,
            status: status,
            currency: "usd",
            collection_method: "charge_automatically",
            amount_due_minor: 5_000,
            amount_paid_minor: 0,
            amount_remaining_minor: if(status == :void, do: 0, else: 5_000),
            total_minor: 5_000,
            metadata: %{},
            data: %{},
            lock_version: 1
          })
        )
    end

    insert_payment_journey_fixtures(customer_id, subscription_id)

    for {id, charge_customer_id, charge_subscription_id, processor_id, amount, processor} <- [
          {"1d9392b9-fae0-4ed6-9464-3e87f8957348", duplicate_customer_id,
           "11309264-22dd-42bf-8140-01383f5f1940", "ch_duplicate_customer_label", 5_000,
           "stripe"},
          {"272c215c-a5a2-4d76-892d-8a03ea1eb81b", hostile_customer_id,
           "14fb1c2a-d03a-4603-bf67-d5dda0047326",
           "ch_phase257-payment_" <> String.duplicate("顧客🧾-", 12), 3_000, "fixture"}
        ] do
      {:ok, _charge} =
        TestRepo.insert(
          Charge.changeset(%Charge{id: id}, %{
            customer_id: charge_customer_id,
            subscription_id: charge_subscription_id,
            processor: processor,
            processor_id: processor_id,
            amount_cents: amount,
            currency: "usd",
            status: "succeeded",
            metadata: %{},
            data: %{},
            lock_version: 1
          })
        )
    end

    insert_commercial_fixtures()
    insert_connected_account_fixtures()
    insert_audit_delivery_fixtures()

    %{
      accounts: 9,
      charges: 4,
      coupons: 6,
      customers:
        3 + length(AdminCatalogCustomerBillingScenarios.directory_customers()) +
          length(busy_customers),
      events: 8,
      invoices: 5,
      promotion_codes: 7,
      subscriptions: 3 + length(related_subscription_attributes),
      webhooks: 5
    }
  end

  defp insert_payment_journey_fixtures(customer_id, subscription_id) do
    payment = PaymentPageScenarios.payment_fixture()
    invoice_id = PaymentPageScenarios.invoice_id()
    recorded_at = payment.inserted_at
    processor_invoice_id = get_in(payment.data, ["invoice", "id"])

    TestRepo.insert!(
      Invoice.force_status_changeset(%Invoice{id: invoice_id}, %{
        customer_id: customer_id,
        subscription_id: subscription_id,
        processor: payment.processor,
        processor_id: processor_invoice_id,
        number: PaymentPageScenarios.invoice_number(),
        status: :paid,
        currency: payment.currency,
        collection_method: "charge_automatically",
        amount_due_minor: payment.amount_cents,
        amount_paid_minor: payment.amount_cents,
        amount_remaining_minor: 0,
        total_minor: payment.amount_cents,
        paid_at: recorded_at,
        lock_version: 1
      })
    )

    TestRepo.insert!(
      InvoiceItem.changeset(%InvoiceItem{}, %{
        invoice_id: invoice_id,
        description: "October 2026 team seats",
        quantity: 4,
        amount_minor: payment.amount_cents,
        currency: payment.currency,
        period_start: ~U[2026-10-28 00:00:00.000000Z],
        period_end: ~U[2026-11-28 00:00:00.000000Z],
        price_ref: "price_1R7pK4nL9qT2vM6cD8hN"
      })
    )

    previous_payment = PaymentPageScenarios.previous_payment_fixture()

    for facts <- [payment, previous_payment] do
      %Charge{id: facts.id}
      |> Charge.changeset(
        Map.merge(facts, %{customer_id: customer_id, subscription_id: subscription_id})
      )
      |> Ecto.Changeset.put_change(:inserted_at, facts.inserted_at)
      |> TestRepo.insert!()
    end

    %{
      type: "charge.succeeded",
      actor_type: "webhook",
      actor_id: payment.last_stripe_event_id,
      subject_type: "Charge",
      subject_id: payment.id,
      data: %{"amount_cents" => payment.amount_cents, "currency" => payment.currency}
    }
    |> Accrue.Events.Event.changeset()
    |> Ecto.Changeset.put_change(:inserted_at, recorded_at)
    |> TestRepo.insert!()

    %{
      type: "invoice.paid",
      actor_type: "webhook",
      actor_id: "evt_1R9mK4pQ7vL2nT6hC8dN",
      subject_type: "Invoice",
      subject_id: invoice_id,
      data: %{
        "invoice_number" => PaymentPageScenarios.invoice_number(),
        "processor_invoice_id" => processor_invoice_id,
        "amount_paid_minor" => payment.amount_cents,
        "currency" => payment.currency
      }
    }
    |> Accrue.Events.Event.changeset()
    |> Ecto.Changeset.put_change(:inserted_at, recorded_at)
    |> TestRepo.insert!()

    %{
      type: "invoice.finalized",
      actor_type: "system",
      subject_type: "Invoice",
      subject_id: invoice_id,
      data: %{
        "invoice_number" => PaymentPageScenarios.invoice_number(),
        "amount_due_minor" => payment.amount_cents,
        "currency" => payment.currency
      }
    }
    |> Accrue.Events.Event.changeset()
    |> Ecto.Changeset.put_change(:inserted_at, ~U[2026-10-28 13:58:22.000000Z])
    |> TestRepo.insert!()
  end

  defp insert_audit_delivery_fixtures do
    scenario = AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios
    ids = scenario.webhook_fixture_ids()

    fixture_rows = [
      {ids.default, "stripe", "evt_1Qv8Mn2Kp6Lr4Tx9", "invoice.payment_failed", :dead, :default,
       true, ~U[2026-04-15 10:00:00.000000Z], "in_1Qv8Rx4Mn2Kp6Lt9", "open"},
      {ids.succeeded, "stripe", "evt_1Qv9Lp4Kn8Mr2Tx6", "invoice.paid", :succeeded, :default,
       true, ~U[2026-04-15 10:14:51.000000Z], "in_1Qv8Sg2Lm9Kr3Td7", "paid"},
      {ids.finalized, "stripe", "evt_1Qv9Fg7Ns3Km2Rx4", "invoice.finalized", :failed, :default,
       true, ~U[2026-04-15 09:48:12.000000Z], "in_1Qv9Fr6Kh2Mr7Tp4", "open"},
      {ids.long, "stripe", scenario.long_processor_event_id(), scenario.long_webhook_type(),
       :failed, :connect, false, ~U[2026-04-14 15:26:38.000000Z], "in_1Qv6Rc8Mx3Kt5Hp9", "draft"},
      # The test store deduplicates event IDs per processor. Separate fixture keys
      # let us review two deliveries with the same source event ID.
      {ids.duplicate_a, "fixture-default", scenario.duplicate_processor_event_id(),
       scenario.duplicate_webhook_type(), :dead, :default, false, ~U[2026-04-16 13:42:09.000000Z],
       "in_1Qw2KrM6Tx3N8Zv5", "open"},
      {ids.duplicate_b, "fixture-connect", scenario.duplicate_processor_event_id(),
       scenario.duplicate_webhook_type(), :failed, :connect, false,
       ~U[2026-04-16 13:42:11.000000Z], "in_1Qw2KrM6Tx3N8Zv5", "open"}
    ]

    Enum.each(fixture_rows, fn
      {id, processor, processor_event_id, type, status, endpoint, live?, received_at, invoice_id,
       invoice_status} ->
        payload = %{
          "id" => processor_event_id,
          "object" => "event",
          "type" => type,
          "livemode" => live?,
          "data" => %{
            "object" => %{"id" => invoice_id, "object" => "invoice", "status" => invoice_status}
          }
        }

        TestRepo.insert!(%Accrue.Webhook.WebhookEvent{
          id: id,
          processor: processor,
          processor_event_id: processor_event_id,
          type: type,
          status: status,
          endpoint: endpoint,
          livemode: live?,
          received_at: received_at,
          processed_at: if(status == :succeeded, do: DateTime.add(received_at, 2)),
          raw_body: Jason.encode!(payload),
          data: %{"payload" => payload}
        })
    end)

    insert_routine_webhook_deliveries()
    insert_routine_billing_events()

    event_rows = [
      {scenario.event_type(), "evt_1Qv8Mn2Kp6Lr4Tx9", ids.default,
       %{
         "event_type" => "admin.audit.delivery_observed",
         "invoice_number" => "INV-2026-0042",
         "delivery_status" => "dead"
       }},
      {scenario.long_event_type(), scenario.long_processor_event_id(), ids.long,
       %{"error" => "Invoice tax location could not be determined"}},
      {scenario.event_type(), scenario.duplicate_processor_event_id(), ids.duplicate_a,
       %{"endpoint" => "default", "mode" => "test"}},
      {scenario.event_type(), scenario.duplicate_processor_event_id(), ids.duplicate_b,
       %{"endpoint" => "connect", "mode" => "test"}}
    ]

    Enum.each(event_rows, fn {type, actor_id, webhook_id, data} ->
      delivery = TestRepo.get!(Accrue.Webhook.WebhookEvent, webhook_id)

      Accrue.Events.Event.changeset(%{
        type: type,
        actor_type: "webhook",
        actor_id: actor_id,
        subject_type: "WebhookEvent",
        subject_id: webhook_id,
        caused_by_webhook_event_id: webhook_id,
        data: %{"payload" => data}
      })
      |> Ecto.Changeset.put_change(:inserted_at, DateTime.add(delivery.received_at, 30))
      |> TestRepo.insert!()
    end)
  end

  defp insert_routine_billing_events do
    invoices = [
      {AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.invoice_id(),
       ~U[2026-11-24 14:59:12.000000Z]},
      {AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.partial_invoice_id(),
       ~U[2026-11-05 11:51:32.000000Z]},
      {PaymentPageScenarios.invoice_id(), ~U[2026-10-28 13:57:47.000000Z]}
    ]

    for {id, created_at} <- invoices do
      invoice = TestRepo.get!(Invoice, id)

      insert_sample_event(
        %{
          type: "invoice.created",
          actor_type: "system",
          subject_type: "Invoice",
          subject_id: id,
          data: %{
            "invoice_number" => invoice.number,
            "amount_due_minor" => invoice.amount_due_minor,
            "currency" => invoice.currency
          }
        },
        created_at
      )
    end

    partial_id = AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.partial_invoice_id()
    partial = TestRepo.get!(Invoice, partial_id)

    insert_sample_event(
      %{
        type: "invoice.finalized",
        actor_type: "system",
        subject_type: "Invoice",
        subject_id: partial_id,
        data: %{
          "invoice_number" => partial.number,
          "amount_due_minor" => partial.amount_due_minor,
          "currency" => partial.currency
        }
      },
      partial.finalized_at
    )

    previous = PaymentPageScenarios.previous_payment_fixture()

    insert_sample_event(
      %{
        type: "charge.succeeded",
        actor_type: "webhook",
        actor_id: previous.last_stripe_event_id,
        subject_type: "Charge",
        subject_id: previous.id,
        data: %{"amount_cents" => previous.amount_cents, "currency" => previous.currency}
      },
      previous.inserted_at
    )
  end

  defp insert_sample_event(attrs, recorded_at) do
    attrs
    |> Accrue.Events.Event.changeset()
    |> Ecto.Changeset.put_change(:inserted_at, recorded_at)
    |> TestRepo.insert!()
  end

  defp insert_routine_webhook_deliveries do
    # Seven renewals around Riverside Dental's incident. Each Stripe event
    # follows the same invoice from finalization through settlement.
    renewals = [
      {37, 9_900, ~U[2026-04-14 13:18:56.000000Z], 44},
      {38, 14_900, ~U[2026-04-14 14:55:27.000000Z], 36},
      {39, 18_900, ~U[2026-04-14 18:11:06.000000Z], 58},
      {40, 12_500, ~U[2026-04-15 09:26:42.000000Z], 39},
      {44, 16_900, ~U[2026-04-15 13:22:17.000000Z], 51},
      {45, 24_900, ~U[2026-04-16 12:44:29.000000Z], 42},
      {46, 9_900, ~U[2026-04-16 15:06:13.000000Z], 66}
    ]

    Enum.each(renewals, fn {number, amount, starts_at, settlement_seconds} ->
      invoice_number = "INV-2026-" <> String.pad_leading(Integer.to_string(number), 4, "0")
      invoice_ref = webhook_fixture_reference("in", invoice_number)

      lifecycle = [
        {"invoice.created", "draft", 0},
        {"invoice.finalized", "open", 11}
      ]

      collection =
        if number == 40 do
          [
            {"invoice.payment_failed", "open", settlement_seconds},
            {"invoice.paid", "paid", 2_240}
          ]
        else
          [{"invoice.paid", "paid", settlement_seconds}]
        end

      for {type, invoice_status, offset} <- lifecycle ++ collection do
        seed_key = "#{invoice_number}:#{type}"
        reference = webhook_fixture_reference("evt", seed_key)
        received_at = DateTime.add(starts_at, offset, :second)

        payload = %{
          "id" => reference,
          "object" => "event",
          "type" => type,
          "livemode" => true,
          "data" => %{
            "object" => %{
              "id" => invoice_ref,
              "number" => if(invoice_status != "draft", do: invoice_number),
              "object" => "invoice",
              "status" => invoice_status,
              "currency" => "usd",
              "billing_reason" => "subscription_cycle",
              "amount_due" => amount,
              "amount_paid" => if(invoice_status == "paid", do: amount, else: 0)
            }
          }
        }

        TestRepo.insert!(%Accrue.Webhook.WebhookEvent{
          id: :crypto.hash(:sha256, seed_key) |> binary_part(0, 16) |> Ecto.UUID.load!(),
          processor: "stripe",
          processor_event_id: reference,
          type: type,
          status: :succeeded,
          endpoint: :default,
          livemode: true,
          received_at: received_at,
          processed_at: DateTime.add(received_at, 2, :second),
          raw_body: Jason.encode!(payload),
          data: %{"payload" => payload}
        })
      end
    end)
  end

  defp webhook_fixture_reference(prefix, key) do
    suffix =
      :crypto.hash(:sha256, "#{prefix}:#{key}")
      |> Base.encode64(padding: false)
      |> String.replace(["+", "/"], "")
      |> binary_part(0, 18)

    prefix <> "_" <> suffix
  end

  defp insert_commercial_fixtures do
    commercial = AccrueAdmin.Storybook.AdminCatalogCommercialScenarios

    fixtures = [
      {commercial.annual_coupon_id(), "Annual discount", "annual-plan-15", 1_500},
      {commercial.empty_codes_coupon_id(), "New practice welcome", "new-practice-welcome", 2_500},
      {commercial.boundary_coupon_id(), "One minor unit", "coupon_storybook_boundary", 1},
      {commercial.long_coupon_id(),
       "<script>phase256-commercial-coupon 顧客🧾" <> String.duplicate("契約🧾", 14) <> "</script>",
       "coupon_" <> String.duplicate("long-顧客🧾-", 14), 1_500},
      {commercial.duplicate_coupon_id(), "Duplicate display label",
       "coupon_storybook_duplicate_a", nil},
      {"36fee754-9067-4fa4-94bd-83f489639c32", "Duplicate display label",
       "coupon_storybook_duplicate_b", nil}
    ]

    for {id, name, processor_id, amount_off_minor} <- fixtures do
      {:ok, _coupon} =
        TestRepo.insert(
          Coupon.changeset(%Coupon{id: id}, %{
            processor: "stripe",
            processor_id: processor_id,
            name: name,
            amount_off_minor: amount_off_minor,
            currency: "usd",
            duration: "repeating",
            duration_in_months: 12,
            max_redemptions: nil,
            times_redeemed: if(id == commercial.annual_coupon_id(), do: 3, else: 0),
            valid: id == commercial.empty_codes_coupon_id(),
            metadata: %{},
            data: %{},
            lock_version: 1
          })
        )
    end

    {:ok, _promotion_code} =
      TestRepo.insert(
        PromotionCode.changeset(%PromotionCode{id: "3bbc0c5a-3acb-4c54-be1d-0a420e71b5e3"}, %{
          processor: "stripe",
          processor_id: "promo_1Rq9T2Km4Nv7Lp8X",
          code: "ANNUAL15",
          coupon_id: commercial.annual_coupon_id(),
          active: false,
          max_redemptions: nil,
          times_redeemed: 3,
          expires_at: nil,
          metadata: %{},
          data: %{},
          lock_version: 1
        })
      )

    for %{coupon: coupon, code: code} <- commercial.active_promotion_offers() do
      coupon_attributes =
        Map.merge(
          %{
            processor: "stripe",
            currency: "usd",
            valid: true,
            times_redeemed: code.times_redeemed
          },
          coupon
        )

      {:ok, _coupon} =
        TestRepo.insert(Coupon.changeset(%Coupon{id: coupon.id}, coupon_attributes))

      code_attributes =
        Map.merge(%{processor: "stripe", coupon_id: coupon.id, active: true}, code)

      {:ok, _code} =
        TestRepo.insert(PromotionCode.changeset(%PromotionCode{id: code.id}, code_attributes))
    end

    extra_codes = [
      {"3cb9d588-e6fc-4a5f-8da0-2f1d570ca844", "INACTIVE20", "promo_storybook_inactive",
       commercial.boundary_coupon_id(), false, 10, 2, ~U[2027-12-31 00:00:00Z]},
      {"3cbac876-bb07-4897-88e7-4583018f2b7d", "UNLINKED15", "promo_storybook_unlinked", nil,
       true, nil, 0, nil},
      {"40e4166a-308b-4399-a388-3f1410612a25", "CAP-REACHED", "promo_storybook_cap_reached",
       commercial.boundary_coupon_id(), true, 1, 1, ~U[2025-01-01 00:00:00Z]},
      {"494f7b97-13ba-4f71-852d-369d01398643",
       "<script>phase256-commercial-code 顧客🧾" <> String.duplicate("特典🧾", 12) <> "</script>",
       "promo_" <> String.duplicate("long-顧客🧾-", 12), commercial.annual_coupon_id(), true, nil, 0,
       nil},
      {"4d4248aa-5021-4f5a-ad2a-16ed5f505dac", "CAFÉ", "promo_duplicate_a",
       commercial.annual_coupon_id(), true, nil, 0, nil}
    ]

    for {id, code, processor_id, coupon_id, active, max_redemptions, times_redeemed, expires_at} <-
          extra_codes do
      {:ok, _code} =
        TestRepo.insert(
          PromotionCode.changeset(%PromotionCode{id: id}, %{
            processor: "stripe",
            processor_id: processor_id,
            code: code,
            coupon_id: coupon_id,
            active: active,
            max_redemptions: max_redemptions,
            times_redeemed: times_redeemed,
            expires_at: expires_at,
            metadata: %{},
            data: %{},
            lock_version: 1
          })
        )
    end

    {:ok, _partial_code} =
      TestRepo.insert(
        PromotionCode.changeset(%PromotionCode{id: "519491d4-c2a6-4339-b600-7e2b3dd58ac9"}, %{
          processor: "stripe",
          processor_id: "promo_duplicate_b",
          code: "CAFE\u0301",
          coupon_id: nil,
          active: true,
          max_redemptions: nil,
          times_redeemed: 0,
          expires_at: nil,
          metadata: %{},
          data: %{},
          lock_version: 1
        })
      )
  end

  defp insert_connected_account_fixtures do
    scenario = AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios
    ids = scenario.fixture_ids()

    observations = %{
      "charges_enabled" => true,
      "payouts_enabled" => true,
      "details_submitted" => true
    }

    base = %{
      type: "express",
      owner_type: "Organization",
      owner_id: scenario.fixture_owner_id(),
      country: "us",
      email: "payouts@harbor-market.example",
      charges_enabled: true,
      payouts_enabled: true,
      details_submitted: true,
      capabilities: %{"transfers" => "active"},
      requirements: %{},
      data: observations
    }

    stress_base = Map.put(base, :owner_id, scenario.stress_fixture_owner_id())

    fixtures = [
      {ids.default,
       Map.merge(base, %{
         stripe_account_id: "acct_1Qr7Lm4Nv8Kp2Tx6",
         charges_enabled: false,
         data: %{
           "charges_enabled" => false,
           "payouts_enabled" => true,
           "details_submitted" => true,
           "platform_fee_override" => %{"percent" => "1.5"}
         },
         requirements: %{"currently_due" => ["external_account"]}
       })},
      {ids.unknown,
       Map.merge(stress_base, %{
         stripe_account_id: "acct_storybook_unknown",
         charges_enabled: false,
         payouts_enabled: false,
         details_submitted: false,
         capabilities: %{},
         requirements: %{},
         data: %{}
       })},
      {ids.boundary,
       Map.merge(stress_base, %{
         stripe_account_id: "acct_storybook_boundary",
         email: nil,
         country: nil,
         charges_enabled: false,
         payouts_enabled: false,
         details_submitted: false,
         deauthorized_at: ~U[2025-01-01 00:00:00Z],
         data: %{
           "charges_enabled" => false,
           "payouts_enabled" => false,
           "details_submitted" => false
         },
         requirements: %{"disabled_reason" => "requirements.past_due"}
       })},
      {ids.detail_boundary,
       Map.merge(stress_base, %{
         stripe_account_id: "acct_storybook_detail_boundary",
         email: nil,
         country: nil,
         data: %{},
         capabilities: %{},
         requirements: %{}
       })},
      {ids.ownerless,
       Map.merge(base, %{
         stripe_account_id: "acct_storybook_ownerless",
         type: "standard",
         owner_type: nil,
         owner_id: nil,
         email: nil,
         country: nil,
         charges_enabled: false,
         payouts_enabled: false,
         details_submitted: false,
         capabilities: %{},
         requirements: %{},
         data: %{}
       })},
      {ids.long,
       Map.merge(stress_base, %{
         stripe_account_id: scenario.fixture_long_account_id(),
         email:
           "<script>phase256-connected-account 顧客🧾" <> String.duplicate("契約🧾", 10) <> "</script>"
       })},
      {ids.duplicate_a,
       Map.merge(stress_base, %{
         stripe_account_id: "acct_storybook_duplicate_a",
         email: scenario.duplicate_email()
       })},
      {ids.duplicate_b,
       Map.merge(stress_base, %{
         stripe_account_id: "acct_storybook_duplicate_b",
         email: scenario.duplicate_email()
       })},
      {ids.ready,
       Map.merge(base, %{
         stripe_account_id: "acct_storybook_ready",
         owner_id: scenario.ready_fixture_owner_id(),
         email: "billing@willow-home.example"
       })}
    ]

    for {id, attrs} <- fixtures do
      {:ok, _account} = TestRepo.insert(Account.changeset(%Account{id: id}, attrs))
    end
  end
end
