defmodule AccrueAdmin.Storybook.AdminCatalogTestFixtures do
  @moduledoc false

  alias Accrue.Billing.{Charge, Coupon, Customer, Invoice, PromotionCode, Subscription}
  alias Accrue.Connect.Account
  alias AccrueAdmin.TestRepo

  @doc false
  def seed! do
    customer_id = "00000000-0000-0000-0000-000000002561"
    subscription_id = "00000000-0000-0000-0000-000000002562"
    owner_id = AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios.fixture_owner_id()

    {:ok, _customer} =
      TestRepo.insert(
        Customer.changeset(%Customer{id: customer_id}, %{
          owner_type: "Organization",
          owner_id: owner_id,
          processor: "stripe",
          processor_id: "cus_R7qM4nL8xK2pV6",
          name: "Riverside Dental",
          email: "billing@riverside-dental.example"
        })
      )

    {:ok, _subscription} =
      TestRepo.insert(
        Subscription.changeset(%Subscription{id: subscription_id}, %{
          customer_id: customer_id,
          processor: "stripe",
          processor_id: "sub_P4mV8kL2qR6nT9",
          status: :past_due,
          current_period_start: ~U[2025-01-01 00:00:00Z],
          current_period_end: ~U[2025-02-01 00:00:00Z]
        })
      )

    {:ok, _invoice} =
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

    duplicate_customer_id = "00000000-0000-0000-0000-000000002563"
    hostile_customer_id = "00000000-0000-0000-0000-000000002564"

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
          {"00000000-0000-0000-0000-000000002565", duplicate_customer_id, "braintree",
           "sub_M2pR7nL4kV8qT6", :active},
          {"00000000-0000-0000-0000-000000002566", hostile_customer_id, "fixture",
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

    for {id, invoice_customer_id, invoice_subscription_id, number, processor_id} <- [
          {"00000000-0000-0000-0000-000000002568", duplicate_customer_id,
           "00000000-0000-0000-0000-000000002565", "INV-2561-DUPLICATE", "in_duplicate_2561"},
          {"00000000-0000-0000-0000-000000002569", hostile_customer_id,
           "00000000-0000-0000-0000-000000002566", "INV-2561-LONG", "in_phase257-customer"}
        ] do
      {:ok, _invoice} =
        TestRepo.insert(
          Invoice.force_status_changeset(%Invoice{id: id}, %{
            customer_id: invoice_customer_id,
            subscription_id: invoice_subscription_id,
            processor: "stripe",
            processor_id: processor_id,
            number: number,
            status: :open,
            currency: "usd",
            collection_method: "charge_automatically",
            amount_due_minor: 5_000,
            amount_paid_minor: 0,
            amount_remaining_minor: 5_000,
            total_minor: 5_000,
            metadata: %{},
            data: %{},
            lock_version: 1
          })
        )
    end

    for {id, charge_customer_id, charge_subscription_id, processor_id, amount, processor} <- [
          {"00000000-0000-0000-0000-000000002570", customer_id, subscription_id,
           "ch_T5nR8kM2pV6qL9", 12_500, "stripe"},
          {"00000000-0000-0000-0000-000000002571", duplicate_customer_id,
           "00000000-0000-0000-0000-000000002565", "ch_duplicate_customer_label", 5_000,
           "stripe"},
          {"00000000-0000-0000-0000-000000002572", hostile_customer_id,
           "00000000-0000-0000-0000-000000002566",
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
            stripe_fee_amount_minor: 375,
            stripe_fee_currency: "usd",
            fees_settled_at: ~U[2025-03-08 12:00:00Z],
            last_stripe_event_ts: ~U[2025-03-08 12:00:00Z],
            last_stripe_event_id: "evt_K3qM7nR2pV8lT6",
            metadata: %{},
            data: %{"created" => 1_741_440_000},
            lock_version: 1
          })
        )
    end

    insert_commercial_fixtures()
    insert_connected_account_fixtures()
    insert_audit_delivery_fixtures()

    %{
      accounts: 9,
      charges: 3,
      coupons: 6,
      customers: 3,
      events: 4,
      invoices: 3,
      promotion_codes: 7,
      subscriptions: 3,
      webhooks: 5
    }
  end

  defp insert_audit_delivery_fixtures do
    scenario = AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios
    ids = scenario.webhook_fixture_ids()

    fixture_rows = [
      {ids.default, "fixture", "evt_1Qv8Mn2Kp6Lr4Tx9", "invoice.payment_failed", :dead, :default},
      {ids.succeeded, "fixture", "evt_1Qv9Lp4Kn8Mr2Tx6", "invoice.paid", :succeeded, :default},
      {ids.long, "fixture", scenario.long_processor_event_id(), scenario.long_webhook_type(),
       :failed, :connect},
      {ids.duplicate_a, "fixture-duplicate-a", scenario.duplicate_processor_event_id(),
       scenario.duplicate_webhook_type(), :dead, :default},
      {ids.duplicate_b, "fixture-duplicate-b", scenario.duplicate_processor_event_id(),
       scenario.duplicate_webhook_type(), :failed, :connect}
    ]

    Enum.each(fixture_rows, fn {id, processor, processor_event_id, type, status, endpoint} ->
      payload = %{
        "id" => processor_event_id,
        "type" => type,
        "data" => %{
          "object" => %{
            "id" => if(id == ids.default, do: "in_1Qv8Rx4Mn2Kp6Lt9", else: "")
          }
        }
      }

      raw_body =
        if id == ids.long do
          Jason.encode!(
            Map.put(payload, "note", "<script>顧客🧾" <> String.duplicate("契約🧾", 12) <> "</script>")
          )
        else
          Jason.encode!(payload)
        end

      TestRepo.insert!(%Accrue.Webhook.WebhookEvent{
        id: id,
        processor: processor,
        processor_event_id: processor_event_id,
        type: type,
        status: status,
        endpoint: endpoint,
        livemode: false,
        received_at: ~U[2026-04-15 10:00:00.000000Z],
        processed_at: if(status == :succeeded, do: ~U[2026-04-15 10:00:02.000000Z]),
        raw_body: raw_body,
        data: %{"payload" => payload}
      })
    end)

    event_rows = [
      {scenario.event_type(), "evt_1Qv8Mn2Kp6Lr4Tx9", ids.default,
       %{
         "event_type" => "admin.audit.delivery_observed",
         "evidence" => "stored local event fixture"
       }},
      {scenario.long_event_type(), scenario.long_processor_event_id(), ids.long,
       %{"payload" => "<script>顧客🧾" <> String.duplicate("契約🧾", 12) <> "</script>"}},
      {scenario.event_type(), "evt_storybook_duplicate_actor", ids.duplicate_a,
       %{"evidence" => "duplicate display label fixture A"}},
      {scenario.event_type(), "evt_storybook_duplicate_actor", ids.duplicate_b,
       %{"evidence" => "duplicate display label fixture B"}}
    ]

    Enum.each(event_rows, fn {type, actor_id, webhook_id, data} ->
      {:ok, _event} =
        TestRepo.insert(
          Accrue.Events.Event.changeset(%{
            type: type,
            actor_type: "webhook",
            actor_id: actor_id,
            subject_type: "WebhookEvent",
            subject_id: webhook_id,
            caused_by_webhook_event_id: webhook_id,
            data: %{"payload" => data}
          })
        )
    end)
  end

  defp insert_commercial_fixtures do
    commercial = AccrueAdmin.Storybook.AdminCatalogCommercialScenarios

    fixtures = [
      {commercial.annual_coupon_id(), "Annual discount", "annual-plan-15", 1_500},
      {commercial.empty_codes_coupon_id(), "Coupon without codes", "new-practice-welcome", nil},
      {commercial.boundary_coupon_id(), "One minor unit", "coupon_storybook_boundary", 1},
      {commercial.long_coupon_id(),
       "<script>phase256-commercial-coupon 顧客🧾" <> String.duplicate("契約🧾", 14) <> "</script>",
       "coupon_" <> String.duplicate("long-顧客🧾-", 14), 1_500},
      {commercial.duplicate_coupon_id(), "Duplicate display label",
       "coupon_storybook_duplicate_a", nil},
      {"00000000-0000-0000-0000-000000002578", "Duplicate display label",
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
            times_redeemed: 0,
            valid: false,
            metadata: %{},
            data: %{},
            lock_version: 1
          })
        )
    end

    {:ok, _promotion_code} =
      TestRepo.insert(
        PromotionCode.changeset(%PromotionCode{id: "00000000-0000-0000-0000-000000002579"}, %{
          processor: "stripe",
          processor_id: "promo_1Rq9T2Km4Nv7Lp8X",
          code: "ANNUAL15",
          coupon_id: commercial.annual_coupon_id(),
          active: true,
          max_redemptions: nil,
          times_redeemed: 3,
          expires_at: nil,
          metadata: %{},
          data: %{},
          lock_version: 1
        })
      )

    extra_codes = [
      {"00000000-0000-0000-0000-000000002580", "INACTIVE20", "promo_storybook_inactive",
       commercial.boundary_coupon_id(), false, 10, 2, ~U[2027-12-31 00:00:00Z]},
      {"00000000-0000-0000-0000-000000002581", "UNLINKED15", "promo_storybook_unlinked", nil,
       true, nil, 0, nil},
      {"00000000-0000-0000-0000-000000002582", "CAP-REACHED", "promo_storybook_cap_reached",
       commercial.boundary_coupon_id(), true, 1, 1, ~U[2025-01-01 00:00:00Z]},
      {"00000000-0000-0000-0000-000000002583",
       "<script>phase256-commercial-code 顧客🧾" <> String.duplicate("特典🧾", 12) <> "</script>",
       "promo_" <> String.duplicate("long-顧客🧾-", 12), commercial.annual_coupon_id(), true, nil, 0,
       nil},
      {"00000000-0000-0000-0000-000000002584", "CAFÉ", "promo_duplicate_a",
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
        PromotionCode.changeset(%PromotionCode{id: "00000000-0000-0000-0000-000000002585"}, %{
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
