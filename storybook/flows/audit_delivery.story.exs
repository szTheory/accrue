defmodule AccrueAdmin.Storybook.Flows.AuditDelivery do
  @moduledoc "Static event investigation compositions backed by the existing production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Copy
  alias AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios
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
        <p class="ax-body-sm">{@contract.evidence}</p>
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

  defp render_step(%{entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state, static_flow_step: true},
      []
    )
  end

  defp render_confirmation_step(assigns) do
    ~H"""
    <article
      class="ax-card ax-stack-sm"
      data-catalog-entry={@entry_id}
      data-catalog-state={@state}
      data-catalog-tier="Screen"
      data-static-flow-confirmation
    >
      <p class="ax-eyebrow">Admin preview · Production confirmation copy</p>
      <h3 class="ax-heading-md">{Copy.webhook_replay_drawer_title()}</h3>
      <p class="ax-body">
        Replay stays scoped to this delivery row and is confirmed with step-up authentication.
      </p>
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
        Static flow preview: this disabled action sends no replay, step-up, or provider request.
      </p>
      <a href={@story_href} data-static-confirmation-story>
        Open the complete replay confirmation Page story
      </a>
    </article>
    """
  end
end
