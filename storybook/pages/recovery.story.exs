defmodule AccrueAdmin.Storybook.Pages.Recovery do
  @moduledoc "Recovery overview and campaign pages rendered through their production LiveViews."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @overview_states ~w(boundary default duplicate_labels empty failure loading long_content quiet_queue unknown_evidence)
  @campaign_states ~w(boundary default empty long_content unknown_evidence)

  def doc, do: "Payment recovery overview and per-subscription recorded campaign history."
  def function, do: &__MODULE__.render/1

  def navigation, do: Enum.map(variations(), &{&1.id, &1.description})

  def variations do
    Enum.map(@overview_states, fn state ->
      variation(
        variation_id("screen.recovery.overview", state),
        "screen.recovery.overview",
        state
      )
    end) ++
      Enum.map(@campaign_states, fn state ->
        variation(
          variation_id("screen.recovery.campaign", state),
          "screen.recovery.campaign",
          state
        )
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
    tab =
      cond do
        is_atom(tab) -> Atom.to_string(tab)
        is_binary(tab) -> tab
        true -> ""
      end

    case String.split(tab, "_", parts: 2) do
      ["overview", state] when state in @overview_states ->
        {"screen.recovery.overview", state}

      ["campaign", state] when state in @campaign_states ->
        {"screen.recovery.campaign", state}

      _other ->
        {"screen.recovery.overview", "default"}
    end
  end

  defp variation(id, entry_id, state) do
    attributes = AdminCatalogRecoveryScenarios.attributes(entry_id, state)

    screen =
      if entry_id == "screen.recovery.overview", do: "Recovery overview", else: "Campaign history"

    description = "#{screen} · #{String.replace(state, "_", " ")}"

    %Variation{
      id: id,
      description: description,
      attributes: attributes,
      note:
        "#{attributes.proof_lane} #{attributes.evidence_limit} No mounted query, authorization decision, provider outcome, or operator-comprehension claim."
    }
  end

  defp variation_id("screen.recovery.overview", state), do: String.to_atom("overview_#{state}")
  defp variation_id("screen.recovery.campaign", state), do: String.to_atom("campaign_#{state}")
end
