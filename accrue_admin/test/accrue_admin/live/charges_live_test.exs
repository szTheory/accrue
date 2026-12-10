defmodule AccrueAdmin.ChargesLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Billing.{Charge, Customer, Refund, Subscription}
  alias AccrueAdmin.Copy
  alias AccrueAdmin.ListContracts
  alias AccrueAdmin.TestRepo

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
  end

  setup do
    prior = Application.get_env(:accrue, :auth_adapter)
    Application.put_env(:accrue, :auth_adapter, AuthAdapter)
    on_exit(fn -> Application.put_env(:accrue, :auth_adapter, prior) end)

    customer = insert_customer(%{name: "Charge Customer", email: "charge-list@example.com"})
    subscription = insert_subscription(customer)

    charge =
      insert_charge(customer, subscription, %{
        processor_id: "ch_open",
        status: "succeeded",
        amount_cents: 5_000,
        stripe_fee_amount_minor: 125,
        fees_settled_at: DateTime.utc_now()
      })

    insert_refund(charge, %{
      stripe_id: "re_existing",
      amount_minor: 2_500,
      currency: "usd",
      status: :succeeded
    })

    {:ok, charge: charge}
  end

  test "filters charge rows by fee settlement", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/payments?fees_settled=true")

    assert html =~ Copy.payments_list_heading()
    refute html =~ Copy.payments_list_subtitle()
    assert html =~ "Succeeded"
    assert html =~ "/billing/payments/"
    refute html =~ "Automatic tax off"
    refute html =~ "ax-text-12"
  end

  @tag :phase2574_payment_identity
  test "customer and payment ID occupy distinct cells and link to their own records", %{
    conn: conn,
    charge: charge
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/payments?view=all")
    document = Floki.parse_document!(html)
    row = Floki.find(document, "tr[data-row-id]") |> Enum.find(&(Floki.text(&1) =~ "ch_open"))

    assert row

    assert length(
             Floki.find(
               row,
               ".ax-id-badge-plain[data-clipboard-text='ch_open'][data-clipboard-label='Processor payment ID'][aria-label='Copy processor payment ID']"
             )
           ) == 1

    refute Floki.text(row) =~ "Processor payment ID"
    assert Floki.text(row) =~ "charge-list@example.com"

    [payment_link] = Floki.find(row, "a[data-role='payment-detail-link']")
    assert String.trim(Floki.text(payment_link)) == "$50.00"

    assert Floki.attribute(payment_link, "aria-label") == [
             "View $50.00 payment for Charge Customer, ID ch_open"
           ]

    [payment_href] = Floki.attribute(payment_link, "href")
    payment_uri = URI.parse(payment_href)
    assert payment_uri.path == "/billing/payments/#{charge.id}"
    assert URI.decode_query(payment_uri.query) == %{"return_to" => "/billing/payments?view=all"}

    [customer_link] = Floki.find(row, "a[data-role='payment-customer-link']")
    assert String.trim(Floki.text(customer_link)) == "Charge Customer"

    assert Floki.attribute(customer_link, "aria-label") == [
             "Customer details for Charge Customer"
           ]

    [customer_href] = Floki.attribute(customer_link, "href")
    assert URI.parse(customer_href).path == "/billing/customers/#{charge.customer_id}"
    assert {:ok, customer, _html} = live(conn, customer_href)

    assert has_element?(
             customer,
             ".ax-detail-back-link a[href='/billing/payments?view=all']",
             "Back to payments"
           )

    card =
      Floki.find(document, ".ax-data-table-card") |> Enum.find(&(Floki.text(&1) =~ "ch_open"))

    assert card

    assert Floki.attribute(Floki.find(card, "a[data-role='payment-detail-link']"), "href") == [
             payment_href
           ]

    assert Floki.attribute(Floki.find(card, "a[data-role='payment-customer-link']"), "href") == [
             customer_href
           ]

    assert length(
             Floki.find(
               card,
               ".ax-id-badge-plain[data-clipboard-text='ch_open'][data-clipboard-label='Processor payment ID'][aria-label='Copy processor payment ID']"
             )
           ) == 1

    refute Floki.text(card) =~ "Processor payment ID"

    assert length(Floki.find(card, ".ax-id-badge[data-clipboard-text]")) == 1
  end

  @tag :phase2574_payment_identity
  test "duplicate customer names keep distinct payments and local IDs stay explicitly labelled",
       %{
         conn: conn,
         charge: processor_charge
       } do
    duplicate_customer =
      insert_customer(%{name: "Charge Customer", email: "duplicate-charge@example.com"})

    duplicate_subscription = insert_subscription(duplicate_customer)

    local_charge =
      insert_charge(duplicate_customer, duplicate_subscription, %{
        processor_id: nil,
        status: "succeeded",
        amount_cents: 7_500,
        stripe_fee_amount_minor: 225,
        fees_settled_at: DateTime.utc_now()
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/payments?view=all")
    rows = Floki.parse_document!(html) |> Floki.find("tr[data-row-id]")

    processor_row =
      Enum.find(rows, &(Floki.attribute(&1, "data-row-id") == [processor_charge.id]))

    local_row = Enum.find(rows, &(Floki.attribute(&1, "data-row-id") == [local_charge.id]))

    assert processor_row
    assert local_row
    assert Floki.text(processor_row) =~ "Charge Customer"
    assert Floki.text(processor_row) =~ "ch_open"
    assert Floki.text(processor_row) =~ "$50.00"
    assert Floki.text(local_row) =~ "Charge Customer"
    assert Floki.text(local_row) =~ "Payment record ID"
    assert Floki.text(local_row) =~ "$75.00"
    refute processor_charge.id == local_charge.id

    local_id = to_string(local_charge.id)

    assert length(
             Floki.find(
               local_row,
               "[data-clipboard-text='#{local_id}'][data-clipboard-label='Payment record ID'][aria-label='Copy payment record ID']"
             )
           ) == 1

    [payment_link] = Floki.find(local_row, "a[data-role='payment-detail-link']")

    assert Floki.attribute(payment_link, "aria-label") == [
             "View $75.00 payment for Charge Customer, ID #{local_id}"
           ]

    [payment_href] = Floki.attribute(payment_link, "href")
    assert URI.parse(payment_href).path == "/billing/payments/#{local_id}"

    [customer_link] = Floki.find(local_row, "a[data-role='payment-customer-link']")

    assert Floki.attribute(customer_link, "aria-label") == [
             "Customer details for Charge Customer"
           ]

    [customer_href] = Floki.attribute(customer_link, "href")
    assert URI.parse(customer_href).path == "/billing/customers/#{duplicate_customer.id}"
  end

  test "payment search guidance and status labels match available filters", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/payments?view=all")
    parsed = Floki.parse_document!(html)

    [search_label] = Floki.find(parsed, "label[for='payments-filter-q']")
    assert Floki.text(search_label) == "Search"
    assert Floki.find(parsed, "[aria-label='Payment summary']") == []

    assert parsed
           |> Floki.find("#payments-filter-status option")
           |> Enum.map(&(Floki.text(&1) |> String.trim())) ==
             ["All statuses (1)", "Succeeded (1)", "Failed", "Pending", "Refunded"]

    assert Floki.find(parsed, "input[name='customer_id']") == []
    assert html =~ "Customer name, email, customer ID, or payment ID"
    assert html =~ "Fee settlement"
    assert html =~ "All fee states"
  end

  test "mounted filter changes preserve Payment history, All view, criteria, and owner scope", %{
    conn: conn
  } do
    organization_id = Ecto.UUID.generate()
    foreign_organization_id = Ecto.UUID.generate()

    owner_customer =
      insert_customer(%{
        name: "Payment Scope Customer",
        email: "payment-scope-owner@example.com",
        owner_type: "Organization",
        owner_id: organization_id
      })

    owner_subscription = insert_subscription(owner_customer)

    insert_charge(owner_customer, owner_subscription, %{
      processor_id: "ch_payment_scope_owner",
      status: "succeeded",
      amount_cents: 5_000,
      stripe_fee_amount_minor: 125,
      fees_settled_at: DateTime.utc_now()
    })

    foreign_customer =
      insert_customer(%{
        name: "Payment Scope Customer",
        email: "payment-scope-foreign@example.com",
        owner_type: "Organization",
        owner_id: foreign_organization_id
      })

    foreign_subscription = insert_subscription(foreign_customer)

    insert_charge(foreign_customer, foreign_subscription, %{
      processor_id: "ch_payment_scope_foreign",
      status: "succeeded",
      amount_cents: 5_000,
      stripe_fee_amount_minor: 125,
      fees_settled_at: DateTime.utc_now()
    })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: organization_id,
        active_organization_slug: "payment-owner",
        admin_organization_ids: [organization_id]
      )

    assert {:ok, view, html} =
             live(
               conn,
               "/billing/payments?org=payment-owner&view=all&status=succeeded&fees_settled=true"
             )

    assert html =~ "ch_payment_scope_owner"
    refute html =~ "ch_payment_scope_foreign"

    initial_document = Floki.parse_document!(html)

    assert Floki.text(Floki.find(initial_document, "#payments-filter-status option[value='']")) ==
             "All statuses (1)"

    [clear_link] = Floki.find(initial_document, "a[data-ax-clear-all]")
    assert Floki.attribute(clear_link, "href") == ["/billing/payments?org=payment-owner"]

    [payment_path] =
      initial_document
      |> Floki.find("tr a[aria-label$='ID ch_payment_scope_owner']")
      |> Floki.attribute("href")

    assert {:ok, _detail, detail_html} = live(conn, payment_path)

    [return_path] =
      detail_html
      |> Floki.parse_document!()
      |> Floki.find(".ax-breadcrumbs a")
      |> Floki.attribute("href")

    assert URI.parse(return_path).path == "/billing/payments"

    assert URI.decode_query(URI.parse(return_path).query) == %{
             "org" => "payment-owner",
             "view" => "all",
             "status" => "succeeded",
             "fees_settled" => "true"
           }

    payment_form = element(view, "[data-role='filter-form']")

    html =
      render_change(payment_form, %{
        "_target" => ["q"],
        "_csrf_token" => "transport-csrf",
        "_unused_customer_id" => "stale-transport-value",
        "status" => "succeeded",
        "q" => "Payment Scope",
        "customer_id" => owner_customer.id,
        "fees_settled" => "true",
        "view" => "all"
      })

    q_patch = assert_patch_kind(view, :replace)
    q_params = q_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert q_params == %{
             "org" => "payment-owner",
             "view" => "all",
             "status" => "succeeded",
             "q" => "Payment Scope",
             "customer_id" => owner_customer.id,
             "fees_settled" => "true"
           }

    refute Map.has_key?(q_params, "_target")
    refute Map.has_key?(q_params, "_csrf_token")
    refute Map.has_key?(q_params, "_unused_customer_id")
    assert html =~ "ch_payment_scope_owner"
    refute html =~ "ch_payment_scope_foreign"

    document = Floki.parse_document!(html)
    [query] = Floki.find(document, "#payments-filter-q")
    assert Floki.attribute(query, "value") == ["Payment Scope"]
    [customer_id] = Floki.find(document, "input[type='hidden'][name='customer_id']")
    assert Floki.attribute(customer_id, "value") == [owner_customer.id]
    [status] = Floki.find(document, "#payments-filter-status option[selected]")
    assert Floki.attribute(status, "value") == ["succeeded"]
    [fees_settled] = Floki.find(document, "#payments-filter-fees_settled option[selected]")
    assert Floki.attribute(fees_settled, "value") == ["true"]
    [view_input] = Floki.find(document, "input[name='view']")
    assert Floki.attribute(view_input, "value") == ["all"]

    html =
      render_change(payment_form, %{
        "_target" => ["status"],
        "_csrf_token" => "transport-csrf",
        "_unused_customer_id" => "stale-transport-value",
        "status" => "failed",
        "q" => "Payment Scope",
        "customer_id" => owner_customer.id,
        "fees_settled" => "true",
        "view" => "all"
      })

    status_patch = assert_patch_kind(view, :push)
    status_params = status_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert status_params["status"] == "failed"
    assert status_params["view"] == "all"
    assert status_params["org"] == "payment-owner"
    assert has_element?(view, "#payments-filter-status option[value='failed'][selected]")
    refute html =~ "ch_payment_scope_owner"
    refute html =~ "ch_payment_scope_foreign"

    html =
      render_change(payment_form, %{
        "_target" => ["fees_settled"],
        "_csrf_token" => "transport-csrf",
        "_unused_customer_id" => "stale-transport-value",
        "status" => "failed",
        "q" => "Payment Scope",
        "customer_id" => owner_customer.id,
        "fees_settled" => "false",
        "view" => "all"
      })

    fees_patch = assert_patch_kind(view, :push)
    fees_params = fees_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert fees_params["fees_settled"] == "false"
    assert fees_params["view"] == "all"
    assert fees_params["org"] == "payment-owner"
    refute html =~ "ch_payment_scope_owner"
    refute html =~ "ch_payment_scope_foreign"

    html =
      render_submit(payment_form, %{
        "status" => "succeeded",
        "q" => "Payment Scope",
        "customer_id" => owner_customer.id,
        "fees_settled" => "true",
        "view" => "all"
      })

    submit_patch = assert_patch_kind(view, :push)
    submit_params = submit_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    assert submit_params["status"] == "succeeded"
    assert submit_params["view"] == "all"
    assert submit_params["org"] == "payment-owner"
    assert html =~ "ch_payment_scope_owner"
    refute html =~ "ch_payment_scope_foreign"
  end

  test "renders Copy-backed filtered empty index when search excludes all payments", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(conn, "/billing/payments?q=___accrue_empty_fixture___")

    assert html =~ Copy.payments_list_filtered_empty_title()
    assert html =~ Copy.payments_list_filtered_empty_body()
  end

  test "the Status filter switches between the failed queue and all payments", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/payments?status=failed")

    toolbar = element(view, "form[data-role='filter-form']")
    assert has_element?(view, "#payments-filter-status option[value='failed'][selected]")

    html = render_change(toolbar, %{"_target" => ["status"], "status" => ""})
    assert_patch(view, "/billing/payments")
    assert html =~ "ch_open"
    assert has_element?(view, "#payments-filter-status option[value='']", "All statuses (1)")
    refute has_element?(view, "#payments-filter-status option[selected]")

    html =
      render_change(toolbar, %{"_target" => ["status"], "status" => "failed", "view" => "all"})

    assert has_element?(view, "#payments-filter-status option[value='failed'][selected]")
    refute html =~ "ch_open"
  end

  test "renders Payments through PageHeader with exactly one h1", %{conn: conn} do
    contract = ListContracts.fetch!(:payments)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route <> "?view=all")

    assert_page_header_contract(html, contract)
    assert html =~ contract.page_header.title
    refute html =~ "Review payments, investigate failures, and check recorded fees."
    refute html =~ ">Charges<"
    assert_single_filter_form(html)
  end

  test "bare payments route shows all statuses with no active filters", %{conn: conn} do
    contract = ListContracts.fetch!(:payments)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route)

    document = Floki.parse_document!(html)
    assert Floki.find(document, "[data-ax-view-nav]") == []
    assert Floki.find(document, "#payments-filter-status option[selected]") == []
    assert Floki.find(document, "[data-ax-clear-all]") == []
    assert Floki.text(Floki.find(document, "[data-ax-result-count]")) =~ "Showing 1 payment"
    assert html =~ "ch_open"
    refute html =~ "total payments"
    refute html =~ "/billing/charges"
  end

  test "payment clear-all drops filters and preserves organization scope", %{conn: conn} do
    org_id = Ecto.UUID.generate()
    customer_filter_id = Ecto.UUID.generate()

    conn =
      conn
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/payments?org=allowed-org&status=failed&q=ch&customer_id=#{customer_filter_id}&fees_settled=false&phase197_state=loading-skeleton"
             )

    assert html =~ ~s(data-ax-clear-all)
    assert html =~ ~s(href="/billing/payments?org=allowed-org")
    refute html =~ "phase197_state=loading-skeleton"
  end

  test "distinguishes payment populated, first-run-empty, filtered-empty, queue-empty, and loading states",
       %{conn: conn} do
    contract = ListContracts.fetch!(:payments)
    {loading_key, loading_value} = ListContracts.loading_fixture()

    populated_conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, populated_html} = live(populated_conn, contract.route <> "?view=all")
    assert_list_state(populated_html, contract, "populated")
    populated_document = Floki.parse_document!(populated_html)
    [payment_row] = Floki.find(populated_document, "tbody > tr[data-row-id]")
    payment_row_text = Floki.text(payment_row)
    assert payment_row_text =~ "ch_open"
    assert payment_row_text =~ "Charge Customer"
    assert payment_row_text =~ "Succeeded"
    assert payment_row_text =~ "$50.00"
    assert [result_count] = Floki.find(populated_document, "[data-ax-result-count]")
    assert Floki.text(result_count) =~ "Showing 1 payment"

    empty_org = Ecto.UUID.generate()

    first_run_conn =
      Phoenix.ConnTest.build_conn()
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: empty_org,
        active_organization_slug: "empty-payments",
        admin_organization_ids: [empty_org]
      )

    assert {:ok, _view, first_run_html} =
             live(first_run_conn, contract.route <> "?org=empty-payments")

    assert_list_state(first_run_html, contract, "first-run-empty")
    assert first_run_html =~ contract.states.first_run_empty

    assert Floki.text(
             Floki.find(
               Floki.parse_document!(first_run_html),
               "#payments-filter-status option[value='']"
             )
           ) == "All statuses"

    refute first_run_html =~ ~s(data-ax-clear-all)
    assert Floki.find(Floki.parse_document!(first_run_html), "[data-ax-result-count]") == []

    filtered_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, filtered_html} =
             live(filtered_conn, contract.route <> "?view=all&q=___phase197_no_payment___")

    assert_list_state(filtered_html, contract, "filtered-empty")
    assert filtered_html =~ contract.states.filtered_empty
    assert filtered_html =~ ~s(data-ax-clear-all)
    assert Floki.find(Floki.parse_document!(filtered_html), "[data-ax-result-count]") == []

    queue_org = Ecto.UUID.generate()
    queue_customer = insert_customer(%{owner_type: "Organization", owner_id: queue_org})
    queue_subscription = insert_subscription(queue_customer)

    insert_charge(queue_customer, queue_subscription, %{
      processor_id: "ch_paid",
      status: "succeeded"
    })

    queue_conn =
      Phoenix.ConnTest.build_conn()
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: queue_org,
        active_organization_slug: "queue-payments",
        admin_organization_ids: [queue_org]
      )

    assert {:ok, _view, queue_html} =
             live(queue_conn, contract.route <> "?org=queue-payments&status=failed")

    assert_list_state(queue_html, contract, "filtered-empty")
    assert queue_html =~ ~s(data-ax-empty-reason="queue")
    assert queue_html =~ contract.states.queue_empty
    assert queue_html =~ ~s(data-ax-clear-all)
    refute queue_html =~ contract.states.first_run_empty
    assert Floki.find(Floki.parse_document!(queue_html), "[data-ax-result-count]") == []

    loading_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, loading_html} =
             live(loading_conn, contract.route <> "?#{loading_key}=#{loading_value}")

    assert_list_state(loading_html, contract, "loading-skeleton")
    assert loading_html =~ ~s(aria-busy="true")
    assert loading_html =~ contract.states.loading
    loading_document = Floki.parse_document!(loading_html)

    assert Floki.find(loading_document, "[data-role='loading-skeleton'] [data-skeleton-row]") !=
             []

    assert Floki.find(loading_document, "[data-ax-result-count]") == []
  end

  test "keeps filtered payment results focused on payment and customer identity", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/payments?q=Charge+Customer")

    assert_table_headings_in_order(html, [
      "Customer",
      "Payment recorded",
      "Status",
      "Amount",
      "Payment ID"
    ])

    document = Floki.parse_document!(html)
    customer_details = Floki.find(document, ".ax-payment-customer .ax-data-table-value-detail")
    assert customer_details != []
    assert Enum.all?(customer_details, &(Floki.text(&1) == "charge-list@example.com"))
    assert Floki.find(document, "[data-ax-filter-chips] [data-filter='q']") == []
    assert Floki.text(Floki.find(document, "[data-ax-result-count]")) =~ "Showing 1 payment"
    assert Floki.attribute(document, "input[name='q']", "value") == ["Charge Customer"]

    refute html =~ "/billing/charges"
    refute html =~ "Stripe fee"
    refute html =~ "Fees settled"
    refute html =~ "Automatic tax off"
  end

  test "searches customer names, emails and IDs within an inclusive UTC date range", %{
    conn: conn,
    charge: charge
  } do
    charge
    |> Ecto.Changeset.change(inserted_at: ~U[2026-10-31 23:59:59.999999Z])
    |> TestRepo.update!()

    customer = TestRepo.get!(Customer, charge.customer_id)

    outside =
      customer
      |> insert_charge(TestRepo.get!(Subscription, charge.subscription_id), %{
        processor_id: "ch_november",
        status: "succeeded"
      })
      |> Ecto.Changeset.change(inserted_at: ~U[2026-11-01 00:00:00.000000Z])
      |> TestRepo.update!()

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    for query <- [
          "Charge Customer",
          "charge-list@example.com",
          customer.id,
          customer.processor_id
        ] do
      params = %{
        "view" => "all",
        "q" => query,
        "recorded_from" => "2026-10-01",
        "recorded_through" => "2026-10-31"
      }

      assert {:ok, _view, html} = live(conn, "/billing/payments?#{URI.encode_query(params)}")
      document = Floki.parse_document!(html)

      [recorded_at] = Floki.find(document, ~s(tr[data-row-id="#{charge.id}"] [data-time-display]))
      assert Floki.attribute(recorded_at, "data-time-format") == ["datetime"]
      assert Floki.attribute(recorded_at, "data-time-show-zone") == ["false"]
      assert Floki.text(Floki.find(recorded_at, "time")) == "Oct 31, 2026 23:59:59"

      assert Floki.find(document, ~s(tr[data-row-id="#{outside.id}"])) == []
      assert Floki.find(document, "input[type='date'][value='2026-10-31']") != []

      assert Floki.find(document, "#payments-filter-secondary summary") |> Floki.text() =~
               "More filters"

      assert [link] =
               Floki.find(
                 document,
                 ~s(tr[data-row-id="#{charge.id}"] [data-role="payment-detail-link"])
               )

      [href] = Floki.attribute(link, "href")

      origin =
        href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query() |> Map.fetch!("return_to")

      assert origin |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query() == params

      assert {:ok, detail, _html} = live(conn, href)
      assert has_element?(detail, "nav[aria-label='Breadcrumb'] a[href='#{origin}']", "Payments")
      refute has_element?(detail, ".ax-detail-back-link")
    end
  end

  test "formats exact payment amounts and leaves unsupported currencies unavailable", %{
    conn: conn,
    charge: charge
  } do
    charge
    |> Charge.changeset(%{amount_cents: 0, currency: "jpy", stripe_fee_amount_minor: 0})
    |> TestRepo.update!()

    three_decimal_customer = insert_customer(%{name: "Three Decimal", email: "bhd@example.com"})
    three_decimal_subscription = insert_subscription(three_decimal_customer)

    insert_charge(three_decimal_customer, three_decimal_subscription, %{
      processor_id: "ch_three_decimal",
      status: "succeeded",
      amount_cents: 1234,
      currency: "bhd"
    })

    unsupported_customer =
      insert_customer(%{name: "Unsupported", email: "bad-currency@example.com"})

    unsupported_subscription = insert_subscription(unsupported_customer)

    insert_charge(unsupported_customer, unsupported_subscription, %{
      processor_id: "ch_unknown_currency",
      status: "succeeded",
      amount_cents: 1234,
      currency: "not-a-currency"
    })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/payments?view=all")

    document = Floki.parse_document!(html)
    rows = Floki.find(document, "tr[data-row-id]")

    amount_column =
      document |> Floki.find("table thead th") |> Enum.find_index(&(Floki.text(&1) == "Amount"))

    amount_text = fn processor_id ->
      row = Enum.find(rows, &(Floki.text(&1) =~ processor_id))
      row |> Floki.find("td") |> Enum.at(amount_column) |> Floki.text() |> String.trim()
    end

    assert amount_text.("ch_open") == AccrueAdmin.Components.MoneyFormatter.format_money(0, "jpy")

    assert amount_text.("ch_three_decimal") ==
             AccrueAdmin.Components.MoneyFormatter.format_money(1234, "bhd")

    assert amount_text.("ch_unknown_currency") == "--"
  end

  defp insert_customer(attrs) do
    defaults = %{
      owner_type: "User",
      owner_id: Ecto.UUID.generate(),
      processor: "stripe",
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
      processor: "stripe",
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
      processor: "stripe",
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

  defp assert_patch_kind(view, expected_kind) do
    {ref, topic, _proxy_pid} = view.proxy

    assert_receive {^ref, {:patch, ^topic, %{to: to, kind: ^expected_kind}}}

    to
  end

  defp assert_page_header_contract(html, contract) do
    assert html =~ ~s(data-ax-page-header)
    assert html =~ ~s(data-ax-page-title)
    assert html =~ ~s(data-component-group="page-header-actions-breadcrumbs")
    assert html =~ ~s(data-ax-page-filter-toolbar)
    assert_one_h1(html)
    assert html =~ ~s(data-ax-list="#{contract.list_id}")
  end

  defp assert_single_filter_form(html) do
    assert html
           |> Floki.parse_document!()
           |> Floki.find(~s([data-role="filter-form"]))
           |> length() == 1
  end

  defp assert_list_state(html, contract, state) do
    assert html =~ ~s(data-ax-list="#{contract.list_id}")
    assert html =~ ~s(data-ax-state="#{state}")
  end

  defp assert_one_h1(html) do
    assert html |> Floki.parse_document!() |> Floki.find("h1") |> length() == 1
  end

  defp assert_table_headings_in_order(html, labels) do
    text =
      html
      |> Floki.parse_document!()
      |> Floki.find("th")
      |> Enum.map_join(" ", &Floki.text/1)

    assert_in_order(text, labels)
  end

  defp assert_in_order(text, labels) do
    positions =
      Enum.map(labels, fn label ->
        {label, :binary.match(text, label)}
      end)

    missing =
      for {label, :nomatch} <- positions do
        label
      end

    assert missing == []

    positions
    |> Enum.map(fn {label, {position, _length}} -> {label, position} end)
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.each(fn [{left_label, left_position}, {right_label, right_position}] ->
      assert left_position < right_position,
             "expected #{inspect(left_label)} to render before #{inspect(right_label)}"
    end)
  end
end
