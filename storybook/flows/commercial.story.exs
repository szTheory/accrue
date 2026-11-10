defmodule AccrueAdmin.Storybook.Flows.Commercial do
  @moduledoc "Static production compositions for coupon and promotion-code review flows."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc, do: "Commercial review compositions with explicit source and evidence limits."
  def function, do: &__MODULE__.render/1

  def navigation do
    [
      {:coupon_review, "Coupon review", nil},
      {:promotion_code_review, "Promotion-code review", nil}
    ]
  end

  def variations do
    [
      %Variation{id: :coupon_review, description: "Coupon review journey"},
      %Variation{id: :promotion_code_review, description: "Promotion-code review journey"}
    ]
  end

  def coverage_rows do
    ["flow.coupon-review", "flow.promotion-code-review"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  def render(assigns) do
    flow_id = resolve_flow(assigns)
    contract = AdminCatalog.entry!(flow_id).flow_contract
    steps = Enum.map(contract.steps, &Map.put(&1, :html, render_step(&1)))
    title = if flow_id == "flow.coupon-review", do: "Coupon review", else: "Promotion-code review"

    return_label =
      if flow_id == "flow.coupon-review",
        do: "Return to coupon results in the same story scope",
        else: "Return to promotion-code results in the same story scope"

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        title: title,
        return_label: return_label,
        contract: contract,
        steps: steps
      )

    ~H"""
    <section id={@flow_id} class="ax-stack-lg" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="ax-stack-sm">
        <h1 class="ax-heading-xl">{@title}</h1>
        <p class="ax-body">{@contract.scope}</p>
      </header>

      <ol class="ax-stack-lg ax-flow-steps">
        <li :for={step <- @steps} id={step.id} class="ax-stack-sm ax-flow-step" data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="ax-heading-md">{step.decision}</h2>
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>

      <section class="ax-card ax-stack-sm" aria-label="Recovery and return">
        <h2 class="ax-heading-md">Recovery and return</h2>
        <p>{@contract.recovery}</p>
        <a href={AdminCatalogStory.return_story_href(@contract.return_context)} data-catalog-return={@contract.return_context.entry_id}>{@return_label}</a>
      </section>
    </section>
    """
  end

  defp resolve_flow(%{entry_id: entry_id})
       when entry_id in ["flow.coupon-review", "flow.promotion-code-review"],
       do: entry_id

  defp resolve_flow(%{tab: tab}) when tab in [:coupon_review, "coupon_review"],
    do: "flow.coupon-review"

  defp resolve_flow(%{tab: tab}) when tab in [:promotion_code_review, "promotion_code_review"],
    do: "flow.promotion-code-review"

  defp resolve_flow(_assigns), do: "flow.coupon-review"

  defp render_step(%{entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state, static_flow_step: true},
      []
    )
  end
end
