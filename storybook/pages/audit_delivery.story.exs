defmodule AccrueAdmin.Storybook.Pages.AuditDelivery do
  @moduledoc "Event and webhook delivery stories rendered through their production LiveViews."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios
  alias PhoenixStorybook.Stories.Variation

  @tabs [
    {:event_collection_default, "Event results", "screen.event.collection", "default"},
    {:payment_audit, "Payment audit log", "screen.event.collection", "payment_audit"},
    {:event_collection_loading, "Event loading", "screen.event.collection", "loading"},
    {:event_collection_empty, "Event filtered empty", "screen.event.collection", "empty"},
    {:event_collection_unavailable, "Event summary unavailable", "screen.event.collection",
     "summary_unavailable"},
    {:event_collection_long_content, "Long event content", "screen.event.collection",
     "long_content"},
    {:event_collection_duplicate_labels, "Duplicate event labels", "screen.event.collection",
     "duplicate_labels"},
    {:event_detail_default, "Event record", "screen.event.detail", "default"},
    {:event_detail_unavailable, "Event unavailable", "screen.event.detail", "unavailable"},
    {:event_detail_subject_unavailable, "Event (invoice destination unavailable)",
     "screen.event.detail", "subject_unavailable"},
    {:event_detail_long_content, "Long event payload", "screen.event.detail", "long_content"},
    {:event_invoice_subject, "Paid invoice linked to event", "screen.invoice.detail", "success"},
    {:webhook_collection_all, "Live deliveries", "screen.webhook.collection", "all"},
    {:webhook_collection_default, "Invoice payment failures", "screen.webhook.collection", "default"},
    {:webhook_collection_loading, "Delivery loading", "screen.webhook.collection", "loading"},
    {:webhook_collection_empty, "Delivery filtered empty", "screen.webhook.collection", "empty"},
    {:webhook_collection_queue_empty, "Needs replay queue empty", "screen.webhook.collection",
     "queue_empty"},
    {:webhook_collection_bulk_review, "Bulk replay review", "screen.webhook.collection",
     "bulk_review"},
    {:webhook_collection_replay_result_unknown, "Replay result unknown",
     "screen.webhook.collection", "replay_result_unknown"},
    {:webhook_collection_long_content, "Long delivery content", "screen.webhook.collection",
     "long_content"},
    {:webhook_collection_duplicate_labels, "Duplicate delivery labels",
     "screen.webhook.collection", "duplicate_labels"},
    {:webhook_detail_default, "Replayable delivery", "screen.webhook.detail", "default"},
    {:webhook_detail_replay_confirmation, "Replay confirmation", "screen.webhook.detail",
     "replay_confirmation"},
    {:webhook_detail_replay_verification, "Replay identity verification", "screen.webhook.detail",
     "replay_verification"},
    {:webhook_detail_replay_queued, "Replay queued", "screen.webhook.detail", "replay_queued"},
    {:webhook_detail_non_replayable, "Non-replayable delivery", "screen.webhook.detail",
     "non_replayable"},
    {:webhook_detail_unavailable, "Delivery unavailable", "screen.webhook.detail", "unavailable"},
    {:webhook_detail_ambiguous, "Owner scope ambiguous", "screen.webhook.detail", "ambiguous"},
    {:webhook_detail_activity_empty, "Empty delivery activity", "screen.webhook.detail",
     "activity_empty"},
    {:webhook_detail_raw_payload, "Stored raw payload", "screen.webhook.detail", "raw_payload"},
    {:webhook_detail_long_content, "Long delivery payload", "screen.webhook.detail",
     "long_content"}
  ]

  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@tabs, fn {id, label, _entry_id, _state} -> {id, label, nil} end)

  def variations do
    Enum.map(@tabs, fn {id, label, entry_id, state} ->
      %Variation{
        id: id,
        description: label,
        attributes: %{entry_id: entry_id, state: state}
      }
    end)
  end

  def coverage_rows do
    [
      "screen.event.collection",
      "screen.event.detail",
      "screen.webhook.collection",
      "screen.webhook.detail"
    ]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  def render(%{entry_id: "screen.event.collection", state: "payment_audit"}),
    do: render(%{tab: :payment_audit})

  def render(%{entry_id: entry_id, state: state}) do
    AdminCatalogStory.render(%{entry_id: entry_id, state: to_string(state)})
  end

  def render(%{tab: tab}) when tab in [:payment_audit, "payment_audit"] do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AccrueAdmin.Live.EventsLive.render/1,
      AdminCatalogAuditDeliveryScenarios.payment_audit_assigns!(),
      []
    )
    |> safe_story_links(
      AdminCatalogAuditDeliveryScenarios.paid_invoice_story_href(),
      nil,
      "../pages/payments/payment_detail"
    )
    |> Phoenix.HTML.raw()
  end

  def render(assigns) do
    tab = Map.get(assigns, :tab, :event_collection_default)

    case Enum.find(@tabs, &(elem(&1, 0) == tab or to_string(elem(&1, 0)) == to_string(tab))) do
      {tab_id, _label, entry_id, state} ->
        if entry_id in ["screen.event.collection", "screen.event.detail"] do
          render_static_event_screen(entry_id, state)
        else
          if tab_id == :event_invoice_subject do
            render_paid_invoice_subject()
          else
            AdminCatalogStory.render(%{entry_id: entry_id, state: state})
          end
        end

      nil ->
        raise ArgumentError, "unsupported audit-delivery screen tab: #{inspect(tab)}"
    end
  end

  defp render_static_event_screen(entry_id, state) do
    html =
      AdminCatalogStory.render(%{entry_id: entry_id, state: state})
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()

    html
    |> safe_story_links(
      AdminCatalogAuditDeliveryScenarios.paid_invoice_story_href(),
      "../pages/audit_delivery?tab=event_collection_default"
    )
    |> Phoenix.HTML.raw()
  end

  defp render_paid_invoice_subject do
    assigns =
      AdminCatalogAuditDeliveryScenarios.paid_invoice_assigns!(
        "../flows/audit_delivery?tab=event_investigation#event-return"
      )

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.InvoiceLive.render/1,
        assigns,
        []
      )
      |> safe_story_links("../flows/audit_delivery?tab=event_investigation#event-return")

    AdminCatalogStory.render_page("screen.invoice.detail", "success", html)
  end

  defp safe_story_links(html, invoice_story_href, return_story_href \\ nil, payment_href \\ nil) do
    html
    |> Floki.parse_document!()
    |> Floki.traverse_and_update(fn
      {"button", attrs, children} = node ->
        if List.keyfind(attrs, "data-role", 0) == {"data-role", "retry-event-read"} do
          attrs =
            attrs
            |> Enum.reject(fn {key, _value} -> key == "phx-click" end)
            |> List.keystore("disabled", 0, {"disabled", "disabled"})
            |> List.keystore("data-static-action", 0, {"data-static-action", "event-retry-read"})

          {"button", attrs,
           children ++
             [{"span", [{"class", "ax-sr-only"}], [" Static example; no request is sent."]}]}
        else
          node
        end

      {"div", attrs, children} = node ->
        if List.keyfind(attrs, "data-role", 0) == {"data-role", "event-unavailable"} do
          {"div", attrs,
           children ++
             [
               {"p", [{"class", "ax-caption"}],
                [
                  "Static preview; no request is sent. Open the mounted Admin to retry this read; until it succeeds, the event and related evidence remain unknown."
                ]}
             ]}
        else
          node
        end

      {"a", attrs, children} = node ->
        href =
          case List.keyfind(attrs, "href", 0) do
            {"href", value} -> value
            _ -> nil
          end

        label = node |> Floki.text() |> String.trim()

        cond do
          label == "Invoice events" and is_binary(href) and
              String.starts_with?(href, "/billing/events") ->
            attrs =
              attrs
              |> List.keystore("data-source-href", 0, {"data-source-href", href})
              |> List.keystore(
                "data-static-action",
                0,
                {"data-static-action", "invoice-events-handoff"}
              )
              |> List.keystore(
                "href",
                0,
                {"href", "../pages/audit_delivery?tab=event_collection_default"}
              )

            {"a", attrs, children}

          String.ends_with?(label, "View invoice") and is_binary(href) and
              String.starts_with?(href, "/billing/invoices/") ->
            attrs =
              attrs
              |> List.keystore("data-source-href", 0, {"data-source-href", href})
              |> List.keystore("data-static-action", 0, {"data-static-action", "subject-handoff"})
              |> List.keystore("href", 0, {"href", invoice_story_href})

            {"a", attrs, children}

          payment_href && String.ends_with?(label, "View payment") && is_binary(href) &&
              String.starts_with?(href, "/billing/payments/") ->
            {"a", List.keystore(attrs, "href", 0, {"href", payment_href}), children}

          label == "Return to Events" and is_binary(href) ->
            source_href =
              if is_binary(return_story_href) do
                href
              else
                AdminCatalogAuditDeliveryScenarios.event_return_path()
              end

            attrs =
              attrs
              |> List.keystore(
                "data-source-href",
                0,
                {"data-source-href", source_href}
              )
              |> List.keystore("data-static-action", 0, {"data-static-action", "event-return"})
              |> maybe_rewrite_return_href(return_story_href)

            {"a", attrs, children}

          true ->
            node
        end

      node ->
        node
    end)
    |> Floki.raw_html()
  end

  defp maybe_rewrite_return_href(attrs, return_story_href) when is_binary(return_story_href),
    do: List.keystore(attrs, "href", 0, {"href", return_story_href})

  defp maybe_rewrite_return_href(attrs, _return_story_href), do: attrs
end
