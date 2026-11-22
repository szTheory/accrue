defmodule AccrueAdmin.Storybook.Groups.Sidebar do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Components.Sidebar
  alias AccrueAdmin.Nav
  alias AccrueAdmin.Storybook.PreviewBrand
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:payments, "Payments selected"},
    {:attention, "Recovery and webhook alerts"}
  ]

  def doc, do: "Admin navigation with the active destination and attention counts."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    {path, counts} =
      if to_string(assigns[:tab]) == "attention",
        do: {"/billing/webhooks", %{recovery: 2, developer: 3}},
        else: {"/billing/payments", %{}}

    assigns =
      assign(assigns,
        path: path,
        brand: PreviewBrand.brand(),
        items: Nav.items("/billing", path, counts)
      )

    ~H"""
    <div class="ax-shell ax-sidebar-specimen" data-admin-profile="accrue" data-theme="system">
      <Sidebar.sidebar brand={@brand} current_path={@path} items={@items} />
    </div>
    """
  end
end
