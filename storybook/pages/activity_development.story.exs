defmodule AccrueAdmin.Storybook.Pages.ActivityDevelopment do
  @moduledoc "Recent activity and all Admin-owned development tools rendered through production LiveViews."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @screen_ids [
    "screen.activity-development.dashboard",
    "screen.development.clock",
    "screen.development.email-preview",
    "screen.development.webhook-fixtures",
    "screen.development.component-kitchen",
    "screen.development.fake-inspect"
  ]

  @states [
    {"screen.activity-development.dashboard",
     ~w(success empty unknown_evidence stale_evidence boundary long_content unicode_hostile duplicate_labels)},
    {"screen.development.clock", ~w(success disabled boundary long_content unicode_hostile)},
    {"screen.development.email-preview", ~w(success disabled long_content unicode_hostile)},
    {"screen.development.webhook-fixtures", ~w(success disabled long_content unicode_hostile)},
    {"screen.development.component-kitchen", ~w(success disabled long_content)},
    {"screen.development.fake-inspect", ~w(success disabled empty boundary)}
  ]

  @titles %{
    "screen.activity-development.dashboard" => "Recent activity",
    "screen.development.clock" => "Fake clock",
    "screen.development.email-preview" => "Email preview",
    "screen.development.webhook-fixtures" => "Webhook fixtures",
    "screen.development.component-kitchen" => "Component kitchen",
    "screen.development.fake-inspect" => "Fake processor state"
  }

  def doc,
    do:
      "Recent activity and development tool pages with source-bound deterministic state examples."

  def function, do: &__MODULE__.render/1

  def navigation do
    Enum.map(tabs(), fn {id, entry, state} ->
      {String.to_atom(id), "#{Map.fetch!(@titles, entry)} · #{String.replace(state, "_", " ")}"}
    end)
  end

  def variations do
    Enum.map(tabs(), fn {id, entry_id, state} ->
      attributes = AdminCatalogActivityDevelopmentScenarios.attributes(entry_id, state)

      %Variation{
        id: String.to_atom(id),
        description: "#{entry_id} · #{String.replace(state, "_", " ")}",
        attributes: attributes,
        note:
          "#{attributes.proof_lane} #{attributes.evidence_limit} Static output does not establish mounted authorization, provider state, or operator comprehension."
      }
    end)
  end

  def coverage_rows do
    Enum.flat_map(@screen_ids, &AdminCatalogStory.coverage_rows/1)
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

  defp tabs do
    Enum.flat_map(@states, fn {id, states} ->
      Enum.map(states, fn state -> {tab_id(id, state), id, state} end)
    end)
  end

  defp selected_state(tab) do
    tab = if is_atom(tab), do: Atom.to_string(tab), else: to_string(tab || "")

    case Enum.find(tabs(), fn {candidate, _, _} -> candidate == tab end) do
      {_, entry_id, state} -> {entry_id, state}
      nil -> {hd(@screen_ids), "success"}
    end
  end

  defp tab_id(entry_id, state) do
    slug = String.replace(entry_id, ~r/[^a-zA-Z0-9]+/, "_")
    "#{slug}_#{state}"
  end
end
