defmodule AccrueAdmin.Storybook.Areas.Recovery do
  @moduledoc "Source-linked map of payment-recovery screens, sections, and investigation flow."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory

  import AdminCatalogStory, only: [area_link: 3]
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.render/1

  def variations,
    do: [%Variation{id: :recovery_analytics, description: "Recovery analytics catalog map"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.recovery-analytics")

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns, :groups, [
        {"Screens",
         [
           area_link("screen.recovery.overview", "Payment recovery overview", "overview_default"),
           area_link("screen.recovery.campaign", "Retry history", "campaign_default")
         ]},
        {"Flows",
         [
           area_link(
             "flow.recovery-campaign-investigation",
             "Investigate a payment retry",
             "recovery_campaign_investigation"
           )
         ]}
      ])

    ~H"""
    <AdminCatalogStory.area_index
      entry_id="area.recovery-analytics"
      intro="Check which payments are waiting for a retry and review earlier attempts."
      groups={@groups}
    />
    """
  end
end
