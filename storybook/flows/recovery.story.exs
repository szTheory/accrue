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
  def navigation, do: []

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
        steps: steps
      )

    ~H"""
    <section id={@flow_id} class="ax-stack-lg" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="ax-stack-sm">
        <h1 class="ax-heading-xl">Recovery campaign investigation</h1>
        <p class="ax-body">Review payment recovery activity and return to the same reporting window.</p>
      </header>

      <ol class="ax-stack-lg ax-flow-steps">
        <li :for={step <- @steps} id={step.id} class="ax-stack-sm ax-flow-step" data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="ax-heading-md">{step.decision}</h2>
          {Phoenix.HTML.raw(step.html)}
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
      %{entry_id: entry_id, state: state, static_flow_step: true},
      []
    )
  end
end
