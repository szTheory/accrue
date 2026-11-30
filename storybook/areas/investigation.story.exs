defmodule AccrueAdmin.Storybook.Areas.Investigation do
  @moduledoc """
  Subscription investigation area entry linked to its existing production-backed screen.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory

  def navigation do
    [{:subscription_detail, "Subscription detail"}]
  end

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns,
        screen: AccrueAdmin.Dev.AdminCatalog.entry!("screen.subscription.detail")
      )

    ~H"""
    <section
      id="subscription-investigation"
      class="ax-stack-lg"
      data-catalog-entry="area.subscription-investigation"
      data-catalog-state="catalog"
      data-catalog-tier="Area"
    >
      <header class="ax-stack-sm">
        <h1 class="ax-heading-xl">Subscription investigation</h1>
        <p class="ax-body">Check the subscription status and billing details before choosing what to do next.</p>
      </header>
      <a href={AdminCatalogStory.area_child_href(@screen)} data-catalog-child={@screen.id}>
        Open subscription detail
      </a>
    </section>
    """
  end
end
