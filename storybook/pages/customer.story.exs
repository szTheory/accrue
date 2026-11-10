defmodule AccrueAdmin.Storybook.Pages.Customer do
  @moduledoc """
  Whole customer detail page rendered by CustomerLive's production component.

  Variations use deterministic story facts and do not establish mounted
  authorization, persistence, action dispatch, or provider completion.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Live.CustomerLive
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias AccrueAdmin.Storybook.CustomerPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @labels %{
    launch: "Customer investigation",
    empty_records: "No related records",
    incomplete_evidence: "Incomplete evidence",
    evidence_unavailable: "Evidence unavailable",
    action_failed: "Action failed",
    long_content: "Long customer content"
  }

  @descriptions %{
    launch: "Customer-first investigation using deterministic Cadence facts",
    empty_records: "Customer identity and scope remain while related record sets are empty",
    incomplete_evidence:
      "Partial advisory evidence retains its recorded source and observation time",
    evidence_unavailable:
      "Unavailable evidence is named without inferring a customer or payment failure",
    action_failed: "Existing payment-method failure presentation with no action in progress",
    long_content:
      "Long Unicode names, provider IDs, same-label records and activity remain inspectable"
  }

  def doc do
    "Complete customer detail page rendered through its production LiveView owner."
  end

  def navigation do
    Enum.map(CustomerPageScenarios.list(), &{&1, Map.fetch!(@labels, &1), nil})
  end

  def variations do
    Enum.map(CustomerPageScenarios.list(), &variation/1)
  end

  def render(assigns) do
    state = Map.get(assigns, :tab) || :launch

    body =
      assigns
      |> render_content()
      |> Phoenix.HTML.safe_to_string()

    AdminCatalogStory.render_page("screen.customer.detail", to_string(state), body)
  end

  def render_content(assigns) do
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

  defp variation(id) do
    attributes = CustomerPageScenarios.attributes(id)

    %Variation{
      id: id,
      description: Map.fetch!(@descriptions, id),
      attributes: attributes,
      note:
        [:actor, :job, :input_source, :production_renderer, :proof_lane]
        |> Enum.map_join("; ", &Map.fetch!(attributes, &1))
        |> Kernel.<>(".")
    }
  end
end
