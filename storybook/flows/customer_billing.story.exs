defmodule AccrueAdmin.Storybook.Flows.CustomerBilling do
  @moduledoc "Static production compositions for customer-to-subscription investigation."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
  alias PhoenixStorybook.Stories.Variation

  @flow_entry_id "flow.customer-subscription-investigation"
  @flow_catalog_entries [
    "screen.customer.collection",
    "screen.customer.detail",
    "screen.subscription.collection",
    "screen.subscription.detail"
  ]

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

    investigation_context = %{
      fixture: AdminCatalogCustomerBillingScenarios.ordinary_investigation_fixture(),
      owner_scope: AdminCatalogCustomerBillingScenarios.owner_scope()
    }

    assigns =
      Phoenix.Component.assign(assigns,
        steps:
          Enum.map(contract.steps, fn step ->
            Map.put(step, :html, render_step(step, investigation_context))
          end),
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

  defp render_step(%{entry_id: entry_id, state: state}, investigation_context)
       when entry_id in @flow_catalog_entries do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{
        entry_id: entry_id,
        state: state,
        static_flow_step: true,
        flow_entry_id: @flow_entry_id,
        static_flow_context: investigation_context
      },
      []
    )
  end

  defp render_step(%{entry_id: entry_id}, _investigation_context),
    do:
      raise(ArgumentError, "unsupported customer investigation flow child: #{inspect(entry_id)}")
end
