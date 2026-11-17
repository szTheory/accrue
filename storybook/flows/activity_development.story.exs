defmodule AccrueAdmin.Storybook.Flows.ActivityDevelopment do
  @moduledoc "Static activity and development journeys composed from production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @activity_flow_id "flow.activity-development-review"
  @activity_dashboard_id "screen.activity-development.dashboard"
  @event_detail_id "screen.event.detail"
  @flow_ids ["flow.activity-development-review", "flow.development-tool-inspection"]

  def doc,
    do: "Review local activity or inspect one development tool, then identify the scoped return."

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
        flow_job: flow_entry.job,
        contract: contract,
        steps: steps,
        roles: contract.actor_roles
      )

    ~H"""
    <section id={@flow_id} class="ax-stack-lg" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">{@roles.actor}</p>
        <h1 class="ax-heading-xl">{@flow_job}</h1>
        <p class="ax-body">{@contract.scope}</p>
      </header>

      <ol class="ax-stack-lg ax-flow-steps">
        <li :for={step <- @steps} id={step.id} class="ax-stack-sm ax-flow-step" data-flow-step={step.id} data-flow-order={step.order} data-catalog-child={step.entry_id}>
          <h2 class="ax-heading-md">{step.decision}</h2>
          {Phoenix.HTML.raw(step.html)}
          <section :if={step.alternatives != []} class="ax-stack-md" aria-label="Alternative development routes">
            <article :for={alternative <- step.alternatives} class="ax-card ax-stack-sm" data-flow-alternative={alternative.entry_id}>
              <h3 class="ax-heading">{alternative.label}</h3>
              {Phoenix.HTML.raw(alternative.html)}
            </article>
          </section>
        </li>
      </ol>

      <section class="ax-card ax-stack-sm" aria-label="Recovery and return">
        <h2 class="ax-heading-md">Recovery and return</h2>
        <p>{@contract.steps |> List.last() |> Map.fetch!(:recovery)}</p>
        <a href={AdminCatalogStory.return_story_href(@contract.return_context)} data-catalog-return={@contract.return_context.entry_id}>{@contract.return_context.label}</a>
      </section>
    </section>
    """
  end

  defp prepare_step(step, flow_id, activity_context) do
    alternatives = Map.get(step, :alternatives, []) |> Enum.map(&prepare_target/1)

    html =
      case {flow_id, step.id} do
        {@activity_flow_id, "activity-overview"} -> render_activity_dashboard(activity_context)
        {@activity_flow_id, "event-detail"} -> render_activity_detail(activity_context)
        {@activity_flow_id, "activity-return"} -> render_activity_dashboard(activity_context)
        _ -> render_target(step)
      end

    Map.merge(step, %{html: html, alternatives: alternatives})
  end

  defp prepare_target(target), do: Map.put(target, :html, render_target(target))

  defp render_target(%{entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state, static_flow_step: true},
      []
    )
  end

  defp activity_context do
    detail_assigns =
      AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios.assigns!(@event_detail_id, "default")

    event = detail_assigns.event
    mount_path = detail_assigns.admin_mount_path
    scope = detail_assigns.current_owner_scope
    dashboard_origin = AccrueAdmin.ScopedPath.build(mount_path, "", scope)

    return_destination =
      AccrueAdmin.ScopedPath.return_destination(mount_path, dashboard_origin, scope, nil, "")

    dashboard_event = %{
      title: AccrueAdmin.Copy.billing_event_label(event.type),
      event_type: event.type,
      id: to_string(event.id),
      at: event.inserted_at,
      subject_type: event.subject_type,
      subject_id: event.subject_id,
      actor: event.actor_type,
      actor_id: event.actor_id,
      tone: AccrueAdmin.EventPresentation.for(event.type).tone,
      href:
        AccrueAdmin.ScopedPath.build(mount_path, "/events/#{event.id}", scope, %{
          "return" => dashboard_origin
        }),
      href_label: "Open event"
    }

    dashboard_assigns =
      AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios.assigns!(
        @activity_dashboard_id,
        "success"
      )
      |> Map.merge(%{
        current_path: dashboard_origin,
        admin_mount_path: mount_path,
        current_owner_scope: scope,
        active_organization_name: detail_assigns.active_organization_name,
        recent_events: [dashboard_event]
      })

    %{
      dashboard_assigns: dashboard_assigns,
      detail_assigns: Map.put(detail_assigns, :return_destination, return_destination)
    }
  end

  defp render_activity_dashboard(%{dashboard_assigns: assigns}) do
    render_custom_target(
      @activity_dashboard_id,
      "success",
      &AccrueAdmin.Live.DashboardLive.render/1,
      assigns
    )
  end

  defp render_activity_detail(%{detail_assigns: assigns}) do
    render_custom_target(
      @event_detail_id,
      "default",
      &AccrueAdmin.Live.EventLive.render/1,
      assigns
    )
  end

  defp render_custom_target(entry_id, state, renderer, assigns) do
    body =
      Phoenix.LiveViewTest.__render_component__(AccrueAdmin.Endpoint, renderer, assigns, [])

    AdminCatalogStory.render_page(entry_id, state, body)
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
