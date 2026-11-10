defmodule AccrueAdmin.Storybook.Areas.AuditDelivery do
  @moduledoc "Event and webhook investigation map with source-linked sections and context-preserving flows."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc, do: "Source-linked event and webhook delivery sections, screens, and recovery flows."
  def function, do: &__MODULE__.render/1
  def navigation, do: [{:audit_delivery, "Audit and delivery", nil}]

  def variations,
    do: [%Variation{id: :audit_delivery, description: "Events and webhook evidence map"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.audit-delivery")

  def render(assigns) do
    area = AdminCatalog.entry!("area.audit-delivery")

    screens =
      AdminCatalog.entries()
      |> Enum.filter(&(&1.tier == "Screen" and &1.parent_id == area.id))

    flows =
      AdminCatalog.entries()
      |> Enum.filter(&(&1.tier == "Flow" and &1.parent_id == area.id))

    assigns =
      Phoenix.Component.assign(assigns,
        area: area,
        sections: area.section_records,
        screens: screens,
        flows: flows
      )

    ~H"""
    <section id={@area.id} class="ax-stack-lg" data-catalog-entry={@area.id} data-catalog-state="catalog" data-catalog-tier="Area">
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">{@area.audience}</p>
        <h1 class="ax-heading-xl">Audit and delivery</h1>
        <p class="ax-body">{@area.job}</p>
        <p class="ax-body-sm">A stored event and delivery record are local evidence; they do not establish provider receipt or processing.</p>
        <p class="ax-body-sm">Static scenarios do not establish mounted authorization, current provider state, or operator comprehension.</p>
      </header>

      <section class="ax-card ax-stack-sm" aria-label="Audit and delivery screens">
        <h2 class="ax-heading-md">Screens</h2>
        <a :for={screen <- @screens} href={screen_href(screen.id)} data-catalog-child={screen.id}>{screen.job}</a>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Audit and delivery flows">
        <h2 class="ax-heading-md">Flows</h2>
        <a :for={flow <- @flows} href={flow_href(flow.id)} data-catalog-child={flow.id}>{flow.job}</a>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Audit and delivery sections">
        <h2 class="ax-heading-md">Sections and source anchors</h2>
        <section :for={section <- @sections} id={section.anchor} class="ax-stack-sm" data-catalog-section={section.id} data-source-path={section.source_ref.path} data-source-anchor={section.source_anchor} aria-label={section.label}>
          <h3 class="ax-heading">{section.label}</h3>
          <p>{section.job}</p>
          <code>{section.source_ref.path} · {section.source_ref.locator}</code>
        </section>
      </section>
    </section>
    """
  end

  defp screen_href("screen.event.collection"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("screen.event.collection"), %{
        "tab" => "event_collection_default"
      })

  defp screen_href("screen.event.detail"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("screen.event.detail"), %{
        "tab" => "event_detail_default"
      })

  defp screen_href("screen.webhook.collection"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("screen.webhook.collection"), %{
        "tab" => "webhook_collection_default"
      })

  defp screen_href("screen.webhook.detail"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("screen.webhook.detail"), %{
        "tab" => "webhook_detail_default"
      })

  defp flow_href("flow.event-investigation"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("flow.event-investigation"), %{
        "tab" => "event_investigation"
      })

  defp flow_href("flow.webhook-recovery"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("flow.webhook-recovery"), %{
        "tab" => "webhook_recovery"
      })
end
