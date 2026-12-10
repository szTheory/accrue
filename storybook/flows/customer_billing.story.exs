defmodule AccrueAdmin.Storybook.Flows.CustomerBilling do
  @moduledoc "Static production compositions for customer-to-subscription investigation."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "customer-browse" =>
      {"Open Customers",
       "Open the Stripe billing account in the selected organization, then check its billing contact against the support request."},
    "customer-entry" =>
      {"Find Riverside Dental’s customer record",
       "Search by billing@riverside-dental.example and confirm the provider customer ID before opening the record."},
    "customer-review" =>
      {"Confirm the customer’s billing owner",
       "Check the selected organization and the customer’s three subscriptions. Keep each provider ID with its own status and billing period."},
    "subscription-queue" =>
      {"Match the requested subscription",
       "Open this customer’s subscription list and find the past-due provider subscription named in the request. Compare its price and current period with the other services."},
    "action-review" =>
      {"Review which subscription will end now",
       "On the subscription, choose More actions, then Cancel immediately. Confirm that the request names the right subscription and customer before ending access."},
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

  def render(%{tab: nil} = assigns),
    do: AccrueAdmin.Storybook.FlowStory.render_group(assigns, "customer_billing")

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
        return_context: contract.return_context,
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
    <AdminCatalogStory.flow_walkthrough
      entry_id="flow.customer-subscription-investigation"
      id="flow-customer-subscription"
      title="Investigate a subscription cancellation"
      intro="Riverside Dental asks to cancel provider subscription sub_P4mV8kL2qR6nT9. Match it to the past-due record among the customer’s other services, then review each possible outcome."
      return_id="flow-customer-subscription-return"
      return_href={@return_href}
      return_label="Return to Riverside Dental subscriptions"
      steps={@steps}
      return_context={@return_context}
    />
    """
  end

  defp render_step(
         %{id: step_id, entry_id: entry_id, state: state},
         investigation_context,
         queue_projection
       )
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
    |> Floki.parse_fragment!()
    |> AdminCatalogStory.scope_preview_ids(step_id)
    |> Floki.raw_html()
  end

  defp render_step(%{entry_id: entry_id}, _investigation_context, _queue_projection),
    do:
      raise(ArgumentError, "unsupported customer investigation flow child: #{inspect(entry_id)}")
end
