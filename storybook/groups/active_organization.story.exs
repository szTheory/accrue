defmodule AccrueAdmin.Storybook.Groups.ActiveOrganization do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Components.AppShell
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:selected, "Selected organization"},
    {:long_name, "Long organization name"}
  ]

  def doc, do: "The Admin header identifies the organization whose billing records are in view."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    name =
      if to_string(assigns[:tab]) == "long_name",
        do: "Northbank Community Dental and Orthodontics",
        else: "Riverside Dental"

    assigns = assign(assigns, name: name)

    ~H"""
    <PreviewSurface.preview_surface>
      <AppShell.active_organization name={@name} />
    </PreviewSurface.preview_surface>
    """
  end
end
