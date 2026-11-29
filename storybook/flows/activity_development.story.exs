defmodule AccrueAdmin.Storybook.Flows.ActivityDevelopment do
  @moduledoc "Static activity and development journeys composed from production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
  alias AccrueAdmin.Queries.Events
  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.Live.EventLive
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias AccrueAdmin.Live.InvoiceLive
  alias AccrueAdmin.TestRepo
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "activity-overview" =>
      {"Recent activity",
       "Find the invoice payment for Riverside Dental. Open the event from the activity row to check the record behind it."},
    "event-detail" =>
      {"Payment event",
       "Check the recorded time and invoice subject. Follow the invoice link on this event to verify which bill was paid."},
    "activity-event-unavailable" =>
      {"If the event cannot be loaded",
       "The event read failed, so the invoice and payment status are still unknown. Retry the read or go back to the same Recent activity list."},
    "activity-invoice" =>
      {"Invoice",
       "Match the invoice number and customer to the event. Check the paid amount and remaining balance before replying to Riverside Dental."},
    "activity-return" =>
      {"Return to Recent activity",
       "Use Back to Recent activity to resume Riverside Dental’s list with the original organization still selected."},
    "select-one-development-tool" =>
      {"Inspect a development tool",
       "Start with the test clock if you need to check how a future billing date behaves locally. The other tools below answer different questions."},
    "development-email-preview" =>
      {"Email preview",
       "Open a billing email to check what the customer would receive. Review the subject and message before sending from the host app."},
    "development-webhook-fixtures" =>
      {"Webhook fixture",
       "Check the sample event type and payload before exercising the local webhook handler."},
    "development-component-kitchen" =>
      {"Component kitchen",
       "Check how shared controls and messages look together before using them on an Admin screen."},
    "development-fake-inspect" =>
      {"Fake processor state",
       "Find the billing record in the local test processor and check what the last test left behind."},
    "return-to-admin" =>
      {"Return to Admin",
       "Go back to Recent activity to continue in the organization you were reviewing."}
  }

  @activity_flow_id "flow.activity-development-review"
  @activity_dashboard_id "screen.activity-development.dashboard"
  @event_detail_id "screen.event.detail"
  @invoice_detail_id "screen.invoice.detail"
  @flow_ids ["flow.activity-development-review", "flow.development-tool-inspection"]

  def function, do: &__MODULE__.render/1

  def navigation do
    [
      {:activity_development_review, "Review recent billing activity"},
      {:development_tool_inspection, "Inspect a development tool"}
    ]
  end

  def variations do
    [
      %Variation{
        id: :activity_development_review,
        description: "Review recent billing activity and identify its scoped return."
      },
      %Variation{
        id: :development_tool_inspection,
        description: "Inspect one development tool and identify its scoped return."
      }
    ]
  end

  def coverage_rows, do: Enum.flat_map(@flow_ids, &AdminCatalogStory.coverage_rows/1)

  def render(assigns) do
    flow_id = selected_flow(Map.get(assigns, :tab) || Map.get(assigns, :entry_id))
    flow_entry = AdminCatalog.entry!(flow_id)
    contract = flow_entry.flow_contract
    activity_context = if flow_id == @activity_flow_id, do: activity_context(), else: nil
    steps = Enum.map(contract.steps, &prepare_step(&1, flow_id, activity_context))

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        activity_flow_id: @activity_flow_id,
        flow_job:
          if(flow_id == @activity_flow_id,
            do: "Review recent billing activity",
            else: "Inspect a development tool"
          ),
        intro:
          if(flow_id == @activity_flow_id,
            do:
              "Riverside Dental asks whether its October invoice was paid. Find the payment event, check the invoice it refers to, then return to Recent activity.",
            else:
              "Choose a local tool to check billing behavior while developing your integration."
          ),
        contract: contract,
        steps: steps
      )

    ~H"""
    <section id={@flow_id} class="psb psb:space-y-6 psb:text-slate-700 psb:dark:text-slate-300" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="psb psb:space-y-2">
        <h1 class="psb psb:text-xl psb:font-bold">{@flow_job}</h1>
        <p class="psb psb:text-sm">{@intro}</p>
      </header>

      <AdminCatalogStory.flow_step_list
        steps={@steps}
        label={if(@flow_id == @activity_flow_id, do: "Activity investigation steps", else: "Development tool steps")}
      />

      <ol class="psb psb:space-y-6">
        <li :for={step <- @steps} id={step.id} class="psb psb:space-y-2 psb:min-w-0" data-flow-step={step.id} data-flow-order={step.order} data-catalog-child={step.entry_id}>
          <h2 class="psb psb:text-base psb:font-semibold">{step.title}</h2>
          <AdminCatalogStory.flow_step_description text={step.description} />
          {Phoenix.HTML.raw(step.html)}
          <section :if={step.alternatives != []} class="psb psb:space-y-4" aria-label="Other examples for this step">
            <article :for={alternative <- step.alternatives} id={alternative.id} class="psb psb:space-y-2" data-flow-alternative={alternative.entry_id} data-flow-state={alternative.state}>
              <h3 class="psb psb:text-base psb:font-semibold">{alternative.title}</h3>
              <AdminCatalogStory.flow_step_description text={alternative.description} />
              {Phoenix.HTML.raw(alternative.html)}
            </article>
          </section>
        </li>
      </ol>

      <section class="psb psb:space-y-2 psb:text-sm" aria-label="Recovery and return">
        <h2 class="psb psb:text-base psb:font-semibold">Recovery and return</h2>
        <p :if={@flow_id != @activity_flow_id}>{@contract.steps |> List.last() |> Map.fetch!(:recovery)}</p>
        <a class="psb psb:font-medium psb:text-indigo-600 psb:dark:text-sky-400" href={AdminCatalogStory.return_story_href(@contract.return_context)} data-catalog-return={@contract.return_context.entry_id}>{@contract.return_context.label}</a>
      </section>
    </section>
    """
  end

  defp prepare_step(step, flow_id, activity_context) do
    alternatives =
      Map.get(step, :alternatives, [])
      |> Enum.map(&prepare_target(&1, flow_id, activity_context))

    html =
      case {flow_id, step.id} do
        {@activity_flow_id, "activity-overview"} ->
          render_activity_dashboard(activity_context, step.id)

        {@activity_flow_id, "event-detail"} ->
          render_activity_detail(activity_context)

        {@activity_flow_id, "activity-invoice"} ->
          render_activity_invoice(activity_context)

        {@activity_flow_id, "activity-return"} ->
          render_activity_dashboard(activity_context, step.id)

        _ ->
          render_target(step)
      end

    step
    |> AdminCatalogStory.describe_flow_step(@step_copy)
    |> Map.merge(%{html: html, alternatives: alternatives})
  end

  defp prepare_target(
         %{entry_id: @event_detail_id, state: "unavailable"} = target,
         @activity_flow_id,
         activity_context
       ) do
    target
    |> AdminCatalogStory.describe_flow_step(@step_copy)
    |> Map.put(:html, render_activity_unavailable(activity_context, target.id))
  end

  defp prepare_target(target, _flow_id, _activity_context) do
    target
    |> Map.put_new_lazy(:id, fn ->
      String.replace_prefix(target.entry_id, "screen.development.", "development-")
    end)
    |> AdminCatalogStory.describe_flow_step(@step_copy)
    |> Map.put(:html, render_target(target))
  end

  defp render_target(%{entry_id: entry_id, state: state}) do
    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AdminCatalogStory.render/1,
        %{entry_id: entry_id, state: state, static_flow_step: true},
        []
      )

    if entry_id == "screen.development.component-kitchen",
      do: inline_kitchen_drawer(html),
      else: html
  end

  defp inline_kitchen_drawer(html) do
    html
    |> Floki.parse_fragment!()
    |> Floki.traverse_and_update(fn
      {"template", attrs, children} = template ->
        if {"data-phx-portal", "#ax-overlay-root"} in attrs do
          static_drawer =
            Floki.traverse_and_update(children, fn
              {tag, attrs, children} when is_binary(tag) ->
                {tag, Enum.reject(attrs, fn {name, _} -> String.starts_with?(name, "phx-") end),
                 children}

              node ->
                node
            end)

          {"div", [{"inert", ""}], static_drawer}
        else
          template
        end

      node ->
        node
    end)
    |> Floki.raw_html()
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
      |> Enum.filter(&(&1.id == event.id))
      |> Enum.map(fn row ->
        %{
          title: AccrueAdmin.Copy.billing_event_label(row.type),
          event_type: row.type,
          id: to_string(row.id),
          at: row.inserted_at,
          subject_type: row.subject_type,
          subject_id: row.subject_id,
          actor: row.actor_type,
          actor_id: row.actor_id,
          tone: AccrueAdmin.EventPresentation.for(row.type).tone,
          href:
            ScopedPath.build(mount_path, "/events/#{row.id}", scope, %{
              "return" => dashboard_origin
            }),
          href_label: "Open event"
        }
      end)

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
      dashboard_origin: dashboard_origin
    }
  end

  defp render_activity_dashboard(%{dashboard_assigns: assigns}, step_id) do
    render_custom_target(
      @activity_dashboard_id,
      "success",
      &AccrueAdmin.Live.DashboardLive.render/1,
      AdminCatalogStory.scope_preview_assigns(assigns, step_id)
    )
    |> safe_activity_links()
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

  defp safe_activity_links(html) do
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

            label == "Invoice events" and is_binary(href) and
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
            attrs =
              attrs
              |> List.keystore("data-source-href", 0, {"data-source-href", href})
              |> List.keystore("data-static-action", 0, {"data-static-action", action})
              |> List.keystore("href", 0, {"href", local_href})

            {"a", attrs, children}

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

  defp selected_flow(value) do
    value = if is_atom(value), do: Atom.to_string(value), else: to_string(value || "")

    case Enum.find(@flow_ids, fn id -> value in [id, tab_id(id)] end) do
      nil -> hd(@flow_ids)
      id -> id
    end
  end

  defp tab_id("flow.activity-development-review"), do: "activity_development_review"
  defp tab_id("flow.development-tool-inspection"), do: "development_tool_inspection"
end
