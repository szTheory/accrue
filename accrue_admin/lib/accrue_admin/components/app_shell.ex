defmodule AccrueAdmin.Components.AppShell do
  @moduledoc """
  Responsive layout shell shared by mounted admin LiveViews.
  """

  use Phoenix.Component

  alias AccrueAdmin.Components.{Sidebar, Topbar}
  alias AccrueAdmin.Nav

  attr(:brand, :map, required: true)
  attr(:current_path, :string, required: true)
  attr(:dom_id_suffix, :string, default: "")
  attr(:global_search_id, :string, default: "global-search")
  attr(:mount_path, :string, required: true)
  attr(:page_title, :string, required: true)
  attr(:theme, :string, default: "system")
  attr(:current_owner_scope, :any, default: nil)
  attr(:active_organization_name, :any, default: nil)
  attr(:nav_attention_counts, :map, default: %{})
  slot(:inner_block, required: true)

  def app_shell(assigns) do
    assigns =
      assign(
        assigns,
        :nav_items,
        Nav.items(assigns.mount_path, assigns.current_path, assigns.nav_attention_counts)
      )
      |> assign(
        :stale_disable_selector,
        Enum.join(
          [
            "[data-stale-disable]",
            "button[phx-click]",
            "button[phx-submit]",
            "button[form]",
            "form[phx-submit] button[type='submit']",
            "form[phx-submit] button:not([type])",
            "input[type='submit'][phx-click]",
            "input[type='submit'][phx-submit]",
            "[data-role='confirm-action']",
            "[data-role='confirm-refund']",
            "[data-role='confirm-replay']",
            "[data-role='confirm-bulk-replay']",
            "[data-role='step-up-submit']"
          ],
          ", "
        )
      )

    ~H"""
    <div class="ax-shell-host">
      <div
        id={"accrue-admin-shell#{@dom_id_suffix}"}
        class="ax-shell"
        data-admin-profile={@brand[:profile]}
        data-theme={@theme}
        data-mount-path={@mount_path}
        data-connection-state="connected"
        data-stale-disable-selector={@stale_disable_selector}
        phx-hook="ConnectionState"
      >
        <a href={"#main-content#{@dom_id_suffix}"} class="ax-skip-link">Skip to content</a>
        <Sidebar.sidebar
          brand={@brand}
          current_path={@current_path}
          items={@nav_items}
          dom_id_suffix={@dom_id_suffix}
        />

        <div class="ax-shell-main">
          <.active_organization name={@active_organization_name} />

          <div
            id={"accrue-admin-connection-status#{@dom_id_suffix}"}
            class="ax-connection-state"
            role="status"
            aria-live="polite"
            aria-atomic="true"
            data-connection-status
            data-connection-state="connected"
            hidden
          >
            <span class="ax-status-dot" aria-hidden="true"></span>
            <span
              data-connection-state-message
              data-disconnected-copy="Connection lost. Reconnecting before actions can run."
              data-restored-copy="Connection restored. Review the current state before running an action."
            >
            </span>
          </div>

          <Topbar.topbar
            theme={@theme}
            theme_forced={Map.get(@brand, :theme_forced?, false)}
            dom_id_suffix={@dom_id_suffix}
          />

          <main
            class="ax-shell-content ax-content"
            id={"main-content#{@dom_id_suffix}"}
            tabindex="-1"
            data-phase191-focus="main-content"
          >
            <%= render_slot(@inner_block) %>
          </main>
        </div>

        <.live_component
          module={AccrueAdmin.Components.GlobalSearch}
          id={@global_search_id}
          focus_fallback={"#search-trigger#{@dom_id_suffix}"}
          mount_path={@mount_path}
          current_owner_scope={@current_owner_scope}
        />

        <.dev_toolbar current_path={@current_path} mount_path={@mount_path} />
      </div>
    </div>
    """
  end

  attr(:name, :any, required: true)

  def active_organization(assigns) do
    ~H"""
    <div :if={@name} class="ax-active-org-banner" role="status">
      <span class="ax-active-org-label">Active organization</span>
      <span class="ax-active-org-name"><%= @name %></span>
    </div>
    """
  end

  if Mix.env() != :prod do
    attr(:current_path, :string, required: true)
    attr(:mount_path, :string, required: true)

    defp dev_toolbar(assigns) do
      ~H"""
      <AccrueAdmin.Components.DevToolbar.dev_toolbar
        :if={AccrueAdmin.Components.DevToolbar.visible?(@current_path, @mount_path)}
        current_path={@current_path}
        mount_path={@mount_path}
      />
      """
    end
  else
    attr(:current_path, :string, required: true)
    attr(:mount_path, :string, required: true)

    defp dev_toolbar(assigns) do
      ~H""
    end
  end
end
