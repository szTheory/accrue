defmodule AccrueAdmin.Storybook.Flows.Commercial do
  @moduledoc "Static production compositions for coupon and promotion-code review flows."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "coupon-entry" =>
      {"Find the coupon",
       "Start with the coupon name or ID from the discount question. Match the stored record before opening the detail."},
    "coupon-review" =>
      {"Check the discount terms",
       "Review the amount or percentage, how long the discount lasts and any expiry or redemption limit. Use those terms to explain how the coupon is configured."},
    "coupon-return" =>
      {"Return to coupons",
       "Return to the same coupon list to continue checking discount definitions."},
    "promotion-code-entry" =>
      {"Find the promotion code",
       "Search for the exact code the customer entered. Check whether you are viewing active codes or all codes before ruling out a match."},
    "promotion-code-review" =>
      {"Check whether the code can be used",
       "Review the active status, parent coupon, expiry and recorded redemption count. Check any recorded restrictions before advising the customer."},
    "promotion-code-return" =>
      {"Return to promotion codes",
       "Go back to the same code results to continue the investigation."}
  }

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

    steps =
      Enum.map(contract.steps, fn step ->
        step
        |> AdminCatalogStory.describe_flow_step(@step_copy)
        |> Map.put(:html, render_step(step))
      end)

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
        intro:
          if(flow_id == "flow.coupon-review",
            do: "Find the coupon from a discount question and check its recorded terms.",
            else: "Look up the code a customer tried and check its status, discount and limits."
          ),
        steps: steps
      )

    ~H"""
    <section id={@flow_id} class="ax-stack-lg" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="ax-stack-sm">
        <h1 class="ax-heading-xl">{@title}</h1>
        <p class="ax-body">{@intro}</p>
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
