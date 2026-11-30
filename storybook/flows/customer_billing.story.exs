defmodule AccrueAdmin.Storybook.Flows.CustomerBilling do
  @moduledoc "Static production compositions for customer-to-subscription investigation."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "customer-entry" =>
      {"Find Riverside Dental’s customer record",
       "Search for Riverside Dental and match the billing contact before opening the customer record."},
    "customer-review" =>
      {"Confirm the customer’s billing owner",
       "Check the billing owner and related records so the subscription you open belongs to the customer who contacted you."},
    "subscription-queue" =>
      {"Find the subscription from the request",
       "Open the subscription list for this customer and match the plan and status to the support request."},
    "action-review" =>
      {"Review which subscription will end now",
       "Check the subscription, customer and timing before canceling. This action ends the subscription immediately once it succeeds."},
    "step-up" =>
      {"Verify your identity to cancel",
       "The host asks you to verify your identity before the cancellation can be sent. Check that the request still names the intended subscription."},
    "dispatch" =>
      {"Wait for the cancellation result",
       "The cancellation request is in progress. Wait for a result before sending another request."},
    "confirmed-result" =>
      {"Confirm the subscription ended",
       "Check the recorded outcome and updated subscription status before telling the customer that the cancellation took effect."},
    "pending-result" =>
      {"If the cancellation is still pending",
       "The request is still pending. Check the status again before promising a completed cancellation."},
    "failed-result" =>
      {"If the cancellation fails",
       "Read the recorded failure and check the subscription’s current status before deciding how to help the customer."},
    "uncertain-result" =>
      {"If the cancellation can’t be confirmed",
       "The result could not be confirmed. Check the subscription and recent activity before trying again."},
    "recovery-activity" =>
      {"Look for a cancellation in subscription activity",
       "Look for a recorded cancellation or related change on this subscription. Use that evidence to decide whether further action is needed."},
    "context-return" =>
      {"Return to Riverside Dental’s subscriptions",
       "Use the return link to resume Riverside Dental’s subscription list with the same organization and customer filters."}
  }

  @flow_entry_id "flow.customer-subscription-investigation"
  @flow_catalog_entries [
    "screen.customer.collection",
    "screen.customer.detail",
    "screen.subscription.collection",
    "screen.subscription.detail"
  ]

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
            step
            |> AdminCatalogStory.describe_flow_step(@step_copy)
            |> Map.put(:html, render_step(step, investigation_context, queue_projection))
          end),
        return_href:
          AdminCatalogStory.catalog_story_href(queue_projection.entry_id, %{
            "tab" => queue_projection.tab
          })
      )

    ~H"""
    <section id="flow-customer-subscription" class="psb psb:space-y-6 psb:text-slate-700 psb:dark:text-slate-300" data-flow-entry="flow.customer-subscription-investigation" data-flow-state="journey">
      <AdminCatalogStory.flow_intro title="Investigate a subscription cancellation" text="Riverside Dental asks to cancel a subscription. Match the request to the right plan, then see how to handle each possible outcome." />

      <AdminCatalogStory.flow_step_list steps={@steps} />

      <ol class="psb psb:space-y-6">
        <li :for={step <- @steps} id={step.id} class="psb psb:space-y-2 psb:min-w-0" aria-label={step.title} data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="psb psb:text-base psb:font-semibold">{step.title}</h2>
          <AdminCatalogStory.flow_step_description text={step.description} />
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>

      <section id="flow-customer-subscription-return" class="psb psb:space-y-2 psb:text-sm" aria-label="Recovery and return">
        <a class="psb psb:font-medium psb:text-indigo-600 psb:dark:text-sky-400" href={@return_href} data-catalog-return="screen.subscription.collection">Return to Riverside Dental subscriptions</a>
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
