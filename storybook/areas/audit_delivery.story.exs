defmodule AccrueAdmin.Storybook.Areas.AuditDelivery do
  @moduledoc "Event and webhook investigation map with source-linked sections and context-preserving flows."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory

  import AdminCatalogStory, only: [area_link: 3]
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.render/1

  def variations,
    do: [%Variation{id: :audit_delivery, description: "Events and webhook evidence map"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.audit-delivery")

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns, :groups, [
        {"Screens",
         [
           area_link("screen.event.collection", "Audit Events", "event_collection_default"),
           area_link("screen.event.detail", "Event detail", "event_detail_default"),
           area_link(
             "screen.webhook.collection",
             "Webhook deliveries",
             "webhook_collection_default"
           ),
           area_link("screen.webhook.detail", "Webhook delivery detail", "webhook_detail_default")
         ]},
        {"Flows",
         [
           area_link(
             "flow.event-investigation",
             "Trace an invoice payment",
             "event_investigation"
           ),
           area_link(
             "flow.webhook-recovery",
             "Review a failed webhook delivery",
             "webhook_recovery"
           )
         ]}
      ])

    ~H"""
    <AdminCatalogStory.area_index
      entry_id="area.audit-delivery"
      intro="Trace a billing event to its record or follow up on a failed webhook delivery."
      groups={@groups}
    />
    """
  end
end
