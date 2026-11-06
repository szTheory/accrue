defmodule AccrueAdmin.Storybook.Flows.BillingRecords do
  @moduledoc "Static production compositions for ordered invoice and payment investigation."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc,
    do:
      "Invoice and payment review flows with production compositions and explicit evidence limits."

  def function, do: &__MODULE__.render/1

  def navigation,
    do: [
      {:invoice_journey, "Invoice investigation", nil},
      {:payment_journey, "Payment and refund", nil}
    ]

  def variations,
    do: [
      %Variation{id: :invoice_journey, description: "Invoice investigation journey"},
      %Variation{id: :payment_journey, description: "Payment and refund investigation journey"}
    ]

  def coverage_rows do
    ["flow.invoice-investigation", "flow.payment-investigation"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  def render(assigns) do
    flow_id = resolve_flow(assigns)
    contract = AdminCatalog.entry!(flow_id).flow_contract
    steps = Enum.map(contract.steps, &Map.put(&1, :html, render_step(&1)))
    payment? = flow_id == "flow.payment-investigation"

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        title:
          if(payment?, do: "Payment and refund investigation", else: "Invoice investigation"),
        intro:
          if(payment?,
            do:
              "Verify local and provider identity, processor capability and amount before a reviewed refund; then classify the outcome honestly.",
            else:
              "Review the target, owner scope, stored invoice facts and available evidence before describing a supported action or its result."
          ),
        recovery:
          if(payment?,
            do:
              "For an uncertain result, inspect scoped charge activity and provider evidence before deciding whether another action is needed. Do not retry automatically.",
            else:
              "Keep missing or stale evidence unknown. Check the responsible support or processor path, and do not infer a payment result from an invoice projection."
          ),
        return_label:
          if(payment?,
            do: "Return to payments in the same owner scope",
            else: "Return to the invoice queue in the same owner scope"
          ),
        steps: steps,
        return_href: contract.return_context.href,
        return_entry_id: contract.return_context.entry_id
      )

    ~H"""
    <section id={@flow_id} class="ax-stack-lg" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">Billing support · current Admin is not the billed owner</p>
        <h1 class="ax-heading-xl">{@title}</h1>
        <p class="ax-body">{@intro}</p>
      </header>
      <ol class="ax-stack-lg">
        <li :for={step <- @steps} id={step.id} class="ax-card ax-stack-sm" data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="ax-heading-md">{step.decision}</h2>
          <p class="ax-body-sm">Catalog record: <code>{step.entry_id}</code> · state: <code>{step.state}</code></p>
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>
      <section class="ax-card ax-stack-sm" aria-label="Recovery and return">
        <h2 class="ax-heading-md">Recovery and return</h2>
        <p>{@recovery}</p>
        <a href={@return_href} data-catalog-return={@return_entry_id}>{@return_label}</a>
      </section>
      <p class="ax-body-sm">These are static production renderings. They do not submit events, perform step-up, dispatch actions, persist changes, establish mounted authorization, or prove provider outcomes.</p>
    </section>
    """
  end

  defp resolve_flow(%{entry_id: entry_id})
       when entry_id in ["flow.invoice-investigation", "flow.payment-investigation"], do: entry_id

  defp resolve_flow(%{tab: :payment_journey}), do: "flow.payment-investigation"
  defp resolve_flow(%{tab: "payment_journey"}), do: "flow.payment-investigation"
  defp resolve_flow(_assigns), do: "flow.invoice-investigation"

  defp render_step(%{entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state},
      []
    )
  end
end
