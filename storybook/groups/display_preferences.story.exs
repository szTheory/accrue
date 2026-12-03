defmodule AccrueAdmin.Storybook.Groups.DisplayPreferences do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  alias AccrueAdmin.Components.Sidebar
  alias AccrueAdmin.Storybook.PreviewSurface
  alias PhoenixStorybook.Stories.Variation

  def function, do: &Sidebar.display_preferences/1

  def template do
    """
    <div class="ax-shell ax-sidebar-specimen" data-admin-profile="accrue" data-theme="system">
      #{PreviewSurface.variation_template(background: :sidebar)}
    </div>
    """
  end

  def variations do
    [%Variation{id: :sidebar, description: "Sidebar controls", attributes: %{}}]
  end
end
