defmodule AccrueAdmin.Components.Topbar do
  @moduledoc """
  Search and navigation controls for narrow Admin layouts.
  """

  use Phoenix.Component

  alias AccrueAdmin.Components.{GlobalSearch, Icon}
  attr(:dom_id_suffix, :string, default: "")

  def topbar(assigns) do
    ~H"""
    <header class="ax-topbar">
      <div class="ax-topbar-actions">
        <GlobalSearch.search_trigger id={"mobile-search-trigger#{@dom_id_suffix}"} />
        <button
          id={"admin-navigation-toggle#{@dom_id_suffix}"}
          type="button"
          class="ax-icon-button"
          data-sidebar-toggle="true"
          aria-label="Open navigation menu"
          aria-controls={"admin-navigation#{@dom_id_suffix}"}
          aria-expanded="false"
        >
          <Icon.icon name={:events} size="md" />
          <span class="ax-icon-label">Menu</span>
        </button>

      </div>
    </header>
    """
  end
end
