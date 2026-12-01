defmodule AccrueAdmin.Storybook.Sections.PaymentDetail.PaymentOverview do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:overview, "Succeeded"},
    {:missing_evidence, "Missing payment ID and invoice"},
    {:failed, "Card declined"},
    {:zero_amount, "Zero amount"},
    {:long_identity, "Long customer name"},
    {:localized_content, "Chinese customer name"},
    {:escaped_text, "Text with markup"}
  ]

  def doc, do: "Amount, status, customer, invoice, recorded date and payment ID."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    assigns = assign(assigns, :sample, specimen(to_string(assigns[:tab])))

    ~H"""
    <PreviewSurface.preview_surface>
      <ChargeLive.payment_overview
        charge={@sample.charge}
        customer={@sample.customer}
        related_items={@sample.related_items}
      />
    </PreviewSurface.preview_surface>
    """
  end

  defp specimen("failed") do
    :questioned_payment
    |> PaymentPageScenarios.assigns!()
    |> put_in([:charge, Access.key!(:status)], "failed")
    |> without_invoice()
  end

  defp specimen("zero_amount") do
    :zero_refundable
    |> PaymentPageScenarios.assigns!()
    |> without_invoice()
  end

  defp specimen("missing_evidence"), do: PaymentPageScenarios.assigns!(:missing_evidence)

  defp specimen("escaped_text"), do: PaymentPageScenarios.assigns!(:escaped_text)

  defp specimen("localized_content"), do: PaymentPageScenarios.assigns!(:localized_content)

  defp specimen("long_identity"), do: PaymentPageScenarios.assigns!(:long_content)

  defp specimen(_), do: PaymentPageScenarios.assigns!(:questioned_payment)

  defp without_invoice(sample) do
    sample
    |> update_in([:charge, Access.key!(:data)], &Map.delete(&1, "invoice"))
    |> update_in([:related_items], &Enum.reject(&1, fn item -> item.label == "Invoice" end))
  end
end
