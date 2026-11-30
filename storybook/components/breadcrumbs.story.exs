defmodule AccrueAdmin.Storybook.Components.Breadcrumbs do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  alias AccrueAdmin.Components.Breadcrumbs
  alias PhoenixStorybook.Stories.Variation

  def function, do: &Breadcrumbs.breadcrumbs/1

  def variations do
    [
      %Variation{
        id: :payment_details,
        description: "Payment details",
        attributes: %{
          group: "Billing",
          items: [
            %{label: "Payments", href: "/billing/payments?view=all&q=Riverside+Dental"},
            %{label: "Payment"}
          ]
        }
      },
      %Variation{
        id: :long_customer_name,
        description: "Long customer name",
        attributes: %{
          group: "Billing",
          items: [
            %{label: "Customers", href: "/billing/customers"},
            %{label: "Northbank Community Dental and Orthodontics"}
          ]
        }
      }
    ]
  end
end
