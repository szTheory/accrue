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

    queue_projection =
      AdminCatalogCustomerBillingScenarios.investigation_queue_projection()

    investigation_context = %{
      fixture: AdminCatalogCustomerBillingScenarios.ordinary_investigation_fixture(),
      owner_scope: AdminCatalogCustomerBillingScenarios.owner_scope()
    }

    assigns =
      Phoenix.Component.assign(assigns,
        steps:
          Enum.map(contract.steps, fn step ->
            Map.put(step, :html, render_step(step, investigation_context, queue_projection))
          end),
        return_href:
          AdminCatalogStory.catalog_story_href(queue_projection.entry_id, %{
            "tab" => queue_projection.tab
          })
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
        <p>For an unconfirmed outcome, inspect scoped activity before deciding whether another action is needed. Return to the Riverside all-subscriptions view with the organization and customer filters intact.</p>
        <a href={@return_href} data-catalog-return="screen.subscription.collection">Return to Riverside Dental subscriptions</a>
      </section>

    </section>
    """
  end

  defp render_step(%{entry_id: entry_id, state: state}, investigation_context, queue_projection)
       when entry_id in @flow_catalog_entries do
    step_context =
      if entry_id == queue_projection.entry_id and to_string(state) == queue_projection.state do
        Map.put(investigation_context, :queue_projection, queue_projection)
      else
        investigation_context
      end

    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{
        entry_id: entry_id,
        state: state,
        static_flow_step: true,
        flow_entry_id: @flow_entry_id,
        static_flow_context: step_context
      },
      []
    )
  end

  defp render_step(%{entry_id: entry_id}, _investigation_context, _queue_projection),
    do:
      raise(ArgumentError, "unsupported customer investigation flow child: #{inspect(entry_id)}")
end
