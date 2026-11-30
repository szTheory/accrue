defmodule AccrueAdmin.Storybook.Components.IdBadge do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  alias AccrueAdmin.Components.IdBadge
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  def function, do: &IdBadge.id_badge/1

  def template do
    """
    <div data-ax-toast-region class="psb-code-hidden">
      <.psb-variation/>
    </div>
    """
  end

  def variations do
    payment = PaymentPageScenarios.payment_fixture()

    [
      example(:payment, "Payment ID", payment.processor_id, "payment ID"),
      example(:local_record, "Payment record UUID", payment.id, "payment record ID")
    ]
  end

  defp example(id, description, value, copy_label) do
    %Variation{
      id: id,
      description: description,
      attributes: %{
        id: "copyable-id-#{id}",
        id_value: value,
        label: "Copy #{copy_label}",
        copy_label: copy_label,
        variant: "plain"
      }
    }
  end
end
