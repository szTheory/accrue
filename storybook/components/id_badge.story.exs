defmodule AccrueAdmin.Storybook.Components.IdBadge do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Components.IdBadge
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @examples [{:payment, "Payment ID"}, {:local_record, "Payment record UUID"}]

  def doc, do: "Copy the full identifier by clicking its monospace value or pressing Enter."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    payment = PaymentPageScenarios.payment_fixture()

    {value, field, copy_label} =
      if to_string(assigns[:tab]) == "local_record",
        do: {payment.id, "Payment record ID", "payment record ID"},
        else: {payment.processor_id, "Payment ID", "payment ID"}

    assigns = assign(assigns, value: value, field: field, copy_label: copy_label)

    ~H"""
    <PreviewSurface.preview_surface>
      <div class="ax-card ax-stack-xs">
        <p class="ax-label">{@field}</p>
        <IdBadge.id_badge
          id="copyable-id-specimen"
          id_value={@value}
          label={"Copy #{@copy_label}"}
          copy_label={@copy_label}
          variant="plain"
        />
      </div>
    </PreviewSurface.preview_surface>
    """
  end
end
