defmodule AccrueAdmin.Storybook.Flows.AuditDelivery do
  @moduledoc "Static event investigation compositions backed by the existing production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Copy
  alias AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "event-entry" =>
      {"Find the invoice payment in Audit Events",
       "Start with the invoice-paid filter. Match the event row to the billing record you were asked about before opening it."},
    "event-review" =>
      {"Trace who recorded the payment and when",
       "Check the recorded time and invoice subject. Use the actor and source fields if you need to trace who or what recorded the change."},
    "event-billing-subject" =>
      {"Confirm the paid amount on the invoice",
       "Follow the invoice link on the event and confirm the invoice number, paid status and amount on the billing record."},
    "event-return" =>
      {"Return to the filtered payment events",
       "Go back to the same filtered results to review the next invoice payment event."},
    "webhook-entry" =>
      {"Find the delivery that needs replay",
       "In Needs replay, match the event ID on the row and open the delivery."},
    "webhook-review" =>
      {"Review the failure before replaying",
       "Check the endpoint and last recorded error, then open Activity if you need the attempt history."},
    "webhook-confirmation" =>
      {"Confirm the delivery and endpoint",
       "Confirm the delivery and endpoint before sending it back to the queue. The dialog shows the target and any verification required to proceed."},
    "webhook-outcome" =>
      {"Look for a recorded replay attempt",
       "Read the stored delivery history for a new attempt or an updated result. A request in the queue still needs a delivery attempt."},
    "webhook-uncertainty" =>
      {"If the delivery cannot be loaded",
       "When a fresh read fails, the current delivery status is unknown. Retry the read before deciding whether to request another replay."},
    "webhook-return" =>
      {"Return to the same Needs replay queue",
       "Go back to the same queue to continue reviewing failed deliveries."}
  }

  @flows [
    {:event_investigation, "Event investigation", "flow.event-investigation"},
    {:webhook_recovery, "Webhook recovery", "flow.webhook-recovery"}
  ]

  def function, do: &__MODULE__.render/1

  def variations,
    do:
      Enum.map(@flows, fn {id, label, _entry_id} ->
        %Variation{id: id, description: label}
      end)

  def coverage_rows do
    Enum.flat_map(@flows, fn {_tab, _label, entry_id} ->
      AdminCatalogStory.coverage_rows(entry_id)
    end)
  end

  def render(%{tab: nil} = assigns),
    do: AccrueAdmin.Storybook.FlowStory.render_group(assigns, "audit_delivery")

  def render(assigns) do
    flow_id = resolve_flow(assigns)
    contract = AdminCatalog.entry!(flow_id).flow_contract

    steps =
      Enum.map(contract.steps, fn step ->
        step
        |> AdminCatalogStory.describe_flow_step(@step_copy)
        |> Map.put(:html, render_step(step))
      end)

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        contract: contract,
        intro:
          if(flow_id == "flow.event-investigation",
            do:
              "Trace a recorded invoice payment from Events to the invoice, then go back to the same results.",
            else:
              "Find a failed webhook delivery, check whether it can be replayed, and review its recorded status."
          ),
        steps: steps
      )

    ~H"""
    <AdminCatalogStory.flow_walkthrough
      entry_id={@flow_id}
      title={@contract.title}
      intro={@intro}
      return_label={if(@flow_id == "flow.event-investigation", do: "Return to Events", else: "Open the Needs replay queue")}
      steps={@steps}
      return_context={@contract.return_context}
    />
    """
  end

  defp resolve_flow(%{entry_id: "flow.event-investigation"}), do: "flow.event-investigation"
  defp resolve_flow(%{entry_id: "flow.webhook-recovery"}), do: "flow.webhook-recovery"

  defp resolve_flow(%{tab: tab}) when tab in [:event_investigation, "event_investigation"],
    do: "flow.event-investigation"

  defp resolve_flow(%{tab: tab}) when tab in [:webhook_recovery, "webhook_recovery"],
    do: "flow.webhook-recovery"

  defp resolve_flow(_assigns), do: "flow.event-investigation"

  defp render_step(%{id: "webhook-confirmation", entry_id: entry_id, state: state}) do
    scenario = AdminCatalogAuditDeliveryScenarios.assigns!(entry_id, state)
    delivery = scenario.webhook
    event_id = delivery.processor_event_id || delivery.id

    assigns = %{
      entry_id: entry_id,
      state: state,
      event_id: event_id,
      delivery_id: delivery.id,
      confirmation_copy:
        Copy.webhook_single_replay_confirmation(event_id, owner_scope: "Global admin"),
      story_href: "../pages/audit_delivery?tab=webhook_detail_replay_confirmation"
    }

    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      fn assigns -> render_confirmation_step(assigns) end,
      assigns,
      []
    )
  end

  defp render_step(%{id: "event-billing-subject", entry_id: entry_id, state: state}) do
    assigns =
      AdminCatalogAuditDeliveryScenarios.paid_invoice_assigns!("#event-return")
      |> AdminCatalogStory.scope_preview_assigns("event-billing-subject")

    invoice_html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.InvoiceLive.render/1,
        assigns,
        []
      )
      |> safe_story_links("../pages/audit_delivery?tab=event_invoice_subject")

    AdminCatalogStory.render_page(entry_id, state, invoice_html, compact?: true)
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end

  defp render_step(%{id: step_id, entry_id: entry_id, state: state}) do
    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AdminCatalogStory.render/1,
        %{entry_id: entry_id, state: state, static_flow_step: true, preview_step_id: step_id},
        []
      )

    cond do
      entry_id in ["screen.event.collection", "screen.event.detail"] ->
        return_story_href = if entry_id == "screen.event.detail", do: "#event-return"

        safe_story_links(
          html,
          "../pages/audit_delivery?tab=event_invoice_subject",
          return_story_href
        )

      entry_id in ["screen.webhook.collection", "screen.webhook.detail"] ->
        render_webhook_preview(html, step_id)

      true ->
        html
    end
  end

  defp render_webhook_preview(html, step_id) do
    document = Floki.parse_document!(html)
    ids = Map.new(Floki.attribute(document, "[id]", "id"), &{&1, &1 <> "-" <> step_id})

    document
    |> Floki.traverse_and_update(fn {tag, attrs, children} ->
      attrs = Enum.map(attrs, &scope_webhook_attribute(&1, ids))
      webhook_preview_action(tag, attrs, children, step_id)
    end)
    |> Floki.raw_html()
  end

  defp scope_webhook_attribute({key, value}, ids)
       when key in ~w(id for list form headers aria-controls aria-labelledby aria-describedby aria-details aria-owns aria-activedescendant data-overlay-panel-id) do
    {key, value |> String.split() |> Enum.map_join(" ", &Map.get(ids, &1, &1))}
  end

  defp scope_webhook_attribute({key, "#" <> target}, ids)
       when key in ~w(href phx-target data-focus-trap-fallback data-focus-trap-initial data-focus-trap-return-to),
       do: {key, "#" <> Map.get(ids, target, target)}

  defp scope_webhook_attribute({"name", "admin-time-preference" = name}, ids),
    do: {"name", Map.get(ids, name, name)}

  defp scope_webhook_attribute(attribute, _ids), do: attribute

  defp webhook_preview_action("button", attrs, children, step_id) do
    case List.keyfind(attrs, "data-role", 0) do
      {"data-role", "replay-single"} when step_id == "webhook-review" ->
        attrs = List.keydelete(attrs, "phx-click", 0) |> List.keydelete("type", 0)

        {"a",
         [{"href", "#webhook-confirmation"}, {"data-static-action", "review-replay"} | attrs],
         children}

      {"data-role", "retry-webhook-read"} ->
        {"button", [{"disabled", "disabled"} | List.keydelete(attrs, "phx-click", 0)], children}

      _ ->
        {"button", attrs, children}
    end
  end

  defp webhook_preview_action("a", attrs, children, step_id) do
    case {List.keyfind(attrs, "aria-label", 0), List.keyfind(attrs, "href", 0)} do
      {{"aria-label", "View webhook delivery: " <> _}, {"href", source_href}}
      when step_id in ["webhook-entry", "webhook-return"] ->
        {"a",
         [
           {"data-source-href", source_href}
           | List.keyreplace(attrs, "href", 0, {"href", "#webhook-review"})
         ], children}

      _ ->
        {"a", attrs, children}
    end
  end

  defp webhook_preview_action(tag, attrs, children, _step_id), do: {tag, attrs, children}

  defp safe_story_links(html, invoice_story_href, return_story_href \\ nil) do
    html
    |> Floki.parse_document!()
    |> Floki.traverse_and_update(fn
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

  defp render_confirmation_step(assigns) do
    ~H"""
    <article
      class="ax-card ax-stack-sm"
      data-catalog-entry={@entry_id}
      data-catalog-state={@state}
      data-catalog-tier="Screen"
      data-static-flow-confirmation
    >
      <h3 class="ax-heading-md">{Copy.webhook_replay_drawer_title()}</h3>
      <dl class="ax-description-list">
        <div><dt>Processor event ID</dt><dd><code>{@event_id}</code></dd></div>
        <div><dt>Webhook delivery ID</dt><dd><code>{@delivery_id}</code></dd></div>
      </dl>
      <p class="ax-body">{@confirmation_copy}</p>
      <div class="ax-page-header">
        <button type="button" class="ax-button ax-button-primary" disabled aria-disabled="true" data-static-action="confirm-replay">
          Confirm replay
        </button>
      </div>
      <p class="ax-body-sm" data-static-preview-limit>
        Replay is disabled in this example.
      </p>
      <a href={@story_href} data-static-confirmation-story>
        See the replay confirmation
      </a>
    </article>
    """
  end
end
