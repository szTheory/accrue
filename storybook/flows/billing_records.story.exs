defmodule AccrueAdmin.Storybook.Flows.BillingRecords do
  @moduledoc "Static production compositions for ordered invoice investigation."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc,
    do:
      "Invoice review and return flow with production compositions and explicit evidence limits."

  def function, do: &__MODULE__.render/1
  def navigation, do: [{:invoice_journey, "Invoice investigation", nil}]

  def variations,
    do: [%Variation{id: :invoice_journey, description: "Invoice investigation journey"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("flow.invoice-investigation")

  def render(assigns) do
    contract = AdminCatalog.entry!("flow.invoice-investigation").flow_contract
    steps = Enum.map(contract.steps, &Map.put(&1, :html, render_step(&1)))

    assigns =
      Phoenix.Component.assign(assigns,
        steps: steps,
        return_href: contract.return_context.href,
        return_entry_id: contract.return_context.entry_id
      )

    ~H"""
    <section id="flow-invoice-investigation" class="ax-stack-lg" data-flow-entry="flow.invoice-investigation" data-flow-state="journey">
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">Billing support · current Admin is not the billed owner</p>
        <h1 class="ax-heading-xl">Invoice investigation</h1>
        <p class="ax-body">Review the target, owner scope, stored invoice facts and available evidence before describing a supported action or its result.</p>
      </header>
      <ol class="ax-stack-lg">
        <li :for={step <- @steps} id={step.id} class="ax-card ax-stack-sm" data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="ax-heading-md">{step.decision}</h2>
          <p class="ax-body-sm">Catalog record: <code>{step.entry_id}</code> · state: <code>{step.state}</code></p>
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>
      <section class="ax-card ax-stack-sm" aria-label="Invoice recovery and return">
        <h2 class="ax-heading-md">Recovery and return</h2>
        <p>Keep missing or stale evidence unknown. Check the responsible support or processor path, and do not infer a payment result from an invoice projection.</p>
        <a href={@return_href} data-catalog-return={@return_entry_id}>Return to the invoice queue in the same owner scope</a>
      </section>
      <p class="ax-body-sm">These are static production renderings. They do not submit events, perform step-up, dispatch actions, persist changes, establish mounted authorization, or prove provider outcomes.</p>
    </section>
    """
  end

  defp render_step(%{entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state},
      []
    )
  end
end
