defmodule AccrueAdmin.EventLiveTest do
  @moduledoc false

  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Billing.{Charge, Customer, Invoice}
  alias Accrue.Events
  alias Accrue.Events.Event
  alias Accrue.Webhook.WebhookEvent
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

    customer = insert_customer(%{processor_id: "cus_event_test"})
    invoice = insert_invoice(customer, %{processor_id: "in_event_test"})

    webhook =
      insert_webhook(%{
        processor_event_id: "evt_for_event_live",
        type: "invoice.payment_failed",
        status: :dead,
        received_at: ~U[2026-04-15 10:00:00Z],
        raw_body:
          Jason.encode!(%{
            "id" => "evt_for_event_live",
            "type" => "invoice.payment_failed",
            "data" => %{"object" => %{"customer" => "cus_event_test"}}
          }),
        data: %{"redacted" => true}
      })

    {:ok, event} =
      Events.record(%{
        type: "invoice.payment_failed",
        subject_type: "Invoice",
        subject_id: to_string(invoice.id),
        actor_type: "webhook",
        actor_id: webhook.processor_event_id,
        caused_by_webhook_event_id: webhook.id,
        data: %{"payload" => %{"livemode" => false, "failure_code" => "card_declined"}}
      })

    {:ok, event: event, webhook: webhook, invoice: invoice}
  end

  test "GET /events/:id renders EventLive detail with event type and actor", %{
    conn: conn,
    event: event
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")

    assert html =~ "invoice.payment_failed"
    assert html =~ "webhook"
  end

  test "recorded event evidence preserves seconds, fractional precision, and UTC offset", %{
    conn: conn
  } do
    exact_at = ~U[2026-04-15 10:12:34.123456Z]

    event =
      TestRepo.insert!(%Event{
        type: "customer.updated",
        schema_version: 1,
        actor_type: "admin",
        actor_id: "admin_1",
        subject_type: "Customer",
        subject_id: "cus_exact_time_test",
        data: %{},
        inserted_at: exact_at
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")

    assert html =~ "2026-04-15T10:12:34.123456Z"
    assert html =~ "Customer updated"
    assert html =~ "customer.updated"
    assert html =~ "cus_exact_time_test"
  end

  test "event detail returns to the filtered Audit Events history", %{conn: conn, event: event} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    origin =
      URI.encode_query(%{"return" => "/billing/events?type=invoice.payment_failed&q=payment"})

    assert {:ok, _view, html} =
             live(conn, "/billing/events/#{event.id}?#{origin}")

    return_href =
      html
      |> Floki.parse_fragment!()
      |> Floki.find("nav[aria-label='Breadcrumb'] a")
      |> List.first()
      |> Floki.attribute("href")
      |> List.first()

    assert html =~ "Return to Events"
    assert URI.parse(return_href).path == "/billing/events"

    assert URI.parse(return_href).query
           |> URI.decode_query()
           |> Map.take(["q", "type"]) == %{
             "q" => "payment",
             "type" => "invoice.payment_failed"
           }
  end

  test "event invoice Subject is primary, removes duplicate webhook evidence, and preserves filtered return",
       %{conn: conn, event: event, invoice: invoice, webhook: webhook} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    filtered_events =
      "/billing/events?" <>
        URI.encode_query(%{"q" => webhook.processor_event_id, "type" => event.type})

    return = URI.encode_query(%{"return" => filtered_events})

    assert {:ok, _event_view, event_html} =
             live(conn, "/billing/events/#{event.id}?#{return}")

    related_links =
      event_html
      |> Floki.parse_document!()
      |> Floki.find("section.ax-related-resources a.ax-related-item")

    assert length(related_links) == 2
    [invoice_link, source_link] = related_links
    assert Floki.text(invoice_link) =~ "View invoice"
    assert Floki.text(source_link) =~ "Source webhook"
    assert Floki.attribute(source_link, "href") == ["/billing/webhooks/#{webhook.id}"]
    assert event_html =~ webhook.processor_event_id

    invoice_href = invoice_link |> Floki.attribute("href") |> List.first()
    assert URI.parse(invoice_href).path == "/billing/invoices/#{invoice.id}"
    invoice_query = invoice_href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    returned_events = Map.fetch!(invoice_query, "return_to")

    assert URI.parse(returned_events).path == "/billing/events"

    assert URI.parse(returned_events).query |> URI.decode_query() == %{
             "q" => webhook.processor_event_id,
             "type" => event.type
           }

    assert {:ok, _invoice_view, invoice_html} = live(conn, invoice_href)

    return_link =
      invoice_html
      |> Floki.parse_document!()
      |> Floki.find("a")
      |> Enum.find(&(String.trim(Floki.text(&1)) == "Return to Events"))

    assert return_link
    assert Floki.text(return_link) =~ "Return to Events"
    assert Floki.attribute(return_link, "href") == [returned_events]
  end

  test "event payment Subject preserves filtered return and replaces a forged owner with current scope",
       %{conn: conn} do
    organization_id = "org_event_payment_return"
    organization_slug = "event-payment-return"
    customer = insert_customer(%{owner_type: "Organization", owner_id: organization_id})
    charge = insert_charge(customer, %{processor_id: "ch_event_payment_return"})

    {:ok, event} =
      Events.record(%{
        type: "charge.succeeded.event_payment_return",
        subject_type: "Charge",
        subject_id: charge.id,
        actor_type: "system",
        actor_id: "system"
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: organization_id,
        active_organization_slug: organization_slug,
        admin_organization_ids: [organization_id]
      )

    forged_return =
      "/billing/events?" <>
        URI.encode_query(%{
          "org" => "forged-organization",
          "q" => event.type,
          "subject_type" => "Charge",
          "type" => event.type,
          "unsupported" => "discarded"
        })

    return = URI.encode_query(%{"return" => forged_return})

    assert {:ok, _event_view, event_html} =
             live(
               conn,
               "/billing/events/#{event.id}?org=#{organization_slug}&#{return}"
             )

    [payment_link] =
      Floki.find(
        Floki.parse_document!(event_html),
        "section.ax-related-resources a.ax-related-item"
      )

    assert Floki.text(payment_link) =~ "View payment"
    payment_href = payment_link |> Floki.attribute("href") |> List.first()
    payment_uri = URI.parse(payment_href)
    assert payment_uri.path == "/billing/payments/#{charge.id}"
    payment_query = payment_uri.query |> URI.decode_query()
    assert payment_query["org"] == organization_slug

    returned_events = Map.fetch!(payment_query, "return_to")
    returned_uri = URI.parse(returned_events)
    assert returned_uri.path == "/billing/events"

    assert URI.decode_query(returned_uri.query) == %{
             "org" => organization_slug,
             "q" => event.type,
             "subject_type" => "Charge",
             "type" => event.type
           }

    assert {:ok, _payment_view, payment_html} = live(conn, payment_href)

    return_link =
      payment_html
      |> Floki.parse_document!()
      |> Floki.find("a")
      |> Enum.find(&(String.trim(Floki.text(&1)) == "Return to Events"))

    assert return_link
    assert Floki.attribute(return_link, "href") == [returned_events]
  end

  test "event detail from Recent activity returns to the current authorized organization", %{
    conn: conn
  } do
    organization_id = "org_activity_return"
    organization_slug = "activity-return"
    customer = insert_customer(%{owner_type: "Organization", owner_id: organization_id})
    invoice = insert_invoice(customer, %{processor_id: "in_activity_return"})

    {:ok, event} =
      Events.record(%{
        type: "invoice.payment_failed.activity_return",
        subject_type: "Invoice",
        subject_id: invoice.id,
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

    origin = URI.encode_query(%{"return" => "/billing?org=forged&unsupported=ignored"})

    assert {:ok, _view, html} =
             live(conn, "/billing/events/#{event.id}?org=#{organization_slug}&#{origin}")

    [return_link] =
      html
      |> Floki.parse_fragment!()
      |> Floki.find("nav[aria-label='Breadcrumb'] a")

    assert Floki.text(return_link) |> String.trim() == "Back to Recent activity"
    assert Floki.attribute(return_link, "href") == ["/billing?org=#{organization_slug}"]
  end

  test "D-02 D-14 D-15 D-16 D-17 renders event summary-first read-only detail contract",
       %{
         conn: conn,
         event: event,
         webhook: webhook,
         invoice: invoice
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")

    assert heading_count(html, "h1") == 1
    assert data_attr_count(html, "data-ax-summary-list") == 1
    assert data_attr_count(html, "data-ax-related-resources") == 1
    assert data_attr_count(html, "data-ax-lazy-activity") == 0
    assert data_attr_count(html, "data-ax-event-payload") == 1
    assert length(Regex.scan(~r/phx-hook="PreserveDisclosure"/, html)) == 1
    assert data_attr_count(html, "data-ax-action-band") == 0
    assert data_attr_count(html, "data-ax-action-overflow-menu") == 0

    assert html =~ "Event type"
    assert html =~ "Recorded by"
    assert html =~ "Invoice ID"
    assert html =~ "Source webhook"
    assert html =~ "Recorded time"
    assert html =~ "Livemode"
    assert html =~ "/billing/webhooks/#{webhook.id}"
    assert html =~ "/billing/invoices/#{invoice.id}"
    assert html =~ "ax-event-payload-chevron"

    refute html =~ ~s(class="ax-kpi-grid")
    assert html =~ "failure_code"
    assert html =~ "card_declined"

    assert major_band_order(html) == [
             :summary_list,
             :related_resources,
             :drill_section,
             :lazy_json
           ]
  end

  test "does not suggest an event has missing activity when there is no activity producer", %{
    conn: conn,
    event: event
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")
    refute html =~ "data-ax-lazy-activity"
    refute html =~ "No activity"
    refute html =~ "append-only ledger"
    assert html =~ ~s(data-clipboard-text="#{event.subject_id}")
  end

  test "payload is a native open disclosure with already-authorized data, not an extra server request",
       %{conn: conn, event: event} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")
    document = Floki.parse_document!(html)
    assert Floki.attribute(document, "#event-raw-payload", "open") != []
    assert Floki.attribute(document, "#event-raw-payload", "phx-click") == []
    assert html =~ "failure_code"
    assert html =~ "card_declined"
    assert html =~ "ax-event-payload-chevron"
  end

  test "omits the lazy raw marker when the event has no payload", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    {:ok, event} =
      Events.record(%{
        type: "system.note",
        subject_type: "Unknown",
        subject_id: "no_payload",
        actor_type: "system"
      })

    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")

    assert data_attr_count(html, "data-ax-lazy-activity") == 0
    assert data_attr_count(html, "data-ax-event-payload") == 0
  end

  test "D-15 event detail keeps one related-resources wrapper with quiet empty state when no links exist",
       %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    {:ok, event} =
      Events.record(%{
        type: "system.note",
        subject_type: "Unknown",
        subject_id: "detached",
        actor_type: "system",
        data: %{"note" => "no related resources"}
      })

    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")

    assert data_attr_count(html, "data-ax-related-resources") == 1
    assert html =~ "No linked billing records are available."
  end

  test "omits a billing Subject link when its referenced invoice is missing", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    {:ok, event} =
      Events.record(%{
        type: "invoice.payment_failed.missing_subject",
        subject_type: "Invoice",
        subject_id: "missing_invoice_event_subject",
        actor_type: "system"
      })

    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")

    related_links =
      html
      |> Floki.parse_document!()
      |> Floki.find("section.ax-related-resources a.ax-related-item")

    assert related_links == []
    assert html =~ "No linked billing records are available."
    refute html =~ "/billing/invoices/missing_invoice_event_subject"
  end

  test "EventLive Related card links to source webhook when caused_by_webhook_event_id present",
       %{
         conn: conn,
         event: event,
         webhook: webhook
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")

    # Related card should contain a link to the source webhook
    assert html =~ "/billing/webhooks/#{webhook.id}"
    assert html =~ "Source webhook"
  end

  test "EventLive Related card links to affected entity via subject_href", %{
    conn: conn,
    event: event,
    invoice: invoice
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")

    # Related card should contain a link to the affected invoice
    assert html =~ "/billing/invoices/#{invoice.id}"
  end

  test "GET /events/:id with unknown ID redirects to /events with flash", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    unknown_id = 9_999_999

    # The initial HTTP GET does not include query string params in conn.params
    # (Phoenix LiveView static render uses path params only). So the redirect
    # goes to the base /billing/events path without an org qualifier.
    result = live(conn, "/billing/events/#{unknown_id}")
    assert {:error, {:redirect, redirect_info}} = result
    assert redirect_info.to =~ "/billing/events"
    # Flash must carry a not-found error message (dim ④ = 2 requirement)
    flash =
      case redirect_info[:flash] do
        flash when is_map(flash) ->
          flash

        token when is_binary(token) ->
          Phoenix.LiveView.Utils.verify_flash(AccrueAdmin.TestEndpoint, token)

        _ ->
          %{}
      end

    assert flash["error"] != nil
  end

  test "detail read failure is unavailable rather than not-found and retry restores the record",
       %{
         conn: conn,
         event: event
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    filtered_events = "/billing/events?" <> URI.encode_query(%{"type" => event.type})
    return = URI.encode_query(%{"return" => filtered_events})

    assert {:ok, view, _html} = live(conn, "/billing/events/#{event.id}?#{return}")

    on_exit(fn -> Application.delete_env(:accrue_admin, :phase238_read_failure_fixture) end)
    Application.put_env(:accrue_admin, :phase238_read_failure_fixture, :event_detail)

    html = render_click(view, "retry_read", %{})

    assert html =~ ~s(data-role="event-unavailable")
    assert html =~ "Event record unavailable"
    assert html =~ "Retry read"
    refute html =~ event.type
    refute html =~ "/billing/invoices/#{event.subject_id}"
    refute html =~ "fixture database unavailable"

    Application.delete_env(:accrue_admin, :phase238_read_failure_fixture)
    html = render_click(view, "retry_read", %{})

    assert html =~ event.type
    refute html =~ ~s(data-role="event-unavailable")
    assert html =~ "return_to="
    assert html =~ URI.encode_www_form(filtered_events)
  end

  test "renders one factual summary with copyable exact identities", %{conn: conn, event: event} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/events/#{event.id}")
    assert data_attr_count(html, "data-ax-summary-list") == 1
    assert html =~ "<dl"
    assert html =~ "Recorded by"
    assert html =~ "Event ID"
    assert html =~ ~s(data-clipboard-text="#{event.id}")
    assert html =~ ~s(data-clipboard-text="#{event.actor_id}")
    document = Floki.parse_document!(html)
    assert length(Floki.find(document, "[data-time-display]")) == 1
    assert length(Floki.find(document, ".ax-summary-card [data-ax-summary-list]")) == 1
    assert Floki.find(document, ".ax-summary-card [data-ax-action-band]") == []
    refute html =~ "No webhook deliveries need replay"
  end

  test "unrecognized event actor types stay explicit and supplied actor IDs remain exact" do
    event = %Event{
      id: 123,
      type: "customer.updated",
      schema_version: 1,
      actor_type: "future_actor_kind",
      actor_id: "actor_source_exact",
      subject_type: "Customer",
      subject_id: "cus_subject_exact",
      data: %{},
      inserted_at: ~U[2026-04-15 10:12:34Z]
    }

    assigns = %{
      brand: %{app_name: "Accrue", logo_url: nil},
      current_path: "/billing/events/123",
      admin_mount_path: "/billing",
      page_title: "Event",
      theme: "system",
      current_owner_scope: nil,
      active_organization_name: nil,
      read_unavailable?: false,
      event: event,
      related_items: [],
      return_destination: %{path: "/billing/events", label: "Return to Events"}
    }

    html = Phoenix.LiveViewTest.render_component(&AccrueAdmin.Live.EventLive.render/1, assigns)

    assert html =~ "Unknown actor"
    assert html =~ ~s(data-clipboard-text="actor_source_exact")
    assert html =~ ~s(data-clipboard-text="cus_subject_exact")
  end

  test "out-of-scope event route redirects with denial flash before rendering detail", %{
    conn: conn
  } do
    allowed_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_allowed"})
    denied_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_denied"})
    allowed_invoice = insert_invoice(allowed_customer, %{processor_id: "in_event_allowed"})
    denied_invoice = insert_invoice(denied_customer, %{processor_id: "in_event_denied"})
    allowed_charge = insert_charge(allowed_customer, %{processor_id: "ch_event_allowed"})
    denied_charge = insert_charge(denied_customer, %{processor_id: "ch_event_denied"})

    {:ok, allowed_event} =
      Events.record(%{
        type: "invoice.payment_failed.allowed_org",
        subject_type: "Invoice",
        subject_id: allowed_invoice.id,
        actor_type: "system"
      })

    {:ok, denied_event} =
      Events.record(%{
        type: "invoice.payment_failed.denied_org",
        subject_type: "Invoice",
        subject_id: denied_invoice.id,
        actor_type: "system"
      })

    {:ok, allowed_charge_event} =
      Events.record(%{
        type: "charge.succeeded.allowed_org",
        subject_type: "Charge",
        subject_id: allowed_charge.id,
        actor_type: "system"
      })

    {:ok, denied_charge_event} =
      Events.record(%{
        type: "charge.succeeded.denied_org",
        subject_type: "Charge",
        subject_id: denied_charge.id,
        actor_type: "system"
      })

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: "org_allowed",
        active_organization_slug: "allowed-org",
        admin_organization_ids: ["org_allowed"]
      )

    assert {:ok, _view, allowed_html} =
             live(conn, "/billing/events/#{allowed_event.id}?org=allowed-org")

    assert allowed_html =~ "invoice.payment_failed.allowed_org"
    refute allowed_html =~ ~s(href="/billing?org=allowed-org")
    assert allowed_html =~ ~s(href="/billing/events?org=allowed-org")

    assert {:ok, _view, allowed_charge_html} =
             live(conn, "/billing/events/#{allowed_charge_event.id}?org=allowed-org")

    assert allowed_charge_html =~ "charge.succeeded.allowed_org"

    assert {:error, {:redirect, %{to: "/billing/events?org=allowed-org", flash: flash_token}}} =
             redirect =
             live(conn, "/billing/events/#{denied_event.id}?org=allowed-org")

    assert %{"error" => denied} =
             Phoenix.LiveView.Utils.verify_flash(AccrueAdmin.TestEndpoint, flash_token)

    assert denied == AccrueAdmin.Copy.Locked.owner_access_denied()
    assert redirect

    assert {:error,
            {:redirect, %{to: "/billing/events?org=allowed-org", flash: charge_flash_token}}} =
             charge_redirect =
             live(conn, "/billing/events/#{denied_charge_event.id}?org=allowed-org")

    assert %{"error" => charge_denied} =
             Phoenix.LiveView.Utils.verify_flash(AccrueAdmin.TestEndpoint, charge_flash_token)

    assert charge_denied == AccrueAdmin.Copy.Locked.owner_access_denied()
    assert charge_redirect
  end

  # --- helpers ---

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
      |> Ecto.Changeset.change(%{
        status: Map.get(attrs, :status, :received),
        processed_at: Map.get(attrs, :processed_at)
      })
      |> TestRepo.update!()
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

  defp major_band_order(html) do
    [
      summary_card: ~s(class="ax-card ax-summary-card"),
      summary_list: "data-ax-summary-list",
      drill_section: ~s(class="ax-detail-section"),
      related_resources: "data-ax-related-resources",
      lazy_activity: "data-ax-lazy-activity",
      lazy_json: "data-ax-event-payload",
      kpi_grid: ~s(class="ax-kpi-grid")
    ]
    |> Enum.flat_map(fn {band, marker} ->
      case :binary.match(html, marker) do
        :nomatch -> []
        {position, _length} -> [{position, band}]
      end
    end)
    |> Enum.sort()
    |> Enum.map(fn {_position, band} -> band end)
  end
end
