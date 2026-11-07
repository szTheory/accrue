defmodule AccrueAdmin.Storybook.Flows.ConnectedAccounts do
  @moduledoc "Static connected-account compositions through the production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc,
    do:
      "Connected-account investigation with explicit actor, owner, scope, evidence, recovery, and return limits."

  def function, do: &__MODULE__.render/1
  def navigation, do: [{:connected_account_investigation, "Connected-account investigation", nil}]

  def variations,
    do: [
      %Variation{
        id: :connected_account_investigation,
        description: "Connected-account list, detail, and scoped return"
      }
    ]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("flow.connected-account-investigation")

  def render(assigns) do
    flow_id = resolve_flow(assigns)
    contract = AdminCatalog.entry!(flow_id).flow_contract
    steps = Enum.map(contract.steps, &Map.put(&1, :html, render_step(&1)))
    roles = contract.actor_roles

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        contract: contract,
        steps: steps,
        roles: roles
      )

    ~H"""
    <section id={@flow_id} class="ax-stack-lg" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">{@roles.actor}</p>
        <h1 class="ax-heading-xl">Connected-account investigation</h1>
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
        <p>{@contract.recovery}</p>
        <a href={@contract.return_context.href} data-catalog-return={@contract.return_context.entry_id}>{@contract.return_context.label}</a>
        <p class="ax-body-sm">Source destination: <code>{@contract.return_context.source_href}</code></p>
      </section>
      <p class="ax-body-sm">These are static production renderings. They do not submit events, establish host authorization, verify provider freshness, persist changes, or prove operator comprehension.</p>
    </section>
    """
  end

  defp resolve_flow(%{entry_id: "flow.connected-account-investigation"}),
    do: "flow.connected-account-investigation"

  defp resolve_flow(%{tab: tab})
       when tab in [:connected_account_investigation, "connected_account_investigation"],
       do: "flow.connected-account-investigation"

  defp resolve_flow(_assigns), do: "flow.connected-account-investigation"

  defp render_step(%{entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state},
      []
    )
  end
end
