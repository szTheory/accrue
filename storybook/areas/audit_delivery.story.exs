defmodule AccrueAdmin.Storybook.Areas.AuditDelivery do
  @moduledoc "Event and webhook investigation map with source-linked sections and context-preserving flows."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory

  import AdminCatalogStory, only: [area_link: 3, area_screen: 3]
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.render/1

  def variations,
    do: [%Variation{id: :audit_delivery, description: "Events and webhook evidence map"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.audit-delivery")

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns, :groups, [
        {"Audit Events",
         [
           area_screen("screen.event.collection", "Audit Events", "audit_events/overview"),
           area_screen("screen.event.detail", "Event detail", "audit_events/event_detail"),
           area_link(
             "flow.event-investigation",
             "Trace an invoice payment",
             "event_investigation"
           )
         ]},
        {"Webhooks",
         [
           area_screen("screen.webhook.collection", "Webhook deliveries", "webhooks/overview"),
           area_screen(
             "screen.webhook.detail",
             "Webhook delivery detail",
             "webhooks/webhook_detail"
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
