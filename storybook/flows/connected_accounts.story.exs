defmodule AccrueAdmin.Storybook.Flows.ConnectedAccounts do
  @moduledoc "Static connected-account compositions through the production renderers."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "connected-account-entry" =>
      {"Find the connected account",
       "Match the connected-account ID and owner reference to the support case before opening the account."},
    "connected-account-evidence" =>
      {"Check account readiness",
       "Read the stored capabilities and outstanding requirements to see what needs attention. Check the local fee policy if the case also involves a fee."},
    "connected-account-review-override" =>
      {"Review the platform fee override",
       "Confirm which account the override would apply to, the fee in effect, and the default fee it would replace."},
    "connected-account-return" =>
      {"Return to connected accounts",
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
    <section id={@flow_id} class="ax-stack-lg" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="ax-stack-sm">
        <h1 class="ax-heading-xl">Connected-account investigation</h1>
        <p class="ax-body">Review the stored account details, then return to the same results.</p>
      </header>

      <AdminCatalogStory.flow_step_list steps={@steps} />

      <ol class="ax-stack-lg ax-flow-steps">
        <li :for={step <- @steps} id={step.id} class="ax-stack-sm ax-flow-step" data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="ax-heading-md">{step.title}</h2>
          <AdminCatalogStory.flow_step_description text={step.description} />
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>

      <section class="ax-card ax-stack-sm" aria-label="Recovery and return">
        <h2 class="ax-heading-md">Return to accounts</h2>
        <p>{@contract.recovery}</p>
        <a href={AdminCatalogStory.return_story_href(@contract.return_context)} data-catalog-return={@contract.return_context.entry_id}>{@contract.return_context.label}</a>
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
