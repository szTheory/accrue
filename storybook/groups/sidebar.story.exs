defmodule AccrueAdmin.Storybook.Groups.Sidebar do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Components.Sidebar
  alias AccrueAdmin.Nav
  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
  alias AccrueAdmin.Storybook.PreviewBrand
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:payments, "Payments selected"},
    {:active_organization, "Active organization"},
    {:attention, "Recovery and webhook alerts"}
  ]

  def doc, do: "Admin navigation with the active destination, organization, and attention counts."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    {path, counts, organization_name} =
      case to_string(assigns[:tab]) do
        "active_organization" ->
          scope = AdminCatalogCustomerBillingScenarios.owner_scope()
          {ScopedPath.build("/billing", "/payments", scope), %{}, scope.organization_display_name}

        "attention" ->
          {"/billing/webhooks", %{recovery: 2, developer: 3}, nil}

        _ ->
          {"/billing/payments", %{}, nil}
      end

    assigns =
      assign(assigns,
        path: path,
        brand: PreviewBrand.brand(),
        items: Nav.items("/billing", path, counts),
        organization_name: organization_name
      )

    ~H"""
    <div class="ax-shell ax-sidebar-specimen" data-admin-profile="accrue" data-theme="system">
      <Sidebar.sidebar
        brand={@brand}
        current_path={@path}
        items={@items}
        active_organization_name={@organization_name}
      />
    </div>
    """
  end
end
