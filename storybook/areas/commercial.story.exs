defmodule AccrueAdmin.Storybook.Areas.Commercial do
  @moduledoc "Coupon and promotion-code catalog map with source-backed section anchors."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory

  import AdminCatalogStory, only: [area_link: 3, area_screen: 3]
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.render/1
  def variations, do: [%Variation{id: :commercial, description: "Coupon and code catalog map"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.commercial")

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns, :groups, [
        {"Coupons",
         [
           area_screen("screen.coupon.collection", "Coupons", "coupons/overview"),
           area_screen("screen.coupon.detail", "Coupon detail", "coupons/coupon_detail"),
           area_link("flow.coupon-review", "Check an annual-plan discount", "coupon_review")
         ]},
        {"Promotion codes",
         [
           area_screen(
             "screen.promotion-code.collection",
             "Promotion codes",
             "promotion_codes/overview"
           ),
           area_screen(
             "screen.promotion-code.detail",
             "Promotion code detail",
             "promotion_codes/promotion_code_detail"
           ),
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
