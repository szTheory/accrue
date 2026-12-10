defmodule AccrueAdmin.Storybook.Flows.ConnectedAccounts do
  @moduledoc "Static connected-account compositions through the production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "connected-account-entry" =>
      {"Find Harbor Market’s Stripe account",
       "Match the Stripe account ID and Harbor Market owner to the case before opening the account."},
    "connected-account-evidence" =>
      {"Check why charges are disabled",
       "Payouts are enabled, but charges are not. Confirm the outstanding external account requirement and the stored fee policy before replying."},
    "connected-account-review-override" =>
      {"Review the fee override for this account",
       "Confirm the 1.5% override applies to this Stripe account, then compare its $100.00 fee preview with the default before proposing a change."},
    "connected-account-return" =>
      {"Return to the same Connect results",
       "Go back to the same Connect results so you can continue reviewing accounts in that list."}
  }

  def function, do: &__MODULE__.render/1
  def navigation, do: []

  def variations,
    do: [
      %Variation{
        id: :connected_account_investigation,
        description: "Connected-account list, detail, and scoped return"
      }
    ]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("flow.connected-account-investigation")

  def render(%{tab: nil} = assigns),
    do: AccrueAdmin.Storybook.FlowStory.render_group(assigns, "connected_accounts")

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
      title="Check a connected account"
      intro="Harbor Market asks why it can receive payouts but cannot accept charges. Match its Stripe account, review the outstanding bank-account requirement and fee policy, then return to the same Connect results."
      return_label="Open the Connect results"
      steps={@steps}
      return_context={@contract.return_context}
    />
    """
  end

  defp resolve_flow(%{entry_id: "flow.connected-account-investigation"}),
    do: "flow.connected-account-investigation"

  defp resolve_flow(%{tab: tab})
       when tab in [:connected_account_investigation, "connected_account_investigation"],
       do: "flow.connected-account-investigation"

  defp resolve_flow(_assigns), do: "flow.connected-account-investigation"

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
