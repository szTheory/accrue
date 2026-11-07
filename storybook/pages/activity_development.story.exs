defmodule AccrueAdmin.Storybook.Pages.ActivityDevelopment do
  @moduledoc "Recent activity and development tools rendered through production LiveViews."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @tabs [
    {"recent_activity_success", "screen.activity-development.dashboard", "success"},
    {"clock_success", "screen.development.clock", "success"},
    {"clock_unavailable", "screen.development.clock", "unavailable"}
  ]

  def doc, do: "Recent billing activity and the Fake processor clock development surface."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(variations(), &{&1.id, &1.description})

  def variations do
    Enum.map(@tabs, fn {tab, entry_id, state} ->
      attributes = AdminCatalogActivityDevelopmentScenarios.attributes(entry_id, state)

      %Variation{
        id: String.to_atom(tab),
        description: "#{entry_id} · #{String.replace(state, "_", " ")}",
        attributes: attributes,
        note:
          "#{attributes.proof_lane} #{attributes.evidence_limit} Static output does not establish mounted authorization, provider state, or operator comprehension."
      }
    end)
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

  defp selected_state(tab) do
    tab = if is_atom(tab), do: Atom.to_string(tab), else: to_string(tab || "")

    case Enum.find(@tabs, fn {candidate, _, _} -> candidate == tab end) do
      {_, entry_id, state} -> {entry_id, state}
      nil -> {"screen.activity-development.dashboard", "success"}
    end
  end
end
