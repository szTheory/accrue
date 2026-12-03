defmodule AccrueAdmin.Storybook.Groups.Payments.RefundOutcome do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:result_confirmed, "Refund recorded"},
    {:result_pending, "Refund pending"},
    {:result_failed, "Provider declined the refund"},
    {:result_unconfirmed, "Outcome not confirmed"}
  ]

  def doc,
    do:
      "See what the payment processor reported after confirmation and where to check for updates."

  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    scenario = assigns[:tab] |> to_string() |> specimen()
    sample = PaymentPageScenarios.assigns!(scenario)

    assigns =
      assign(assigns,
        sample: sample,
        activity_href: "payment_activity?tab=#{scenario}"
      )

    ~H"""
    <PreviewSurface.preview_surface>
      <ChargeLive.payment_refunds
        charge={@sample.charge}
        refunds={@sample.refunds}
        refund_outcome={@sample.refund_outcome}
        customer={@sample.customer}
        activity_href={@activity_href}
      />
    </PreviewSurface.preview_surface>
    """
  end

  defp specimen("result_confirmed"), do: :result_confirmed
  defp specimen("result_pending"), do: :result_pending
  defp specimen("result_failed"), do: :result_failed
  defp specimen("result_unconfirmed"), do: :result_unconfirmed
  defp specimen(_), do: :result_confirmed
end
