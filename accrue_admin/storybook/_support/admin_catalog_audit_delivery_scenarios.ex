if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios do
    @moduledoc "Deterministic event and delivery facts for production-shared Audit stories."

    import Ecto.Query

    alias Accrue.Events.Event
    alias AccrueAdmin.{OwnerScope, ScopedPath, TestRepo}

    @event_collection_id "screen.event.collection"
    @event_detail_id "screen.event.detail"
    @event_flow_id "flow.event-investigation"
    @event_type "admin.audit.delivery_observed"
    @webhook_id "00000000-0000-0000-0000-000000002601"
    @owner_id "storybook-audit-delivery-owner"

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

        {@event_detail_id, "default"} ->
          scenario(
            entry_id,
            state,
            "EventLive.render/1 backed by a deterministic local event record"
          )

        {@event_flow_id, "journey"} ->
          scenario(
            entry_id,
            state,
            "ordered static production compositions; no LiveView events are submitted"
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
        {@event_collection_id, "default"} -> collection_assigns(mount_path, scope)
        {@event_detail_id, "default"} -> detail_assigns(mount_path, scope)
        {@event_flow_id, "journey"} -> %{}
      end
    end

    @doc "Returns the exact webhook identifier paired with the event fixture."
    def webhook_id, do: @webhook_id

    @doc "Returns the organization reference used only by the synthetic fixture."
    def fixture_owner_id, do: @owner_id

    @doc "Event type shared by the deterministic collection and detail fixtures."
    def event_type, do: @event_type

    def owner_scope do
      %OwnerScope{
        mode: :global,
        current_admin: %{id: "storybook-audit-delivery-current-admin", role: :admin},
        organization_id: nil,
        organization_slug: nil,
        organization_display_name: nil,
        platform_admin?: true,
        admin_org_ids: [],
        active_organization_id: nil,
        active_organization_slug: nil
      }
    end

    defp collection_assigns(mount_path, scope) do
      params = %{"view" => "all", "type" => @event_type}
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
        summary: event_summary(scope)
      }
    end

    defp detail_assigns(mount_path, scope) do
      event = event_record!()

      return_path =
        ScopedPath.build(mount_path, "/events", scope, %{"view" => "all", "type" => @event_type})

      return_destination =
        ScopedPath.return_destination(mount_path, return_path, scope, nil, "/events")

      %{
        brand: default_brand(),
        current_path: ScopedPath.build(mount_path, "/events/#{event.id}", scope),
        admin_mount_path: mount_path,
        page_title: "Event",
        theme: "system",
        active_organization_name: nil,
        current_owner_scope: scope,
        event_id: to_string(event.id),
        event: event,
        related_items: [
          %{
            icon: :webhooks,
            label: "Source webhook",
            value: @webhook_id,
            href: ScopedPath.build(mount_path, "/webhooks/#{@webhook_id}", scope)
          }
        ],
        read_unavailable?: false,
        return_destination: return_destination
      }
    end

    defp event_record! do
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

    defp event_summary(scope) do
      base = AccrueAdmin.Queries.Events.scoped_base_query(scope)
      day_ago = DateTime.add(DateTime.utc_now(), -86_400, :second)

      %{
        total_count: TestRepo.aggregate(base, :count, :id),
        webhook_linked_count:
          base
          |> where(
            [event],
            not is_nil(event.caused_by_webhook_event_id) or event.subject_type == "WebhookEvent"
          )
          |> TestRepo.aggregate(:count, :id),
        admin_count:
          base
          |> where([event], event.actor_type == "admin")
          |> TestRepo.aggregate(:count, :id),
        last_day_count:
          base
          |> where([event], event.inserted_at >= ^day_ago)
          |> TestRepo.aggregate(:count, :id),
        unique_subject_types:
          TestRepo.one(
            from(event in base, select: count(fragment("distinct ?", event.subject_type)))
          )
      }
    end

    defp scenario(entry_id, state, proof_lane) do
      %{entry_id: entry_id, state: state, proof_lane: proof_lane}
    end

    defp default_brand do
      %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
    end
  end
end
