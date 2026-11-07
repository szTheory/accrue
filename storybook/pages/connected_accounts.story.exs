defmodule AccrueAdmin.Storybook.Pages.ConnectedAccounts do
  @moduledoc "Production-rendered connected-account collection and detail screens."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @tabs [
    {:collection_default, "Connect · all accounts", "screen.connected-account.collection",
     "default"},
    {:detail_default, "Connected account · stored snapshot", "screen.connected-account.detail",
     "default"}
  ]

  def doc,
    do: "Connected-account screens rendered through their existing production LiveView owners."

  def function, do: &__MODULE__.render/1

  def navigation do
    Enum.map(@tabs, fn {id, label, _entry_id, _state} -> {id, label, nil} end)
  end

  def variations do
    Enum.map(@tabs, fn {id, label, entry_id, state} ->
      %Variation{id: id, description: label, attributes: %{entry_id: entry_id, state: state}}
    end)
  end

  def coverage_rows do
    ["screen.connected-account.collection", "screen.connected-account.detail"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  def render(%{entry_id: entry_id, state: state}) do
    AdminCatalogStory.render(%{entry_id: entry_id, state: to_string(state)})
  end

  def render(assigns) do
    tab = Map.get(assigns, :tab, :collection_default)

    case Enum.find(@tabs, &(elem(&1, 0) == tab or to_string(elem(&1, 0)) == to_string(tab))) do
      {_id, _label, entry_id, state} ->
        AdminCatalogStory.render(%{entry_id: entry_id, state: state})

      nil ->
        raise ArgumentError, "unsupported connected-account page tab: #{inspect(tab)}"
    end
  end
end
