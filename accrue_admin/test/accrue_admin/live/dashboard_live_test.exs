defmodule AccrueAdmin.DashboardLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.APIError
  alias Accrue.Billing.{Invoice, MeterEvent}
  alias Accrue.Events
  alias Accrue.Events.Event, as: LedgerEvent
  alias Accrue.Test.Factory
  alias Accrue.Webhook.WebhookEvent
  alias AccrueAdmin.Copy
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

    %{customer: customer} = Factory.customer(%{email: "dashboard@example.com"})
    %{subscription: subscription} = Factory.active_subscription(%{owner_id: "dashboard-owner"})

    TestRepo.insert!(
      Invoice.changeset(%Invoice{}, %{
        customer_id: customer.id,
        subscription_id: subscription.id,
        processor: "fake",
        processor_id: "in_dashboard",
        status: :open,
        currency: "usd",
        amount_remaining_minor: 4_250
      })
    )

    TestRepo.insert!(
      WebhookEvent.ingest_changeset(%{
        processor: "stripe",
        processor_event_id: "evt_dashboard_dead",
        type: "invoice.payment_failed",
        data: %{"id" => "evt_dashboard_dead"},
        received_at: ~U[2026-04-15 18:00:00Z]
      })
      |> Ecto.Changeset.put_change(:status, :dead)
    )

    {:ok, event} =
      Events.record(%{
        type: "customer.updated",
        subject_type: "Customer",
        subject_id: customer.id,
        actor_type: "admin",
        actor_id: "admin_1"
      })

    me =
      %{
        customer_id: customer.id,
        stripe_customer_id: customer.processor_id,
        event_name: "api_requests",
        value: 1,
        identifier: "dashboard_live_test_meter_#{Ecto.UUID.generate()}",
        occurred_at: DateTime.utc_now() |> DateTime.truncate(:microsecond)
      }
      |> MeterEvent.pending_changeset()
      |> TestRepo.insert!()

    me
    |> MeterEvent.failed_changeset(%APIError{message: "x", code: "test", http_status: 400})
    |> TestRepo.update!()

    {:ok, %{event: event}}
  end

  test "renders factual recent activity without unsupported health or aggregate claims", %{
    conn: conn,
    event: event
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing")

    # Home presents observable activity and scope-matched destinations only.
    assert html =~ "ax-display"
    assert html =~ "Recent activity"

    assert html
           |> Floki.parse_document!()
           |> Floki.find(".ax-breadcrumbs-group")
           |> Floki.text()
           |> String.trim() == "Billing"

    assert html =~ "data-event-family=\"customer\""
    refute html =~ "Recorded automatically"
    assert html =~ "ax-id-badge-plain"
    assert html =~ "Customer updated"
    refute html =~ "data-ax-command-palette-trigger"
    refute html =~ Copy.home_customer_search_cta()
    refute html =~ "Audit event"
    assert html =~ "Copy Customer ID"

    assert html
           |> Floki.parse_document!()
           |> Floki.find(".ax-timeline-fact-label")
           |> Floki.text() =~ "Customer ID"

    assert html =~ "data-clipboard-text"
    refute html =~ ">Open event<"
    assert html =~ "ax-timeline-title-link"
    assert html =~ "View full history in Audit Events"

    refute html =~ "data-ax-health-verdict"
    refute html =~ "Healthy"
    refute html =~ "above $0.00 target"
    refute html =~ "Failed webhooks"
    refute html =~ "At-risk subscriptions"
    assert html =~ ~s(href="/billing/customers")
    assert html =~ ~s(href="/billing/events")
    assert html =~ ~s(href="/billing/events/#{event.id}?return=%2Fbilling")
  end

  test "dashboard event links carry a validated return to the mounted dashboard", %{
    conn: conn,
    event: event
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing")

    event_href =
      html
      |> Floki.parse_document!()
      |> Floki.find(".ax-timeline-title-link")
      |> List.first()
      |> Floki.attribute("href")
      |> List.first()

    event_uri = URI.parse(event_href)
    assert event_uri.path == "/billing/events/#{event.id}"
    assert URI.decode_query(event_uri.query)["return"] == "/billing"

    assert {:ok, _event_view, detail_html} = live(conn, event_href)

    return_href =
      detail_html
      |> Floki.parse_document!()
      |> Floki.find("nav[aria-label='Breadcrumb'] a")
      |> List.first()
      |> Floki.attribute("href")
      |> List.first()

    assert return_href == "/billing"
    assert detail_html =~ "Back to Recent activity"
  end

  test "organization Home shows its event and same-scope destinations only", %{conn: conn} do
    org_id = Ecto.UUID.generate()
    allowed = customer_for_org(org_id)
    foreign = customer_for_org(Ecto.UUID.generate())

    {:ok, allowed_event} =
      Events.record(%{
        type: "home.allowed_scope_event",
        subject_type: "Customer",
        subject_id: allowed.id,
        actor_type: "admin",
        actor_id: "admin_1"
      })

    {:ok, _} =
      Events.record(%{
        type: "home.foreign_scope_event",
        subject_type: "Customer",
        subject_id: foreign.id,
        actor_type: "admin",
        actor_id: "admin_1"
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "home-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} = live(conn, "/billing?org=home-org")
    assert html =~ "Billing event"
    refute html =~ "home.foreign_scope_event"

    event_href =
      html
      |> Floki.parse_document!()
      |> Floki.find(".ax-timeline-title-link")
      |> List.first()
      |> Floki.attribute("href")
      |> List.first()

    event_uri = URI.parse(event_href)
    event_query = URI.decode_query(event_uri.query)
    assert event_uri.path == "/billing/events/#{allowed_event.id}"
    assert event_query["org"] == "home-org"
    assert event_query["return"] == "/billing?org=home-org"
    assert html =~ ~s(href="/billing/customers?org=home-org")
    assert html =~ ~s(href="/billing/events?org=home-org")

    assert html =~
             ~r/href="\/billing\?org=home-org"[^>]*class="ax-sidebar-link ax-sidebar-link-active"/
  end

  test "dashboard shows exactly the six newest authorized event rows in recorded-time order", %{
    conn: conn
  } do
    org_id = Ecto.UUID.generate()
    allowed = customer_for_org(org_id)
    foreign = customer_for_org(Ecto.UUID.generate())
    base_time = DateTime.utc_now() |> DateTime.truncate(:microsecond)

    allowed_events =
      Enum.map(1..8, fn index ->
        insert_dashboard_event!(%{
          type: "home.six_row_projection_#{index}",
          subject_id: allowed.id,
          inserted_at: DateTime.add(base_time, index, :second)
        })
      end)

    foreign_event =
      insert_dashboard_event!(%{
        type: "home.six_row_projection_foreign",
        subject_id: foreign.id,
        inserted_at: DateTime.add(base_time, 100, :second)
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "home-six-rows",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} = live(conn, "/billing?org=home-six-rows")

    hrefs =
      html
      |> Floki.parse_document!()
      |> Floki.find(".ax-timeline-title-link")
      |> Enum.map(&(Floki.attribute(&1, "href") |> hd()))

    assert length(hrefs) == 6

    shown_ids =
      Enum.map(hrefs, fn href ->
        href
        |> URI.parse()
        |> Map.fetch!(:path)
        |> String.split("/")
        |> List.last()
        |> String.to_integer()
      end)

    expected_ids = allowed_events |> Enum.drop(2) |> Enum.reverse() |> Enum.map(& &1.id)

    assert shown_ids == expected_ids
    refute foreign_event.id in shown_ids
  end

  test "organization Home renders ordered Customer billing links with preserved scope", %{
    conn: conn
  } do
    org_id = Ecto.UUID.generate()

    %{customer: invoice_customer, subscription: subscription} =
      Factory.active_subscription(%{owner_type: "Organization", owner_id: org_id})

    invoice =
      TestRepo.insert!(
        Invoice.changeset(%Invoice{}, %{
          customer_id: invoice_customer.id,
          subscription_id: subscription.id,
          processor: "fake",
          processor_id: "in_home_org_badge",
          number: "INV-2026-1048",
          status: :open,
          currency: "usd",
          amount_remaining_minor: 4_250
        })
      )

    {:ok, _event} =
      Events.record(%{
        type: "invoice.finalized",
        subject_type: "Invoice",
        subject_id: invoice.id,
        actor_type: "system"
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "home-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} = live(conn, "/billing?org=home-org")
    document = Floki.parse_document!(html)
    sidebar = Floki.find(document, "aside[aria-label='Admin navigation']")
    [billing_group | _] = Floki.find(sidebar, ".ax-sidebar-nav-group")

    labels =
      billing_group
      |> Floki.find("a .ax-sidebar-link-label")
      |> Enum.map(&Floki.text/1)

    assert labels == [
             "Customers",
             "Subscriptions",
             "Invoices",
             "Payments",
             "Recent activity"
           ]

    hrefs =
      billing_group
      |> Floki.find("a")
      |> Enum.map(fn link -> link |> Floki.attribute("href") |> hd() end)

    assert hrefs == [
             "/billing/customers?org=home-org",
             "/billing/subscriptions?org=home-org",
             "/billing/invoices?org=home-org",
             "/billing/payments?org=home-org",
             "/billing?org=home-org"
           ]

    group_label_text =
      billing_group
      |> Floki.find(".ax-sidebar-group-label")
      |> Floki.text()
      |> String.trim()

    assert String.starts_with?(group_label_text, "Customer billing")

    assert Floki.find(billing_group, ".ax-badge") == []
    refute html =~ ~s(aria-label="1 open invoices")

    assert Floki.find(
             billing_group,
             "a[href='/billing?org=home-org'].ax-sidebar-link-active"
           ) != []

    assert length(Floki.find(sidebar, ".ax-sidebar-nav-group")) == 6
    assert html =~ "Recent activity"
    assert html =~ "Recent billing activity"

    assert document |> Floki.find(".ax-activity-subject") |> Floki.text() |> String.trim() ==
             invoice.number

    assert Floki.attribute(
             document,
             ".ax-activity-record-details:not([open]) button[data-clipboard-label='invoice ID']",
             "data-clipboard-text"
           ) == [invoice.id]
  end

  test "organization Home hides the Customer billing badge when its invoice count is zero", %{
    conn: conn
  } do
    org_id = Ecto.UUID.generate()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "zero-invoice-home-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} = live(conn, "/billing?org=zero-invoice-home-org")
    document = Floki.parse_document!(html)
    [billing_group] = Floki.find(document, "#sidebar-group-section-customer-billing")

    assert Floki.find(billing_group, ".ax-badge") == []
    assert html =~ "Recent activity"
    assert html =~ "No recent billing activity in this scope."
    assert html =~ ~s(href="/billing?org=zero-invoice-home-org")

    assert Floki.find(
             billing_group,
             "a[href='/billing?org=zero-invoice-home-org'].ax-sidebar-link-active"
           ) != []
  end

  test "organization-scoped Home excludes foreign webhook attention counts", %{conn: conn} do
    org_id = Ecto.UUID.generate()
    foreign_org_id = Ecto.UUID.generate()
    own_customer = customer_for_org(org_id)
    foreign_customer = customer_for_org(foreign_org_id)

    for {customer, event_id} <- [
          {own_customer, "evt_org_badge_own"},
          {foreign_customer, "evt_org_badge_foreign"}
        ] do
      WebhookEvent.ingest_changeset(%{
        processor: "stripe",
        processor_event_id: event_id,
        type: "invoice.payment_failed",
        data: %{"object" => %{"customer" => customer.processor_id}},
        received_at: ~U[2026-04-15 18:00:00Z]
      })
      |> Ecto.Changeset.put_change(:status, :dead)
      |> TestRepo.insert!()
    end

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "badge-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} = live(conn, "/billing?org=badge-org")
    document = Floki.parse_document!(html)
    [developer_group] = Floki.find(document, "#sidebar-group-section-developer")
    [webhook_badge] = Floki.find(developer_group, ".ax-badge")

    assert Floki.attribute(webhook_badge, "aria-label") == ["1 webhooks need attention"]
    assert webhook_badge |> Floki.text() |> String.trim() == "1"
  end

  test "organization Home keeps the activity empty state distinct from scoped destinations", %{
    conn: conn
  } do
    org_id = Ecto.UUID.generate()

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "empty-home-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} = live(conn, "/billing?org=empty-home-org")

    assert html =~ "No recent billing activity in this scope."
    assert html =~ ~s(href="/billing/events?org=empty-home-org")
    refute html =~ "Open event"
    refute html =~ "Customer updated"
  end

  test "selected Admin profile reaches the mounted scoped Recent Activity root" do
    previous_admin_branding = Application.get_env(:accrue, :admin_branding)

    on_exit(fn ->
      if is_nil(previous_admin_branding) do
        Application.delete_env(:accrue, :admin_branding)
      else
        Application.put_env(:accrue, :admin_branding, previous_admin_branding)
      end
    end)

    org_id = Ecto.UUID.generate()
    customer = customer_for_org(org_id)

    {:ok, event} =
      Events.record(%{
        type: "customer.updated",
        subject_type: "Customer",
        subject_id: customer.id,
        actor_type: "admin",
        actor_id: "admin_1"
      })

    session = [
      admin_token: "admin",
      active_organization_id: org_id,
      active_organization_slug: "profile-home-org",
      admin_organization_ids: [org_id]
    ]

    for {branding, expected_name, expected_accent} <- [
          {[profile: :accrue], "Accrue Admin", nil},
          {[profile: :accrue, app_name: "Operator Desk", accent_color: "#274D3A"],
           "Operator Desk", "#274D3A"}
        ] do
      Application.put_env(:accrue, :admin_branding, branding)

      response =
        build_conn()
        |> Phoenix.ConnTest.init_test_session(session)
        |> Plug.Conn.put_req_header("cookie", "accrue_theme=dark")
        |> get("/billing?org=profile-home-org")

      html = html_response(response, 200)

      assert html =~ ~s(data-admin-profile="accrue")
      assert html =~ ~s(data-theme="dark")
      assert html =~ expected_name

      if expected_accent do
        assert html =~ "--ax-accent: #{expected_accent};"
      else
        refute html =~ "--ax-accent:"
      end

      assert html =~ "Recent activity"

      live_conn =
        build_conn()
        |> Phoenix.ConnTest.init_test_session(session)
        |> Plug.Conn.put_req_header("cookie", "accrue_theme=dark")

      assert {:ok, _view, live_html} = live(live_conn, "/billing?org=profile-home-org")

      href =
        live_html
        |> Floki.parse_document!()
        |> Floki.find(".ax-timeline-title-link")
        |> List.first()
        |> Floki.attribute("href")
        |> List.first()

      query = href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
      assert query["org"] == "profile-home-org"
      assert query["return"] == "/billing?org=profile-home-org"
    end
  end

  test "organization Home keeps multiple activity rows attached to their scoped event records", %{
    conn: conn
  } do
    org_id = Ecto.UUID.generate()
    first_customer = customer_for_org(org_id)

    {:ok, first_event} =
      Events.record(%{
        type: "customer.updated",
        subject_type: "Customer",
        subject_id: first_customer.id,
        actor_type: "admin",
        actor_id: "admin_1"
      })

    {:ok, second_event} =
      Events.record(%{
        type: "customer.local_updated",
        subject_type: "Customer",
        subject_id: first_customer.id,
        actor_type: "admin",
        actor_id: "admin_1"
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: org_id,
        active_organization_slug: "many-home-org",
        admin_organization_ids: [org_id]
      )

    assert {:ok, _view, html} = live(conn, "/billing?org=many-home-org")

    rows = html |> Floki.parse_fragment!() |> Floki.find(".ax-timeline-item")
    assert length(rows) == 2

    assert Enum.any?(rows, fn row ->
             text = Floki.text(row)
             href = row |> Floki.find("a.ax-timeline-title-link") |> Floki.attribute("href")

             parsed = href |> hd() |> URI.parse()
             query = URI.decode_query(parsed.query)

             text =~ "Customer updated" and text =~ first_customer.id and
               parsed.path == "/billing/events/#{first_event.id}" and
               query["org"] == "many-home-org" and
               query["return"] == "/billing?org=many-home-org"
           end)

    assert Enum.any?(rows, fn row ->
             text = Floki.text(row)
             href = row |> Floki.find("a.ax-timeline-title-link") |> Floki.attribute("href")

             parsed = href |> hd() |> URI.parse()
             query = URI.decode_query(parsed.query)

             text =~ "Customer record updated locally" and text =~ first_customer.id and
               parsed.path == "/billing/events/#{second_event.id}" and
               query["org"] == "many-home-org" and
               query["return"] == "/billing?org=many-home-org"
           end)
  end

  test "Billing destinations are peers under a non-linked navigation group", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    for path <- [
          "/billing",
          "/billing/customers",
          "/billing/subscriptions",
          "/billing/invoices",
          "/billing/payments"
        ] do
      assert {:ok, _view, html} = live(conn, path)
      document = Floki.parse_fragment!(html)
      crumbs = Floki.find(document, "nav[aria-label='Breadcrumb']")

      assert crumbs |> Floki.find(".ax-breadcrumbs-group") |> Floki.text() |> String.trim() ==
               "Billing"

      assert Floki.find(crumbs, "a") == []
      refute Floki.text(crumbs) =~ "Dashboard"
      assert length(Floki.find(crumbs, "[aria-current='page']")) == 1
    end
  end

  defp customer_for_org(org_id) do
    %{customer: customer} =
      Factory.customer(%{
        owner_type: "Organization",
        owner_id: org_id,
        email: "#{org_id}@example.com"
      })

    customer
  end

  defp insert_dashboard_event!(attrs) do
    TestRepo.insert!(%LedgerEvent{
      type: attrs.type,
      schema_version: 1,
      actor_type: "admin",
      actor_id: "admin_1",
      subject_type: "Customer",
      subject_id: attrs.subject_id,
      data: %{},
      inserted_at: attrs.inserted_at
    })
  end
end
