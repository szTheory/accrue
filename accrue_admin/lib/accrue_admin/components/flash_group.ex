defmodule AccrueAdmin.Components.FlashGroup do
  @moduledoc """
  Shared flash notice stack for admin pages.
  """

  use Phoenix.Component

  alias AccrueAdmin.Components.Icon

  attr(:flashes, :list, required: true)

  def flash_group(assigns) do
    ~H"""
    <section :if={@flashes != []} class="ax-flash-group" aria-label="Notifications">
      <.notice
        :for={flash <- @flashes}
        kind={flash[:kind]}
        title={flash[:title]}
        message={flash[:message]}
        phx-mounted={Phoenix.LiveView.JS.show(transition: {"ax-flash-entering", "ax-flash-enter-from", "ax-flash-enter-to"}, time: 180)}
        phx-remove={Phoenix.LiveView.JS.hide(transition: {"ax-flash-leaving", "ax-flash-leave-from", "ax-flash-leave-to"}, time: 140)}
      />
    </section>
    """
  end

  attr(:kind, :atom, default: :info)
  attr(:title, :string, default: nil)
  attr(:message, :string, required: true)
  attr(:role, :string, default: nil)
  attr(:rest, :global)
  slot(:actions)

  def notice(assigns) do
    ~H"""
    <article class={["ax-flash", flash_class(@kind)]} role={@role || if(@kind == :error, do: "alert", else: "status")} {@rest}>
      <Icon.icon name={notice_icon(@kind)} size="sm" class="ax-notice-icon" />
      <div class="ax-notice-copy">
        <p :if={@title not in [nil, ""]} class="ax-label ax-notice-title"><%= @title %></p>
        <p class="ax-body-sm"><%= @message %></p>
        <div :if={@actions != []} class="ax-notice-actions"><%= render_slot(@actions) %></div>
      </div>
    </article>
    """
  end

  defp notice_icon(:success), do: :check_circle
  defp notice_icon(kind) when kind in [:warning, :error], do: :exclamation_triangle
  defp notice_icon(_kind), do: :information_circle

  defp flash_class(:info), do: "ax-flash-info"
  defp flash_class(:success), do: "ax-flash-success"
  defp flash_class(:warning), do: "ax-flash-warning"
  defp flash_class(:error), do: "ax-flash-error"
  defp flash_class(_kind), do: "ax-flash-neutral"
end
