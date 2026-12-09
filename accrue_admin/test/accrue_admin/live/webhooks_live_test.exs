defmodule AccrueAdmin.WebhooksLiveTest do
  use AccrueAdmin.LiveCase, async: false

  import Ecto.Query

  alias Accrue.Billing.{Customer, Invoice}
  alias Accrue.Events.Event
  alias Accrue.Webhook.WebhookEvent
  alias AccrueAdmin.Copy
  alias AccrueAdmin.ListContracts
  alias AccrueAdmin.OwnerScope
  alias AccrueAdmin.Queries.Webhooks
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

    @impl Accrue.Auth
    def step_up_challenge(_user, _action), do: %{kind: :totp, message: "Verify webhook replay"}

    @impl Accrue.Auth
    def verify_step_up(_user, %{"code" => "123456"}, _action), do: :ok
    def verify_step_up(_user, _params, _action), do: {:error, :invalid_code}
  end

  setup do
    prior = Application.get_env(:accrue, :auth_adapter)
    Application.put_env(:accrue, :auth_adapter, AuthAdapter)
    on_exit(fn -> Application.put_env(:accrue, :auth_adapter, prior) end)

    insert_webhook(%{
      processor_event_id: "evt_dead",
      type: "invoice.payment_failed",
      status: :dead,
      livemode: true,
      received_at: ~U[2026-04-15 10:00:00Z]
    })

    insert_webhook(%{
      processor_event_id: "evt_ok",
      type: "invoice.paid",
      status: :succeeded,
      livemode: false,
      received_at: ~U[2026-04-15 09:00:00Z]
    })

    :ok
  end

  test "renders Webhooks through PageHeader with exactly one h1", %{conn: conn} do
    contract = ListContracts.fetch!(:webhooks)
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, contract.route <> "?view=all")

    assert_page_header_contract(html, contract)
    assert html =~ contract.page_header.title
    refute html =~ Copy.webhooks_list_subtitle()
    assert_single_filter_form(html)
  end

  test "webhook identity exposes the full processor event ID through a copy action", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/webhooks?view=all")
    document = Floki.parse_document!(html)
    row = Floki.find(document, "tr[data-row-id]") |> Enum.find(&(Floki.text(&1) =~ "evt_dead"))

    assert Enum.map(
             Floki.find(document, "table:not([aria-hidden]) thead th"),
             &(Floki.text(&1) |> String.trim())
           ) ==
             ["", "Event", "Status", "Endpoint", "Received"]

    assert Floki.find(
             document,
             "thead th input[data-role='toggle-all'][aria-label^='Select visible ']"
           ) != []

    assert Floki.find(row, ".ax-data-table-row-selection input.ax-checkbox-compact") != []
    assert row

    assert length(
             Floki.find(
               row,
               "[data-clipboard-text='evt_dead'][aria-label='Copy Stripe event ID']"
             )
           ) == 1

    card =
      Floki.find(document, ".ax-data-table-card") |> Enum.find(&(Floki.text(&1) =~ "evt_dead"))

    assert card

    assert length(
             Floki.find(
               card,
               "[data-clipboard-text='evt_dead'][aria-label='Copy Stripe event ID']"
             )
           ) == 1

    card_timestamp = Floki.find(card, "[data-time-display]")
    assert length(card_timestamp) == 1
    assert Floki.attribute(hd(card_timestamp), "data-iso") == ["2026-04-15T10:00:00.000000Z"]

    row_timestamp = Floki.find(row, "[data-time-display]")
    assert length(row_timestamp) == 1
    assert Floki.attribute(hd(row_timestamp), "id") != Floki.attribute(hd(card_timestamp), "id")
  end

  test "opens in Live with every status available and keeps Test separate", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, html} = live(conn, "/billing/webhooks")
    document = Floki.parse_document!(html)

    refute html =~ "Webhook summary"
    assert Floki.find(document, "[data-ax-view-nav]") == []
    assert Floki.text(Floki.find(document, "tr[data-row-id]")) =~ "evt_dead"
    refute Floki.text(Floki.find(document, "tr[data-row-id]")) =~ "evt_ok"
    assert Floki.attribute(document, "input[name='livemode']", "value") == ["true", "false"]
    assert Floki.attribute(document, "input[name='livemode'][checked]", "value") == ["true"]
    assert Floki.find(document, "#webhooks-filter-secondary[open]") == []
    assert Floki.find(document, "tr .ax-webhook-endpoint .ax-badge") == []
    assert Floki.find(document, "[data-ax-clear-all]") == []

    [status] = Floki.find(document, "#webhooks-filter-status")
    assert Floki.text(Floki.find(status, "option[value='']")) == "All statuses (1)"

    assert Floki.text(Floki.find(status, "option[value='dead']")) |> String.trim() ==
             "Retries exhausted (1)"

    assert Floki.text(Floki.find(status, "option[value='failed,dead']")) |> String.trim() ==
             "Failed or retries exhausted (1)"

    test_document =
      view
      |> element("[data-role='filter-form']")
      |> render_change(%{"livemode" => "false"})
      |> Floki.parse_document!()

    assert_patch(view, "/billing/webhooks?livemode=false")
    assert Floki.attribute(test_document, "input[name='livemode'][checked]", "value") == ["false"]
    assert Floki.find(test_document, "#webhooks-filter-secondary[open]") != []
    [test_row] = Floki.find(test_document, "tr[data-row-id]")
    assert Floki.text(test_row) =~ "evt_ok"

    assert Floki.text(Floki.find(test_row, ".ax-webhook-endpoint .ax-badge")) |> String.trim() ==
             "Test"

    [detail_href] = Floki.attribute(test_row, "a[aria-label^='View webhook delivery']", "href")
    assert {:ok, _detail, detail_html} = live(conn, detail_href)
    assert detail_html =~ ~s(href="/billing/webhooks?livemode=false")
  end

  test "webhook reset restores the default view and preserves organization scope", %{conn: conn} do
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
               "/billing/webhooks?org=allowed-org&status=failed,dead&type=invoice.payment_failed&livemode=false&phase197_state=loading-skeleton"
             )

    document = Floki.parse_document!(html)
    [reset] = Floki.find(document, "[data-role='filter-form'] [data-role='clear-filters']")
    [reset_href] = Floki.attribute(reset, "href")
    reset_uri = URI.parse(reset_href)
    assert reset_uri.path == "/billing/webhooks"

    assert URI.decode_query(reset_uri.query) == %{"org" => "allowed-org"}

    assert Floki.text(reset) |> String.trim() == "Reset filters"
    assert length(Floki.find(document, "[data-ax-clear-all]")) == 1
  end

  test "custom status, type, and live filters stay selected while zero-count current statuses remain available",
       %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/webhooks?view=all&status=dead&type=invoice.payment_failed&livemode=true"
             )

    document = Floki.parse_document!(html)
    [status] = Floki.find(document, "#webhooks-filter-status")
    [dead] = Floki.find(status, "option[value='dead']")
    assert Floki.attribute(dead, "selected") == [""]
    refute Floki.attribute(dead, "disabled") != []

    assert Floki.attribute(hd(Floki.find(document, "#webhooks-filter-type")), "value") == [
             "invoice.payment_failed"
           ]

    [live_mode] =
      Floki.find(document, "[data-phase191-focus='filter-livemode'] input[value='true']")

    assert Floki.find(
             document,
             "#webhooks-filter-secondary .ax-segmented-flat[aria-label='Mode']"
           ) != []

    assert Floki.attribute(live_mode, "checked") == [""]

    assert Floki.find(document, "[data-ax-filter-chips]") == []
    assert Floki.find(document, "[data-role='filter-form'] [data-role='clear-filters']") != []

    [received] = Floki.find(status, "option[value='received']")
    assert Floki.attribute(received, "disabled") == [""]

    assert {:ok, _view, zero_count_html} =
             live(conn, "/billing/webhooks?view=all&status=received")

    zero_count_document = Floki.parse_document!(zero_count_html)

    [selected_received] =
      Floki.find(zero_count_document, "#webhooks-filter-status option[value='received']")

    assert Floki.attribute(selected_received, "selected") == [""]
    refute Floki.attribute(selected_received, "disabled") != []
  end

  test "raw Webhook filter submissions push and remove transport metadata before URL encoding" do
    socket = %Phoenix.LiveView.Socket{
      assigns: %{table_path: "/billing/webhooks?org=allowed-org"}
    }

    {:noreply, filtered_socket} =
      AccrueAdmin.Live.WebhooksLive.handle_event(
        "data_table_filter",
        %{
          "_target" => ["status"],
          "_csrf_token" => "csrf",
          "_unused_livemode" => ["", "", ""],
          "org" => "allowed-org",
          "view" => "all",
          "status" => "dead",
          "type" => "invoice.payment_failed",
          "livemode" => "true"
        },
        socket
      )

    assert {:live, :patch, %{kind: :push, to: filtered_path}} = filtered_socket.redirected
    filtered_params = filtered_path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

    assert filtered_params == %{
             "org" => "allowed-org",
             "view" => "all",
             "status" => "dead",
             "type" => "invoice.payment_failed",
             "livemode" => "true"
           }

    refute Map.has_key?(filtered_params, "_unused_livemode")
  end

  test "distinguishes webhook populated, first-run-empty, filtered-empty, queue-empty, and loading states",
       %{conn: conn} do
    contract = ListContracts.fetch!(:webhooks)
    {loading_key, loading_value} = ListContracts.loading_fixture()

    populated_conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, populated_html} = live(populated_conn, contract.route <> "?view=all")
    assert_list_state(populated_html, contract, "populated")
    assert populated_html =~ "evt_dead"

    empty_org = Ecto.UUID.generate()

    first_run_conn =
      Phoenix.ConnTest.build_conn()
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: empty_org,
        active_organization_slug: "empty-webhooks",
        admin_organization_ids: [empty_org]
      )

    assert {:ok, _view, first_run_html} =
             live(first_run_conn, contract.route <> "?org=empty-webhooks")

    assert_list_state(first_run_html, contract, "first-run-empty")
    assert first_run_html =~ contract.states.first_run_empty
    assert Floki.find(Floki.parse_fragment!(first_run_html), "[data-ax-clear-all]") == []
    assert first_run_html =~ "View test deliveries"

    filtered_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, filtered_html} =
             live(filtered_conn, contract.route <> "?view=all&type=does-not-exist-zzz")

    assert_list_state(filtered_html, contract, "filtered-empty")
    assert filtered_html =~ contract.states.filtered_empty
    assert filtered_html =~ ~s(data-ax-clear-all)

    queue_org = Ecto.UUID.generate()
    queue_customer = insert_customer(%{owner_type: "Organization", owner_id: queue_org})
    queue_invoice = insert_invoice(queue_customer, %{processor_id: "in_queue_webhook"})

    insert_webhook(%{
      processor_event_id: "evt_queue_succeeded",
      status: :succeeded,
      type: "invoice.paid",
      livemode: true,
      data: %{"object" => %{"id" => queue_invoice.processor_id}},
      raw_body:
        Jason.encode!(%{
          "id" => "evt_queue_succeeded",
          "type" => "invoice.paid",
          "data" => %{"object" => %{"id" => queue_invoice.processor_id}}
        })
    })

    queue_conn =
      Phoenix.ConnTest.build_conn()
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: queue_org,
        active_organization_slug: "queue-webhooks",
        admin_organization_ids: [queue_org]
      )

    assert {:ok, _view, queue_html} =
             live(queue_conn, contract.route <> "?org=queue-webhooks&status=failed,dead")

    assert_list_state(queue_html, contract, "filtered-empty")
    assert queue_html =~ ~s(data-ax-empty-reason="queue")
    assert queue_html =~ contract.states.queue_empty
    refute queue_html =~ contract.states.first_run_empty

    loading_conn =
      Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: "admin")

    assert {:ok, _view, loading_html} =
             live(loading_conn, contract.route <> "?#{loading_key}=#{loading_value}")

    assert_list_state(loading_html, contract, "loading-skeleton")
    assert loading_html =~ ~s(aria-busy="true")
    assert loading_html =~ contract.states.loading
  end

  test "uses one resolved summary for the Webhook queue and omits unresolved or empty counts",
       %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, one_delivery_html} = live(conn, "/billing/webhooks?status=failed,dead")
    assert webhook_result_count_labels(one_delivery_html) == ["Showing 1 webhook delivery"]
    refute one_delivery_html =~ "1 webhook delivery loaded"
    refute one_delivery_html =~ "End of list"

    insert_webhook(%{status: :succeeded, livemode: true})
    assert {:ok, _view, live_deliveries_html} = live(conn, "/billing/webhooks")
    assert webhook_result_count_labels(live_deliveries_html) == ["Showing 2 webhook deliveries"]
    refute live_deliveries_html =~ "2 webhook deliveries loaded"
    refute live_deliveries_html =~ "End of list"

    {loading_key, loading_value} = ListContracts.loading_fixture()

    assert {:ok, _view, loading_html} =
             live(conn, "/billing/webhooks?#{loading_key}=#{loading_value}")

    assert_list_state(loading_html, ListContracts.fetch!(:webhooks), "loading-skeleton")
    assert webhook_result_count_labels(loading_html) == []

    assert {:ok, _view, filtered_empty_html} =
             live(conn, "/billing/webhooks?view=all&type=does-not-exist-zzz")

    assert_list_state(filtered_empty_html, ListContracts.fetch!(:webhooks), "filtered-empty")
    assert webhook_result_count_labels(filtered_empty_html) == []
    assert filtered_empty_html =~ "No webhook deliveries match these filters"
  end

  test "preserves selection-driven replay controls inside the webhooks list", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/webhooks?status=dead")

    assert html =~ ~s(data-role="toggle-all")
    assert html =~ ~s(data-role="toggle-all-mobile")
  end

  test "filters webhook rows and runs a selection-driven retry with plain-language confirm", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    {:ok, view, html} =
      live(conn, "/billing/webhooks?status=dead&type=invoice.payment_failed&livemode=true")

    assert html =~ Copy.webhooks_list_heading()
    refute html =~ Copy.webhooks_list_subtitle()
    assert html =~ ~s(<caption)
    assert html =~ Copy.webhooks_index_table_caption()
    # UX-03: table cells use ax-body like money index DataTable rhythm
    assert html =~ "ax-body"
    refute html =~ "ax-text-12"
    assert html =~ "evt_dead"
    refute html =~ "evt_ok"

    # Plain-language helper line, no jargon, and the old card/jargon is gone.
    refute html =~ "Select failed deliveries to review and replay."
    refute html =~ "DLQ bulk replay"
    refute html =~ "dead-letter slice"
    refute html =~ "Replay filtered DLQ rows"

    # Select the visible dead-lettered row, then open its explicit replay confirmation.
    html = render_click(element(view, "[data-role='toggle-all']"))
    assert html =~ ~s(data-role="bulk-action")
    assert html =~ Copy.webhooks_retry_selected_label()

    render_click(element(view, "[data-role='bulk-action']"))
    # bulk-action notifies the parent via send/2 -> handle_info; render/1 picks it up.
    html = render(view)

    assert html =~ "Replay 1 selected delivery?"
    assert html =~ "Queue acceptance does not mean processing is complete"
    assert html =~ Copy.webhooks_retry_cancel_label()

    html = render_click(element(view, "[data-role='confirm-retry-selected']"))
    assert html =~ Copy.step_up_title()
    html = render_submit(view, "step_up_submit", %{"code" => "123456"})
    assert html =~ "Queued 1 delivery. 0 skipped; 0 denied; 0 failed; 0 unknown."
  end

  test "filtered-to-zero shows the filtered-empty copy, not the truly-empty hero", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    # The org genuinely HAS deliveries (evt_dead + evt_ok from setup); this filter
    # matches no type, so zero rows are the result of filtering — not an empty org.
    {:ok, _view, html} = live(conn, "/billing/webhooks?type=does-not-exist-zzz")

    assert html =~ "No webhook deliveries match these filters"
    refute html =~ "No webhook deliveries for this organization yet"
  end

  test "selection-driven retry records an audit event of the selected ids and count", %{
    conn: conn
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    dead = TestRepo.one!(from(e in WebhookEvent, where: e.processor_event_id == "evt_dead"))

    {:ok, view, _html} = live(conn, "/billing/webhooks?status=dead")

    render_click(
      element(
        view,
        ~s([data-role="card-list"] [data-role="toggle-row"][data-row-id="#{dead.id}"])
      )
    )

    render_click(element(view, "[data-role='bulk-action']"))
    render_click(element(view, "[data-role='confirm-retry-selected']"))
    render_submit(view, "step_up_submit", %{"code" => "123456"})

    event =
      TestRepo.one!(
        from(e in Event,
          where: e.type == "admin.webhook.bulk_replay.completed",
          order_by: [desc: e.inserted_at],
          limit: 1
        )
      )

    assert event.subject_type == "WebhookBatch"
    assert event.subject_id == "selected"
    assert event.data["selected"] == 1
    assert event.data["eligible"] == 1
    assert event.data["attempted"] == 1
    assert event.data["queued"] == 1
    assert event.data["ids"] == [dead.id]
  end

  test "scoped bulk replay counts ignore rows outside the active organization" do
    allowed_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_allowed"})
    denied_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_denied"})

    allowed_invoice = insert_invoice(allowed_customer, %{processor_id: "in_scope_bulk"})
    denied_invoice = insert_invoice(denied_customer, %{processor_id: "out_scope_bulk"})

    insert_webhook(%{
      processor_event_id: "evt_scope_bulk",
      status: :dead,
      type: "invoice.payment_failed",
      data: %{"object" => %{"id" => allowed_invoice.processor_id}},
      raw_body:
        Jason.encode!(%{
          "id" => "evt_scope_bulk",
          "type" => "invoice.payment_failed",
          "data" => %{"object" => %{"id" => allowed_invoice.processor_id}}
        })
    })

    insert_webhook(%{
      processor_event_id: "evt_out_scope_bulk",
      status: :dead,
      type: "invoice.payment_failed",
      data: %{"object" => %{"id" => denied_invoice.processor_id}},
      raw_body:
        Jason.encode!(%{
          "id" => "evt_out_scope_bulk",
          "type" => "invoice.payment_failed",
          "data" => %{"object" => %{"id" => denied_invoice.processor_id}}
        })
    })

    owner_scope = organization_owner_scope("org_allowed")

    assert Webhooks.count(owner_scope, %{
             status: :dead,
             type: "invoice.payment_failed"
           }) ==
             1
  end

  test "blocked bulk replay does not emit replay-success audit events", %{conn: conn} do
    denied_customer = insert_customer(%{owner_type: "Organization", owner_id: "org_denied"})
    denied_invoice = insert_invoice(denied_customer, %{processor_id: "out_scope_bulk_blocked"})

    denied_webhook =
      insert_webhook(%{
        processor_event_id: "evt_out_scope_only",
        status: :dead,
        type: "invoice.payment_failed",
        livemode: true,
        data: %{"object" => %{"id" => denied_invoice.processor_id}},
        raw_body:
          Jason.encode!(%{
            "id" => "evt_out_scope_only",
            "type" => "invoice.payment_failed",
            "data" => %{"object" => %{"id" => denied_invoice.processor_id}}
          })
      })

    conn =
      conn
      |> Phoenix.ConnTest.init_test_session(
        admin_token: "admin",
        active_organization_id: "org_allowed",
        active_organization_slug: "allowed-org",
        admin_organization_ids: ["org_allowed"]
      )

    {:ok, _view, html} =
      live(conn, "/billing/webhooks?status=dead&type=invoice.payment_failed&org=allowed-org")

    # The out-of-scope dead row is filtered out of the org-scoped list entirely, so
    # it is never selectable and never retried — no replay event is emitted for it.
    refute html =~ denied_webhook.id

    refute TestRepo.exists?(
             from(event in Event,
               where:
                 event.type == "admin.webhook.replay.completed" and
                   event.subject_id == ^denied_webhook.id
             )
           )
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

  defp webhook_result_count_labels(html) do
    html
    |> Floki.parse_document!()
    |> Floki.find("[data-ax-result-count]")
    |> Enum.map(&(&1 |> Floki.text() |> String.trim()))
  end

  defp assert_one_h1(html) do
    assert html |> Floki.parse_document!() |> Floki.find("h1") |> length() == 1
  end

  defp insert_webhook(attrs) do
    defaults = %{
      processor: "stripe",
      processor_event_id: "evt_" <> Integer.to_string(System.unique_integer([:positive])),
      type: "invoice.payment_failed",
      livemode: false,
      endpoint: :default,
      status: :received,
      raw_body:
        Jason.encode!(%{
          "id" => "evt_seed",
          "object" => "event",
          "type" => "invoice.payment_failed"
        }),
      received_at: DateTime.utc_now(),
      data: %{"id" => "evt_seed", "object" => "event", "type" => "invoice.payment_failed"}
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

  defp organization_owner_scope(organization_id) do
    %OwnerScope{
      mode: :organization,
      current_admin: %{id: "admin_1", role: :admin},
      organization_id: organization_id,
      organization_slug: "allowed-org",
      platform_admin?: false,
      admin_org_ids: [organization_id],
      active_organization_id: organization_id,
      active_organization_slug: "allowed-org"
    }
  end
end
