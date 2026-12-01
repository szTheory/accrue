defmodule AccrueAdmin.Storybook.Pages.CustomersCustomerDetail do
  @moduledoc false
  use AccrueAdmin.Storybook.ScreenStory,
    entry: "screen.customer.detail",
    state: "launch",
    examples: [
      launch: "Billing overview",
      empty_records: "New customer",
      incomplete_evidence: "Missing billing details",
      evidence_unavailable: "Billing history unavailable",
      action_failed: "Payment method update failed",
      long_content: "Long customer record"
    ]
end
