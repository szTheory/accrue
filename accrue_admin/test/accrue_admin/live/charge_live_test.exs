defmodule AccrueAdmin.ChargeLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Billing.{Charge, Customer, Invoice, Refund, Subscription}
  alias Accrue.Events
  alias Accrue.Events.Event
  alias AccrueAdmin.Copy
  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.TestRepo

  import Ecto.Query
  import Phoenix.LiveViewTest

  defmodule AuthAdapter do
    @behaviour Accrue.Auth

    @impl Accrue.Auth
    def current_user(%{"admin_token" => "admin"}), do: %{id: "admin_1", role: :admin}
    def current_user(_session), do: nil

    @impl Accrue.Auth
    def require_admin_plug, do: fn conn, _opts -> conn end

    @impl Accrue.Auth
    def user_schema, do: nil

    @impl Accrue.Auth
    def log_audit(_user, _event), do: :ok

    @impl Accrue.Auth
    def actor_id(user), do: user[:id]

    @impl Accrue.Auth
    def step_up_challenge(_user, _action), do: %{kind: :totp, message: "Verify refund"}

    @impl Accrue.Auth
    def verify_step_up(_user, %{"code" => "123456"}, _action), do: :ok
    def verify_step_up(_user, _params, _action), do: {:error, :invalid_code}
  end

  defmodule ChangedActorAuthAdapter do
    @behaviour Accrue.Auth

    @impl Accrue.Auth
    def current_user(%{"admin_token" => "admin"}), do: %{id: "admin_2", role: :admin}
    def current_user(_session), do: nil

    @impl Accrue.Auth
    def require_admin_plug, do: fn conn, _opts -> conn end

    @impl Accrue.Auth
    def user_schema, do: nil

    @impl Accrue.Auth
    def log_audit(_user, _event), do: :ok

    @impl Accrue.Auth
    def actor_id(user), do: user[:id]

    @impl Accrue.Auth
    def step_up_challenge(_user, _action), do: %{kind: :totp, message: "Verify refund"}

    @impl Accrue.Auth
    def verify_step_up(_user, %{"code" => "123456"}, _action), do: :ok
    def verify_step_up(_user, _params, _action), do: {:error, :invalid_code}
  end

  setup do
    prior = Application.get_env(:accrue, :auth_adapter)
    Application.put_env(:accrue, :auth_adapter, AuthAdapter)
    on_exit(fn -> Application.put_env(:accrue, :auth_adapter, prior) end)

    TestRepo.delete_all(from(refund in Refund, where: like(refund.stripe_id, "re_fake_%")))

    customer =
      insert_customer(%{
        name: "Charge Detail",
        email: "charge-detail@example.com",
        preferred_locale: "en"
      })

    subscription = insert_subscription(customer)

    charge =
      insert_charge(customer, subscription, %{
        processor: "fake",
        processor_id: "ch_detail",
        status: "succeeded",
        amount_cents: 10_000,
        stripe_fee_amount_minor: 300,
        fees_settled_at: DateTime.utc_now(),
        data: %{
          "application_fee_amount" => 200,
          "balance_transaction" => %{"net" => 9_700}
        }
      })

    {:ok, source_event} =
      Events.record(%{
        type: "charge.succeeded",
        subject_type: "Charge",
        subject_id: charge.id,
        actor_type: "system",
        data: %{"amount_cents" => charge.amount_cents, "currency" => charge.currency}
      })

    insert_refund(charge, %{
      stripe_id: "re_seeded_" <> Integer.to_string(System.unique_integer([:positive])),
      amount_minor: 2_500,
      currency: "usd",
      status: :succeeded,
      stripe_fee_refunded_amount_minor: 75,
      merchant_loss_amount_minor: 25
    })

    {:ok, charge: charge, customer: customer, source_event: source_event}
  end

  test "D-09 D-13 D-14 D-15 D-16 D-17 renders charge summary and refund drawer contract",
       %{conn: conn, charge: charge, customer: customer} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, html} = live(conn, "/billing/payments/#{charge.id}")

    assert heading_count(html, "h1") == 1
    assert data_attr_count(html, ~s(data-role="payment-overview")) == 1
    assert data_attr_count(html, "data-ax-action-band") == 1
    assert data_attr_count(html, "data-ax-primary-action") == 1
    assert has_element?(view, ".ax-payment-overview a[href^='/billing/customers/']")
    refute has_element?(view, ".ax-detail-back-link")
    assert has_element?(view, "section[data-ax-drill-section='refunds'] > h2", "Refunds")
    assert has_element?(view, "section[data-role='payment-activity'] > h2", "Payment activity")
    assert data_attr_count(html, "data-ax-lazy-activity") == 1
    assert data_attr_count(html, "data-ax-lazy-json") == 1

    assert has_element?(view, "[data-ax-primary-action]", "Refund charge")

    assert has_element?(
             view,
             "[data-component-group='detail-header-metadata-actions']",
             "Amount"
           )

    assert has_element?(
             view,
             "[data-component-group='detail-header-metadata-actions']",
             "Customer"
           )

    assert html =~ "Recorded"
    assert html =~ "Fee breakdown"
    assert has_element?(view, "details[data-role='payment-diagnostics']:not([open])")
    assert html =~ "Access scope"
    assert html =~ "Billed account record ID"
    assert html =~ "Payment record ID"
    assert has_element?(view, ".ax-payment-overview-id #charge-provider-id")

    assert html
           |> Floki.parse_document!()
           |> Floki.find(~s(nav[aria-label="Breadcrumb"] [aria-current="page"]))
           |> Floki.text()
           |> String.trim() == "Payment"

    assert html =~ "Provider status"
    assert html =~ "Refund rows total"
    assert html =~ "Refundable balance"
    assert html =~ "Subscription record ID"
    assert html =~ "Provider-created time"
    assert html =~ "Unavailable in stored charge evidence"
    assert html =~ ~s(data-ax-drill-section="related-references")
    refute html =~ ~s(data-ax-drill-section="stored-provider-evidence")
    assert html =~ "Global owner scope"
    assert html =~ "succeeded"
    assert html =~ "USD"
    assert html =~ ~s(data-clipboard-text="#{charge.id}")
    assert html =~ ~s(data-clipboard-text="ch_detail")
    assert html =~ customer.owner_id

    refute has_element?(view, "[data-role='refund-form']")
    refute has_element?(view, "[data-role='confirm-panel']")
    refute html =~ ~s(class="ax-kpi-grid")
  end

  test "payment overview only links invoices belonging to the same customer", %{
    conn: conn,
    charge: charge,
    customer: customer
  } do
    invoice =
      %Invoice{}
      |> Invoice.force_status_changeset(%{
        customer_id: customer.id,
        processor: charge.processor,
        processor_id: "in_october",
        status: :paid,
        currency: "usd",
        number: "INV-2026-1048"
      })
      |> TestRepo.insert!()

    charge
    |> Charge.changeset(%{data: %{"invoice" => invoice.processor_id}})
    |> TestRepo.update!()

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")

    overview = "[data-role='payment-overview']"
    invoice_link = "a[href='/billing/invoices/#{invoice.id}']"
    assert has_element?(view, "#{overview} #{invoice_link}", "INV-2026-1048")

    other_customer = insert_customer(%{name: "Harbor Market"})

    invoice
    |> Invoice.changeset(%{customer_id: other_customer.id})
    |> TestRepo.update!()

    assert {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    refute has_element?(view, "#{overview} #{invoice_link}")
  end

  test "charge investigation copy names scope, provider identity, and unknown evidence explicitly" do
    assert Copy.charge_scope_label() == "Active authorization scope"
    assert Copy.charge_provider_id_label() == "Provider charge ID"
    assert Copy.charge_evidence_unknown() == "Unavailable in stored charge evidence"
  end

  @tag :phase25713_payment_evidence
  test "charge activity shows newest amounts first and links diagnostics to scoped audit events",
       %{
         conn: conn,
         charge: charge,
         source_event: source_event
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")

    loaded_html = render_async(view)
    loaded_doc = Floki.parse_document!(loaded_html)
    assert Floki.find(loaded_doc, ~s([data-ax-lazy-activity][aria-busy="false"])) != []
    items = Floki.find(loaded_doc, ".ax-timeline-compact .ax-timeline-item")

    assert Enum.map(items, &Floki.text(Floki.find(&1, ".ax-label"))) == [
             "Refund recorded",
             "Payment succeeded"
           ]

    assert Enum.map(items, &Floki.text(Floki.find(&1, ".ax-timeline-heading > .ax-body"))) ==
             ["$25.00", "$100.00"]

    assert length(Floki.find(items, "[data-time-display][data-time-show-zone='false']")) == 2

    assert Floki.find(
             loaded_doc,
             "[data-role='payment-activity'] [data-role='payment-audit-link']"
           ) == []

    assert [audit_link] =
             Floki.find(loaded_doc, "#payment-diagnostics [data-role='payment-audit-link']")

    assert Floki.text(audit_link) == "Audit events for this payment"
    assert [audit_url] = Floki.attribute(audit_link, "href")

    assert URI.decode_query(URI.parse(audit_url).query) == %{
             "subject_type" => "Charge",
             "subject_id" => charge.id
           }

    assert {:ok, audit, _html} = live(conn, audit_url)
    assert has_element?(audit, "tr[data-row-id='#{source_event.id}']")
  end

  @tag :phase25713_payment_evidence
  test "charge payload shows accessible progress while it is prepared", %{
    conn: conn,
    charge: charge
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")

    loading_html = render_click(view, "load_raw_json", %{})
    loading_doc = Floki.parse_document!(loading_html)
    assert Floki.find(loading_doc, ~s([data-ax-lazy-json][aria-busy="true"])) != []
    assert loading_html =~ "Loading payment data"

    loaded_html = render_async(view)
    assert loaded_html =~ ~s(id="charge-data")
  end

  @tag :phase25713_payment_evidence
  test "charge payload ignores completion from a superseded evidence request" do
    charge_id = Ecto.UUID.generate()
    current_request_ref = make_ref()
    stale_request_ref = make_ref()

    socket = %Phoenix.LiveView.Socket{
      assigns: %{
        charge: %{id: charge_id},
        raw_json_loading_id: {charge_id, current_request_ref}
      }
    }

    assert {:noreply, ^socket} =
             ChargeLive.handle_async(
               :load_raw_json,
               {:ok, {charge_id, stale_request_ref, %{"amount" => 100}}},
               socket
             )
  end

  @tag :phase25713_payment_evidence
  test "payment activity and data announce load failures and offer retry" do
    charge_id = Ecto.UUID.generate()
    request_ref = make_ref()

    payload_socket =
      %Phoenix.LiveView.Socket{}
      |> Phoenix.Component.assign(:charge, %{id: charge_id})
      |> Phoenix.Component.assign(:raw_json_loading_id, {charge_id, request_ref})
      |> Phoenix.Component.assign(:raw_json_loading?, true)
      |> Phoenix.Component.assign(:raw_json_error?, false)

    assert {:noreply, payload_error_socket} =
             ChargeLive.handle_async(:load_raw_json, {:exit, :simulated}, payload_socket)

    assert payload_error_socket.assigns.raw_json_error?
    refute payload_error_socket.assigns.raw_json_loading?

    activity_socket =
      %Phoenix.LiveView.Socket{}
      |> Phoenix.Component.assign(:charge, %{id: charge_id})
      |> Phoenix.Component.assign(:timeline_events_loading_id, {charge_id, request_ref})
      |> Phoenix.Component.assign(:timeline_events_loading?, true)
      |> Phoenix.Component.assign(:timeline_events_error?, false)

    assert {:noreply, activity_error_socket} =
             ChargeLive.handle_async(:load_activity, {:exit, :simulated}, activity_socket)

    assert activity_error_socket.assigns.timeline_events_error?
    refute activity_error_socket.assigns.timeline_events_loading?

    source = File.read!("lib/accrue_admin/live/charge_live.ex")

    assert source =~ "role=\"alert\">Payment data couldn’t load"
    assert source =~ "role=\"alert\">Payment activity couldn’t load"
  end

  test "provider-created time is shown only for supported stored timestamps", %{
    conn: conn,
    charge: charge
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    charge
    |> Charge.changeset(%{data: Map.put(charge.data || %{}, "created", "not-a-time")})
    |> TestRepo.update!()

    assert {:ok, _view, unknown_html} = live(conn, "/billing/payments/#{charge.id}")
    assert unknown_html =~ "Provider-created time"
    assert unknown_html =~ "Unavailable in stored charge evidence"
    refute unknown_html =~ "not-a-time"

    created_at = DateTime.from_unix!(1_704_067_200)

    TestRepo.get!(Charge, charge.id)
    |> Charge.changeset(%{
      data: Map.put(charge.data || %{}, "created", DateTime.to_unix(created_at))
    })
    |> TestRepo.update!()

    assert {:ok, _view, supported_html} = live(conn, "/billing/payments/#{charge.id}")
    assert supported_html =~ ~s(id="payment-processor-created-at")
    assert supported_html =~ "2024"
  end

  test "refund action fixture retains the scoped target and raw money contract", %{
    conn: conn,
    charge: charge,
    customer: customer
  } do
    refund = TestRepo.one!(from(refund in Refund, where: refund.charge_id == ^charge.id))
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert customer.owner_type == "User"
    assert is_binary(customer.owner_id)
    assert charge.customer_id == customer.id
    assert charge.status == "succeeded"
    assert charge.amount_cents == 10_000
    assert charge.currency == "usd"
    assert refund.amount_minor == 2_500
    assert refund.currency == "usd"

    assert {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    assert has_element?(view, "[data-ax-primary-action]", "Refund charge")
  end

  @tag :phase25713_payment_tracer
  test "scoped payment refund review keeps business identity and exact target", %{
    conn: conn,
    charge: charge,
    customer: customer
  } do
    organization_id = "riverside-dental-billing"

    customer
    |> Customer.changeset(%{
      name: "Riverside Dental Billing",
      owner_type: "Organization",
      owner_id: organization_id
    })
    |> TestRepo.update!()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: organization_id,
        active_organization_slug: "riverside-dental",
        active_organization_name: "Riverside Dental Group",
        admin_organization_ids: [organization_id]
      )

    assert {:ok, view, html} =
             live(conn, "/billing/payments/#{charge.id}?org=riverside-dental")

    assert html =~ "Customer"
    assert html =~ "Riverside Dental Billing"
    assert html =~ "Access scope"
    assert html =~ "Riverside Dental Group"
    assert html =~ "Billed account record ID"
    assert html =~ organization_id
    assert html =~ charge.id
    assert html =~ "ch_detail"

    render_click(element(view, "[data-ax-primary-action]", "Refund charge"))

    render_submit(
      view,
      "prepare_refund",
      %{"amount_minor" => "4000", "reason" => "requested_by_customer"}
    )

    review = render(view)
    assert review =~ "Riverside Dental Billing"
    assert review =~ "Riverside Dental Group"
    assert review =~ charge.id
    assert review =~ "ch_detail"
    assert review =~ "$40.00"
    assert has_element?(view, "[data-role='confirm-refund']")
    assert Accrue.Processor.Fake.call_count(:create_refund) == 0
  end

  @tag :phase25713_payment_guard
  test "direct refund intents reject zero and fully refunded balances", %{
    conn: conn,
    charge: charge,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    subscription = TestRepo.get!(Subscription, charge.subscription_id)

    assert {:ok, positive_view, _html} = live(conn, "/billing/payments/#{charge.id}")
    assert has_element?(positive_view, "[data-ax-primary-action]", "Refund charge")

    zero_charge =
      insert_charge(customer, subscription, %{
        processor: "fake",
        processor_id: "ch_phase25713_zero_#{System.unique_integer([:positive])}",
        status: "succeeded",
        amount_cents: 0
      })

    full_charge =
      insert_charge(customer, subscription, %{
        processor: "fake",
        processor_id: "ch_phase25713_full_#{System.unique_integer([:positive])}",
        status: "succeeded",
        amount_cents: 10_000
      })

    insert_refund(full_charge, %{
      stripe_id: "re_phase25713_full_#{System.unique_integer([:positive])}",
      amount_minor: 10_000,
      currency: "usd",
      status: :succeeded
    })

    for {target, explanation} <- [
          {zero_charge, "No refundable balance because the recorded payment amount is zero."},
          {full_charge, "This payment has been fully refunded."}
        ] do
      assert {:ok, view, _html} = live(conn, "/billing/payments/#{target.id}")

      render_click(view, "open_refund_drawer", %{})

      render_click(view, "prepare_refund", %{
        "amount_minor" => "1000",
        "reason" => "requested_by_customer"
      })

      html = render(view)
      assert html =~ explanation
      refute has_element?(view, "[data-ax-action-band]")
      refute has_element?(view, "[data-role='refund-form']")
      refute has_element?(view, "[data-role='confirm-refund']")
    end

    assert Accrue.Processor.Fake.call_count(:create_refund) == 0
  end

  test "payment contextual return accepts only its loaded customer's local detail origin", %{
    conn: conn,
    charge: charge,
    customer: customer
  } do
    customer =
      customer
      |> Customer.changeset(%{owner_type: "Organization", owner_id: "payment-return-org"})
      |> TestRepo.update!()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: "payment-return-org",
        active_organization_slug: "payment-return-org",
        admin_organization_ids: ["payment-return-org"]
      )

    other_customer_id = Ecto.UUID.generate()

    for {origin_id, expected_path, expected_label} <- [
          {customer.id, "/billing/customers/#{customer.id}", "Back to customer payments"},
          {other_customer_id, "/billing/payments", "Payments"}
        ] do
      origin = "/billing/customers/#{origin_id}?tab=payments&org=foreign-org"

      assert {:ok, view, html} =
               live(
                 conn,
                 "/billing/payments/#{charge.id}?org=payment-return-org&return_to=#{URI.encode_www_form(origin)}"
               )

      refute html =~ other_customer_id

      back_href =
        view
        |> element(
          if(origin_id == customer.id,
            do: ".ax-detail-back-link a",
            else: "nav[aria-label='Breadcrumb'] a"
          ),
          expected_label
        )
        |> render()
        |> Floki.parse_document!()
        |> Floki.find("a")
        |> Floki.attribute("href")
        |> hd()

      if origin_id != customer.id, do: refute(has_element?(view, ".ax-detail-back-link"))

      assert URI.parse(back_href).path == expected_path
      assert URI.decode_query(URI.parse(back_href).query)["org"] == "payment-return-org"

      if expected_path == "/billing/customers/#{customer.id}" do
        assert URI.decode_query(URI.parse(back_href).query)["tab"] == "payments"
        assert {:ok, returned_view, returned_html} = live(conn, back_href)

        assert has_element?(
                 returned_view,
                 "[aria-label='Customer peer record sets'] .ax-tab-active",
                 "Payments"
               )

        assert returned_html =~ "ch_detail"
      end
    end
  end

  test "D-09 D-11 D-12 D-13 charge refund opens modal after intent and requires step-up",
       %{
         conn: conn,
         charge: charge,
         source_event: source_event
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")

    html = render_click(element(view, "[data-ax-primary-action]", "Refund charge"))

    assert has_element?(view, "[data-ax-action-drawer-form][data-role='refund-form']")
    assert has_element?(view, "[data-ax-action-drawer-prepare]", "Confirm refund")
    assert html =~ "Refund payment"

    html =
      render_submit(
        view,
        "prepare_refund",
        %{
          "amount_minor" => "4000",
          "reason" => "requested_by_customer",
          "source_event_id" => Integer.to_string(source_event.id)
        }
      )

    assert html =~ "Confirm refund"
    assert has_element?(view, "[data-role='confirm-refund']")

    refute has_element?(view, "[data-role='refund-technical-references']")

    html = render_click(element(view, "[data-ax-action-drawer-confirm]", "Confirm refund"))
    assert html =~ Copy.charge_refund_verification_title()
  end

  test "renders fee breakdown and existing refund fee fields", %{conn: conn, charge: charge} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, html} = live(conn, "/billing/payments/#{charge.id}")

    # UX-02: single ax-page on charge detail
    assert Floki.find(Floki.parse_document!(html), ".ax-page") |> length() == 1

    assert html =~ "Account type"
    assert html =~ "Platform fee"
    assert html =~ "Processing fee not returned"
    assert html =~ "fee refunded"

    assert has_element?(
             view,
             ~s(.ax-payment-refund-id button[aria-label="Copy refund ID"][data-clipboard-text^="re_seeded_"])
           )
  end

  test "missing fee evidence is unavailable rather than an inferred zero", %{
    conn: conn,
    charge: charge
  } do
    charge
    |> Charge.changeset(%{stripe_fee_amount_minor: nil, data: %{}})
    |> TestRepo.update!()

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/payments/#{charge.id}")

    assert html =~ "Stripe fee"
    assert html =~ "Not recorded"
    refute html =~ "Platform fee"
    refute html =~ "Net reported by Stripe"
  end

  @tag :phase25713_payment_order
  test "refund initiation requires step-up and records admin refund audit linkage", %{
    conn: conn,
    charge: charge,
    source_event: source_event
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    render_click(view, "load_raw_json", %{})
    assert render_async(view) =~ ~s(id="charge-data")

    open_refund_drawer(view)

    html =
      render_submit(
        view,
        "prepare_refund",
        %{
          "amount_minor" => "4000",
          "reason" => "requested_by_customer",
          "source_event_id" => Integer.to_string(source_event.id)
        }
      )

    assert html =~ "Confirm refund"

    html = render_click(element(view, "[data-ax-action-drawer-confirm]", "Confirm refund"))
    assert html =~ Copy.charge_refund_verification_title()
    assert html =~ "authenticator app"

    assert html =~ ~s(id="refund-verification-payment")

    html = render_submit(view, "step_up_submit", %{"code" => "123456"})

    assert html =~ "Just submitted"
    refute html =~ "Refund result"
    refute html =~ Copy.charge_refund_pending_info()
    refute html =~ "fee-aware fields"
    refute html =~ "billing facade"
    assert has_element?(view, "[data-role='refund-outcome'][data-status='succeeded']")

    assert has_element?(
             view,
             ".ax-payment-refund-list > li:first-child[data-refund-status='succeeded']",
             "$40.00"
           )

    assert_payment_result_order(html)
    refute html =~ ~s(id="charge-data")

    assert has_element?(
             view,
             "details[data-role='payment-diagnostics']:not([open]) > summary[phx-click='load_raw_json']",
             "Payment diagnostics"
           )

    assert has_element?(view, "section[data-role='payment-data'] > h3", "Payment data (JSON)")

    audit_event =
      TestRepo.one!(
        from(event in Event,
          where:
            event.type == "admin.charge.refund.completed" and
              event.caused_by_event_id == ^source_event.id
        )
      )

    assert audit_event.actor_type == "admin"

    refund =
      TestRepo.one!(
        from(refund in Refund,
          where: refund.charge_id == ^charge.id and refund.amount_minor == 4_000,
          order_by: [desc: refund.inserted_at],
          limit: 1
        )
      )

    assert refund.amount_minor == 4_000
  end

  @tag :phase25713_payment_evidence
  @tag :phase25713_payment_order
  test "a non-success refund status remains unconfirmed without claiming provider rejection", %{
    conn: conn,
    charge: charge,
    source_event: source_event
  } do
    Accrue.Processor.Fake.scripted_response(:create_refund, {
      :ok,
      %{
        id: "re_scripted_failed_#{System.unique_integer([:positive])}",
        object: "refund",
        charge: charge.processor_id,
        amount: 4_000,
        currency: charge.currency,
        status: "failed",
        reason: "requested_by_customer"
      }
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    render_submit(
      view,
      "prepare_refund",
      %{
        "amount_minor" => "4000",
        "reason" => "requested_by_customer",
        "source_event_id" => Integer.to_string(source_event.id)
      }
    )

    render_click(element(view, "[data-ax-action-drawer-confirm]", "Confirm refund"))
    html = render_submit(view, "step_up_submit", %{"code" => "123456"})

    refute html =~ "Refund result"

    assert html =~ Copy.charge_refund_unconfirmed_info()
    assert html =~ "may have reached the payment processor"

    refute html =~ "Refund created with fee-aware fields from the billing facade."
    refute html =~ "The provider declined the refund. No refund was accepted."
    assert has_element?(view, "[data-role='refund-outcome'][data-status='failed']")
    assert_payment_result_order(html)
    assert Accrue.Processor.Fake.call_count(:create_refund) == 1
  end

  @tag :phase25713_payment_evidence
  @tag :phase25713_payment_order
  test "a definitive provider decline keeps the payment context and scoped activity next step", %{
    conn: conn,
    charge: charge,
    customer: customer
  } do
    Accrue.Processor.Fake.scripted_response(:create_refund, {
      :error,
      %Accrue.CardError{code: "card_declined", message: "card declined"}
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    render_submit(
      view,
      "prepare_refund",
      %{"amount_minor" => "4000", "reason" => "requested_by_customer"}
    )

    render_click(element(view, "[data-ax-action-drawer-confirm]"))
    html = render_submit(view, "step_up_submit", %{"code" => "123456"})

    assert has_element?(view, "[data-role='refund-outcome'][data-status='declined']")
    assert html =~ "Declined"
    assert html =~ "No refund was accepted"
    assert html =~ charge.processor_id
    assert html =~ customer.name
    assert html =~ customer.owner_id
    assert html =~ "Access scope"

    assert has_element?(
             view,
             "[data-role='refund-outcome'] a[href='#charge-activity']",
             "View payment activity"
           )

    assert_payment_result_order(html)

    refute has_element?(view, "[data-role='confirm-refund']")
    assert Accrue.Processor.Fake.call_count(:create_refund) == 1
  end

  @tag :phase25713_payment_evidence
  @tag :phase25713_payment_order
  test "pending refund outcome stays pending and remains tied to reviewed payment context", %{
    conn: conn,
    charge: charge,
    source_event: source_event
  } do
    refund_id = "re_scripted_pending_#{System.unique_integer([:positive])}"

    Accrue.Processor.Fake.scripted_response(:create_refund, {
      :ok,
      %{
        id: refund_id,
        object: "refund",
        charge: charge.processor_id,
        amount: 4_000,
        currency: charge.currency,
        status: "pending",
        reason: "requested_by_customer"
      }
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    render_submit(
      view,
      "prepare_refund",
      %{
        "amount_minor" => "4000",
        "reason" => "requested_by_customer",
        "source_event_id" => Integer.to_string(source_event.id)
      }
    )

    render_click(element(view, "[data-ax-action-drawer-confirm]", "Confirm refund"))
    html = render_submit(view, "step_up_submit", %{"code" => "123456"})

    assert has_element?(view, "[data-role='refund-outcome']")
    assert html =~ "Just submitted"
    refute html =~ "Refund created with fee-aware fields from the billing facade."

    assert has_element?(
             view,
             ".ax-payment-refund-list > li:first-child[data-new-refund][data-status='pending']",
             "$40.00"
           )

    assert_payment_result_order(html)

    persisted_refund =
      TestRepo.one!(from(refund in Refund, where: refund.processor_id == ^refund_id))

    assert persisted_refund.status == :pending

    assert has_element?(
             view,
             ".ax-payment-refund-list > li:first-child[data-refund-status='pending']",
             "$40.00"
           )

    assert persisted_refund.amount_minor == 4_000
    assert persisted_refund.currency == "usd"
    assert Accrue.Processor.Fake.call_count(:create_refund) == 1
  end

  test "pending payment scenario uses pending wording in the production renderer" do
    alias AccrueAdmin.Live.ChargeLive
    alias AccrueAdmin.Storybook.PaymentPageScenarios

    assigns = PaymentPageScenarios.assigns!(PaymentPageScenarios.attributes(:result_pending))

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &ChargeLive.payment_page/1,
        assigns,
        []
      )

    assert html =~ "Just submitted"
    refute html =~ "Refund created with fee-aware fields from the billing facade."
  end

  @tag :phase25713_payment_evidence
  test "step-up modal shows Verify identity and dismiss clears challenge", %{
    conn: conn,
    charge: charge,
    source_event: source_event
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    _ =
      render_submit(
        view,
        "prepare_refund",
        %{
          "amount_minor" => "4000",
          "reason" => "requested_by_customer",
          "source_event_id" => Integer.to_string(source_event.id)
        }
      )

    _ = render_click(element(view, "[data-ax-action-drawer-confirm]", "Confirm refund"))

    html = render(view)
    assert html =~ Copy.step_up_submit_label()
    assert html =~ ~s(id="accrue-admin-step-up-dialog")

    html = render_click(view, "step_up_dismiss")
    refute html =~ ~s(id="accrue-admin-step-up-dialog")
    refute html =~ ~s(id="step-up-title")
    assert Accrue.Processor.Fake.call_count(:create_refund) == 0
  end

  @tag :phase25713_payment_evidence
  test "step-up Escape clears pending challenge", %{
    conn: conn,
    charge: charge,
    source_event: source_event
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    _ =
      render_submit(
        view,
        "prepare_refund",
        %{
          "amount_minor" => "4000",
          "reason" => "requested_by_customer",
          "source_event_id" => Integer.to_string(source_event.id)
        }
      )

    _ = render_click(element(view, "[data-ax-action-drawer-confirm]", "Confirm refund"))
    assert render(view) =~ Copy.charge_refund_verification_title()

    html = view |> element("section.ax-page") |> render_keydown(%{"key" => "Escape"})
    refute html =~ ~s(id="accrue-admin-step-up-dialog")
    assert Accrue.Processor.Fake.call_count(:create_refund) == 0
  end

  @tag :phase25713_payment_evidence
  test "invalid step-up verification leaves the refund unsubmitted", %{
    conn: conn,
    charge: charge
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    render_submit(
      view,
      "prepare_refund",
      %{"amount_minor" => "4000", "reason" => "requested_by_customer"}
    )

    assert render(view) =~ ~s(data-focus-trap-close-event="cancel_pending_refund")
    html = render_click(view, "cancel_pending_refund", %{})
    refute html =~ ~s(data-role="confirm-panel")
    assert Accrue.Processor.Fake.call_count(:create_refund) == 0

    open_refund_drawer(view)

    render_submit(
      view,
      "prepare_refund",
      %{"amount_minor" => "4000", "reason" => "requested_by_customer"}
    )

    render_click(element(view, "[data-ax-action-drawer-confirm]"))
    html = render_submit(view, "step_up_submit", %{"code" => "wrong"})

    assert html =~ Copy.step_up_error(:invalid_code)
    assert Accrue.Processor.Fake.call_count(:create_refund) == 0

    assert TestRepo.aggregate(
             from(refund in Refund, where: refund.charge_id == ^charge.id),
             :count
           ) == 1
  end

  @tag :phase25713_payment_guard
  test "braintree charge displays explicit eligibility and void copy, calls refund/2, and renders rollups",
       %{
         conn: conn
       } do
    # Braintree setup
    customer =
      insert_customer(%{
        name: "Braintree Detail",
        processor: "braintree",
        processor_id: "cus_bt_1"
      })

    subscription = insert_subscription(customer |> Map.put(:processor, "braintree"))

    charge =
      insert_charge(customer, subscription, %{
        processor: "braintree",
        processor_id: "ch_bt_detail",
        status: "succeeded",
        amount_cents: 10_000
      })

    insert_refund(charge, %{
      processor_id: "re_bt_seeded_1",
      stripe_id: "re_bt_seeded_1",
      amount_minor: 2_500,
      currency: "usd",
      status: :succeeded
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, html} = live(conn, "/billing/payments/#{charge.id}")

    assert html =~ Copy.charge_refund_braintree_eligibility_info()
    assert html =~ Copy.charge_refund_not_final_truth_warning()

    # Renders rollups and identity
    assert html =~ "re_bt_seeded_1"

    open_refund_drawer(view)

    _html =
      render_submit(
        view,
        "prepare_refund",
        %{
          "amount_minor" => "4000",
          "reason" => "requested_by_customer"
        }
      )

    _html = render_click(element(view, "[data-ax-action-drawer-confirm]", "Confirm refund"))

    html = render_submit(view, "step_up_submit", %{"code" => "123456"})

    assert html =~ "Just submitted"
    assert has_element?(view, "[data-new-refund][data-status='succeeded']", "$40.00")
  end

  test "applies ax-measure to Braintree eligibility and warning prose", %{conn: conn} do
    customer =
      insert_customer(%{
        name: "Braintree Measure Test",
        processor: "braintree",
        processor_id: "cus_bt_measure"
      })

    subscription = insert_subscription(customer |> Map.put(:processor, "braintree"))

    charge =
      insert_charge(customer, subscription, %{
        processor: "braintree",
        processor_id: "ch_bt_measure",
        status: "succeeded",
        amount_cents: 5_000
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, _view, html} = live(conn, "/billing/payments/#{charge.id}")

    # Braintree prose paragraphs must have ax-measure applied
    assert html =~ ~s(class="ax-body ax-measure")
    assert html =~ Copy.charge_refund_braintree_eligibility_info()
    assert html =~ Copy.charge_refund_not_final_truth_warning()
  end

  test "applies ax-measure to refund confirm prose", %{
    conn: conn,
    charge: charge,
    source_event: source_event
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    # Submit refund to trigger pending_refund state
    html =
      render_submit(
        view,
        "prepare_refund",
        %{
          "amount_minor" => "4000",
          "reason" => "requested_by_customer",
          "source_event_id" => Integer.to_string(source_event.id)
        }
      )

    # Confirm panel must show and its prose must have ax-measure
    assert html =~ "Confirm refund"

    assert html
           |> Floki.parse_document!()
           |> Floki.find("[data-role='refund-settlement-caveat'].ax-measure") != []
  end

  @tag :phase25713_payment_guard
  test "refund review identifies the exact charge and refuses an amount above its remaining balance",
       %{
         conn: conn,
         charge: charge
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    html =
      render_submit(
        view,
        "prepare_refund",
        %{"amount_minor" => "3000", "reason" => "requested_by_customer"}
      )

    assert has_element?(view, "[data-role='refund-target']", "ch_detail")
    assert html =~ "$30.00"

    open_refund_drawer(view)

    html =
      render_submit(
        view,
        "prepare_refund",
        %{"amount_minor" => "8000", "reason" => "requested_by_customer"}
      )

    assert html =~ "Refund amount cannot exceed the remaining refundable balance."
    refute has_element?(view, "[data-role='confirm-panel']")
  end

  @tag :phase25713_payment_evidence
  test "refund review shows the payment, customer, requested and remaining money",
       %{
         conn: conn,
         charge: charge,
         customer: customer
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    html =
      render_submit(
        view,
        "prepare_refund",
        %{"amount_minor" => "4321", "reason" => "requested_by_customer"}
      )

    refute html =~ "Awaiting confirmation"
    refute has_element?(view, "[data-role='refund-technical-references']")
    assert has_element?(view, "[data-role='refund-target']", customer.name)

    assert has_element?(
             view,
             ~s(#refund-review-mirror-payment[data-clipboard-text="#{charge.processor_id}"])
           )

    assert html =~ "Refund amount"
    assert html =~ "43.21"
    assert html =~ "Available to refund"
    assert html =~ "75.00"
    assert html =~ "USD"
    assert html =~ "After confirmation, Accrue sends the request"
    assert html =~ "cancel_pending_refund"
    refute html =~ "Back to payment"
  end

  test "Confirm refund submits the form and requires verification before dispatch", %{
    conn: conn,
    charge: charge
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    refund_form = form(view, "#charge-refund-form-mirror", %{"amount" => "31.60"})
    html = render_submit(refund_form)
    assert html =~ Copy.charge_refund_verification_title()
    refute html =~ "Awaiting confirmation"
    refute has_element?(view, "[data-role='refund-feedback']")
    refute has_element?(view, "[data-role='confirm-panel']")
    assert Accrue.Processor.Fake.call_count(:create_refund) == 0

    render_click(view, "step_up_dismiss")
    assert has_element?(view, "#refund-amount-mirror[value='31.60']")
    assert Accrue.Processor.Fake.call_count(:create_refund) == 0

    html = render_submit(refund_form)
    assert html =~ Copy.charge_refund_verification_title()
    render_submit(view, "step_up_submit", %{"code" => "123456"})

    assert has_element?(
             view,
             "[data-role='refund-feedback'][role='status']",
             "$31.60 refund succeeded."
           )

    assert has_element?(
             view,
             "[data-role='refund-feedback'] a[href='#charge-refunds']",
             "View refunds"
           )

    assert has_element?(view, "#charge-refunds .ax-payment-refund-list")

    assert has_element?(
             view,
             ".ax-payment-refund-list > li:first-child[data-new-refund][data-status='succeeded']",
             "$31.60"
           )

    assert Accrue.Processor.Fake.call_count(:create_refund) == 1
    render_submit(view, "submit_refund", %{"amount" => "31.60"})
    assert Accrue.Processor.Fake.call_count(:create_refund) == 1
  end

  @tag :phase25713_payment_guard
  test "refund modal validates currency amounts and an optional Stripe reason", %{
    conn: conn,
    charge: charge
  } do
    charge = charge |> Ecto.Changeset.change(processor: "stripe") |> TestRepo.update!()
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    form = element(view, "[data-ax-action-drawer-form][data-role='refund-form']")
    assert render_submit(form, %{"amount" => "31.605"}) =~ "valid decimal places for USD"

    assert render_submit(form, %{"amount" => "31.60", "reason" => "other"}) =~
             "available refund reasons"

    review = render_submit(form, %{"amount" => "31,60", "reason" => "fraudulent"})
    assert review =~ "$31.60"
    assert review =~ "block lists"
    assert Accrue.Processor.Fake.call_count(:create_refund) == 0
  end

  @tag :phase25713_payment_guard
  test "refund prefills the remaining balance and requires an explicit amount",
       %{
         conn: conn,
         charge: charge
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")

    for amount <- ["", "0.01", "0", "-1", "75.00", "75.01"] do
      open_refund_drawer(view)

      assert has_element?(view, "#refund-amount-mirror[required][value='75.00']")
      refute has_element?(view, "[data-role='refund-form'] select[name='source_event_id']")

      html =
        render_submit(
          view,
          "prepare_refund",
          %{"amount" => amount, "reason" => "requested_by_customer"}
        )

      if amount in ["0.01", "75.00"] do
        assert html =~ "$#{amount}"
        assert html =~ "Full available refund" == (amount == "75.00")
        assert has_element?(view, "[data-role='confirm-refund']")
        render_click(view, "cancel_pending_refund", %{})
      else
        error =
          case amount do
            "" -> "Enter a refund amount."
            "75.01" -> "Refund amount cannot exceed the remaining refundable balance."
            _ -> "Refund amount must be greater than zero."
          end

        assert html =~ error

        refute has_element?(view, "[data-role='confirm-refund']")
      end
    end
  end

  test "missing customer and provider identifiers stay explicit", %{
    conn: conn,
    charge: charge,
    customer: customer
  } do
    customer
    |> Customer.changeset(%{name: nil, email: nil, processor_id: nil})
    |> TestRepo.update!()

    charge
    |> Charge.changeset(%{processor_id: nil, data: %{}})
    |> TestRepo.update!()

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/payments/#{charge.id}")

    assert html =~ "Customer"
    assert html =~ customer.id
    assert html =~ "Payment record ID"
    refute html =~ ~s(id="charge-provider-id")
    assert html =~ Copy.charge_evidence_unknown()
    refute html =~ ~s(data-clipboard-text="ch_detail")
  end

  test "long Unicode labels render as text and provider IDs copy byte-for-byte", %{
    conn: conn,
    charge: charge,
    customer: customer
  } do
    display_name = "<phase257-label> " <> String.duplicate("顧客🧾", 36)
    provider_id = "ch_" <> String.duplicate("顧客-🧾", 14)

    customer
    |> Customer.changeset(%{name: display_name, owner_id: "tenant-顧客-🧾"})
    |> TestRepo.update!()

    charge
    |> Charge.changeset(%{processor_id: provider_id})
    |> TestRepo.update!()

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/payments/#{charge.id}")

    assert html =~ "&lt;phase257-label&gt;"
    refute html =~ "<phase257-label>"
    assert html =~ "顧客🧾"

    copied_provider_id =
      html
      |> Floki.parse_document!()
      |> Floki.find("#charge-provider-id")
      |> Floki.attribute("data-clipboard-text")
      |> hd()

    assert copied_provider_id == provider_id
  end

  @tag :phase25713_payment_evidence
  test "closing the drawer dismisses a staged refund and its step-up continuation", %{
    conn: conn,
    charge: charge
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    render_submit(
      view,
      "prepare_refund",
      %{"amount_minor" => "4000", "reason" => "requested_by_customer"}
    )

    render_click(element(view, "[data-ax-action-drawer-confirm]"))
    assert render(view) =~ Copy.charge_refund_verification_title()

    html = render_click(view, "cancel_pending_refund")
    refute html =~ ~s(id="accrue-admin-step-up-dialog")

    render_submit(view, "step_up_submit", %{"code" => "123456"})

    assert TestRepo.aggregate(
             from(refund in Refund, where: refund.charge_id == ^charge.id),
             :count
           ) == 1

    assert Accrue.Processor.Fake.call_count(:create_refund) == 0
  end

  @tag :phase25713_payment_guard
  test "refund review keeps large and zero-decimal minor units exact", %{conn: conn} do
    customer = insert_customer(%{name: "JPY Review", email: "jpy-review@example.com"})
    subscription = insert_subscription(customer)

    charge =
      insert_charge(customer, subscription, %{
        processor: "fake",
        processor_id: "ch_jpy_review",
        status: "succeeded",
        amount_cents: 2_147_483_000,
        currency: "jpy"
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    html =
      render_submit(
        view,
        "prepare_refund",
        %{"amount_minor" => "2147483000", "reason" => "requested_by_customer"}
      )

    assert html =~ "2,147,483,000"

    assert html =~
             AccrueAdmin.Components.MoneyFormatter.format_money(2_147_483_000, "jpy")

    refute html =~ "2,147,482,999"
  end

  @tag :phase25713_payment_guard
  test "refund confirmation revalidates the reviewed charge after step-up", %{
    conn: conn,
    charge: charge
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    _html =
      render_submit(
        view,
        "prepare_refund",
        %{"amount_minor" => "4000", "reason" => "requested_by_customer"}
      )

    _html = render_click(element(view, "[data-ax-action-drawer-confirm]", "Confirm refund"))

    charge
    |> Charge.changeset(%{amount_cents: 3_000})
    |> TestRepo.update!()

    html = render_submit(view, "step_up_submit", %{"code" => "123456"})

    assert html =~ "Charge details changed after review. No refund was submitted."

    assert TestRepo.aggregate(
             from(refund in Refund, where: refund.charge_id == ^charge.id),
             :count
           ) == 1
  end

  @tag :phase25713_payment_guard
  test "refund revalidation rejects changed money, payment identity, owner, status, and refund rows",
       %{
         conn: conn
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    for mutation <- [:currency, :status, :refund_rows, :processor_id, :owner] do
      customer = insert_customer(%{name: "Changed #{mutation}"})
      subscription = insert_subscription(customer)

      charge =
        insert_charge(customer, subscription, %{
          processor: "fake",
          processor_id: "ch_changed_#{mutation}",
          status: "succeeded",
          amount_cents: 10_000,
          currency: "usd"
        })

      insert_refund(charge, %{
        stripe_id: "re_changed_seed_#{mutation}",
        amount_minor: 2_500,
        currency: "usd",
        status: :succeeded
      })

      {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
      open_refund_drawer(view)

      render_submit(
        view,
        "prepare_refund",
        %{"amount_minor" => "4000", "reason" => "requested_by_customer"}
      )

      render_click(element(view, "[data-ax-action-drawer-confirm]"))

      case mutation do
        :currency ->
          charge |> Charge.changeset(%{currency: "eur"}) |> TestRepo.update!()

        :status ->
          charge |> Charge.changeset(%{status: "processing"}) |> TestRepo.update!()

        :refund_rows ->
          insert_refund(charge, %{
            stripe_id: "re_changed_extra_#{mutation}",
            amount_minor: 1,
            currency: "usd",
            status: :succeeded
          })

        :processor_id ->
          charge
          |> Charge.changeset(%{processor_id: "ch_new_target_after_review"})
          |> TestRepo.update!()

        :owner ->
          customer
          |> Customer.changeset(%{owner_id: "owner_changed_after_review"})
          |> TestRepo.update!()
      end

      html = render_submit(view, "step_up_submit", %{"code" => "123456"})
      assert html =~ "Charge details changed after review. No refund was submitted."
      assert Accrue.Processor.Fake.call_count(:create_refund) == 0
    end
  end

  test "refund confirmation rejects an actor that changed after review", %{
    conn: conn,
    charge: charge
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    render_submit(
      view,
      "prepare_refund",
      %{"amount_minor" => "4000", "reason" => "requested_by_customer"}
    )

    render_click(element(view, "[data-ax-action-drawer-confirm]"))
    Application.put_env(:accrue, :auth_adapter, ChangedActorAuthAdapter)

    try do
      render_submit(view, "step_up_submit", %{"code" => "123456"})
      assert Accrue.Processor.Fake.call_count(:create_refund) == 0
    after
      Application.put_env(:accrue, :auth_adapter, AuthAdapter)
    end
  end

  @tag :phase25713_payment_guard
  test "refund confirmation rejects a payment whose owner leaves active scope", %{conn: conn} do
    customer =
      insert_customer(%{owner_type: "Organization", owner_id: "org_refund_allowed"})

    subscription = insert_subscription(customer)

    charge =
      insert_charge(customer, subscription, %{
        processor: "fake",
        processor_id: "ch_scope_changed",
        status: "succeeded",
        amount_cents: 10_000
      })

    insert_refund(charge, %{
      stripe_id: "re_scope_changed_seed",
      amount_minor: 2_500,
      currency: "usd",
      status: :succeeded
    })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: "org_refund_allowed",
        active_organization_slug: "refund-allowed",
        admin_organization_ids: ["org_refund_allowed"]
      )

    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}?org=refund-allowed")
    open_refund_drawer(view)

    render_submit(
      view,
      "prepare_refund",
      %{"amount_minor" => "4000", "reason" => "requested_by_customer"}
    )

    render_click(element(view, "[data-ax-action-drawer-confirm]"))

    customer
    |> Customer.changeset(%{owner_id: "org_refund_elsewhere"})
    |> TestRepo.update!()

    render_submit(view, "step_up_submit", %{"code" => "123456"})
    assert Accrue.Processor.Fake.call_count(:create_refund) == 0
  end

  @tag :phase25713_payment_evidence
  test "refund timeout is counted at the provider boundary and cannot be blindly retried", %{
    conn: conn,
    charge: charge
  } do
    Accrue.Processor.Fake.scripted_response(:create_refund, {:error, :timeout})
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    open_refund_drawer(view)

    render_submit(
      view,
      "prepare_refund",
      %{"amount_minor" => "4000", "reason" => "requested_by_customer"}
    )

    render_click(element(view, "[data-ax-action-drawer-confirm]"))
    render_submit(view, "step_up_submit", %{"code" => "123456"})

    html = render(view)
    assert html =~ "Not confirmed"
    assert has_element?(view, "[data-role='refund-outcome'][data-status='unconfirmed']")
    assert html =~ charge.processor_id
    assert html =~ "Access scope"
    assert has_element?(view, "[data-role='refund-outcome'] a[href='#charge-activity']")
    refute has_element?(view, "[data-role='confirm-refund']")
    refute has_element?(view, "[data-ax-action-band]")
    refute has_element?(view, "[data-ax-primary-action]")
    assert Accrue.Processor.Fake.call_count(:create_refund) == 1

    html = render_click(view, "open_refund_drawer", %{})
    assert html =~ "Not confirmed"
    assert html =~ "Review scoped payment activity"
    refute has_element?(view, "[data-role='refund-form']")

    html =
      render_submit(view, "prepare_refund", %{
        "amount_minor" => "4000",
        "reason" => "requested_by_customer"
      })

    assert html =~ "Not confirmed"
    refute has_element?(view, "[data-role='refund-form']")

    render_click(view, "confirm_refund", %{})
    render_submit(view, "step_up_submit", %{"code" => "123456"})
    assert Accrue.Processor.Fake.call_count(:create_refund) == 1
  end

  test "charge detail preserves zero and three-decimal charge, refund, and fee evidence", %{
    conn: conn,
    charge: charge
  } do
    original_refund = TestRepo.one!(from(refund in Refund, where: refund.charge_id == ^charge.id))

    charge
    |> Charge.changeset(%{
      amount_cents: 0,
      currency: "jpy",
      stripe_fee_amount_minor: 0,
      data: %{"application_fee_amount" => 0}
    })
    |> TestRepo.update!()

    original_refund
    |> Refund.changeset(%{
      amount_minor: 0,
      currency: "jpy",
      stripe_fee_refunded_amount_minor: 0,
      merchant_loss_amount_minor: 0
    })
    |> TestRepo.update!()

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, zero_html} = live(conn, "/billing/payments/#{charge.id}")
    assert zero_html =~ AccrueAdmin.Components.MoneyFormatter.format_money(0, "jpy")

    three_decimal_customer =
      insert_customer(%{name: "BHD Detail", email: "bhd-detail@example.com"})

    three_decimal_subscription = insert_subscription(three_decimal_customer)

    three_decimal_charge =
      insert_charge(three_decimal_customer, three_decimal_subscription, %{
        processor: "fake",
        processor_id: "ch_bhd_detail",
        status: "succeeded",
        amount_cents: 1234,
        currency: "bhd",
        stripe_fee_amount_minor: 12,
        data: %{"application_fee_amount" => 34}
      })

    insert_refund(three_decimal_charge, %{
      stripe_id: "re_bhd_detail",
      amount_minor: 234,
      currency: "bhd",
      status: :pending,
      stripe_fee_refunded_amount_minor: 1,
      merchant_loss_amount_minor: 2
    })

    assert {:ok, _view, three_decimal_html} =
             live(conn, "/billing/payments/#{three_decimal_charge.id}")

    assert three_decimal_html =~ AccrueAdmin.Components.MoneyFormatter.format_money(1234, "bhd")
    assert three_decimal_html =~ AccrueAdmin.Components.MoneyFormatter.format_money(234, "bhd")
    assert three_decimal_html =~ AccrueAdmin.Components.MoneyFormatter.format_money(12, "bhd")
    assert three_decimal_html =~ AccrueAdmin.Components.MoneyFormatter.format_money(1, "bhd")
  end

  @tag :phase25713_payment_guard
  test "an ineligible charge exposes no refund action", %{conn: conn, charge: charge} do
    charge
    |> Charge.changeset(%{status: "failed"})
    |> TestRepo.update!()

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")
    refute has_element?(view, "[data-ax-primary-action]")
    refute has_element?(view, "[data-role='confirm-refund']")
  end

  @tag :phase25713_payment_guard
  test "a processor without the refund capability exposes no refund action", %{conn: conn} do
    customer = insert_customer(%{name: "Unsupported refund provider"})
    subscription = insert_subscription(customer)

    charge =
      insert_charge(customer, subscription, %{
        processor: "unsupported",
        processor_id: "ch_unsupported_refund",
        status: "succeeded",
        amount_cents: 10_000
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/payments/#{charge.id}")

    refute has_element?(view, "[data-ax-primary-action]")
    refute has_element?(view, "[data-role='confirm-refund']")
    assert Accrue.Processor.Fake.call_count(:create_refund) == 0
  end

  test "out-of-scope charge route redirects with denial flash before rendering detail", %{
    conn: conn
  } do
    allowed_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_allowed"})
    denied_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_denied"})
    allowed_subscription = insert_subscription(allowed_customer)
    denied_subscription = insert_subscription(denied_customer)

    allowed_charge =
      insert_charge(allowed_customer, allowed_subscription, %{
        processor: "fake",
        processor_id: "ch_org_allowed",
        status: "succeeded",
        amount_cents: 10_000
      })

    denied_charge =
      insert_charge(denied_customer, denied_subscription, %{
        processor: "fake",
        processor_id: "ch_org_denied",
        status: "succeeded",
        amount_cents: 10_000
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: "org_allowed",
        active_organization_slug: "allowed-org",
        admin_organization_ids: ["org_allowed"]
      )

    assert {:ok, _view, allowed_html} =
             live(conn, "/billing/payments/#{allowed_charge.id}?org=allowed-org")

    assert allowed_html =~ "ch_org_allowed"

    assert {:error, {:redirect, %{to: "/billing/payments?org=allowed-org", flash: flash_token}}} =
             redirect =
             live(conn, "/billing/payments/#{denied_charge.id}?org=allowed-org")

    assert %{"error" => denied} =
             Phoenix.LiveView.Utils.verify_flash(AccrueAdmin.TestEndpoint, flash_token)

    assert denied == Copy.Locked.owner_access_denied()
    assert redirect
  end

  defp insert_customer(attrs) do
    defaults = %{
      owner_type: "User",
      owner_id: Ecto.UUID.generate(),
      processor: "fake",
      processor_id: "cus_" <> Integer.to_string(System.unique_integer([:positive])),
      metadata: %{},
      data: %{}
    }

    %Customer{}
    |> Customer.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp insert_subscription(customer) do
    defaults = %{
      customer_id: customer.id,
      processor: "fake",
      processor_id: "sub_" <> Integer.to_string(System.unique_integer([:positive])),
      metadata: %{},
      data: %{},
      lock_version: 1
    }

    %Subscription{}
    |> Subscription.changeset(defaults)
    |> TestRepo.insert!()
  end

  defp insert_charge(customer, subscription, attrs) do
    defaults = %{
      customer_id: customer.id,
      subscription_id: subscription.id,
      currency: "usd",
      metadata: %{},
      data: %{},
      lock_version: 1
    }

    %Charge{}
    |> Charge.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp insert_refund(charge, attrs) do
    defaults = %{
      charge_id: charge.id,
      amount_minor: 1_000,
      currency: "usd",
      metadata: %{},
      data: %{},
      lock_version: 1
    }

    %Refund{}
    |> Refund.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp data_attr_count(html, attr) do
    attr
    |> Regex.escape()
    |> then(&Regex.compile!("\\b" <> &1 <> "(?:\\s|=|>)"))
    |> Regex.scan(html)
    |> length()
  end

  defp heading_count(html, tag) do
    tag
    |> Regex.escape()
    |> then(&Regex.compile!("<" <> &1 <> "\\b"))
    |> Regex.scan(html)
    |> length()
  end

  defp open_refund_drawer(view) do
    render_click(element(view, "[data-ax-primary-action]", "Refund charge"))
  end

  defp assert_payment_result_order(html) do
    markers = [
      ~s(data-component-group="detail-header-metadata-actions"),
      ~s(data-ax-drill-section="fee-breakdown"),
      ~s(data-ax-drill-section="refunds"),
      ~s(data-role="refund-outcome"),
      "data-ax-lazy-activity",
      ~s(data-ax-drill-section="related-references"),
      "data-ax-lazy-json"
    ]

    positions =
      Enum.map(markers, fn marker ->
        case :binary.match(html, marker) do
          {position, _length} -> position
          :nomatch -> flunk("missing payment result order marker: #{marker}")
        end
      end)

    assert positions == Enum.sort(positions)
  end
end
