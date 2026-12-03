if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios do
    @moduledoc "Deterministic event and delivery facts for production-shared Audit stories."

    import Ecto.Query

    alias Accrue.Billing.Invoice
    alias Accrue.Events.Event
    alias AccrueAdmin.{Copy, OwnerScope, ScopedPath, TestRepo}
    alias AccrueAdmin.Live.WebhooksLive
    alias AccrueAdmin.Queries.{Events, Webhooks}
    alias AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios
    alias AccrueAdmin.Storybook.PaymentPageScenarios

    @event_collection_id "screen.event.collection"
    @event_detail_id "screen.event.detail"
    @event_flow_id "flow.event-investigation"
    @event_type "admin.audit.delivery_observed"
    @paid_invoice_event_type "invoice.paid"
    @paid_invoice_id PaymentPageScenarios.invoice_id()
    @paid_invoice_story_href "../pages/audit_delivery?tab=event_invoice_subject"
    @webhook_id "9dfd4730-3b71-4c8f-8454-3a2214c1e2e4"
    @webhook_succeeded_id "a4f66a77-68ec-4348-910e-a6949254f032"
    @webhook_finalized_id "dceb28d3-9630-4d94-8ebc-0933fc2d5123"
    @webhook_long_id "a82e1c73-6330-41a9-b274-cd3a93f4541c"
    @webhook_duplicate_a_id "ab2e0dec-6b89-49eb-a4d4-45ac2bea290c"
    @webhook_duplicate_b_id "b6e71778-c6a0-40f9-b7e3-673d33daf0ae"
    @webhook_long_type "invoice.finalization_failed"
    @webhook_duplicate_type "invoice.payment_action_required"
    @webhook_collection_id "screen.webhook.collection"
    @webhook_detail_id "screen.webhook.detail"
    @webhook_flow_id "flow.webhook-recovery"
    @event_long_type "admin.audit.delivery_observed.顧客🧾" <> String.duplicate("契約🧾", 8)
    @owner_id "4472027c-6022-476b-b41d-3d79a994578f"

    defmodule OrdinaryWebhooks do
      @moduledoc false
      @behaviour AccrueAdmin.Queries.Behaviour

      alias AccrueAdmin.Queries.Webhooks
      alias AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios

      @impl true
      defdelegate decode_filter(params), to: Webhooks

      @impl true
      defdelegate encode_filter(filter), to: Webhooks

      @impl true
      def list(opts), do: Webhooks.list(with_ordinary_filter(opts))

      @impl true
      def count_newer_than(opts), do: Webhooks.count_newer_than(with_ordinary_filter(opts))

      def distinct_types(scope, filter), do: Webhooks.distinct_types(scope, ordinary_filter(filter))
      def status_counts(scope, filter), do: Webhooks.status_counts(scope, ordinary_filter(filter))

      defp with_ordinary_filter(opts),
        do: Keyword.update(opts, :filter, ordinary_filter(%{}), &ordinary_filter/1)

      defp ordinary_filter(filter) do
        Map.put(filter, :exclude_ids, AdminCatalogAuditDeliveryScenarios.stress_webhook_ids())
      end
    end

    defmodule OrdinaryEvents do
      @moduledoc false
      @behaviour AccrueAdmin.Queries.Behaviour

      alias AccrueAdmin.Queries.Events
      alias AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios

      @impl true
      defdelegate decode_filter(params), to: Events

      @impl true
      defdelegate encode_filter(filter), to: Events

      @impl true
      def list(opts), do: Events.list(with_ordinary_filter(opts))

      @impl true
      def count_newer_than(opts), do: Events.count_newer_than(with_ordinary_filter(opts))

      def scoped_base_query(scope), do: Events.scoped_base_query(scope, ordinary_filter(%{}))

      defp with_ordinary_filter(opts),
        do: Keyword.update(opts, :filter, ordinary_filter(%{}), &ordinary_filter/1)

      defp ordinary_filter(filter),
        do:
          Map.put(
            filter,
            :exclude_webhook_delivery_ids,
            AdminCatalogAuditDeliveryScenarios.stress_webhook_ids()
          )
    end

    @doc "Validates one catalog entry and state without granting authority or triggering effects."
    def attributes(entry_id, state) when is_binary(entry_id) do
      state = to_string(state)

      case {entry_id, state} do
        {@event_collection_id, "default"} ->
          scenario(
            entry_id,
            state,
            "EventsLive.render/1 backed by a deterministic local event record"
          )

        {@event_collection_id, state}
        when state in [
               "browse",
               "loading",
               "empty",
               "summary_unavailable",
               "long_content",
               "duplicate_labels"
             ] ->
          scenario(
            entry_id,
            state,
            "EventsLive.render/1 with a source-supported state assign and deterministic local rows"
          )

        {@event_detail_id, "default"} ->
          scenario(
            entry_id,
            state,
            "EventLive.render/1 backed by a deterministic local event record"
          )

        {@event_detail_id, state}
        when state in ["unavailable", "long_content", "subject_unavailable"] ->
          scenario(
            entry_id,
            state,
            "EventLive.render/1 with a source-supported read state and deterministic local record"
          )

        {@webhook_collection_id, state}
        when state in [
               "all",
               "browse",
               "default",
               "loading",
               "empty",
               "queue_empty",
               "bulk_review",
               "replay_result_unknown",
               "long_content",
               "duplicate_labels"
             ] ->
          scenario(
            entry_id,
            state,
            "WebhooksLive.render/1 with deterministic local delivery rows and static, non-submitted action assigns"
          )

        {@webhook_detail_id, state}
        when state in [
               "default",
               "replay_confirmation",
               "replay_verification",
               "replay_queued",
               "non_replayable",
               "unavailable",
               "ambiguous",
               "activity_empty",
               "raw_payload",
               "long_content"
             ] ->
          scenario(
            entry_id,
            state,
            "WebhookLive.render/1 with a deterministic local record and no submitted events"
          )

        {@event_flow_id, "journey"} ->
          scenario(
            entry_id,
            state,
            "ordered static production compositions; no LiveView events are submitted"
          )

        {@webhook_flow_id, "journey"} ->
          scenario(
            entry_id,
            state,
            "ordered static production compositions; replay, step-up, and provider events are not submitted"
          )

        _ ->
          raise ArgumentError,
                "unsupported audit-delivery catalog state #{inspect({entry_id, state})}"
      end
    end

    @doc "Builds deterministic assigns for the existing event production renderers."
    def assigns!(entry_id, state) when is_binary(entry_id) do
      _scenario = attributes(entry_id, state)
      mount_path = "/billing"
      scope = owner_scope()

      case {entry_id, to_string(state)} do
        {@event_collection_id, state} -> event_collection_assigns(state, mount_path, scope)
        {@event_detail_id, state} -> event_detail_assigns(state, mount_path, scope)
        {@webhook_collection_id, state} -> webhook_collection_assigns(state, mount_path, scope)
        {@webhook_detail_id, state} -> webhook_detail_assigns(state, mount_path, scope)
        {@event_flow_id, "journey"} -> %{}
        {@webhook_flow_id, "journey"} -> %{}
      end
    end

    @doc "Returns the exact webhook identifier paired with the event fixture."
    def webhook_id, do: @webhook_id

    def payment_audit_assigns! do
      charge = AccrueAdmin.Storybook.PaymentPageScenarios.payment_fixture()
      scope = AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios.owner_scope()
      params = %{"view" => "all", "subject_type" => "Charge", "subject_id" => charge.id}
      path = ScopedPath.build("/billing", "/events", scope, params)

      event_collection_assigns("default", "/billing", scope)
      |> Map.merge(%{
        current_path: path,
        table_path: path,
        params: params,
        active_organization_name: scope.organization_display_name,
        storybook_static_preview?: true
      })
    end

    @doc "Builds the canonical paid invoice using the existing static InvoiceLive assigns shape."
    def paid_invoice_assigns!(
          return_path \\ "../flows/audit_delivery?tab=event_investigation#event-return"
        ) do
      scope = owner_scope()
      mount_path = "/billing"

      invoice =
        TestRepo.get!(Invoice, @paid_invoice_id)
        |> TestRepo.preload([:customer, :items])

      origin = event_return_path(mount_path, scope)

      assigns =
        AdminCatalogBillingRecordsScenarios.assigns!("screen.invoice.detail", "success")

      Map.merge(assigns, %{
        brand: default_brand(),
        current_path: ScopedPath.build(mount_path, "/invoices/#{invoice.id}", scope),
        active_organization_name: nil,
        current_owner_scope: scope,
        current_admin: scope.current_admin,
        invoice: invoice,
        customer: invoice.customer,
        line_items: invoice.items,
        new_item_form:
          Phoenix.Component.to_form(%{
            "description" => "",
            "amount_minor" => "",
            "currency" => invoice.currency
          }),
        events: [],
        generated_pdf_filename: nil,
        generated_pdf_href: nil,
        drawer_action_type: nil,
        pending_action: nil,
        pending_remove_item: nil,
        related_items: paid_invoice_related_items(invoice, mount_path, scope, origin),
        return_label: "Return to Events",
        return_path: return_path,
        source_return_path: origin,
        step_up_challenge: nil,
        step_up_error: nil,
        step_up_pending: false,
        flashes: [],
        timeline_events: [],
        timeline_events_loaded?: false,
        storybook_static_preview?: true
      })
    end

    @doc "The canonical filtered event return path for the paid invoice scenario."
    def event_return_path(mount_path \\ "/billing", scope \\ owner_scope()) do
      ScopedPath.build(mount_path, "/events", scope, %{
        "view" => "all",
        "type" => @paid_invoice_event_type,
        "subject_type" => "Invoice"
      })
    end

    @doc "Safe local story destination for the canonical paid invoice handoff."
    def paid_invoice_story_href, do: @paid_invoice_story_href

    @doc "Returns deterministic webhook fixture identifiers used only by Storybook tests."
    def webhook_fixture_ids do
      %{
        default: @webhook_id,
        succeeded: @webhook_succeeded_id,
        finalized: @webhook_finalized_id,
        long: @webhook_long_id,
        duplicate_a: @webhook_duplicate_a_id,
        duplicate_b: @webhook_duplicate_b_id
      }
    end

    @doc false
    def stress_webhook_ids, do: [@webhook_long_id, @webhook_duplicate_a_id, @webhook_duplicate_b_id]

    @doc "Returns the organization reference used only by the synthetic fixture."
    def fixture_owner_id, do: @owner_id

    @doc "Event type shared by the deterministic collection and detail fixtures."
    def event_type, do: @event_type

    @doc "Long Unicode event type reserved for escaped-content coverage."
    def long_event_type, do: @event_long_type

    @doc "Full-length Stripe event ID used for narrow screen review."
    def long_processor_event_id, do: "evt_1Qv6TZk7Rx4Mn2KpJ9Nc5BaX"

    @doc "Shared event ID for deliveries to different endpoints."
    def duplicate_processor_event_id, do: "evt_1Qw2XpK7Rm3Bn9Lc"

    @doc "Event type reserved for the named long-content webhook fixture."
    def long_webhook_type, do: @webhook_long_type

    @doc "Event type reserved for the named duplicate-label webhook fixtures."
    def duplicate_webhook_type, do: @webhook_duplicate_type

    def owner_scope do
      %OwnerScope{
        mode: :global,
        current_admin: %{id: "36f3d8b6-ebf2-4202-b0f9-9286585da26d", role: :admin},
        organization_id: nil,
        organization_slug: nil,
        organization_display_name: nil,
        platform_admin?: true,
        admin_org_ids: [],
        active_organization_id: nil,
        active_organization_slug: nil
      }
    end

    defp event_collection_assigns(state, mount_path, scope) do
      query = if state in ["long_content", "duplicate_labels"], do: Events, else: OrdinaryEvents

      params =
        case state do
          "browse" ->
            %{}

          "loading" ->
            %{"view" => "all", "type" => @event_type, "phase197_state" => "loading-skeleton"}

          "empty" ->
            %{"view" => "all", "type" => "no-such-storybook-event-type"}

          "long_content" ->
            %{"view" => "all", "type" => @event_long_type}

          "duplicate_labels" ->
            %{"view" => "all", "type" => @event_type}

          _ ->
            %{
              "view" => "all",
              "type" => @paid_invoice_event_type,
              "subject_type" => "Invoice"
            }
        end

      path = ScopedPath.build(mount_path, "/events", scope, params)

      %{
        brand: default_brand(),
        current_path: path,
        admin_mount_path: mount_path,
        page_title: AccrueAdmin.Copy.billing_events_page_title(),
        theme: "system",
        active_organization_name: nil,
        current_owner_scope: scope,
        params: params,
        table_path: path,
        storybook_query_module: query,
        summary: if(state == "summary_unavailable", do: :unavailable, else: event_summary(scope, query))
      }
    end

    defp event_detail_assigns(state, mount_path, scope) do
      event = if state == "unavailable", do: nil, else: event_record!(state)
      requested_id = if event, do: to_string(event.id), else: "unavailable-storybook-event"

      return_path = event_return_path(mount_path, scope)

      return_destination =
        ScopedPath.return_destination(mount_path, return_path, scope, nil, "/events")

      %{
        brand: default_brand(),
        current_path: ScopedPath.build(mount_path, "/events/#{requested_id}", scope),
        admin_mount_path: mount_path,
        page_title: "Event",
        theme: "system",
        active_organization_name: nil,
        current_owner_scope: scope,
        event_id: requested_id,
        event: event,
        related_items: event_detail_related_items(state, event, mount_path, scope, return_path),
        read_unavailable?: state == "unavailable",
        return_destination: return_destination
      }
    end

    defp event_detail_related_items(
           "subject_unavailable",
           _event,
           _mount_path,
           _scope,
           _return_path
         ),
         do: []

    defp event_detail_related_items(_state, nil, _mount_path, _scope, _return_path), do: []

    defp event_detail_related_items(_state, event, mount_path, scope, return_path) do
      subject_item =
        if event.subject_type == "Invoice" and event.subject_id == @paid_invoice_id do
          [
            %{
              icon: :invoices,
              label: "Invoice",
              value: event.subject_id,
              href:
                ScopedPath.build(mount_path, "/invoices/#{event.subject_id}", scope, %{
                  "return_to" => return_path
                }),
              source_href:
                ScopedPath.build(mount_path, "/invoices/#{event.subject_id}", scope, %{
                  "return_to" => return_path
                }),
              action_label: "View invoice",
              emphasis: :primary
            }
          ]
        else
          []
        end

      webhook_item =
        if event.caused_by_webhook_event_id == @webhook_id do
          [
            %{
              icon: :webhooks,
              label: "Source webhook",
              value: @webhook_id,
              href: ScopedPath.build(mount_path, "/webhooks/#{@webhook_id}", scope)
            }
          ]
        else
          []
        end

      subject_item ++ webhook_item
    end

    defp webhook_collection_assigns(state, mount_path, scope) do
      params = state |> webhook_params() |> WebhooksLive.collection_params()
      filters = Webhooks.decode_filter(params)
      query = if state in ["long_content", "duplicate_labels"], do: Webhooks, else: OrdinaryWebhooks

      path =
        ScopedPath.build(
          mount_path,
          "/webhooks",
          scope,
          Map.drop(params, ["view", "phase197_state"])
        )

      ids = webhook_fixture_ids()

      %{
        brand: default_brand(),
        current_path: path,
        admin_mount_path: mount_path,
        page_title: "Webhooks",
        theme: "system",
        active_organization_name: nil,
        current_owner_scope: scope,
        params: params,
        table_path: path,
        storybook_query_module: query,
        storybook_event_types: query.distinct_types(scope, Map.take(filters, [:livemode])),
        status_counts: query.status_counts(scope, filters),
        flashes: [],
        bulk_replay_result:
          if(state == "replay_result_unknown",
            do: [
              %{
                selected_id: ids.default,
                outcome: AccrueAdmin.Copy.webhooks_retry_outcome(:unknown),
                href: ScopedPath.build(mount_path, "/webhooks/#{ids.default}", scope),
                next_step: AccrueAdmin.Copy.webhooks_retry_unknown_next_step()
              }
            ],
            else: nil
          ),
        pending_bulk_replay:
          if(state == "bulk_review",
            do: %{
              ids: [ids.default],
              count: 1,
              rows: [%{selected_id: ids.default, status: :dead, row: %{status: :dead}}],
              scope_key: :static_story_scope,
              scope_label: "Global Admin scope (synthetic)",
              eligible_count: 1,
              actor_id: "static-story-admin"
            },
            else: nil
          ),
        step_up_pending: false,
        step_up_challenge: nil,
        step_up_error: nil
      }
    end

    defp webhook_detail_assigns(state, mount_path, scope) do
      ids = webhook_fixture_ids()
    verifying? = state == "replay_verification"

      selected_id =
        case state do
          state when state in ["non_replayable", "activity_empty"] -> ids.succeeded
          "long_content" -> ids.long
          "duplicate_labels" -> ids.duplicate_a
          _ -> ids.default
        end

      webhook =
        cond do
          state in ["unavailable", "ambiguous"] ->
            nil

          state == "replay_queued" ->
            %{TestRepo.get!(Accrue.Webhook.WebhookEvent, selected_id) | status: :received}

          true ->
            TestRepo.get!(Accrue.Webhook.WebhookEvent, selected_id)
        end

      derived_events = if webhook, do: derived_events(webhook.id), else: []
      return_params = %{"status" => "failed,dead", "type" => "invoice.payment_failed"}
      return_path = ScopedPath.build(mount_path, "/webhooks", scope, return_params)

      return_destination =
        ScopedPath.return_destination(mount_path, return_path, scope, nil, "/webhooks")

      %{
        brand: default_brand(),
        current_path: ScopedPath.build(mount_path, "/webhooks/#{selected_id}", scope),
        admin_mount_path: mount_path,
        page_title: "Webhook",
        theme: "system",
        active_organization_name: nil,
        current_owner_scope: scope,
        requested_webhook_id: selected_id,
        webhook: webhook,
        return_destination: return_destination,
        attempt_history: webhook_attempts(state),
        derived_events: derived_events,
        flashes:
          if(state == "replay_queued",
            do: [Copy.webhook_replay_queued_notice()],
            else: []
          ),
        drawer_action_type: if(state == "replay_confirmation", do: "replay", else: nil),
        pending_replay:
          if(state == "replay_confirmation", do: %{webhook_id: selected_id}, else: nil),
        step_up_pending: verifying?,
        step_up_challenge: if(verifying?, do: %{kind: :totp}),
        step_up_error: nil,
        replay_verification_preview:
          if(verifying?,
            do: %{
              fragment: "#webhook-verification",
              return_to: "#webhook-confirmation",
              next: "#webhook-outcome",
              code: "123456"
            }
          ),
        detail_unavailable?: state == "unavailable",
        replay_state:
          cond do
            state == "unavailable" -> :unavailable
            state == "ambiguous" -> {:ambiguous, %{webhook_id: selected_id, owner_matches: []}}
            webhook.status in [:failed, :dead] -> :allowed
            true -> {:blocked, webhook.status}
          end
      }
    end

    defp webhook_attempts("replay_queued") do
      webhook_attempts("default") ++
        [
          %Oban.Job{
            id: 1043,
            state: "available",
            attempt: 0,
            max_attempts: 25,
            inserted_at: ~U[2026-04-28 10:28:00Z]
          }
        ]
    end

    defp webhook_attempts(state) when state in ["default", "replay_confirmation"] do
      [
        %Oban.Job{
          id: 1042,
          state: "discarded",
          attempt: 25,
          max_attempts: 25,
          inserted_at: ~U[2026-04-15 10:00:03Z],
          attempted_at: ~U[2026-04-28 10:21:00Z],
          discarded_at: ~U[2026-04-28 10:21:30Z],
          errors: [%{"error" => "Connection timed out while processing the event"}]
        }
      ]
    end

    defp webhook_attempts(_state), do: []

    defp webhook_params("all"), do: %{}

    defp webhook_params(state) do
      case state do
        "loading" ->
          %{
            "status" => "failed,dead",
            "type" => "invoice.payment_failed",
            "phase197_state" => "loading-skeleton"
          }

        "empty" ->
          %{"view" => "all", "type" => "no-such-storybook-webhook-type"}

        "queue_empty" ->
          %{"status" => "failed,dead", "type" => "no-such-storybook-webhook-type"}

        state when state in ["default", "bulk_review", "replay_result_unknown"] ->
          %{"status" => "failed,dead", "type" => "invoice.payment_failed"}

        "long_content" ->
          %{"livemode" => "false", "type" => @webhook_long_type}

        "duplicate_labels" ->
          %{"livemode" => "false", "type" => @webhook_duplicate_type}

        "browse" ->
          %{"status" => "failed,dead", "livemode" => "true"}

        _ ->
          %{"status" => "failed,dead"}
      end
    end

    defp derived_events(webhook_id) do
      TestRepo.all(
        from(event in Event,
          where: event.caused_by_webhook_event_id == ^webhook_id,
          order_by: [asc: event.inserted_at, asc: event.id]
        )
      )
    end

    defp event_record!("long_content") do
      TestRepo.one!(
        from(event in Event,
          where: event.type == ^@event_long_type,
          order_by: [asc: event.id],
          limit: 1
        )
      )
    end

    defp event_record!("subject_unavailable"), do: paid_invoice_event!()

    defp event_record!("default"), do: paid_invoice_event!()

    defp event_record!("unavailable"), do: nil

    defp event_record!(_state) do
      TestRepo.one!(
        from(event in Event,
          where:
            event.type == ^@event_type and
              event.caused_by_webhook_event_id == ^@webhook_id,
          order_by: [asc: event.id],
          limit: 1
        )
      )
    end

    defp paid_invoice_event! do
      TestRepo.one!(
        from(event in Event,
          where:
            event.type == ^@paid_invoice_event_type and
              event.subject_type == "Invoice" and event.subject_id == ^@paid_invoice_id,
          order_by: [asc: event.id],
          limit: 1
        )
      )
    end

    defp paid_invoice_related_items(invoice, mount_path, scope, return_path) do
      [
        %{
          icon: :users,
          label: "Customer",
          value: invoice.customer.name,
          href:
            ScopedPath.build(mount_path, "/customers/#{invoice.customer_id}", scope, %{
              "return_to" => return_path
            })
        },
        %{
          icon: :payments,
          label: "Payments for this customer",
          href:
            ScopedPath.build(mount_path, "/payments", scope, %{
              "customer_id" => invoice.customer_id,
              "return_to" => return_path
            })
        },
        %{
          icon: :events,
          label: "Invoice events",
          href:
            ScopedPath.build(mount_path, "/events", scope, %{
              "subject_type" => "Invoice",
              "subject_id" => invoice.id
            })
        }
      ]
    end

    defp event_summary(scope, query) do
      base = query.scoped_base_query(scope)

      %{
        total_count: TestRepo.aggregate(base, :count, :id),
        admin_count:
          base
          |> where([event], event.actor_type == "admin")
          |> TestRepo.aggregate(:count, :id)
      }
    end

    defp scenario(entry_id, state, proof_lane) do
      %{entry_id: entry_id, state: state, proof_lane: proof_lane}
    end

    defp default_brand do
      AccrueAdmin.Storybook.PreviewBrand.brand()
    end
  end
end
