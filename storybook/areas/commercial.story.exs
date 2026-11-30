defmodule AccrueAdmin.Storybook.Areas.Commercial do
  @moduledoc "Coupon and promotion-code catalog map with source-backed section anchors."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory

  import AdminCatalogStory, only: [area_link: 3]
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.render/1
  def variations, do: [%Variation{id: :commercial, description: "Coupon and code catalog map"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.commercial")

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns, :groups, [
        {"Screens",
         [
           area_link("screen.coupon.collection", "Coupons", "coupon_collection_default"),
           area_link("screen.coupon.detail", "Coupon detail", "coupon_detail_default"),
           area_link(
             "screen.promotion-code.collection",
             "Promotion codes",
             "promotion_collection_default"
           ),
           area_link(
             "screen.promotion-code.detail",
             "Promotion code detail",
             "promotion_detail_default"
           )
         ]},
        {"Flows",
         [
           area_link("flow.coupon-review", "Check an annual-plan discount", "coupon_review"),
           area_link(
             "flow.promotion-code-review",
             "Check a promotion code",
             "promotion_code_review"
           )
         ]}
      ])

    ~H"""
    <AdminCatalogStory.area_index
      entry_id="area.commercial"
      intro="Look up the terms of a coupon or help a customer who tried a promotion code."
      groups={@groups}
    />
    """
  end
end
