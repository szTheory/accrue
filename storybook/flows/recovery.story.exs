defmodule AccrueAdmin.Storybook.Flows.Recovery do
  @moduledoc "Static recovery investigation compositions through production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "recovery-overview" =>
      {"Find Riverside Dental’s payment in retry",
       "The $125 subscription payment is past due after a card decline. Check the next retry, then open its campaign history."},
    "campaign-history" =>
      {"Check the recorded retry attempt",
       "Confirm the subscription and open invoice amount, then review when the campaign started and its recorded email attempt."},
    "recovery-return" =>
      {"Return to the same reporting window",
       "Go back to the overview in the same reporting window to continue comparing subscriptions."}
  }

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

  def render(%{tab: nil} = assigns),
    do: AccrueAdmin.Storybook.FlowStory.render_group(assigns, "recovery")

  def render(assigns) do
    flow_id = resolve_flow(assigns)
    contract = AdminCatalog.entry!(flow_id).flow_contract

    steps =
      Enum.map(contract.steps, fn step ->
        step
        |> AdminCatalogStory.describe_flow_step(@step_copy)
        |> Map.put(:html, render_step(step))
      end)

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        contract: contract,
        steps: steps
      )

    ~H"""
    <AdminCatalogStory.flow_walkthrough
      entry_id={@flow_id}
      title="Investigate a payment retry"
      intro="Riverside Dental asks why its $125 subscription payment is still past due. Check the retry queue, review the stored campaign history, then return to the same reporting window."
      steps={@steps}
      return_context={@contract.return_context}
    />
    """
  end

  defp resolve_flow(%{entry_id: "flow.recovery-campaign-investigation"}),
    do: "flow.recovery-campaign-investigation"

  defp resolve_flow(%{tab: tab})
       when tab in [:recovery_campaign_investigation, "recovery_campaign_investigation"],
       do: "flow.recovery-campaign-investigation"

  defp resolve_flow(_assigns), do: "flow.recovery-campaign-investigation"

  defp render_step(%{id: step_id, entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state, static_flow_step: true},
      []
    )
    |> Floki.parse_fragment!()
    |> AdminCatalogStory.scope_preview_ids(step_id)
    |> Floki.raw_html()
  end
end
