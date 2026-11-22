defmodule AccrueAdmin.Storybook.Groups.Payments.Refunds do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:recorded, "Partial refund"},
    {:pending, "Refund pending"},
    {:empty, "No refunds recorded"},
    {:fully_refunded, "Fully refunded"},
    {:zero_refundable, "Zero-amount record"},
    {:multiple, "Two refunds with different statuses"}
  ]

  def doc, do: "Read recorded refund amounts and statuses for a payment."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    tab = to_string(assigns[:tab])
    sample = tab |> specimen() |> PaymentPageScenarios.assigns!()

    refunds =
      if tab == "pending",
        do: Enum.filter(sample.refunds, &(&1.status == :pending)),
        else: sample.refunds

    assigns = assign(assigns, sample: sample, refunds: refunds)

    ~H"""
    <PreviewSurface.preview_surface>
      <ChargeLive.payment_refunds charge={@sample.charge} customer={@sample.customer} refunds={@refunds} />
    </PreviewSurface.preview_surface>
    """
  end

  defp specimen("pending"), do: :result_pending
  defp specimen("empty"), do: :missing_evidence
  defp specimen("fully_refunded"), do: :fully_refunded
  defp specimen("zero_refundable"), do: :zero_refundable
  defp specimen("multiple"), do: :result_pending
  defp specimen(_), do: :questioned_payment
end
