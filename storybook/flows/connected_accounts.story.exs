defmodule AccrueAdmin.Storybook.Flows.ConnectedAccounts do
  @moduledoc "Static connected-account compositions through the production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "connected-account-entry" =>
      {"Match the account to the support case",
       "Match the connected-account ID and owner reference to the support case before opening the account."},
    "connected-account-evidence" =>
      {"Check what the account needs",
       "Read the stored capabilities and outstanding requirements to see what needs attention. Check the local fee policy if the case also involves a fee."},
    "connected-account-review-override" =>
      {"Review the fee override for this account",
       "Confirm which account the override would apply to, the fee in effect, and the default fee it would replace."},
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
    <section id={@flow_id} class="psb psb:space-y-6 psb:text-slate-700 psb:dark:text-slate-300" data-flow-entry={@flow_id} data-flow-state="journey">
      <AdminCatalogStory.flow_intro title="Check a connected account" text="When a seller asks why their account needs attention, look up the account and check its capabilities, requirements and fee settings." />

      <AdminCatalogStory.flow_step_list steps={@steps} />

      <ol class="psb psb:space-y-6">
        <li :for={step <- @steps} id={step.id} class="psb psb:space-y-2 psb:min-w-0" data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="psb psb:text-base psb:font-semibold">{step.title}</h2>
          <AdminCatalogStory.flow_step_description text={step.description} />
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>

      <section class="psb psb:space-y-2 psb:text-sm" aria-label="Recovery and return">
        <a class="psb psb:font-medium psb:text-indigo-600 psb:dark:text-sky-400" href={AdminCatalogStory.return_story_href(@contract.return_context)} data-catalog-return={@contract.return_context.entry_id}>Open the Connect results</a>
      </section>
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
      %{entry_id: entry_id, state: state, static_flow_step: true},
      []
    )
  end
end
