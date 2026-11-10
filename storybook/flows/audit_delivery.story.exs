defmodule AccrueAdmin.Storybook.Flows.AuditDelivery do
  @moduledoc "Static event investigation compositions backed by the existing production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @flows [
    {:event_investigation, "Event investigation", "flow.event-investigation"},
    {:webhook_recovery, "Webhook recovery", "flow.webhook-recovery"}
  ]

  def doc,
    do:
      "Event and webhook investigation flows with explicit source, ownership, recovery, and return limits."

  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@flows, fn {id, label, _entry_id} -> {id, label, nil} end)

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

  def render(assigns) do
    flow_id = resolve_flow(assigns)
    contract = AdminCatalog.entry!(flow_id).flow_contract
    steps = Enum.map(contract.steps, &Map.put(&1, :html, render_step(&1)))

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        contract: contract,
        steps: steps
      )

    ~H"""
      <section id={@flow_id} class="ax-stack-lg" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="ax-stack-sm">
        <h1 class="ax-heading-xl">{@contract.title}</h1>
        <p class="ax-body">{@contract.scope}</p>
      </header>

      <ol class="ax-stack-lg ax-flow-steps">
        <li :for={step <- @steps} id={step.id} class="ax-stack-sm ax-flow-step" data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="ax-heading-md">{step.decision}</h2>
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>

      <section class="ax-card ax-stack-sm" aria-label="Recovery and return">
        <h2 class="ax-heading-md">Outcome, recovery, and return</h2>
        <p>{@contract.outcomes}</p>
        <p>{@contract.recovery}</p>
        <a href={AdminCatalogStory.return_story_href(@contract.return_context)} data-catalog-return={@contract.return_context.entry_id}>{@contract.return_context.label}</a>
      </section>
    </section>
    """
  end

  defp resolve_flow(%{entry_id: "flow.event-investigation"}), do: "flow.event-investigation"
  defp resolve_flow(%{entry_id: "flow.webhook-recovery"}), do: "flow.webhook-recovery"

  defp resolve_flow(%{tab: tab}) when tab in [:event_investigation, "event_investigation"],
    do: "flow.event-investigation"

  defp resolve_flow(%{tab: tab}) when tab in [:webhook_recovery, "webhook_recovery"],
    do: "flow.webhook-recovery"

  defp resolve_flow(_assigns), do: "flow.event-investigation"

  defp render_step(%{entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state, static_flow_step: true},
      []
    )
  end
end
