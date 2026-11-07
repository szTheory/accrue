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
        steps: steps,
        roles: contract.actor_roles
      )

    ~H"""
      <section id={@flow_id} class="ax-stack-lg" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">{@roles.actor} · billed owner is not inferred</p>
        <h1 class="ax-heading-xl">{@contract.title}</h1>
        <p class="ax-body">{@contract.scope}</p>
      </header>

      <section class="ax-card ax-stack-sm" aria-label="Flow roles and evidence">
        <h2 class="ax-heading-md">Roles and evidence</h2>
        <dl class="ax-description-list">
          <div><dt>Billed customer</dt><dd>{@roles.billed_customer}</dd></div>
          <div><dt>Billed owner</dt><dd>{@roles.billed_owner}</dd></div>
          <div><dt>Current Admin</dt><dd>{@roles.current_admin}</dd></div>
          <div><dt>Event actor</dt><dd>{@roles.event_actor}</dd></div>
          <div><dt>Delivery target</dt><dd>{@roles.delivery_target}</dd></div>
        </dl>
        <p>{@contract.evidence}</p>
        <ul><li :for={decision <- @contract.decisions}>{decision}</li></ul>
      </section>

      <ol class="ax-stack-lg">
        <li :for={step <- @steps} id={step.id} class="ax-card ax-stack-sm" data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="ax-heading-md">{step.decision}</h2>
          <p class="ax-body-sm">Catalog record: <code>{step.entry_id}</code> · state: <code>{step.state}</code></p>
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>

      <section class="ax-card ax-stack-sm" aria-label="Recovery and return">
        <h2 class="ax-heading-md">Outcome, recovery, and return</h2>
        <p>{@contract.outcomes}</p>
        <p>{@contract.recovery}</p>
        <a href={@contract.return_context.href} data-catalog-return={@contract.return_context.entry_id}>{@contract.return_context.label}</a>
      </section>
      <p class="ax-body-sm">These are static production renderings. They do not submit events, establish host authorization, verify provider freshness, or prove operator comprehension.</p>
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
      %{entry_id: entry_id, state: state},
      []
    )
  end
end
