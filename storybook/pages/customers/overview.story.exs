defmodule AccrueAdmin.Storybook.Pages.CustomersOverview do
  @moduledoc false
  use AccrueAdmin.Storybook.ScreenStory,
    entry: "screen.customer.collection",
    state: "overview",
    examples: [
      overview: "All customers",
      default: "Find by email",
      filtered_empty: "No matches",
      read_failure: "Customers unavailable",
      loading: "Loading customers",
      duplicate_labels: "Customers with the same name",
      long_content: "Long customer record"
    ]
end
