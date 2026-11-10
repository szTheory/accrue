defmodule AccrueAdmin.Storybook.Areas.Commercial do
  @moduledoc "Coupon and promotion-code catalog map with source-backed section anchors."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc, do: "Commercial catalog sections, source links, and the coupon review flow."
  def function, do: &__MODULE__.render/1
  def navigation, do: [{:commercial, "Commercial catalog", nil}]
  def variations, do: [%Variation{id: :commercial, description: "Coupon and code catalog map"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.commercial")

  def render(assigns) do
    area = AdminCatalog.entry!("area.commercial")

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
        <h1 class="ax-heading-xl">Commercial catalog</h1>
        <p class="ax-body">{@area.job}</p>
        <p class="ax-body-sm">The Coupon record has no owner identity fields. The synthetic organization in these links is navigation context only, not evidence that a coupon belongs to it.</p>
        <p class="ax-body-sm">Static scenarios do not establish mounted authorization, provider freshness, adopter priorities, or operator comprehension.</p>
      </header>

      <section class="ax-card ax-stack-sm" aria-label="Commercial catalog screens">
        <h2 class="ax-heading-md">Screens</h2>
        <a :for={screen <- @screens} href={screen_href(screen.id)} data-catalog-child={screen.id}>
          {screen.job}
        </a>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Commercial catalog flows">
        <h2 class="ax-heading-md">Flows</h2>
        <a :for={flow <- @flows} href={flow_href(flow.id)} data-catalog-child={flow.id}>
          {flow.job}
        </a>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Commercial catalog sections">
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

  defp screen_href("screen.coupon.collection"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("screen.coupon.collection"), %{
        "tab" => "coupon_collection_default"
      })

  defp screen_href("screen.coupon.detail"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("screen.coupon.detail"), %{
        "tab" => "coupon_detail_default"
      })

  defp screen_href("screen.promotion-code.collection"),
    do:
      AdminCatalogStory.area_child_href(
        AdminCatalog.entry!("screen.promotion-code.collection"),
        %{
          "tab" => "promotion_collection_default"
        }
      )

  defp screen_href("screen.promotion-code.detail"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("screen.promotion-code.detail"), %{
        "tab" => "promotion_detail_default"
      })

  defp flow_href("flow.coupon-review"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("flow.coupon-review"), %{
        "tab" => "coupon_review"
      })

  defp flow_href("flow.promotion-code-review"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("flow.promotion-code-review"), %{
        "tab" => "promotion_code_review"
      })
end
