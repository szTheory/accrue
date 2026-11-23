defmodule AccrueAdmin.Storybook.Groups.Payments.RefundReview do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:review_refund, "Review a $31.60 refund"},
    {:dispatching, "Dispatching a $0.01 refund"}
  ]

  def doc,
    do: "Check the amount and original payment. View refund result example opens a static outcome."

  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    tab = to_string(assigns[:tab])
    sample = tab |> specimen() |> PaymentPageScenarios.assigns!()

    assigns =
      assign(assigns,
        sample: sample,
        dispatching?: tab == "dispatching"
      )

    ~H"""
    <PreviewSurface.preview_surface>
      <ChargeLive.refund_confirm_panel
        pending_refund={@sample.pending_refund}
        charge={@sample.charge}
        customer={@sample.customer}
        current_owner_scope={@sample.current_owner_scope}
        dispatching?={@dispatching?}
      />
      <footer :if={!@dispatching?} class="ax-detail-drawer-footer ax-refund-review-preview-footer">
        <ChargeLive.refund_review_action
          preview_href={PaymentPageScenarios.refund_result_example_href("../..")}
          dispatching?={@dispatching?}
        />
      </footer>
    </PreviewSurface.preview_surface>
    """
  end

  defp specimen("dispatching"), do: :dispatching
  defp specimen(_), do: :review_refund
end
