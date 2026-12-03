defmodule AccrueAdmin.Storybook.Flows.ActivityDevelopment do
  @moduledoc "Follow a recorded payment from Recent activity to its invoice and back."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
  alias AccrueAdmin.Queries.Events
  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.Live.DashboardLive
  alias AccrueAdmin.Live.EventLive
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias AccrueAdmin.Live.InvoiceLive
  alias AccrueAdmin.TestRepo
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "activity-overview" =>
      {"Find the October invoice payment",
       "Match INV-2026-1048 and its recorded date to Riverside Dental’s October invoice. The earlier Invoice finalized event is context; open Invoice paid to follow this investigation."},
    "event-detail" =>
      {"Find the invoice linked to the event",
       "Use the invoice link on the event to open the bill associated with this payment."},
    "activity-event-unavailable" =>
      {"If the event cannot be loaded",
       "The event read failed, so the invoice and payment status are still unknown. Retry the read or go back to the same Recent activity list."},
    "activity-invoice" =>
      {"Confirm the invoice was paid",
       "Match the invoice number and customer, then check the amount paid and the remaining balance before replying to Riverside Dental."},
    "activity-return" =>
      {"Return to Riverside Dental’s activity",
       "Use Back to Recent activity to pick up the investigation with Riverside Dental still selected."}
  }

  @activity_flow_id "flow.activity-development-review"
  @activity_dashboard_id "screen.activity-development.dashboard"
  @event_detail_id "screen.event.detail"
  @invoice_detail_id "screen.invoice.detail"

  def function, do: &__MODULE__.render/1

  def variations do
    [
      %Variation{
        id: :activity_development_review,
        description: "Check whether a customer’s invoice was paid."
      }
    ]
  end

  def coverage_rows, do: AdminCatalogStory.coverage_rows(@activity_flow_id)

  def render(%{tab: tab} = assigns) when tab in [nil, "development_tool_inspection"],
    do: AccrueAdmin.Storybook.FlowStory.render_group(assigns, "activity_development")

  def render(assigns) do
    contract = AdminCatalog.entry!(@activity_flow_id).flow_contract
    activity_context = activity_context()
    steps = Enum.map(contract.steps, &prepare_step(&1, activity_context))

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: @activity_flow_id,
        contract: contract,
        steps: steps
      )

    ~H"""
    <AdminCatalogStory.flow_walkthrough
      entry_id={@flow_id}
      title="Review recent billing activity"
      intro="Riverside Dental asks whether its October invoice was paid. Find the payment event, check the invoice it refers to, then return to Recent activity."
      steps_label="Activity investigation steps"
      steps={@steps}
      return_context={@contract.return_context}
    />
    """
  end

  defp prepare_step(step, activity_context) do
    alternatives =
      step
      |> Map.get(:alternatives, [])
      |> Enum.map(fn target ->
        target
        |> AdminCatalogStory.describe_flow_step(@step_copy)
        |> Map.put(:html, render_activity_unavailable(activity_context, target.id))
      end)

    html =
      case step.id do
        "activity-overview" -> render_activity_dashboard(activity_context, step.id)
        "event-detail" -> render_activity_detail(activity_context)
        "activity-invoice" -> render_activity_invoice(activity_context)
        "activity-return" -> render_activity_dashboard(activity_context, step.id)
      end

    step
    |> AdminCatalogStory.describe_flow_step(@step_copy)
    |> Map.merge(%{html: html, alternatives: alternatives})
  end

  defp activity_context do
    event =
      TestRepo.get_by!(Accrue.Events.Event,
        type: "invoice.paid",
        subject_type: "Invoice",
        subject_id: PaymentPageScenarios.invoice_id()
      )

    mount_path = "/billing"
    scope = AdminCatalogCustomerBillingScenarios.owner_scope()
    dashboard_origin = ScopedPath.build(mount_path, "", scope)

    return_destination =
      ScopedPath.return_destination(mount_path, dashboard_origin, scope, nil, "")

    event_path =
      ScopedPath.build(mount_path, "/events/#{event.id}", scope, %{"return" => dashboard_origin})

    {invoice_events, _cursor} =
      Events.list(
        owner_scope: scope,
        filter: %{subject_type: "Invoice", subject_id: event.subject_id}
      )

    dashboard_events =
      invoice_events
      |> DashboardLive.activity_items(scope, mount_path)

    dashboard_assigns =
      AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios.assigns!(
        @activity_dashboard_id,
        "success"
      )
      |> Map.merge(%{
        current_path: dashboard_origin,
        admin_mount_path: mount_path,
        current_owner_scope: scope,
        current_admin: scope.current_admin,
        active_organization_name: scope.organization_display_name,
        recent_events: dashboard_events
      })

    invoice_base =
      AdminCatalogAuditDeliveryScenarios.paid_invoice_assigns!(dashboard_origin)

    invoice_assigns =
      invoice_base
      |> Map.merge(%{
        current_path:
          ScopedPath.build(mount_path, "/invoices/#{event.subject_id}", scope, %{
            "return_to" => dashboard_origin
          }),
        admin_mount_path: mount_path,
        current_owner_scope: scope,
        current_admin: scope.current_admin,
        active_organization_name: scope.organization_display_name,
        return_label: "Back to Recent activity",
        return_path: dashboard_origin,
        source_return_path: dashboard_origin,
        related_items:
          activity_invoice_related_items(
            invoice_base.invoice,
            scope,
            mount_path,
            dashboard_origin
          ),
        storybook_static_preview?: true
      })

    invoice_path =
      ScopedPath.build(mount_path, "/invoices/#{event.subject_id}", scope, %{
        "return_to" => dashboard_origin
      })

    unavailable_assigns =
      AdminCatalogAuditDeliveryScenarios.assigns!(@event_detail_id, "unavailable")
      |> Map.merge(%{
        current_path: ScopedPath.build(mount_path, "/events", scope),
        active_organization_name: scope.organization_display_name,
        current_owner_scope: scope,
        current_admin: scope.current_admin,
        event_id: nil,
        event: nil,
        related_items: [],
        read_unavailable?: true,
        return_destination:
          ScopedPath.return_destination(mount_path, dashboard_origin, scope, nil, "")
      })

    detail_assigns = %{
      brand: dashboard_assigns.brand,
      current_path: event_path,
      admin_mount_path: mount_path,
      page_title: "Event",
      theme: dashboard_assigns.theme,
      current_admin: scope.current_admin,
      active_organization_name: scope.organization_display_name,
      current_owner_scope: scope,
      event: event,
      read_unavailable?: false,
      return_destination: return_destination,
      related_items: [
        %{
          icon: :invoices,
          label: "Invoice",
          value: PaymentPageScenarios.invoice_number(),
          href: invoice_path,
          source_href: invoice_path,
          action_label: "View invoice",
          emphasis: :primary
        }
      ]
    }

    %{
      dashboard_assigns: dashboard_assigns,
      detail_assigns: detail_assigns,
      invoice_assigns: invoice_assigns,
      unavailable_assigns: unavailable_assigns,
      dashboard_origin: dashboard_origin,
      selected_event_id: event.id
    }
  end

  defp render_activity_dashboard(
         %{dashboard_assigns: assigns, selected_event_id: selected_event_id},
         step_id
       ) do
    render_custom_target(
      @activity_dashboard_id,
      "success",
      &AccrueAdmin.Live.DashboardLive.render/1,
      AdminCatalogStory.scope_preview_assigns(assigns, step_id)
    )
    |> safe_activity_links(selected_event_id)
  end

  defp render_activity_detail(%{detail_assigns: assigns}) do
    render_custom_target(
      @event_detail_id,
      "default",
      &AccrueAdmin.Live.EventLive.render/1,
      AdminCatalogStory.scope_preview_assigns(assigns, "event-detail")
    )
    |> safe_activity_links()
  end

  defp render_activity_invoice(%{invoice_assigns: assigns}) do
    render_custom_target(
      @invoice_detail_id,
      "success",
      &InvoiceLive.render/1,
      AdminCatalogStory.scope_preview_assigns(assigns, "activity-invoice")
    )
    |> safe_activity_links()
  end

  defp render_activity_unavailable(
         %{
           unavailable_assigns: assigns,
           dashboard_origin: dashboard_origin
         },
         step_id
       ) do
    render_custom_target(
      @event_detail_id,
      "unavailable",
      &EventLive.render/1,
      AdminCatalogStory.scope_preview_assigns(assigns, step_id)
    )
    |> safe_activity_unavailable(dashboard_origin)
  end

  defp safe_activity_unavailable(html, dashboard_origin) do
    back_link =
      {"p", [{"class", "ax-detail-back-link"}],
       [
         {"a",
          [
            {"href", "#activity-return"},
            {"data-source-href", dashboard_origin},
            {"data-static-action", "activity-return"}
          ], ["Back to Recent activity"]}
       ]}

    html
    |> Floki.parse_document!()
    |> Floki.traverse_and_update(fn
      {"button", attrs, children} = node ->
        if List.keyfind(attrs, "data-role", 0) == {"data-role", "retry-event-read"} do
          attrs =
            attrs
            |> Enum.reject(fn {key, _value} -> key == "phx-click" end)
            |> List.keystore("disabled", 0, {"disabled", "disabled"})
            |> List.keystore(
              "data-static-action",
              0,
              {"data-static-action", "activity-retry-read"}
            )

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
               {"p", [{"class", "ax-caption"}], ["Static example; retry is not connected."]},
               back_link
             ]}
        else
          node
        end

      node ->
        node
    end)
    |> Floki.raw_html()
  end

  defp activity_invoice_related_items(invoice, scope, mount_path, dashboard_origin) do
    [
      %{
        icon: :users,
        label: "Customer",
        value: invoice.customer.name,
        href:
          ScopedPath.build(mount_path, "/customers/#{invoice.customer_id}", scope, %{
            "return_to" => dashboard_origin
          })
      },
      %{
        icon: :payments,
        label: "Payments for this customer",
        href:
          ScopedPath.build(mount_path, "/payments", scope, %{
            "customer_id" => invoice.customer_id,
            "return_to" => dashboard_origin
          })
      },
      %{
        icon: :events,
        label: "Invoice events",
        href:
          ScopedPath.build(mount_path, "/events", scope, %{
            "subject_type" => "Invoice",
            "subject_id" => invoice.id,
            "return_to" => dashboard_origin
          })
      }
    ]
  end

  defp safe_activity_links(html, selected_event_id \\ nil) do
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

        target =
          cond do
            is_binary(href) and String.starts_with?(href, "/billing/events/") ->
              {"activity-event-handoff", "#event-detail"}

            String.ends_with?(label, "View invoice") and is_binary(href) and
                String.starts_with?(href, "/billing/invoices/") ->
              {"activity-invoice-handoff", "#activity-invoice"}

            label == "Back to Recent activity" and is_binary(href) ->
              {"activity-return", "#activity-return"}

            label in [
              "Invoice events",
              AccrueAdmin.Copy.billing_events_dashboard_history_link_label()
            ] and
              is_binary(href) and
                String.starts_with?(href, "/billing/events") ->
              {"activity-related-destination",
               "../pages/audit_delivery?tab=event_collection_default"}

            label in ["Invoices", "Back to invoices"] and is_binary(href) and
                String.starts_with?(href, "/billing/invoices") ->
              {"activity-related-destination",
               "../pages/billing_records?tab=invoice_collection_default"}

            (label == "Riverside Dental" or String.starts_with?(label, "Customer ")) and
              is_binary(href) and String.starts_with?(href, "/billing/customers/") ->
              {"activity-related-destination", "../pages/customer?tab=launch"}

            label == "Payments for this customer" and is_binary(href) and
                String.starts_with?(href, "/billing/payments") ->
              {"activity-related-destination",
               "../pages/billing_records?tab=payment_collection_default"}

            is_binary(href) and String.starts_with?(href, "/billing/webhooks/") ->
              {"activity-related-destination",
               "../pages/audit_delivery?tab=webhook_detail_default"}

            true ->
              nil
          end

        case target do
          {action, local_href} ->
            if action == "activity-event-handoff" and selected_event_id &&
                 URI.parse(href).path != "/billing/events/#{selected_event_id}" do
              {"span",
               [
                 {"class", "ax-activity-neighbor-event"},
                 {"data-static-inert-action", action},
                 {"data-source-href", href}
               ], children}
            else
              attrs =
                attrs
                |> List.keystore("data-source-href", 0, {"data-source-href", href})
                |> List.keystore("data-static-action", 0, {"data-static-action", action})
                |> List.keystore("href", 0, {"href", local_href})

              {"a", attrs, children}
            end

          nil ->
            node
        end

      node ->
        node
    end)
    |> Floki.raw_html()
  end

  defp render_custom_target(entry_id, state, renderer, assigns) do
    body =
      Phoenix.LiveViewTest.__render_component__(AccrueAdmin.Endpoint, renderer, assigns, [])

    AdminCatalogStory.render_page(entry_id, state, body, compact?: true)
    |> Phoenix.HTML.safe_to_string()
  end
end
