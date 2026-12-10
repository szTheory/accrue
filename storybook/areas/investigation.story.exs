defmodule AccrueAdmin.Storybook.Areas.Investigation do
  @moduledoc """
  Subscription investigation area entry linked to its existing production-backed screen.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory

  import AdminCatalogStory, only: [area_screen: 3]

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns, :groups, [
        {"Screens",
         [
           area_screen(
             "screen.subscription.detail",
             "Subscription detail",
             "subscriptions/subscription_detail"
           )
         ]}
      ])

    ~H"""
    <AdminCatalogStory.area_index
      entry_id="area.subscription-investigation"
      id="subscription-investigation"
      intro="Check a subscription’s status and billing details."
      groups={@groups}
    >
      <:reference>
        <p id="subscription-investigation-audit">Billing activity on the subscription detail</p>
      </:reference>
    </AdminCatalogStory.area_index>
    """
  end
end
