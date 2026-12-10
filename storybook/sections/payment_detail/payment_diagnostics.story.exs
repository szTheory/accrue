defmodule AccrueAdmin.Storybook.Sections.PaymentDetail.PaymentDiagnostics do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:diagnostics, "Recorded evidence"},
    {:missing_evidence, "No provider evidence"},
    {:long_evidence, "Literal markup and overflow"}
  ]

  def doc, do: "Payment identifiers, timestamps, and stored JSON for investigation."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    tab = to_string(assigns[:tab])
    sample = tab |> specimen() |> PaymentPageScenarios.assigns!()

    assigns = assign(assigns, :sample, sample)

    ~H"""
    <PreviewSurface.preview_surface>
      <ChargeLive.payment_diagnostics
        charge={@sample.charge}
        customer={@sample.customer}
        current_owner_scope={@sample.current_owner_scope}
      >
        <ChargeLive.payment_data charge={@sample.charge} refunds={@sample.refunds} preview? />
      </ChargeLive.payment_diagnostics>
    </PreviewSurface.preview_surface>
    """
  end

  defp specimen("missing_evidence"), do: :missing_evidence
  defp specimen("long_evidence"), do: :long_content
  defp specimen(_), do: :questioned_payment
end
