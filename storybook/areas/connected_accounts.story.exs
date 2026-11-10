defmodule AccrueAdmin.Storybook.Areas.ConnectedAccounts do
  @moduledoc "Source-linked map of connected-account operations surfaces and flows."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc,
    do:
      "Connected-account jobs, source-backed sections, production screens, and investigation flow."

  def function, do: &__MODULE__.render/1
  def navigation, do: [{:connected_accounts, "Connected accounts", nil}]

  def variations,
    do: [%Variation{id: :connected_accounts, description: "Connected-account catalog map"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.connected-accounts")

  def render(assigns) do
    area = AdminCatalog.entry!("area.connected-accounts")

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
        <h1 class="ax-heading-xl">Connected accounts</h1>
        <p class="ax-body">{@area.job}</p>
        <p class="ax-body-sm">A connected-account owner reference is distinct from a billed customer and the current Admin actor. Host authentication and authorization remain server-owned.</p>
        <p class="ax-body-sm">Static scenarios show local stored output only. They do not establish provider freshness, mounted authorization, persistence, or operator comprehension.</p>
      </header>

      <section class="ax-card ax-stack-sm" aria-label="Connected-account screens">
        <h2 class="ax-heading-md">Screens</h2>
        <a :for={screen <- @screens} href={screen_href(screen.id)} data-catalog-child={screen.id}>{screen.job}</a>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Connected-account flows">
        <h2 class="ax-heading-md">Flows</h2>
        <a :for={flow <- @flows} href={flow_href(flow.id)} data-catalog-child={flow.id}>{flow.job}</a>
      </section>

      <section class="ax-card ax-stack-sm" aria-label="Connected-account source sections">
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

  defp screen_href("screen.connected-account.collection"),
    do:
      AdminCatalogStory.area_child_href(
        AdminCatalog.entry!("screen.connected-account.collection"),
        %{
          "tab" => "collection_default"
        }
      )

  defp screen_href("screen.connected-account.detail"),
    do:
      AdminCatalogStory.area_child_href(AdminCatalog.entry!("screen.connected-account.detail"), %{
        "tab" => "detail_default"
      })

  defp flow_href("flow.connected-account-investigation"),
    do:
      AdminCatalogStory.area_child_href(
        AdminCatalog.entry!("flow.connected-account-investigation"),
        %{
          "tab" => "connected_account_investigation"
        }
      )
end
