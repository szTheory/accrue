defmodule AccrueAdmin.Storybook.Pages.Payment do
  @moduledoc """
  Whole payment detail page rendered by ChargeLive's production component.

  The variation uses deterministic story facts. It does not establish mounted
  authorization, persistence, action dispatch, or provider completion.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  def doc do
    "Complete payment detail page rendered through its production LiveView owner."
  end

  def navigation, do: [{:questioned_payment, "Payment investigation"}]

  def variations do
    [
      variation(
        :questioned_payment,
        "Stored payment evidence with a related partial refund"
      )
    ]
  end

  def render(assigns) do
    page_attributes =
      case Map.get(assigns, :tab) do
        nil when is_map_key(assigns, :scenario) ->
          Map.drop(assigns, [:__changed__, :id])

        nil ->
          PaymentPageScenarios.attributes(:questioned_payment)

        tab ->
          PaymentPageScenarios.attributes(scenario_for_tab!(tab))
      end

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &ChargeLive.payment_page/1,
        PaymentPageScenarios.assigns!(page_attributes),
        []
      )

    Phoenix.HTML.raw(html <> ~s(<div id="ax-overlay-root"></div>))
  end

  def function, do: &__MODULE__.render/1

  defp scenario_for_tab!(tab) do
    Enum.find_value(PaymentPageScenarios.list(), fn scenario ->
      if to_string(scenario) == to_string(tab), do: scenario
    end) || raise ArgumentError, "unsupported payment page navigation tab: #{inspect(tab)}"
  end

  defp variation(id, description) do
    attributes = PaymentPageScenarios.attributes(id)

    %Variation{
      id: id,
      description: description,
      attributes: attributes,
      note:
        [:actor, :job, :input_source, :production_renderer, :proof_lane]
        |> Enum.map_join("; ", &Map.fetch!(attributes, &1))
        |> Kernel.<>(".")
    }
  end
end
