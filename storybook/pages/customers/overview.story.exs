defmodule AccrueAdmin.Storybook.Pages.CustomersOverview do
  @moduledoc false
  use AccrueAdmin.Storybook.ScreenStory,
    entry: "screen.customer.collection",
    state: "overview",
    examples: [
      overview: "Small directory",
      busy: "Busy directory",
      default: "Find by email",
      by_payment_provider: "Filter by payment provider",
      filtered_empty: "No matches",
      read_failure: "Customer list couldn’t load",
      loading: "Loading customers",
      duplicate_labels: "Customers with the same name",
      long_content: "Long customer record"
    ]
end
