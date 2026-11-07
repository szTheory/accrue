defmodule AccrueAdmin.Storybook.Flows.Recovery do
  @moduledoc "Static recovery investigation compositions through production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc,
    do:
      "Review payment-recovery observations, inspect one local campaign timeline, and return to its window."

  def function, do: &__MODULE__.render/1
  def navigation, do: [{:recovery_campaign_investigation, "Recovery campaign investigation"}]

  def variations do
    [
      %Variation{
        id: :recovery_campaign_investigation,
        description: "Recovery overview, subscription campaign history, and scoped return"
      }
    ]
  end

  def coverage_rows, do: AdminCatalogStory.coverage_rows("flow.recovery-campaign-investigation")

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
        <p class="ax-eyebrow">{@roles.actor}</p>
        <h1 class="ax-heading-xl">Recovery campaign investigation</h1>
        <p class="ax-body">{@contract.scope}</p>
      </header>

      <section class="ax-card ax-stack-sm" aria-label="Flow roles and evidence">
        <h2 class="ax-heading-md">Roles and evidence</h2>
        <dl class="ax-description-list">
          <div><dt>Billed customer</dt><dd>{@roles.billed_customer}</dd></div>
          <div><dt>Billed owner</dt><dd>{@roles.billed_owner}</dd></div>
          <div><dt>Current Admin</dt><dd>{@roles.current_admin}</dd></div>
          <div><dt>Event actor</dt><dd>{@roles.event_actor}</dd></div>
        </dl>
        <p>{@contract.evidence}</p>
        <ol><li :for={decision <- @contract.decisions}>{decision}</li></ol>
      </section>

      <ol class="ax-stack-lg">
        <li :for={step <- @steps} id={step.id} class="ax-card ax-stack-sm" data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="ax-heading-md">{step.decision}</h2>
          <p class="ax-body-sm">Catalog record: <code>{step.entry_id}</code> · state: <code>{step.state}</code></p>
          <p>{step.action}</p>
          <p><strong>Outcome:</strong> {step.outcome}</p>
          <p><strong>Evidence:</strong> {step.evidence}</p>
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>

      <section class="ax-card ax-stack-sm" aria-label="Recovery and return">
        <h2 class="ax-heading-md">Recovery and return</h2>
        <p>{@contract.steps |> List.last() |> Map.fetch!(:recovery)}</p>
        <a href={@contract.return_context.href} data-catalog-return={@contract.return_context.entry_id}>{@contract.return_context.label}</a>
        <p class="ax-body-sm">Source destination: <code>{@contract.return_context.source_href}</code></p>
      </section>
      <p class="ax-body-sm">These are static production renderings. They do not mount the host route, prove authorization or provider freshness, submit events, perform retry actions, or validate operator comprehension.</p>
    </section>
    """
  end

  defp resolve_flow(%{entry_id: "flow.recovery-campaign-investigation"}),
    do: "flow.recovery-campaign-investigation"

  defp resolve_flow(%{tab: tab})
       when tab in [:recovery_campaign_investigation, "recovery_campaign_investigation"],
       do: "flow.recovery-campaign-investigation"

  defp resolve_flow(_assigns), do: "flow.recovery-campaign-investigation"

  defp render_step(%{entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state},
      []
    )
  end
end
