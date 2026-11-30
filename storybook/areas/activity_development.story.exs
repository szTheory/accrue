defmodule AccrueAdmin.Storybook.Areas.ActivityDevelopment do
  @moduledoc "Source-linked map of Recent activity, development screens, and their bounded review flow."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory

  import AdminCatalogStory, only: [area_link: 3, area_link: 4]
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.render/1

  def variations,
    do: [
      %Variation{id: :activity_development, description: "Activity and development catalog map"}
    ]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.activity-development")

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns, :groups, [
        {"Screens",
         [
           area_link(
             "screen.activity-development.dashboard",
             "Recent activity",
             "screen_activity_development_dashboard_success",
             state: "success"
           ),
           area_link("screen.development.clock", "Test clock", "screen_development_clock_success",
             state: "success"
           ),
           area_link(
             "screen.development.email-preview",
             "Email preview",
             "screen_development_email_preview_success",
             state: "success"
           ),
           area_link(
             "screen.development.webhook-fixtures",
             "Webhook fixtures",
             "screen_development_webhook_fixtures_success",
             state: "success"
           ),
           area_link(
             "screen.development.component-kitchen",
             "Component kitchen",
             "screen_development_component_kitchen_success",
             state: "success"
           ),
           area_link(
             "screen.development.fake-inspect",
             "Fake processor state",
             "screen_development_fake_inspect_success",
             state: "success"
           )
         ]},
        {"Flows",
         [
           area_link(
             "flow.activity-development-review",
             "Review recent billing activity",
             "activity_development_review"
           ),
           area_link(
             "flow.development-tool-inspection",
             "Inspect a development tool",
             "development_tool_inspection"
           )
         ]}
      ])

    ~H"""
    <AdminCatalogStory.area_index
      entry_id="area.activity-development"
      intro="Follow a billing event or open a development tool."
      groups={@groups}
    />
    """
  end
end
