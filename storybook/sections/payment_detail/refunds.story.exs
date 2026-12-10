defmodule AccrueAdmin.Storybook.Sections.PaymentDetail.Refunds do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:recorded, "Partial refund"},
    {:pending, "Refund pending"},
    {:failed, "Refund failed"},
    {:reason_missing, "No reason recorded"},
    {:empty, "No refunds recorded"},
    {:fully_refunded, "Fully refunded"},
    {:unsupported_processor, "Processor does not support refunds"},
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

    assigns = assign(assigns, sample: sample, refunds: refund_rows(tab, sample.refunds))

    ~H"""
    <p class="psb psb:mb-4 psb:text-sm">
      <a class="psb psb:font-medium psb:text-indigo-600 psb:dark:text-sky-400 psb:hover:underline" href="../../pages/payments/payment_detail">
        Open Payment detail
      </a>
    </p>
    <PreviewSurface.preview_surface>
      <ChargeLive.payment_refunds charge={@sample.charge} customer={@sample.customer} refunds={@refunds} />
    </PreviewSurface.preview_surface>
    """
  end

  defp refund_rows("pending", [refund | _]), do: [refund]
  defp refund_rows("failed", [refund | _]), do: [%{refund | status: :failed}]
  defp refund_rows("reason_missing", [refund | _]), do: [%{refund | reason: nil}]
  defp refund_rows(_tab, refunds), do: refunds

  defp specimen("pending"), do: :result_pending
  defp specimen("failed"), do: :result_pending
  defp specimen("empty"), do: :missing_evidence
  defp specimen("fully_refunded"), do: :fully_refunded
  defp specimen("unsupported_processor"), do: :unsupported_processor
  defp specimen("zero_refundable"), do: :zero_refundable
  defp specimen("multiple"), do: :result_pending
  defp specimen(_), do: :questioned_payment
end
