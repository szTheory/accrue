defmodule AccrueAdmin.Storybook.Areas.Recovery do
  @moduledoc "Source-linked map of payment-recovery screens, sections, and investigation flow."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.render/1
  def navigation, do: [{:recovery_analytics, "Recovery analytics"}]

  def variations,
    do: [%Variation{id: :recovery_analytics, description: "Recovery analytics catalog map"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.recovery-analytics")

  def render(assigns) do
    area = AdminCatalog.entry!("area.recovery-analytics")

    children =
      Enum.filter(
        AdminCatalog.entries(),
        &(&1.parent_id == area.id and &1.tier in ["Screen", "Flow"])
      )

    assigns =
      Phoenix.Component.assign(assigns,
        area: area,
        sections: area.section_records,
        screens: Enum.filter(children, &(&1.tier == "Screen")),
        flows: Enum.filter(children, &(&1.tier == "Flow"))
      )

    ~H"""
    <section id={@area.id} class="ax-stack-lg" data-catalog-entry={@area.id} data-catalog-state="catalog" data-catalog-tier="Area">
      <header class="ax-stack-sm">
        <h1 class="ax-heading-xl">Payment recovery</h1>
        <p class="ax-body">Check what is waiting for a retry and review the attempts already recorded.</p>
      </header>

      <section class="ax-card ax-stack-sm" aria-label="Recovery screens">
        <h2 class="ax-heading-md">Screens</h2>
        <a :for={screen <- @screens} href={screen_href(screen.id)} data-catalog-child={screen.id}>{screen.job}</a>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Recovery investigation flows">
        <h2 class="ax-heading-md">Flows</h2>
        <a :for={flow <- @flows} href={flow_href(flow.id)} data-catalog-child={flow.id}>{flow.job}</a>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Recovery source sections">
        <h2 class="ax-heading-md">Sections</h2>
        <section :for={section <- @sections} id={section.anchor} class="ax-stack-sm" data-catalog-section={section.id} data-source-path={section.source_ref.path} data-source-anchor={section.source_anchor} aria-label={section.label}>
          <h3 class="ax-heading">{section.label}</h3>
          <p>{section.job}</p>
        </section>
      </section>
    </section>
    """
  end

  defp screen_href("screen.recovery.overview"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("screen.recovery.overview"), %{
        "tab" => "overview_default"
      })

  defp screen_href("screen.recovery.campaign"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("screen.recovery.campaign"), %{
        "tab" => "campaign_default"
      })

  defp flow_href("flow.recovery-campaign-investigation"),
    do:
      AdminCatalogStory.area_child_href(
        AdminCatalog.entry!("flow.recovery-campaign-investigation"),
        %{"tab" => "recovery_campaign_investigation"}
      )
end
