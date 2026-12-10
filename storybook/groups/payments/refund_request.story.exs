defmodule AccrueAdmin.Storybook.Groups.Payments.RefundRequest do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias AccrueAdmin.Storybook.PreviewSurface
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:partial_refund, "Refund one seat"},
    {:remaining_balance, "Refund the remaining balance"},
    {:amount_over_balance, "Amount exceeds the balance"},
    {:decimal_amount, "Too many decimal places"}
  ]

  def doc, do: "Try different amounts and reasons in Refund one seat. The other examples show preset refund states."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    {scenario, _label} =
      Enum.find(@examples, hd(@examples), fn {id, _label} ->
        to_string(id) == to_string(assigns[:tab])
      end)

    sample = PaymentPageScenarios.assigns!(:review_refund)

    preview =
      PaymentPageScenarios.refund_request_preview(sample.pending_refund, scenario, nil)
      |> Map.put(:editable?, scenario == :partial_refund)

    assigns =
      assign(assigns,
        sample: sample,
        preview: preview,
        result: if(preview.editable?, do: PaymentPageScenarios.assigns!(:result_pending))
      )

    ~H"""
    <PreviewSurface.preview_surface data-storybook-dialog-viewport>
      <a class="ax-button ax-button-primary" href="#refund-request" aria-haspopup="dialog" data-ax-primary-action>Refund charge</a>
      <ChargeLive.refund_request_preview
        charge={@sample.charge}
        customer={@sample.customer}
        refundable_minor={@sample.pending_refund.reviewed_refundable_minor}
        preview={@preview}
      />
      <div :if={@result} hidden tabindex="-1" data-storybook-refund-result>
        <ChargeLive.payment_refunds
          charge={@result.charge}
          customer={@result.customer}
          refunds={@result.refunds}
          refund_outcome={@result.refund_outcome}
        />
      </div>
    </PreviewSurface.preview_surface>
    """
  end
end
