defmodule AccrueAdmin.Storybook.Sections.PaymentDetail.PaymentData do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:recorded, "Recorded payment data"},
    {:missing_evidence, "No provider payload"},
    {:loading, "Loading data"},
    {:error, "Data could not load"},
    {:long_evidence, "Long escaped values"}
  ]

  def doc, do: "Read the stored payment data as a tree or copy the JSON."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    tab = to_string(assigns[:tab])

    assigns =
      assign(assigns,
        sample: tab |> specimen() |> PaymentPageScenarios.assigns!(),
        loading?: tab == "loading",
        error?: tab == "error"
      )

    ~H"""
    <PreviewSurface.preview_surface>
      <ChargeLive.payment_data
        charge={@sample.charge}
        refunds={@sample.refunds}
        loading?={@loading?}
        error?={@error?}
        preview?
      />
    </PreviewSurface.preview_surface>
    """
  end

  defp specimen("missing_evidence"), do: :missing_evidence
  defp specimen("long_evidence"), do: :long_content
  defp specimen(_), do: :questioned_payment
end
