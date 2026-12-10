defmodule AccrueAdmin.Storybook.Pages.PaymentsPaymentDetail do
  @moduledoc false
  use AccrueAdmin.Storybook.ScreenStory,
    entry: "screen.payment.detail",
    state: "questioned_payment",
    nested?: true
end
