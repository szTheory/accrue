defmodule AccrueAdmin.EventsLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Billing.{Charge, Customer, Invoice}
  alias Accrue.Events
  alias Accrue.Webhook.WebhookEvent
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

    webhook =
      insert_webhook(%{
        processor_event_id: "evt_feed",
        type: "invoice.payment_failed",
        status: :dead
      })

    in_scope_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_allowed"})
    out_scope_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_denied"})
    in_scope_invoice = insert_invoice(in_scope_customer, %{processor_id: "in_scope_invoice"})
    out_scope_invoice = insert_invoice(out_scope_customer, %{processor_id: "out_scope_invoice"})

    {:ok, _} =
      Events.record(%{
        type: "invoice.payment_failed.in_scope",
        subject_type: "Invoice",
        subject_id: in_scope_invoice.id,
        actor_type: "admin",
        actor_id: "admin_1",
        caused_by_webhook_event_id: webhook.id
      })

    {:ok, _} =
      Events.record(%{
        type: "invoice.payment_failed.out_of_scope",
        subject_type: "Invoice",
        subject_id: out_scope_invoice.id,
        actor_type: "admin",
        actor_id: "admin_1",
        caused_by_webhook_event_id: webhook.id
      })

    {:ok, _} =
      Events.record(%{
        type: "admin.webhook.replay.completed",
        subject_type: "WebhookEvent",
        subject_id: webhook.id,
        actor_type: "admin",
        actor_id: "admin_1",
        caused_by_webhook_event_id: webhook.id
      })

    {:ok,
     webhook_id: webhook.id,
     in_scope_invoice: in_scope_invoice,
     out_scope_invoice: out_scope_invoice}
  end

  test "renders Events through PageHeader with exactly one h1", %{conn: conn} do
    contract = ListContracts.fetch!(:events)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route)

    assert_page_header_contract(html, contract)
    assert html =~ contract.page_header.title
    refute html =~ Copy.events_list_subtitle()
    assert_single_filter_form(html)
  end

  test "event identity exposes its exact event key through a copy action", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/events?view=all")
    document = Floki.parse_document!(html)

    row =
      Floki.find(document, "tr[data-row-id]")
      |> Enum.find(&(Floki.text(&1) =~ "invoice.payment_failed.in_scope"))

    assert row

    assert length(
             Floki.find(
               row,
               "[data-clipboard-text='invoice.payment_failed.in_scope'][aria-label='Copy event type']"
             )
           ) == 1

    card =
      Floki.find(document, ".ax-data-table-card")
      |> Enum.find(&(Floki.text(&1) =~ "invoice.payment_failed.in_scope"))

    assert card

    assert length(
             Floki.find(
               card,
               "[data-clipboard-text='invoice.payment_failed.in_scope'][aria-label='Copy event type']"
             )
           ) == 1

    assert length(Floki.find(card, "[data-clipboard-text]")) == 3
    assert length(Floki.find(card, ".ax-timestamp[data-iso]")) == 1
  end

  test "bare events route represents the All events view", %{conn: conn} do
    contract = ListContracts.fetch!(:events)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route)

    assert html =~ ~s(data-ax-filter-chips)
    assert html =~ contract.default_lens.label
    assert html =~ "Admin actions"
    assert html =~ ~s(data-ax-result-count)
    assert html =~ "Showing"
    assert html =~ "events"
  end

  test "filter patches keep each event label and destination attached to its record", %{
    conn: conn
  } do
    customer = insert_customer(%{})

    {:ok, created} =
      Events.record(%{
        type: "customer.created",
        subject_type: "Customer",
        subject_id: customer.id
      })

    {:ok, _other} =
      Events.record(%{
        type: "subscription.created",
        subject_type: "Subscription",
        subject_id: Ecto.UUID.generate()
      })

    {:ok, updated} =
      Events.record(%{
        type: "customer.updated_locally",
        subject_type: "Customer",
        subject_id: customer.id
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    {:ok, view, _html} = live(conn, "/billing/events?view=all")
    html = render_patch(view, "/billing/events?q=#{customer.id}")
    document = Floki.parse_document!(html)

    for event <- [created, updated] do
      row = Floki.find(document, "#events-row-#{event.id}")

      assert Floki.find(row, ".ax-event-link") |> Floki.text() |> String.trim() ==
               Copy.billing_event_label(event.type)

      [href] = row |> Floki.find(".ax-event-link") |> Floki.attribute("href")
      assert href =~ "/events/#{event.id}?"
      assert href =~ URI.encode_www_form("/billing/events?q=#{customer.id}")
    end
  end

  test "events Admin changes lens maps to actor_type=admin", %{conn: conn} do
    contract = ListContracts.fetch!(:events)
    admin_changes = List.first(contract.quick_lenses)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, html} = live(conn, contract.route <> "?actor_type=admin")

    assert html =~ admin_changes.label
    assert html =~ ~s(name="actor_type")
    assert html =~ ~s(value="admin")

    assert has_element?(
             view,
             "nav[aria-label='Event view'] [aria-current='page']",
             admin_changes.label
           )

    refute html =~ ">By actor<"
  end

  test "missing invoice subjects keep their identity without a billing destination", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    for {subject_type, event_type, identity_label, route} <- [
          {"Invoice", "invoice.paid.missing_invoice", "Invoice", "invoices"},
          {"Charge", "charge.succeeded.missing_charge", "Payment", "payments"}
        ] do
      missing_subject_id = Ecto.UUID.generate()

      {:ok, event} =
        Events.record(%{
          type: event_type,
          subject_type: subject_type,
          subject_id: missing_subject_id,
          actor_type: "system"
        })

      assert {:ok, _view, html} =
               live(conn, "/billing/events?type=#{URI.encode_www_form(event.type)}")

      document = Floki.parse_document!(html)

      [row] =
        document
        |> Floki.find("tr[data-row-id]")
        |> Enum.filter(&(Floki.text(&1) =~ event.type))

      assert Floki.text(row) =~ identity_label
      refute Floki.text(row) =~ "View #{String.downcase(identity_label)}"
      assert html =~ missing_subject_id
      assert Floki.find(row, "a[href^='/billing/#{route}/#{missing_subject_id}']") == []
    end

    malformed_subject_id = "legacy_invoice_reference"

    {:ok, malformed_event} =
      Events.record(%{
        type: "invoice.paid.malformed_subject_id",
        subject_type: "Invoice",
        subject_id: malformed_subject_id,
        actor_type: "system"
      })

    assert {:ok, _view, malformed_html} =
             live(
               conn,
               "/billing/events?type=#{URI.encode_www_form(malformed_event.type)}"
             )

    [malformed_row] =
      malformed_html
      |> Floki.parse_document!()
      |> Floki.find("#events-row-#{malformed_event.id}")

    assert Floki.text(malformed_row) =~ "Invoice"
    assert malformed_html =~ malformed_subject_id
    assert Floki.find(malformed_row, "a[href^='/billing/invoices/#{malformed_subject_id}']") == []
  end

  test "event general search stays distinct from exact source ID and accepts custom keys", %{
    conn: conn,
    webhook_id: webhook_id
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, search_html} =
             live(conn, "/billing/events?q=invoice.payment_failed.in_scope")

    search = Floki.parse_document!(search_html) |> Floki.find("#events-filter-q") |> hd()
    assert Floki.attribute(search, "type") == ["search"]
    assert Floki.attribute(search, "placeholder") == ["Event type or ID"]
    assert search_html =~ "invoice.payment_failed.in_scope"
    refute search_html =~ "invoice.payment_failed.out_of_scope"

    assert {:ok, _view, source_html} =
             live(conn, "/billing/events?source_webhook_event_id=#{webhook_id}")

    source =
      Floki.parse_document!(source_html)
      |> Floki.find("#events-filter-source_webhook_event_id")
      |> hd()

    assert Floki.attribute(source, "value") == [webhook_id]
    assert source_html =~ "invoice.payment_failed.in_scope"

    custom_type = "future.event.key"
    assert {:ok, _view, custom_html} = live(conn, "/billing/events?type=#{custom_type}")
    type = Floki.parse_document!(custom_html) |> Floki.find("#events-filter-type") |> hd()
    assert Floki.attribute(type, "value") == [custom_type]
    assert custom_html =~ Copy.events_list_filtered_empty_title()
  end

  test "mounted event filters preserve history, audit criteria, and owner scope", %{
    conn: conn,
    webhook_id: webhook_id,
    in_scope_invoice: in_scope_invoice,
    out_scope_invoice: out_scope_invoice
  } do
    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: "org_allowed",
        active_organization_slug: "allowed-org",
        admin_organization_ids: ["org_allowed"]
      )

    assert {:ok, view, html} = live(conn, "/billing/events?org=allowed-org&view=all")
    assert html =~ "invoice.payment_failed.in_scope"
    assert html =~ in_scope_invoice.id
    refute html =~ "invoice.payment_failed.out_of_scope"
    refute html =~ out_scope_invoice.id

    event_form = element(view, "[data-role='filter-form']")

    html =
      render_change(event_form, %{
        "_target" => ["q"],
        "_csrf_token" => "transport-csrf",
        "_unused_source_webhook_event_id" => "stale-transport-value",
        "q" => "invoice.payment_failed.in_scope",
        "type" => "invoice.payment_failed.in_scope",
        "actor_type" => "admin",
        "subject_type" => "Invoice",
        "source_webhook_event_id" => webhook_id,
        "view" => "all"
      })

    q_patch = assert_patch_kind(view, :replace)
    q_params = q_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert q_params == %{
             "org" => "allowed-org",
             "view" => "all",
             "q" => "invoice.payment_failed.in_scope",
             "type" => "invoice.payment_failed.in_scope",
             "actor_type" => "admin",
             "subject_type" => "Invoice",
             "source_webhook_event_id" => webhook_id
           }

    refute Map.has_key?(q_params, "_target")
    refute Map.has_key?(q_params, "_csrf_token")
    refute Map.has_key?(q_params, "_unused_source_webhook_event_id")
    assert html =~ "invoice.payment_failed.in_scope"
    assert html =~ in_scope_invoice.id
    refute html =~ "invoice.payment_failed.out_of_scope"
    refute html =~ out_scope_invoice.id

    document = Floki.parse_document!(html)
    [query] = Floki.find(document, "#events-filter-q")
    assert Floki.attribute(query, "value") == ["invoice.payment_failed.in_scope"]
    [event_type] = Floki.find(document, "#events-filter-type")
    assert Floki.attribute(event_type, "value") == ["invoice.payment_failed.in_scope"]
    [actor_type] = Floki.find(document, "#events-filter-actor_type option[selected]")
    assert Floki.attribute(actor_type, "value") == ["admin"]
    [subject_type] = Floki.find(document, "#events-filter-subject_type")
    assert Floki.attribute(subject_type, "value") == ["Invoice"]
    [source_webhook_event_id] = Floki.find(document, "#events-filter-source_webhook_event_id")
    assert Floki.attribute(source_webhook_event_id, "value") == [webhook_id]
    [view_input] = Floki.find(document, "input[name='view']")
    assert Floki.attribute(view_input, "value") == ["all"]

    html =
      render_change(event_form, %{
        "_target" => ["actor_type"],
        "_csrf_token" => "transport-csrf",
        "_unused_type" => "stale-transport-value",
        "q" => "",
        "type" => "",
        "actor_type" => "",
        "subject_type" => "Invoice",
        "source_webhook_event_id" => webhook_id,
        "view" => "all"
      })

    actor_patch = assert_patch_kind(view, :push)
    actor_params = actor_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert actor_params == %{
             "org" => "allowed-org",
             "view" => "all",
             "subject_type" => "Invoice",
             "source_webhook_event_id" => webhook_id
           }

    refute Map.has_key?(actor_params, "_unused_type")
    assert html =~ in_scope_invoice.id
    refute html =~ "invoice.payment_failed.out_of_scope"
    refute html =~ out_scope_invoice.id

    [actor_select] = Floki.find(Floki.parse_document!(html), "#events-filter-actor_type")
    [anyone_option | _options] = Floki.find(actor_select, "option")
    assert Floki.attribute(anyone_option, "value") == [""]

    html =
      render_submit(event_form, %{
        "q" => "invoice.payment_failed.in_scope",
        "type" => "",
        "actor_type" => "admin",
        "subject_type" => "Invoice",
        "source_webhook_event_id" => webhook_id,
        "view" => "all"
      })

    submit_patch = assert_patch_kind(view, :push)
    submit_params = submit_patch |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert submit_params == %{
             "org" => "allowed-org",
             "view" => "all",
             "q" => "invoice.payment_failed.in_scope",
             "actor_type" => "admin",
             "subject_type" => "Invoice",
             "source_webhook_event_id" => webhook_id
           }

    assert html =~ "invoice.payment_failed.in_scope"
    assert html =~ in_scope_invoice.id
    refute html =~ "invoice.payment_failed.out_of_scope"
    refute html =~ out_scope_invoice.id
  end

  test "events clear-all drops filters and preserves organization scope", %{conn: conn} do
    org_id = Ecto.UUID.generate()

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
               "/billing/events?org=allowed-org&actor_type=admin&type=invoice.payment_failed.in_scope&q=invoice&phase197_state=loading-skeleton"
             )

    assert html =~ ~s(data-role="clear-filters")

    [clear_href] =
      html |> Floki.parse_document!() |> Floki.attribute("[data-role='clear-filters']", "href")

    assert clear_href == "/billing/events?org=allowed-org&view=all"
  end

  test "distinguishes event populated, first-run-empty, filtered-empty, and loading states",
       %{conn: conn} do
    contract = ListContracts.fetch!(:events)
    {loading_key, loading_value} = ListContracts.loading_fixture()

    populated_conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, populated_html} = live(populated_conn, contract.route)
    assert_list_state(populated_html, contract, "populated")
    assert populated_html =~ "invoice.payment_failed.in_scope"

    empty_org = Ecto.UUID.generate()

    first_run_conn =
      Phoenix.ConnTest.build_conn()
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: empty_org,
        active_organization_slug: "empty-events",
        admin_organization_ids: [empty_org]
      )

    assert {:ok, _view, first_run_html} =
             live(first_run_conn, contract.route <> "?org=empty-events&view=all")

    assert_list_state(first_run_html, contract, "first-run-empty")
    assert first_run_html =~ contract.states.first_run_empty
    refute first_run_html =~ ~s(data-ax-clear-all)

    filtered_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, filtered_html} =
             live(filtered_conn, contract.route <> "?q=___phase197_no_event___")

    assert_list_state(filtered_html, contract, "filtered-empty")
    assert filtered_html =~ contract.states.filtered_empty
    assert filtered_html =~ "No billing events found for these filters."

    assert filtered_html =~
             "Change the actor or source filters, or reset filters to widen the list."

    assert filtered_html =~ ~s(data-role="clear-filters")
    refute filtered_html =~ "Event summary unavailable"
    refute filtered_html =~ "History unavailable"
    refute filtered_html =~ ~s(data-role="partial-read-error")

    loading_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, loading_html} =
             live(loading_conn, contract.route <> "?#{loading_key}=#{loading_value}")

    assert_list_state(loading_html, contract, "loading-skeleton")
    assert loading_html =~ ~s(aria-busy="true")
    assert loading_html =~ contract.states.loading
    assert event_result_count_labels(loading_html) == []
  end

  test "uses one resolved summary for ordinary, duplicate, and long Event results", %{conn: conn} do
    {:ok, _duplicate} =
      Events.record(%{
        type: "invoice.payment_failed.in_scope",
        subject_type: "Invoice",
        subject_id: "event_duplicate_subject",
        actor_type: "admin",
        actor_id: "admin_1"
      })

    long_type = "invoice.payment_failed.long-content-" <> String.duplicate("request-", 12)

    {:ok, _long_event} =
      Events.record(%{
        type: long_type,
        subject_type: "Invoice",
        subject_id: "event_long_content_subject",
        actor_type: "admin",
        actor_id: "admin_1"
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, many_html} = live(conn, "/billing/events")
    assert event_result_count_labels(many_html) == ["Showing 5 events"]
    refute many_html =~ "events loaded"
    refute many_html =~ "End of list"

    duplicate_path = "/billing/events?type=invoice.payment_failed.in_scope"
    assert {:ok, _view, duplicate_html} = live(conn, duplicate_path)
    assert event_result_count_labels(duplicate_html) == ["Showing 2 events"]
    refute duplicate_html =~ "events loaded"
    refute duplicate_html =~ "End of list"

    long_path = "/billing/events?#{URI.encode_query(%{"type" => long_type})}"
    assert {:ok, _view, long_html} = live(conn, long_path)
    assert long_html =~ long_type
    assert event_result_count_labels(long_html) == ["Showing 1 event"]

    {loading_key, loading_value} = ListContracts.loading_fixture()

    assert {:ok, _view, loading_html} =
             live(conn, "/billing/events?#{loading_key}=#{loading_value}")

    assert_list_state(loading_html, ListContracts.fetch!(:events), "loading-skeleton")
    assert event_result_count_labels(loading_html) == []

    empty_org = Ecto.UUID.generate()

    empty_conn =
      Phoenix.ConnTest.build_conn()
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: empty_org,
        active_organization_slug: "empty-event-summary",
        admin_organization_ids: [empty_org]
      )

    assert {:ok, _view, empty_html} =
             live(empty_conn, "/billing/events?org=empty-event-summary&view=all")

    assert event_result_count_labels(empty_html) == []
    assert empty_html =~ Copy.events_list_first_run_empty_title()
  end

  test "events list always renders the Admin actions view", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/events")
    assert html =~ Copy.events_list_admin_changes_label()
  end

  test "All events is current when the Admin actions view is inactive", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/events")
    assert has_element?(view, "nav[aria-label='Event view'] [aria-current='page']", "All events")

    assert has_element?(
             view,
             "nav[aria-label='Event view'] a[href*='actor_type=admin']",
             "Admin actions"
           )
  end

  test "Admin actions view and removable actor filter identify the active scope", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/events?actor_type=admin")

    assert has_element?(
             view,
             "nav[aria-label='Event view'] [aria-current='page']",
             "Admin actions"
           )

    assert has_element?(
             view,
             "[data-filter='actor_type'] a[aria-label='Remove Recorded by Admin filter']"
           )

    assert has_element?(view, "[data-role='clear-filters']", "Reset filters")
  end

  # --- Quick 260621-idn: >25-event pagination regression (integer-PK cursor) ---

  test "renders 'Load more' and appends rows for >25 events without crashing", %{conn: conn} do
    # Seed 30 globally-visible events so the feed overflows the 25-row page
    # limit. Pre-fix, mounting raised FunctionClauseError in Cursor.encode/2
    # because the event primary key is an integer, not a UUID.
    for n <- 1..30 do
      {:ok, _} =
        Events.record(%{
          type: "subscription.created.page#{n}",
          subject_type: "Subscription",
          subject_id: "sub_page_#{n}",
          actor_type: "admin",
          actor_id: "admin_1"
        })
    end

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, view, html} = live(conn, "/billing/events")
    assert html =~ "Load more"

    first_page_rows = page_row_count(html)

    next_html =
      view
      |> element("#events [data-role=\"load-more\"]")
      |> render_click()

    assert page_row_count(next_html) > first_page_rows
  end

  defp page_row_count(html) do
    # Every rendered row (table `<tr>` and responsive card `<article>`) carries a
    # `data-row-id` attribute, regardless of whether the table is selectable, so
    # counting these is a stable proxy for "how many rows are on the page".
    html
    |> String.split("data-row-id=")
    |> length()
    |> Kernel.-(1)
  end

  # --- end Quick 260621-idn tests ---

  test "renders the active-organization event feed without out-of-scope rows", %{
    conn: conn,
    webhook_id: webhook_id,
    in_scope_invoice: in_scope_invoice,
    out_scope_invoice: out_scope_invoice
  } do
    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: "org_allowed",
        active_organization_slug: "allowed-org",
        admin_organization_ids: ["org_allowed"]
      )

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/events?org=allowed-org&source_webhook_event_id=#{webhook_id}&actor_type=admin"
             )

    refute html =~ Copy.events_list_subtitle()
    assert html =~ "invoice.payment_failed.in_scope"
    assert html =~ in_scope_invoice.id
    refute html =~ "invoice.payment_failed.out_of_scope"
    refute html =~ out_scope_invoice.id

    assert Floki.find(
             Floki.parse_document!(html),
             "a[href^='/billing/invoices/#{out_scope_invoice.id}']"
           ) == []

    assert html =~ webhook_id
  end

  test "event type links open the exact scoped event record", %{conn: conn} do
    organization_id = Ecto.UUID.generate()
    organization_slug = "event-link-#{System.unique_integer([:positive])}"

    customer = insert_customer(%{owner_type: "Organization", owner_id: organization_id})
    invoice = insert_invoice(customer, %{processor_id: "in_exact_event_link"})

    {:ok, event} =
      Events.record(%{
        type: "invoice.payment_failed.exact_link",
        subject_type: "Invoice",
        subject_id: invoice.id,
        actor_type: "webhook",
        actor_id: "evt_exact_link"
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: organization_id,
        active_organization_slug: organization_slug,
        admin_organization_ids: [organization_id]
      )

    assert {:ok, _view, html} = live(conn, "/billing/events?org=#{organization_slug}")

    event_href =
      html
      |> Floki.parse_fragment!()
      |> Floki.attribute("a", "href")
      |> Enum.find(&String.starts_with?(&1, "/billing/events/#{event.id}?"))

    assert event_href
    assert URI.decode_query(URI.parse(event_href).query)["org"] == organization_slug

    assert URI.decode_query(URI.parse(event_href).query)["return"] ==
             "/billing/events?org=#{organization_slug}"

    assert html =~ "invoice.payment_failed.exact_link"
  end

  test "invoice and payment Subject links round-trip through filtered Audit Events", %{
    conn: conn,
    webhook_id: webhook_id
  } do
    organization_id = "event-subject-return-org"
    organization_slug = "event-subject-return-#{System.unique_integer([:positive])}"
    query = "roundtrip_#{System.unique_integer([:positive])}"
    customer = insert_customer(%{owner_type: "Organization", owner_id: organization_id})
    invoice = insert_invoice(customer, %{processor_id: "in_#{query}"})
    charge = insert_charge(customer, %{processor_id: "ch_#{query}"})

    {:ok, invoice_event} =
      Events.record(%{
        type: "invoice.paid",
        subject_type: "Invoice",
        subject_id: invoice.id,
        actor_type: "webhook",
        actor_id: "evt_#{query}",
        caused_by_webhook_event_id: webhook_id
      })

    {:ok, charge_event} =
      Events.record(%{
        type: "charge.succeeded",
        subject_type: "Charge",
        subject_id: charge.id,
        actor_type: "webhook",
        actor_id: "evt_#{query}",
        caused_by_webhook_event_id: webhook_id
      })

    cases = [
      {invoice_event, invoice, "Invoice", "invoices", "View invoice", "invoice"},
      {charge_event, charge, "Charge", "payments", "View payment", "payment"}
    ]

    for {event, record, subject_type, route, action_label, record_kind} <- cases do
      conn =
        Phoenix.ConnTest.init_test_session(conn,
          admin_token: "admin",
          active_organization_id: organization_id,
          active_organization_slug: organization_slug,
          admin_organization_ids: [organization_id]
        )

      params = %{
        "org" => organization_slug,
        "q" => query,
        "type" => event.type,
        "actor_type" => "webhook",
        "subject_type" => subject_type,
        "source_webhook_event_id" => webhook_id,
        "view" => "all",
        "cursor" => "next-page",
        "owner_id" => "caller-selected-owner"
      }

      assert {:ok, _events_view, events_html} =
               live(conn, "/billing/events?#{URI.encode_query(params)}")

      document = Floki.parse_document!(events_html)

      table_row =
        document
        |> Floki.find("tr[data-row-id='#{event.id}']")
        |> List.first()

      card =
        document
        |> Floki.find(".ax-data-table-card[data-row-id='#{event.id}']")
        |> List.first()

      assert table_row
      assert card

      table_link = Floki.find(table_row, "a[href^='/billing/#{route}/#{record.id}?']")
      card_link = Floki.find(card, "a[href^='/billing/#{route}/#{record.id}?']")
      assert length(table_link) == 1
      assert length(card_link) == 1

      billing_href = Floki.attribute(table_link, "href") |> List.first()
      billing_params = URI.parse(billing_href).query |> URI.decode_query()
      assert %{"return_to" => return_to} = billing_params

      expected_return_params = %{
        "org" => organization_slug,
        "q" => query,
        "type" => event.type,
        "actor_type" => "webhook",
        "subject_type" => subject_type,
        "source_webhook_event_id" => webhook_id
      }

      assert %{"org" => ^organization_slug} = URI.parse(billing_href).query |> URI.decode_query()
      return_destination = URI.parse(return_to)
      assert return_destination.path == "/billing/events"
      assert URI.decode_query(return_destination.query) == expected_return_params

      assert String.trim(Floki.text(table_link)) == action_label
      assert String.trim(Floki.text(card_link)) == action_label

      assert "ax-billing-subject-action" in (Floki.attribute(table_link, "class")
                                             |> List.first()
                                             |> String.split())

      assert "ax-billing-subject-action" in (Floki.attribute(card_link, "class")
                                             |> List.first()
                                             |> String.split())

      [event_action] = Floki.find(table_row, "a.ax-event-link")

      assert String.trim(Floki.text(event_action)) ==
               AccrueAdmin.Copy.billing_event_label(event.type)

      copy_selector =
        "[data-clipboard-text='#{record.id}'][aria-label='Copy #{record_kind} ID']"

      assert length(Floki.find(table_row, copy_selector)) == 1
      assert length(Floki.find(card, copy_selector)) == 1

      assert {:ok, _billing_view, billing_html} = live(conn, billing_href)

      return_link =
        billing_html
        |> Floki.parse_document!()
        |> Floki.find("a")
        |> Enum.find(&(String.trim(Floki.text(&1)) == "Return to Events"))

      assert return_link
      return_href = Floki.attribute(return_link, "href") |> List.first()
      assert URI.decode_query(URI.parse(return_href).query) == expected_return_params

      assert {:ok, _returned_view, returned_html} = live(conn, return_href)
      assert returned_html =~ event.type
      assert returned_html =~ record.id
    end
  end

  test "known event rows show one label and keep the exact key on event details", %{conn: conn} do
    organization_id = Ecto.UUID.generate()
    organization_slug = "event-label-#{System.unique_integer([:positive])}"
    customer = insert_customer(%{owner_type: "Organization", owner_id: organization_id})

    {:ok, event} =
      Events.record(%{
        type: "customer.updated",
        subject_type: "Customer",
        subject_id: customer.id,
        actor_type: "admin",
        actor_id: "admin_1"
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: organization_id,
        active_organization_slug: organization_slug,
        admin_organization_ids: [organization_id]
      )

    assert {:ok, _view, html} =
             live(conn, "/billing/events?org=#{organization_slug}&type=customer.updated")

    document = Floki.parse_fragment!(html)
    event_link = Floki.find(document, "a[href^='/billing/events/#{event.id}?']")

    assert length(event_link) == 2
    assert Enum.all?(event_link, &(Floki.text(&1) == "Customer updated"))

    assert Floki.find(document, "[data-clipboard-text='customer.updated']") == []
    assert length(Floki.find(document, "[data-clipboard-text='#{customer.id}']")) == 2

    event_params =
      event_link
      |> Floki.attribute("href")
      |> hd()
      |> URI.parse()
      |> Map.fetch!(:query)
      |> URI.decode_query()

    return_params =
      event_params
      |> Map.fetch!("return")
      |> URI.parse()
      |> Map.fetch!(:query)
      |> URI.decode_query()

    assert event_params["org"] == organization_slug
    assert return_params["type"] == "customer.updated"
  end

  test "summary read failure is announced as unavailable and can be retried", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/events")

    Application.put_env(:accrue_admin, :phase238_read_failure_fixture, :events_summary)

    try do
      html = render_click(view, "retry_summary", %{})

      assert html =~ ~s(data-role="event-summary-unavailable")
      assert html =~ "Event summary unavailable"
      assert html =~ "Unavailable"
      refute html =~ "fixture database unavailable"
      assert_list_state(html, ListContracts.fetch!(:events), "populated")
      assert html =~ "invoice.payment_failed.in_scope"
      refute html =~ "History unavailable"
      refute html =~ "Event record unavailable"
      refute html =~ ~s(data-role="partial-read-error")
    after
      Application.delete_env(:accrue_admin, :phase238_read_failure_fixture)
    end

    html = render_click(view, "retry_summary", %{})
    refute html =~ ~s(data-role="event-summary-unavailable")
  end

  test "active-organization event feed summary counts in-scope charge subjects", %{conn: conn} do
    allowed_org = "org_charge_allowed"
    denied_org = "org_charge_denied"
    allowed_customer = insert_customer(%{owner_type: "Organization", owner_id: allowed_org})
    denied_customer = insert_customer(%{owner_type: "Organization", owner_id: denied_org})
    allowed_charge = insert_charge(allowed_customer, %{processor_id: "ch_summary_allowed"})
    denied_charge = insert_charge(denied_customer, %{processor_id: "ch_summary_denied"})

    {:ok, _allowed_event} =
      Events.record(%{
        type: "charge.succeeded.summary_in_scope",
        subject_type: "Charge",
        subject_id: allowed_charge.id,
        actor_type: "system"
      })

    {:ok, _denied_event} =
      Events.record(%{
        type: "charge.succeeded.summary_out_of_scope",
        subject_type: "Charge",
        subject_id: denied_charge.id,
        actor_type: "system"
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: allowed_org,
        active_organization_slug: "charge-org",
        admin_organization_ids: [allowed_org]
      )

    assert {:ok, _view, html} = live(conn, "/billing/events?org=charge-org&view=all")

    assert html =~ "charge.succeeded.summary_in_scope"
    assert html =~ allowed_charge.id
    refute html =~ "charge.succeeded.summary_out_of_scope"
    refute html =~ denied_charge.id
    refute html =~ Copy.events_list_first_run_empty_title()
    assert stat_value(html, Copy.billing_events_kpi_label_ledger_rows()) == "1"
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

  defp event_result_count_labels(html) do
    html
    |> Floki.parse_document!()
    |> Floki.find("[data-ax-result-count]")
    |> Enum.map(&(&1 |> Floki.text() |> String.trim()))
  end

  defp assert_one_h1(html) do
    assert html |> Floki.parse_document!() |> Floki.find("h1") |> length() == 1
  end

  defp stat_value(html, label) do
    html
    |> Floki.parse_document!()
    |> Floki.find(".ax-stat")
    |> Enum.find_value(fn stat ->
      stat_label =
        stat
        |> Floki.find(".ax-stat-label")
        |> Floki.text()
        |> String.trim()

      if stat_label == label do
        stat
        |> Floki.find(".ax-stat-value")
        |> Floki.text()
        |> String.trim()
      end
    end)
  end

  defp insert_customer(attrs) do
    defaults = %{
      owner_type: "User",
      owner_id: Ecto.UUID.generate(),
      processor: "stripe",
      processor_id: "cus_" <> Integer.to_string(System.unique_integer([:positive])),
      preferred_locale: "en",
      metadata: %{},
      data: %{}
    }

    %Customer{}
    |> Customer.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp insert_invoice(customer, attrs) do
    defaults = %{
      customer_id: customer.id,
      processor: "stripe",
      currency: "usd",
      status: :open,
      collection_method: "charge_automatically",
      metadata: %{},
      data: %{},
      lock_version: 1,
      processor_id: "in_" <> Integer.to_string(System.unique_integer([:positive]))
    }

    %Invoice{}
    |> Invoice.force_status_changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp insert_charge(customer, attrs) do
    defaults = %{
      customer_id: customer.id,
      processor: "stripe",
      processor_id: "ch_" <> Integer.to_string(System.unique_integer([:positive])),
      amount_cents: 1_000,
      currency: "usd",
      status: "succeeded",
      metadata: %{},
      data: %{},
      lock_version: 1
    }

    %Charge{}
    |> Charge.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp insert_webhook(attrs) do
    defaults = %{
      processor: "stripe",
      processor_event_id: "evt_" <> Integer.to_string(System.unique_integer([:positive])),
      type: "invoice.payment_failed",
      livemode: false,
      endpoint: :default,
      status: :received,
      raw_body: Jason.encode!(%{"id" => "evt_seed", "object" => "event"}),
      received_at: DateTime.utc_now(),
      data: %{}
    }

    Map.merge(defaults, attrs)
    |> WebhookEvent.ingest_changeset()
    |> TestRepo.insert!()
    |> then(fn webhook ->
      webhook
      |> Ecto.Changeset.change(%{status: Map.get(attrs, :status, :received)})
      |> TestRepo.update!()
    end)
  end
end
