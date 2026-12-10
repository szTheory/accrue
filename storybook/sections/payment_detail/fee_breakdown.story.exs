defmodule AccrueAdmin.Storybook.Sections.PaymentDetail.FeeBreakdown do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:fees, "Recorded fees"},
    {:fees_pending, "Fees awaiting settlement"},
    {:platform_fee, "Platform fee recorded"}
  ]

  def doc, do: "Recorded fees and net for a payment."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    charge = PaymentPageScenarios.assigns!(:questioned_payment).charge
    assigns = assign(assigns, :charge, specimen(to_string(assigns[:tab]), charge))

    ~H"""
    <PreviewSurface.preview_surface>
      <ChargeLive.payment_fees charge={@charge} />
    </PreviewSurface.preview_surface>
    """
  end

  defp specimen("fees_pending", charge) do
    %{
      charge
      | stripe_fee_amount_minor: nil,
        fees_settled_at: nil,
        data: Map.delete(charge.data, "balance_transaction")
    }
  end

  defp specimen("platform_fee", charge), do: put_in(charge.data["application_fee_amount"], 375)
  defp specimen(_, charge), do: charge
end
