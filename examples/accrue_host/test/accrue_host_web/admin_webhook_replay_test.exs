defmodule AccrueHostWeb.AdminWebhookReplayTest do
  use AccrueHost.HostFlowProofCase, async: false

  @moduletag :phase10

  import Ecto.Query
  import Phoenix.LiveViewTest

  alias Accrue.Billing.Customer
  alias Accrue.Billing.Invoice
  alias Accrue.Billing.Subscription
  alias Accrue.Events
  alias Accrue.Events.Event
  alias Accrue.Processor.Fake
  alias Accrue.Webhook.WebhookEvent
  alias AccrueHost.Billing
  alias AccrueHost.Repo

  test "billing admin can inspect customer/subscription, webhook history, and replay a single webhook row",
       %{conn: conn} do
    replay_suffix = Integer.to_string(System.unique_integer([:positive]))
    processor_event_id = "evt_host_replay_" <> replay_suffix
    invoice_id = "in_host_replay_" <> replay_suffix

    admin_user =
      AccrueHost.AccountsFixtures.user_fixture()
      |> Ecto.Changeset.change(billing_admin: true)
      |> Repo.update!()

    organization = AccrueHost.AccountsFixtures.organization_fixture(%{owner: admin_user})

    assert {:ok, %Subscription{} = subscription} =
             Billing.subscribe(organization, "price_basic", trial_end: {:days, 14})

    {:ok, _fake_subscription} =
      Fake.transition(subscription.processor_id, :active, synthesize_webhooks: false)

    customer =
      Repo.one!(
        from(customer in Customer,
          where: customer.owner_type == "Organization" and customer.owner_id == ^organization.id
        )
      )

    subscription =
      Repo.get!(Subscription, subscription.id)
      |> Repo.preload(:subscription_items)

    invoice =
      %Invoice{}
      |> Invoice.force_status_changeset(%{
        customer_id: customer.id,
        subscription_id: subscription.id,
        processor: "fake",
        processor_id: invoice_id,
        status: :open,
        number: "INV-#{replay_suffix}",
        currency: "usd",
        metadata: %{},
        data: %{},
        collection_method: "charge_automatically",
        total_discount_amounts: %{},
        amount_due_minor: 0,
        amount_paid_minor: 0,
        amount_remaining_minor: 0,
        total_minor: 0
      })
      |> Repo.insert!()

    webhook =
      insert_webhook(%{
        processor_event_id: processor_event_id,
        type: "invoice.payment_failed",
        status: :dead,
        raw_body:
          Jason.encode!(%{
            "id" => processor_event_id,
            "type" => "invoice.payment_failed",
            "data" => %{
              "object" => %{
                "id" => invoice.processor_id,
                "object" => "invoice",
                "customer" => customer.processor_id,
                "subscription" => subscription.processor_id
              }
            }
          }),
        data: %{
          "id" => processor_event_id,
          "type" => "invoice.payment_failed",
          "data" => %{
            "object" => %{
              "id" => invoice.processor_id,
              "customer" => customer.processor_id,
              "subscription" => subscription.processor_id
            }
          }
        }
      })

    {:ok, _event} =
      Events.record(%{
        type: "invoice.payment_failed",
        subject_type: "Subscription",
        subject_id: subscription.id,
        actor_type: "webhook",
        actor_id: webhook.processor_event_id,
        caused_by_webhook_event_id: webhook.id
      })

    insert_attempt_job(webhook.id)

    conn =
      conn
      |> log_in_user(admin_user, active_organization_id: organization.id)
      |> Plug.Conn.put_session(:active_organization_slug, organization.slug)
      |> Plug.Conn.put_session(:admin_organization_ids, [organization.id])
      |> fetch_flash()

    assert {:ok, _subscription_view, subscription_html} =
             live(conn, "/admin/subscriptions/#{subscription.id}?org=#{organization.slug}")

    assert subscription_html =~ subscription.id
    assert subscription_html =~ organization.name
    assert subscription_html =~ "price_basic"
    assert subscription_html =~ "active"

    assert {:ok, _webhook_view, webhook_html} =
             live(conn, "/admin/webhooks/#{webhook.id}?org=#{organization.slug}")

    assert webhook_html =~ "Webhook"

    assert {:ok, _events_view, events_html} =
             live(conn, "/admin/events?source_webhook_event_id=#{webhook.id}")

    assert events_html =~ AccrueAdmin.Copy.events_list_heading()
    # The redesigned Events page header carries the title and filter toolbar only;
    # the page-level subtitle was intentionally retired (see accrue_admin
    # events_live_test "renders Events through PageHeader with exactly one h1").
    refute events_html =~ AccrueAdmin.Copy.events_list_subtitle()
    assert length(Regex.scan(~r/<h1[\s>]/, events_html)) == 1

    assert events_html =~
             ~r/<h1[^>]*>\s*#{Regex.escape(AccrueAdmin.Copy.events_list_heading())}\s*<\/h1>/

    assert events_html =~ AccrueAdmin.Copy.billing_event_label("invoice.payment_failed")
    assert events_html =~ AccrueAdmin.Copy.billing_events_table_column_webhook_source()
  end

  test "ambiguous or out-of-scope webhook replay blocks single replay and records a zero-queued bulk outcome",
       %{conn: conn} do
    admin_user =
      AccrueHost.AccountsFixtures.user_fixture()
      |> Ecto.Changeset.change(billing_admin: true)
      |> Repo.update!()

    allowed_org = AccrueHost.AccountsFixtures.organization_fixture(%{owner: admin_user})
    outsider_org = AccrueHost.AccountsFixtures.organization_fixture()

    assert {:ok, %Subscription{} = outsider_subscription} =
             Billing.subscribe(outsider_org, "price_basic", trial_end: {:days, 14})

    outsider_webhook =
      insert_webhook(%{
        processor_event_id: "evt_host_out_scope",
        type: "invoice.payment_failed",
        status: :dead,
        raw_body:
          Jason.encode!(%{
            "id" => "evt_host_out_scope",
            "type" => "invoice.payment_failed",
            "data" => %{"object" => %{"id" => outsider_subscription.processor_id}}
          }),
        data: %{
          "id" => "evt_host_out_scope",
          "type" => "invoice.payment_failed",
          "data" => %{"object" => %{"id" => outsider_subscription.processor_id}}
        }
      })

    ambiguous_webhook =
      insert_webhook(%{
        processor_event_id: "evt_host_ambiguous",
        type: "invoice.payment_failed",
        status: :dead,
        raw_body:
          Jason.encode!(%{
            "id" => "evt_host_ambiguous",
            "type" => "invoice.payment_failed",
            "data" => %{"object" => %{"id" => "in_unknown"}}
          }),
        data: %{
          "id" => "evt_host_ambiguous",
          "type" => "invoice.payment_failed",
          "data" => %{"object" => %{"id" => "in_unknown"}}
        }
      })

    conn =
      conn
      |> log_in_user(admin_user, active_organization_id: allowed_org.id)
      |> Plug.Conn.put_session(:active_organization_slug, allowed_org.slug)
      |> Plug.Conn.put_session(:admin_organization_ids, [allowed_org.id])
      |> fetch_flash()

    assert {:error,
            {:redirect, %{to: "/admin/webhooks?org=" <> _slug, flash: %{"error" => denial_copy}}}} =
             live(conn, "/admin/webhooks/#{outsider_webhook.id}?org=#{allowed_org.slug}")

    assert denial_copy == AccrueAdmin.Copy.Locked.owner_access_denied()

    assert {:ok, _view, ambiguous_html} =
             live(conn, "/admin/webhooks/#{ambiguous_webhook.id}?org=#{allowed_org.slug}")

    assert ambiguous_html =~
             "Ownership couldn&#39;t be verified for this webhook. Replay is unavailable until the linked billing owner is resolved."

    # Layer 1 — list scoping (black-box): the org-scoped filtered list must not
    # surface the outsider/ambiguous rows, so there is no selectable affordance.
    {:ok, bulk_view, bulk_html} =
      live(
        conn,
        "/admin/webhooks?status=dead&type=invoice.payment_failed&org=#{allowed_org.slug}"
      )

    refute bulk_html =~ outsider_webhook.id
    refute bulk_html =~ ambiguous_webhook.id
    assert bulk_html =~ AccrueAdmin.Copy.webhooks_index_filtered_empty_title()
    refute bulk_html =~ ~s(data-role="bulk-action")

    # Layer 2 — retry-handler defense-in-depth: inject the hostile ids directly
    # into the LiveView process (mirroring the DataTable's
    # `send(self(), {:data_table_bulk_action, event, ids})` notification), surface
    # the confirm card, then confirm. scope_selected_ids drops both ids
    # (Webhooks.detail/2 fails owner-scope resolution) → [] → replay_blocked
    # warning, no requeue, no audit.
    send(
      bulk_view.pid,
      {:data_table_bulk_action, "retry_selected", [outsider_webhook.id, ambiguous_webhook.id]}
    )

    _ = render(bulk_view)

    challenge = render_click(element(bulk_view, "[data-role='confirm-retry-selected']"))
    assert challenge =~ "Step-up required"

    blocked_html = render_submit(bulk_view, "step_up_submit", %{"code" => "123456"})

    # The bulk path reports exact skipped/failed counts when every selected id is
    # inaccessible; it must not claim success or leak the foreign webhook id.
    expected_bulk_result =
      AccrueAdmin.Copy.webhooks_retry_result(%{
        queued: 0,
        skipped: 2,
        denied: 0,
        failed: 0,
        unknown: 0
      })
      |> Phoenix.HTML.html_escape()
      |> Phoenix.HTML.safe_to_string()

    assert blocked_html =~ expected_bulk_result

    # The scoped batch gets an outcome audit, but it must record no queued rows,
    # scoped ids, or per-row success outcomes for these inaccessible selections.
    bulk_event =
      Repo.one!(
        from(event in Event,
          where: event.type == "admin.webhook.bulk_replay.completed",
          order_by: [desc: event.inserted_at, desc: event.id],
          limit: 1
        )
      )

    assert bulk_event.data["selected"] == 2
    assert bulk_event.data["eligible"] == 0
    assert bulk_event.data["attempted"] == 0
    assert bulk_event.data["queued"] == 0
    assert bulk_event.data["skipped"] == 2
    assert bulk_event.data["failed"] == 0
    assert bulk_event.data["ids"] == []
    assert bulk_event.data["outcomes"] == []

    assert Repo.aggregate(
             from(event in Event,
               where:
                 event.type == "admin.webhook.replay.completed" and
                   event.subject_id in ^[outsider_webhook.id, ambiguous_webhook.id]
             ),
             :count,
             :id
           ) == 0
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
    |> Repo.insert!()
    |> then(fn webhook ->
      webhook
      |> Ecto.Changeset.change(%{
        status: Map.get(attrs, :status, :received),
        processed_at: Map.get(attrs, :processed_at)
      })
      |> Repo.update!()
    end)
  end

  defp insert_attempt_job(webhook_id) do
    Repo.insert!(%Oban.Job{
      state: "discarded",
      queue: "accrue_webhooks",
      worker: "Accrue.Webhook.DispatchWorker",
      args: %{"webhook_event_id" => webhook_id},
      errors: [%{"attempt" => 3, "error" => "processor timeout"}],
      attempt: 3,
      max_attempts: 25,
      inserted_at: ~U[2026-04-15 10:01:00.000000Z],
      attempted_at: ~U[2026-04-15 10:02:00.000000Z],
      discarded_at: ~U[2026-04-15 10:03:00.000000Z]
    })
  end
end
