defmodule AccrueAdmin.Storybook.Flows.Commercial do
  @moduledoc "Static production compositions for coupon and promotion-code review flows."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "coupon-entry" =>
      {"Find the annual-plan coupon",
       "Open Annual discount from the search results for Cedar Practice Software’s annual-plan offer."},
    "coupon-review" =>
      {"Check the discount and when it applies",
       "Check the $15 discount, its duration and the coupon’s current status before replying to the customer."},
    "coupon-return" =>
      {"Return to the same coupon results",
       "Go back to the results for Annual discount to keep the offer in view."},
    "promotion-code-entry" =>
      {"Find the code the customer entered",
       "Search for ANNUAL15 and check the result against the code the customer used at checkout."},
    "promotion-code-review" =>
      {"Check whether ANNUAL15 can still be used",
       "Check whether the code is active, when it expires and how often it has been used. Open the linked coupon to check the discount terms."},
    "promotion-code-return" =>
      {"Return to the same promotion-code results",
       "Go back to the results for ANNUAL15 to continue the checkout investigation."}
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

    title =
      if flow_id == "flow.coupon-review",
        do: "Check an annual-plan discount",
        else: "Investigate the ANNUAL15 code"

    return_label =
      if flow_id == "flow.coupon-review",
        do: "Open the coupon results",
        else: "Open the promotion-code results"

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        title: title,
        return_label: return_label,
        contract: contract,
        intro:
          if(flow_id == "flow.coupon-review",
            do:
              "A Cedar Practice Software customer asks whether the annual-plan discount still applies.",
            else:
              "A customer tried ANNUAL15 at checkout. Check the code and the coupon that sets its discount."
          ),
        steps: steps
      )

    ~H"""
    <AdminCatalogStory.flow_walkthrough
      entry_id={@flow_id}
      title={@title}
      intro={@intro}
      return_label={@return_label}
      steps={@steps}
      return_context={@contract.return_context}
    />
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
