defmodule AccrueAdmin.Storybook.Areas.ActivityDevelopment do
  @moduledoc "Source-linked map of Recent activity, development screens, and their bounded review flow."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc, do: "Recent activity and development tools with source-linked screens and flows."
  def function, do: &__MODULE__.render/1
  def navigation, do: [{:activity_development, "Recent activity and development"}]

  def variations,
    do: [
      %Variation{id: :activity_development, description: "Activity and development catalog map"}
    ]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.activity-development")

  def render(assigns) do
    area = AdminCatalog.entry!("area.activity-development")

    children =
      Enum.filter(
        AdminCatalog.entries(),
        &(&1.parent_id == area.id and &1.tier in ["Screen", "Flow"])
      )

    assigns =
      Phoenix.Component.assign(assigns,
        area: area,
        sections: area.section_records,
        source_dispositions: area.source_dispositions,
        screens: Enum.filter(children, &(&1.tier == "Screen")),
        flows: Enum.filter(children, &(&1.tier == "Flow"))
      )

    ~H"""
    <section id={@area.id} class="ax-stack-lg" data-catalog-entry={@area.id} data-catalog-state="catalog" data-catalog-tier="Area">
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">{@area.audience}</p>
        <h1 class="ax-heading-xl">Recent activity and development</h1>
        <p class="ax-body">{@area.job}</p>
        <p class="ax-body-sm">Recent activity represents local event records; development stories use deterministic assigns without provider calls or mounted actions.</p>
        <p class="ax-body-sm">Static stories do not establish host authorization, provider freshness, adopter preference, or operator comprehension.</p>
      </header>

      <section class="ax-card ax-stack-sm" aria-label="Activity and development screens">
        <h2 class="ax-heading-md">Screens</h2>
        <a :for={screen <- @screens} href={screen_href(screen)} data-catalog-child={screen.id} data-catalog-state={default_state(screen)}>{screen.job}</a>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Activity and development flows">
        <h2 class="ax-heading-md">Flows</h2>
        <a :for={flow <- @flows} href={flow_href(flow)} data-catalog-child={flow.id}>{flow.job}</a>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Activity and development source sections">
        <h2 class="ax-heading-md">Sections and source anchors</h2>
        <section :for={section <- @sections} id={section.anchor} class="ax-stack-sm" data-catalog-section={section.id} data-catalog-parent={section.parent_id} data-source-path={section.source_ref.path} data-source-anchor={section.source_anchor} aria-label={section.label}>
          <h3 class="ax-heading">{section.label}</h3>
          <p>{section.job}</p>
          <code>{section.source_ref.path} · {section.source_ref.locator}</code>
        </section>
      </section>

      <section :if={@source_dispositions != []} class="ax-card ax-stack-sm" aria-label="Non-screen source dispositions">
        <h2 class="ax-heading-md">Non-screen routes and sources</h2>
        <article :for={source <- @source_dispositions} class="ax-stack-sm" data-catalog-source={source.id} data-source-path={source.source_ref.path}>
          <h3 class="ax-heading">{source.label}</h3>
          <code>{source.path}</code>
          <p>Owner: {source.owner}. {source.reason}</p>
          <code>{source.source_ref.locator}</code>
        </article>
      </section>

      <p class="ax-body-sm">Reusable component and group facts remain linked to ComponentRegistry: <code>{Enum.join(@area.registry_refs, ", ")}</code>.</p>
    </section>
    """
  end

  defp screen_href(screen) do
    state = default_state(screen)
    AdminCatalogStory.area_child_href(screen, %{"tab" => tab_id(screen.id, state)})
  end

  defp default_state(screen),
    do: Enum.find(screen.state_matrix, & &1.applicable).name

  defp flow_href(flow) do
    tab =
      case flow.id do
        "flow.activity-development-review" -> "activity_development_review"
        "flow.development-tool-inspection" -> "development_tool_inspection"
      end

    AdminCatalogStory.area_child_href(flow, %{"tab" => tab})
  end

  defp tab_id(entry_id, state) do
    slug = String.replace(entry_id, ~r/[^a-zA-Z0-9]+/, "_")
    "#{slug}_#{state}"
  end
end
