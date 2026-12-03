defmodule AccrueAdmin.Storybook.Pages.CouponsOverview do
  @moduledoc false
  use AccrueAdmin.Storybook.ScreenStory,
    entry: "screen.coupon.collection",
    state: "browse",
    examples: [
      browse: "Valid coupons",
      default: "Search match",
      filtered_empty: "No matches",
      queue_empty: "None valid",
      first_run_empty: "No coupons yet",
      loading: "Loading",
      failure: "Load failed",
      boundary: "Smallest discount",
      duplicate_labels: "Same name",
      long_content: "Long content"
    ]
end
