defmodule AccrueAdmin.Storybook.Groups.Payments.PaymentViews do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.ChargesLive
  alias PhoenixStorybook.Stories.Variation

  @examples [{:all, "All payments selected"}, {:failed, "Failed payments selected"}]

  def doc, do: "Switch between the full payments list and the failed-payments queue."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    params = if to_string(assigns[:tab]) == "failed", do: %{"status" => "failed"}, else: %{}
    assigns = assign(assigns, :params, params)

    ~H"""
    <PreviewSurface.preview_surface>
      <ChargesLive.payment_views params={@params} table_path="/billing/payments" />
    </PreviewSurface.preview_surface>
    """
  end
end
