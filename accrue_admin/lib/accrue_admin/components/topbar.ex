defmodule AccrueAdmin.Components.Topbar do
  @moduledoc """
  Topbar controls for mounted admin pages.
  """

  use Phoenix.Component

  alias AccrueAdmin.Components.Icon
  attr(:dom_id_suffix, :string, default: "")

  def topbar(assigns) do
    ~H"""
    <header class="ax-topbar">
      <div class="ax-topbar-actions">
        <button
          id={"search-trigger#{@dom_id_suffix}"}
          type="button"
          class="ax-search-trigger"
          aria-label="Global search for customers, invoices, and subscriptions (Command or Control K)"
          data-command-palette-trigger="true"
        >
          <Icon.icon name={:search} size="sm" class="ax-search-trigger-icon" />
          <span class="ax-search-trigger-text">Global search</span>
          <kbd class="ax-kbd">⌘K</kbd>
        </button>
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
