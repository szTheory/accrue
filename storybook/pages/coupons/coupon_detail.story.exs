defmodule AccrueAdmin.Storybook.Pages.CouponsCouponDetail do
  @moduledoc false
  use AccrueAdmin.Storybook.ScreenStory,
    entry: "screen.coupon.detail",
    state: "default",
    examples: [
      default: "Annual discount",
      no_promotion_codes: "No linked codes",
      missing_evidence: "Missing terms",
      read_unavailable: "Load failed",
      boundary: "Smallest discount",
      long_content: "Long content"
    ]
end
