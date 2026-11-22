defmodule AccrueAdmin.Storybook.Components.Breadcrumbs do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Components.Breadcrumbs
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:payment_details, "Payment details"},
    {:long_customer_name, "Long customer name"}
  ]

  def doc, do: "Link to the parent page and identify the current page."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    items =
      if to_string(assigns[:tab]) == "long_customer_name" do
        [
          %{label: "Customers", href: "/billing/customers"},
          %{label: "Northbank Community Dental and Orthodontics"}
        ]
      else
        [
          %{
            label: "Payments",
            href: "/billing/payments?view=all&q=Riverside+Dental"
          },
          %{label: "Payment"}
        ]
      end

    assigns = assign(assigns, items: items)

    ~H"""
    <PreviewSurface.preview_surface>
      <Breadcrumbs.breadcrumbs group="Billing" items={@items} />
    </PreviewSurface.preview_surface>
    """
  end
end
