defmodule AccrueAdmin.Storybook.Flows.CustomerBilling do
  @moduledoc "Static production compositions for customer-to-subscription investigation."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc,
    do: "Look up a customer and review subscription billing."

  def function, do: &__MODULE__.render/1
  def navigation, do: []

  def variations,
    do: [%Variation{id: :journey, description: "Customer to subscription investigation"}]

  def coverage_rows,
    do: AdminCatalogStory.coverage_rows("flow.customer-subscription-investigation")

  def render(assigns) do
    contract = AdminCatalog.entry!("flow.customer-subscription-investigation").flow_contract

    assigns =
      Phoenix.Component.assign(assigns,
        steps: Enum.map(contract.steps, &Map.put(&1, :html, render_step(&1))),
        return_href: AdminCatalogStory.return_story_href(contract.return_context)
      )

    ~H"""
    <section id="flow-customer-subscription" class="ax-stack-lg" data-flow-entry="flow.customer-subscription-investigation" data-flow-state="journey">
      <ol class="ax-stack-lg ax-flow-steps">
        <li :for={step <- @steps} id={step.id} class="ax-stack-sm ax-flow-step" aria-label={step.decision} data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="ax-heading-md">{step.decision}</h2>
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>

      <section id="flow-customer-subscription-return" class="ax-card ax-stack-sm" aria-label="Recovery and return">
        <h2 class="ax-heading-md">Recovery and return</h2>
        <p>For an unconfirmed outcome, inspect scoped activity before deciding whether another action is needed. Return through the subscription link with the active organization and queue filters intact.</p>
        <a href={@return_href} data-catalog-return="screen.subscription.collection">Return to all subscriptions in the same scope</a>
      </section>

    </section>
    """
  end

  defp render_step(%{entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state, static_flow_step: true},
      []
    )
  end
end
