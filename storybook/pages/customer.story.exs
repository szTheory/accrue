defmodule AccrueAdmin.Storybook.Pages.Customer do
  @moduledoc """
  Whole customer detail page rendered by CustomerLive's production component.

  Variations use deterministic story facts and do not establish mounted
  authorization, persistence, action dispatch, or provider completion.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Live.CustomerLive
  alias AccrueAdmin.Storybook.CustomerPageScenarios
  alias PhoenixStorybook.Stories.Variation

  def doc do
    "Complete customer detail page rendered through its production LiveView owner."
  end

  def navigation, do: [{:launch, "Customer investigation"}]

  def variations do
    [
      variation(
        :launch,
        "Customer-first investigation using deterministic Cadence facts"
      )
    ]
  end

  def render(assigns) do
    page_attributes =
      case Map.get(assigns, :tab) do
        nil when is_map_key(assigns, :scenario) ->
          Map.drop(assigns, [:__changed__, :id])

        nil ->
          CustomerPageScenarios.attributes(:launch)

        tab ->
          CustomerPageScenarios.attributes(scenario_for_tab!(tab))
      end

    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &CustomerLive.customer_page/1,
        CustomerPageScenarios.assigns!(page_attributes),
        []
      )

    Phoenix.HTML.raw(html <> ~s(<div id="ax-overlay-root"></div>))
  end

  def function, do: &__MODULE__.render/1

  defp scenario_for_tab!(tab) do
    Enum.find_value(CustomerPageScenarios.list(), fn scenario ->
      if to_string(scenario) == to_string(tab), do: scenario
    end) || raise ArgumentError, "unsupported customer page navigation tab: #{inspect(tab)}"
  end

  defp variation(id, description) do
    attributes = CustomerPageScenarios.attributes(id)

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
