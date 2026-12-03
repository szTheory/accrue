defmodule AccrueAdmin.CustomerLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Billing
  alias Accrue.Billing.{Charge, Customer, Invoice, PaymentMethod, Subscription}
  alias Accrue.Events
  alias Accrue.Processor.Fake
  alias Accrue.Test.Factory
  alias AccrueAdmin.Copy
  alias AccrueAdmin.Live.CustomerLive
  alias AccrueAdmin.OwnerScope
  alias AccrueAdmin.Queries.Customers
  alias AccrueAdmin.TestRepo

  import Ecto.Query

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

    %{customer: customer} =
      Factory.customer(%{email: "detail@example.com", metadata: %{"segment" => "enterprise"}})

    {:ok, subscription} = Billing.subscribe(customer, "price_basic")

    {:ok, _stripe_subscription} =
      Fake.transition(subscription.processor_id, :active, synthesize_webhooks: false)

    subscription =
      subscription.id
      |> then(&TestRepo.get!(Accrue.Billing.Subscription, &1))
      |> Accrue.Billing.Subscription.changeset(%{
        automatic_tax_disabled_reason: "requires_location_inputs"
      })
      |> TestRepo.update!()

    payment_method =
      TestRepo.insert!(
        PaymentMethod.changeset(%PaymentMethod{}, %{
          customer_id: customer.id,
          processor: "fake",
          processor_id: "pm_detail",
          type: "card",
          card_brand: "visa",
          card_last4: "4242",
          exp_month: 1,
          exp_year: 2032
        })
      )

    blocked_payment_method =
      TestRepo.insert!(
        PaymentMethod.changeset(%PaymentMethod{}, %{
          customer_id: customer.id,
          processor: "braintree",
          processor_id: "pm_blocked",
          type: "card",
          card_brand: "mastercard",
          card_last4: "5454",
          exp_month: 4,
          exp_year: 2034
        })
      )

    Fake.scripted_response(:retrieve_payment_method, {:ok, scripted_pm("pm_9999", "9999")})
    Fake.scripted_response(:attach_payment_method, {:ok, scripted_pm("pm_9999", "9999")})
    Fake.scripted_response(:detach_payment_method, {:ok, scripted_pm("pm_9999", "9999")})
    {:ok, deletable_payment_method} = Billing.attach_payment_method(customer, "pm_9999")

    subscription =
      subscription
      |> Subscription.changeset(%{
        processor: "braintree",
        data:
          Map.put(
            subscription.data || %{},
            "payment_method_token",
            blocked_payment_method.processor_id
          )
      })
      |> TestRepo.update!()

    customer =
      customer
      |> Customer.changeset(%{
        name: "Detail Customer",
        default_payment_method_id: payment_method.id,
        preferred_locale: "en",
        preferred_timezone: "America/New_York",
        metadata: %{"segment" => "enterprise"}
      })
      |> TestRepo.update!()

    TestRepo.insert!(
      Invoice.changeset(%Invoice{}, %{
        customer_id: customer.id,
        subscription_id: subscription.id,
        processor: "fake",
        processor_id: "in_detail",
        status: :open,
        currency: "usd",
        amount_remaining_minor: 7_500,
        number: "INV-001",
        automatic_tax_disabled_reason: "finalization_requires_location_inputs",
        last_finalization_error_code: "customer_tax_location_invalid"
      })
    )

    TestRepo.insert!(
      Charge.changeset(%Charge{}, %{
        customer_id: customer.id,
        subscription_id: subscription.id,
        payment_method_id: payment_method.id,
        processor: "fake",
        processor_id: "ch_detail",
        amount_cents: 7_500,
        currency: "usd",
        status: "succeeded"
      })
    )

    {:ok, _event} =
      Events.record(%{
        type: "customer.updated",
        subject_type: "Customer",
        subject_id: customer.id,
        actor_type: "admin",
        actor_id: "admin_1"
      })

    {:ok,
     customer: customer,
     blocked_payment_method: blocked_payment_method,
     default_payment_method: payment_method,
     deletable_payment_method: deletable_payment_method}
  end

  # --- Phase 198: Customer-360 DETAIL contract tests ---

  test "customer context separates primary billing identity from secondary records", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, html} = live(conn, "/billing/customers/#{customer.id}")
    document = Floki.parse_document!(html)
    primary = document |> Floki.find("[data-customer-context]") |> Floki.text()
    assert primary =~ "Viewing scope"
    assert primary =~ "Billed owner"
    assert primary =~ "Human identity unavailable"
    refute primary =~ customer.owner_id
    refute primary =~ "Current Admin"
    assert html =~ customer.email

    assert has_element?(
             view,
             ~s{details[data-ax-drill-section="customer-record-details"]:not([open])}
           )

    metadata =
      document
      |> Floki.find(~s(details[data-ax-drill-section="customer-record-details"]))
      |> Floki.text()

    assert metadata =~ "Customer record ID"
    assert metadata =~ customer.id
    assert metadata =~ "Processor customer ID"
    assert metadata =~ customer.processor_id
    assert metadata =~ "Owner record"
    assert metadata =~ "User #{customer.owner_id}"
    assert metadata =~ customer.owner_id
    assert metadata =~ "Current Admin"
    assert metadata =~ "Admin user admin_1"
    refute metadata =~ "Billed owner"
    assert metadata =~ "Preferred locale"
    refute has_element?(view, "[data-ax-related-resources]")
    refute html =~ "status active"
    refute html =~ " · false"
  end

  test "customer subscription without a processor ID keeps an exact, named investigation link", %{
    conn: conn,
    customer: customer
  } do
    subscription = TestRepo.one!(from(s in Subscription, where: s.customer_id == ^customer.id))
    subscription |> Ecto.Changeset.change(processor_id: nil) |> TestRepo.update!()
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}?tab=subscriptions")
    records = ~s(section[aria-label="Customer record sets"])

    assert has_element?(
             view,
             ~s(#{records} .ax-id-badge-plain[data-clipboard-text="#{subscription.id}"])
           )

    assert has_element?(
             view,
             ~s(#{records} a[aria-label="View subscription #{subscription.id}"]),
             "View subscription"
           )
  end

  test "billed organization name comes only from a matching authorized organization context", %{
    conn: conn,
    customer: customer
  } do
    customer
    |> Customer.changeset(%{owner_type: "Organization", owner_id: "org_northstar"})
    |> TestRepo.update!()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: "org_northstar",
        active_organization_slug: "northstar-research",
        active_organization_name: "Northstar Research",
        admin_organization_ids: ["org_northstar"]
      )

    {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}?org=northstar-research")
    primary = view |> element("[data-customer-context]") |> render()
    assert primary =~ "Northstar Research"
    assert primary =~ "Organization"
    refute primary =~ "Human identity unavailable"
    refute primary =~ "org_northstar"

    # A global view may carry a previous organization session. It is not an owner-name lookup.
    {:ok, global, _html} = live(conn, "/billing/customers/#{customer.id}")
    global_context = global |> element("[data-customer-context]") |> render()
    refute global_context =~ "Northstar Research"
    assert global_context =~ "Human identity unavailable"
  end

  test "subscription peer rows retain simultaneous cancellation and paused-collection context", %{
    conn: conn,
    customer: customer
  } do
    subscription = TestRepo.one!(from(s in Subscription, where: s.customer_id == ^customer.id))
    period_end = DateTime.add(Accrue.Clock.utc_now(), 3600, :second)

    subscription
    |> Ecto.Changeset.change(
      status: :active,
      cancel_at_period_end: true,
      current_period_end: %{period_end | microsecond: {0, 6}},
      pause_collection: %{"behavior" => "void"}
    )
    |> TestRepo.update!()

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, html} = live(conn, "/billing/customers/#{customer.id}?tab=subscriptions")
    assert has_element?(view, ".ax-customer-peer-state", "Cancellation scheduled")
    assert has_element?(view, ".ax-customer-peer-state", "Collection paused")
    refute html =~ " · false"
  end

  test "customer peer tabs patch the mounted view", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, html} = live(conn, "/billing/customers/#{customer.id}?tab=subscriptions")

    links =
      html
      |> Floki.parse_document!()
      |> Floki.find(~s(nav[aria-label="Customer peer record sets"] a))

    assert Enum.all?(links, &(Floki.attribute(&1, "data-phx-link") == ["patch"]))
    pid = view.pid

    view
    |> element(~s(nav[aria-label="Customer peer record sets"] a), "Invoices")
    |> render_click()

    assert_patch(view)
    assert view.pid == pid
    assert has_element?(view, ~s(a[aria-current="page"]), "Invoices")
    assert render(view) =~ "INV-001"
  end

  test "D-05 D-06 D-14 D-15 D-16 renders Customer-360 peer nav and lazy detail contract", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/customers/#{customer.id}")

    assert heading_count(html, "h1") == 1
    assert data_attr_count(html, "data-ax-summary-list") == 1
    assert data_attr_count(html, "data-ax-related-resources") == 0
    assert data_attr_count(html, "data-ax-lazy-activity") == 1
    assert data_attr_count(html, "data-ax-lazy-json") == 1
    assert data_attr_count(html, "data-ax-primary-action") <= 2

    for label <- [
          "Owner",
          "Processor customer ID",
          "Preferred locale",
          "Timezone",
          "Default payment method",
          "Tax risk",
          "Access"
        ] do
      assert html =~ label
    end

    assert peer_nav_labels(html) == ["Subscriptions", "Invoices", "Payments"]

    {record_sets_index, _length} = :binary.match(html, ~s(aria-label="Customer record sets"))

    {payment_methods_index, _length} =
      :binary.match(html, ~s(data-ax-drill-section="payment-methods"))

    assert record_sets_index < payment_methods_index

    document = Floki.parse_document!(html)

    summary_labels =
      document |> Floki.find("[data-ax-summary-list] dt") |> Enum.map(&Floki.text/1)

    refute "Owner" in summary_labels
    refute "Processor customer ID" in summary_labels
    refute "Locale / timezone" in summary_labels

    hero_facts =
      document
      |> Floki.find(".ax-summary-card .ax-summary-facts")
      |> Enum.map(&Floki.text/1)
      |> Enum.join(" ")

    assert hero_facts =~ "Preferred locale"
    assert hero_facts =~ "Timezone"

    payment_methods = Floki.find(document, ~s(details[data-ax-drill-section="payment-methods"]))
    refute Floki.attribute(List.first(payment_methods), "open") == ["open"]

    refute html =~ ~s(aria-haspopup="menu")
    refute html =~ "More"
    refute html =~ ~r/class="[^"]*ax-tab[^"]*"[^>]*>\s*<span>Payment methods<\/span>/
    refute html =~ ~r/class="[^"]*ax-tab[^"]*"[^>]*>\s*<span>Entitlements<\/span>/
    refute html =~ ~r/class="[^"]*ax-tab[^"]*"[^>]*>\s*<span>Events<\/span>/
    refute html =~ ~r/class="[^"]*ax-tab[^"]*"[^>]*>\s*<span>Metadata<\/span>/
    refute html =~ ~s(class="ax-kpi-grid")
  end

  test "D-07 ?tab=charges and ?tab=payments both resolve to visible Payments peer nav", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    for tab <- ["charges", "payments"] do
      assert {:ok, _view, html} = live(conn, "/billing/customers/#{customer.id}?tab=#{tab}")
      assert peer_nav_labels(html) == ["Subscriptions", "Invoices", "Payments"]
      assert html =~ ~r/class="[^"]*ax-tab[^"]*ax-tab-active[^"]*"[^>]*>\s*<span>Payments<\/span>/
      refute html =~ ~r/class="[^"]*ax-tab[^"]*"[^>]*>\s*<span>More<\/span>/
    end
  end

  test "customer activity shows accessible progress while its event loads", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, initial_html} = live(conn, "/billing/customers/#{customer.id}")
    assert initial_html =~ ~s(aria-busy="false")

    loading_html = render_click(view, "load_activity", %{})
    assert loading_html =~ ~s(aria-busy="true")
    assert loading_html =~ "Loading customer activity"

    loaded_html = render_async(view)
    assert loaded_html =~ ~s(aria-busy="false")
    assert loaded_html =~ "customer.updated"
  end

  test "customer payload shows accessible progress while it is prepared", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}")

    loading_html = render_click(view, "load_raw_json", %{})
    loading_doc = Floki.parse_document!(loading_html)
    assert Floki.find(loading_doc, ~s([data-ax-lazy-json][aria-busy="true"])) != []
    assert loading_html =~ "Loading customer payload"

    loaded_html = render_async(view)
    assert loaded_html =~ ~s(id="customer-raw-data")
  end

  test "customer payload ignores completion from a superseded evidence request" do
    customer_id = Ecto.UUID.generate()
    current_request_ref = make_ref()
    stale_request_ref = make_ref()

    socket = %Phoenix.LiveView.Socket{
      assigns: %{
        customer: %{id: customer_id},
        raw_json_loading_id: {customer_id, current_request_ref}
      }
    }

    assert {:noreply, ^socket} =
             CustomerLive.handle_async(
               :load_raw_json,
               {:ok, {customer_id, stale_request_ref, %{"email" => "old@example.test"}}},
               socket
             )
  end

  test "customer lazy-load failures leave disclosures open with an announced error" do
    customer_id = Ecto.UUID.generate()
    request_ref = make_ref()

    payload_socket =
      %Phoenix.LiveView.Socket{}
      |> Phoenix.Component.assign(:customer, %{id: customer_id})
      |> Phoenix.Component.assign(:raw_json_loading_id, {customer_id, request_ref})
      |> Phoenix.Component.assign(:raw_json_loading?, true)
      |> Phoenix.Component.assign(:raw_json_error?, false)

    assert {:noreply, payload_error_socket} =
             CustomerLive.handle_async(:load_raw_json, {:exit, :simulated}, payload_socket)

    assert payload_error_socket.assigns.raw_json_error?
    refute payload_error_socket.assigns.raw_json_loading?

    activity_socket =
      %Phoenix.LiveView.Socket{}
      |> Phoenix.Component.assign(:customer, %{id: customer_id})
      |> Phoenix.Component.assign(:timeline_events_loading_id, {customer_id, request_ref})
      |> Phoenix.Component.assign(:timeline_events_loading?, true)
      |> Phoenix.Component.assign(:timeline_events_error?, false)

    assert {:noreply, activity_error_socket} =
             CustomerLive.handle_async(:load_activity, {:exit, :simulated}, activity_socket)

    assert activity_error_socket.assigns.timeline_events_error?
    refute activity_error_socket.assigns.timeline_events_loading?

    source = File.read!("lib/accrue_admin/live/customer_live.ex")

    assert Regex.match?(
             ~r/open=\{@raw_json_loaded\?\s*\|\|\s*@raw_json_loading\?\s*\|\|\s*@raw_json_error\?\}/,
             source
           )

    assert Regex.match?(
             ~r/open=\{@timeline_events_loaded\?\s*\|\|\s*@timeline_events_loading\?\s*\|\|\s*@timeline_events_error\?\}/,
             source
           )

    assert source =~ "role=\"alert\">Customer payload could not be loaded"
    assert source =~ "role=\"alert\">Customer activity could not be loaded"
  end

  test "refreshing customer details invalidates the cached lazy payload", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}")

    render_click(view, "load_raw_json", %{})
    assert render_async(view) =~ ~s(id="customer-raw-data")

    refreshed_html = render_click(view, "sync_payment_methods", %{})

    refute refreshed_html =~ ~s(id="customer-raw-data")
    assert refreshed_html =~ "Open this section to load the escaped customer payload."
  end

  test "D-05 D-06 D-08 source keeps Customer peer nav to record-set loads only" do
    source = File.read!("lib/accrue_admin/live/customer_live.ex")

    refute source =~ "@more_tabs"
    refute source =~ ~r/More\s*</
    refute source =~ ~s(role="tab")
    refute source =~ ~r/events:\s*length\(Events\.timeline_for/
    refute source =~ ~r/metadata:\s*map_size/
  end

  test "related_items uses /payments href not /charges", %{conn: conn, customer: customer} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/customers/#{customer.id}")
    assert html =~ ~s(/payments)
    refute html =~ ~s(href="/billing/charges)
  end

  test "subscription link returns to the active customer tab under current owner scope", %{
    conn: conn,
    customer: customer
  } do
    subscription = TestRepo.one!(from(s in Subscription, where: s.customer_id == ^customer.id))

    conn =
      Phoenix.ConnTest.init_test_session(
        conn,
        admin_token: "admin",
        active_organization_id: "org_allowed",
        active_organization_slug: "allowed-org",
        active_organization_name: "Allowed Org",
        admin_organization_ids: ["org_allowed"]
      )

    allowed_customer =
      customer
      |> Customer.changeset(%{owner_type: "Organization", owner_id: "org_allowed"})
      |> TestRepo.update!()

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/customers/#{allowed_customer.id}?org=allowed-org&tab=subscriptions"
             )

    href =
      html
      |> Floki.parse_document!()
      |> Floki.find("a")
      |> Enum.find_value(fn node ->
        if Floki.attribute(node, "aria-label") == [
             "View subscription #{subscription.processor_id}"
           ],
           do: Floki.attribute(node, "href") |> List.first()
      end)

    params = href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    return_path = URI.decode_www_form(params["return_to"])
    return_query = return_path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert URI.parse(return_path).path == "/billing/customers/#{allowed_customer.id}"
    assert return_query["org"] == "allowed-org"
    assert return_query["tab"] == "subscriptions"
  end

  test "single peer links select the exact scoped record and return to the filtered customer list",
       %{
         conn: conn,
         customer: customer
       } do
    org_id = "org_allowed"

    customer =
      customer
      |> Customer.changeset(%{owner_type: "Organization", owner_id: org_id})
      |> TestRepo.update!()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        active_organization_name: "Allowed Org",
        admin_organization_ids: [org_id]
      )

    list_path =
      "/billing/customers?" <>
        URI.encode_query(%{
          "org" => "allowed-org",
          "q" => "Detail",
          "owner_type" => "Organization",
          "has_default_payment_method" => "true"
        })

    assert {:ok, _list_view, list_html} = live(conn, list_path)

    customer_href =
      list_html
      |> Floki.parse_document!()
      |> Floki.find("a.ax-link")
      |> Enum.find_value(fn node ->
        href = Floki.attribute(node, "href") |> List.first()
        if URI.parse(href || "").path == "/billing/customers/#{customer.id}", do: href
      end)

    assert customer_href
    customer_params = customer_href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    customer_list_return = URI.decode_www_form(customer_params["return_to"])

    list_return_params =
      customer_list_return |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert URI.parse(customer_list_return).path == "/billing/customers"
    assert list_return_params["org"] == "allowed-org"
    assert list_return_params["q"] == "Detail"
    assert list_return_params["owner_type"] == "Organization"
    assert list_return_params["has_default_payment_method"] == "true"

    subscription =
      TestRepo.one!(from(record in Subscription, where: record.customer_id == ^customer.id))

    invoice = TestRepo.one!(from(record in Invoice, where: record.customer_id == ^customer.id))
    charge = TestRepo.one!(from(record in Charge, where: record.customer_id == ^customer.id))

    for {tab, tab_label, target_path, record_label} <- [
          {"subscriptions", "Subscriptions", "/billing/subscriptions/#{subscription.id}",
           subscription.processor_id},
          {"invoices", "Invoices", "/billing/invoices/#{invoice.id}", invoice.number},
          {"payments", "Payments", "/billing/payments/#{charge.id}", charge.processor_id}
        ] do
      assert {:ok, _customer_view, customer_html} = live(conn, customer_href)

      tab_href =
        customer_html
        |> Floki.parse_document!()
        |> Floki.find("a.ax-tab")
        |> Enum.find_value(fn node ->
          if Floki.text(node) =~ tab_label, do: Floki.attribute(node, "href") |> List.first()
        end)

      assert tab_href
      tab_params = tab_href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
      assert tab_params["org"] == "allowed-org"
      assert tab_params["tab"] == tab
      assert URI.decode_www_form(tab_params["return_to"]) == customer_list_return

      assert {:ok, _tab_view, tab_html} = live(conn, tab_href)

      peer_href =
        tab_html
        |> Floki.parse_document!()
        |> Floki.find("a.ax-link")
        |> Enum.find_value(fn node ->
          href = Floki.attribute(node, "href") |> List.first()
          if URI.parse(href || "").path == target_path, do: href
        end)

      assert peer_href
      peer_params = peer_href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
      assert peer_params["org"] == "allowed-org"
      assert URI.decode_www_form(peer_params["return_to"]) == customer_list_return

      assert {:ok, detail_view, detail_html} = live(conn, peer_href)
      assert detail_html =~ record_label

      return_href =
        detail_view
        |> element(".ax-detail-back-link a")
        |> render()
        |> Floki.parse_document!()
        |> Floki.find("a")
        |> Floki.attribute("href")
        |> hd()

      assert return_href == customer_list_return
      assert {:ok, returned_list, _returned_list_html} = live(conn, return_href)
      assert has_element?(returned_list, "[name='q'][value='Detail']")
      assert has_element?(returned_list, "[data-row-id='#{customer.id}']")
    end
  end

  test "empty peer collections keep the scoped customer and selected tab", %{conn: conn} do
    %{customer: customer} =
      Factory.customer(%{owner_id: "org_allowed", owner_type: "Organization"})

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: "org_allowed",
        active_organization_slug: "allowed-org",
        active_organization_name: "Allowed Org",
        admin_organization_ids: ["org_allowed"]
      )

    for {tab, label, resource, opts} <- [
          {"subscriptions", "Subscriptions", :subscriptions, [surface: :customer_detail]},
          {"invoices", "Invoices", :invoices, [surface: :customer_detail]},
          {"payments", "Payments", :payments, []}
        ] do
      assert {:ok, view, html} =
               live(conn, "/billing/customers/#{customer.id}?org=allowed-org&tab=#{tab}")

      assert html =~ customer.id
      assert html =~ "Viewing scope"
      assert has_element?(view, "[aria-label='Customer peer record sets'] .ax-tab-active", label)
      assert html =~ Copy.resource_state_copy(resource, :first_run_empty, opts).body
      refute has_element?(view, "[aria-label='Customer peer record sets'] .ax-list-row")
    end
  end

  test "equal-label peer rows retain exact IDs and incumbent timestamp then ID order", %{
    conn: conn,
    customer: customer
  } do
    org_id = "org_allowed"

    customer =
      customer
      |> Customer.changeset(%{owner_type: "Organization", owner_id: org_id})
      |> TestRepo.update!()

    inserted_at = ~U[2025-01-01 00:00:00.000000Z]
    duplicate_records = insert_duplicate_peer_records(customer, inserted_at)

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "allowed-org",
        active_organization_name: "Allowed Org",
        admin_organization_ids: [org_id]
      )

    for {tab, visible_label, expected_ids} <- [
          {"subscriptions", "sub_duplicate_label", duplicate_records.subscriptions},
          {"invoices", "in_duplicate_label", duplicate_records.invoices},
          {"payments", "ch_duplicate_label", duplicate_records.charges}
        ] do
      assert {:ok, _view, html} =
               live(conn, "/billing/customers/#{customer.id}?org=allowed-org&tab=#{tab}")

      customer_tab_href =
        html
        |> Floki.parse_document!()
        |> Floki.find("a.ax-tab-active")
        |> Floki.attribute("href")
        |> hd()

      duplicate_hrefs =
        html
        |> Floki.parse_document!()
        |> Floki.find(".ax-list-row")
        |> Enum.filter(fn row -> Floki.text(row) =~ visible_label end)
        |> Floki.find("a.ax-link")
        |> Enum.map(&(Floki.attribute(&1, "href") |> hd()))

      assert length(duplicate_hrefs) == 2
      assert Enum.map(duplicate_hrefs, &(URI.parse(&1).path |> Path.basename())) == expected_ids

      for href <- duplicate_hrefs do
        params = href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
        return_to = URI.decode_www_form(params["return_to"])
        return_uri = URI.parse(return_to)
        tab_uri = URI.parse(customer_tab_href)

        assert params["org"] == "allowed-org"
        assert return_uri.path == tab_uri.path
        return_params = URI.decode_query(return_uri.query)
        tab_params = URI.decode_query(tab_uri.query)
        assert return_params == Map.delete(tab_params, "return_to")
        refute Map.has_key?(return_params, "return_to")
      end
    end
  end

  test "direct customer links have scoped customer-list fallback and hostile origins are ignored",
       %{
         conn: conn,
         customer: customer
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    foreign_id = Ecto.UUID.generate()

    for suffix <- [
          "",
          "?return_to=https%3A%2F%2Fevil.example%2Fbilling%2Fcustomers",
          "?return_to=#{URI.encode_www_form("/billing/customers/#{foreign_id}?tab=payments")}"
        ] do
      assert {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}" <> suffix)

      href =
        view
        |> element(".ax-breadcrumbs a", "Customers")
        |> render()
        |> Floki.parse_document!()
        |> Floki.find("a")
        |> Floki.attribute("href")
        |> hd()

      assert URI.parse(href).path == "/billing/customers"
      refute href =~ "evil.example"
      refute href =~ foreign_id
      refute has_element?(view, ".ax-detail-back-link")
    end
  end

  test "customer return labels identify a matching peer tab and reject another customer's tab", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    foreign_id = Ecto.UUID.generate()

    for {origin, expected_label, expected_path, expected_tab} <- [
          {"/billing/customers/#{customer.id}?tab=payments", "Back to customer payments",
           "/billing/customers/#{customer.id}", "payments"},
          {"/billing/customers/#{foreign_id}?tab=payments", "Customers", "/billing/customers",
           nil},
          {"/billing/customers?q=Detail%20Customer&owner_type=User&has_default_payment_method=true&provider=stripe&sort=unsafe",
           "Customers", "/billing/customers", nil}
        ] do
      assert {:ok, view, _html} =
               live(
                 conn,
                 "/billing/customers/#{customer.id}?return_to=#{URI.encode_www_form(origin)}"
               )

      link_selector = if expected_label == "Customers", do: ".ax-breadcrumbs a", else: "a"

      href =
        view
        |> element(link_selector, expected_label)
        |> render()
        |> Floki.parse_document!()
        |> Floki.find("a")
        |> Floki.attribute("href")
        |> hd()

      assert URI.parse(href).path == expected_path
      query = if URI.parse(href).query, do: URI.decode_query(URI.parse(href).query), else: %{}
      assert query["tab"] == expected_tab
      assert query["sort"] == nil
      if origin =~ "provider=stripe", do: assert(query["provider"] == "stripe")

      if expected_path == "/billing/customers/#{customer.id}" do
        assert {:ok, returned_view, returned_html} = live(conn, href)

        assert has_element?(
                 returned_view,
                 "[aria-label='Customer peer record sets'] .ax-tab-active",
                 "Payments"
               )

        assert returned_html =~ "ch_detail"
      end
    end
  end

  test "D-08 D-09 customer payment-method actions do not render visible initial forms", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, html} = live(conn, "/billing/customers/#{customer.id}")

    refute has_element?(view, "[data-role='set-default-payment-method']")
    refute has_element?(view, "[data-role='prepare-delete-payment-method']")
    refute has_element?(view, "[data-role='confirm-delete-payment-method']")
    refute has_element?(view, "[data-role='payment-method-delete-confirmation']")
    refute has_element?(view, "[data-ax-action-drawer-form]")

    refute html =~
             ~r/<form\b[^>]*(set_default_payment_method|delete_payment_method|payment-method)/
  end

  test "D-09 opens payment-method action drawer only after operator intent", %{
    conn: conn,
    customer: customer,
    deletable_payment_method: deletable_payment_method
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}")

    refute has_element?(view, "[data-role='payment-method-action-drawer-test-mirror']")

    html =
      render_click(view, "open_payment_method_action", %{
        "action_type" => "delete",
        "payment_method_id" => deletable_payment_method.id
      })

    assert html =~ Copy.customer_payment_methods_delete_action()
    assert has_element?(view, "[data-role='payment-method-action-drawer-test-mirror']")
    assert has_element?(view, "[data-role='confirm-payment-method-action']")
  end

  test "set-default and delete reviews identify the selected method and customer effect", %{
    conn: conn,
    customer: customer,
    deletable_payment_method: deletable_payment_method
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}")

    for {action_type, expected_effect} <- [
          {"set_default", "future billing"},
          {"delete", "removes the selected payment method from the customer"}
        ] do
      html =
        render_click(view, "open_payment_method_action", %{
          "action_type" => action_type,
          "payment_method_id" => deletable_payment_method.id
        })

      assert html =~ deletable_payment_method.card_last4
      assert html =~ deletable_payment_method.id
      assert html =~ deletable_payment_method.processor_id
      assert html =~ customer.name
      assert html =~ customer.id
      assert html =~ "Current default"
      assert html =~ "Current use"
      assert html =~ expected_effect
      assert html =~ "Back to customer"
      assert has_element?(view, "[data-role='confirm-payment-method-action']")

      html = render_click(view, "cancel_payment_method_action")
      refute html =~ ~s(data-role="payment-method-action-drawer-test-mirror")
    end

    refreshed_customer = TestRepo.get!(Customer, customer.id)
    assert refreshed_customer.default_payment_method_id == customer.default_payment_method_id
    assert TestRepo.get!(PaymentMethod, deletable_payment_method.id)
  end

  test "payment-method confirmation rejects customer default changes made after review", %{
    conn: conn,
    customer: customer,
    deletable_payment_method: payment_method
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}")

    render_click(view, "open_payment_method_action", %{
      "action_type" => "set_default",
      "payment_method_id" => payment_method.id
    })

    customer
    |> Customer.changeset(%{default_payment_method_id: payment_method.id})
    |> TestRepo.update!()

    render_click(view, "confirm_payment_method_action", %{})
    html = render(view)

    assert html =~ Copy.customer_payment_methods_already_default_warning()
    assert TestRepo.get!(Customer, customer.id).default_payment_method_id == payment_method.id
  end

  test "payment-method confirms use authoritative provider counts and timeout never auto-retries",
       %{
         conn: conn,
         customer: customer,
         deletable_payment_method: payment_method
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}")

    render_click(view, "open_payment_method_action", %{
      "action_type" => "delete",
      "payment_method_id" => payment_method.id
    })

    assert Accrue.Processor.Fake.call_count(:detach_payment_method) == 0
    Accrue.Processor.Fake.scripted_response(:detach_payment_method, {:error, :timeout})
    render_click(view, "confirm_payment_method_action", %{})
    html = render(view)
    assert Accrue.Processor.Fake.call_count(:detach_payment_method) == 1
    assert html =~ "Outcome not confirmed"

    render_click(view, "confirm_payment_method_action", %{})
    assert Accrue.Processor.Fake.call_count(:detach_payment_method) == 1

    {:ok, reconnected_view, _html} = live(conn, "/billing/customers/#{customer.id}")
    refute has_element?(reconnected_view, "[data-role='confirm-payment-method-action']")
    assert Accrue.Processor.Fake.call_count(:detach_payment_method) == 1

    render_click(reconnected_view, "open_payment_method_action", %{
      "action_type" => "set_default",
      "payment_method_id" => payment_method.id
    })

    assert Accrue.Processor.Fake.call_count(:set_default_payment_method) == 0
    render_click(reconnected_view, "confirm_payment_method_action", %{})
    assert Accrue.Processor.Fake.call_count(:set_default_payment_method) == 1
  end

  test "ambiguous provider API errors keep payment-method outcomes unconfirmed without retry", %{
    conn: conn,
    customer: customer,
    deletable_payment_method: payment_method
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}")

    render_click(view, "open_payment_method_action", %{
      "action_type" => "delete",
      "payment_method_id" => payment_method.id
    })

    Fake.scripted_response(
      :detach_payment_method,
      {:error,
       %Accrue.APIError{
         code: "api_error",
         http_status: 500,
         message: "Provider internal failure"
       }}
    )

    render_click(view, "confirm_payment_method_action", %{})
    html = render(view)
    text = html |> Floki.parse_document!() |> Floki.text()
    assert Fake.call_count(:detach_payment_method) == 1
    assert text =~ "Outcome not confirmed"
    assert text =~ "Reload this customer's payment methods"
    assert text =~ "will not retry automatically"
    refute text =~ "Provider internal failure"
    refute has_element?(view, "[data-role='confirm-payment-method-action']")

    render_click(view, "confirm_payment_method_action", %{})
    assert Fake.call_count(:detach_payment_method) == 1

    {:ok, reconnected_view, _html} = live(conn, "/billing/customers/#{customer.id}")
    refute has_element?(reconnected_view, "[data-role='confirm-payment-method-action']")
    assert Fake.call_count(:detach_payment_method) == 1
  end

  test "D-09 blocks deleting payment methods tied to active subscriptions for any processor", %{
    conn: conn,
    customer: customer,
    blocked_payment_method: blocked_payment_method
  } do
    subscription =
      TestRepo.one!(
        from(subscription in Subscription,
          where:
            subscription.customer_id == ^customer.id and
              fragment(
                "?->>'payment_method_token' = ?",
                subscription.data,
                ^blocked_payment_method.processor_id
              )
        )
      )

    subscription
    |> Subscription.changeset(%{processor: "fake"})
    |> TestRepo.update!()

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}")

    html =
      render_click(view, "open_payment_method_action", %{
        "action_type" => "delete",
        "payment_method_id" => blocked_payment_method.id
      })

    assert html =~ Copy.customer_payment_methods_delete_blocked_in_use()
    refute has_element?(view, "[data-role='payment-method-action-drawer-test-mirror']")
    refute has_element?(view, "[data-role='confirm-payment-method-action']")
  end

  test "D-11 rejects stale payment-method action ids before mutation", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/customers/#{customer.id}")

    html =
      render_click(view, "open_payment_method_action", %{
        "action_type" => "delete",
        "payment_method_id" => Ecto.UUID.generate()
      })

    assert html =~ "Payment method not found."
    refute has_element?(view, "[data-role='payment-method-action-drawer-test-mirror']")
  end

  # --- end Phase 198 Customer-360 contract tests ---

  test "renders customer detail summary copy and peer collection rows", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/customers/#{customer.id}")
    # UX-02: single ax-page shell on customer detail
    assert Regex.scan(~r/class="ax-page(?: |")/, html) |> length() == 1
    assert html =~ "Detail Customer"
    assert html =~ "Tax and ownership"
    assert html =~ "Subscriptions"
    document = Floki.parse_document!(html)

    assert Enum.any?(
             Floki.find(
               document,
               ~s(details[data-ax-drill-section="customer-record-details"] > dl > div)
             ),
             fn fact ->
               text = Floki.text(fact)
               String.contains?(text, "Preferred locale") and String.contains?(text, "en")
             end
           )

    assert html =~ "Tax risk"
    assert html =~ "Tax risk detected"
    assert html =~ "1 subscription needs attention"
    assert html =~ "1 invoice needs attention"
    assert html =~ "Billed owner"
    assert html =~ "#{customer.owner_type} #{customer.owner_id}"
    assert html =~ "Human identity unavailable"
  end

  test "customer billing answer leads before peer records and secondary detail sections", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/customers/#{customer.id}")

    {identity, _} = :binary.match(html, ~s(class="ax-summary-title"))
    {scope, _} = :binary.match(html, "Viewing scope")
    {billed_owner, _} = :binary.match(html, "Billed owner")
    {billing_answer, _} = :binary.match(html, "Default payment method")
    {tabs, _} = :binary.match(html, "Customer peer record sets")
    {secondary, _} = :binary.match(html, "Payment methods")
    assert identity < scope
    assert scope < billed_owner
    assert billed_owner < billing_answer
    assert billing_answer < tabs
    assert tabs < secondary
    assert html =~ "Subscriptions"
    assert html =~ "Invoices"
    assert html =~ "Payments"
  end

  test "customer loader denies rows outside the active organization" do
    allowed_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_allowed"})
    denied_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_denied"})
    allowed_customer_id = allowed_customer.id

    owner_scope = organization_owner_scope("org_allowed")

    assert {:ok, %{id: ^allowed_customer_id}} = Customers.detail(allowed_customer.id, owner_scope)
    assert :not_found = Customers.detail(denied_customer.id, owner_scope)
  end

  test "out-of-scope customer route redirects with denial flash before rendering detail", %{
    conn: conn
  } do
    allowed_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_allowed"})
    denied_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_denied"})

    conn =
      conn
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: "org_allowed",
        active_organization_slug: "allowed-org",
        active_organization_name: "Allowed Org",
        admin_organization_ids: ["org_allowed"]
      )

    assert {:ok, _view, allowed_html} =
             live(conn, "/billing/customers/#{allowed_customer.id}?org=allowed-org")

    assert allowed_html =~ "Active organization"
    assert allowed_html =~ "Allowed Org"
    assert allowed_html =~ allowed_customer.id

    assert {:error, {:redirect, %{to: "/billing/customers?org=allowed-org", flash: flash_token}}} =
             redirect =
             live(conn, "/billing/customers/#{denied_customer.id}?org=allowed-org")

    assert %{"error" => denied} =
             Phoenix.LiveView.Utils.verify_flash(AccrueAdmin.TestEndpoint, flash_token)

    assert denied == Copy.Locked.owner_access_denied()

    assert redirect
  end

  test "invoices tab links invoice identifiers to scoped invoice detail", %{
    conn: conn,
    customer: customer
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    invoice =
      TestRepo.one!(
        from(i in Invoice,
          where: i.customer_id == ^customer.id,
          order_by: [desc: i.id],
          limit: 1,
          select: i
        )
      )

    assert {:ok, _view, html} = live(conn, "/billing/customers/#{customer.id}?tab=invoices")

    invoice_href =
      html
      |> Floki.parse_document!()
      |> Floki.find("a")
      |> Enum.find_value(fn node ->
        href = Floki.attribute(node, "href") |> List.first()
        if URI.parse(href || "").path == "/billing/invoices/#{invoice.id}", do: href
      end)

    assert invoice_href
    invoice_params = invoice_href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert URI.parse(URI.decode_www_form(invoice_params["return_to"])).path ==
             "/billing/customers/#{customer.id}"

    assert html =~ "INV-001"
  end

  test "shows Copy-backed empty invoices line when customer has no invoices", %{conn: conn} do
    %{customer: bare_customer} = Factory.customer(%{email: "bare-invoices@example.com"})
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(conn, "/billing/customers/#{bare_customer.id}?tab=invoices")

    assert html =~ "No invoices for this customer yet."
    assert html =~ Copy.customer_detail_no_invoices()
  end

  defp insert_duplicate_peer_records(customer, inserted_at) do
    subscription_ids = [
      "00000000-0000-0000-0000-0000000000a2",
      "00000000-0000-0000-0000-0000000000a1"
    ]

    invoice_ids = [
      "00000000-0000-0000-0000-0000000000b2",
      "00000000-0000-0000-0000-0000000000b1"
    ]

    charge_ids = [
      "00000000-0000-0000-0000-0000000000c2",
      "00000000-0000-0000-0000-0000000000c1"
    ]

    for id <- Enum.reverse(subscription_ids) do
      TestRepo.insert!(
        Subscription.changeset(
          %Subscription{id: id, inserted_at: inserted_at, updated_at: inserted_at},
          %{
            customer_id: customer.id,
            processor: if(String.ends_with?(id, "a1"), do: "fake", else: "stripe"),
            processor_id: "sub_duplicate_label",
            status: :active
          }
        )
      )
    end

    for id <- Enum.reverse(invoice_ids) do
      TestRepo.insert!(
        Invoice.changeset(
          %Invoice{id: id, inserted_at: inserted_at, updated_at: inserted_at},
          %{
            customer_id: customer.id,
            processor: if(String.ends_with?(id, "b1"), do: "fake", else: "stripe"),
            processor_id: "in_duplicate_label",
            status: :open,
            currency: "usd",
            number: nil,
            amount_remaining_minor: 10
          }
        )
      )
    end

    for id <- Enum.reverse(charge_ids) do
      TestRepo.insert!(
        Charge.changeset(
          %Charge{id: id, inserted_at: inserted_at, updated_at: inserted_at},
          %{
            customer_id: customer.id,
            processor: if(String.ends_with?(id, "c1"), do: "fake", else: "stripe"),
            processor_id: "ch_duplicate_label",
            amount_cents: 10,
            currency: "usd",
            status: "succeeded"
          }
        )
      )
    end

    %{subscriptions: subscription_ids, invoices: invoice_ids, charges: charge_ids}
  end

  defp insert_customer(attrs) do
    defaults = %{
      owner_type: "User",
      owner_id: Ecto.UUID.generate(),
      processor: "stripe",
      processor_id: "cus_" <> Integer.to_string(System.unique_integer([:positive])),
      metadata: %{},
      data: %{},
      preferred_locale: "en"
    }

    %Customer{}
    |> Customer.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp scripted_pm(id, last4) do
    %{
      id: id,
      object: "payment_method",
      type: "card",
      card: %{
        fingerprint: "fp_" <> last4,
        brand: "discover",
        last4: last4,
        exp_month: 8,
        exp_year: 2036
      },
      customer: nil
    }
  end

  defp organization_owner_scope(organization_id) do
    %OwnerScope{
      mode: :organization,
      current_admin: %{id: "admin_1", role: :admin},
      organization_id: organization_id,
      organization_slug: "allowed-org",
      organization_display_name: "Allowed Org",
      platform_admin?: false,
      admin_org_ids: [organization_id],
      active_organization_id: organization_id,
      active_organization_slug: "allowed-org"
    }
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

  defp peer_nav_labels(html) do
    ~r/<a[^>]*class="[^"]*ax-tab[^"]*"[^>]*>.*?<span>([^<]+)<\/span>/s
    |> Regex.scan(html)
    |> Enum.map(fn [_match, label] -> String.trim(label) end)
  end
end
