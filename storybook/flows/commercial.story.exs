defmodule AccrueAdmin.Storybook.Flows.Commercial do
  @moduledoc "Static production compositions for coupon and promotion-code review flows."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "coupon-browse" =>
      {"Open Coupons", "Choose Coupons in the sidebar. The list opens on valid coupons."},
    "coupon-entry" =>
      {"Find the annual-plan coupon",
       "Choose All under Validity and search for Annual discount. The list shows it’s invalid. Open the coupon to check how long the discount lasts."},
    "coupon-review" =>
      {"Check the discount and when it applies",
       "The coupon is invalid for new redemptions. The $15 discount lasts for 12 months after it’s applied."},
    "promotion-code-browse" =>
      {"Open Promotion codes",
       "Choose Promotion codes in the sidebar. The list opens on active codes."},
    "promotion-code-entry" =>
      {"Find the code the customer entered",
       "Choose All under Status, then search for ANNUAL15 and match the code the customer entered at checkout."},
    "promotion-code-review" =>
      {"Check whether ANNUAL15 can still be used",
       "ANNUAL15 is inactive. The linked coupon shows the $15 discount the customer expected."}
  }

  def function, do: &__MODULE__.render/1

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

  def render(%{tab: nil} = assigns),
    do: AccrueAdmin.Storybook.FlowStory.render_group(assigns, "commercial")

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

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        title: title,
        contract: contract,
        intro:
          if(flow_id == "flow.coupon-review",
            do:
              "A Cedar Practice Software customer asks if they can still use the annual-plan discount and how long it lasts once applied.",
            else:
              "A customer entered ANNUAL15 at checkout and the discount didn’t apply. Check the code’s status and which discount it belongs to."
          ),
        steps: steps
      )

    ~H"""
    <AdminCatalogStory.flow_walkthrough
      entry_id={@flow_id}
      title={@title}
      intro={@intro}
      show_return_link?={false}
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

  defp render_step(%{id: step_id, entry_id: entry_id, state: state}) do
    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state, static_flow_step: true, preview_step_id: step_id},
      []
    )
    |> Floki.parse_fragment!()
    |> AdminCatalogStory.scope_preview_ids(step_id)
    |> Floki.raw_html()
  end
end
