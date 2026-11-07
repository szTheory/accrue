defmodule AccrueAdmin.Storybook.Pages.Recovery do
  @moduledoc "Recovery overview and campaign pages rendered through their production LiveViews."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  def doc, do: "Payment recovery overview and per-subscription recorded campaign history."
  def function, do: &__MODULE__.render/1

  def navigation,
    do: [{:overview_default, "Recovery overview"}, {:campaign_default, "Campaign history"}]

  def variations do
    [
      variation(
        :overview_default,
        "screen.recovery.overview",
        "Recovery overview with recorded observations"
      ),
      variation(
        :campaign_default,
        "screen.recovery.campaign",
        "Campaign detail with a bounded local event timeline"
      )
    ]
  end

  def render(assigns) do
    {entry_id, state} = selected_state(Map.get(assigns, :tab))

    Phoenix.LiveViewTest.__render_component__(
      AccrueAdmin.Endpoint,
      &AdminCatalogStory.render/1,
      %{entry_id: entry_id, state: state},
      []
    )
    |> Phoenix.HTML.raw()
  end

  defp selected_state(tab) when tab in [:campaign_default, "campaign_default"],
    do: {"screen.recovery.campaign", "default"}

  defp selected_state(_tab), do: {"screen.recovery.overview", "default"}

  defp variation(id, entry_id, description) do
    attributes = AdminCatalogRecoveryScenarios.attributes(entry_id, "default")

    %Variation{
      id: id,
      description: description,
      attributes: attributes,
      note:
        "#{attributes.proof_lane}; no mounted query, authorization decision, provider outcome, or operator-comprehension claim."
    }
  end
end
