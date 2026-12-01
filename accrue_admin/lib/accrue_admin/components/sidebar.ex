defmodule AccrueAdmin.Components.Sidebar do
  @moduledoc """
  Sidebar navigation for the admin shell.

  Renders static, always-visible nav groups (Customer billing, Recovery,
  Developer, Catalog, Connect) with status-toned attention-count badges on group headers.
  There are no collapse toggles or chevrons — every group's link list is always
  shown, and navigation is client-side live navigation via `<.link navigate>`.

  ## Group rendering rules
  - Each group renders a static `<p>` label (nil group → no label).
  - The label carries an optional status-toned badge when `group_meta.badge`
    is a positive integer.
  - Link list always renders in `<div id="sidebar-group-links-{slug}">`.
  """

  use Phoenix.Component

  alias AccrueAdmin.Components.{GlobalSearch, Icon, ThemePicker}

  attr(:brand, :map, required: true)
  attr(:current_path, :string, required: true)
  attr(:dom_id_suffix, :string, default: "")
  attr(:items, :list, required: true)
  attr(:theme, :string, default: "system")
  attr(:active_organization_name, :any, default: nil)

  def sidebar(assigns) do
    ~H"""
    <aside id={"admin-navigation#{@dom_id_suffix}"} class="ax-sidebar" aria-label="Admin navigation">
      <div class="ax-sidebar-brand">
        <%= if @brand.logo_url do %>
          <img src={@brand.logo_url} alt={@brand.app_name} class="ax-sidebar-logo" />
        <% else %>
          <%= if @brand[:profile] == :accrue and
                is_binary(@brand[:profile_mark_light_path]) and
                is_binary(@brand[:profile_mark_dark_path]) do %>
            <picture :for={tone <- [:light, :dark]}>
              <source :if={profile_lockup(@brand, tone)} media="(min-width: 1024px)" srcset={profile_lockup(@brand, tone)} />
              <img
                src={profile_mark(@brand, tone)}
                alt={@brand.app_name}
                class={["ax-sidebar-logo ax-sidebar-logo-profile", "ax-sidebar-logo-profile-#{tone}"]}
                data-admin-profile-mark={tone}
              />
            </picture>
          <% else %>
            <svg class="ax-sidebar-logo-mark" viewBox="0 0 3974.5 994" role="img" aria-label={@brand.app_name} focusable="false">
              <title><%= @brand.app_name %></title>
              <g transform="translate(0 71)scale(17.75)">
                <path fill="currentColor" d="M0 30h10v10H0Zm10-10h10v20H10Zm10-10h10v30H20ZM30 0h10v40H30Z" />
                <path fill="#5E9E84" d="M30 0h10v40H30Z" />
              </g>
              <path fill="currentColor" d="M1039.5 793q-82 0-130.5-38t-48.5-106 40-107 127-55l188-35q0-133-126-133-55 0-87 24.5t-44 70.5l-89-7q15-75 72.5-121.5t147.5-46.5q102 0 156 57.5t54 158.5v219q0 33 28 33h21v74q-12 2-32 2-46 0-69.5-18.5t-29.5-60.5l-1-5q-20 41-69 67.5t-108 26.5m8-74q80 0 124-45t44-111v-38l-172 32q-54 10-74.5 30.5T948.5 641q0 37 26.5 57.5t72.5 20.5m607 74q-74 0-128.5-34t-84.5-96.5-30-146.5 30-146 84.5-96.5 128.5-34.5q92 0 152 47.5t73 136.5l-88 6q-9-53-46-81.5t-91-28.5q-73 0-114 52.5t-41 144.5 41 144.5 114 52.5q54 0 91-30t46-90l88 6q-13 88-73 141t-152 53m546 0q-74 0-128.5-34t-84.5-96.5-30-146.5 30-146 84.5-96.5 128.5-34.5q92 0 152 47.5t73 136.5l-88 6q-9-53-46-81.5t-91-28.5q-73 0-114 52.5t-41 144.5 41 144.5 114 52.5q54 0 91-30t46-90l88 6q-13 88-73 141t-152 53m423-12h-84V251h74l3 98q27-98 126-98h52v80h-51q-120 0-120 130m469 332q-79 0-126.5-53.5T2918.5 592V251h84v318q0 77 27.5 113.5t84.5 36.5q63 0 99-40.5t36-111.5V251h84v530h-80v-86q-44 98-161 98m608 0q-75 0-129.5-34t-84-96.5-29.5-146.5 29.5-146 83-96.5 126.5-34.5q69 0 122 32.5T3901 366t29.5 151v25h-385q5 85 45.5 128t109.5 43q52 0 85.5-24.5t46.5-64.5l90 7q-21 71-79.5 116.5T3700.5 793m-155-325h293q-6-77-44.5-113t-97.5-36q-61 0-100.5 37.5T3545.5 468" />
            </svg>
          <% end %>
        <% end %>
        <button
          type="button"
          class="ax-sidebar-mobile-close"
          data-sidebar-toggle="true"
          aria-label="Close navigation menu"
          aria-controls={"admin-navigation#{@dom_id_suffix}"}
          aria-expanded="false"
        >
          <span aria-hidden="true">×</span>
        </button>
      </div>

      <.active_organization name={@active_organization_name} />

      <GlobalSearch.search_trigger id={"search-trigger#{@dom_id_suffix}"} />

      <.display_preferences
        theme={@theme}
        theme_forced?={@brand[:theme_forced?] == true}
        dom_id_suffix={@dom_id_suffix}
      />

      <nav class="ax-sidebar-nav ax-primary-nav">
        <%= for {group, items, group_meta} <- grouped_items(@items) do %>
          <section
            id={"sidebar-group-section-#{slugify(group)}#{@dom_id_suffix}"}
            class="ax-sidebar-nav-group"
          >
            <p :if={group} class="ax-sidebar-group-label">
              <%= group %>
              <span
                :if={group_meta.badge}
                class={badge_class(group_meta.tone)}
                aria-label={badge_aria_label(group, group_meta.badge)}
              >
                <%= group_meta.badge %>
              </span>
            </p>

            <div
              id={"sidebar-group-links-#{slugify(group)}#{@dom_id_suffix}"}
              class="ax-sidebar-group-links"
            >
              <%= for item <- items do %>
                <% current? = current_item?(item, @current_path) %>
                <.link
                  navigate={item.href}
                  class={["ax-sidebar-link", current? && "ax-sidebar-link-active"]}
                  aria-current={if current?, do: "page"}
                >
                  <Icon.icon name={item.icon} size="sm" class="ax-sidebar-link-icon" />
                  <span class="ax-sidebar-link-label"><%= item.label %></span>
                </.link>
              <% end %>
            </div>
          </section>
        <% end %>
      </nav>
    </aside>
    """
  end

  attr(:theme, :string, default: "system")
  attr(:theme_forced?, :boolean, default: false)
  attr(:dom_id_suffix, :string, default: "")

  def display_preferences(assigns) do
    ~H"""
    <div class="ax-sidebar-preferences" role="group" aria-label="Display preferences">
      <p :if={@theme_forced?} class="ax-label" role="status" data-role="admin-theme-forced">
        <%= String.capitalize(@theme) %> theme set by host
      </p>
      <ThemePicker.theme_picker :if={!@theme_forced?} theme={@theme} />

      <%!-- A form gives each preview its own native radio group when several sidebars share a page. --%>
      <form>
        <div
          id={"admin-time-preference#{@dom_id_suffix}"}
          class="ax-segmented ax-time-preference"
          role="radiogroup"
          aria-label="Time zone display"
        >
          <label :for={{value, label, icon} <- [{"local", "Local", :clock}, {"utc", "UTC", :globe}]}>
            <input
              type="radio"
              class="ax-visually-hidden"
              name={"admin-time-preference#{@dom_id_suffix}"}
              value={value}
              checked={value == "local"}
              data-time-preference
            />
            <span class="ax-segmented-option">
              <Icon.icon name={icon} size="sm" />
              <span><%= label %></span>
            </span>
          </label>
        </div>
      </form>
    </div>
    """
  end

  attr(:name, :any, required: true)

  def active_organization(assigns) do
    ~H"""
    <div :if={@name} class="ax-active-organization" role="status">
      <span class="ax-active-org-label">Active organization</span>
      <span class="ax-active-org-name"><%= @name %></span>
    </div>
    """
  end

  defp profile_mark(brand, :light), do: brand.profile_mark_light_path
  defp profile_mark(brand, :dark), do: brand.profile_mark_dark_path
  defp profile_lockup(brand, :light), do: brand[:profile_lockup_light_path]
  defp profile_lockup(brand, :dark), do: brand[:profile_lockup_dark_path]

  # Returns {group, items, group_meta} 3-tuples. group_meta uses the first positive
  # badge in a group so a specific link can lift attention to the static group label.
  #
  # Uses Enum.group_by (order-independent) followed by a deterministic sort so
  # duplicate groups are merged even if Nav.items/3 ever returns them
  # non-contiguously (e.g. from a plugin-injected item list).  Group ordering
  # follows the first occurrence of each group key in the original list, which
  # preserves the Nav.items/3 document order.
  defp grouped_items(items) do
    grouped = Enum.group_by(items, &Map.get(&1, :group))

    # Determine group ordering from first-occurrence position in the original list.
    group_order =
      items
      |> Enum.map(&Map.get(&1, :group))
      |> Enum.uniq()

    Enum.map(group_order, fn group ->
      group_items = Map.fetch!(grouped, group)
      badge = Enum.find_value(group_items, &positive_badge/1)
      tone = badge_tone(group)
      group_meta = %{badge: badge, tone: tone}
      {group, group_items, group_meta}
    end)
  end

  defp positive_badge(%{badge: badge}) when is_integer(badge) and badge > 0, do: badge
  defp positive_badge(_item), do: nil

  # Returns the full CSS class string for a badge based on tone.
  defp badge_class(:warning), do: "ax-badge ax-badge-warning"
  defp badge_class(:danger), do: "ax-badge ax-badge-danger"
  defp badge_class(_), do: "ax-badge"

  # Returns an accessible aria-label string for a group badge.
  defp badge_aria_label("Customer billing", n), do: "#{n} open invoices"
  defp badge_aria_label("Recovery", n), do: "#{n} at-risk subscriptions"
  defp badge_aria_label("Developer", n), do: "#{n} webhooks need attention"
  defp badge_aria_label(group, n), do: "#{n} #{group} items need attention"

  # Maps group name to status tone for badge coloring.
  defp badge_tone("Customer billing"), do: :warning
  defp badge_tone("Recovery"), do: :warning
  defp badge_tone("Developer"), do: :danger
  defp badge_tone(_), do: :neutral

  # Converts a group name to a lowercase slug for use in HTML IDs and data attributes.
  # Returns a fallback "ungrouped" for nil groups.
  defp slugify(nil), do: "ungrouped"

  defp slugify(str) do
    str
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9]+/, "-")
    |> String.trim("-")
  end

  defp current_item?(item, current_path) do
    current_path_root = current_path |> URI.parse() |> Map.get(:path) |> Kernel.||("")
    item_root = item.href |> URI.parse() |> Map.get(:path) |> Kernel.||("")

    if Map.get(item, :exact, false) do
      current_path_root == item_root
    else
      current_path_root == item_root or String.starts_with?(current_path_root, item_root <> "/")
    end
  end
end
